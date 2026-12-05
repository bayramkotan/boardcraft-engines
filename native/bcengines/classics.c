/*
 * BoardCraft Classics: BoardCraft's own engine for the old games of
 * BoardCraft Mobile 0.2.8: nine men's morris, hnefatafl (Fetlar rules,
 * 11 x 11), alquerque, fanorona, fox and geese, konane and gomoku
 * (freestyle and standard).
 *
 * Protocol: UCI with BoardCraft's own position codes and move ids, the
 * same the app writes:
 *   setoption name UCI_Variant value morris|hnefatafl|tablut|brandubh|alquerque|fanorona|
 *             foxgeese|foxgeese17|konane|gomoku|gomokustd
 *   position code <side>;<rows>;<hand0>;<hand1> [moves <id> ...]
 *   position startpos [moves <id> ...]
 *   go movetime <ms> | depth <n> | wtime ... | infinite
 *   -> info depth .. score cp .. pv <id>, bestmove <id>
 * Board rows run from the top; a piece of the first player is a capital
 * letter (1 = A), of the second a small one, empty runs are numbers. A
 * move id is "<from>-<to>" (squares numbered from the top left, row by
 * row; -1 = placed from the hand), with every stop of a jump, then
 * "x<taken>.<taken>" in ascending order. Extra commands: "moves" prints
 * the legal ids, "d" the board.
 *
 * Copyright (C) 2026 Bayram Kotan. GPL-3.0-or-later.
 */
#define NAME "BoardCraft Classics 1.3"
#include "common.h"

enum { MORRIS, TAFL, ALQ, FAN, FOX, KONANE, GOMOKU, GOMOKUSTD, NGAMES };
static const char *game_names[NGAMES] = {
    "morris", "hnefatafl", "alquerque", "fanorona",
    "foxgeese", "konane", "gomoku", "gomokustd"};
static int game = MORRIS;
/* Fox and geese with 17 geese (UCI_Variant foxgeese17): the fox starts
   in the middle and wins when 8 geese are left. */
static int fox17 = 0;
#define FOX_WINS_AT (fox17 ? 8 : 4)
/* Hnefatafl's board: 11 (Fetlar), 9 (tablut) or 7 (brandubh). */
static int tn = 11;
static int W = 7, H = 7, N = 49;

#define MAXSQ 225
#define MAXPATH 24
#define MAXCAP 32
#define MAXM 640
#define MAXPLY 64

typedef struct {
  short from, to;
  unsigned char np, nc;
  short path[MAXPATH];
  short cap[MAXCAP];
} Move;

typedef struct {
  signed char b[MAXSQ];
  int side, quiet;
  int hand[2];
  int winner;      /* gomoku: the side that made five, -1 */
  int king_taken;  /* hnefatafl */
  uint64_t hash;
} Pos;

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
static short jp[MAXPATH], jt[MAXCAP];
static int jnp, jnt;
static void line_jumps(const Pos *p, List *l, int from, int at, int enemy,
                       int complete, const int *dirs, int nd) {
  int further = 0;
  for (int k = 0; k < nd; k++) {
    int d = dirs[k];
    int over = step_[d][at];
    if (over < 0) continue;
    int land = step_[d][over];
    if (land < 0) continue;
    if (p->b[over] != enemy || in_list(jt, jnt, over)) continue;
    if (p->b[land] != 0 && land != from) continue;
    if (land == from || in_list(jp, jnp, land)) continue;
    if (jnp >= MAXPATH || jnt >= MAXCAP) continue;
    further = 1;
    jp[jnp++] = (short)land;
    jt[jnt++] = (short)over;
    if (!complete) push(l, from, land, jp, jnp, jt, jnt);
    line_jumps(p, l, from, land, enemy, complete, dirs, nd);
    jnp--;
    jnt--;
  }
  if (complete && !further && jnp > 0) push(l, from, jp[jnp - 1], jp, jnp, jt, jnt);
}

static const int all_dirs[8] = {0, 1, 2, 3, 4, 5, 6, 7};

