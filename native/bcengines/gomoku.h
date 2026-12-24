/*
 * The gomoku part of BoardCraft Classics (15 x 15, freestyle: five or
 * more in a row; standard: exactly five).
 *
 * For every empty point, both colours and all four lines the board keeps
 * what a stone there would make (a five, an open four, a four, an open
 * three ...), brought up to date by each move. On top of that: a search
 * for wins by an unbroken chain of fours, one by fours and open threes,
 * and a principal variation
 * search that only looks at the answers a threat leaves.
 *
 * Copyright (C) 2026 Bayram Kotan. GPL-3.0-or-later.
 */
#ifndef BC_GOMOKU_H
#define BC_GOMOKU_H

#define GN 15
#define GCELLS 225
#define GWIN 30000
#define GWIN_BOUND (GWIN - 1000)
#define GPLY 128

/* What a stone on a point makes along one line. */
enum { G_NONE, G_ONE, G_TWO, G_OPEN2, G_THREE, G_OPEN3, G_FOUR, G_OPEN4, G_FIVE };
/* All four lines together. */
enum { GC_NONE, GC_TWO, GC_OPEN2, GC_THREE, GC_OPEN3, GC_OPEN33, GC_FOUR, GC_FOUR3, GC_OPEN4, GC_FIVE, GC_N };

/* Ten neighbours on a line, two bits each (0 empty, 1 own, 2 other or
 * edge): the type of a stone in the middle. One table per rule. */
static uint8_t *g_types[2];
static const int g_dir[4] = {1, GN, GN + 1, GN - 1};
static const int g_dr[4] = {0, 1, 1, 1}, g_dc[4] = {1, 0, 1, -1};

/* The four types of a point in any order: a number for the network. */
#define GF_N 495
static uint16_t g_combo[6561];
static uint8_t g_class_of[6561]; /* the same four types: what they are together */
static const Net *g_net[2]; /* by rule */

typedef struct {
  uint8_t t, d, x, y;
} GWas;

typedef struct {
  int8_t b[GCELLS]; /* 0, 1 black, 2 white */
  int side, stones, std, winner;
  uint32_t code[GCELLS][4]; /* the neighbours: 0, 1 black, 2 white, 3 edge */
  uint8_t type[2][GCELLS][4];
  uint8_t cls[2][GCELLS];
  uint16_t combo[2][GCELLS];
  int16_t shapes[2][GF_N + 1]; /* empty points of each number */
  int count[2][GC_N]; /* empty points of each class */
  int value[2];       /* sum of the shapes on empty points */
  uint8_t near[GCELLS]; /* stones within two points */
  GWas was[GCELLS][40]; /* the shapes each stone changed */
  uint8_t nwas[GCELLS];
  int moves[GCELLS + 1];
  uint64_t hash;
} GBoard;

static uint64_t g_zob[2][GCELLS], g_zob_side;
static const int g_shape_value[9] = {0, 1, 4, 12, 18, 52, 60, 170, 400};
static const int g_order_value[9] = {0, 2, 8, 26, 34, 120, 150, 900, 5000};

static int g_run(uint32_t code, int std) {
  int l = 0, r = 0;
  while (l < 5 && ((code >> (2 * (4 - l))) & 3) == 1) l++;
  while (r < 5 && ((code >> (2 * (5 + r))) & 3) == 1) r++;
  int n = l + r + 1;
  return std ? n == 5 : n >= 5;
}

/* The type of [code] by looking one own stone further at a time. */
static int g_type(uint32_t code, int std) {
  uint8_t *t = &g_types[std][code];
  if (*t != 255) return *t;
  int res = G_NONE;
  if (g_run(code, std)) {
    res = G_FIVE;
  } else {
    int fives = 0, best = -1;
    for (int i = 0; i < 10; i++) {
      if ((code >> (2 * i)) & 3) continue;
      int x = g_type(code | 1u << (2 * i), std);
      if (x == G_FIVE) fives++;
      if (x > best) best = x;
    }
    if (fives >= 2) res = G_OPEN4;
    else if (fives == 1) res = G_FOUR;
    else if (best == G_OPEN4) res = G_OPEN3;
    else if (best == G_FOUR) res = G_THREE;
    else if (best == G_OPEN3) res = G_OPEN2;
    else if (best == G_THREE) res = G_TWO;
    else if (best >= G_TWO) res = G_ONE;
  }
  *t = (uint8_t)res;
  return res;
}

static inline int g_class(const uint8_t *t) {
  int n[9] = {0};
  for (int d = 0; d < 4; d++) n[t[d]]++;
  if (n[G_FIVE]) return GC_FIVE;
  if (n[G_OPEN4] || n[G_FOUR] >= 2) return GC_OPEN4;
  if (n[G_FOUR]) return n[G_OPEN3] ? GC_FOUR3 : GC_FOUR;
  if (n[G_OPEN3]) return n[G_OPEN3] >= 2 ? GC_OPEN33 : GC_OPEN3;
  if (n[G_THREE]) return GC_THREE;
  if (n[G_OPEN2]) return GC_OPEN2;
  return n[G_TWO] ? GC_TWO : GC_NONE;
}

