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

/* Writes at place `at` of a text of `size` bytes and returns the place after
 * it; what does not fit is cut, and the place never leaves the text. */
static int append(char *text, size_t size, int at, const char *fmt, ...) {
  if (at < 0 || (size_t)at >= size) return at;
  size_t left = size - (size_t)at;
  va_list ap;
  va_start(ap, fmt);
  int n = vsnprintf(text + at, left, fmt, ap);
  va_end(ap);
  if (n < 0) {
    text[at] = 0;
    return at;
  }
  return (size_t)n < left ? at + n : (int)(size - 1);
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
static volatile int infinite_go = 0;
static volatile int64_t start_ms;
static int64_t soft_ms, hard_ms;
static int64_t max_nodes = 0; /* "go nodes": 0 = no limit */
static int max_depth = 99;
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

#define NO_LIMIT (1LL << 40)

/* Reads "go" limits: movetime, depth, nodes, mate, infinite, ponder or a
 * clock (wtime/btime, winc/binc, movestogo, byoyomi) for the side [white]
 * to move. A clock at or below zero still answers at once; only a bare
 * "go", "infinite" and "ponder" wait for "stop". */
static void parse_go(char *args, int white) {
  static const char *with_value[] = {"movetime", "depth", "nodes", "mate",
                                     "wtime", "btime", "winc", "binc",
                                     "movestogo", "byoyomi"};
  enum { MOVETIME, DEPTH, NODES, MATEIN, WTIME, BTIME, WINC, BINC, MTG, BYO, NV };
  int64_t v[NV];
  int given[NV] = {0};
  int wait = 0;
  for (int i = 0; i < NV; i++) v[i] = 0;
  char *save = NULL;
  for (char *t = next_token(args, &save); t; t = next_token(NULL, &save)) {
    if (!strcmp(t, "infinite") || !strcmp(t, "ponder")) wait = 1;
    for (int i = 0; i < NV; i++)
      if (!strcmp(t, with_value[i])) {
        char *x = next_token(NULL, &save);
        if (x) {
          v[i] = atoll(x);
          given[i] = 1;
        }
        break;
      }
  }
  start_ms = now_ms();
  max_depth = 99;
  max_nodes = given[NODES] ? (v[NODES] > 0 ? v[NODES] : 1) : 0;
  if (given[DEPTH]) max_depth = v[DEPTH] < 1 ? 1 : v[DEPTH] > 99 ? 99 : (int)v[DEPTH];
  if (given[MATEIN]) max_depth = v[MATEIN] < 1 ? 1 : v[MATEIN] > 40 ? 80 : (int)v[MATEIN] * 2;
  soft_ms = hard_ms = NO_LIMIT;
  if (given[MOVETIME]) {
    soft_ms = hard_ms = v[MOVETIME] > 20 ? v[MOVETIME] - 10 : v[MOVETIME];
  } else if (given[WTIME] || given[BTIME] || given[BYO]) {
    int64_t left = v[white ? WTIME : BTIME], inc = v[white ? WINC : BINC];
    int64_t mtg = v[MTG] > 0 ? v[MTG] : 28;
    if (mtg > 60) mtg = 60;
    left -= 15; /* the way to the GUI and back */
    if (left < 1) left = 1;
    if (inc < 0) inc = 0;
    soft_ms = left / mtg + inc * 3 / 4;
    hard_ms = soft_ms * 4;
    int64_t most = mtg == 1 ? left * 8 / 10 : left * 4 / 10;
    if (hard_ms > most) hard_ms = most;
    if (v[BYO] > 0) {
      int64_t b = v[BYO] > 40 ? v[BYO] - 25 : v[BYO] / 2;
      soft_ms += b;
      hard_ms += b;
    }
    if (soft_ms > hard_ms) soft_ms = hard_ms;
  } else if (!max_nodes && !given[DEPTH] && !given[MATEIN]) {
    wait = 1;
  }
  if (soft_ms < 1) soft_ms = 1;
  if (hard_ms < 1) hard_ms = 1;
  infinite_go = wait;
}

/* "ponderhit": the clock starts now. */
static void ponder_hit(void) {
  start_ms = now_ms();
  infinite_go = 0;
}

/* Memory for [mb] MB of [size]-byte entries, a power of two of them; a
 * smaller table when the device does not have that much. */
static void *table_alloc(int64_t mb, size_t size, uint64_t *mask) {
  if (mb < 1) mb = 1;
  if (mb > 4096) mb = 4096;
  uint64_t n = 1;
  while (n * 2 * size <= (uint64_t)mb << 20) n *= 2;
  void *t = NULL;
  while (!(t = calloc(n, size)) && n > 1) n /= 2;
  if (!t) {
    fprintf(stderr, "out of memory\n");
    exit(1);
  }
  *mask = n - 1;
  return t;
}

/* After an answer that was ready early: "infinite" and "ponder" searches
 * hold their bestmove back until "stop" (or "ponderhit"). */
static void hold_answer(void) {
  while (infinite_go && !stop_flag) {
    struct timespec t = {0, 2000000};
    nanosleep(&t, NULL);
  }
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

/* Tabs and runs of blanks become one blank, the line end goes. */
static void squeeze(char *s) {
  char *o = s, *begin = s;
  int blank = 1;
  for (; *s; s++) {
    if (*s == ' ' || *s == '\t' || *s == '\r' || *s == '\n') {
      if (!blank) *o++ = ' ';
      blank = 1;
    } else {
      *o++ = *s;
      blank = 0;
    }
  }
  if (blank && o > begin) o--;
  *o = 0;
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

/* A thread with room for a deep search: the usual stack of a second
 * thread is only 512 KB on macOS and 1 MB on Android and Windows. */
static int big_thread(pthread_t *t, void *(*run)(void *), void *arg) {
  pthread_attr_t a;
  pthread_attr_init(&a);
  pthread_attr_setstacksize(&a, 8 << 20);
  int bad = pthread_create(t, &a, run, arg);
  pthread_attr_destroy(&a);
  return bad ? pthread_create(t, NULL, run, arg) : 0;
}

static void start_search(void) {
  stop_flag = 0;
  searching = 1;
  if (big_thread(&search_thread, search_main, NULL)) {
    searching = 0;
    search_main(NULL);
  }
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
