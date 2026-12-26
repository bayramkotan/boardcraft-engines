/*
 * BoardCraft Draughts: Turkish draughts (dama), checkers (American /
 * English draughts) and international draughts on 10x10.
 *
 * Alpha-beta with a hash table, forced captures searched to their end,
 * late move reductions, probcut and a small neural network on top of an
 * evaluation by hand. The rules are BoardCraft's
 * (lib/core/games/draughts.dart), down to the order of the moves; perft
 * and tool/train compare the two.
 *
 * Speaks UCI with BoardCraft's position codes, like BoardCraft Classics:
 *   position startpos | code <side>;<rows>;;[;quiet[;since]] [moves ...]
 * A move is "from-to", a capture "from-via-...-tox<captured squares>".
 *
 * Copyright (C) 2026 Bayram Kotan. GPL-3.0-or-later.
 */
#include <math.h>

#include "common.h"
#include "net.h"

#define NAME "BoardCraft Draughts 1.0"
#define MAXPLY 120
#define MAXM 160
#define MAXCAP 24
#define WIN 30000
#define MATE_BOUND 29000
#define MAX_THREADS 64

enum { TURKISH, CHECKERS, INTL, NVARIANTS };
static const char *const variant_names[NVARIANTS] = {"tr-draughts", "checkers", "intl-draughts"};

/* The board has a border: square (r, c) is (r + 1) * 12 + c + 1. */
#define EDGE 9
static int V = TURKISH, W = 8, N = 64;
static int in_of[100], out_of[144], row_of[144], col_of[144];
static int playable[100];

typedef struct {
  signed char b[144]; /* 1 man, 2 king; the second player's negative */
  signed char side, men[2], kings[2];
  short quiet, since;
  uint64_t hash;
  uint64_t occ[2][2]; /* the squares of each side, 64 to a word */
} Pos;

/* Every man of [side], from the first square on. */
#define EACH(p, side, s)                                                      \
  for (int w_ = 0; w_ < 2; w_++)                                              \
    for (uint64_t o_ = (p)->occ[side][w_]; o_ && ((s) = w_ * 64 + __builtin_ctzll(o_), 1); o_ &= o_ - 1)

typedef struct {
  short from, to;
  unsigned char nc;
  short cap[MAXCAP], path[MAXCAP];
} Move;

typedef struct {
  Move *m;
  int n;
} List;

static uint64_t zob[144][5], zob_side;

static const int diag[4] = {-13, -11, 11, 13};
static const int orth[4] = {-12, -1, 1, 12};
static int dirs[4];
static int man_step[2][3], n_step;
static int man_cap[2][4], n_cap;
static int king_value;

static void set_variant(int v) {
  V = v;
  W = v == INTL ? 10 : 8;
  N = W * W;
  memset(out_of, -1, sizeof out_of);
  for (int s = 0; s < N; s++) {
    int i = (s / W + 1) * 12 + s % W + 1;
    in_of[s] = i;
    out_of[i] = s;
    row_of[i] = s / W;
    col_of[i] = s % W;
    playable[s] = v == TURKISH || ((s / W + s % W) & 1);
  }
  memcpy(dirs, v == TURKISH ? orth : diag, sizeof dirs);
  for (int side = 0; side < 2; side++) {
    int f = side ? 12 : -12;
    if (v == TURKISH) {
      int d[3] = {f, -1, 1};
      n_step = n_cap = 3;
      memcpy(man_step[side], d, sizeof d);
      memcpy(man_cap[side], d, sizeof d);
    } else {
      n_step = 2;
      man_step[side][0] = f - 1;
      man_step[side][1] = f + 1;
      n_cap = v == INTL ? 4 : 2;
      if (v == INTL) memcpy(man_cap[side], diag, sizeof diag);
      else man_cap[side][0] = f - 1, man_cap[side][1] = f + 1;
    }
  }
  king_value = v == TURKISH ? 420 : v == INTL ? 330 : 150;
}

static uint64_t hash_of(const Pos *p) {
  uint64_t h = p->side ? zob_side : 0;
  for (int s = 0; s < N; s++)
    if (p->b[in_of[s]]) h ^= zob[in_of[s]][p->b[in_of[s]] + 2];
  return h;
}

static void count(Pos *p) {
  p->men[0] = p->men[1] = p->kings[0] = p->kings[1] = 0;
  memset(p->occ, 0, sizeof p->occ);
  for (int s = 0; s < N; s++) {
    int v = p->b[in_of[s]];
    if (!v) continue;
    (abs(v) == 2 ? p->kings : p->men)[v < 0]++;
    p->occ[v < 0][s >> 6] |= 1ULL << (s & 63);
  }
}

static void empty_board(Pos *p) {
  memset(p, 0, sizeof *p);
  memset(p->b, EDGE, sizeof p->b);
  for (int s = 0; s < N; s++) p->b[in_of[s]] = 0;
}

static void set_start(Pos *p) {
  empty_board(p);
  int rows = V == INTL ? 4 : 3;
  for (int s = 0; s < N; s++) {
    int r = s / W, v = 0;
    if (V == TURKISH) v = r == 1 || r == 2 ? -1 : r == 5 || r == 6 ? 1 : 0;
    else if (playable[s]) v = r < rows ? -1 : r >= W - rows ? 1 : 0;
    p->b[in_of[s]] = (signed char)v;
  }
  count(p);
  p->hash = hash_of(p);
}

/* ------------------------------------------------------------- moves */

typedef struct {
  signed char *b;
  Move cur;
  List *l;
  int origin, best, side, king;
} Gen;