static void g_init(void) {
  for (int c = 0; c < 2; c++)
    for (int s = 0; s < GCELLS; s++) g_zob[c][s] = rng64();
  g_zob_side = rng64();
  int n = 0;
  uint16_t of[6561];
  memset(of, 255, sizeof of);
  for (int x = 0; x < 6561; x++) {
    int t[4] = {x % 9, x / 9 % 9, x / 81 % 9, x / 729};
    for (int i = 0; i < 3; i++)
      for (int j = 0; j < 3 - i; j++)
        if (t[j] < t[j + 1]) {
          int k = t[j];
          t[j] = t[j + 1];
          t[j + 1] = k;
        }
    int y = t[0] + 9 * t[1] + 81 * t[2] + 729 * t[3];
    if (of[y] == 65535) of[y] = (uint16_t)n++;
    g_combo[x] = of[y];
    uint8_t b[4] = {(uint8_t)t[0], (uint8_t)t[1], (uint8_t)t[2], (uint8_t)t[3]};
    g_class_of[x] = (uint8_t)g_class(b);
  }
}

/* The tables, when the game is first played (some milliseconds). */
static void g_prepare(int std) {
  if (g_types[std]) return;
  g_types[std] = malloc(1u << 20);
  if (!g_types[std]) exit(1);
  memset(g_types[std], 255, 1u << 20);
  for (uint32_t c = 0; c < 1u << 20; c++)
    if (!((c & (c >> 1)) & 0x55555)) g_type(c, std); /* no 3s */
}

static inline uint32_t g_view(uint32_t code, int side) {
  uint32_t lo = code & 0x55555, hi = (code >> 1) & 0x55555, edge = lo & hi;
  uint32_t own = (side == 0 ? lo : hi) & ~edge, other = side == 0 ? hi : lo | edge;
  return own | other << 1;
}

static inline void g_count(GBoard *g, int s, int sign) {
  for (int c = 0; c < 2; c++) {
    g->count[c][g->cls[c][s]] += sign;
    g->shapes[c][g->combo[c][s]] += (int16_t)sign;
    for (int d = 0; d < 4; d++) g->value[c] += sign * g_shape_value[g->type[c][s][d]];
  }
}

/* What the four types of a point make together. */
static inline void g_together(GBoard *g, int s) {
  for (int c = 0; c < 2; c++) {
    const uint8_t *t = g->type[c][s];
    int x = t[0] + 9 * t[1] + 81 * t[2] + 729 * t[3];
    g->cls[c][s] = g_class_of[x];
    g->combo[c][s] = g_combo[x];
  }
}

static inline void g_refresh(GBoard *g, int s, int d) {
  for (int c = 0; c < 2; c++) g->type[c][s][d] = g_types[g->std][g_view(g->code[s][d], c)];
  g_together(g, s);
}

static void g_lines(void);
static uint8_t g_nseen[GCELLS];

static void g_setup(GBoard *g, int std) {
  if (!g_nseen[0]) g_lines();
  memset(g, 0, sizeof *g);
  g->std = std;
  g->winner = -1;
  for (int s = 0; s < GCELLS; s++) {
    int r = s / GN, c = s % GN;
    for (int d = 0; d < 4; d++) {
      uint32_t code = 0;
      for (int k = 0; k < 10; k++) {
        int o = k < 5 ? k - 5 : k - 4, rr = r + g_dr[d] * o, cc = c + g_dc[d] * o;
        if (rr < 0 || rr >= GN || cc < 0 || cc >= GN) code |= 3u << (2 * k);
      }
      g->code[s][d] = code;
      g_refresh(g, s, d);
    }
    g_count(g, s, 1);
  }
}

/* The points a stone can be seen from: on the lines through it, up to five
 * steps away; and the points within two steps. */
typedef struct {
  uint8_t t, d, shift;
} GSeen;
static GSeen g_seen[GCELLS][40];
static uint8_t g_close[GCELLS][24], g_nclose[GCELLS];

static void g_lines(void) {
  for (int s = 0; s < GCELLS; s++) {
    int r = s / GN, c = s % GN;
    for (int d = 0; d < 4; d++)
      for (int o = -5; o <= 5; o++) {
        int rr = r + g_dr[d] * o, cc = c + g_dc[d] * o;
        if (!o || rr < 0 || rr >= GN || cc < 0 || cc >= GN) continue;
        /* Seen from there this stone is at -o. */
        int k = -o < 0 ? 5 - o : 4 - o;
        g_seen[s][g_nseen[s]++] = (GSeen){(uint8_t)(rr * GN + cc), (uint8_t)d, (uint8_t)(2 * k)};
      }
    for (int dr = -2; dr <= 2; dr++)
      for (int dc = -2; dc <= 2; dc++) {
        int rr = r + dr, cc = c + dc;
        if ((dr || dc) && rr >= 0 && rr < GN && cc >= 0 && cc < GN) g_close[s][g_nclose[s]++] = (uint8_t)(rr * GN + cc);
      }
  }
}

