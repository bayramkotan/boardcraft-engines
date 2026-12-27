/*
 * Trains the networks of BoardCraft's own engines (native/bcengines/net.h)
 * on their self-play games.
 *
 *   gcc -O3 -march=native -ffast-math -pthread bctrain.c -lm -o bctrain
 *   bctrain --name shatranj --planes 12 --width 8 --height 8 --hidden 64 \
 *           --out ../../native/bcengines/nets/shatranj.h data1.bin data2.bin
 *
 * A record of the data files: u8 features, u8 bucket, s16 score (centipawns,
 * side to move), s8 result (-1, 0, 1, side to move), u8 with-hand, then the
 * features as u16 (plane * squares + square, from the side to move) and,
 * when with-hand is 1, the engine's evaluation by hand as s16: the network
 * then learns what to add to it.
 *
 * Copyright (C) 2026 Bayram Kotan. GPL-3.0-or-later.
 */
#include <math.h>
#include <pthread.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#define MAXH 128
#define BUCKETS 8
#define THREADS 2
#define SCALE 400.0f

typedef struct {
  float *in, *bias, *out, *obias;
} Params;

static int BATCH = 2048;
static int planes = 12, W = 8, H = 8, hidden = 64, epochs = 24, mirror = 1, sided = 0;
static float lambda = 0.7f, lr0 = 0.0015f;
static const char *name = "net", *outfile = "net.h";
static uint8_t *data;
static size_t data_len;
static uint64_t *rec;
static size_t nrec;
static int inputs;
static size_t np;
static float *theta, *grad[THREADS], *m1, *m2;

static uint64_t rs = 88172645463325252ULL;
static uint64_t rnd(void) {
  rs ^= rs << 13;
  rs ^= rs >> 7;
  rs ^= rs << 17;
  return rs;
}

static Params view(float *p) {
  Params v;
  v.in = p;
  v.bias = p + (size_t)inputs * hidden;
  v.out = v.bias + hidden;
  v.obias = v.out + BUCKETS * hidden;
  return v;
}

typedef struct {
  int id, train;
  const uint64_t *idx;
  size_t from, to;
  double loss;
} Job;

static int mirrored(int f) {
  int n = W * H, pl = f / n, s = f % n, r = s / W, c = s % W;
  if (pl >= planes) return f; /* pieces in hand and the like */
  return pl * n + r * W + (W - 1 - c);
}

static void *work(void *arg) {
  Job *j = arg;
  Params p = view(theta), g = view(grad[j->id]);
  float acc[MAXH] __attribute__((aligned(64))), a[MAXH] __attribute__((aligned(64))), d[MAXH] __attribute__((aligned(64)));
  j->loss = 0;
  if (j->train) memset(grad[j->id], 0, np * sizeof(float));
  for (size_t k = j->from; k < j->to; k++) {
    uint64_t e = j->idx[k];
    const uint8_t *r = data + (e >> 1);
    int n = r[0], b = r[1], flip = mirror && (e & 1);
    int16_t sc;
    memcpy(&sc, r + 2, 2);
    int res = (int8_t)r[4];
    uint16_t f[256];
    memcpy(f, r + 6, (size_t)n * 2);
    if (flip)
      for (int i = 0; i < n; i++) f[i] = (uint16_t)mirrored(f[i]);
    memcpy(acc, p.bias, sizeof(float) * hidden);
    for (int i = 0; i < n; i++) {
      const float *w = p.in + (size_t)f[i] * hidden;
      for (int h = 0; h < hidden; h++) acc[h] += w[h];
    }
    const float *o = p.out + b * hidden;
    float s = p.obias[b];
    if (r[5]) {
      int16_t hand;
      memcpy(&hand, r + 6 + 2 * n, 2);
      s += hand / SCALE;
    }
    for (int h = 0; h < hidden; h++) {
      a[h] = acc[h] < 0 ? 0 : acc[h] > 1 ? 1 : acc[h];
      s += a[h] * a[h] * o[h];
    }
    float q = 1.0f / (1.0f + expf(-s));
    float t = lambda / (1.0f + expf(-sc / SCALE)) + (1 - lambda) * (res + 1) * 0.5f;
    float err = q - t;
    j->loss += (double)err * err;
    if (!j->train) continue;
    float ds = 2 * err * q * (1 - q);
    float *go = g.out + b * hidden;
    g.obias[b] += ds;
    for (int h = 0; h < hidden; h++) {
      go[h] += ds * a[h] * a[h];
      d[h] = (acc[h] > 0 && acc[h] < 1) ? ds * 2 * a[h] * o[h] : 0;
      g.bias[h] += d[h];
    }
    for (int i = 0; i < n; i++) {
      float *w = g.in + (size_t)f[i] * hidden;
      for (int h = 0; h < hidden; h++) w[h] += d[h];
    }
  }
  return NULL;
}

static double run(const uint64_t *idx, size_t n, int train) {
  pthread_t th[THREADS];
  Job j[THREADS];
  double loss = 0;
  for (int i = 0; i < THREADS; i++) {
    j[i] = (Job){i, train, idx, n * i / THREADS, n * (i + 1) / THREADS, 0};
    pthread_create(&th[i], NULL, work, &j[i]);
  }
  for (int i = 0; i < THREADS; i++) {
    pthread_join(th[i], NULL);
    loss += j[i].loss;
  }
  return loss;
}

static void print_array(FILE *f, const char *type, const char *what, const float *v, size_t n, double q) {
  fprintf(f, "static const %s net_%s_%s[%zu] = {", type, name, what, n);
  for (size_t i = 0; i < n; i++) fprintf(f, "%s%ld", i % 24 ? "," : i ? ",\n" : "\n", lrint(v[i] * q));
  fprintf(f, "};\n");
}