static void add_capture(Gen *g, int to) {
  List *l = g->l;
  if (V != CHECKERS) {
    if (g->cur.nc < g->best) return;
    if (g->cur.nc > g->best) {
      g->best = g->cur.nc;
      l->n = 0;
    }
  }
  if (l->n >= MAXM) return;
  g->cur.to = (short)to;
  /* The same start, end and captured men by another way count once. */
  if (g->cur.nc > 1)
    for (int i = 0; i < l->n; i++) {
      const Move *m = &l->m[i];
      if (m->from != g->cur.from || m->to != to || m->nc != g->cur.nc) continue;
      int same = 0;
      for (int a = 0; a < m->nc; a++)
        for (int b = 0; b < m->nc; b++) same += m->cap[a] == g->cur.cap[b];
      if (same == m->nc) return;
    }
  l->m[l->n++] = g->cur;
}

static void jumps(Gen *g, int sq, int last) {
  signed char *b = g->b;
  int nc = g->cur.nc, extended = 0;
  const int *d = g->king ? dirs : man_cap[g->side];
  int nd = g->king ? 4 : n_cap, flying = g->king && V != CHECKERS;
  for (int i = 0; i < nd && nc < MAXCAP; i++) {
    int step = d[i], over = sq + step;
    if (g->king && V == TURKISH && last == -step) continue;
    if (flying)
      while (!b[over]) over += step;
    int v = b[over];
    if (v == EDGE || !v || (v < 0) == g->side) continue;
    int taken = 0;
    for (int k = 0; k < nc; k++) taken |= g->cur.cap[k] == over;
    if (taken) continue;
    for (int land = over + step; !b[land]; land += step) {
      extended = 1;
      g->cur.cap[nc] = (short)over;
      g->cur.path[nc] = (short)land;
      g->cur.nc = (unsigned char)(nc + 1);
      if (!g->king && V == CHECKERS && row_of[land] == (g->side ? W - 1 : 0)) {
        add_capture(g, land);
      } else {
        if (V == TURKISH) b[over] = 0;
        jumps(g, land, step);
        if (V == TURKISH) b[over] = (signed char)v;
      }
      g->cur.nc = (unsigned char)nc;
      if (!flying) break;
    }
  }
  if (!extended && nc) add_capture(g, sq);
}

/* Whether [side] could capture something. */
static int can_capture(const Pos *p, int side) {
  const signed char *b = p->b;
  int s;
  EACH(p, side, s) {
    int sq = in_of[s], v = b[sq];
    int king = abs(v) == 2;
    const int *d = king ? dirs : man_cap[side];
    int nd = king ? 4 : n_cap;
    for (int i = 0; i < nd; i++) {
      int over = sq + d[i];
      if (king && V != CHECKERS)
        while (!b[over]) over += d[i];
      int x = b[over];
      if (x && x != EDGE && (x < 0) != side && !b[over + d[i]]) return 1;
    }
  }
  return 0;
}

static void generate(const Pos *p, List *l) {
  int side = p->side;
  l->n = 0;
  if (can_capture(p, side)) {
    signed char b[144];
    memcpy(b, p->b, sizeof b);
    Gen g;
    g.b = b;
    g.l = l;
    g.best = 0;
    g.side = side;
    int s;
    EACH(p, side, s) {
      int sq = in_of[s], v = b[sq];
      b[sq] = 0;
      g.king = abs(v) == 2;
      g.cur.from = (short)sq;
      g.cur.nc = 0;
      jumps(&g, sq, 0);
      b[sq] = (signed char)v;
    }
    return;
  }
  const signed char *b = p->b;
  int s;
  EACH(p, side, s) {
    int sq = in_of[s], v = b[sq];
    int king = abs(v) == 2;
    const int *d = king ? dirs : man_step[side];
    int nd = king ? 4 : n_step;
    for (int i = 0; i < nd; i++)
      for (int to = sq + d[i]; !b[to] && l->n < MAXM; to += d[i]) {
        Move *m = &l->m[l->n++];
        m->from = (short)sq;
        m->to = (short)to;
        m->nc = 0;
        if (!king || V == CHECKERS) break;
      }
  }
}

static void play(const Pos *p, const Move *m, Pos *q) {
  *q = *p;
  int s = p->side, v = p->b[m->from], was = v;
  q->b[m->from] = 0;
  int a = out_of[m->from], z = out_of[m->to];
  q->occ[s][a >> 6] &= ~(1ULL << (a & 63));
  q->occ[s][z >> 6] |= 1ULL << (z & 63);
  q->hash ^= zob[m->from][v + 2] ^ zob_side;
  for (int i = 0; i < m->nc; i++) {
    int x = m->cap[i], c = p->b[x];
    q->b[x] = 0;
    q->hash ^= zob[x][c + 2];
    q->occ[1 - s][out_of[x] >> 6] ^= 1ULL << (out_of[x] & 63);
    (abs(c) == 2 ? q->kings : q->men)[1 - s]--;
  }
  int crowned = abs(v) == 1 && row_of[m->to] == (s ? W - 1 : 0);
  if (crowned) {
    v *= 2;
    q->men[s]--;
    q->kings[s]++;
  }
  q->b[m->to] = (signed char)v;
  q->hash ^= zob[m->to][v + 2];
  q->side = (signed char)(1 - s);
  q->quiet = (short)(abs(was) == 2 && !m->nc ? p->quiet + 1 : 0);
  q->since = (short)(m->nc || crowned ? 0 : p->since + 1);
}

static void move_id(const Move *m, char *o) {
  o += sprintf(o, "%d", out_of[m->from]);
  if (!m->nc) {
    sprintf(o, "-%d", out_of[m->to]);
    return;
  }
  int c[MAXCAP];
  for (int i = 0; i < m->nc; i++) {
    o += sprintf(o, "-%d", out_of[m->path[i]]);
    int x = out_of[m->cap[i]], j = i;
    for (; j > 0 && c[j - 1] > x; j--) c[j] = c[j - 1];
    c[j] = x;
  }
  *o++ = 'x';
  for (int i = 0; i < m->nc; i++) o += sprintf(o, i ? ".%d" : "%d", c[i]);
}