/* A stone of the side [c] on [s]. Points with a stone keep the shapes
 * they had: stones are taken back in the order they came. What changed is
 * kept for that. */
static void g_put(GBoard *g, int s, int c) {
  const uint8_t *types = g_types[g->std];
  g_count(g, s, -1);
  g->b[s] = (int8_t)(c + 1);
  GWas *w = g->was[g->stones];
  int n = 0;
  for (const GSeen *q = g_seen[s], *end = q + g_nseen[s]; q < end; q++) {
    int t = q->t, d = q->d;
    if (g->b[t]) continue;
    uint32_t code = g->code[t][d] ^= (uint32_t)(c + 1) << q->shift;
    int x = types[g_view(code, 0)], y = types[g_view(code, 1)];
    if (x == g->type[0][t][d] && y == g->type[1][t][d]) continue;
    w[n++] = (GWas){(uint8_t)t, (uint8_t)d, g->type[0][t][d], g->type[1][t][d]};
    g_count(g, t, -1);
    g->type[0][t][d] = (uint8_t)x;
    g->type[1][t][d] = (uint8_t)y;
    g_together(g, t);
    g_count(g, t, 1);
  }
  g->nwas[g->stones++] = (uint8_t)n;
  g->hash ^= g_zob[c][s];
  for (int i = 0; i < g_nclose[s]; i++) g->near[g_close[s][i]]++;
}

/* Takes the last stone back. */
static void g_take(GBoard *g, int s, int c) {
  const GWas *w = g->was[--g->stones];
  for (int i = g->nwas[g->stones] - 1; i >= 0; i--) {
    int t = w[i].t, d = w[i].d;
    g_count(g, t, -1);
    g->type[0][t][d] = w[i].x;
    g->type[1][t][d] = w[i].y;
    g_together(g, t);
    g_count(g, t, 1);
  }
  for (const GSeen *q = g_seen[s], *end = q + g_nseen[s]; q < end; q++)
    if (!g->b[q->t]) g->code[q->t][q->d] ^= (uint32_t)(c + 1) << q->shift;
  g->b[s] = 0;
  g_count(g, s, 1);
  g->hash ^= g_zob[c][s];
  for (int i = 0; i < g_nclose[s]; i++) g->near[g_close[s][i]]--;
}

static inline void g_play(GBoard *g, int s) {
  if (g->cls[g->side][s] == GC_FIVE) g->winner = g->side;
  g->moves[g->stones] = s;
  g_put(g, s, g->side);
  g->side ^= 1;
  g->hash ^= g_zob_side;
}
static inline void g_undo(GBoard *g) {
  g->side ^= 1;
  g->hash ^= g_zob_side;
  g_take(g, g->moves[g->stones - 1], g->side);
  g->winner = -1;
}

static inline int g_find(const GBoard *g, int c, int cls) {
  for (int s = 0; s < GCELLS; s++)
    if (!g->b[s] && g->cls[c][s] == cls) return s;
  return -1;
}

/* ------------------------------------------------- wins by fours only */

typedef struct {
  uint64_t key;
  int32_t score;
  int16_t move;
  int8_t depth;
  uint8_t flag;
} GTT;
static GTT *g_tt = NULL;
/* The key is stored xored with the rest, so an entry torn by two threads
 * does not match. */
static inline uint64_t g_rest(const GTT *e) {
  uint64_t x;
  memcpy(&x, (const char *)e + 8, 8);
  return x;
}
static uint64_t g_tt_mask;
static uint64_t *g_vcf_tt = NULL; /* positions without such a win */
#define G_VCF_SIZE (1u << 18)

/* What one searching thread keeps for itself. */
typedef struct {
  int id;
  int64_t g_nodes, g_vcf_left, g_vct_left;
  int g_history[2][GCELLS];
  int g_killer[GPLY + 4][2];
  int g_pv[GPLY + 2][GPLY + 2], g_pv_len[GPLY + 2];
  int g_skip[8], g_nskip;
} GSearch;
static int64_t g_all_nodes(void);

static inline int g_tick(GSearch *S) {
  if (stop_flag) return 1;
  S->g_nodes++;
  if (max_nodes && S->g_nodes >= max_nodes) stop_flag = 1;
  else if ((S->g_nodes & 511) == 0) time_up();
  return stop_flag;
}

