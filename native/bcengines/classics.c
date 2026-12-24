/*
 * BoardCraft Classics: BoardCraft's own engine for the old games of
 * BoardCraft Mobile: nine men's morris, hnefatafl (Fetlar rules, 11 x 11)
 * with tablut (9 x 9) and brandubh (7 x 7), alquerque, fanorona, fox and
 * geese (13 or 17 geese), konane and gomoku (freestyle and standard).
 *
 * Protocol: UCI with BoardCraft's own position codes and move ids, the
 * same the app writes:
 *   setoption name UCI_Variant value morris|hnefatafl|tablut|brandubh|
 *             alquerque|fanorona|foxgeese|foxgeese17|konane|gomoku|gomokustd
 *   position code <side>;<rows>;<hand0>;<hand1>[;<quiet>] [moves <id> ...]
 *   position startpos [moves <id> ...]
 *   go movetime <ms> | depth <n> | nodes <n> | wtime ... | infinite
 *   -> info depth .. score cp .. pv <id> ..., bestmove <id>
 * Board rows run from the top; a piece of the first player is a capital
 * letter (1 = A), of the second a small one, empty runs are numbers. A
 * move id is "<from>-<to>" (squares numbered from the top left, row by
 * row; -1 = placed from the hand), with every stop of a jump, then
 * "x<taken>.<taken>" in ascending order. Extra commands: "moves" prints
 * the legal ids, "d" the board, "result", "eval", "bench", "perft <n>".
 *
 * Search: iterative deepening principal variation search with aspiration
 * windows, a transposition table, late move reductions and pruning,
 * killer, counter and history moves, and captures played out at the
 * horizon. Evaluation: a small neural network per game (net.h), trained on
 * the engine's own games. Gomoku has a search of its own (gomoku.h).
 * With several Threads each searches the same position and they share the
 * hash table.
 *
 * Copyright (C) 2026 Bayram Kotan. GPL-3.0-or-later.
 */
#define NAME "BoardCraft Classics 2.1"
#include "common.h"

#include <math.h>

#include "net.h"

#include "gomoku.h"

enum { MORRIS, TAFL, ALQ, FAN, FOX, KONANE, GOMOKU, GOMOKUSTD, NGAMES };
static int game = MORRIS;
/* Fox and geese with 17 geese (UCI_Variant foxgeese17): the fox starts
   in the middle and wins when 8 geese are left. */
static int fox17 = 0;
#define FOX_WINS_AT (fox17 ? 8 : 4)
/* Hnefatafl's board: 11 (Fetlar), 9 (tablut) or 7 (brandubh). */
static int tn = 11;
static int W = 7, H = 7, N = 49;

/* The names of UCI_Variant: the game and its size or number of geese. */
static const struct {
  const char *name;
  int game, tn, fox17;
} variants[] = {{"morris", MORRIS, 11, 0},      {"hnefatafl", TAFL, 11, 0}, {"tablut", TAFL, 9, 0},
                {"brandubh", TAFL, 7, 0},       {"alquerque", ALQ, 11, 0},  {"fanorona", FAN, 11, 0},
                {"foxgeese", FOX, 11, 0},       {"foxgeese17", FOX, 11, 1}, {"konane", KONANE, 11, 0},
                {"gomoku", GOMOKU, 11, 0},      {"gomokustd", GOMOKUSTD, 11, 0}};
#define NVARIANTS ((int)(sizeof variants / sizeof *variants))
static int current = 0; /* index into variants */

#define MAXSQ 225
#define MAXPATH 24
#define MAXCAP 32
#define MAXM 640
#define MAXPLY 100

typedef struct {
  short from, to;
  unsigned char np, nc;
  short path[MAXPATH];
  short cap[MAXCAP];
} Move;

typedef struct {
  signed char b[MAXSQ];
  signed char side, winner; /* gomoku: the side that made five, -1 */
  signed char hand[2];
  signed char king_taken; /* hnefatafl */
  short quiet;
  uint64_t hash;
} Pos;

typedef struct {
  Move m;
  int score, len;
  Move line[24];
} RootMove;

/* Everything one searching thread keeps for itself; the hash table and
 * the position at the root are shared. */
typedef struct {
  int id;
  int64_t nodes;
  int sel_depth;
  /* The move being put together by the generators. */
  short jp[MAXPATH], jt[MAXCAP], fpath[MAXPATH], fcap[MAXCAP];
  int jnp, jnt, fnp, fnc, nseen;
  uint64_t seen_keys[MAXM];
  /* Move ordering: killers per ply, answers to the last move, history. */
  uint16_t killers[MAXPLY + 8][2];
  uint16_t counter[MAXSQ + 1][MAXSQ];
  int16_t history[2][MAXSQ + 1][MAXSQ];
  short last_move[MAXPLY + 8][2];
  short pv_ply[MAXPLY + 2];
  Move pv[MAXPLY + 2][24];
  RootMove rm[MAXM], moved;
  int nroot;
  uint64_t path_h[MAXPLY + 8];
  Move tmp[MAXM];
  Move movebuf[MAXPLY + 2][MAXM];
  GSearch g; /* gomoku */
} Search;
#define MAX_THREADS 64
static Search main_search, *threads[MAX_THREADS] = {&main_search};
static int n_threads = 1;
/* Outside the search everything uses the first thread's. */
static Search *const S = &main_search;

static uint64_t zob[MAXSQ][5], zob_side, zob_hand[2][10];

static uint64_t hash_of(const Pos *p) {
  uint64_t h = 0;
  for (int i = 0; i < N; i++)
    if (p->b[i]) h ^= zob[i][p->b[i] + 2];
  if (p->side) h ^= zob_side;
  for (int s = 0; s < 2; s++) h ^= zob_hand[s][p->hand[s] % 10];
  return h;
}

/* ------------------------------------------------------------ lines */

static const int DR[8] = {-1, -1, 0, 1, 1, 1, 0, -1};
static const int DC[8] = {0, 1, 1, 1, 0, -1, -1, -1};
static short step_[8][MAXSQ];
static unsigned char valid[MAXSQ];

static int on_cross(int r, int c) {
  return (r >= 2 && r <= 4) || (c >= 2 && c <= 4);
}

static void grid_alquerque(int cross) {
  for (int sq = 0; sq < N; sq++) {
    int r = sq / W, c = sq % W;
    valid[sq] = !cross || on_cross(r, c);
  }
  for (int d = 0; d < 8; d++)
    for (int sq = 0; sq < N; sq++) step_[d][sq] = -1;
  for (int sq = 0; sq < N; sq++) {
    if (!valid[sq]) continue;
    int r = sq / W, c = sq % W;
    for (int d = 0; d < 8; d++) {
      if ((d & 1) && ((r + c) & 1)) continue;
      int rr = r + DR[d], cc = c + DC[d];
      if (rr < 0 || rr >= H || cc < 0 || cc >= W) continue;
      if (!valid[rr * W + cc]) continue;
      step_[d][sq] = rr * W + cc;
    }
  }
}

static const int morris_pts[24][2] = {
    {0, 0}, {0, 3}, {0, 6}, {1, 1}, {1, 3}, {1, 5}, {2, 2}, {2, 3},
    {2, 4}, {3, 0}, {3, 1}, {3, 2}, {3, 4}, {3, 5}, {3, 6}, {4, 2},
    {4, 3}, {4, 4}, {5, 1}, {5, 3}, {5, 5}, {6, 0}, {6, 3}, {6, 6}};
static int mills[16][3], nmills;
static int mills_of[MAXSQ][2], nmills_of[MAXSQ];

static void grid_morris(void) {
  for (int sq = 0; sq < 49; sq++) valid[sq] = 0;
  for (int i = 0; i < 24; i++) valid[morris_pts[i][0] * 7 + morris_pts[i][1]] = 1;
  for (int d = 0; d < 8; d++)
    for (int sq = 0; sq < 49; sq++) step_[d][sq] = -1;
  for (int sq = 0; sq < 49; sq++) {
    if (!valid[sq]) continue;
    int r = sq / 7, c = sq % 7;
    for (int d = 0; d < 8; d += 2) {
      int rr = r + DR[d], cc = c + DC[d];
      while (rr >= 0 && rr < 7 && cc >= 0 && cc < 7) {
        if (rr == 3 && cc == 3) break;
        if (valid[rr * 7 + cc]) {
          step_[d][sq] = rr * 7 + cc;
          break;
        }
        rr += DR[d];
        cc += DC[d];
      }
    }
  }
  nmills = 0;
  for (int r = 0; r < 7; r++) {
    int row[7], n = 0;
    for (int c = 0; c < 7; c++)
      if (valid[r * 7 + c]) row[n++] = r * 7 + c;
    for (int i = 0; i + 2 < n; i += 3) {
      mills[nmills][0] = row[i];
      mills[nmills][1] = row[i + 1];
      mills[nmills][2] = row[i + 2];
      nmills++;
    }
  }
  for (int c = 0; c < 7; c++) {
    int col[7], n = 0;
    for (int r = 0; r < 7; r++)
      if (valid[r * 7 + c]) col[n++] = r * 7 + c;
    for (int i = 0; i + 2 < n; i += 3) {
      mills[nmills][0] = col[i];
      mills[nmills][1] = col[i + 1];
      mills[nmills][2] = col[i + 2];
      nmills++;
    }
  }
  for (int sq = 0; sq < 49; sq++) nmills_of[sq] = 0;
  for (int m = 0; m < nmills; m++)
    for (int k = 0; k < 3; k++) {
      int sq = mills[m][k];
      mills_of[sq][nmills_of[sq]++] = m;
    }
}

static void set_game(int g) {
  game = g;
  switch (g) {
    case MORRIS: W = H = 7; break;
    case TAFL: W = H = tn; break;
    case ALQ: W = H = 5; break;
    case FAN: W = 9; H = 5; break;
    case FOX: W = H = 7; break;
    case KONANE: W = H = 8; break;
    default: W = H = 15; break;
  }
  N = W * H;
  for (int sq = 0; sq < N; sq++) valid[sq] = 1;
  if (g == MORRIS) grid_morris();
  else if (g == ALQ || g == FAN) grid_alquerque(0);
  else if (g == FOX) grid_alquerque(1);
}

/* ------------------------------------------------------------- moves */