/* -2 going on, -1 drawn, 0 / 1 the winner; repetitions apart. */
static int drawn(const Pos *p) {
  if (p->quiet >= (V == CHECKERS ? 80 : 50)) return 1;
  int m = p->men[0] + p->men[1];
  if (V != INTL) return !m && p->kings[0] == 1 && p->kings[1] == 1;
  for (int lone = 0; lone < 2; lone++) {
    if (p->kings[lone] != 1 || p->men[lone]) continue;
    int o = 1 - lone, n = p->kings[o] + p->men[o];
    if (!p->kings[o]) continue;
    if (n == 3 && p->since >= 32) return 1;
    if (n <= 2 && p->since >= 10) return 1;
  }
  return 0;
}

static int result_of(const Pos *p, int moves) {
  if (!moves) return 1 - p->side;
  return drawn(p) ? -1 : -2;
}

/* -------------------------------------------------------- evaluation */

#ifndef BC_NO_NETS
#include "nets/draughts_checkers.h"
#include "nets/draughts_intl.h"
#include "nets/draughts_turkish.h"
static const Net *const nets[NVARIANTS] = {&net_turkish, &net_checkers, &net_intl};
#endif

/* The pieces seen from the side to move: own men, own kings, the other
 * side's men and kings, the board turned for the second player. */
static int features(const Pos *p, uint16_t *f) {
  int n = 0, s = p->side;
  int i;
  for (int side = 0; side < 2; side++) EACH(p, side, i) {
    int v = p->b[in_of[i]];
    int plane = (side == s ? 0 : 2) + (abs(v) == 2);
    f[n++] = (uint16_t)(plane * N + (s ? N - 1 - i : i));
  }
  return n;
}

static int bucket_of(int pieces) {
  int most = V == INTL ? 40 : V == TURKISH ? 32 : 24, b = (pieces - 1) * NET_BUCKETS / most;
  return b < 0 ? 0 : b >= NET_BUCKETS ? NET_BUCKETS - 1 : b;
}

static int hand_eval(const Pos *p) {
  const signed char *b = p->b;
  int score = 0, mid = W - 1;
  int all_k = p->kings[0] + p->kings[1];
  int s;
  for (int side = 0; side < 2; side++) EACH(p, side, s) {
    int sq = in_of[s], v = b[sq];
    int r = row_of[sq], c = col_of[sq], x;
    if (abs(v) == 2) {
      x = king_value;
      if (V == TURKISH) {
        int e = 2 * c - mid;
        x += 6 - abs(e) / 2;
      } else if (V == INTL) {
        if (r + c == mid) x += 22;
        else if (r == c || abs(r - c) == 1) x += 6;
      } else {
        int e = abs(2 * r - mid) + abs(2 * c - mid);
        x += 14 - e;
      }
    } else {
      int up = side ? r : W - 1 - r, f = side ? 12 : -12, e = abs(2 * c - mid);
      x = 100;
      if (V == TURKISH) {
        x += up * up * 2 + up * 2;
        if (b[sq - f] == v) x += 4;
        if (b[sq - 1] == v) x += 3;
        if (b[sq + 1] == v) x += 3;
        if (!b[sq + f]) x += 3;
      } else {
        x += V == CHECKERS ? up * 3 + (up >= 4 ? (up - 3) * 4 : 0) : up * 2 + (up >= 6 ? (up - 5) * 6 : 0);
        if (!up) x += p->kings[side] || all_k ? 4 : V == CHECKERS ? 12 : 6;
        x += (W - e) / 2;
        int l = b[sq - f - 1], rr = b[sq - f + 1];
        if (l && l != EDGE && (l < 0) == side) x += 3;
        if (rr && rr != EDGE && (rr < 0) == side) x += 3;
        if (b[sq + f - 1] && b[sq + f + 1]) x -= 4;
      }
      /* Nothing in its way to the crown. */
      if (up >= W / 2) {
        int open = 1;
        for (int k = 1, q = sq + f; b[q] != EDGE && open; q += f, k++)
          for (int d = -k; d <= k && open; d++) {
            int cc = c + d;
            if (cc < 0 || cc >= W) continue;
            int o = b[q + d];
            if (o && (V == TURKISH ? d == 0 || (o < 0) != side : (o < 0) != side)) open = 0;
          }
        if (open) x += (king_value - 100) * up / (W + 2);
      }
    }
    score += side ? -x : x;
  }
  /* Ahead: trade down. */
  int a = p->men[0] * 100 + p->kings[0] * king_value, z = p->men[1] * 100 + p->kings[1] * king_value;
  int start = V == INTL ? 4000 : V == TURKISH ? 3200 : 2400, left = a + z < start ? start - a - z : 0;
  score += (a - z) * left / (start * 3);
  /* One king left can be held by few. */
  if (V == INTL && a != z) {
    int weak = a < z ? 0 : 1, o = 1 - weak;
    if (p->kings[weak] && p->men[o] + p->kings[o] <= 3) score /= 4;
  }
  return p->side ? -score : score;
}

static int evaluate(const Pos *p) {
  int v = hand_eval(p);
#ifndef BC_NO_NETS
  const Net *net = nets[V];
  if (net->hidden) {
    uint16_t f[100];
    int n = features(p, f);
    v += net_eval(net, f, n, bucket_of(n));
  }
#endif
  /* A long time without progress: nearer to a draw. */
  if (p->quiet > 12) v = v * (V == CHECKERS ? 100 - p->quiet : 70 - p->quiet) / (V == CHECKERS ? 88 : 58);
  return v > 9000 ? 9000 : v < -9000 ? -9000 : v;
}