static void save(double val) {
  FILE *f = fopen(outfile, "w");
  Params p = view(theta);
  fprintf(f, "/* The network of %s: trained by tool/train/bctrain.c on %zu positions of\n * the engine's own games (validation loss %.6f). Generated; do not edit. */\n", name, nrec, val);
  print_array(f, "int16_t", "in", p.in, (size_t)inputs * hidden, 255);
  print_array(f, "int16_t", "bias", p.bias, hidden, 255);
  print_array(f, "int16_t", "out", p.out, BUCKETS * hidden, 64);
  print_array(f, "int32_t", "obias", p.obias, BUCKETS, 255 * 64);
  fprintf(f, "static const Net net_%s = {%d, %d, net_%s_in, net_%s_bias, net_%s_out, net_%s_obias};\n", name, inputs, hidden, name, name, name, name);
  fclose(f);
}

int main(int argc, char **argv) {
  const char *files[256];
  int nf = 0;
  for (int i = 1; i < argc; i++) {
#define OPT(o) (!strcmp(argv[i], "--" o) && i + 1 < argc)
    if (OPT("name")) name = argv[++i];
    else if (OPT("out")) outfile = argv[++i];
    else if (OPT("planes")) planes = atoi(argv[++i]);
    else if (OPT("width")) W = atoi(argv[++i]);
    else if (OPT("height")) H = atoi(argv[++i]);
    else if (OPT("hidden")) hidden = atoi(argv[++i]);
    else if (OPT("epochs")) epochs = atoi(argv[++i]);
    else if (OPT("batch")) BATCH = atoi(argv[++i]);
    else if (OPT("lambda")) lambda = atof(argv[++i]);
    else if (OPT("lr")) lr0 = atof(argv[++i]);
    else if (OPT("mirror")) mirror = atoi(argv[++i]);
    else if (OPT("extra")) sided = atoi(argv[++i]);
    else files[nf++] = argv[i];
  }
  inputs = planes * W * H + sided;
  for (int i = 0; i < nf; i++) {
    FILE *f = fopen(files[i], "rb");
    if (!f) continue;
    fseek(f, 0, SEEK_END);
    size_t n = ftell(f);
    rewind(f);
    data = realloc(data, data_len + n);
    data_len += fread(data + data_len, 1, n, f);
    fclose(f);
  }
  size_t cap = 0;
  for (size_t o = 0; o + 6 <= data_len;) {
    size_t len = 6 + 2 * (size_t)data[o] + (data[o + 5] ? 2 : 0);
    if (o + len > data_len) break;
    if (nrec == cap) rec = realloc(rec, (cap = cap ? cap * 2 : 1 << 20) * 8);
    rec[nrec++] = (uint64_t)o << 1;
    o += len;
  }
  np = (size_t)inputs * hidden + hidden + BUCKETS * hidden + BUCKETS;
  theta = calloc(np, 4);
  m1 = calloc(np, 4);
  m2 = calloc(np, 4);
  for (int i = 0; i < THREADS; i++) grad[i] = calloc(np, 4);
  Params p = view(theta);
  for (size_t i = 0; i < (size_t)inputs * hidden; i++) p.in[i] = ((rnd() >> 11) / 9007199254740992.0 * 2 - 1) * 0.06f;
  for (int i = 0; i < hidden; i++) p.bias[i] = 0.25f;
  for (int i = 0; i < BUCKETS * hidden; i++) p.out[i] = ((rnd() >> 11) / 9007199254740992.0 * 2 - 1) * 0.3f;
  /* The last part (whole games, as they were written) is for validation. */
  size_t nval = nrec / 25 > 200000 ? 200000 : nrec / 25, ntr = nrec - nval;
  fprintf(stderr, "%s: %zu positions, %d inputs, %d hidden\n", name, nrec, inputs, hidden);
  size_t step = 0, total = (ntr / BATCH) * (size_t)epochs;
  double bestv = 1e9;
  for (int ep = 0; ep < epochs; ep++) {
    for (size_t i = ntr - 1; i > 0; i--) {
      size_t k = rnd() % (i + 1);
      uint64_t t = rec[i];
      rec[i] = rec[k];
      rec[k] = t;
    }
    for (size_t i = 0; i < ntr; i++) rec[i] = (rec[i] & ~1ULL) | (rnd() >> 63);
    double loss = 0;
    size_t seen = 0;
    for (size_t b = 0; b + BATCH <= ntr; b += BATCH) {
      loss += run(rec + b, BATCH, 1);
      seen += BATCH;
      step++;
      float prog = (float)step / total;
      float lr = lr0 * (step < 100 ? step / 100.0f : 0.02f + 0.98f * 0.5f * (1 + cosf(3.14159f * prog)));
      float c1 = 1 - powf(0.9f, step), c2 = 1 - powf(0.999f, step);
      float ib = 1.0f / BATCH;
      for (size_t i = 0; i < np; i++) {
        float g = (grad[0][i] + grad[1][i]) * ib;
        m1[i] = 0.9f * m1[i] + 0.1f * g;
        m2[i] = 0.999f * m2[i] + 0.001f * g * g;
        float x = theta[i] - lr * (m1[i] / c1) / (sqrtf(m2[i] / c2) + 1e-8f);
        theta[i] = x > 1.98f ? 1.98f : x < -1.98f ? -1.98f : x;
      }
    }
    double v = nval ? run(rec + ntr, nval, 0) / nval : 0;
    if (ep % 10 == 9 || ep == epochs - 1) fprintf(stderr, "  epoch %d: train %.6f, validation %.6f\n", ep + 1, loss / seen, v);
    if (v < bestv || ep == epochs - 1) {
      if (v < bestv) bestv = v;
      if (v <= bestv) save(v);
    }
  }
  return 0;
}
