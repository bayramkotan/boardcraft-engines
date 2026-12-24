/*
 * Self-play for the networks (compiled only with -DBC_DATAGEN):
 *   classics datagen <variant> <file> <seconds> <nodes a move> <seed>
 * Writes the records tool/train/bctrain.c reads: positions without a
 * capture to come (in fanorona all of them), with the score of a short
 * search and the result of the game.
 */

/* The hand evaluation as it was at the root, without a count of quiet
 * plies: the network learns the rest. */
static int16_t hand_of(const Pos *p) {
  static Move tmp[MAXM];
  List l = {tmp, 0};
  generate(S, p, &l);
  int v = hand_eval(S, p, l.n);
  return (int16_t)(v > 3000 ? 3000 : v < -3000 ? -3000 : v);
}

/* classics datagen rehand <variant> <in> <out>: puts the hand evaluation
 * of now into records. */
static int rehand(const char *in, const char *out) {
  FILE *a = fopen(in, "rb"), *b = fopen(out, "wb");
  uint8_t r[6 + 2 * 256];
  long long n = 0;
  while (a && b && fread(r, 1, 6, a) == 6 && fread(r + 6, 2, r[0], a) == r[0]) {
    int16_t old;
    if (r[5] && fread(&old, 2, 1, a) != 1) break;
    Pos p;
    memset(&p, 0, sizeof p);
    p.winner = -1;
    uint16_t f[256];
    memcpy(f, r + 6, (size_t)r[0] * 2);
    int k = r[0];
    if (game == TAFL || game == FOX) {
      int kinds = game == TAFL ? 3 : 2;
      p.side = (signed char)(f[0] >= kinds * N);
      for (int i = 0; i < k; i++) p.b[f[i] % N] = (signed char)(f[i] / N % kinds == 0 ? 1 : f[i] / N % kinds == 1 ? -1 : -2);
    } else {
      for (int i = 0; i < k; i++) {
        if (f[i] >= 2 * N) p.hand[(f[i] - 2 * N) / 10] = (signed char)((f[i] - 2 * N) % 10);
        else p.b[f[i] % N] = f[i] < N ? 1 : -1;
      }
    }
    p.hash = hash_of(&p);
    int16_t h = hand_of(&p);
    r[5] = 1;
    fwrite(r, 1, 6 + 2 * (size_t)k, b);
    fwrite(&h, 2, 1, b);
    n++;
  }
  fprintf(stderr, "rehand: %lld\n", n);
  if (a) fclose(a);
  if (b) fclose(b);
  return 0;
}

static int datagen(int argc, char **argv) {
  if (argc == 4 && !strcmp(argv[0], "rehand")) {
    for (int v = 0; v < NVARIANTS; v++)
      if (ieq(argv[1], variants[v].name)) set_variant(v);
    return rehand(argv[2], argv[3]);
  }
  if (argc < 5) return 1;
  if (ieq(argv[0], "gomoku") || ieq(argv[0], "gomokustd"))
    return datagen_gomoku(ieq(argv[0], "gomokustd"), argv[1], atoi(argv[2]), atoll(argv[3]), (uint64_t)atoll(argv[4]));
  for (int v = 0; v < NVARIANTS; v++)
    if (ieq(argv[0], variants[v].name)) set_variant(v);
  FILE *f = fopen(argv[1], "ab");
  int64_t end = now_ms() + atoll(argv[2]) * 1000, budget = atoll(argv[3]);
  rng_state ^= (uint64_t)atoll(argv[4]) * 0x9E3779B97F4A7C15ULL + 12345;
  for (int i = 0; i < 10; i++) rng64();
  tt_alloc(8);
  long long written = 0, games = 0, wdl[3] = {0};
  static uint8_t buf[600][8 + 2 * 70];
  static int side[600];
  static Move ms[MAXM];
  infinite_go = 0;
  hard_ms = soft_ms = NO_LIMIT;
  int most = game == TAFL ? 160 : 240;
  while (now_ms() < end) {
    clear_tables();
    set_start(&pos);
    hist_len = 0;
    int n = 0, res = -2, high = 0, high_side = 0, first = -1;
    int plies = (game == KONANE ? 6 : game == MORRIS || game == FAN ? 3 : 4) + (int)(rng64() % 7);
    for (int ply = 0; ply < most; ply++) {
      res = full_result(S);
      if (res != -2) break;
      Move mv;
      if (ply < plies) {
        List l = {ms, 0};
        generate(S, &pos, &l);
        mv = l.m[rng64() % (uint64_t)l.n];
      } else {
        stop_flag = 0;
        max_nodes = 0;
        soft_nodes = budget;
        start_ms = now_ms();
        prepare_root(S);
        iterate(S, 1, 40, 0);
        soft_nodes = 0;
        mv = S->rm[0].m;
        int sc = S->rm[0].score;
        if (first < 0) {
          first = sc;
          if (abs(sc) > (game == FOX ? 2200 : 900)) break; /* a decided opening */
        }
        if ((!mv.nc || game == FAN || game == KONANE) && abs(sc) < 8000 && n < 600) {
          uint16_t fe[128];
          int k = features(&pos, fe);
          uint8_t *r = buf[n];
          int16_t s16 = (int16_t)(sc > 3000 ? 3000 : sc < -3000 ? -3000 : sc);
          r[0] = (uint8_t)k;
          r[1] = (uint8_t)bucket_of(&pos, k);
          memcpy(r + 2, &s16, 2);
          r[5] = (uint8_t)hybrid();
          memcpy(r + 6, fe, (size_t)k * 2);
          int16_t h = hybrid() ? hand_of(&pos) : 0;
          memcpy(r + 6 + 2 * k, &h, 2);
          side[n++] = pos.side;
        }
        int ws = sc > 0 ? pos.side : 1 - pos.side;
        if (abs(sc) > 2500 && (high == 0 || ws == high_side)) {
          high_side = ws;
          if (++high >= (abs(sc) > MATE_BOUND ? 2 : 8)) {
            res = ws;
            break;
          }
        } else {
          high = 0;
        }
        /* Now and then another move, for variety. */
        if (S->nroot > 1 && ply < 40 && rng64() % 24 == 0) mv = S->rm[rng64() % (uint64_t)(S->nroot < 4 ? S->nroot : 4)].m;
      }
      if (hist_len < 4096) hist[hist_len++] = pos.hash;
      Pos q;
      play(&pos, &mv, &q);
      pos = q;
    }
    if (res == -2) res = -1;
    games++;
    wdl[res == 0 ? 0 : res == -1 ? 1 : 2] += n > 0;
    for (int i = 0; i < n; i++) {
      buf[i][4] = (uint8_t)(int8_t)(res == -1 ? 0 : res == side[i] ? 1 : -1);
      fwrite(buf[i], 1, 6 + 2 * (size_t)buf[i][0] + (buf[i][5] ? 2 : 0), f);
    }
    written += n;
  }
  fclose(f);
  fprintf(stderr, "%s: %lld positions, %lld games, first +%lld =%lld -%lld\n", argv[0], written, games, wdl[0], wdl[1], wdl[2]);
  return 0;
}