static void gen_alquerque(const Pos *p, List *l) {
  int own = p->side == 0 ? 1 : -1;
  for (int sq = 0; sq < 25; sq++) {
    if (p->b[sq] != own) continue;
    jnp = jnt = 0;
    line_jumps(p, l, sq, sq, -own, 1, all_dirs, 8);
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

static void gen_fox(const Pos *p, List *l) {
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
  jnp = jnt = 0;
  line_jumps(p, l, fox, fox, 1, 0, all_dirs, 8);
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
static uint64_t seen_keys[MAXM];
static int nseen;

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

static void fan_add(List *l, int from, int to, const short *path, int np,
                    const short *cap, int nc) {
  uint64_t key = fan_key(from, to, path, np, cap, nc);
  for (int i = 0; i < nseen; i++)
    if (seen_keys[i] == key) return;
  if (nseen < MAXM) seen_keys[nseen++] = key;
  push(l, from, to, path, np, cap, nc);
}

static short fpath[MAXPATH], fcap[MAXCAP];
static int fnp, fnc;
static void fan_go(List *l, const signed char *b, int from, int at, int own,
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
      if (!nc || fnp >= MAXPATH || fnc + nc > MAXCAP) continue;
      signed char nb[45];
      memcpy(nb, b, 45);
      nb[to] = (signed char)own;
      nb[at] = 0;
      for (int i = 0; i < nc; i++) nb[caps[i]] = 0;
      fpath[fnp++] = (short)to;
      memcpy(fcap + fnc, caps, sizeof(short) * nc);
      fnc += nc;
      fan_add(l, from, to, fpath, fnp, fcap, fnc);
      if (!first) {
        visited[to] = 1;
        fan_go(l, nb, from, to, own, d, visited, first);
        visited[to] = 0;
      }
      fnp--;
      fnc -= nc;
    }
  }
}

static void gen_fanorona(const Pos *p, List *l) {
  int own = p->side == 0 ? 1 : -1;
  int first = p->side == 0 && !memcmp(p->b, fan_start, 45);
  nseen = 0;
  for (int from = 0; from < 45; from++) {
    if (p->b[from] != own) continue;
    unsigned char visited[45] = {0};
    visited[from] = 1;
    fnp = fnc = 0;
    fan_go(l, p->b, from, from, own, -1, visited, first);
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

static int hostile_to(const signed char *b, int sq, int victim_sign) {
  int v = b[sq];
  if (v) return (v > 0 ? 1 : -1) != victim_sign;
  if (is_corner(sq)) return 1;
  return sq == THRONE;
}

static int king_captured(const signed char *b, int k) {
  int r = k / tn, c = k % tn;
  if (r == 0 || r == tn - 1 || c == 0 || c == tn - 1) return 0;
  for (int d = 0; d < 4; d++) {
    int sq = (r + TR[d]) * tn + c + TC[d];
    if (b[sq] == 1) continue;
    if (sq == THRONE && b[sq] == 0) continue;
    return 0;
  }
  return 1;
}

static void tafl_add(const Pos *p, List *l, int from, int to, int piece) {
  signed char b[MAXSQ];
  memcpy(b, p->b, (size_t)N);
  b[to] = (signed char)piece;
  b[from] = 0;
  int sign = piece > 0 ? 1 : -1;
  short caps[4];
  int nc = 0;
  int r = to / tn, c = to % tn;
  for (int d = 0; d < 4; d++) {
    int r1 = r + TR[d], c1 = c + TC[d];
    if (r1 < 0 || r1 >= tn || c1 < 0 || c1 >= tn) continue;
    int victim = r1 * tn + c1, v = b[victim];
    if (!v || (v > 0 ? 1 : -1) == sign) continue;
    if (v == -2) {
      if (king_captured(b, victim)) caps[nc++] = (short)victim;
      continue;
    }
    int r2 = r1 + TR[d], c2 = c1 + TC[d];
    if (r2 < 0 || r2 >= tn || c2 < 0 || c2 >= tn) continue;
    if (hostile_to(b, r2 * tn + c2, v > 0 ? 1 : -1)) caps[nc++] = (short)victim;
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

static void generate(const Pos *p, List *l) {
  l->n = 0;
  switch (game) {
    case MORRIS: gen_morris(p, l); break;
    case TAFL: gen_tafl(p, l); break;
    case ALQ: gen_alquerque(p, l); break;
    case FAN: gen_fanorona(p, l); break;
    case FOX: gen_fox(p, l); break;
    case KONANE: gen_konane(p, l); break;
    default: gen_gomoku(p, l); break;
  }
}

static void play(const Pos *p, const Move *m, Pos *q) {
  *q = *p;
  int own = p->side == 0 ? 1 : -1;
  switch (game) {
    case MORRIS:
      if (m->from < 0) q->hand[p->side]--;
      else q->b[m->from] = 0;
      q->b[m->to] = (signed char)own;
      for (int i = 0; i < m->nc; i++) q->b[m->cap[i]] = 0;
      q->quiet = (m->nc || p->hand[0] || p->hand[1]) ? 0 : p->quiet + 1;
      break;
    case KONANE:
      if (m->from >= 0) {
        q->b[m->to] = p->b[m->from];
        q->b[m->from] = 0;
      }
      for (int i = 0; i < m->nc; i++) q->b[m->cap[i]] = 0;
      break;
    case GOMOKU:
    case GOMOKUSTD:
      q->b[m->to] = (signed char)own;
      if (makes_five(q->b, m->to, own)) q->winner = p->side;
      break;
    case TAFL: {
      signed char pc = p->b[m->from];
      q->b[m->to] = pc;
      q->b[m->from] = 0;
      for (int i = 0; i < m->nc; i++) {
        if (q->b[m->cap[i]] == -2) q->king_taken = 1;
        q->b[m->cap[i]] = 0;
      }
      break;
    }
    default: {
      signed char pc = p->b[m->from];
      q->b[m->from] = 0;
      for (int i = 0; i < m->nc; i++) q->b[m->cap[i]] = 0;
      q->b[m->to] = pc;
      q->quiet = m->nc ? 0 : p->quiet + 1;
    }
  }
  q->side = 1 - p->side;
  q->hash = hash_of(q);
}

/* Result without looking at repetition: -2 play on, -1 draw, 0/1 the
 * winner. [nmoves]: legal moves of the side to move. */
static int result_of(const Pos *p, int nmoves) {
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
      if (p->quiet >= 80) return -1;
      return -2;
    case FAN:
      if (!nmoves) return 1 - p->side;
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

static int eval_gomoku(const Pos *p) {
  static const int win[6] = {0, 1, 12, 150, 2500, 100000};
  int black = 0, white = 0;
  for (int i = 0; i < 4; i++) {
    int dr = GL[i][0], dc = GL[i][1];
    for (int r = 0; r < 15; r++)
      for (int c = 0; c < 15; c++) {
        int r4 = r + dr * 4, c4 = c + dc * 4;
        if (r4 < 0 || r4 >= 15 || c4 < 0 || c4 >= 15) continue;
        int bk = 0, wh = 0;
        for (int k = 0; k < 5; k++) {
          int v = p->b[(r + dr * k) * 15 + c + dc * k];
          if (v > 0) bk++;
          else if (v < 0) wh++;
        }
        if (!wh) black += win[bk];
        if (!bk) white += win[wh];
      }
  }
  int v = p->side == 0 ? black * 11 / 10 - white : white * 11 / 10 - black;
  v /= 4;
  /* Threats: a side to move with four in a window wins next move; two
     separate winning points of the other side cannot both be blocked; an
     open three of the side to move becomes an open four. */
  int me = p->side == 0 ? 1 : -1;
  int my4 = 0, their_pts[4], nt = 0, my3 = 0, their3 = 0;
  for (int i = 0; i < 4; i++) {
    int dr = GL[i][0], dc = GL[i][1];
    for (int r = 0; r < 15; r++)
      for (int c = 0; c < 15; c++) {
        int r4 = r + dr * 4, c4 = c + dc * 4;
        if (r4 < 0 || r4 >= 15 || c4 < 0 || c4 >= 15) continue;
        int mine = 0, theirs = 0, empty = -1;
        for (int k = 0; k < 5; k++) {
          int sq = (r + dr * k) * 15 + c + dc * k;
          int x = p->b[sq];
          if (x == me) mine++;
          else if (x) theirs++;
          else empty = sq;
        }
        if (mine == 4 && !theirs) my4 = 1;
        if (theirs == 4 && !mine && nt < 4) {
          int seen = 0;
          for (int j = 0; j < nt; j++) seen |= their_pts[j] == empty;
          if (!seen) their_pts[nt++] = empty;
        }
        /* An open three: three in the middle of a six-long window whose
           ends are empty (_XXX_ inside _ _ X X X _ _ or split). */
        if ((mine == 3 && !theirs) || (theirs == 3 && !mine)) {
          int r5 = r + dr * 5, c5 = c + dc * 5, rm = r - dr, cm = c - dc;
          int lo_ok = rm >= 0 && rm < 15 && cm >= 0 && cm < 15 && !p->b[rm * 15 + cm];
          int hi_ok = r5 >= 0 && r5 < 15 && c5 >= 0 && c5 < 15 && !p->b[r5 * 15 + c5];
          int ends = !p->b[r * 15 + c] && !p->b[r4 * 15 + c4];
          if (ends && (lo_ok || hi_ok)) {
            if (mine == 3) my3 = 1;
            else their3 = 1;
          }
        }
      }
  }
  {
    if (my4) return 30000;
    if (nt >= 2) return -30000;
    if (nt == 0 && my3) v += 4000;
    else if (nt == 0 && their3) v -= 600;
  }
  return v;
}

static int eval_tafl(const Pos *p) {
  int k = -1, att = 0, def = 0;
  for (int sq = 0; sq < N; sq++) {
    if (p->b[sq] == -2) k = sq;
    if (p->b[sq] == 1) att++;
    if (p->b[sq] == -1) def++;
  }
  if (k < 0) return p->side == 0 ? 50000 : -50000;
  int kr = k / tn, kc = k % tn, open = 0, near = 99, squeeze = 0, guards = 0;
  for (int d = 0; d < 4; d++) {
    int r = kr + TR[d], c = kc + TC[d], clear = 1;
    while (r >= 0 && r < tn && c >= 0 && c < tn) {
      if (p->b[r * tn + c]) {
        clear = 0;
        break;
      }
      r += TR[d];
      c += TC[d];
    }
    open += clear;
    r = kr + TR[d];
    c = kc + TC[d];
    if (r >= 0 && r < tn && c >= 0 && c < tn && p->b[r * tn + c] == 1) squeeze++;
  }
  const int corners[4] = {0, tn - 1, tn * (tn - 1), tn * tn - 1};
  for (int i = 0; i < 4; i++) {
    int cr = corners[i] / tn, cc = corners[i] % tn;
    int d = abs(cr - kr) + abs(cc - kc);
    if (d < near) near = d;
    /* Attackers on the squares next to the corner and diagonally in front
       of it. */
    int sr = cr == 0 ? 1 : -1, sc = cc == 0 ? 1 : -1;
    guards += p->b[cr * tn + cc + sc] == 1;
    guards += p->b[(cr + sr) * tn + cc] == 1;
    guards += p->b[(cr + sr) * tn + cc + sc] == 1;
  }
  int ds = def * 100 - att * 70 + open * 140 + (20 - near) * 12 - squeeze * 60 -
           guards * 15;
  return p->side == 1 ? ds : -ds;
}

static int evaluate(const Pos *p, int nmoves) {
  int score = 0;
  switch (game) {
    case GOMOKU:
    case GOMOKUSTD:
      return eval_gomoku(p);
    case TAFL:
      return eval_tafl(p);
    case KONANE: {
      Pos q = *p;
      q.side = 1 - p->side;
      static Move tmp[MAXM];
      List l = {tmp, 0};
      generate(&q, &l);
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
        for (int sq = 0; sq < 49; sq++) {
          if (p->b[sq] != v) continue;
          int nb = 0;
          for (int d = 0; d < 8; d++) {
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
      if (fox >= 0)
        for (int d = 0; d < 8; d++) {
          int n = step_[d][fox];
          if (n < 0) continue;
          if (!p->b[n]) fm++;
          else {
            int land = step_[d][n];
            if (land >= 0 && !p->b[land]) fj++;
          }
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

/* ----------------------------------------------------------- search */

#define WIN 100000
typedef struct {
  uint64_t key;
  int score;
  short depth;
  unsigned char flag;
  uint32_t best;  /* move_key of the best move, 0 none */
} TT;
static TT *tt;
static size_t tt_size;

static void tt_alloc(int mb) {
  free(tt);
  tt_size = ((size_t)mb << 20) / sizeof(TT);
  tt = calloc(tt_size, sizeof(TT));
}
static void tt_clear(void) { memset(tt, 0, tt_size * sizeof(TT)); }

static Pos pos;
static uint64_t hist[4096];
static int hist_len;
static uint64_t path_h[MAXPLY + 8];
static Move movebuf[MAXPLY + 2][MAXM];
static Move qbuf[MAXPLY + 2][MAXM];
static int multipv = 1, skill = 20;
static int64_t nodes;
static char best_id[160];
static int best_score, done_depth;

/* Move ordering: killers per ply, history per from/to. */
static uint32_t killers[MAXPLY + 8][2];
static int history[MAXSQ + 1][MAXSQ];

/* A number that tells moves apart (the captured set in any order). */
static uint32_t move_key(const Move *m) {
  uint32_t k = (uint32_t)(m->from + 2) * 2654435761u;
  k = (k ^ (uint32_t)(m->to + 1)) * 2246822519u;
  for (int i = 0; i < m->np; i++) k = (k ^ (uint32_t)(m->path[i] + 7)) * 3266489917u;
  uint32_t c = 0;
  for (int i = 0; i < m->nc; i++) c += (uint32_t)(m->cap[i] + 3) * 668265263u;
  k ^= c;
  return k ? k : 1;
}

/* The positions of the game so far, in a small open-addressing set built
   when a search starts: a repetition check costs one or two probes
   instead of a walk over the whole game. */
#define HSET 8192
static uint64_t hset[HSET];
static void hset_build(void) {
  memset(hset, 0, sizeof hset);
  for (int i = 0; i < hist_len; i++) {
    uint64_t h = hist[i] | 1;
    size_t k = (size_t)(h >> 7) & (HSET - 1);
    while (hset[k] && hset[k] != h) k = (k + 1) & (HSET - 1);
    hset[k] = h;
  }
}
static int in_hset(uint64_t h) {
  h |= 1;
  size_t k = (size_t)(h >> 7) & (HSET - 1);
  while (hset[k]) {
    if (hset[k] == h) return 1;
    k = (k + 1) & (HSET - 1);
  }
  return 0;
}

static int seen_before(uint64_t h, int ply) {
  if (ply == 0) return 0;
  for (int i = 0; i < ply; i++)
    if (path_h[i] == h) return 1;
  return in_hset(h);
}

/* Mate scores are stored relative to the node, so a mate found at one
   depth reads right at another. */
#define MATE_BOUND (WIN - 1000)
static int to_tt(int s, int ply) {
  return s > MATE_BOUND ? s + ply : s < -MATE_BOUND ? s - ply : s;
}
static int from_tt(int s, int ply) {
  return s > MATE_BOUND ? s - ply : s < -MATE_BOUND ? s + ply : s;
}


/* Gomoku: the points worth reading (wins, blocks, the best near ones). */
static int point_value(const signed char *b, int sq, int stone) {
  int v = 0, r0 = sq / 15, c0 = sq % 15;
  for (int i = 0; i < 4; i++) {
    int count = 1, open = 0;
    for (int k = -1; k <= 1; k += 2) {
      int r = r0 + GL[i][0] * k, c = c0 + GL[i][1] * k;
      while (r >= 0 && r < 15 && c >= 0 && c < 15 && b[r * 15 + c] == stone) {
        count++;
        r += GL[i][0] * k;
        c += GL[i][1] * k;
      }
      if (r >= 0 && r < 15 && c >= 0 && c < 15 && !b[r * 15 + c]) open++;
    }
    v += count >= 5 ? 100000
         : count == 4 ? (open == 2 ? 20000 : open == 1 ? 3000 : 0)
         : count == 3 ? (open == 2 ? 1500 : open == 1 ? 200 : 0)
         : count == 2 ? (open == 2 ? 120 : open == 1 ? 20 : 0)
                      : (open == 2 ? 8 : 2);
  }
  return v;
}

static void gomoku_candidates(const Pos *p, List *l) {
  l->n = 0;
  if (p->winner >= 0) return;
  int any = 0;
  for (int sq = 0; sq < 225; sq++) any |= p->b[sq] != 0;
  if (!any) {
    push(l, -1, 112, NULL, 0, NULL, 0);
    return;
  }
  int mine = p->side == 0 ? 1 : -1;
  int near[225], nn = 0;
  for (int sq = 0; sq < 225; sq++) {
    if (p->b[sq]) continue;
    int r = sq / 15, c = sq % 15, close = 0;
    for (int dr = -2; dr <= 2 && !close; dr++)
      for (int dc = -2; dc <= 2; dc++) {
        int rr = r + dr, cc = c + dc;
        if (rr >= 0 && rr < 15 && cc >= 0 && cc < 15 && p->b[rr * 15 + cc]) {
          close = 1;
          break;
        }
      }
    if (close) near[nn++] = sq;
  }
  signed char b[225];
  memcpy(b, p->b, 225);
  for (int i = 0; i < nn; i++) {
    b[near[i]] = (signed char)mine;
    int w = makes_five(b, near[i], mine);
    b[near[i]] = 0;
    if (w) {
      push(l, -1, near[i], NULL, 0, NULL, 0);
      return;
    }
  }
  for (int i = 0; i < nn; i++) {
    b[near[i]] = (signed char)-mine;
    int w = makes_five(b, near[i], -mine);
    b[near[i]] = 0;
    if (w) push(l, -1, near[i], NULL, 0, NULL, 0);
  }
  if (l->n) return;
  int score[225], mv[225], tv[225], their_open = 0;
  for (int i = 0; i < nn; i++) {
    mv[i] = point_value(p->b, near[i], mine);
    tv[i] = point_value(p->b, near[i], -mine);
    if (tv[i] >= 20000) their_open = 1;
  }
  /* The other side threatens an open four (an open three now): only
     blocks and own fours (which force an answer) are worth reading. */
  if (their_open) {
    int k = 0;
    for (int i = 0; i < nn; i++)
      if (tv[i] >= 3000 || mv[i] >= 3000) {
        near[k] = near[i];
        mv[k] = mv[i];
        tv[k] = tv[i];
        k++;
      }
    if (k) nn = k;
  }
  for (int i = 0; i < nn; i++) score[i] = mv[i] + tv[i] * 9 / 10;
  for (int k = 0; k < 12 && k < nn; k++) {
    int bi = k;
    for (int i = k + 1; i < nn; i++)
      if (score[i] > score[bi]) bi = i;
    int t = near[k], ts = score[k];
    near[k] = near[bi];
    score[k] = score[bi];
    near[bi] = t;
    score[bi] = ts;
    push(l, -1, near[k], NULL, 0, NULL, 0);
  }
}

static void search_moves(const Pos *p, List *l) {
  if (game == GOMOKU || game == GOMOKUSTD) gomoku_candidates(p, l);
  else generate(p, l);
}

static void order(List *l, uint32_t first, int ply) {
  /* The hash move, then captures (the most taken first), killers, and
     the quiet moves by their history. */
  int key[MAXM];
  for (int i = 0; i < l->n; i++) {
    const Move *m = &l->m[i];
    uint32_t mk = move_key(m);
    if (first && mk == first) key[i] = 1 << 30;
    else if (m->nc) key[i] = (1 << 26) + m->nc * 1000;
    else if (ply < MAXPLY && mk == killers[ply][0]) key[i] = (1 << 25) + 1;
    else if (ply < MAXPLY && mk == killers[ply][1]) key[i] = 1 << 25;
    else key[i] = history[m->from + 1][m->to];
  }
  for (int i = 1; i < l->n; i++)
    for (int j = i; j > 0 && key[j - 1] < key[j]; j--) {
      int t = key[j];
      key[j] = key[j - 1];
      key[j - 1] = t;
      Move tm = l->m[j];
      l->m[j] = l->m[j - 1];
      l->m[j - 1] = tm;
    }
}

/* Captures matter in these games and are not forced on every move. */
static int quiet_game(void) {
  return game == TAFL || game == MORRIS || game == ALQ || game == FOX;
}

static int qsearch(const Pos *p, int alpha, int beta, int ply, int qply) {
  nodes++;
  if ((nodes & 1023) == 0 && time_up()) return 0;
  if (stop_flag) return 0;
  List l = {qbuf[ply < MAXPLY ? ply : MAXPLY], 0};
  generate(p, &l);
  int res = result_of(p, l.n);
  if (res != -2) return res == -1 ? 0 : (res == p->side ? WIN - ply : -WIN + ply);
  int stand = evaluate(p, l.n);
  if (stand >= beta || qply >= 6 || ply >= MAXPLY) return stand;
  if (stand > alpha) alpha = stand;
  int n = 0;
  for (int i = 0; i < l.n; i++)
    if (l.m[i].nc) l.m[n++] = l.m[i];
  l.n = n;
  order(&l, 0, MAXPLY);
  for (int i = 0; i < l.n; i++) {
    Pos q;
    play(p, &l.m[i], &q);
    int v = -qsearch(&q, -beta, -alpha, ply + 1, qply + 1);
    if (stop_flag) return 0;
    if (v >= beta) return v;
    if (v > alpha) alpha = v;
  }
  return alpha;
}

static int negamax(const Pos *p, int depth, int alpha, int beta, int ply) {
  nodes++;
  if ((nodes & 1023) == 0 && time_up()) return 0;
  if (stop_flag) return 0;
  List l = {movebuf[ply], 0};
  int gomoku = game == GOMOKU || game == GOMOKUSTD;
  if (gomoku) {
    /* Only whether the board is full matters for the result. */
    int empty = 0;
    for (int sq = 0; sq < 225 && !empty; sq++) empty = !p->b[sq];
    l.n = empty && p->winner < 0;
  } else {
    generate(p, &l);
  }
  int res = result_of(p, l.n);
  if (res != -2) return res == -1 ? 0 : (res == p->side ? WIN - ply : -WIN + ply);
  if (seen_before(p->hash, ply)) return 0;
  if (ply >= MAXPLY) return evaluate(p, l.n);
  if (depth <= 0) {
    if (quiet_game()) return qsearch(p, alpha, beta, ply, 0);
    return evaluate(p, l.n);
  }
  if (gomoku) gomoku_candidates(p, &l);
  TT *e = &tt[p->hash % tt_size];
  uint32_t ttmove = 0;
  if (e->key == p->hash) {
    ttmove = e->best;
    if (e->depth >= depth && ply > 0) {
      int v = from_tt(e->score, ply);
      if (e->flag == 0) return v;
      if (e->flag == 1 && v >= beta) return v;
      if (e->flag == 2 && v <= alpha) return v;
    }
  }
  order(&l, ttmove, ply);
  int a0 = alpha, best = -WIN * 2;
  uint32_t bkey = 0;
  path_h[ply] = p->hash;
  for (int i = 0; i < l.n; i++) {
    const Move *m = &l.m[i];
    uint32_t mk = move_key(m);
    Pos q;
    play(p, m, &q);
    int v;
    if (i == 0) {
      v = -negamax(&q, depth - 1, -beta, -alpha, ply + 1);
    } else {
      /* Late quiet moves first at a reduced depth, all with a null
         window; searched again when they might be better. */
      int r = (depth >= 3 && i >= 3 && !m->nc && mk != killers[ply][0] &&
               mk != killers[ply][1] && !gomoku)
                  ? (i >= 8 && depth >= 5 ? 2 : 1)
                  : 0;
      v = -negamax(&q, depth - 1 - r, -alpha - 1, -alpha, ply + 1);
      if (r && v > alpha && !stop_flag)
        v = -negamax(&q, depth - 1, -alpha - 1, -alpha, ply + 1);
      if (v > alpha && v < beta && !stop_flag)
        v = -negamax(&q, depth - 1, -beta, -alpha, ply + 1);
    }
    if (stop_flag) return 0;
    if (v > best) {
      best = v;
      bkey = mk;
    }
    if (v > alpha) alpha = v;
    if (alpha >= beta) {
      if (!m->nc && ply < MAXPLY) {
        if (killers[ply][0] != mk) {
          killers[ply][1] = killers[ply][0];
          killers[ply][0] = mk;
        }
        int *h = &history[m->from + 1][m->to];
        *h += depth * depth;
        if (*h > (1 << 24)) {
          for (int a = 0; a <= MAXSQ; a++)
            for (int b = 0; b < MAXSQ; b++) history[a][b] /= 2;
        }
      }
      break;
    }
  }
  e->key = p->hash;
  e->score = to_tt(best, ply);
  e->depth = (short)depth;
  e->flag = best <= a0 ? 2 : best >= beta ? 1 : 0;
  e->best = bkey;
  return best;
}

static void *search_main(void *arg) {
  (void)arg;
  nodes = 0;
  memset(killers, 0, sizeof killers);
  for (int a = 0; a <= MAXSQ; a++)
    for (int b = 0; b < MAXSQ; b++) history[a][b] /= 4;
  hset_build();
  List root = {movebuf[MAXPLY + 1], 0};
  search_moves(&pos, &root);
  best_id[0] = 0;
  if (!root.n) {
    say("bestmove (none)");
    return NULL;
  }
  move_id(&root.m[0], best_id);
  int limit = max_depth;
  if (skill < 20 && limit > 1 + skill / 3) limit = 1 + skill / 3;
  int scores[MAXM];
  for (int depth = 1; depth <= limit; depth++) {
    int alpha = -WIN * 2, best = -WIN * 2, bi = 0;
    path_h[0] = pos.hash;
    for (int i = 0; i < root.n; i++) {
      Pos q;
      play(&pos, &root.m[i], &q);
      int v;
      if (multipv > 1 || skill < 20 || i == 0) {
        v = -negamax(&q, depth - 1, -WIN * 2, multipv > 1 || skill < 20 ? WIN * 2 : -alpha, 1);
      } else {
        /* The first move is the best so far: the others only have to be
           shown worse, with a null window. */
        v = -negamax(&q, depth - 1, -alpha - 1, -alpha, 1);
        if (v > alpha && !stop_flag) v = -negamax(&q, depth - 1, -WIN * 2, -alpha, 1);
      }
      if (stop_flag) break;
      if (skill < 20) v += (int)(rng64() % (unsigned)(1 + (20 - skill) * 12)) - (20 - skill) * 6;
      scores[i] = v;
      if (v > best) {
        best = v;
        bi = i;
      }
      if (v > alpha) alpha = v;
    }
    if (stop_flag && depth > 1) {
      /* Time ran out inside this depth: a move that already beat the
         previous best here (searched in full) is the better choice. */
      if (bi != 0 && best > -WIN * 2) {
        move_id(&root.m[bi], best_id);
        best_score = best;
      }
      break;
    }
    /* Best first for the next depth. */
    Move t = root.m[0];
    root.m[0] = root.m[bi];
    root.m[bi] = t;
    int ts = scores[0];
    scores[0] = scores[bi];
    scores[bi] = ts;
    move_id(&root.m[0], best_id);
    best_score = best;
    done_depth = depth;
    int64_t ms = now_ms() - start_ms;
    int lines = multipv < root.n ? multipv : root.n;
    for (int k = 0; k < lines; k++) {
      int bk = k;
      if (k > 0) {
        for (int i = k + 1; i < root.n; i++)
          if (scores[i] > scores[bk]) bk = i;
        Move tm = root.m[k];
        root.m[k] = root.m[bk];
        root.m[bk] = tm;
        int tsc = scores[k];
        scores[k] = scores[bk];
        scores[bk] = tsc;
      }
      char id[160];
      move_id(&root.m[k], id);
      int sc = scores[k];
      if (sc > WIN - 1000) say("info depth %d multipv %d score mate %d nodes %lld time %lld pv %s", depth, k + 1, (WIN - sc + 1) / 2, (long long)nodes, (long long)ms, id);
      else if (sc < -WIN + 1000) say("info depth %d multipv %d score mate -%d nodes %lld time %lld pv %s", depth, k + 1, (WIN + sc + 1) / 2, (long long)nodes, (long long)ms, id);
      else say("info depth %d multipv %d score cp %d nodes %lld time %lld pv %s", depth, k + 1, sc, (long long)nodes, (long long)ms, id);
    }
    if (best > WIN - 1000 || best < -WIN + 1000) break;
    /* A new depth is worth starting while there is time for most of it;
       an unfinished one still gives its best move. */
    if (!infinite_go && now_ms() - start_ms >= soft_ms * 6 / 10) break;
    if (root.n == 1 && !infinite_go) break;
  }
  while (infinite_go && !stop_flag) {
    struct timespec ts = {0, 5000000};
    nanosleep(&ts, NULL);
  }
  say("bestmove %s", best_id);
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

/* "<side>;<rows>;<hand0>;<hand1>" as BoardCraft writes it. */
static int read_code(const char *code, Pos *p) {
  Pos q;
  memset(&q, 0, sizeof q);
  q.winner = -1;
  const char *s = code;
  if (*s != '0' && *s != '1') return 0;
  q.side = *s - '0';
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
  if (*s == ';') {
    s++;
    q.hand[0] = atoi(s);
    while (*s && *s != ';' && *s != ' ') s++;
    if (*s == ';') {
      s++;
      q.hand[1] = atoi(s);
    }
  }
  if (game != MORRIS) q.hand[0] = q.hand[1] = 0;
  if (q.hand[0] < 0 || q.hand[0] > 9) q.hand[0] = 0;
  if (q.hand[1] < 0 || q.hand[1] > 9) q.hand[1] = 0;
  if (game == GOMOKU || game == GOMOKUSTD)
    for (int sq = 0; sq < 225 && q.winner < 0; sq++)
      if (q.b[sq] && makes_five(q.b, sq, q.b[sq])) q.winner = q.b[sq] > 0 ? 0 : 1;
  q.hash = hash_of(&q);
  *p = q;
  return 1;
}

static int play_id(Pos *p, const char *id) {
  static Move ms[MAXM];
  List l = {ms, 0};
  generate(p, &l);
  char buf[160];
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

static long long perft(const Pos *p, int depth, int ply) {
  List l = {movebuf[ply], 0};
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

static void print_board(const Pos *p) {
  for (int r = 0; r < H; r++) {
    for (int c = 0; c < W; c++) {
      int v = p->b[r * W + c];
      putchar(!valid[r * W + c] ? ' ' : v == 0 ? '.' : v > 0 ? 'A' + v - 1 : 'a' - v - 1);
    }
    putchar('\n');
  }
  printf("%s, %s to move, hands %d %d\n", (game == FOX && fox17) ? "foxgeese17" : (game == TAFL && tn != 11) ? (tn == 9 ? "tablut" : "brandubh") : game_names[game], p->side ? "second" : "first",
         p->hand[0], p->hand[1]);
  fflush(stdout);
}

int main(void) {
  for (int i = 0; i < MAXSQ; i++)
    for (int k = 0; k < 5; k++) zob[i][k] = rng64();
  zob_side = rng64();
  for (int s = 0; s < 2; s++)
    for (int k = 0; k < 10; k++) zob_hand[s][k] = rng64();
  tt_alloc(32);
  set_game(MORRIS);
  set_start(&pos);
  hist_len = 0;
  static char line[65536];
  while (fgets(line, sizeof line, stdin)) {
    char cmd[32] = {0};
    sscanf(line, "%31s", cmd);
    if (!strcmp(cmd, "uci")) {
      say("id name " NAME);
      say("id author Bayram Kotan");
      say("option name UCI_Variant type combo default morris var morris var hnefatafl "
          "var alquerque var fanorona var foxgeese var foxgeese17 var konane var gomoku var gomokustd");
      say("option name MultiPV type spin default 1 min 1 max 8");
      say("option name Skill Level type spin default 20 min 0 max 20");
      say("option name Hash type spin default 32 min 1 max 1024");
      say("uciok");
    } else if (!strcmp(cmd, "isready")) {
      say("readyok");
    } else if (!strcmp(cmd, "ucinewgame")) {
      stop_search();
      tt_clear();
      hist_len = 0;
    } else if (!strcmp(cmd, "setoption")) {
      char name[64], value[64];
      if (!parse_setoption(line, name, sizeof name, value, sizeof value)) continue;
      stop_search();
      if (ieq(name, "UCI_Variant")) {
        for (int g = 0; g < NGAMES; g++)
          if (ieq(value, game_names[g])) {
            fox17 = 0;
            tn = 11;
            set_game(g);
            tt_clear();
          }
        if (ieq(value, "foxgeese17")) {
          fox17 = 1;
          set_game(FOX);
          tt_clear();
        }
        if (ieq(value, "tablut") || ieq(value, "brandubh")) {
          tn = ieq(value, "tablut") ? 9 : 7;
          set_game(TAFL);
          tt_clear();
        }
        set_start(&pos);
        hist_len = 0;
      } else if (ieq(name, "MultiPV")) {
        multipv = atoi(value);
        if (multipv < 1) multipv = 1;
        if (multipv > 8) multipv = 8;
      } else if (ieq(name, "Skill Level")) {
        skill = atoi(value);
        if (skill < 0) skill = 0;
        if (skill > 20) skill = 20;
      } else if (ieq(name, "Hash")) {
        int mb = atoi(value);
        if (mb >= 1 && mb <= 1024) tt_alloc(mb);
      }
    } else if (!strcmp(cmd, "position")) {
      stop_search();
      char *save = NULL;
      char *t = next_token(line, &save);
      t = next_token(NULL, &save);
      if (!t) continue;
      if (!strcmp(t, "startpos")) {
        set_start(&pos);
        t = next_token(NULL, &save);
      } else if (!strcmp(t, "code")) {
        t = next_token(NULL, &save);
        if (!t || !read_code(t, &pos)) {
          say("info string bad position code");
          continue;
        }
        t = next_token(NULL, &save);
      }
      hist_len = 0;
      if (t && !strcmp(t, "moves")) {
        while ((t = next_token(NULL, &save)) != NULL) {
          if (hist_len < 4096) hist[hist_len++] = pos.hash;
          if (!play_id(&pos, t)) {
            say("info string illegal move %s", t);
            break;
          }
        }
      }
    } else if (!strcmp(cmd, "go")) {
      stop_search();
      char *args = line + 2;
      parse_go(args, pos.side == 0);
      start_search();
    } else if (!strcmp(cmd, "stop")) {
      stop_search();
    } else if (!strcmp(cmd, "moves")) {
      static Move ms[MAXM];
      List l = {ms, 0};
      generate(&pos, &l);
      char buf[160];
      for (int i = 0; i < l.n; i++) {
        move_id(&l.m[i], buf);
        printf("%s%s", i ? " " : "", buf);
      }
      printf("\n");
      fflush(stdout);
    } else if (!strcmp(cmd, "result")) {
      /* -2 going on, -1 drawn, 0 / 1 the winner (for match scripts). */
      List l = {movebuf[0], 0};
      generate(&pos, &l);
      say("result %d", result_of(&pos, l.n));
    } else if (!strcmp(cmd, "d")) {
      print_board(&pos);
    } else if (!strcmp(cmd, "perft")) {
      stop_search();
      int d = atoi(line + 5);
      if (d > MAXPLY - 2) d = MAXPLY - 2;
      int64_t t0 = now_ms();
      say("perft %d %lld (%lld ms)", d, perft(&pos, d, 0),
          (long long)(now_ms() - t0));
    } else if (!strcmp(cmd, "bench")) {
      /* A fixed search of every game's start, like Stockfish's bench. */
      stop_search();
      int saved = game, saved_skill = skill, saved_pv = multipv;
      Pos saved_pos = pos;
      skill = 20;
      multipv = 1;
      long long total = 0;
      int64_t t0 = now_ms();
      for (int g = 0; g < NGAMES - 1; g++) {
        set_game(g);
        tt_clear();
        set_start(&pos);
        hist_len = 0;
        char go[] = " depth 5";
        parse_go(go, 1);
        start_search();
        wait_search();
        total += nodes;
      }
      int64_t ms = now_ms() - t0;
      set_game(saved);
      skill = saved_skill;
      multipv = saved_pv;
      pos = saved_pos;
      tt_clear();
      say("===========================");
      say("Total time (ms) : %lld", (long long)ms);
      say("Nodes searched  : %lld", total);
      say("Nodes/second    : %lld", (long long)(ms > 0 ? total * 1000 / ms : total));
    } else if (!strcmp(cmd, "quit")) {
      stop_search();
      break;
    }
  }
  return 0;
}