static void move_id(const Move *m, char *out) {
  char *o = out;
  o += sprintf(o, "%d", m->from);
  if (m->np == 0) o += sprintf(o, "-%d", m->to);
  for (int i = 0; i < m->np; i++) o += sprintf(o, "-%d", m->path[i]);
  if (m->nc) {
    short c[MAXCAP];
    memcpy(c, m->cap, sizeof(short) * m->nc);
    for (int i = 1; i < m->nc; i++)
      for (int j = i; j > 0 && c[j - 1] > c[j]; j--) {
        short t = c[j];
        c[j] = c[j - 1];
        c[j - 1] = t;
      }
    *o++ = 'x';
    for (int i = 0; i < m->nc; i++)
      o += sprintf(o, i ? ".%d" : "%d", c[i]);
  }
  *o = 0;
}

typedef struct {
  Move *m;
  int n;
} List;

static void push(List *l, int from, int to, const short *path, int np,
                 const short *cap, int nc) {
  if (l->n >= MAXM) return;
  Move *m = &l->m[l->n++];
  m->from = (short)from;
  m->to = (short)to;
  m->np = (unsigned char)np;
  m->nc = (unsigned char)nc;
  if (np) memcpy(m->path, path, sizeof(short) * np);
  if (nc) memcpy(m->cap, cap, sizeof(short) * nc);
}

static int in_list(const short *a, int n, int x) {
  for (int i = 0; i < n; i++)
    if (a[i] == x) return 1;
  return 0;
}

/* Alquerque and the fox: jump chains (lineJumps of the app). */
static void line_jumps(Search *S, const Pos *p, List *l, int from, int at, int enemy,
                       int complete, const int *dirs, int nd) {
  int further = 0;
  for (int k = 0; k < nd; k++) {
    int d = dirs[k];
    int over = step_[d][at];
    if (over < 0) continue;
    int land = step_[d][over];
    if (land < 0) continue;
    if (p->b[over] != enemy || in_list(S->jt, S->jnt, over)) continue;
    if (p->b[land] != 0 && land != from) continue;
    if (land == from || in_list(S->jp, S->jnp, land)) continue;
    if (S->jnp >= MAXPATH || S->jnt >= MAXCAP) continue;
    further = 1;
    S->jp[S->jnp++] = (short)land;
    S->jt[S->jnt++] = (short)over;
    if (!complete) push(l, from, land, S->jp, S->jnp, S->jt, S->jnt);
    line_jumps(S, p, l, from, land, enemy, complete, dirs, nd);
    S->jnp--;
    S->jnt--;
  }
  if (complete && !further && S->jnp > 0) push(l, from, S->jp[S->jnp - 1], S->jp, S->jnp, S->jt, S->jnt);
}

static const int all_dirs[8] = {0, 1, 2, 3, 4, 5, 6, 7};

static void gen_alquerque(Search *S, const Pos *p, List *l) {
  int own = p->side == 0 ? 1 : -1;
  for (int sq = 0; sq < 25; sq++) {
    if (p->b[sq] != own) continue;
    S->jnp = S->jnt = 0;
    line_jumps(S, p, l, sq, sq, -own, 1, all_dirs, 8);
  }
  if (l->n) return;
  static const int fwd[2][5] = {{0, 1, 2, 6, 7}, {2, 3, 4, 5, 6}};
  for (int sq = 0; sq < 25; sq++) {
    if (p->b[sq] != own) continue;
    for (int k = 0; k < 5; k++) {
      int to = step_[fwd[p->side][k]][sq];
      if (to >= 0 && p->b[to] == 0) push(l, sq, to, NULL, 0, NULL, 0);
    }
  }
}

static int geese_left(const Pos *p) {
  int n = 0;
  for (int sq = 0; sq < 49; sq++) n += p->b[sq] == 1;
  return n;
}

static void gen_fox(Search *S, const Pos *p, List *l) {
  if (p->side == 0) {
    if (geese_left(p) <= FOX_WINS_AT) return;
    static const int gd[5] = {0, 1, 2, 6, 7};
    for (int sq = 0; sq < 49; sq++) {
      if (p->b[sq] != 1) continue;
      for (int k = 0; k < 5; k++) {
        int to = step_[gd[k]][sq];
        if (to >= 0 && p->b[to] == 0) push(l, sq, to, NULL, 0, NULL, 0);
      }
    }
    return;
  }
  int fox = -1;
  for (int sq = 0; sq < 49; sq++)
    if (p->b[sq] == -1) fox = sq;
  if (fox < 0) return;
  S->jnp = S->jnt = 0;
  line_jumps(S, p, l, fox, fox, 1, 0, all_dirs, 8);
  for (int d = 0; d < 8; d++) {
    int to = step_[d][fox];
    if (to >= 0 && p->b[to] == 0) push(l, fox, to, NULL, 0, NULL, 0);
  }
}

/* Fanorona. */
static const signed char fan_start[45] = {
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, -1, -1, 1,  -1, 1,  0,  -1, 1,  -1, 1,  1,  1,  1,
    1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1};

static int fan_line(const signed char *b, int first, int d, int enemy,
                    short *out) {
  int n = 0, sq = first;
  while (sq >= 0 && b[sq] == enemy) {
    out[n++] = (short)sq;
    sq = step_[d][sq];
  }
  return n;
}

/* Moves already listed, by a 64-bit key of what tells them apart (the
   start, the path and the captured set in any order): far faster than
   comparing their text ids. */

static uint64_t fan_key(int from, int to, const short *path, int np,
                        const short *cap, int nc) {
  uint64_t k = 1469598103934665603ull ^ (uint64_t)(from + 1);
  k *= 1099511628211ull;
  if (!np) k = (k ^ (uint64_t)(to + 101)) * 1099511628211ull;
  for (int i = 0; i < np; i++)
    k = (k ^ (uint64_t)(path[i] + 211)) * 1099511628211ull;
  uint64_t c = 0;
  for (int i = 0; i < nc; i++) {
    uint64_t x = (uint64_t)(cap[i] + 1) * 0x9E3779B97F4A7C15ull;
    c += x ^ (x >> 29);
  }
  return k ^ (c * 0xBF58476D1CE4E5B9ull) ^ ((uint64_t)nc << 56);
}

static void fan_add(Search *S, List *l, int from, int to, const short *path, int np,
                    const short *cap, int nc) {
  uint64_t key = fan_key(from, to, path, np, cap, nc);
  for (int i = 0; i < S->nseen; i++)
    if (S->seen_keys[i] == key) return;
  if (S->nseen < MAXM) S->seen_keys[S->nseen++] = key;
  push(l, from, to, path, np, cap, nc);
}

static void fan_go(Search *S, List *l, const signed char *b, int from, int at, int own,
                   int last_dir, unsigned char *visited, int first) {
  for (int d = 0; d < 8; d++) {
    if (d == last_dir) continue;
    int to = step_[d][at];
    if (to < 0 || b[to] != 0 || visited[to]) continue;
    for (int kind = 0; kind < 2; kind++) {
      short caps[MAXCAP];
      int nc = 0;
      if (kind == 0) {
        int ahead = step_[d][to];
        if (ahead >= 0 && b[ahead] == -own) nc = fan_line(b, ahead, d, -own, caps);
      } else {
        int back = step_[(d + 4) % 8][at];
        if (back >= 0 && b[back] == -own)
          nc = fan_line(b, back, (d + 4) % 8, -own, caps);
      }
      if (!nc || S->fnp >= MAXPATH || S->fnc + nc > MAXCAP) continue;
      signed char nb[45];
      memcpy(nb, b, 45);
      nb[to] = (signed char)own;
      nb[at] = 0;
      for (int i = 0; i < nc; i++) nb[caps[i]] = 0;
      S->fpath[S->fnp++] = (short)to;
      memcpy(S->fcap + S->fnc, caps, sizeof(short) * nc);
      S->fnc += nc;
      fan_add(S, l, from, to, S->fpath, S->fnp, S->fcap, S->fnc);
      if (!first) {
        visited[to] = 1;
        fan_go(S, l, nb, from, to, own, d, visited, first);
        visited[to] = 0;
      }
      S->fnp--;
      S->fnc -= nc;
    }
  }
}

static void gen_fanorona(Search *S, const Pos *p, List *l) {
  int own = p->side == 0 ? 1 : -1;
  int first = p->side == 0 && !memcmp(p->b, fan_start, 45);
  S->nseen = 0;
  for (int from = 0; from < 45; from++) {
    if (p->b[from] != own) continue;
    unsigned char visited[45] = {0};
    visited[from] = 1;
    S->fnp = S->fnc = 0;
    fan_go(S, l, p->b, from, from, own, -1, visited, first);
  }
  if (l->n) return;
  for (int from = 0; from < 45; from++) {
    if (p->b[from] != own) continue;
    for (int d = 0; d < 8; d++) {
      int to = step_[d][from];
      if (to >= 0 && p->b[to] == 0) push(l, from, to, NULL, 0, NULL, 0);
    }
  }
}

/* Morris. */
static int on_board(const Pos *p, int side) {
  int v = side == 0 ? 1 : -1, n = 0;
  for (int sq = 0; sq < 49; sq++) n += p->b[sq] == v;
  return n;
}

static int in_mill(const signed char *b, int sq) {
  int v = b[sq];
  if (!v) return 0;
  for (int k = 0; k < nmills_of[sq]; k++) {
    int *m = mills[mills_of[sq][k]];
    if (b[m[0]] == v && b[m[1]] == v && b[m[2]] == v) return 1;
  }
  return 0;
}

static int morris_lost(const Pos *p) {
  return p->hand[p->side] == 0 && on_board(p, p->side) < 3;
}

static void morris_add(const Pos *p, List *l, int from, int to, int own) {
  signed char nb[49];
  memcpy(nb, p->b, 49);
  if (from >= 0) nb[from] = 0;
  nb[to] = (signed char)own;
  int mill = 0;
  for (int k = 0; k < nmills_of[to]; k++) {
    int *m = mills[mills_of[to][k]];
    if (nb[m[0]] == own && nb[m[1]] == own && nb[m[2]] == own) mill = 1;
  }
  if (!mill) {
    push(l, from, to, NULL, 0, NULL, 0);
    return;
  }
  int all[24], na = 0, fr[24], nf = 0;
  for (int sq = 0; sq < 49; sq++) {
    if (nb[sq] != -own) continue;
    all[na++] = sq;
    if (!in_mill(nb, sq)) fr[nf++] = sq;
  }
  int *takes = nf ? fr : all, nt = nf ? nf : na;
  if (!nt) {
    push(l, from, to, NULL, 0, NULL, 0);
    return;
  }
  for (int i = 0; i < nt; i++) {
    short c = (short)takes[i];
    push(l, from, to, NULL, 0, &c, 1);
  }
}