/* The plies to a win of the side to move by fours, 0 when there is none
 * (or it is not found within the effort left). [first]: the winning move. */
static int g_vcf(GSearch *S, GBoard *g, int ply, int *first) {
  int me = g->side, you = 1 - me;
  if (g->count[me][GC_FIVE]) {
    *first = g_find(g, me, GC_FIVE);
    return 1;
  }
  int fives = g->count[you][GC_FIVE], must = -1;
  if (fives >= 2) return 0;
  if (fives) {
    must = g_find(g, you, GC_FIVE);
    if (g->cls[me][must] < GC_FOUR) return 0;
  } else if (g->count[me][GC_OPEN4]) {
    /* Two fives at once (the other side has no five to answer with). */
    *first = g_find(g, me, GC_OPEN4);
    return 3;
  }
  if (!(g->count[me][GC_FOUR] + g->count[me][GC_FOUR3] + g->count[me][GC_OPEN4])) return 0;
  if (ply >= 40 || --S->g_vcf_left < 0 || g_tick(S)) return 0;
  uint64_t *seen = &g_vcf_tt[(g->hash >> 3) & (G_VCF_SIZE - 1)];
  if (*seen == g->hash) return 0;
  int list[GCELLS], n = 0;
  for (int pass = 0; pass < 2; pass++)
    for (int s = 0; s < GCELLS; s++) {
      if (g->b[s] || (must >= 0 && s != must)) continue;
      int c = g->cls[me][s];
      if (pass == 0 ? c == GC_FOUR3 || c == GC_OPEN4 : c == GC_FOUR) list[n++] = s;
    }
  int res = 0;
  for (int i = 0; i < n && !res; i++) {
    g_play(g, list[i]);
    int threats = g->count[me][GC_FIVE];
    if (g->count[you][GC_FIVE] == 0 && threats >= 2) {
      res = 3;
    } else if (g->count[you][GC_FIVE] == 0 && threats == 1) {
      int reply = g_find(g, me, GC_FIVE), x;
      g_play(g, reply);
      int k = g_vcf(S, g, ply + 2, &x);
      g_undo(g);
      if (k) res = k + 2;
    }
    g_undo(g);
    if (res) *first = list[i];
    if (stop_flag || S->g_vcf_left < 0) return res;
  }
  if (!res) *seen = g->hash;
  return res;
}

/* ------------------------------------------- wins by fours and threes */

/* The same with open threes: after each of them the other side may only
 * spoil it or make a four of its own, and every such answer has to lose.
 * [left] is the number of threes still allowed on a line. */
typedef struct {
  uint32_t key;
  int8_t left; /* searched with so many threes ... */
  uint8_t win; /* ... 0: no win, else its length */
  uint8_t move;
} GVct;
static GVct *g_vct_tt = NULL;
#define G_VCT_SIZE (1u << 18)
static int g_vct(GSearch *S, GBoard *g, int left, int ply, int *first);

/* The attacker has just moved; plies until every answer has lost, or 0. */
static int g_vct_answers(GSearch *S, GBoard *g, int left, int ply) {
  int you = g->side, me = 1 - you; /* [me] attacks */
  if (g->count[you][GC_FIVE]) return 0;
  int fives = g->count[me][GC_FIVE];
  if (fives >= 2) return 2;
  int list[GCELLS], n = 0;
  if (fives) {
    list[n++] = g_find(g, me, GC_FIVE);
  } else {
    if (!g->count[me][GC_OPEN4]) return 0; /* no threat (any more) */
    /* Their own fours first: they refute most. */
    for (int pass = 0; pass < 2; pass++)
      for (int s = 0; s < GCELLS; s++) {
        if (g->b[s]) continue;
        int four = g->cls[you][s] >= GC_FOUR;
        if (pass == 0 ? four : !four && g->cls[me][s] >= GC_FOUR) list[n++] = s;
      }
  }
  int worst = 0;
  for (int i = 0; i < n; i++) {
    int x;
    g_play(g, list[i]);
    int k = g_vct(S, g, left, ply + 1, &x);
    g_undo(g);
    if (!k) return 0;
    if (k > worst) worst = k;
  }
  return worst + 1;
}