/* -------------------------------------------------------------- search */

typedef struct {
  uint64_t key;
  short score, eval;
  unsigned char from, to, depth, flag; /* flag: bound 1 low 2 high 3 exact, age above */
} Entry;

static Entry *tt = NULL;
static uint64_t tt_mask;
static int tt_age = 0;

static void tt_alloc(int64_t mb) {
  free(tt);
  tt = table_alloc(mb, sizeof(Entry), &tt_mask);
}

typedef struct {
  Move m;
  int score, prev, npv;
  Move pv[MAXPLY];
} RootMove;

typedef struct {
  int id;
  int64_t nodes;
  int sel, nroot, tag;
  uint64_t path[MAXPLY + 8];
  Move buf[MAXPLY + 8][MAXM];
  Move pv[MAXPLY + 8][MAXPLY + 8];
  int npv[MAXPLY + 8];
  short killer[MAXPLY + 8][2][2];
  int hist[2][144][144];
  RootMove rm[MAXM];
  pthread_t th;
} Search;

static Search *S;
static Pos pos;
static uint64_t hist[4096];
static int hist_len = 0;
static int multipv = 1, skill = 20, threads = 1, lmr[64][64];
static int64_t soft_nodes = 0;

static int64_t all_nodes(void) {
  int64_t n = 0;
  for (int i = 0; i < threads; i++) n += S[i].nodes;
  return n;
}

static int out_of_time(Search *s) {
  if (stop_flag) return 1;
  if ((s->nodes & 1023) == 0) {
    if (max_nodes && all_nodes() >= max_nodes) stop_flag = 1;
    if (soft_nodes && s->nodes > soft_nodes * 4) stop_flag = 1;
    return time_up();
  }
  return 0;
}

static int repeated(const Search *s, uint64_t h, int ply, int quiet) {
  if (quiet < 3) return 0; /* a man never goes back */
  int back = quiet;
  for (int i = ply - 2; i >= 0 && back > 0; i -= 2, back -= 2)
    if (s->path[i] == h) return 1;
  int seen = 0;
  for (int i = hist_len - 1; i >= 0 && hist_len - i <= quiet - ply + 2; i--)
    if (hist[i] == h && ++seen >= 1) return 1;
  return 0;
}

static void take_pv(Search *s, int ply, const Move *m) {
  s->pv[ply][0] = *m;
  int n = s->npv[ply + 1];
  if (n > MAXPLY - ply - 2) n = MAXPLY - ply - 2;
  if (n > 0) memcpy(&s->pv[ply][1], s->pv[ply + 1], sizeof(Move) * (size_t)n);
  s->npv[ply] = n + 1;
}