static void gen_morris(const Pos *p, List *l) {
  if (morris_lost(p)) return;
  int own = p->side == 0 ? 1 : -1;
  if (p->hand[p->side] > 0) {
    for (int sq = 0; sq < 49; sq++)
      if (valid[sq] && p->b[sq] == 0) morris_add(p, l, -1, sq, own);
    return;
  }
  int flying = on_board(p, p->side) == 3;
  for (int from = 0; from < 49; from++) {
    if (p->b[from] != own) continue;
    if (flying) {
      for (int to = 0; to < 49; to++)
        if (valid[to] && p->b[to] == 0) morris_add(p, l, from, to, own);
    } else {
      for (int d = 0; d < 8; d++) {
        int to = step_[d][from];
        if (to >= 0 && p->b[to] == 0) morris_add(p, l, from, to, own);
      }
    }
  }
}

/* Hnefatafl. */
#define THRONE (tn * tn / 2)
static int is_corner(int sq) {
  return sq == 0 || sq == tn - 1 || sq == tn * (tn - 1) || sq == tn * tn - 1;
}
static int restricted(int sq) { return sq == THRONE || is_corner(sq); }
static const int TR[4] = {-1, 0, 1, 0}, TC[4] = {0, 1, 0, -1};

static int king_on_corner(const Pos *p) {
  return p->b[0] == -2 || p->b[tn - 1] == -2 || p->b[tn * (tn - 1)] == -2 ||
         p->b[tn * tn - 1] == -2;
}

/* The board as it is after [from]-[to], without copying it. */
static inline int after(const signed char *b, int sq, int from, int to, int piece) {
  return sq == from ? 0 : sq == to ? piece : b[sq];
}

static void tafl_add(const Pos *p, List *l, int from, int to, int piece) {
  const signed char *b = p->b;
  int sign = piece > 0 ? 1 : -1;
  short caps[4];
  int nc = 0;
  int r = to / tn, c = to % tn;
  for (int d = 0; d < 4; d++) {
    int r1 = r + TR[d], c1 = c + TC[d];
    if (r1 < 0 || r1 >= tn || c1 < 0 || c1 >= tn) continue;
    int victim = r1 * tn + c1, v = after(b, victim, from, to, piece);
    if (!v || (v > 0 ? 1 : -1) == sign) continue;
    if (v == -2) {
      /* The king: attackers on all four sides, or on three with the
         empty throne on the fourth; never on the edge. */
      if (r1 == 0 || r1 == tn - 1 || c1 == 0 || c1 == tn - 1) continue;
      int held = 1;
      for (int e = 0; e < 4 && held; e++) {
        int sq = (r1 + TR[e]) * tn + c1 + TC[e], x = after(b, sq, from, to, piece);
        held = x == 1 || (sq == THRONE && x == 0);
      }
      if (held) caps[nc++] = (short)victim;
      continue;
    }
    int r2 = r1 + TR[d], c2 = c1 + TC[d];
    if (r2 < 0 || r2 >= tn || c2 < 0 || c2 >= tn) continue;
    int sq = r2 * tn + c2, x = after(b, sq, from, to, piece);
    if (x ? (x > 0 ? 1 : -1) == sign : restricted(sq)) caps[nc++] = (short)victim;
  }
  push(l, from, to, NULL, 0, caps, nc);
}

static void gen_tafl(const Pos *p, List *l) {
  if (p->king_taken || king_on_corner(p)) return;
  int sign = p->side == 0 ? 1 : -1;
  for (int from = 0; from < N; from++) {
    int pc = p->b[from];
    if (!pc || (pc > 0 ? 1 : -1) != sign) continue;
    int king = pc == -2, r0 = from / tn, c0 = from % tn;
    for (int d = 0; d < 4; d++) {
      int r = r0 + TR[d], c = c0 + TC[d];
      while (r >= 0 && r < tn && c >= 0 && c < tn) {
        int to = r * tn + c;
        if (p->b[to]) break;
        if (!king && restricted(to)) break;
        tafl_add(p, l, from, to, pc);
        r += TR[d];
        c += TC[d];
      }
    }
  }
}

/* Konane. */
static void gen_konane(const Pos *p, List *l) {
  int own = p->side == 0 ? 1 : -1;
  int holes[64], nh = 0;
  for (int sq = 0; sq < 64; sq++)
    if (!p->b[sq]) holes[nh++] = sq;
  if (nh == 0) {
    static const int opening[4] = {0, 27, 36, 63};
    for (int i = 0; i < 4; i++) {
      short c = (short)opening[i];
      if (p->b[c] == own) push(l, -1, c, NULL, 0, &c, 1);
    }
    return;
  }
  if (nh == 1) {
    int h = holes[0];
    for (int d = 0; d < 4; d++) {
      int r = h / 8 + TR[d], c = h % 8 + TC[d];
      if (r < 0 || r > 7 || c < 0 || c > 7) continue;
      short sq = (short)(r * 8 + c);
      if (p->b[sq] == own) push(l, -1, sq, NULL, 0, &sq, 1);
    }
    return;
  }
  for (int from = 0; from < 64; from++) {
    if (p->b[from] != own) continue;
    for (int d = 0; d < 4; d++) {
      int r = from / 8, c = from % 8;
      short path[8], taken[8];
      int n = 0;
      for (;;) {
        int r1 = r + TR[d], c1 = c + TC[d], r2 = r1 + TR[d], c2 = c1 + TC[d];
        if (r2 < 0 || r2 > 7 || c2 < 0 || c2 > 7) break;
        if (p->b[r1 * 8 + c1] != -own || p->b[r2 * 8 + c2] != 0) break;
        taken[n] = (short)(r1 * 8 + c1);
        path[n] = (short)(r2 * 8 + c2);
        n++;
        push(l, from, path[n - 1], path, n, taken, n);
        r = r2;
        c = c2;
      }
    }
  }
}

/* Gomoku. */
static int run_len(const signed char *b, int sq, int stone, int dr, int dc) {
  int r0 = sq / 15, c0 = sq % 15, count = 1;
  for (int k = -1; k <= 1; k += 2) {
    int r = r0 + dr * k, c = c0 + dc * k;
    while (r >= 0 && r < 15 && c >= 0 && c < 15 && b[r * 15 + c] == stone) {
      count++;
      r += dr * k;
      c += dc * k;
    }
  }
  return count;
}

static const int GL[4][2] = {{0, 1}, {1, 0}, {1, 1}, {1, -1}};

static int makes_five(const signed char *b, int sq, int stone) {
  for (int i = 0; i < 4; i++) {
    int k = run_len(b, sq, stone, GL[i][0], GL[i][1]);
    if (game == GOMOKUSTD ? k == 5 : k >= 5) return 1;
  }
  return 0;
}

static void gen_gomoku(const Pos *p, List *l) {
  if (p->winner >= 0) return;
  for (int sq = 0; sq < 225; sq++)
    if (!p->b[sq]) push(l, -1, sq, NULL, 0, NULL, 0);
}

static void generate(Search *S, const Pos *p, List *l) {
  l->n = 0;
  switch (game) {
    case MORRIS: gen_morris(p, l); break;
    case TAFL: gen_tafl(p, l); break;
    case ALQ: gen_alquerque(S, p, l); break;
    case FAN: gen_fanorona(S, p, l); break;
    case FOX: gen_fox(S, p, l); break;
    case KONANE: gen_konane(p, l); break;
    default: gen_gomoku(p, l); break;
  }
}

static inline void set_sq(Pos *q, int sq, int v) {
  if (q->b[sq]) q->hash ^= zob[sq][q->b[sq] + 2];
  q->b[sq] = (signed char)v;
  if (v) q->hash ^= zob[sq][v + 2];
}

static void play(const Pos *p, const Move *m, Pos *q) {
  *q = *p;
  int own = p->side == 0 ? 1 : -1;
  if (game == TAFL)
    for (int i = 0; i < m->nc; i++) q->king_taken |= p->b[m->cap[i]] == -2;
  if (m->from >= 0) {
    int pc = p->b[m->from];
    set_sq(q, m->from, 0);
    for (int i = 0; i < m->nc; i++) set_sq(q, m->cap[i], 0);
    set_sq(q, m->to, pc);
  } else if (game == KONANE) {
    set_sq(q, m->to, 0); /* the opening: a stone is taken off */
  } else {
    if (game == MORRIS) {
      q->hash ^= zob_hand[p->side][p->hand[p->side]] ^ zob_hand[p->side][p->hand[p->side] - 1];
      q->hand[p->side]--;
    }
    set_sq(q, m->to, own);
    for (int i = 0; i < m->nc; i++) set_sq(q, m->cap[i], 0);
    if ((game == GOMOKU || game == GOMOKUSTD) && makes_five(q->b, m->to, own)) q->winner = p->side;
  }
  q->quiet = m->nc || (game == MORRIS && (p->hand[0] || p->hand[1])) ? 0 : p->quiet + 1;
  q->side = 1 - p->side;
  q->hash ^= zob_side;
}

/* Alquerque and fanorona with one man each: drawn unless a side can force
 * a win. Solved once, backwards from the ends: 1 the side to move wins, -1
 * it loses, 0 nobody can force anything. */
static signed char *bare_table[2];

static int two_men(const Pos *p, int *own, int *other) {
  int mine = p->side == 0 ? 1 : -1, n = 0;
  *own = *other = -1;
  for (int sq = 0; sq < N; sq++) {
    if (!p->b[sq]) continue;
    if (++n > 2) return 0;
    if (p->b[sq] == mine) *own = sq;
    else *other = sq;
  }
  return n == 2 && *own >= 0 && *other >= 0;
}

static void generate(Search *S, const Pos *p, List *l);

