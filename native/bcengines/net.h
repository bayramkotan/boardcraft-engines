/*
 * The small neural networks of BoardCraft's own engines: one hidden layer
 * over the pieces on the board, seen from the side to move, and one output
 * per phase of the game (by the number of pieces). They were trained on
 * the engines' own games with tool/train/bctrain.c; the weights are the
 * nets/<game>.h files.
 *
 * score = SCALE * sum(crelu(hidden)^2 * out) / (QA * QA * QB)
 *
 * Copyright (C) 2026 Bayram Kotan. GPL-3.0-or-later.
 */
#ifndef BC_NET_H
#define BC_NET_H

#include <stdint.h>
#include <string.h>

#define NET_QA 255
#define NET_QB 64
#define NET_SCALE 400
#define NET_MAX_HIDDEN 128
#define NET_BUCKETS 8

typedef struct {
  int inputs, hidden;
  const int16_t *in;   /* [inputs][hidden] */
  const int16_t *bias; /* [hidden] */
  const int16_t *out;  /* [NET_BUCKETS][hidden] */
  const int32_t *out_bias;
} Net;

/* The loops are plain C; on x86 a second copy is compiled for AVX2 and
 * chosen when the processor has it. */
#define NET_BODY                                                              \
  int H = net->hidden;                                                        \
  int16_t acc[NET_MAX_HIDDEN] __attribute__((aligned(64)));                   \
  memcpy(acc, net->bias, sizeof(int16_t) * (size_t)H);                        \
  for (int k = 0; k < n; k++) {                                               \
    const int16_t *w = net->in + (size_t)f[k] * (size_t)H;                    \
    for (int i = 0; i < H; i++) acc[i] = (int16_t)(acc[i] + w[i]);            \
  }                                                                           \
  const int16_t *o = net->out + bucket * H;                                   \
  int32_t sum = 0;                                                            \
  for (int i = 0; i < H; i++) {                                               \
    int16_t v = acc[i] < 0 ? 0 : acc[i] > NET_QA ? NET_QA : acc[i];           \
    int16_t vw = (int16_t)(v * o[i]);                                         \
    sum += (int32_t)vw * v;                                                   \
  }                                                                           \
  return (int)(((int64_t)sum / NET_QA + net->out_bias[bucket]) * NET_SCALE /  \
               (NET_QA * NET_QB));

typedef int (*NetFn)(const Net *net, const uint16_t *f, int n, int bucket);

static int net_plain(const Net *net, const uint16_t *f, int n, int bucket) { NET_BODY }

#if defined(__x86_64__) && defined(__GNUC__)
__attribute__((target("avx2")))
static int net_avx2(const Net *net, const uint16_t *f, int n, int bucket) { NET_BODY }
#endif

static NetFn net_eval = net_plain;

/* Once at the start. */
static void net_init(void) {
#if defined(__x86_64__) && defined(__GNUC__)
  __builtin_cpu_init();
  if (__builtin_cpu_supports("avx2")) net_eval = net_avx2;
#endif
}

#endif