static int g_vct(GSearch *S, GBoard *g, int left, int ply, int *first) {
  int me = g->side, you = 1 - me;
  int64_t keep = S->g_vcf_left;
  S->g_vcf_left = 60;
  int k = g_vcf(S, g, 0, first);
  S->g_vct_left -= 60 - (S->g_vcf_left < 0 ? 0 : S->g_vcf_left);
  S->g_vcf_left = keep;
  if (k || left <= 0 || stop_flag) return k;
  int fives = g->count[you][GC_FIVE];
  if (fives >= 2 || ply >= 40 || --S->g_vct_left < 0 || g_tick(S)) return 0;
  uint32_t key = (uint32_t)(g->hash >> 32) ^ (uint32_t)g->hash;
  GVct *slot = &g_vct_tt[(g->hash >> 7) & (G_VCT_SIZE - 1)], entry = *slot;
  const GVct *e = &entry;
  if (e->key == key) {
    if (e->win) {
      *first = e->move;
      return e->win;
    }
    if (e->left >= left) return 0;
  }
  int list[GCELLS], n = 0, res = 0, mv = 0;
  if (fives) {
    list[n++] = g_find(g, you, GC_FIVE);
  } else {
    /* When they threaten an open four themselves only fours will do. */
    int least = g->count[you][GC_OPEN4] ? GC_FOUR : GC_OPEN3;
    static const uint8_t order[5] = {GC_FOUR3, GC_OPEN33, GC_FOUR, GC_OPEN3, 0};
    for (int pass = 0; pass < 4; pass++)
      if (order[pass] >= least && g->count[me][order[pass]])
        for (int s = 0; s < GCELLS; s++)
          if (!g->b[s] && g->cls[me][s] == order[pass]) list[n++] = s;
  }
  for (int i = 0; i < n && !res; i++) {
    /* A four or a forced answer costs nothing, a three one of the threes. */
    int cost = !fives && g->cls[me][list[i]] < GC_FOUR;
    g_play(g, list[i]);
    int a = g_vct_answers(S, g, left - cost, ply + 1);
    g_undo(g);
    if (a) {
      res = a + 1;
      mv = list[i];
    }
    if (stop_flag || S->g_vct_left < 0) break;
  }
  if (res || (!stop_flag && S->g_vct_left >= 0)) *slot = (GVct){key, (int8_t)left, (uint8_t)(res > 250 ? 250 : res), (uint8_t)mv};
  if (res) *first = mv;
  return res;
}

/* Deeper and deeper within [effort] positions. */
static int g_threats(GSearch *S, GBoard *g, int most, int64_t effort, int *first) {
  int me = g->side;
  if (g->count[1 - me][GC_FIVE] >= 2) return 0;
  if (!(g->count[me][GC_OPEN3] + g->count[me][GC_OPEN33] + g->count[me][GC_FOUR] + g->count[me][GC_FOUR3])) return 0;
  S->g_vct_left = effort;
  for (int left = 1; left <= most; left++) {
    int k = g_vct(S, g, left, 0, first);
    if (k) return k;
    if (S->g_vct_left < 0 || stop_flag) return 0;
  }
  return 0;
}

/* -------------------------------------------------------------- search */

/* From this depth on wins by threes and fours are looked for first. */
#define G_VCT_FROM 5

/* What the network adds to the evaluation by hand: it was trained on the
 * shapes that stones would make on the empty points, for both sides. */
#define GNET_BODY                                                             \
  int H = net->hidden;                                                        \
  int16_t acc[NET_MAX_HIDDEN] __attribute__((aligned(64)));                   \
  memcpy(acc, net->bias, sizeof(int16_t) * (size_t)H);                        \
  for (int p = 0; p < 2; p++) {                                               \
    const int16_t *cnt = g->shapes[p ? 1 - g->side : g->side];                \
    for (int k = GF_FIRST; k < GF_N; k++) {                                   \
      int16_t m = cnt[k];                                                     \
      if (!m) continue;                                                       \
      const int16_t *w = net->in + (size_t)(p * GF_N + k) * (size_t)H;        \
      for (int i = 0; i < H; i++) acc[i] = (int16_t)(acc[i] + m * w[i]);      \
    }                                                                         \
  }                                                                           \
  int bucket = g_bucket(g);                                                   \
  const int16_t *o = net->out + bucket * H;                                   \
  int32_t sum = 0;                                                            \
  for (int i = 0; i < H; i++) {                                               \
    int16_t v = acc[i] < 0 ? 0 : acc[i] > NET_QA ? NET_QA : acc[i];           \
    int16_t vw = (int16_t)(v * o[i]);                                         \
    sum += (int32_t)vw * v;                                                   \
  }                                                                           \
  return (int)(((int64_t)sum / NET_QA + net->out_bias[bucket]) * NET_SCALE /  \
               (NET_QA * NET_QB));

/* Number 0 is "nothing in any direction". */
#define GF_FIRST 1
static inline int g_bucket(const GBoard *g) {
  int b = g->stones / 8;
  return b > 7 ? 7 : b;
}
static int g_net_plain(const Net *net, const GBoard *g) { GNET_BODY }
#if defined(__x86_64__) && defined(__GNUC__)
__attribute__((target("avx2")))
static int g_net_avx2(const Net *net, const GBoard *g) { GNET_BODY }
#endif
static int (*g_net_eval)(const Net *net, const GBoard *g) = g_net_plain;