static void bare_solve(Search *S) {
  int g = game == FAN;
  signed char *t = calloc((size_t)(2 * N * N), 1);
  if (!t) exit(1);
  static Move ms[MAXM];
  for (int changed = 1; changed;) {
    changed = 0;
    for (int side = 0; side < 2; side++)
      for (int a = 0; a < N; a++)
        for (int b = 0; b < N; b++) {
          signed char *x = &t[(side * N + a) * N + b];
          if (a == b || *x) continue;
          Pos p, q;
          memset(&p, 0, sizeof p);
          p.side = (signed char)side;
          p.quiet = 40;
          p.b[a] = side == 0 ? 1 : -1;
          p.b[b] = (signed char)-p.b[a];
          List l = {ms, 0};
          generate(S, &p, &l);
          int win = 0, lost = 1;
          for (int i = 0; i < l.n && !win; i++) {
            if (l.m[i].nc) win = 1;
            else {
              play(&p, &l.m[i], &q);
              int v = t[((1 - side) * N + b) * N + l.m[i].to];
              win = v == -1;
              lost &= v == 1;
            }
          }
          if (win || lost) {
            *x = win ? 1 : -1;
            changed = 1;
          }
        }
  }
  bare_table[g] = t;
}

static int bare_draw(Search *S, const Pos *p) {
  int a, b;
  if (!two_men(p, &a, &b)) return 0;
  if (!bare_table[game == FAN]) bare_solve(S);
  return bare_table[game == FAN][(p->side * N + a) * N + b] == 0;
}

/* Result without looking at repetition: -2 play on, -1 draw, 0/1 the
 * winner. [nmoves]: legal moves of the side to move. */
static int result_of(Search *S, const Pos *p, int nmoves) {
  switch (game) {
    case MORRIS:
      if (morris_lost(p)) return 1 - p->side;
      if (!nmoves) return 1 - p->side;
      if (p->quiet >= 100) return -1;
      return -2;
    case TAFL:
      if (p->king_taken) return 0;
      if (king_on_corner(p)) return 1;
      if (!nmoves) return 1 - p->side;
      return -2;
    case FOX:
      if (geese_left(p) <= FOX_WINS_AT) return 1;
      if (!nmoves) return 1 - p->side;
      if (p->quiet >= 120) return -1;
      return -2;
    case ALQ:
      if (!nmoves) return 1 - p->side;
      if (bare_draw(S, p)) return -1;
      if (p->quiet >= 80) return -1;
      return -2;
    case FAN:
      if (!nmoves) return 1 - p->side;
      if (bare_draw(S, p)) return -1;
      if (p->quiet >= 100) return -1;
      return -2;
    case KONANE:
      if (!nmoves) return 1 - p->side;
      return -2;
    default:
      if (p->winner >= 0) return p->winner;
      if (!nmoves) return -1;
      return -2;
  }
}

/* ---------------------------------------------------------- evaluate */

#ifndef BC_NO_NETS
#include "nets/morris.h"
#include "nets/hnefatafl.h"
#include "nets/tablut.h"
#include "nets/brandubh.h"
#include "nets/alquerque.h"
#include "nets/fanorona.h"
#include "nets/foxgeese.h"
#include "nets/foxgeese17.h"
#include "nets/konane.h"
#include "nets/gomoku.h"
#include "nets/gomokustd.h"
static const Net *const nets[] = {&net_morris,   &net_hnefatafl, &net_tablut,     &net_brandubh, &net_alquerque,
                                  &net_fanorona, &net_foxgeese,  &net_foxgeese17, &net_konane};
#endif

/* The most pieces a game starts with, for the network's phases. */
static int most_men(void) {
  switch (game) {
    case MORRIS: return 18;
    case TAFL: return tn == 11 ? 37 : tn == 9 ? 25 : 13;
    case ALQ: return 24;
    case FAN: return 44;
    case FOX: return fox17 ? 18 : 14;
    default: return 64;
  }
}

/* The network's inputs. Where both sides play alike the board is turned to
 * the side to move (own men, the other's men); in hnefatafl and fox and
 * geese every kind of piece has its plane, once for each side to move. */
static int features(const Pos *p, uint16_t *f) {
  int n = 0, s = p->side;
  if (game == TAFL || game == FOX) {
    int kinds = game == TAFL ? 3 : 2, base = s * kinds * N;
    for (int sq = 0; sq < N; sq++) {
      int v = p->b[sq];
      if (v) f[n++] = (uint16_t)(base + (v > 0 ? 0 : v == -1 ? 1 : 2) * N + sq);
    }
    return n;
  }
  for (int sq = 0; sq < N; sq++) {
    int v = p->b[sq];
    if (!v) continue;
    int t = !s ? sq : game == KONANE ? sq ^ 7 : N - 1 - sq;
    f[n++] = (uint16_t)(((v > 0) == (s == 0) ? 0 : N) + t);
  }
  if (game == MORRIS) {
    f[n++] = (uint16_t)(2 * N + p->hand[s]);
    f[n++] = (uint16_t)(2 * N + 10 + p->hand[1 - s]);
  }
  return n;
}
static inline int bucket_of(const Pos *p, int n) {
  if (game == MORRIS) n += p->hand[0] + p->hand[1] - 2;
  int b = (n - 1) * 8 / most_men();
  return b < 0 ? 0 : b > 7 ? 7 : b;
}

static int eval_tafl(const Pos *p) {
  int k = -1, att = 0, def = 0;
  for (int sq = 0; sq < N; sq++) {
    if (p->b[sq] == -2) k = sq;
    if (p->b[sq] == 1) att++;
    if (p->b[sq] == -1) def++;
  }
  if (k < 0) return p->side == 0 ? 5000 : -5000;
  int kr = k / tn, kc = k % tn, open = 0, near = 99, squeeze = 0, guards = 0;
  for (int d = 0; d < 4; d++) {
    int r = kr + TR[d], c = kc + TC[d], clear = 1;
    if (r >= 0 && r < tn && c >= 0 && c < tn && p->b[r * tn + c] == 1) squeeze++;
    while (r >= 0 && r < tn && c >= 0 && c < tn) {
      if (p->b[r * tn + c]) {
        clear = 0;
        break;
      }
      r += TR[d];
      c += TC[d];
    }
    open += clear;
  }
  const int corners[4] = {0, tn - 1, tn * (tn - 1), tn * tn - 1};
  for (int i = 0; i < 4; i++) {
    int cr = corners[i] / tn, cc = corners[i] % tn;
    int d = abs(cr - kr) + abs(cc - kc);
    if (d < near) near = d;
    int sr = cr == 0 ? 1 : -1, sc = cc == 0 ? 1 : -1;
    guards += p->b[cr * tn + cc + sc] == 1;
    guards += p->b[(cr + sr) * tn + cc] == 1;
    guards += p->b[(cr + sr) * tn + cc + sc] == 1;
  }
  /* Where the king's side can still go, step by step between the
     attackers: the corners it reaches and how far they are. When none is
     left the ring is closed, and the smaller it is the better. */
  signed char dist[MAXSQ];
  short queue[MAXSQ];
  memset(dist, -1, sizeof dist);
  int qh = 0, qt = 0, reach = 0, way = 0, room = 0;
  dist[k] = 0;
  queue[qt++] = (short)k;
  while (qh < qt) {
    int sq = queue[qh++], r = sq / tn, c = sq % tn;
    room++;
    for (int d = 0; d < 4; d++) {
      int nr = r + TR[d], nc = c + TC[d];
      if (nr < 0 || nr >= tn || nc < 0 || nc >= tn) continue;
      int n = nr * tn + nc;
      if (dist[n] >= 0 || p->b[n] == 1) continue;
      dist[n] = (signed char)(dist[sq] + 1);
      queue[qt++] = (short)n;
    }
  }
  for (int i = 0; i < 4; i++)
    if (dist[corners[i]] >= 0) {
      reach++;
      way += 24 - (dist[corners[i]] > 24 ? 24 : dist[corners[i]]);
    }
  int ring = reach ? reach * 40 + way * 3 : -500 + room * 3;
  int ds = def * 100 - att * 70 + open * 140 + (20 - near) * 12 - squeeze * 60 - guards * 15 + ring;
  return p->side == 1 ? ds : -ds;
}

/* By hand, before there were networks. */
static int hand_eval(Search *S, const Pos *p, int nmoves) {
  int score = 0;
  switch (game) {
    case TAFL: return eval_tafl(p);
    case KONANE: {
      Pos q = *p;
      q.side = 1 - p->side;
      List l = {S->tmp, 0};
      generate(S, &q, &l);
      return (nmoves - l.n) * 30;
    }
    case MORRIS:
      for (int s = 0; s < 2; s++) {
        int v = s == 0 ? 1 : -1, sc = (on_board(p, s) + p->hand[s]) * 100;
        for (int m = 0; m < nmills; m++) {
          int mine = 0, theirs = 0;
          for (int k = 0; k < 3; k++) {
            mine += p->b[mills[m][k]] == v;
            theirs += p->b[mills[m][k]] == -v;
          }
          if (!theirs && mine == 2) sc += 30;
          if (!theirs && mine == 3) sc += 15;
        }
        for (int i = 0; i < 24; i++) {
          int sq = morris_pts[i][0] * 7 + morris_pts[i][1], nb = 0;
          if (p->b[sq] != v) continue;
          for (int d = 0; d < 8; d += 2) {
            int n = step_[d][sq];
            if (n < 0) continue;
            nb++;
            if (!p->b[n]) sc += 4;
          }
          if (nb == 4) sc += 6;
        }
        score += s == 0 ? sc : -sc;
      }
      return p->side == 0 ? score : -score;
    case FOX: {
      int geese = geese_left(p), fox = -1, fm = 0, fj = 0, shape = 0;
      for (int sq = 0; sq < 49; sq++)
        if (p->b[sq] == -1) fox = sq;
      for (int d = 0; d < 8 && fox >= 0; d++) {
        int n = step_[d][fox];
        if (n < 0) continue;
        if (!p->b[n]) fm++;
        else if (step_[d][n] >= 0 && !p->b[step_[d][n]]) fj++;
      }
      for (int sq = 0; sq < 49; sq++) {
        if (p->b[sq] != 1) continue;
        static const int behind[3] = {4, 3, 5};
        for (int k = 0; k < 3; k++) {
          int b = step_[behind[k]][sq];
          if (b >= 0 && p->b[b] == 1) shape += 4;
        }
        shape += (6 - sq / 7) * 2;
      }
      int gs = (geese - FOX_WINS_AT) * 120 - fm * 25 - fj * 90 + shape;
      return p->side == 0 ? gs : -gs;
    }
    default:
      for (int sq = 0; sq < N; sq++) {
        int v = p->b[sq];
        if (!v) continue;
        int r = sq / W, c = sq % W, val = 100 + (((r + c) & 1) ? 0 : 6);
        val += (W / 2 - abs(c - W / 2)) * 2;
        if (game == ALQ && ((v > 0 && r == 0) || (v < 0 && r == H - 1))) val -= 12;
        score += v > 0 ? val : -val;
      }
      return (p->side == 0 ? score : -score) + nmoves * 2;
  }
}