static int search(Search *s, const Pos *p, int alpha, int beta, int depth, int ply, int cutnode) {
  s->npv[ply] = 0;
  s->nodes++;
  if (out_of_time(s)) return 0;
  if (ply > s->sel) s->sel = ply;
  if (drawn(p) || repeated(s, p->hash, ply, p->quiet)) {
    /* No moves is a loss even then. */
    List l = {s->buf[ply], 0};
    generate(p, &l);
    return l.n ? 0 : -WIN + ply;
  }
  if (ply >= MAXPLY) return evaluate(p);
  if (alpha < -WIN + ply) alpha = -WIN + ply;
  if (beta > WIN - ply - 1) beta = WIN - ply - 1;
  if (alpha >= beta) return alpha;

  int pv = beta - alpha > 1, alpha0 = alpha;
  Entry *e = &tt[p->hash & tt_mask];
  Entry t = *e;
  int hit = (t.key ^ ((uint64_t)(uint16_t)t.score << 48 | (uint64_t)(uint16_t)t.eval << 32 | (uint64_t)t.from << 24 |
                      (uint64_t)t.to << 16 | (uint64_t)t.depth << 8 | t.flag)) == p->hash;
  int hf = 0, ht = 0;
  if (hit) {
    hf = t.from;
    ht = t.to;
    int v = t.score;
    if (v > MATE_BOUND) v -= ply;
    if (v < -MATE_BOUND) v += ply;
    int fl = t.flag & 3;
    if (!pv && t.depth >= (depth < 0 ? 0 : depth) && p->quiet < 30 &&
        (fl == 3 || (fl == 1 && v >= beta) || (fl == 2 && v <= alpha)))
      return v;
  }

  List l = {s->buf[ply], 0};
  generate(p, &l);
  if (!l.n) return -WIN + ply;
  int capture = l.m[0].nc > 0;
  int ev = 0;
  if (!capture) {
    /* Quiet, unless the other side threatens to take. */
    ev = hit ? t.eval : evaluate(p);
    if (depth < 0 || (depth == 0 && !can_capture(p, 1 - p->side))) return ev;
    if (!pv && abs(beta) < MATE_BOUND && depth >= 1) {
      if (depth <= 4 && ev - 55 * depth - 20 >= beta && !can_capture(p, 1 - p->side)) return ev;
      /* Probcut: a shallow search that is far off decides. */
      if (depth >= 5) {
        int margin = 60 + 6 * depth, d = depth / 2 - 1;
        int hi = beta + margin;
        if (ev >= beta) {
          int v = search(s, p, hi - 1, hi, d, ply, cutnode);
          if (stop_flag) return 0;
          if (v >= hi && v < MATE_BOUND) return beta;
          s->npv[ply] = 0;
          l.n = 0;
          generate(p, &l);
        }
      }
    }
  } else if (l.n == 1 && depth > 0) {
    /* Forced: no choice, no depth spent. */
    depth++;
  }

  int order[MAXM];
  for (int i = 0; i < l.n; i++) {
    const Move *m = &l.m[i];
    int o;
    if (m->from == hf && m->to == ht) o = 1 << 30;
    else if (m->nc) o = (1 << 20) + m->nc * 1000 + abs(p->b[m->cap[0]]) * 300 - abs(p->b[m->from]) * 10;
    else if (m->from == s->killer[ply][0][0] && m->to == s->killer[ply][0][1]) o = 1 << 19;
    else if (m->from == s->killer[ply][1][0] && m->to == s->killer[ply][1][1]) o = (1 << 19) - 1;
    else {
      o = s->hist[p->side][m->from][m->to];
      if (abs(p->b[m->from]) == 1) o += (p->side ? row_of[m->to] : W - 1 - row_of[m->to]) * 40;
    }
    order[i] = o;
  }
  s->path[ply] = p->hash;
  int best = -WIN * 2, bi = 0, quiets = 0;
  Move tried[32];
  for (int k = 0; k < l.n; k++) {
    int j = k;
    for (int i = k + 1; i < l.n; i++)
      if (order[i] > order[j]) j = i;
    if (j != k) {
      Move x = l.m[j];
      l.m[j] = l.m[k];
      l.m[k] = x;
      int o = order[j];
      order[j] = order[k];
      order[k] = o;
    }
    Move *m = &l.m[k];
    Pos q;
    play(p, m, &q);
    int promo = abs(q.b[m->to]) != abs(p->b[m->from]);
    int v, nd = depth - 1;
    /* Far below at the end of the search: quiet moves will not help. */
    if (!pv && !m->nc && !promo && k > 0 && best > -MATE_BOUND && depth <= 3 && ev + 60 + 70 * depth <= alpha &&
        !can_capture(&q, 1 - q.side) && !can_capture(&q, q.side)) {
      if (best < ev) best = ev;
      continue;
    }
    if (!k) {
      v = -search(s, &q, -beta, -alpha, nd, ply + 1, 0);
    } else {
      int r = 0;
      if (depth >= 3 && k >= (pv ? 3 : 2) && !m->nc && !promo) {
        r = lmr[depth < 63 ? depth : 63][k < 63 ? k : 63];
        if (order[k] >= (1 << 18)) r--;
        if (!pv && cutnode) r++;
        r -= s->hist[p->side][m->from][m->to] / 6000;
        if (pv) r--;
        if (r < 0) r = 0;
        if (r > nd - 1) r = nd - 1;
      }
      v = -search(s, &q, -alpha - 1, -alpha, nd - r, ply + 1, 1);
      if (v > alpha && r > 0) v = -search(s, &q, -alpha - 1, -alpha, nd, ply + 1, 0);
      if (v > alpha && v < beta) v = -search(s, &q, -beta, -alpha, nd, ply + 1, 0);
    }
    if (stop_flag) return 0;
    if (v > best) {
      best = v;
      bi = k;
      if (v > alpha) {
        alpha = v;
        if (pv) take_pv(s, ply, m);
        if (v >= beta) {
          if (!m->nc) {
            int bonus = depth * depth * 16;
            if (bonus > 1600) bonus = 1600;
            int *h = &s->hist[p->side][m->from][m->to];
            *h += bonus - *h * bonus / 16384;
            for (int i = 0; i < quiets; i++) {
              h = &s->hist[p->side][tried[i].from][tried[i].to];
              *h += -bonus - *h * bonus / 16384;
            }
            if (s->killer[ply][0][0] != m->from || s->killer[ply][0][1] != m->to) {
              memcpy(s->killer[ply][1], s->killer[ply][0], sizeof(short) * 2);
              s->killer[ply][0][0] = m->from;
              s->killer[ply][0][1] = m->to;
            }
          }
          break;
        }
      }
    }
    if (!m->nc && quiets < 32) tried[quiets++] = *m;
  }
  int flag = best >= beta ? 1 : best > alpha0 ? 3 : 2;
  if (!hit || flag == 3 || depth + 3 >= t.depth || (t.flag >> 2) != tt_age) {
    int v = best;
    if (v > MATE_BOUND) v += ply;
    if (v < -MATE_BOUND) v -= ply;
    Entry x;
    x.score = (short)v;
    x.eval = (short)ev;
    x.from = (unsigned char)(flag == 2 && hit ? hf : l.m[bi].from);
    x.to = (unsigned char)(flag == 2 && hit ? ht : l.m[bi].to);
    x.depth = (unsigned char)(depth < 0 ? 0 : depth > 250 ? 250 : depth);
    x.flag = (unsigned char)(flag | tt_age << 2);
    x.key = p->hash ^ ((uint64_t)(uint16_t)x.score << 48 | (uint64_t)(uint16_t)x.eval << 32 | (uint64_t)x.from << 24 |
                       (uint64_t)x.to << 16 | (uint64_t)x.depth << 8 | x.flag);
    *e = x;
  }
  return best;
}

static void clear_tables(void) {
  memset(tt, 0, (tt_mask + 1) * sizeof(Entry));
  for (int i = 0; i < threads; i++) {
    memset(S[i].hist, 0, sizeof S[i].hist);
    memset(S[i].killer, 0, sizeof S[i].killer);
  }
}

static void prepare_root(Search *s) {
  List l = {s->buf[0], 0};
  generate(&pos, &l);
  s->nroot = l.n;
  s->nodes = 0;
  s->sel = 0;
  for (int i = 0; i < l.n; i++) {
    s->rm[i].m = l.m[i];
    s->rm[i].score = s->rm[i].prev = -WIN * 2;
    s->rm[i].npv = 0;
  }
  memset(s->killer, 0, sizeof s->killer);
  for (int a = 0; a < 2; a++)
    for (int f = 0; f < 144; f++)
      for (int t = 0; t < 144; t++) s->hist[a][f][t] /= 4;
}

