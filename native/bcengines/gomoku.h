/*
 * The gomoku part of BoardCraft Classics (15 x 15, freestyle: five or
 * more in a row; standard: exactly five).
 *
 * For every empty point, both colours and all four lines the board keeps
 * what a stone there would make (a five, an open four, a four, an open
 * three ...), brought up to date by each move. On top of that: a search
 * for wins by an unbroken chain of fours, and a principal variation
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

typedef struct {
  int8_t b[GCELLS]; /* 0, 1 black, 2 white */
  int side, stones, std, winner;
  uint32_t code[GCELLS][4]; /* the neighbours: 0, 1 black, 2 white, 3 edge */
  uint8_t type[2][GCELLS][4];
  uint8_t cls[2][GCELLS];
  int count[2][GC_N]; /* empty points of each class */
  int value[2];       /* sum of the shapes on empty points */
  int near[GCELLS];   /* stones within two points */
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

static void g_init(void) {
  for (int c = 0; c < 2; c++)
    for (int s = 0; s < GCELLS; s++) g_zob[c][s] = rng64();
  g_zob_side = rng64();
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

static inline void g_count(GBoard *g, int s, int sign) {
  for (int c = 0; c < 2; c++) {
    g->count[c][g->cls[c][s]] += sign;
    for (int d = 0; d < 4; d++) g->value[c] += sign * g_shape_value[g->type[c][s][d]];
  }
}

static inline void g_refresh(GBoard *g, int s, int d) {
  for (int c = 0; c < 2; c++) {
    g->type[c][s][d] = g_types[g->std][g_view(g->code[s][d], c)];
    g->cls[c][s] = (uint8_t)g_class(g->type[c][s]);
  }
}

static void g_setup(GBoard *g, int std) {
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

/* Puts ([on] 1) or takes back a stone of the side [c] on [s]. */
static void g_change(GBoard *g, int s, int c, int on) {
  int r = s / GN, cc = s % GN;
  if (on) {
    g_count(g, s, -1);
    g->b[s] = (int8_t)(c + 1);
  } else {
    g->b[s] = 0;
    g_count(g, s, 1);
  }
  g->hash ^= g_zob[c][s];
  g->stones += on ? 1 : -1;
  for (int d = 0; d < 4; d++)
    for (int o = -5; o <= 5; o++) {
      if (!o) continue;
      int rr = r + g_dr[d] * o, c2 = cc + g_dc[d] * o;
      if (rr < 0 || rr >= GN || c2 < 0 || c2 >= GN) continue;
      int t = rr * GN + c2;
      /* Seen from [t] this stone is at -o. */
      int k = -o < 0 ? 5 - o : 4 - o;
      int empty = !g->b[t];
      if (empty) g_count(g, t, -1);
      g->code[t][d] ^= (uint32_t)(c + 1) << (2 * k);
      g_refresh(g, t, d);
      if (empty) g_count(g, t, 1);
    }
  int step = on ? 1 : -1;
  for (int dr = -2; dr <= 2; dr++)
    for (int dc = -2; dc <= 2; dc++) {
      int rr = r + dr, c2 = cc + dc;
      if ((dr || dc) && rr >= 0 && rr < GN && c2 >= 0 && c2 < GN) g->near[rr * GN + c2] += step;
    }
}

static inline void g_play(GBoard *g, int s) {
  if (g->cls[g->side][s] == GC_FIVE) g->winner = g->side;
  g->moves[g->stones] = s;
  g_change(g, s, g->side, 1);
  g->side ^= 1;
  g->hash ^= g_zob_side;
}
static inline void g_undo(GBoard *g) {
  g->side ^= 1;
  g->hash ^= g_zob_side;
  g_change(g, g->moves[g->stones - 1], g->side, 0);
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
static uint64_t g_tt_mask;
static uint64_t *g_vcf_tt = NULL; /* positions without such a win */
#define G_VCF_SIZE (1u << 18)
static int64_t g_nodes, g_vcf_left;

static inline int g_tick(void) {
  if (stop_flag) return 1;
  g_nodes++;
  if (max_nodes && g_nodes >= max_nodes) stop_flag = 1;
  else if ((g_nodes & 511) == 0) time_up();
  return stop_flag;
}

/* The plies to a win of the side to move by fours, 0 when there is none
 * (or it is not found within the effort left). [first]: the winning move. */
static int g_vcf(GBoard *g, int ply, int *first) {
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
  if (ply >= 40 || --g_vcf_left < 0 || g_tick()) return 0;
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
      int k = g_vcf(g, ply + 2, &x);
      g_undo(g);
      if (k) res = k + 2;
    }
    g_undo(g);
    if (res) *first = list[i];
    if (stop_flag || g_vcf_left < 0) return res;
  }
  if (!res) *seen = g->hash;
  return res;
}

/* -------------------------------------------------------------- search */

static int g_history[2][GCELLS];
static int g_killer[GPLY + 4][2];
static int g_pv[GPLY + 2][GPLY + 2], g_pv_len[GPLY + 2];
static int g_skip[8], g_nskip;

static int g_evaluate(const GBoard *g) {
  int me = g->side, you = 1 - me;
  int v = (g->value[me] * 23 - g->value[you] * 20) / 20 + 20;
  /* Points that make two threats at once decide games. */
  v += 160 * (g->count[me][GC_FOUR3] > 0) + 70 * (g->count[me][GC_OPEN33] > 0);
  v -= 70 * (g->count[you][GC_FOUR3] > 0) + 35 * (g->count[you][GC_OPEN33] > 0);
  v += 12 * (g->count[me][GC_FOUR] - g->count[you][GC_FOUR]);
  return v > 12000 ? 12000 : v < -12000 ? -12000 : v;
}

/* The moves worth reading, best first; the number of them. */
static int g_moves(const GBoard *g, int ply, int ttm, int *out, int wide) {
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
    v = v * 8 + g_history[me][s] / 64;
    if (s == ttm) v += 1 << 28;
    if (ply < GPLY && (s == g_killer[ply][0] || s == g_killer[ply][1])) v += 1200;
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

static int g_search(GBoard *g, int depth, int alpha, int beta, int ply) {
  g_pv_len[ply] = ply;
  if (g_tick()) return 0;
  if (g->winner >= 0) return -GWIN + ply;
  if (g->stones == GCELLS) return 0;
  int me = g->side, you = 1 - me;
  if (g->count[me][GC_FIVE]) {
    g_pv[ply][ply] = g_find(g, me, GC_FIVE);
    g_pv_len[ply] = ply + 1;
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
      g_vcf_left = 120;
      int k = g_vcf(g, 0, &x);
      if (stop_flag) return 0;
      if (k) {
        g_pv[ply][ply] = x;
        g_pv_len[ply] = ply + 1;
        return GWIN - ply - k;
      }
      return g_evaluate(g);
    }
  }
  GTT *e = &g_tt[g->hash & g_tt_mask];
  int ttm = -1;
  if (e->key == g->hash) {
    ttm = e->move;
    if (ply > 0 && e->depth >= depth) {
      int s = e->score > GWIN_BOUND ? e->score - ply : e->score < -GWIN_BOUND ? e->score + ply : e->score;
      if ((e->flag == 3 && !pvn) || (e->flag == 2 && s >= beta) || (e->flag == 1 && s <= alpha)) return s;
    }
  }
  if (ply > 0 && !forced && depth >= 2) {
    int x;
    g_vcf_left = depth >= 6 ? 2500 : depth >= 4 ? 700 : 250;
    int k = g_vcf(g, 0, &x);
    if (stop_flag) return 0;
    if (k) {
      g_pv[ply][ply] = x;
      g_pv_len[ply] = ply + 1;
      return GWIN - ply - k;
    }
  }
  int danger = g->count[you][GC_OPEN4] > 0;
  int ev = forced || danger ? -GWIN : g_evaluate(g);
  if (!pvn && !forced && !danger && depth <= 4 && ev - 110 * depth >= beta && beta > -GWIN_BOUND) return ev;
  int list[GCELLS], n = g_moves(g, ply, ttm, list, ply == 0 ? 60 : depth >= 6 ? 40 : 28);
  int best = -GWIN * 2, bm = -1, a0 = alpha;
  for (int i = 0; i < n; i++) {
    int s = list[i];
    if (ply == 0) {
      int skip = 0;
      for (int x = 0; x < g_nskip; x++) skip |= g_skip[x] == s;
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
      v = -g_search(g, nd, -beta, -alpha, ply + 1);
    } else {
      int r = 0;
      if (depth >= 3 && i >= 3 && quiet) r = 1 + (i >= 10) + (depth >= 6 && i >= 18) - pvn;
      if (r < 0) r = 0;
      v = -g_search(g, nd - r, -alpha - 1, -alpha, ply + 1);
      if (r && v > alpha && !stop_flag) v = -g_search(g, nd, -alpha - 1, -alpha, ply + 1);
      if (v > alpha && v < beta && !stop_flag) v = -g_search(g, nd, -beta, -alpha, ply + 1);
    }
    g_undo(g);
    if (stop_flag) return 0;
    if (v > best || bm < 0) {
      if (v > best) best = v;
      bm = s;
      if (v > alpha || ply == 0) {
        g_pv[ply][ply] = s;
        for (int x = ply + 1; x < g_pv_len[ply + 1]; x++) g_pv[ply][x] = g_pv[ply + 1][x];
        g_pv_len[ply] = g_pv_len[ply + 1] > ply + 1 ? g_pv_len[ply + 1] : ply + 1;
      }
    }
    if (v > alpha) alpha = v;
    if (alpha >= beta) {
      if (quiet) {
        if (g_killer[ply][0] != s) g_killer[ply][1] = g_killer[ply][0], g_killer[ply][0] = s;
        g_history[me][s] += depth * depth * 16;
        for (int x = 0; x < i; x++) g_history[me][list[x]] -= depth * depth * 4;
        if (g_history[me][s] > 60000)
          for (int c = 0; c < 2; c++)
            for (int x = 0; x < GCELLS; x++) g_history[c][x] /= 2;
      }
      break;
    }
  }
  if (bm < 0 && ply == 0) return -GWIN * 2; /* every move reported */
  if (bm < 0 && best == -GWIN * 2) return danger ? -GWIN + ply + 4 : ev;
  if (!(ply == 0 && g_nskip)) {
    e->key = g->hash;
    e->move = (int16_t)bm;
    e->depth = (int8_t)(depth > 120 ? 120 : depth);
    e->score = best > GWIN_BOUND ? best + ply : best < -GWIN_BOUND ? best - ply : best;
    e->flag = best >= beta ? 2 : best <= a0 ? 1 : 3;
  }
  return best;
}

static void g_tables(int mb) {
  free(g_tt);
  g_tt = table_alloc(mb, sizeof(GTT), &g_tt_mask);
  if (!g_vcf_tt) g_vcf_tt = calloc(G_VCF_SIZE, sizeof(uint64_t));
  if (!g_vcf_tt) exit(1);
}
static void g_clear(void) {
  if (!g_tt) return;
  memset(g_tt, 0, (g_tt_mask + 1) * sizeof(GTT));
  memset(g_vcf_tt, 0, G_VCF_SIZE * sizeof(uint64_t));
  memset(g_history, 0, sizeof g_history);
}

typedef struct {
  int move, score;
} GLineOut;

static void g_info(int depth, int k, int score, int len) {
  char sc[32], text[1024];
  int o = 0;
  text[0] = 0;
  if (score > GWIN_BOUND) snprintf(sc, sizeof sc, "mate %d", (GWIN - score + 1) / 2);
  else if (score < -GWIN_BOUND) snprintf(sc, sizeof sc, "mate -%d", (GWIN + score + 1) / 2);
  else snprintf(sc, sizeof sc, "cp %d", score);
  for (int i = 0; i < len && o < 1000; i++) o += snprintf(text + o, sizeof text - (size_t)o, " -1-%d", g_pv[0][i]);
  int64_t ms = now_ms() - start_ms;
  say("info depth %d multipv %d score %s nodes %lld nps %lld time %lld pv%s", depth, k, sc, (long long)g_nodes,
      (long long)(ms > 0 ? g_nodes * 1000 / ms : g_nodes), (long long)ms, text);
}

/* Iterative deepening; the best lines into [out], their number back. */
static int g_think(GBoard *g, int lines, int cap, int show, GLineOut *out) {
  int got = 0;
  g_nodes = 0;
  g_nskip = 0;
  memset(g_killer, 255, sizeof g_killer);
  for (int c = 0; c < 2; c++)
    for (int s = 0; s < GCELLS; s++) g_history[c][s] /= 4;
  int first;
  /* A win by fours comes before everything else. */
  if (lines == 1 && cap > 3 && g->stones) {
    g_vcf_left = 200000;
    int64_t keep = max_nodes;
    int k = g_vcf(g, 0, &first);
    max_nodes = keep;
    if (k) {
      out[0] = (GLineOut){first, GWIN - k};
      g_pv[0][0] = first;
      if (show) g_info(k, 1, GWIN - k, 1);
      return 1;
    }
  }
  for (int depth = 1; depth <= cap; depth++) {
    g_nskip = 0;
    GLineOut now[8];
    int k;
    for (k = 0; k < lines; k++) {
      int v = 0, prev = k < got ? out[k].score : 0, d = 40, lo = -GWIN * 2, hi = GWIN * 2;
      if (depth >= 4 && k < got && abs(prev) < GWIN_BOUND) lo = prev - d, hi = prev + d;
      for (;;) {
        g_pv_len[0] = 0;
        v = g_search(g, depth, lo, hi, 0);
        if (stop_flag) break;
        d *= 3;
        if (v <= lo && lo > -GWIN * 2) lo = d > 1500 ? -GWIN * 2 : v - d;
        else if (v >= hi && hi < GWIN * 2) hi = d > 1500 ? GWIN * 2 : v + d;
        else break;
      }
      if (stop_flag || !g_pv_len[0]) break;
      now[k] = (GLineOut){g_pv[0][0], v};
      g_skip[g_nskip++] = g_pv[0][0];
      if (show && k < show) g_info(depth, k + 1, v, g_pv_len[0]);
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