/* Plies without a capture after which the game is drawn (0: never). */
static int quiet_limit(void) {
  return game == MORRIS || game == FAN ? 100 : game == FOX ? 120 : game == ALQ ? 80 : 0;
}

/* Games whose network corrects the evaluation by hand instead of taking
 * its place: what counts there (free jumps in konane, the king's open
 * roads in hnefatafl, the fox's jumps) is a matter of moves, which a small
 * network does not see in the men alone. */
static int hybrid(void) {
  return game == KONANE || game == TAFL || game == FOX || game == MORRIS;
}

static int evaluate(Search *S, const Pos *p, int nmoves) {
  int v;
#ifndef BC_NO_NETS
  const Net *net = current < 9 ? nets[current] : NULL;
  if (net && net->inputs) {
    uint16_t f[128];
    int n = features(p, f);
    v = net_eval(net, f, n, bucket_of(p, n));
    if (hybrid()) v += hand_eval(S, p, nmoves);
  } else
#endif
    v = hand_eval(S, p, nmoves);
  /* Nearer to the draw an advantage is worth less; not in fox and geese,
     where the geese win by many quiet moves. */
  int lim = game == FOX ? 0 : quiet_limit();
  if (lim && p->quiet > 10) v = v * (lim + 20 - p->quiet) / (lim + 10);
  return v > 20000 ? 20000 : v < -20000 ? -20000 : v;
}

/* ----------------------------------------------------------- search */

#define WIN 30000
#define MATE_BOUND (WIN - 1000)
#define NOEVAL 32100

typedef struct {
  uint64_t key;
  int16_t score, eval;
  uint8_t depth, flag; /* 1 upper, 2 lower, 3 exact */
  uint16_t move;       /* move_key */
} TT;
/* The key is stored xored with the rest, so an entry torn by two threads
 * does not match. */
static inline uint64_t tt_rest(const TT *e) {
  uint64_t x;
  memcpy(&x, (const char *)e + 8, 8);
  return x;
}
static TT *tt;
static uint64_t tt_mask;
static int tt_mb = 32;

static void tt_alloc(int mb) {
  free(tt);
  tt = table_alloc(mb, sizeof(TT), &tt_mask);
  tt_mb = mb;
  if (g_tt) g_tables(mb);
}

static Pos pos;
static uint64_t hist[4096];
static int hist_len;
static int multipv = 1, skill = 20;
static int64_t soft_nodes = 0;


static void clear_tables(void) {
  memset(tt, 0, (tt_mask + 1) * sizeof(TT));
  for (int i = 0; i < n_threads; i++) {
    memset(threads[i]->history, 0, sizeof threads[i]->history);
    memset(threads[i]->counter, 0, sizeof threads[i]->counter);
    memset(threads[i]->g.g_history, 0, sizeof threads[i]->g.g_history);
  }
  g_clear();
}

/* A number that tells moves apart (the captured set in any order). */
static uint16_t move_key(const Move *m) {
  uint32_t k = (uint32_t)(m->from + 2) * 2654435761u;
  k = (k ^ (uint32_t)(m->to + 1)) * 2246822519u;
  for (int i = 0; i < m->np; i++) k = (k ^ (uint32_t)(m->path[i] + 7)) * 3266489917u;
  uint32_t c = 0;
  for (int i = 0; i < m->nc; i++) c += (uint32_t)(m->cap[i] + 3) * 668265263u;
  k ^= c;
  k ^= k >> 15;
  return (uint16_t)k ? (uint16_t)k : 1;
}

/* The positions of the game so far with how often each was there, in a
   small open-addressing set built when a search starts. */
#define HSET 16384
static uint64_t hset[HSET];
static uint8_t hset_n[HSET];
static void hset_build(void) {
  memset(hset, 0, sizeof hset);
  memset(hset_n, 0, sizeof hset_n);
  for (int i = 0; i < hist_len; i++) {
    uint64_t h = hist[i] | 1;
    size_t k = (size_t)(h >> 7) & (HSET - 1);
    while (hset[k] && hset[k] != h) k = (k + 1) & (HSET - 1);
    hset[k] = h;
    if (hset_n[k] < 9) hset_n[k]++;
  }
}
static int times_seen(uint64_t h) {
  h |= 1;
  size_t k = (size_t)(h >> 7) & (HSET - 1);
  while (hset[k]) {
    if (hset[k] == h) return hset_n[k];
    k = (k + 1) & (HSET - 1);
  }
  return 0;
}

/* No repetition in games where every move changes the board for good. */
static int repeated(Search *S, const Pos *p, int ply) {
  if (ply == 0 || game == KONANE || (game != TAFL && p->quiet == 0)) return 0;
  for (int i = ply - 2; i >= 0; i -= 2)
    if (S->path_h[i] == p->hash) return 1;
  return times_seen(p->hash) >= (game == FOX ? 1 : 2);
}

/* Mate scores are stored relative to the node, so a mate found at one
   depth reads right at another. */
static int to_tt(int s, int ply) { return s > MATE_BOUND ? s + ply : s < -MATE_BOUND ? s - ply : s; }
static int from_tt(int s, int ply) { return s > MATE_BOUND ? s - ply : s < -MATE_BOUND ? s + ply : s; }

static inline int tick(Search *S) {
  if (stop_flag) return 1;
  S->nodes++;
  if (max_nodes && S->nodes >= max_nodes) stop_flag = 1;
  else if ((S->nodes & 511) == 0) time_up();
  return stop_flag;
}

typedef struct {
  int s[MAXM];
  short i[MAXM];
  uint16_t k[MAXM];
} Order;

/* The hash move, captures (the most taken first), killers, the usual
   answer to the last move, and the quiet moves by their history. */
static void score_moves(Search *S, const Pos *p, const List *l, Order *o, uint16_t first, int ply) {
  uint16_t answer = ply > 0 ? S->counter[S->last_move[ply - 1][0] + 1][S->last_move[ply - 1][1]] : 0;
  for (int i = 0; i < l->n; i++) {
    const Move *m = &l->m[i];
    uint16_t k = o->k[i] = move_key(m);
    o->i[i] = (short)i;
    if (first && k == first) o->s[i] = 1 << 30;
    else if (m->nc) {
      int king = 0;
      if (game == TAFL)
        for (int c = 0; c < m->nc; c++) king |= p->b[m->cap[c]] == -2;
      o->s[i] = (1 << 26) + king * (1 << 25) + m->nc * 65536 + S->history[p->side][m->from + 1][m->to];
    } else if (k == S->killers[ply][0]) o->s[i] = (1 << 25) + 2;
    else if (k == S->killers[ply][1]) o->s[i] = (1 << 25) + 1;
    else if (k == answer) o->s[i] = 1 << 25;
    else o->s[i] = S->history[p->side][m->from + 1][m->to];
  }
}
static inline const Move *pick(const List *l, Order *o, int i, uint16_t *key) {
  int b = i;
  for (int k = i + 1; k < l->n; k++)
    if (o->s[k] > o->s[b]) b = k;
  int s = o->s[b];
  short x = o->i[b];
  o->s[b] = o->s[i];
  o->i[b] = o->i[i];
  o->s[i] = s;
  o->i[i] = x;
  *key = o->k[x];
  return &l->m[x];
}
static inline void bump(int16_t *h, int bonus) {
  int a = bonus < 0 ? -bonus : bonus;
  *h = (int16_t)(*h + bonus - *h * a / 16384);
}

static inline void pv_set(Search *S, int ply, const Move *m) {
  S->pv[ply][0] = *m;
  int n = S->pv_ply[ply + 1];
  if (n > 23) n = 23;
  memcpy(&S->pv[ply][1], &S->pv[ply + 1][0], sizeof(Move) * (size_t)n);
  S->pv_ply[ply] = (short)(n + 1);
}

/* At the horizon the captures are played out. Where taking is an
   obligation (alquerque) a side that can take may not stand still. */
static int qsearch(Search *S, const Pos *p, int alpha, int beta, int ply, int qply) {
  S->pv_ply[ply] = 0;
  if (tick(S)) return 0;
  if (ply > S->sel_depth) S->sel_depth = ply;
  List l = {S->movebuf[ply], 0};
  generate(S, p, &l);
  int res = result_of(S, p, l.n);
  if (res != -2) return res == -1 ? 0 : res == p->side ? WIN - ply : -WIN + ply;
  if (ply >= MAXPLY - 1) return evaluate(S, p, l.n);
  int best = -WIN + ply, must = game == ALQ && l.m[0].nc && qply < 12;
  if (!must) {
    best = evaluate(S, p, l.n);
    if (best >= beta || qply >= 8 || game == KONANE) return best;
    if (best > alpha) alpha = best;
    int n = 0;
    for (int i = 0; i < l.n; i++)
      if (l.m[i].nc) l.m[n++] = l.m[i];
    l.n = n;
    if (!n) return best;
  }
  Order o;
  score_moves(S, p, &l, &o, 0, ply);
  for (int i = 0; i < l.n; i++) {
    uint16_t k;
    const Move *m = pick(&l, &o, i, &k);
    if (game == FAN && qply >= 1 && i >= 3) break; /* the big takes only */
    Pos q;
    play(p, m, &q);
    S->last_move[ply][0] = m->from;
    S->last_move[ply][1] = m->to;
    S->path_h[ply] = p->hash;
    int v = -qsearch(S, &q, -beta, -alpha, ply + 1, qply + 1);
    if (stop_flag) return 0;
    if (v > best) {
      best = v;
      if (v > alpha) {
        alpha = v;
        pv_set(S, ply, m);
      }
      if (v >= beta) break;
    }
  }
  return best;
}

static int lmr[64][64];