static void show_line(Search *s, int depth, int k) {
  RootMove *r = &s->rm[k];
  char sc[32], text[4096], id[256];
  int o = 0;
  if (abs(r->score) > MATE_BOUND)
    snprintf(sc, sizeof sc, "mate %d", r->score > 0 ? (WIN - r->score + 1) / 2 : -(WIN + r->score) / 2);
  else snprintf(sc, sizeof sc, "cp %d", r->score);
  text[0] = 0;
  move_id(&r->m, id);
  o += snprintf(text, sizeof text, " %s", id);
  for (int i = 0; i < r->npv && o < 3700; i++) {
    move_id(&r->pv[i], id);
    o += snprintf(text + o, sizeof text - (size_t)o, " %s", id);
  }
  int64_t ms = now_ms() - start_ms, n = all_nodes();
  say("info depth %d seldepth %d multipv %d score %s nodes %lld nps %lld time %lld pv%s", depth, s->sel, k + 1, sc,
      (long long)n, (long long)(ms > 0 ? n * 1000 / ms : n), (long long)ms, text);
}

/* One pass over the root moves from [k] on; the best comes to place [k]. */
static int root(Search *s, int k, int alpha, int beta, int depth) {
  int best = -WIN * 2, bi = k;
  s->path[0] = pos.hash;
  for (int i = k; i < s->nroot; i++) {
    RootMove *r = &s->rm[i];
    Pos q;
    play(&pos, &r->m, &q);
    int v, nd = s->nroot == 1 ? depth : depth - 1;
    if (i == k) v = -search(s, &q, -beta, -alpha, nd, 1, 0);
    else {
      int d = depth >= 4 && i - k >= 4 && !r->m.nc ? 1 : 0;
      v = -search(s, &q, -alpha - 1, -alpha, nd - d, 1, 1);
      if (v > alpha && (d || v < beta)) v = -search(s, &q, -beta, -alpha, nd, 1, 0);
    }
    if (stop_flag) return best;
    r->score = i == k || v > alpha ? v : -WIN * 2;
    if (v > best) {
      best = v;
      bi = i;
      if (v > alpha || i == k) {
        r->npv = s->npv[1] < MAXPLY - 1 ? s->npv[1] : MAXPLY - 1;
        memcpy(r->pv, s->pv[1], sizeof(Move) * (size_t)r->npv);
      }
      if (v > alpha) alpha = v;
      if (alpha >= beta) break;
    }
  }
  if (bi != k) {
    RootMove x = s->rm[bi];
    memmove(&s->rm[k + 1], &s->rm[k], sizeof(RootMove) * (size_t)(bi - k));
    s->rm[k] = x;
  }
  return best;
}

static int iterate(Search *s, int lines, int cap, int show) {
  int got = 0, stable = 0;
  Move last = s->rm[0].m;
  if (lines > s->nroot) lines = s->nroot;
  for (int depth = 1 + (s->id & 1); depth <= cap; depth++) {
    s->sel = 0;
    for (int k = 0; k < lines; k++) {
      int before = s->rm[k].prev, w = 18, a = -WIN, b = WIN, v;
      if (depth >= 5 && abs(before) < 8000) a = before - w, b = before + w;
      for (;;) {
        v = root(s, k, a, b, depth);
        if (stop_flag) break;
        w *= 3;
        if (v <= a && a > -WIN) a = w > 600 ? -WIN : v - w;
        else if (v >= b && b < WIN) b = w > 600 ? WIN : v + w;
        else break;
      }
      if (stop_flag) break;
      s->rm[k].prev = s->rm[k].score = v;
      if (k + 1 > got) got = k + 1;
    }
    /* Best first. */
    for (int i = 1; i < got; i++)
      for (int j = i; j > 0 && s->rm[j].prev > s->rm[j - 1].prev; j--) {
        RootMove x = s->rm[j];
        s->rm[j] = s->rm[j - 1];
        s->rm[j - 1] = x;
      }
    if (stop_flag) break;
    if (show && !s->id)
      for (int k = 0; k < lines && k < show; k++) show_line(s, depth, k);
    if (s->id) continue;
    stable = last.from == s->rm[0].m.from && last.to == s->rm[0].m.to ? stable + 1 : 0;
    last = s->rm[0].m;
    if (soft_nodes && s->nodes >= soft_nodes) break;
    if (!infinite_go) {
      int64_t used = now_ms() - start_ms, soft = soft_ms;
      if (soft != hard_ms) soft = soft * (stable >= 5 ? 60 : stable >= 2 ? 85 : 130) / 100;
      if (s->nroot == 1 && lines == 1 && depth >= 6 && soft_ms < NO_LIMIT) break;
      if (used * 100 >= soft * 62) break;
      if (abs(s->rm[0].prev) > MATE_BOUND && depth > 2 * (WIN - abs(s->rm[0].prev)) + 4) break;
    }
  }
  if (!got) got = 1;
  return got;
}

static void *helper(void *arg) {
  Search *s = arg;
  iterate(s, 1, MAXPLY - 20, 0);
  return NULL;
}
static void helpers_start(void) {
  for (int i = 1; i < threads; i++) {
    prepare_root(&S[i]);
    if (big_thread(&S[i].th, helper, &S[i])) S[i].th = 0;
  }
}
static void helpers_stop(void) {
  stop_flag = 1;
  for (int i = 1; i < threads; i++)
    if (S[i].th) pthread_join(S[i].th, NULL);
}

static void set_threads(int n) {
  if (n > MAX_THREADS) n = MAX_THREADS;
  Search *x = calloc((size_t)n, sizeof(Search));
  if (!x) return;
  free(S);
  S = x;
  threads = n;
  for (int i = 0; i < n; i++) S[i].id = i;
}

static int root_draw(void) {
  int seen = 0;
  for (int i = 0; i < hist_len; i++) seen += hist[i] == pos.hash;
  return drawn(&pos) || seen >= 2;
}