static int g_by_hand(const GBoard *g) {
  int me = g->side, you = 1 - me;
  int v = (g->value[me] * 23 - g->value[you] * 20) / 20 + 20;
  /* Points that make two threats at once decide games. */
  v += 160 * (g->count[me][GC_FOUR3] > 0) + 70 * (g->count[me][GC_OPEN33] > 0);
  v -= 70 * (g->count[you][GC_FOUR3] > 0) + 35 * (g->count[you][GC_OPEN33] > 0);
  v += 12 * (g->count[me][GC_FOUR] - g->count[you][GC_FOUR]);
  return v > 12000 ? 12000 : v < -12000 ? -12000 : v;
}

static int g_evaluate(const GBoard *g) {
  const Net *net = g_net[g->std];
  int v = g_by_hand(g);
  if (net) v += g_net_eval(net, g); /* none yet: it did not play better */
  return v > 12000 ? 12000 : v < -12000 ? -12000 : v;
}

/* The moves worth reading, best first; the number of them. */
static int g_moves(GSearch *S, const GBoard *g, int ply, int ttm, int *out, int wide) {
  int me = g->side, you = 1 - me, n = 0;
  int sc[GCELLS];
  if (!g->stones) {
    out[0] = GCELLS / 2;
    return 1;
  }
  if (g->count[me][GC_FIVE]) {
    out[0] = g_find(g, me, GC_FIVE);
    return 1;
  }
  if (g->count[you][GC_FIVE]) {
    out[0] = g_find(g, you, GC_FIVE);
    return 1;
  }
  /* The other side is about to make an open four: spoil it or make fours. */
  int danger = g->count[you][GC_OPEN4] > 0;
  for (int s = 0; s < GCELLS; s++) {
    if (g->b[s] || (!g->near[s] && s != ttm)) continue;
    int a = g->cls[me][s], b = g->cls[you][s];
    if (danger && a < GC_FOUR && b < GC_FOUR) continue;
    int v = 0;
    for (int d = 0; d < 4; d++) v += 2 * g_order_value[g->type[me][s][d]] + g_order_value[g->type[you][s][d]];
    if (a == GC_OPEN4) v += 100000;
    else if (a == GC_FOUR3) v += 20000;
    else if (a == GC_OPEN33) v += 3000;
    if (b == GC_OPEN4) v += 8000;
    else if (b == GC_FOUR3) v += 2500;
    else if (b == GC_OPEN33) v += 800;
    v = v * 8 + S->g_history[me][s] / 64;
    if (s == ttm) v += 1 << 28;
    if (ply < GPLY && (s == S->g_killer[ply][0] || s == S->g_killer[ply][1])) v += 1200;
    int i = n++;
    while (i > 0 && sc[i - 1] < v) {
      sc[i] = sc[i - 1];
      out[i] = out[i - 1];
      i--;
    }
    sc[i] = v;
    out[i] = s;
  }
  if (!danger && n > wide) n = wide;
  return n;
}