static int negamax(Search *S, const Pos *p, int depth, int alpha, int beta, int ply, int null_ok) {
  if (depth <= 0) {
    if (repeated(S, p, ply)) return 0;
    return qsearch(S, p, alpha, beta, ply, 0);
  }
  S->pv_ply[ply] = 0;
  if (tick(S)) return 0;
  if (ply > S->sel_depth) S->sel_depth = ply;
  if (repeated(S, p, ply)) return 0;
  List l = {S->movebuf[ply], 0};
  generate(S, p, &l);
  int res = result_of(S, p, l.n);
  if (res != -2) return res == -1 ? 0 : res == p->side ? WIN - ply : -WIN + ply;
  if (ply >= MAXPLY - 1) return evaluate(S, p, l.n);
  if (alpha < -WIN + ply) alpha = -WIN + ply;
  if (beta > WIN - ply - 1) beta = WIN - ply - 1;
  if (alpha >= beta) return alpha;
  int pvn = beta - alpha > 1, lim = quiet_limit();
  TT *slot = &tt[p->hash & tt_mask], entry = *slot;
  const TT *e = &entry;
  uint16_t ttmove = 0;
  int raw = NOEVAL, hit = (e->key ^ tt_rest(e)) == p->hash, tts = 0;
  if (hit) {
    ttmove = e->move;
    raw = e->eval;
    tts = from_tt(e->score, ply);
    if (!pvn && e->depth >= depth && !(lim && p->quiet > lim - 24) &&
        (e->flag == 3 || (e->flag == 2 && tts >= beta) || (e->flag == 1 && tts <= alpha)))
      return tts;
  }
  /* A single answer costs no depth. */
  if (l.n == 1 && ply < 60) depth++;
  if (raw == NOEVAL) raw = evaluate(S, p, l.n);
  int ev = raw, taking = l.m[0].nc && (game == ALQ || game == FAN);
  if (hit && (e->flag == 3 || (e->flag == 2 && tts > ev) || (e->flag == 1 && tts < ev))) ev = tts;
  if (!pvn && !taking && depth <= 5 && game != FOX && ev - 95 * depth >= beta && ev < MATE_BOUND && beta > -MATE_BOUND) return ev;
  if (null_ok && !pvn && game == TAFL && depth >= 3 && ev >= beta && beta > -MATE_BOUND) {
    Pos q = *p;
    q.side = (signed char)(1 - p->side);
    q.hash ^= zob_side;
    q.quiet = 0;
    S->last_move[ply][0] = -1;
    S->last_move[ply][1] = 0;
    S->path_h[ply] = p->hash;
    int v = -negamax(S, &q, depth - 3 - depth / 5, -beta, -beta + 1, ply + 1, 0);
    if (stop_flag) return 0;
    if (v >= beta) return v > MATE_BOUND ? beta : v;
    generate(S, p, &l); /* the list was kept, the lines were not */
    S->pv_ply[ply] = 0;
  }
  if (!ttmove && depth >= 5) depth--;
  Order o;
  score_moves(S, p, &l, &o, ttmove, ply);
  int a0 = alpha, best = -WIN * 2;
  uint16_t bkey = 0;
  S->path_h[ply] = p->hash;
  S->killers[ply + 1][0] = S->killers[ply + 1][1] = 0;
  int tried[64], nt = 0;
  for (int i = 0; i < l.n; i++) {
    uint16_t mk;
    const Move *m = pick(&l, &o, i, &mk);
    int16_t *h = &S->history[p->side][m->from + 1][m->to];
    int quiet = !m->nc;
    if (!pvn && quiet && best > -MATE_BOUND && depth <= 4 && l.n > 6) {
      if (i >= 5 + depth * depth * 2 + l.n / 12) break;
      if (ev + 100 + 110 * depth <= alpha && mk != ttmove) continue;
    }
    Pos q;
    play(p, m, &q);
    S->last_move[ply][0] = m->from;
    S->last_move[ply][1] = m->to;
    int v;
    if (i == 0) {
      v = -negamax(S, &q, depth - 1, -beta, -alpha, ply + 1, 1);
    } else {
      int r = 0;
      if (depth >= 3 && i >= 2 + pvn && (quiet || taking)) {
        r = lmr[depth > 63 ? 63 : depth][i > 63 ? 63 : i] - (pvn ? 700 : 0) - *h / 12;
        if (mk == S->killers[ply][0] || mk == S->killers[ply][1]) r -= 1024;
        r = r < 0 ? 0 : r / 1024;
        if (r > depth - 2) r = depth - 2;
      }
      v = -negamax(S, &q, depth - 1 - r, -alpha - 1, -alpha, ply + 1, 1);
      if (r && v > alpha && !stop_flag) v = -negamax(S, &q, depth - 1, -alpha - 1, -alpha, ply + 1, 1);
      if (v > alpha && v < beta && !stop_flag) v = -negamax(S, &q, depth - 1, -beta, -alpha, ply + 1, 1);
    }
    if (stop_flag) return 0;
    if (v > best) {
      best = v;
      if (v > alpha) {
        bkey = mk;
        alpha = v;
        if (pvn) pv_set(S, ply, m);
      }
    }
    if (alpha >= beta) {
      int bonus = depth * 180 > 1800 ? 1800 : depth * 180;
      if (quiet) {
        if (S->killers[ply][0] != mk) {
          S->killers[ply][1] = S->killers[ply][0];
          S->killers[ply][0] = mk;
        }
        if (ply > 0) S->counter[S->last_move[ply - 1][0] + 1][S->last_move[ply - 1][1]] = mk;
      }
      bump(h, bonus);
      for (int x = 0; x < nt; x++) bump(&S->history[p->side][l.m[tried[x]].from + 1][l.m[tried[x]].to], -bonus);
      break;
    }
    if (nt < 64) tried[nt++] = o.i[i];
  }
  TT now = {0, (int16_t)to_tt(best, ply), (int16_t)raw, (uint8_t)(depth > 255 ? 255 : depth),
            (uint8_t)(best <= a0 ? 1 : best >= beta ? 2 : 3), (uint16_t)(bkey || !hit ? bkey : ttmove)};
  now.key = p->hash ^ tt_rest(&now);
  *slot = now;
  return best;
}


static void score_text(int v, char *o, size_t n) {
  if (v > MATE_BOUND) snprintf(o, n, "mate %d", (WIN - v + 1) / 2);
  else if (v < -MATE_BOUND) snprintf(o, n, "mate -%d", (WIN + v + 1) / 2);
  else snprintf(o, n, "cp %d", v);
}

static void print_line(Search *S, int depth, int k, const RootMove *r) {
  char sc[32], text[2048], id[256];
  int o = 0;
  score_text(r->score, sc, sizeof sc);
  move_id(&r->m, id);
  o += snprintf(text, sizeof text, " %s", id);
  for (int i = 0; i < r->len && o < 1700; i++) {
    move_id(&r->line[i], id);
    o += snprintf(text + o, sizeof text - (size_t)o, " %s", id);
  }
  int64_t ms = now_ms() - start_ms, all = g_all_nodes();
  say("info depth %d seldepth %d multipv %d score %s nodes %lld nps %lld time %lld pv%s", depth, S->sel_depth, k, sc,
      (long long)all, (long long)(ms > 0 ? all * 1000 / ms : all), (long long)ms, text);
}

/* Iterative deepening over the root moves: rm[0] is the best. [lines]
 * moves get an exact score; their number back. */
static int iterate(Search *S, int lines, int cap, int show) {
  int got = 0;
  /* Helper threads start a step apart, so they are not all alike. */
  for (int depth = 1 + (S->id & 1); depth <= cap; depth++) {
    S->path_h[0] = pos.hash;
    int cut = 0;
    for (int k = 0; k < lines; k++) {
      int alpha = -WIN * 2, d = 45, lo = -WIN * 2;
      if (depth >= 4 && got > k && abs(S->rm[k].score) < MATE_BOUND) lo = S->rm[k].score - d;
      for (;;) {
        alpha = lo;
        int found = -1;
        for (int i = k; i < S->nroot; i++) {
          Pos q;
          play(&pos, &S->rm[i].m, &q);
          S->last_move[0][0] = S->rm[i].m.from;
          S->last_move[0][1] = S->rm[i].m.to;
          int v;
          if (i == k) v = -negamax(S, &q, depth - 1, -WIN * 2, -alpha, 1, 1);
          else {
            int r = depth >= 4 && i > k + 5 && !S->rm[i].m.nc ? 1 + (i > k + 20) : 0;
            v = -negamax(S, &q, depth - 1 - r, -alpha - 1, -alpha, 1, 1);
            if (r && v > alpha && !stop_flag) v = -negamax(S, &q, depth - 1, -alpha - 1, -alpha, 1, 1);
            if (v > alpha && !stop_flag) v = -negamax(S, &q, depth - 1, -WIN * 2, -alpha, 1, 1);
          }
          if (stop_flag) {
            cut = 1;
            break;
          }
          if (v > alpha) {
            /* Proven better than all before it: moves to the front. */
            alpha = v;
            S->rm[i].score = v;
            S->rm[i].len = S->pv_ply[1] > 23 ? 23 : S->pv_ply[1];
            memcpy(S->rm[i].line, S->pv[1], sizeof(Move) * (size_t)S->rm[i].len);
            S->moved = S->rm[i];
            for (int x = i; x > k; x--) S->rm[x] = S->rm[x - 1];
            S->rm[k] = S->moved;
            found = k;
          }
        }
        if (cut || found >= 0 || lo <= -WIN * 2) break;
        d *= 4; /* all failed low: a wider window */
        lo = d > 1500 ? -WIN * 2 : lo - d;
      }
      if (cut) break;
      if (show && k < show) print_line(S, depth, k + 1, &S->rm[k]);
    }
    if (cut) break;
    got = lines;
    if (abs(S->rm[0].score) > MATE_BOUND && !infinite_go && lines == 1 && depth > WIN - abs(S->rm[0].score)) break;
    if (soft_nodes && S->nodes >= soft_nodes) break;
    if (infinite_go) continue;
    if (now_ms() - start_ms > soft_ms * 55 / 100) break;
    if (S->nroot == 1 && depth >= 6 && hard_ms < NO_LIMIT) break;
  }
  return got;
}