static void *search_main(void *arg) {
  (void)arg;
  char id[256];
  int cap = max_depth < MAXPLY - 20 ? max_depth : MAXPLY - 20;
  tt_age = (tt_age + 1) & 63;
  prepare_root(S);
  if (!S->nroot) {
    hold_answer();
    say("bestmove (none)");
    return NULL;
  }
  int best = 0;
  if (skill < 20) {
    int weak = 1 + skill / 3, noise = (20 - skill) * 12, top = -WIN * 3;
    if (weak < cap) cap = weak;
    int want = multipv > 6 ? multipv : 6, got = iterate(S, want, cap, multipv);
    for (int k = 0; k < got; k++) {
      int v = S->rm[k].prev + (int)(rng64() % (uint64_t)(2 * noise + 1)) - noise;
      if (v > top) top = v, best = k;
    }
  } else {
    helpers_start();
    iterate(S, multipv, cap, multipv);
  }
  hold_answer();
  if (skill >= 20) helpers_stop();
  move_id(&S->rm[best].m, id);
  say("bestmove %s", id);
  return NULL;
}

/* ----------------------------------------------------------- positions */

static int read_code(const char *s, Pos *p) {
  Pos q;
  empty_board(&q);
  if ((*s != '0' && *s != '1') || s[1] != ';') return 0;
  q.side = (signed char)(*s - '0');
  s += 2;
  int r = 0, c = 0;
  while (*s && *s != ';' && *s != ' ') {
    if (*s == '/') {
      if (c != W) return 0;
      r++;
      c = 0;
      s++;
    } else if (*s >= '0' && *s <= '9') {
      int n = 0;
      while (*s >= '0' && *s <= '9' && n < 100) n = n * 10 + (*s++ - '0');
      c += n;
    } else {
      int v = *s == 'A' ? 1 : *s == 'B' ? 2 : *s == 'a' ? -1 : *s == 'b' ? -2 : 0;
      if (!v || r >= W || c >= W || !playable[r * W + c]) return 0;
      q.b[in_of[r * W + c]] = (signed char)v;
      c++;
      s++;
    }
    if (c > W || r >= W) return 0;
  }
  if (r != W - 1 || c != W) return 0;
  int field = 1;
  while (*s && *s != ' ') {
    if (*s++ != ';') continue;
    field++;
    if (*s >= '0' && *s <= '9') {
      if (field == 4) q.quiet = (short)(atoi(s) % 1000);
      if (field == 5) q.since = (short)(atoi(s) % 1000);
    }
  }
  count(&q);
  q.hash = hash_of(&q);
  *p = q;
  return 1;
}

static int play_id(const char *id) {
  static Move ms[MAXM];
  List l = {ms, 0};
  generate(&pos, &l);
  char buf[256];
  for (int i = 0; i < l.n; i++) {
    move_id(&l.m[i], buf);
    if (!strcmp(buf, id)) {
      if (hist_len == 4096) {
        memmove(hist, hist + 1024, sizeof(uint64_t) * 3072);
        hist_len = 3072;
      }
      hist[hist_len++] = pos.hash;
      Pos q;
      play(&pos, &l.m[i], &q);
      pos = q;
      return 1;
    }
  }
  return 0;
}

/* A GUI that sends only positions: when the new one follows from the last
 * by one or two moves, the game goes on (repetitions, quiet moves). */
static int follows(uint64_t to) {
  static Move a[MAXM], b[MAXM];
  List l = {a, 0}, k = {b, 0};
  generate(&pos, &l);
  for (int i = 0; i < l.n; i++) {
    Pos p, q;
    play(&pos, &l.m[i], &p);
    int one = p.hash == to;
    if (!one) {
      generate(&p, &k);
      int found = 0;
      for (int j = 0; j < k.n && !found; j++) {
        play(&p, &k.m[j], &q);
        found = q.hash == to;
      }
      if (!found) continue;
    }
    if (hist_len > 4000) hist_len = 0;
    hist[hist_len++] = pos.hash;
    if (!one) hist[hist_len++] = p.hash;
    pos = one ? p : q;
    return 1;
  }
  return 0;
}

static void cmd_position(char *line) {
  char *save = NULL;
  next_token(line, &save);
  char *t = next_token(NULL, &save);
  if (!t) return;
  int fresh = 1;
  if (!strcmp(t, "startpos")) {
    set_start(&pos);
    t = next_token(NULL, &save);
  } else if (!strcmp(t, "code")) {
    Pos p;
    t = next_token(NULL, &save);
    if (!t || !read_code(t, &p)) {
      say("info string bad position code");
      return;
    }
    t = next_token(NULL, &save);
    int counted = p.quiet || p.since;
    if (!t && !counted && (p.hash == pos.hash || follows(p.hash))) fresh = 0;
    else pos = p;
  }
  if (fresh) hist_len = 0;
  if (t && !strcmp(t, "moves"))
    while ((t = next_token(NULL, &save)) != NULL)
      if (!play_id(t)) {
        say("info string illegal move %s", t);
        break;
      }
}

static long long perft(const Pos *p, int depth, int ply) {
  List l = {S->buf[ply], 0};
  generate(p, &l);
  if (depth <= 1 || result_of(p, l.n) != -2) return depth <= 0 ? 1 : l.n;
  long long n = 0;
  for (int i = 0; i < l.n; i++) {
    Pos q;
    play(p, &l.m[i], &q);
    n += perft(&q, depth - 1, ply + 1);
  }
  return n;
}