static int g_search(GSearch *S, GBoard *g, int depth, int alpha, int beta, int ply) {
  S->g_pv_len[ply] = ply;
  if (g_tick(S)) return 0;
  if (g->winner >= 0) return -GWIN + ply;
  if (g->stones == GCELLS) return 0;
  int me = g->side, you = 1 - me;
  if (g->count[me][GC_FIVE]) {
    S->g_pv[ply][ply] = g_find(g, me, GC_FIVE);
    S->g_pv_len[ply] = ply + 1;
    return GWIN - ply - 1;
  }
  int forced = g->count[you][GC_FIVE];
  if (forced >= 2 && ply > 0) return -GWIN + ply + 2;
  if (!forced && g->count[me][GC_OPEN4] && ply > 0) return GWIN - ply - 3;
  if (ply >= GPLY - 2) return g_evaluate(g);
  /* No line from here can beat a shorter win already found. */
  if (ply > 0) {
    if (alpha < -GWIN + ply) alpha = -GWIN + ply;
    if (beta > GWIN - ply - 1) beta = GWIN - ply - 1;
    if (alpha >= beta) return alpha;
  }
  int pvn = beta - alpha > 1, leaf = depth <= 0;
  if (leaf) {
    if (forced) depth = 1; /* one answer: read on */
    else {
      int x;
      S->g_vcf_left = 120;
      int k = g_vcf(S, g, 0, &x);
      if (stop_flag) return 0;
      if (k) {
        S->g_pv[ply][ply] = x;
        S->g_pv_len[ply] = ply + 1;
        return GWIN - ply - k;
      }
      return g_evaluate(g);
    }
  }
  GTT *slot = &g_tt[g->hash & g_tt_mask], entry = *slot;
  const GTT *e = &entry;
  int ttm = -1, known = (e->key ^ g_rest(e)) == g->hash;
  if (known) {
    ttm = e->move;
    if (ply > 0 && e->depth >= depth) {
      int s = e->score > GWIN_BOUND ? e->score - ply : e->score < -GWIN_BOUND ? e->score + ply : e->score;
      if ((e->flag == 3 && !pvn) || (e->flag == 2 && s >= beta) || (e->flag == 1 && s <= alpha)) return s;
    }
  }
  if (ply > 0 && !forced && depth >= 2) {
    int x;
    S->g_vcf_left = depth >= 6 ? 2500 : depth >= 4 ? 700 : 250;
    int k = g_vcf(S, g, 0, &x);
    if (stop_flag) return 0;
    if (k) {
      S->g_pv[ply][ply] = x;
      S->g_pv_len[ply] = ply + 1;
      return GWIN - ply - k;
    }
    if (depth >= G_VCT_FROM && !known) {
      k = g_threats(S, g, depth >= 6 ? 4 : 3, 60 * (depth - G_VCT_FROM + 1), &x);
      if (stop_flag) return 0;
      if (k) {
        S->g_pv[ply][ply] = x;
        S->g_pv_len[ply] = ply + 1;
        return GWIN - ply - k;
      }
    }
  }
  int danger = g->count[you][GC_OPEN4] > 0;
  int ev = forced || danger ? -GWIN : g_evaluate(g);
  if (!pvn && !forced && !danger && depth <= 4 && ev - 110 * depth >= beta && beta > -GWIN_BOUND) return ev;
  int list[GCELLS], n = g_moves(S, g, ply, ttm, list, ply == 0 ? 60 : depth >= 6 ? 30 : 18);
  int best = -GWIN * 2, bm = -1, a0 = alpha;
  for (int i = 0; i < n; i++) {
    int s = list[i];
    if (ply == 0) {
      int skip = 0;
      for (int x = 0; x < S->g_nskip; x++) skip |= S->g_skip[x] == s;
      if (skip) continue;
    }
    int mine = g->cls[me][s], theirs = g->cls[you][s];
    int quiet = mine < GC_OPEN3 && theirs < GC_OPEN3 && !forced && !danger;
    if (!pvn && quiet && ply > 0 && best > -GWIN_BOUND) {
      if (depth <= 3 && bm >= 0 && i >= 6 + 4 * depth) continue;
      if (depth <= 3 && ev + 90 * depth + 60 <= alpha) {
        if (best < ev) best = ev;
        continue;
      }
    }
    g_play(g, s);
    int nd = depth - 1, v;
    /* The one answer to a four costs no depth, except at the horizon: there
       chains of fours would never end (g_vcf reads those). */
    if (forced && !leaf) nd++;
    if (bm < 0) {
      v = -g_search(S, g, nd, -beta, -alpha, ply + 1);
    } else {
      int r = 0;
      if (depth >= 3 && i >= 3 && quiet) r = 1 + (i >= 7) + (i >= 15) + (depth >= 6 && i >= 10) - pvn;
      if (r < 0) r = 0;
      v = -g_search(S, g, nd - r, -alpha - 1, -alpha, ply + 1);
      if (r && v > alpha && !stop_flag) v = -g_search(S, g, nd, -alpha - 1, -alpha, ply + 1);
      if (v > alpha && v < beta && !stop_flag) v = -g_search(S, g, nd, -beta, -alpha, ply + 1);
    }
    g_undo(g);
    if (stop_flag) return 0;
    if (v > best || bm < 0) {
      if (v > best) best = v;
      bm = s;
      if (v > alpha || ply == 0) {
        S->g_pv[ply][ply] = s;
        for (int x = ply + 1; x < S->g_pv_len[ply + 1]; x++) S->g_pv[ply][x] = S->g_pv[ply + 1][x];
        S->g_pv_len[ply] = S->g_pv_len[ply + 1] > ply + 1 ? S->g_pv_len[ply + 1] : ply + 1;
      }
    }
    if (v > alpha) alpha = v;
    if (alpha >= beta) {
      if (quiet) {
        if (S->g_killer[ply][0] != s) S->g_killer[ply][1] = S->g_killer[ply][0], S->g_killer[ply][0] = s;
        S->g_history[me][s] += depth * depth * 16;
        for (int x = 0; x < i; x++) S->g_history[me][list[x]] -= depth * depth * 4;
        if (S->g_history[me][s] > 60000)
          for (int c = 0; c < 2; c++)
            for (int x = 0; x < GCELLS; x++) S->g_history[c][x] /= 2;
      }
      break;
    }
  }
  if (bm < 0 && ply == 0) return -GWIN * 2; /* every move reported */
  if (bm < 0 && best == -GWIN * 2) return danger ? -GWIN + ply + 4 : ev;
  if (!(ply == 0 && S->g_nskip)) {
    entry.move = (int16_t)bm;
    entry.depth = (int8_t)(depth > 120 ? 120 : depth);
    entry.score = best > GWIN_BOUND ? best + ply : best < -GWIN_BOUND ? best - ply : best;
    entry.flag = best >= beta ? 2 : best <= a0 ? 1 : 3;
    entry.key = g->hash ^ g_rest(&entry);
    *slot = entry;
  }
  return best;
}