/* Fills rm[] and clears what belongs to one search. */
static void prepare_root(Search *S) {
  S->nodes = 0;
  S->sel_depth = 0;
  memset(S->killers, 0, sizeof S->killers);
  for (int s = 0; s < 2; s++)
    for (int a = 0; a <= MAXSQ; a++)
      for (int b = 0; b < MAXSQ; b++) S->history[s][a][b] /= 2;
  if (!S->id) hset_build();
  List l = {S->movebuf[0], 0};
  generate(S, &pos, &l);
  S->nroot = l.n;
  Order o;
  TT root_entry = tt[pos.hash & tt_mask];
  score_moves(S, &pos, &l, &o, root_entry.key == (pos.hash ^ tt_rest(&root_entry)) ? root_entry.move : 0, 0);
  for (int i = 0; i < l.n; i++) {
    uint16_t k;
    S->rm[i].m = *pick(&l, &o, i, &k);
    S->rm[i].score = -WIN * 2;
    S->rm[i].len = 0;
  }
}

static int is_gomoku(void) { return game == GOMOKU || game == GOMOKUSTD; }

static void gomoku_ready(void) {
  g_prepare(game == GOMOKUSTD);
  if (!g_tt) g_tables(tt_mb);
}

static void gomoku_board(GBoard *g, const Pos *p) {
  g_setup(g, game == GOMOKUSTD);
  for (int s = 0; s < GCELLS; s++)
    if (p->b[s]) g_put(g, s, p->b[s] < 0);
  g->side = p->side;
  if (g->side) g->hash ^= g_zob_side;
  g->winner = p->winner;
}

/* The positions read by all threads so far. */
static int64_t g_all_nodes(void) {
  int64_t n = 0;
  for (int i = 0; i < n_threads; i++) n += threads[i]->nodes + threads[i]->g.g_nodes;
  return n;
}

/* Helper threads search the same position with tables of their own and
 * leave what they find in the shared hash table. */
static void *helper_main(void *arg) {
  Search *S = arg;
  if (is_gomoku()) {
    GBoard *g = malloc(sizeof *g);
    if (!g) return NULL;
    GLineOut l[8];
    gomoku_board(g, &pos);
    g_think(&S->g, g, 1, GPLY - 28, 0, l);
    free(g);
  } else {
    prepare_root(S);
    iterate(S, 1, MAXPLY - 20, 0);
  }
  return NULL;
}
static pthread_t helper[MAX_THREADS];
static int helpers = 0;
static void helpers_start(void) {
  helpers = 0;
  for (int i = 0; i < n_threads; i++) threads[i]->nodes = threads[i]->g.g_nodes = 0;
  if (skill < 20 || max_nodes) return;
  for (int i = 1; i < n_threads; i++) {
    if (big_thread(&helper[helpers], helper_main, threads[i])) break;
    helpers++;
  }
}
static void helpers_stop(void) {
  stop_flag = 1;
  for (int i = 0; i < helpers; i++) pthread_join(helper[i], NULL);
  helpers = 0;
}

static void set_threads(int n) {
  if (n > MAX_THREADS) n = MAX_THREADS;
  while (n_threads > n) free(threads[--n_threads]);
  while (n_threads < n) {
    Search *t = calloc(1, sizeof(Search));
    if (!t) return;
    t->id = t->g.id = n_threads;
    threads[n_threads++] = t;
  }
}

static void *search_main(void *arg) {
  (void)arg;
  char id[256];
  int cap = max_depth < MAXPLY - 20 ? max_depth : MAXPLY - 20;
  int noise = (20 - skill) * 12, weak = 1 + skill / 3;
  if (is_gomoku()) {
    static GBoard g;
    gomoku_ready();
    gomoku_board(&g, &pos);
    if (g.winner >= 0 || g.stones == GCELLS) {
      hold_answer();
      say("bestmove (none)");
      return NULL;
    }
    int want = skill < 20 && multipv < 6 ? 6 : multipv, room = GCELLS - g.stones;
    if (want > 8) want = 8;
    if (want > room) want = room;
    if (skill < 20 && weak < cap) cap = weak;
    GLineOut l[8];
    int first[GCELLS];
    g_moves(&S->g, &g, 0, -1, first, GCELLS);
    l[0].move = first[0];
    helpers_start();
    int got = g_think(&S->g, &g, want, cap, multipv, l), best = l[0].move, top = -GWIN * 3;
    for (int k = 0; k < got && skill < 20; k++) {
      int v = l[k].score + (int)(rng64() % (uint64_t)(2 * noise + 1)) - noise;
      if (v > top) top = v, best = l[k].move;
    }
    hold_answer();
    helpers_stop();
    say("bestmove -1-%d", best);
    return NULL;
  }
  prepare_root(S);
  if (!S->nroot) {
    hold_answer();
    say("bestmove (none)");
    return NULL;
  }
  helpers_start();
  int lines = multipv < S->nroot ? multipv : S->nroot, best = 0;
  if (skill < 20) {
    if (weak < cap) cap = weak;
    int want = lines < 6 ? (S->nroot < 6 ? S->nroot : 6) : lines, got = iterate(S, want, cap, multipv), top = -WIN * 3;
    for (int k = 0; k < got; k++) {
      int v = S->rm[k].score + (int)(rng64() % (uint64_t)(2 * noise + 1)) - noise;
      if (v > top) top = v, best = k;
    }
  } else {
    iterate(S, lines, cap, multipv);
  }
  hold_answer();
  helpers_stop();
  move_id(&S->rm[best].m, id);
  say("bestmove %s", id);
  return NULL;
}

/* --------------------------------------------------------- positions */

static void set_start(Pos *p) {
  memset(p, 0, sizeof *p);
  p->winner = -1;
  switch (game) {
    case MORRIS:
      p->hand[0] = p->hand[1] = 9;
      break;
    case TAFL: {
      int m = tn / 2;
      if (tn == 11) {
        for (int i = 3; i <= 7; i++) {
          p->b[i] = p->b[110 + i] = p->b[i * 11] = p->b[i * 11 + 10] = 1;
        }
        p->b[16] = p->b[104] = p->b[56] = p->b[64] = 1;
        static const int d[12][2] = {{3, 5}, {4, 4}, {4, 5}, {4, 6}, {5, 3}, {5, 4},
                                     {5, 6}, {5, 7}, {6, 4}, {6, 5}, {6, 6}, {7, 5}};
        for (int i = 0; i < 12; i++) p->b[d[i][0] * 11 + d[i][1]] = -1;
      } else {
        /* Tablut and brandubh: a cross of attackers, defenders around
           the king. */
        int arm = tn == 9 ? 1 : 0, reach = tn == 9 ? 2 : 1;
        for (int k = -arm; k <= arm; k++) {
          p->b[m + k] = p->b[(tn - 1) * tn + m + k] = 1;
          p->b[(m + k) * tn] = p->b[(m + k) * tn + tn - 1] = 1;
        }
        p->b[tn + m] = p->b[(tn - 2) * tn + m] = p->b[m * tn + 1] = p->b[m * tn + tn - 2] = 1;
        for (int k = 1; k <= reach; k++) {
          p->b[(m - k) * tn + m] = p->b[(m + k) * tn + m] = -1;
          p->b[m * tn + m - k] = p->b[m * tn + m + k] = -1;
        }
      }
      p->b[m * tn + m] = -2;
      break;
    }
    case ALQ:
      for (int sq = 0; sq < 10; sq++) {
        p->b[sq] = -1;
        p->b[24 - sq] = 1;
      }
      p->b[10] = p->b[11] = -1;
      p->b[13] = p->b[14] = 1;
      break;
    case FAN:
      memcpy(p->b, fan_start, 45);
      break;
    case FOX:
      for (int c = 0; c < 7; c++) p->b[28 + c] = 1;
      for (int r = 5; r <= 6; r++)
        for (int c = 2; c <= 4; c++) p->b[r * 7 + c] = 1;
      if (fox17) {
        /* Four more geese at the ends of the middle row; the fox in the
           middle. */
        p->b[21] = p->b[22] = p->b[26] = p->b[27] = 1;
        p->b[24] = -1;
      } else {
        p->b[3] = -1;
      }
      break;
    case KONANE:
      for (int sq = 0; sq < 64; sq++) p->b[sq] = ((sq / 8 + sq % 8) & 1) ? -1 : 1;
      break;
    default:
      break;
  }
  p->hash = hash_of(p);
}

/* "<side>;<rows>;<hand0>;<hand1>" as BoardCraft writes it, and as a fifth
   field, when a GUI knows them, the plies without a capture. */
static int read_code(const char *code, Pos *p) {
  Pos q;
  memset(&q, 0, sizeof q);
  q.winner = -1;
  const char *s = code;
  if (*s != '0' && *s != '1') return 0;
  q.side = (signed char)(*s - '0');
  s++;
  if (*s++ != ';') return 0;
  int r = 0, c = 0;
  while (*s && *s != ';' && *s != ' ') {
    if (*s == '/') {
      if (c != W) return 0;
      r++;
      c = 0;
      s++;
      continue;
    }
    if (*s >= '0' && *s <= '9') {
      int n = 0;
      while (*s >= '0' && *s <= '9') n = n * 10 + (*s++ - '0');
      c += n;
      continue;
    }
    if (r >= H || c >= W) return 0;
    if (*s >= 'A' && *s <= 'Z') q.b[r * W + c] = (signed char)(*s - 'A' + 1);
    else if (*s >= 'a' && *s <= 'z') q.b[r * W + c] = (signed char)-(*s - 'a' + 1);
    else return 0;
    c++;
    s++;
  }
  if (r != H - 1 || c != W) return 0;
  int kings = 0, foxes = 0;
  for (int sq = 0; sq < N; sq++) {
    int v = q.b[sq];
    if (!v) continue;
    /* Only the pieces and points this game has. */
    if (!valid[sq] || v > 1 || v < (game == TAFL ? -2 : -1)) return 0;
    kings += v == -2;
    foxes += v == -1;
  }
  if (kings > 1 || (game == FOX && foxes != 1)) return 0;
  if (*s == ';') {
    s++;
    q.hand[0] = (signed char)atoi(s);
    while (*s && *s != ';' && *s != ' ') s++;
    if (*s == ';') {
      s++;
      q.hand[1] = (signed char)atoi(s);
      while (*s && *s != ';' && *s != ' ') s++;
      if (*s == ';' && s[1] >= '0' && s[1] <= '9') q.quiet = (short)(atoi(s + 1) % 1000);
    }
  }
  if (game != MORRIS) q.hand[0] = q.hand[1] = 0;
  if (q.hand[0] < 0 || q.hand[0] > 9) q.hand[0] = 0;
  if (q.hand[1] < 0 || q.hand[1] > 9) q.hand[1] = 0;
  if (game == GOMOKU || game == GOMOKUSTD)
    for (int sq = 0; sq < 225 && q.winner < 0; sq++)
      if (q.b[sq] && makes_five(q.b, sq, q.b[sq])) q.winner = (signed char)(q.b[sq] > 0 ? 0 : 1);
  if (game == TAFL && !kings) q.king_taken = 1;
  q.hash = hash_of(&q);
  *p = q;
  return 1;
}

