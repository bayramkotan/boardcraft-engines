/*
 * BoardCraft Engines' own engines: what the mancala and the shatranj
 * engine share. A UCI style loop: the main thread reads commands, the
 * search runs in a second thread and stops when "stop" comes or its time
 * is up.
 *
 * Copyright (C) 2026 Bayram Kotan. GPL-3.0-or-later.
 */
#ifndef BC_COMMON_H
#define BC_COMMON_H

#include <pthread.h>
#include <stdarg.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

/* strtok_r is not in every C library (MinGW): a small one of our own. */
static char *next_token(char *s, char **save) {
  char *p = s ? s : *save;
  if (!p) return NULL;
  while (*p == ' ' || *p == '\t' || *p == '\r' || *p == '\n') p++;
  if (!*p) {
    *save = p;
    return NULL;
  }
  char *start = p;
  while (*p && *p != ' ' && *p != '\t' && *p != '\r' && *p != '\n') p++;
  if (*p) *p++ = 0;
  *save = p;
  return start;
}

static pthread_mutex_t out_lock = PTHREAD_MUTEX_INITIALIZER;

/* One line to the GUI, flushed at once (pipes are not line buffered). */
static void say(const char *fmt, ...) {
  va_list ap;
  pthread_mutex_lock(&out_lock);
  va_start(ap, fmt);
  vprintf(fmt, ap);
  va_end(ap);
  putchar('\n');
  fflush(stdout);
  pthread_mutex_unlock(&out_lock);
}

static int64_t now_ms(void) {
  struct timespec t;
  clock_gettime(CLOCK_MONOTONIC, &t);
  return (int64_t)t.tv_sec * 1000 + t.tv_nsec / 1000000;
}

/* xorshift64*: Zobrist keys and the weak levels' noise. */
static uint64_t rng_state = 0x9E3779B97F4A7C15ULL;
static uint64_t rng64(void) {
  uint64_t x = rng_state;
  x ^= x >> 12;
  x ^= x << 25;
  x ^= x >> 27;
  rng_state = x;
  return x * 0x2545F4914F6CDD1DULL;
}

/* The search thread and its limits. */
static volatile int stop_flag = 0;
static int64_t start_ms, soft_ms, hard_ms;
static int max_depth = 99;
static int infinite_go = 0;
static pthread_t search_thread;
static int searching = 0;

static int time_up(void) {
  if (stop_flag) return 1;
  if (infinite_go) return 0;
  if (now_ms() - start_ms >= hard_ms) {
    stop_flag = 1;
    return 1;
  }
  return 0;
}

/* Reads "go" limits: movetime, depth, infinite or a clock (wtime/btime,
 * winc/binc, movestogo) for the side [white] to move. */
static void parse_go(char *args, int white) {
  int64_t movetime = -1, wtime = -1, btime = -1, winc = 0, binc = 0;
  int mtg = 30;
  max_depth = 99;
  infinite_go = 0;
  char *save = NULL;
  for (char *t = next_token(args, &save); t;
       t = next_token(NULL, &save)) {
    char *v;
    if (!strcmp(t, "infinite")) infinite_go = 1;
    else if (!strcmp(t, "ponder")) infinite_go = 1;
    else if ((v = next_token(NULL, &save)) == NULL) break;
    else if (!strcmp(t, "movetime")) movetime = atoll(v);
    else if (!strcmp(t, "depth")) max_depth = atoi(v);
    else if (!strcmp(t, "wtime")) wtime = atoll(v);
    else if (!strcmp(t, "btime")) btime = atoll(v);
    else if (!strcmp(t, "winc")) winc = atoll(v);
    else if (!strcmp(t, "binc")) binc = atoll(v);
    else if (!strcmp(t, "movestogo")) mtg = atoi(v) > 0 ? atoi(v) : 30;
  }
  start_ms = now_ms();
  if (movetime >= 0) {
    soft_ms = hard_ms = movetime > 20 ? movetime - 10 : movetime;
  } else if ((white ? wtime : btime) > 0) {
    int64_t left = white ? wtime : btime, inc = white ? winc : binc;
    soft_ms = left / mtg + inc * 3 / 4;
    hard_ms = soft_ms * 3;
    if (hard_ms > left / 3) hard_ms = left / 3;
    if (soft_ms > hard_ms) soft_ms = hard_ms;
  } else if (max_depth < 99) {
    soft_ms = hard_ms = 1LL << 40;
  } else {
    infinite_go = 1;
    soft_ms = hard_ms = 1LL << 40;
  }
  if (soft_ms < 1) soft_ms = hard_ms = 1;
}

/* "setoption name X Y value Z": the name and the value, or 0. */
static int parse_setoption(char *line, char *name, size_t nn, char *value,
                           size_t vn) {
  char *n = strstr(line, "name ");
  if (!n) return 0;
  n += 5;
  char *v = strstr(n, " value ");
  size_t len = v ? (size_t)(v - n) : strlen(n);
  while (len && (n[len - 1] == ' ' || n[len - 1] == '\n' || n[len - 1] == '\r'))
    len--;
  if (len >= nn) len = nn - 1;
  memcpy(name, n, len);
  name[len] = 0;
  value[0] = 0;
  if (v) {
    v += 7;
    size_t l = strcspn(v, "\r\n");
    if (l >= vn) l = vn - 1;
    memcpy(value, v, l);
    value[l] = 0;
    while (l && value[l - 1] == ' ') value[--l] = 0;
  }
  return 1;
}

static int ieq(const char *a, const char *b) {
  for (; *a && *b; a++, b++) {
    int x = *a, y = *b;
    if (x >= 'A' && x <= 'Z') x += 32;
    if (y >= 'A' && y <= 'Z') y += 32;
    if (x != y) return 0;
  }
  return *a == *b;
}

static void *search_main(void *arg);

static void start_search(void) {
  stop_flag = 0;
  searching = 1;
  pthread_create(&search_thread, NULL, search_main, NULL);
}

static void wait_search(void) {
  if (!searching) return;
  pthread_join(search_thread, NULL);
  searching = 0;
}

static void stop_search(void) {
  stop_flag = 1;
  wait_search();
}

#endif