static void g_tables(int mb) {
  free(g_tt);
  g_tt = table_alloc(mb, sizeof(GTT), &g_tt_mask);
  if (!g_vcf_tt) g_vcf_tt = calloc(G_VCF_SIZE, sizeof(uint64_t));
  if (!g_vct_tt) g_vct_tt = calloc(G_VCT_SIZE, sizeof(GVct));
  if (!g_vcf_tt || !g_vct_tt) exit(1);
}
static void g_clear(void) {
  if (!g_tt) return;
  memset(g_tt, 0, (g_tt_mask + 1) * sizeof(GTT));
  memset(g_vcf_tt, 0, G_VCF_SIZE * sizeof(uint64_t));
  memset(g_vct_tt, 0, G_VCT_SIZE * sizeof(GVct));
}

typedef struct {
  int move, score;
} GLineOut;

static void g_info(GSearch *S, int depth, int k, int score, int len) {
  char sc[32], text[1024];
  int o = 0;
  text[0] = 0;
  if (score > GWIN_BOUND) snprintf(sc, sizeof sc, "mate %d", (GWIN - score + 1) / 2);
  else if (score < -GWIN_BOUND) snprintf(sc, sizeof sc, "mate -%d", (GWIN + score + 1) / 2);
  else snprintf(sc, sizeof sc, "cp %d", score);
  for (int i = 0; i < len && o < 1000; i++) o += snprintf(text + o, sizeof text - (size_t)o, " -1-%d", S->g_pv[0][i]);
  int64_t ms = now_ms() - start_ms, all = g_all_nodes();
  say("info depth %d multipv %d score %s nodes %lld nps %lld time %lld pv%s", depth, k, sc, (long long)all,
      (long long)(ms > 0 ? all * 1000 / ms : all), (long long)ms, text);
}

/* Iterative deepening; the best lines into [out], their number back. */
static int g_think(GSearch *S, GBoard *g, int lines, int cap, int show, GLineOut *out) {
  int got = 0;
  S->g_nodes = 0;
  S->g_nskip = 0;
  memset(S->g_killer, 255, sizeof S->g_killer);
  for (int c = 0; c < 2; c++)
    for (int s = 0; s < GCELLS; s++) S->g_history[c][s] /= 4;
  int first;
  /* A win by fours comes before everything else. */
  if (lines == 1 && cap > 3 && g->stones && !S->id) {
    S->g_vcf_left = 200000;
    int64_t keep = max_nodes;
    int k = g_vcf(S, g, 0, &first);
    max_nodes = keep;
    /* Then by threes and fours, for a part of the time. */
    if (!k && !stop_flag) {
      int64_t part = soft_ms < 20000 ? soft_ms * 25 : 500000;
      k = g_threats(S, g, 8, part < 300 ? 300 : part, &first);
    }
    if (k) {
      out[0] = (GLineOut){first, GWIN - k};
      S->g_pv[0][0] = first;
      if (show) g_info(S, k, 1, GWIN - k, 1);
      return 1;
    }
  }
  /* Helper threads start a step apart, so they are not all alike. */
  for (int depth = 1 + (S->id & 1); depth <= cap; depth++) {
    S->g_nskip = 0;
    GLineOut now[8];
    int k;
    for (k = 0; k < lines; k++) {
      int v = 0, prev = k < got ? out[k].score : 0, d = 40, lo = -GWIN * 2, hi = GWIN * 2;
      if (depth >= 4 && k < got && abs(prev) < GWIN_BOUND) lo = prev - d, hi = prev + d;
      for (;;) {
        S->g_pv_len[0] = 0;
        v = g_search(S, g, depth, lo, hi, 0);
        if (stop_flag) break;
        d *= 3;
        if (v <= lo && lo > -GWIN * 2) lo = d > 1500 ? -GWIN * 2 : v - d;
        else if (v >= hi && hi < GWIN * 2) hi = d > 1500 ? GWIN * 2 : v + d;
        else break;
      }
      if (stop_flag || !S->g_pv_len[0]) break;
      now[k] = (GLineOut){S->g_pv[0][0], v};
      S->g_skip[S->g_nskip++] = S->g_pv[0][0];
      if (show && k < show) g_info(S, depth, k + 1, v, S->g_pv_len[0]);
    }
    if (stop_flag) break;
    if (!k) break;
    memcpy(out, now, sizeof(GLineOut) * (size_t)k);
    got = k;
    if (abs(out[0].score) > GWIN_BOUND && lines == 1) break;
    if (!infinite_go && now_ms() - start_ms > soft_ms * 55 / 100) break;
  }
  return got;
}

#endif