static int play_id(Search *S, Pos *p, const char *id) {
  static Move ms[MAXM];
  List l = {ms, 0};
  generate(S, p, &l);
  char buf[256];
  for (int i = 0; i < l.n; i++) {
    move_id(&l.m[i], buf);
    if (!strcmp(buf, id)) {
      Pos q;
      play(p, &l.m[i], &q);
      *p = q;
      return 1;
    }
  }
  return 0;
}

/* A GUI that sends only the position each time leaves the engine blind to
 * repetitions and to the count of quiet moves. When the new position
 * follows from the last one by one or two moves, the game goes on. */
static void remember(void) {
  if (hist_len == 4096) {
    memmove(hist, hist + 1024, sizeof(uint64_t) * 3072);
    hist_len = 3072;
  }
  hist[hist_len++] = pos.hash;
}
static int follows(Search *S, uint64_t to, int side) {
  static Move a[MAXM], b[MAXM];
  List l = {a, 0}, k = {b, 0};
  if (is_gomoku()) return 0;
  generate(S, &pos, &l);
  if (result_of(S, &pos, l.n) != -2) return 0;
  Pos p, q;
  for (int i = 0; i < l.n; i++) {
    play(&pos, &l.m[i], &p);
    if (p.side == side) {
      if (p.hash != to) continue;
      remember();
      pos = p;
      return 1;
    }
    generate(S, &p, &k);
    if (result_of(S, &p, k.n) != -2) continue;
    for (int j = 0; j < k.n; j++) {
      play(&p, &k.m[j], &q);
      if (q.hash != to) continue;
      remember();
      pos = p;
      remember();
      pos = q;
      return 1;
    }
  }
  return 0;
}

static long long perft(Search *S, const Pos *p, int depth, int ply) {
  List l = {S->movebuf[ply], 0};
  generate(S, p, &l);
  if (depth <= 1 || result_of(S, p, l.n) != -2) return depth <= 0 ? 1 : l.n;
  long long n = 0;
  for (int i = 0; i < l.n; i++) {
    Pos q;
    play(p, &l.m[i], &q);
    n += perft(S, &q, depth - 1, ply + 1);
  }
  return n;
}

static void print_board(const Pos *p) {
  char out[1024];
  int o = 0;
  for (int r = 0; r < H; r++) {
    for (int c = 0; c < W; c++) {
      int v = p->b[r * W + c];
      out[o++] = (char)(!valid[r * W + c] ? ' ' : v == 0 ? '.' : v > 0 ? 'A' + v - 1 : 'a' - v - 1);
    }
    out[o++] = '\n';
  }
  out[o] = 0;
  say("%s%s, %s to move, hands %d %d, quiet %d", out, variants[current].name, p->side ? "second" : "first", p->hand[0],
      p->hand[1], p->quiet);
}

static void set_variant(int v) {
  current = v;
  tn = variants[v].tn;
  fox17 = variants[v].fox17;
  set_game(variants[v].game);
  set_start(&pos);
  hist_len = 0;
}

/* The result with repetitions, for match scripts: -2 going on, -1 drawn,
 * 0 / 1 the winner. */
static int full_result(Search *S) {
  static Move ms[MAXM];
  List l = {ms, 0};
  generate(S, &pos, &l);
  int r = result_of(S, &pos, l.n), seen = 0;
  if (r != -2 || is_gomoku() || game == KONANE) return r;
  for (int i = 0; i < hist_len; i++) seen += hist[i] == pos.hash;
  return seen >= 2 ? -1 : -2;
}

/* A fixed search of every game's start, like Stockfish's bench. */
static void bench(Search *S, int depth) {
  int saved = current, saved_skill = skill, saved_pv = multipv;
  skill = 20;
  multipv = 1;
  int64_t total = 0, t0 = now_ms();
  for (int v = 0; v < NVARIANTS; v++) {
    set_variant(v);
    clear_tables();
    char go[32];
    snprintf(go, sizeof go, " depth %d", depth);
    parse_go(go, 1);
    start_search();
    wait_search();
    total += S->nodes;
  }
  int64_t ms = now_ms() - t0;
  skill = saved_skill;
  multipv = saved_pv;
  set_variant(saved);
  clear_tables();
  say("===========================");
  say("Total time (ms) : %lld", (long long)ms);
  say("Nodes searched  : %lld", (long long)total);
  say("Nodes/second    : %lld", (long long)(ms > 0 ? total * 1000 / ms : total));
}

static void cmd_position(Search *S, char *line) {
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
    if (!t && p.hash == pos.hash) fresh = 0; /* the same again */
    else if (!t && follows(S, p.hash, p.side)) fresh = 0;
    else pos = p;
  }
  if (fresh) hist_len = 0;
  if (t && !strcmp(t, "moves")) {
    while ((t = next_token(NULL, &save)) != NULL) {
      uint64_t before = pos.hash;
      if (!play_id(S, &pos, t)) {
        say("info string illegal move %s", t);
        break;
      }
      if (hist_len < 4096) hist[hist_len++] = before;
    }
  }
}

#ifdef BC_DATAGEN
#include "datagen_gomoku.h"
#include "datagen_classics.h"
#endif

int main(int argc, char **argv) {
  for (int i = 0; i < MAXSQ; i++)
    for (int k = 0; k < 5; k++) zob[i][k] = rng64();
  zob_side = rng64();
  for (int s = 0; s < 2; s++)
    for (int k = 0; k < 10; k++) zob_hand[s][k] = rng64();
  for (int d = 1; d < 64; d++)
    for (int m = 1; m < 64; m++) lmr[d][m] = (int)(1024 * (0.35 + log(d) * log(m) / 2.3));
  net_init();
  g_init();
  if (net_gomoku.hidden) g_net[0] = &net_gomoku;
  if (net_gomokustd.hidden) g_net[1] = &net_gomokustd;
#if defined(__x86_64__) && defined(__GNUC__)
  if (__builtin_cpu_supports("avx2")) g_net_eval = g_net_avx2;
#endif
  tt_alloc(32);
  set_variant(0);
#ifdef BC_DATAGEN
  if (argc > 1 && !strcmp(argv[1], "datagen")) return datagen(argc - 2, argv + 2);
#endif
  if (argc > 1 && !strcmp(argv[1], "bench")) {
    bench(S, argc > 2 ? atoi(argv[2]) : 8);
    return 0;
  }
  static char line[131072];
  while (fgets(line, sizeof line, stdin)) {
    squeeze(line);
    char cmd[32] = {0};
    sscanf(line, "%31s", cmd);
    if (!strcmp(cmd, "uci")) {
      char vars[512];
      int o = 0;
      for (int v = 0; v < NVARIANTS; v++) o += snprintf(vars + o, sizeof vars - (size_t)o, " var %s", variants[v].name);
      say("id name " NAME);
      say("id author Bayram Kotan");
      say("option name UCI_Variant type combo default morris%s", vars);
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
      if (ieq(name, "UCI_Variant")) {
        for (int v = 0; v < NVARIANTS; v++)
          if (ieq(value, variants[v].name)) {
            if (v != current) clear_tables();
            set_variant(v);
          }
      } else if (ieq(name, "MultiPV")) {
        multipv = atoi(value) < 1 ? 1 : atoi(value) > 8 ? 8 : atoi(value);
      } else if (ieq(name, "Skill Level")) {
        skill = atoi(value) < 0 ? 0 : atoi(value) > 20 ? 20 : atoi(value);
      } else if (ieq(name, "Threads")) {
        if (atoi(value) > 0) set_threads(atoi(value));
      } else if (ieq(name, "Hash")) {
        if (atoi(value) > 0) tt_alloc(atoi(value));
      } else if (ieq(name, "Clear Hash")) {
        clear_tables();
      }
    } else if (!strcmp(cmd, "position")) {
      stop_search();
      cmd_position(S, line);
    } else if (!strcmp(cmd, "go")) {
      stop_search();
      if (is_gomoku()) gomoku_ready();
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
      static char out[MAXM * 40];
      List l = {ms, 0};
      generate(S, &pos, &l);
      char buf[256];
      int o = 0;
      out[0] = 0;
      for (int i = 0; i < l.n; i++) {
        move_id(&l.m[i], buf);
        if (o < (int)sizeof out - 256) o += snprintf(out + o, sizeof out - (size_t)o, " %s", buf);
      }
      say("moves%s", out);
    } else if (!strcmp(cmd, "result")) {
      say("result %d", full_result(S));
    } else if (!strcmp(cmd, "side")) {
      say("side %d", pos.side);
    } else if (!strcmp(cmd, "eval")) {
      static Move ms[MAXM];
      List l = {ms, 0};
      generate(S, &pos, &l);
      if (is_gomoku()) {
        static GBoard g;
        gomoku_ready();
        gomoku_board(&g, &pos);
        say("eval %d (from the side to move)", g_evaluate(&g));
      } else {
        say("eval %d (from the side to move)", evaluate(S, &pos, l.n));
      }
    } else if (!strcmp(cmd, "d")) {
      print_board(&pos);
    } else if (!strcmp(cmd, "perft")) {
      stop_search();
      int d = atoi(line + 5);
      if (d > MAXPLY - 2) d = MAXPLY - 2;
      int64_t t0 = now_ms();
      long long n = perft(S, &pos, d, 0);
      say("perft %d %lld (%lld ms)", d, n, (long long)(now_ms() - t0));
    } else if (!strcmp(cmd, "bench")) {
      stop_search();
      int d = atoi(line + 5);
      bench(S, d > 0 ? d : 8);
    }
  }
  stop_search();
  return 0;
}