static void bench(int depth) {
  int64_t total = 0, t0 = now_ms();
  int saved = V;
  for (int v = 0; v < NVARIANTS; v++) {
    set_variant(v);
    set_start(&pos);
    hist_len = 0;
    clear_tables();
    char go[32];
    snprintf(go, sizeof go, " depth %d", depth);
    parse_go(go, 1);
    start_search();
    wait_search();
    total += all_nodes();
  }
  int64_t ms = now_ms() - t0;
  set_variant(saved);
  set_start(&pos);
  clear_tables();
  say("===========================");
  say("Total time (ms) : %lld", (long long)ms);
  say("Nodes searched  : %lld", (long long)total);
  say("Nodes/second    : %lld", (long long)(ms > 0 ? total * 1000 / ms : total));
}

#ifdef BC_DATAGEN
#include "datagen_draughts.h"
#endif

int main(int argc, char **argv) {
  for (int i = 0; i < 144; i++)
    for (int k = 0; k < 5; k++) zob[i][k] = rng64();
  zob_side = rng64();
  for (int d = 1; d < 64; d++)
    for (int m = 1; m < 64; m++) lmr[d][m] = (int)(0.3 + log(d) * log(m) / 2.2);
  net_init();
  set_threads(1);
  tt_alloc(32);
  set_variant(TURKISH);
  set_start(&pos);
#ifdef BC_DATAGEN
  if (argc > 1 && !strcmp(argv[1], "datagen")) return datagen(argc - 2, argv + 2);
#endif
  if (argc > 1 && !strcmp(argv[1], "bench")) {
    bench(argc > 2 ? atoi(argv[2]) : 12);
    return 0;
  }
  static char line[131072];
  while (fgets(line, sizeof line, stdin)) {
    squeeze(line);
    char cmd[32] = {0};
    sscanf(line, "%31s", cmd);
    if (!strcmp(cmd, "uci")) {
      say("id name " NAME);
      say("id author Bayram Kotan");
      say("option name UCI_Variant type combo default tr-draughts var tr-draughts var checkers var intl-draughts");
      say("option name MultiPV type spin default 1 min 1 max 8");
      say("option name Skill Level type spin default 20 min 0 max 20");
      say("option name Threads type spin default 1 min 1 max %d", MAX_THREADS);
      say("option name Hash type spin default 32 min 1 max 4096");
      say("option name Clear Hash type button");
      say("uciok");
    } else if (!strcmp(cmd, "isready")) {
      say("readyok");
    } else if (!strcmp(cmd, "ucinewgame")) {
      stop_search();
      clear_tables();
      set_start(&pos);
      hist_len = 0;
    } else if (!strcmp(cmd, "setoption")) {
      char name[64], value[64];
      if (!parse_setoption(line, name, sizeof name, value, sizeof value)) continue;
      stop_search();
      int n = atoi(value);
      if (ieq(name, "UCI_Variant")) {
        for (int v = 0; v < NVARIANTS; v++)
          if (ieq(value, variant_names[v])) {
            set_variant(v);
            set_start(&pos);
            hist_len = 0;
            clear_tables();
          }
      } else if (ieq(name, "MultiPV")) {
        multipv = n < 1 ? 1 : n > 8 ? 8 : n;
      } else if (ieq(name, "Skill Level")) {
        skill = n < 0 ? 0 : n > 20 ? 20 : n;
      } else if (ieq(name, "Threads")) {
        if (n > 0) set_threads(n);
      } else if (ieq(name, "Hash")) {
        if (n > 0) tt_alloc(n);
      } else if (ieq(name, "Clear Hash")) {
        clear_tables();
      }
    } else if (!strcmp(cmd, "position")) {
      stop_search();
      cmd_position(line);
    } else if (!strcmp(cmd, "go")) {
      stop_search();
      parse_go(line + 2, pos.side == 0);
      start_search();
    } else if (!strcmp(cmd, "stop")) {
      stop_search();
    } else if (!strcmp(cmd, "ponderhit")) {
      ponder_hit();
    } else if (!strcmp(cmd, "quit")) {
      break;
    } else if (!strcmp(cmd, "moves")) {
      static Move ms[MAXM];
      static char out[MAXM * 100];
      List l = {ms, 0};
      generate(&pos, &l);
      int o = 0;
      out[0] = 0;
      for (int i = 0; i < l.n; i++) {
        char buf[256];
        move_id(&l.m[i], buf);
        if (o < (int)sizeof out - 256) o += snprintf(out + o, sizeof out - (size_t)o, " %s", buf);
      }
      say("moves%s", out);
    } else if (!strcmp(cmd, "result")) {
      static Move ms[MAXM];
      List l = {ms, 0};
      generate(&pos, &l);
      say("result %d", !l.n ? 1 - pos.side : root_draw() ? -1 : -2);
    } else if (!strcmp(cmd, "side")) {
      say("side %d", pos.side);
    } else if (!strcmp(cmd, "eval")) {
      say("eval %d (from the side to move)", evaluate(&pos));
    } else if (!strcmp(cmd, "d")) {
      char out[256];
      int o = 0;
      for (int s = 0; s < N; s++) {
        int v = pos.b[in_of[s]];
        out[o++] = !playable[s] ? ' ' : ".AB"[abs(v)] + (v < 0 ? 32 : 0);
        if (s % W == W - 1) out[o++] = '\n';
      }
      out[o] = 0;
      say("%s%s, %s to move, quiet %d", out, variant_names[V], pos.side ? "second" : "first", pos.quiet);
    } else if (!strcmp(cmd, "perft")) {
      stop_search();
      int d = atoi(line + 5);
      int64_t t0 = now_ms();
      long long n = perft(&pos, d > 50 ? 50 : d, 0);
      say("perft %d %lld (%lld ms)", d, n, (long long)(now_ms() - t0));
    } else if (!strcmp(cmd, "bench")) {
      stop_search();
      int d = atoi(line + 5);
      bench(d > 0 ? d : 12);
    }
  }
  stop_search();
  return 0;
}
