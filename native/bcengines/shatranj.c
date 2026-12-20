/*
 * BoardCraft Shatranj: a UCI engine for shatranj (the chess of the
 * Islamic world, old Arabic and Persian chess) and makruk (Thai chess),
 * with the rules BoardCraft uses (lib/core/games/shatranj.dart):
 *
 *  shatranj  pawn one step, becomes a firzan on the last rank; firzan one
 *            square diagonally; alfil leaps two squares diagonally; no
 *            castling, double step or en passant. Checkmate, stalemate and
 *            baring the king win (a bared side that bares the other king
 *            at once draws); 70 moves each without a capture or a pawn
 *            move draw.
 *  makruk    met (one square diagonally) and khon (diagonally or one
 *            straight forward); pawns on the third rank, promoted on the
 *            sixth; stalemate draws; with no pawns left the counting rules
 *            (board's honour 64 moves, pieces' honour by the stronger
 *            side's material) draw.
 *
 * Search: iterative deepening PVS alpha-beta, transposition table,
 * quiescence, null move, late move reductions, killer and history moves,
 * check extensions. Evaluation: material, piece squares, king safety, the
 * bare king chase and driving a lone king to the edge.
 *
 * UCI options: UCI_Variant (shatranj, makruk, chaturanga), MultiPV, Skill Level
 * (0-20; Fairy-Stockfish's negative levels count as 0), Hash. FEN as
 * Fairy-Stockfish writes it: shatranj K Q(firzan) B(alfil) N R P, makruk
 * K M(met) S(khon) N R P. Extra commands: d, perft <n>, moves.
 *
 * Copyright (C) 2026 Bayram Kotan. GPL-3.0-or-later.
 */
#include "common.h"

#define NAME "BoardCraft Shatranj 1.4.1"

enum { PAWN = 1, KNIGHT, ALFIL, ROOK, FERZ, KING, KHON };
static int makruk = 0;
/* Chaturanga (as Fairy-Stockfish plays it): shatranj without the bare
 * king rule. */
static int chaturanga = 0;

#define MATE 32000
#define MATE_BOUND (MATE - 1000)
#define MAX_PLY 100
#define MAX_MOVES 128
#define INF 32500

typedef int Move; /* from | to << 6 | capture << 12 */
#define FROM(m) ((m) & 63)
#define TO(m) (((m) >> 6) & 63)
#define CAPT(m) (((m) >> 12) & 1)
#define MK(f, t, c) ((f) | ((t) << 6) | ((c) << 12))

typedef struct {
  int b[64];
  int side;
  int quiet;
  int king[2];
  int count[2]; /* pieces other than the king */
  uint64_t hash;
} Pos;

static Pos pos;
static uint64_t zob[15][64], zob_side;

/* Positions of the game before the root and on the search path. */
static uint64_t hist[1024 + MAX_PLY];
static int hist_len = 0;

static int R(int sq) { return sq >> 3; }
static int C(int sq) { return sq & 7; }
static int on(int r, int c) { return r >= 0 && r < 8 && c >= 0 && c < 8; }

static const int ksteps[8][2] = {{-1, -1}, {-1, 0}, {-1, 1}, {0, -1}, {0, 1}, {1, -1}, {1, 0}, {1, 1}};
static const int diag[4][2] = {{-1, -1}, {-1, 1}, {1, -1}, {1, 1}};
static const int alfil[4][2] = {{-2, -2}, {-2, 2}, {2, -2}, {2, 2}};
static const int knight[8][2] = {{-2, -1}, {-2, 1}, {2, -1}, {2, 1}, {-1, -2}, {1, -2}, {-1, 2}, {1, 2}};
static const int lines4[4][2] = {{-1, 0}, {1, 0}, {0, -1}, {0, 1}};

static int promotion_row(int side) {
  return makruk ? (side == 0 ? 2 : 5) : (side == 0 ? 0 : 7);
}

static void put(Pos *p, int sq, int pc) {
  if (p->b[sq]) {
    int o = p->b[sq];
    p->hash ^= zob[o + 7][sq];
    if (abs(o) != KING) p->count[o < 0]--;
  }
  p->b[sq] = pc;
  if (pc) {
    p->hash ^= zob[pc + 7][sq];
    if (abs(pc) == KING) p->king[pc < 0] = sq;
    else p->count[pc < 0]++;
  }
}

static void set_start(Pos *p) {
  static const int back[8] = {ROOK, KNIGHT, ALFIL, FERZ, KING, ALFIL, KNIGHT, ROOK};
  static const int mw[8] = {ROOK, KNIGHT, KHON, KING, FERZ, KHON, KNIGHT, ROOK};
  static const int mb[8] = {ROOK, KNIGHT, KHON, FERZ, KING, KHON, KNIGHT, ROOK};
  memset(p, 0, sizeof *p);
  p->king[0] = p->king[1] = -1;
  for (int c = 0; c < 8; c++) {
    if (makruk) {
      put(p, c, -mb[c]);
      put(p, 16 + c, -PAWN);
      put(p, 40 + c, PAWN);
      put(p, 56 + c, mw[c]);
    } else {
      put(p, c, -back[c]);
      put(p, 8 + c, -PAWN);
      put(p, 48 + c, PAWN);
      put(p, 56 + c, back[c]);
    }
  }
}

/* [sq] is attacked by [by] (0 white, 1 black). */
static int attacked(const Pos *p, int sq, int by) {
  const int *b = p->b;
  int e = by == 0 ? 1 : -1;
  int r = R(sq), c = C(sq);
#define AT(rr, cc, t) (on(rr, cc) && b[(rr) * 8 + (cc)] == e * (t))
  for (int k = 0; k < 8; k++)
    if (AT(r + ksteps[k][0], c + ksteps[k][1], KING)) return 1;
  for (int k = 0; k < 8; k++)
    if (AT(r + knight[k][0], c + knight[k][1], KNIGHT)) return 1;
  for (int k = 0; k < 4; k++) {
    int rr = r + diag[k][0], cc = c + diag[k][1];
    if (AT(rr, cc, FERZ) || AT(rr, cc, KHON)) return 1;
    if (AT(r + alfil[k][0], c + alfil[k][1], ALFIL)) return 1;
  }
  /* A khon steps straight forward onto [sq]; pawns take forward
   * diagonally. White moves up the board (to lower rows). */
  int back_r = by == 0 ? r + 1 : r - 1;
  if (AT(back_r, c, KHON)) return 1;
  if (AT(back_r, c - 1, PAWN) || AT(back_r, c + 1, PAWN)) return 1;
  for (int k = 0; k < 4; k++) {
    int rr = r + lines4[k][0], cc = c + lines4[k][1];
    while (on(rr, cc)) {
      int x = b[rr * 8 + cc];
      if (x) {
        if (x == e * ROOK) return 1;
        break;
      }
      rr += lines4[k][0];
      cc += lines4[k][1];
    }
  }
#undef AT
  return 0;
}

static int in_check(const Pos *p) {
  return p->king[p->side] < 0 || attacked(p, p->king[p->side], 1 - p->side);
}

/* Pseudo-legal moves; only captures when [captures]. */
static int gen(const Pos *p, Move *out, int captures) {
  int n = 0, s = p->side, sign = s == 0 ? 1 : -1;
  const int *b = p->b;
#define ADD(f, rr, cc)                                                      \
  do {                                                                      \
    if (on(rr, cc)) {                                                       \
      int t_ = (rr) * 8 + (cc), x_ = b[t_];                                 \
      if (x_ == 0 ? !captures : (x_ > 0) != (sign > 0))                     \
        out[n++] = MK(f, t_, x_ != 0);                                      \
    }                                                                       \
  } while (0)
  for (int sq = 0; sq < 64; sq++) {
    int pc = b[sq];
    if (!pc || (pc > 0) != (sign > 0)) continue;
    int r = R(sq), c = C(sq);
    switch (abs(pc)) {
    case KING:
      for (int k = 0; k < 8; k++) ADD(sq, r + ksteps[k][0], c + ksteps[k][1]);
      break;
    case FERZ:
      for (int k = 0; k < 4; k++) ADD(sq, r + diag[k][0], c + diag[k][1]);
      break;
    case ALFIL:
      for (int k = 0; k < 4; k++) ADD(sq, r + alfil[k][0], c + alfil[k][1]);
      break;
    case KHON:
      for (int k = 0; k < 4; k++) ADD(sq, r + diag[k][0], c + diag[k][1]);
      ADD(sq, r + (s == 0 ? -1 : 1), c);
      break;
    case KNIGHT:
      for (int k = 0; k < 8; k++) ADD(sq, r + knight[k][0], c + knight[k][1]);
      break;
    case ROOK:
      for (int k = 0; k < 4; k++) {
        int rr = r + lines4[k][0], cc = c + lines4[k][1];
        while (on(rr, cc)) {
          int x = b[rr * 8 + cc];
          if (!x) {
            if (!captures) out[n++] = MK(sq, rr * 8 + cc, 0);
          } else {
            if ((x > 0) != (sign > 0)) out[n++] = MK(sq, rr * 8 + cc, 1);
            break;
          }
          rr += lines4[k][0];
          cc += lines4[k][1];
        }
      }
      break;
    case PAWN: {
      int nr = r + (s == 0 ? -1 : 1);
      if (!on(nr, c)) break;
      /* Quiet promotions count as tactical moves too. */
      if (b[nr * 8 + c] == 0 && (!captures || nr == promotion_row(s)))
        out[n++] = MK(sq, nr * 8 + c, 0);
      for (int dc = -1; dc <= 1; dc += 2) {
        if (!on(nr, c + dc)) continue;
        int x = b[nr * 8 + c + dc];
        if (x && (x > 0) != (sign > 0)) out[n++] = MK(sq, nr * 8 + c + dc, 1);
      }
      break;
    }
    }
  }
#undef ADD
  return n;
}

typedef struct {
  int moved, captured, quiet;
  uint64_t hash;
} Undo;

static void make(Pos *p, Move m, Undo *u) {
  int f = FROM(m), t = TO(m);
  int pc = p->b[f];
  u->moved = pc;
  u->captured = p->b[t];
  u->quiet = p->quiet;
  u->hash = p->hash;
  int np = pc;
  if (abs(pc) == PAWN && R(t) == promotion_row(pc > 0 ? 0 : 1))
    np = pc > 0 ? FERZ : -FERZ;
  put(p, f, 0);
  put(p, t, np);
  p->quiet = (u->captured || abs(pc) == PAWN) ? 0 : p->quiet + 1;
  p->side ^= 1;
  p->hash ^= zob_side;
}

static void unmake(Pos *p, Move m, const Undo *u) {
  int f = FROM(m), t = TO(m);
  p->side ^= 1;
  put(p, t, u->captured);
  put(p, f, u->moved);
  p->quiet = u->quiet;
  p->hash = u->hash;
}

/* Legal moves. */
static int legal_moves(Pos *p, Move *out) {
  Move all[MAX_MOVES];
  int n = gen(p, all, 0), k = 0;
  for (int i = 0; i < n; i++) {
    Undo u;
    make(p, all[i], &u);
    int bad = p->king[1 - p->side] < 0 || attacked(p, p->king[1 - p->side], p->side);
    unmake(p, all[i], &u);
    if (!bad) out[k++] = all[i];
  }
  return k;
}

/* Bare king (shatranj): 0 play on, 1 the side to move is bared and has
 * lost, 2 both kings bare (draw). */
static int bare_state(Pos *p) {
  if (makruk || chaturanga) return 0;
  int own = p->count[p->side], their = p->count[1 - p->side];
  if (own != 0) return 0;
  if (their == 0) return 2;
  if (their == 1) {
    Move m[MAX_MOVES];
    int n = legal_moves(p, m);
    for (int i = 0; i < n; i++)
      if (CAPT(m[i])) return 0;
  }
  return 1;
}

/* Makruk counting: plies after which a pawnless position is drawn. */
static int makruk_draw(const Pos *p) {
  for (int sq = 0; sq < 64; sq++)
    if (abs(p->b[sq]) == PAWN) return 0;
  if (p->count[0] == 0 && p->count[1] == 0) return 1;
  int weak = p->count[0] == 0 ? 0 : p->count[1] == 0 ? 1 : -1;
  if (weak < 0) return p->quiet >= 128;
  int strong = 1 - weak, rooks = 0, khons = 0, knights = 0;
  int sign = strong == 0 ? 1 : -1;
  for (int sq = 0; sq < 64; sq++) {
    int x = p->b[sq] * sign;
    if (x == ROOK) rooks++;
    else if (x == KHON) khons++;
    else if (x == KNIGHT) knights++;
  }
  int limit = rooks >= 2 ? 8 : rooks == 1 ? 16 : khons >= 2 ? 22 : knights >= 2 ? 32 : khons == 1 ? 44 : 64;
  int pieces = p->count[0] + p->count[1] + 2;
  int left = 2 * (limit - pieces);
  return p->quiet >= (left > 0 ? left : 0);
}

/* ---------------------------------------------------------- evaluation */

/* pawn, knight, alfil, rook, firzan/met, king, khon */
static const int val[8] = {0, 100, 320, 120, 520, 180, 0, 260};

static int centre(int r, int c) {
  int dr = r < 4 ? 3 - r : r - 4, dc = c < 4 ? 3 - c : c - 4;
  return 6 - dr - dc;
}

static int rook_mobility(const int *b, int sq) {
  int n = 0, r = R(sq), c = C(sq);
  for (int k = 0; k < 4; k++) {
    int rr = r + lines4[k][0], cc = c + lines4[k][1];
    while (on(rr, cc) && b[rr * 8 + cc] == 0) {
      n++;
      rr += lines4[k][0];
      cc += lines4[k][1];
    }
  }
  return n;
}

static int evaluate(const Pos *p) {
  const int *b = p->b;
  int score = 0;
  int pawns[2] = {0, 0};
  for (int sq = 0; sq < 64; sq++) {
    int pc = b[sq];
    if (!pc) continue;
    int side = pc < 0, t = abs(pc), r = R(sq), c = C(sq);
    int rel = side == 0 ? 7 - r : r;
    int v = val[t];
    switch (t) {
    case PAWN: {
      pawns[side]++;
      int adv = makruk ? (rel - 2) * 2 : rel - 1;
      if (adv < 0) adv = 0;
      v += adv * adv * 2;
      if (c >= 2 && c <= 5) v += 6;
      /* Protected pawns form chains that hold the slow pieces off. */
      int br = side == 0 ? r + 1 : r - 1;
      int own = side == 0 ? PAWN : -PAWN;
      if ((on(br, c - 1) && b[br * 8 + c - 1] == own) || (on(br, c + 1) && b[br * 8 + c + 1] == own)) v += 8;
      break;
    }
    case KNIGHT:
      v += centre(r, c) * 7;
      if (rel >= 4) v += 10;
      break;
    case ALFIL:
      v += centre(r, c) * 3;
      break;
    case FERZ:
      v += centre(r, c) * 5;
      break;
    case KHON:
      v += centre(r, c) * 5;
      if (rel >= 3) v += 6;
      break;
    case ROOK:
      v += rook_mobility(b, sq) * 4;
      if (rel == 6) v += 20;
      break;
    }
    score += side == 0 ? v : -v;
  }
  int full = p->count[0] + p->count[1] > 10;
  for (int side = 0; side < 2; side++) {
    int k = p->king[side];
    if (k < 0) continue;
    int r = R(k), c = C(k), v = 0;
    if (full) {
      int rel = side == 0 ? 7 - r : r;
      v -= rel * 10;
      int fr = side == 0 ? r - 1 : r + 1, own = side == 0 ? PAWN : -PAWN;
      for (int dc = -1; dc <= 1; dc++)
        if (on(fr, c + dc) && b[fr * 8 + c + dc] == own) v += 8;
    } else {
      v += centre(r, c) * 6;
    }
    score += side == 0 ? v : -v;
  }
  for (int side = 0; side < 2; side++) {
    int other = p->count[1 - side], mine = p->count[side];
    int sgn = side == 0 ? 1 : -1;
    /* Shatranj: baring the king wins; chase a thin side's last pieces. */
    if (!makruk && !chaturanga && mine > other && other <= 2)
      score += sgn * (3 - other) * 60;
    /* A lone king (makruk, or no bare-king win in sight): drive it to the
     * edge and bring the own king close. */
    if (other == 0 && mine > 0 && pawns[1 - side] == 0) {
      int wk = p->king[1 - side], sk = p->king[side];
      if (wk >= 0 && sk >= 0) {
        int d = abs(R(wk) - R(sk)) + abs(C(wk) - C(sk));
        score += sgn * ((6 - centre(R(wk), C(wk))) * 20 + (14 - d) * 8);
      }
    }
  }
  return p->side == 0 ? score : -score;
}

/* ---------------------------------------------------------- hash table */

typedef struct {
  uint64_t key;
  int16_t score;
  int8_t depth;
  uint8_t flag;
  uint16_t move;
} TT;

static TT *tt = NULL;
static uint64_t tt_mask;

static void tt_alloc(int mb) {
  if (mb < 1) mb = 1;
  if (mb > 2048) mb = 2048;
  uint64_t n = 1;
  while (n * 2 * sizeof(TT) <= (uint64_t)mb << 20) n *= 2;
  free(tt);
  tt = calloc(n, sizeof(TT));
  tt_mask = n - 1;
}
static void tt_clear(void) { memset(tt, 0, (tt_mask + 1) * sizeof(TT)); }
static int to_tt(int s, int ply) { return s > MATE_BOUND ? s + ply : s < -MATE_BOUND ? s - ply : s; }
static int from_tt(int s, int ply) { return s > MATE_BOUND ? s - ply : s < -MATE_BOUND ? s + ply : s; }

/* -------------------------------------------------------------- search */

static int64_t nodes;
static Move killers[MAX_PLY][2];
static int hist_score[2][64][64];
static Move pv[MAX_PLY][MAX_PLY];
static int pv_len[MAX_PLY];
static Move excluded[8];
static int n_excluded;
static int skill = 20, multipv = 1;
static int sel_depth;

static int repeated(const Pos *p) {
  /* Only positions with the same side to move since the last capture or
   * pawn move can be the same. */
  int lim = hist_len - 1 - p->quiet;
  if (lim < 0) lim = 0;
  for (int i = hist_len - 3; i >= lim; i -= 2)
    if (hist[i] == p->hash) return 1;
  return 0;
}

static void order(const Pos *p, Move *m, int n, Move tt_move, int ply) {
  int sc[MAX_MOVES];
  for (int i = 0; i < n; i++) {
    Move x = m[i];
    int s;
    if (x == tt_move) s = 1 << 30;
    else if (CAPT(x)) s = (1 << 24) + val[abs(p->b[TO(x)])] * 16 - val[abs(p->b[FROM(x)])] / 8;
    else if (abs(p->b[FROM(x)]) == PAWN && R(TO(x)) == promotion_row(p->side)) s = 1 << 23;
    else if (ply < MAX_PLY && x == killers[ply][0]) s = 1 << 22;
    else if (ply < MAX_PLY && x == killers[ply][1]) s = (1 << 22) - 1;
    else s = hist_score[p->side][FROM(x)][TO(x)];
    sc[i] = s;
  }
  for (int a = 1; a < n; a++) {
    int s = sc[a];
    Move x = m[a];
    int b = a - 1;
    while (b >= 0 && sc[b] < s) {
      sc[b + 1] = sc[b];
      m[b + 1] = m[b];
      b--;
    }
    sc[b + 1] = s;
    m[b + 1] = x;
  }
}

static int qsearch(Pos *p, int alpha, int beta, int ply) {
  pv_len[ply] = ply;
  if ((++nodes & 2047) == 0 && time_up()) return 0;
  if (stop_flag) return 0;
  if (ply > sel_depth) sel_depth = ply;
  int bare = bare_state(p);
  if (bare == 2) return 0;
  if (bare == 1) return -MATE + ply;
  int stand = evaluate(p);
  if (ply >= MAX_PLY - 1) return stand;
  if (stand >= beta) return stand;
  if (stand > alpha) alpha = stand;
  Move m[MAX_MOVES];
  int n = gen(p, m, 1);
  order(p, m, n, 0, MAX_PLY);
  for (int i = 0; i < n; i++) {
    /* Delta pruning: a capture that cannot lift the score near alpha
       even with a margin is not tried (promotions always are). */
    if (CAPT(m[i]) && abs(p->b[FROM(m[i])]) != PAWN &&
        stand + val[abs(p->b[TO(m[i])])] + 160 <= alpha)
      continue;
    Undo u;
    make(p, m[i], &u);
    if (p->king[1 - p->side] < 0 || attacked(p, p->king[1 - p->side], p->side)) {
      unmake(p, m[i], &u);
      continue;
    }
    int v = -qsearch(p, -beta, -alpha, ply + 1);
    unmake(p, m[i], &u);
    if (stop_flag) return 0;
    if (v > stand) stand = v;
    if (v > alpha) alpha = v;
    if (alpha >= beta) break;
  }
  return stand;
}

static int search(Pos *p, int depth, int alpha, int beta, int ply, int null_ok) {
  pv_len[ply] = ply;
  if ((++nodes & 2047) == 0 && time_up()) return 0;
  if (stop_flag) return 0;
  if (ply > sel_depth) sel_depth = ply;
  if (ply > 0) {
    int bare = bare_state(p);
    if (bare == 2) return 0;
    if (bare == 1) return -MATE + ply;
    if (repeated(p)) return 0;
    if (makruk ? makruk_draw(p) : p->quiet >= 140) return 0;
  }
  if (ply >= MAX_PLY - 1) return evaluate(p);
  int check = in_check(p);
  if (check) depth++;
  if (depth <= 0) return qsearch(p, alpha, beta, ply);

  TT *e = &tt[p->hash & tt_mask];
  Move tt_move = 0;
  if (e->key == p->hash) {
    tt_move = e->move;
    if (ply > 0 && e->depth >= depth && beta - alpha == 1) {
      int s = from_tt(e->score, ply);
      if (e->flag == 1) return s;
      if (e->flag == 2 && s >= beta) return s;
      if (e->flag == 3 && s <= alpha) return s;
    }
  }
  int pvnode = beta - alpha > 1;
  /* No hash move this deep: search one ply less (internal iterative
     reduction), the next visit has a move to try first. */
  if (!tt_move && depth >= 5 && !check) depth--;
  int stand = -INF;
  if (!pvnode && !check && ply > 0 && depth <= 3) {
    stand = evaluate(p);
    /* Reverse futility: far above beta near the leaves. */
    if (stand - 110 * depth >= beta && beta < MATE_BOUND && beta > -MATE_BOUND) return stand;
  }
  /* Null move: never in check, and only with pieces besides pawns (the
   * slow pieces of shatranj know zugzwang). */
  if (null_ok && !pvnode && !check && depth >= 3 && p->count[p->side] >= 3 && ply > 0) {
    int stand = evaluate(p);
    if (stand >= beta) {
      p->side ^= 1;
      p->hash ^= zob_side;
      hist[hist_len++] = p->hash;
      int q = p->quiet;
      p->quiet = 0;
      int v = -search(p, depth - 3, -beta, -beta + 1, ply + 1, 0);
      p->quiet = q;
      hist_len--;
      p->side ^= 1;
      p->hash ^= zob_side;
      if (stop_flag) return 0;
      if (v >= beta && v < MATE_BOUND) return v;
    }
  }

  Move m[MAX_MOVES];
  int n = gen(p, m, 0);
  order(p, m, n, tt_move, ply);
  int best = -INF, legal = 0, a0 = alpha;
  Move best_move = 0;
  for (int i = 0; i < n; i++) {
    if (ply == 0) {
      int skip = 0;
      for (int x = 0; x < n_excluded; x++) skip |= excluded[x] == m[i];
      if (skip) continue;
    }
    Undo u;
    make(p, m[i], &u);
    if (p->king[1 - p->side] < 0 || attacked(p, p->king[1 - p->side], p->side)) {
      unmake(p, m[i], &u);
      continue;
    }
    legal++;
    /* Quiet moves that do not check, near the leaves of a null-window
       node: dropped when even a good gain cannot lift them to alpha
       (futility), or when they come late (late move pruning). */
    if (!pvnode && !check && legal > 1 && !CAPT(m[i]) && depth <= 3 &&
        m[i] != killers[ply][0] && m[i] != killers[ply][1] &&
        alpha > -MATE_BOUND && !attacked(p, p->king[p->side], 1 - p->side)) {
      if ((stand > -INF && stand + 130 * depth <= alpha) || legal > 4 + depth * depth * 2) {
        unmake(p, m[i], &u);
        continue;
      }
    }
    hist[hist_len++] = p->hash;
    int v;
    if (legal == 1) {
      v = -search(p, depth - 1, -beta, -alpha, ply + 1, 1);
    } else {
      int red = 0;
      if (depth >= 3 && legal > 3 && !CAPT(m[i]) && !check && m[i] != killers[ply][0]) {
        red = legal > 8 ? 2 : 1;
        /* Deep nodes, very late moves: one ply more. */
        if (depth >= 6 && legal > 14) red++;
        if (pvnode && red > 1) red--;
        /* Moves that often cut off elsewhere: one ply less reduction. */
        if (red && hist_score[p->side ^ 1][FROM(m[i])][TO(m[i])] > depth * depth * 8) red--;
      }
      v = -search(p, depth - 1 - red, -alpha - 1, -alpha, ply + 1, 1);
      if (v > alpha && red) v = -search(p, depth - 1, -alpha - 1, -alpha, ply + 1, 1);
      if (v > alpha && v < beta) v = -search(p, depth - 1, -beta, -alpha, ply + 1, 1);
    }
    hist_len--;
    unmake(p, m[i], &u);
    if (stop_flag) return 0;
    if (v > best) {
      best = v;
      best_move = m[i];
      pv[ply][ply] = m[i];
      for (int x = ply + 1; x < pv_len[ply + 1]; x++) pv[ply][x] = pv[ply + 1][x];
      pv_len[ply] = pv_len[ply + 1] > ply + 1 ? pv_len[ply + 1] : ply + 1;
    }
    if (v > alpha) alpha = v;
    if (alpha >= beta) {
      if (!CAPT(m[i])) {
        if (killers[ply][0] != m[i]) {
          killers[ply][1] = killers[ply][0];
          killers[ply][0] = m[i];
        }
        hist_score[p->side][FROM(m[i])][TO(m[i])] += depth * depth;
        if (hist_score[p->side][FROM(m[i])][TO(m[i])] > (1 << 20)) memset(hist_score, 0, sizeof hist_score);
      }
      break;
    }
  }
  if (!legal) {
    if (ply == 0 && n_excluded) return -INF;
    /* No move: shatranj loses (mate or stalemate); makruk: mate loses,
     * stalemate draws. */
    if (makruk && !check) return 0;
    return -MATE + ply;
  }
  e->key = p->hash;
  e->score = (int16_t)to_tt(best, ply);
  e->depth = (int8_t)depth;
  e->flag = best >= beta ? 2 : best <= a0 ? 3 : 1;
  e->move = (uint16_t)best_move;
  return best;
}

/* ---------------------------------------------------------------- UCI */

static void sq_name(int sq, char *out) {
  out[0] = (char)('a' + C(sq));
  out[1] = (char)('8' - R(sq));
  out[2] = 0;
}

/* A pawn reaching its promotion row gets the letter UCI asks for, the
   one Fairy-Stockfish writes: q (ferz) in shatranj and chaturanga, m (met)
   in makruk. Without it Fairy-Stockfish and other programs refuse the
   move. */
static void move_str(const Pos *p, Move m, char *out) {
  sq_name(FROM(m), out);
  sq_name(TO(m), out + 2);
  int pc = p->b[FROM(m)];
  if (abs(pc) == PAWN && R(TO(m)) == promotion_row(pc > 0 ? 0 : 1)) {
    out[4] = makruk ? 'm' : 'q';
    out[5] = 0;
  }
}

static Move parse_move(Pos *p, const char *t) {
  if (strlen(t) < 4) return 0;
  int f = (t[0] - 'a') + (8 - (t[1] - '0')) * 8;
  int to = (t[2] - 'a') + (8 - (t[3] - '0')) * 8;
  Move m[MAX_MOVES];
  int n = legal_moves(p, m);
  for (int i = 0; i < n; i++)
    if (FROM(m[i]) == f && TO(m[i]) == to) return m[i];
  return 0;
}

static Pos root;

static void print_info(int depth, int k, int score, Move *line, int len) {
  char text[4096];
  int o = 0;
  Pos q = root;
  Undo u;
  for (int i = 0; i < len && o < 4000; i++) {
    char s[8];
    if (!parse_move(&q, (move_str(&q, line[i], s), s))) break;
    o += snprintf(text + o, sizeof text - o, " %s", s);
    make(&q, line[i], &u);
  }
  text[o] = 0;
  int64_t ms = now_ms() - start_ms;
  char sc[32];
  if (score > MATE_BOUND) snprintf(sc, sizeof sc, "mate %d", (MATE - score + 1) / 2);
  else if (score < -MATE_BOUND) snprintf(sc, sizeof sc, "mate -%d", (MATE + score) / 2);
  else snprintf(sc, sizeof sc, "cp %d", score);
  say("info depth %d seldepth %d multipv %d score %s nodes %lld nps %lld time %lld pv%s",
      depth, sel_depth, k, sc, (long long)nodes,
      (long long)(ms > 0 ? nodes * 1000 / ms : nodes), (long long)ms, text);
}

static int root_hist_len;

static void *search_main(void *arg) {
  (void)arg;
  nodes = 0;
  memset(killers, 0, sizeof killers);
  memset(hist_score, 0, sizeof hist_score);
  Pos p = root;
  Move m[MAX_MOVES];
  int n = legal_moves(&p, m);
  int inf = infinite_go;
  if (n == 0 || bare_state(&p)) {
    say("info depth 0 score mate 0");
    say("bestmove (none)");
    return NULL;
  }
  /* Weak levels pick among a few lines with noise. */
  int want = skill < 20 && multipv < 4 ? 4 : multipv;
  int lines = want < n ? want : n;
  int depth_cap = skill >= 20 ? MAX_PLY - 4 : 1 + skill / 3;
  int noise = skill >= 20 ? 0 : (20 - skill) * 12;
  Move best = m[0];
  int best_score = 0;
  Move root_moves[8];
  int root_scores[8], got = 0;
  for (int depth = 1; depth <= max_depth && depth <= depth_cap; depth++) {
    n_excluded = 0;
    int k;
    for (k = 0; k < lines; k++) {
      sel_depth = 0;
      hist_len = root_hist_len;
      int v;
      if (k == 0 && lines == 1 && depth >= 5 && best_score > -MATE_BOUND &&
          best_score < MATE_BOUND) {
        /* Aspiration: a narrow window around the last score, widened
           when the score falls outside it. */
        int lo = best_score - 40, hi = best_score + 40;
        for (;;) {
          v = search(&p, depth, lo, hi, 0, 1);
          if (stop_flag) break;
          if (v <= lo) lo = lo - (best_score - lo) * 2 < -INF ? -INF : lo - (best_score - lo) * 2;
          else if (v >= hi) hi = hi + (hi - best_score) * 2 > INF ? INF : hi + (hi - best_score) * 2;
          else break;
          hist_len = root_hist_len;
        }
      } else {
        v = search(&p, depth, -INF, INF, 0, 1);
      }
      if (stop_flag) {
        /* Time ran out inside this depth: the best move searched in full
           here is kept (the previous best is searched first). */
        if (k == 0 && pv_len[0] > 0) best = pv[0][0];
        break;
      }
      if (pv_len[0] == 0) break;
      excluded[n_excluded++] = pv[0][0];
      root_moves[k] = pv[0][0];
      root_scores[k] = v;
      if (k < multipv) print_info(depth, k + 1, v, pv[0], pv_len[0]);
      if (k == 0) {
        best = pv[0][0];
        best_score = v;
      }
    }
    if (stop_flag) break;
    got = k;
    if (best_score > MATE_BOUND && !inf && depth > 2) {
      /* A mate found: confirm it one ply deeper, then stop. */
      if (depth > (MATE - best_score) + 1) break;
    }
    /* A new depth is worth starting while there is time for most of it;
       an unfinished one still gives its best move. */
    if (!inf && now_ms() - start_ms > soft_ms * 6 / 10) break;
  }
  if (noise > 0 && got > 0) {
    /* Weak levels: among the lines found, a noisy pick. */
    int pick = 0, pick_v = -INF * 2;
    for (int k = 0; k < got; k++) {
      int v = root_scores[k];
      if (v > -MATE_BOUND && v < MATE_BOUND) v += (int)(rng64() % (2 * noise + 1)) - noise;
      if (v > pick_v) {
        pick_v = v;
        pick = k;
      }
    }
    best = root_moves[pick];
  }
  while (inf && !stop_flag) {
    struct timespec t = {0, 5000000};
    nanosleep(&t, NULL);
  }
  char s[8];
  move_str(&root, best, s);
  say("bestmove %s", s);
  return NULL;
}

/* Fairy-Stockfish letters; F/A/E and the makruk names are read too. */
static int piece_of(char ch) {
  int white = ch >= 'A' && ch <= 'Z';
  char u = white ? ch : (char)(ch - 32);
  int t = 0;
  switch (u) {
  case 'P': t = PAWN; break;
  case 'N': t = KNIGHT; break;
  case 'B': case 'A': case 'E': t = ALFIL; break;
  case 'R': t = ROOK; break;
  case 'Q': case 'F': case 'M': t = FERZ; break;
  case 'K': t = KING; break;
  case 'S': t = KHON; break;
  }
  return white ? t : -t;
}

static int load_fen(Pos *p, const char *fen) {
  memset(p, 0, sizeof *p);
  p->king[0] = p->king[1] = -1;
  int sq = 0;
  const char *c = fen;
  for (; *c && *c != ' '; c++) {
    if (*c == '/') continue;
    if (*c >= '1' && *c <= '8') {
      sq += *c - '0';
      continue;
    }
    int pc = piece_of(*c);
    if (pc && sq < 64) put(p, sq, pc);
    sq++;
  }
  while (*c == ' ') c++;
  p->side = *c == 'b' ? 1 : 0;
  if (p->side) p->hash ^= zob_side;
  /* castling and en passant fields, then the quiet plies */
  int field = 0;
  while (*c) {
    while (*c && *c != ' ') c++;
    while (*c == ' ') c++;
    field++;
    if (field == 3 && *c) {
      p->quiet = atoi(c);
      break;
    }
  }
  return 1;
}

static void cmd_position(char *line) {
  char *f = strstr(line, "fen ");
  char *mv = strstr(line, " moves ");
  if (mv) *mv = 0;
  if (f && strstr(line, "position fen") == line) load_fen(&pos, f + 4);
  else set_start(&pos);
  hist_len = 0;
  hist[hist_len++] = pos.hash;
  if (mv) {
    char *save = NULL;
    for (char *t = next_token(mv + 7, &save); t; t = next_token(NULL, &save)) {
      Move m = parse_move(&pos, t);
      if (!m) break;
      Undo u;
      make(&pos, m, &u);
      if (hist_len < 1000) hist[hist_len++] = pos.hash;
    }
  }
  root = pos;
  root_hist_len = hist_len;
}

static int64_t perft(Pos *p, int depth) {
  Move m[MAX_MOVES];
  int n = legal_moves(p, m);
  if (bare_state(p)) return 0;
  if (depth == 1) return n;
  int64_t s = 0;
  for (int i = 0; i < n; i++) {
    Undo u;
    make(p, m[i], &u);
    s += perft(p, depth - 1);
    unmake(p, m[i], &u);
  }
  return s;
}

static void show(const Pos *p) {
  static const char *w = " PNBRQKS";
  for (int r = 0; r < 8; r++) {
    for (int c = 0; c < 8; c++) {
      int x = p->b[r * 8 + c];
      char ch = x ? w[abs(x)] : '.';
      if (makruk && abs(x) == FERZ) ch = 'M';
      if (x < 0) ch = (char)(ch + 32);
      putchar(ch);
      putchar(' ');
    }
    putchar('\n');
  }
  printf("%s to move, %s, quiet %d, check %d\n", p->side ? "black" : "white",
         makruk ? "makruk" : chaturanga ? "chaturanga" : "shatranj", p->quiet,
         in_check(p));
  fflush(stdout);
}

int main(void) {
  for (int i = 0; i < 15; i++)
    for (int k = 0; k < 64; k++) zob[i][k] = rng64();
  zob_side = rng64();
  tt_alloc(32);
  set_start(&pos);
  root = pos;
  hist[0] = pos.hash;
  hist_len = root_hist_len = 1;
  char line[16384];
  while (fgets(line, sizeof line, stdin)) {
    char cmd[32] = {0};
    sscanf(line, "%31s", cmd);
    if (!strcmp(cmd, "uci")) {
      say("id name " NAME);
      say("id author Bayram Kotan");
      say("option name UCI_Variant type combo default shatranj var shatranj "
          "var makruk var chaturanga");
      say("option name MultiPV type spin default 1 min 1 max 8");
      say("option name Skill Level type spin default 20 min -20 max 20");
      say("option name Hash type spin default 32 min 1 max 2048");
      say("uciok");
    } else if (!strcmp(cmd, "isready")) {
      say("readyok");
    } else if (!strcmp(cmd, "ucinewgame")) {
      stop_search();
      tt_clear();
    } else if (!strcmp(cmd, "setoption")) {
      char name[64], value[64];
      if (!parse_setoption(line, name, sizeof name, value, sizeof value)) continue;
      stop_search();
      if (ieq(name, "UCI_Variant")) {
        int mk = ieq(value, "makruk"), ch = ieq(value, "chaturanga");
        if (mk != makruk || ch != chaturanga) {
          makruk = mk;
          chaturanga = ch;
          tt_clear();
        }
        set_start(&pos);
        root = pos;
      } else if (ieq(name, "MultiPV")) {
        multipv = atoi(value);
        if (multipv < 1) multipv = 1;
        if (multipv > 8) multipv = 8;
      } else if (ieq(name, "Skill Level")) {
        skill = atoi(value);
        if (skill < 0) skill = 0;
        if (skill > 20) skill = 20;
      } else if (ieq(name, "Hash")) {
        tt_alloc(atoi(value));
      }
    } else if (!strcmp(cmd, "position")) {
      stop_search();
      cmd_position(line);
    } else if (!strcmp(cmd, "go")) {
      stop_search();
      parse_go(line + 2, root.side == 0);
      start_search();
    } else if (!strcmp(cmd, "stop")) {
      stop_search();
    } else if (!strcmp(cmd, "quit")) {
      stop_search();
      break;
    } else if (!strcmp(cmd, "d")) {
      show(&root);
    } else if (!strcmp(cmd, "moves")) {
      Move m[MAX_MOVES];
      Pos q = root;
      int n = bare_state(&q) ? 0 : legal_moves(&q, m);
      char buf[2048];
      int o = 0;
      for (int i = 0; i < n; i++) {
        char s[8];
        move_str(&q, m[i], s);
        o += snprintf(buf + o, sizeof buf - o, " %s", s);
      }
      buf[o] = 0;
      say("moves%s", buf);
    } else if (!strcmp(cmd, "bench")) {
      /* A fixed search of a few positions of both games. */
      stop_search();
      int saved = makruk, saved_skill = skill, saved_pv = multipv;
      skill = 20;
      multipv = 1;
      static const char *fens[] = {
          "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w - - 0 1",
          "r1b1kb1r/1p1q2pp/p1n1pn2/2pp1p2/3P1P2/2P1PN2/PP1NQ1PP/R1B1KB1R w - - 0 9",
          "4k3/2r5/8/3n4/8/2N5/4R3/4K3 w - - 0 40",
      };
      long long total = 0;
      int64_t t0 = now_ms();
      for (int v = 0; v < 2; v++) {
        makruk = v;
        for (int i = 0; i < 3; i++) {
          tt_clear();
          if (v == 1 && i == 0) set_start(&pos);
          else if (v == 1) continue;
          else load_fen(&pos, fens[i]);
          hist_len = 0;
          hist[hist_len++] = pos.hash;
          root = pos;
          root_hist_len = hist_len;
          char go[] = " depth 10";
          parse_go(go, root.side == 0);
          start_search();
          wait_search();
          total += nodes;
        }
      }
      int64_t ms = now_ms() - t0;
      makruk = saved;
      skill = saved_skill;
      multipv = saved_pv;
      set_start(&pos);
      root = pos;
      tt_clear();
      say("===========================");
      say("Total time (ms) : %lld", (long long)ms);
      say("Nodes searched  : %lld", total);
      say("Nodes/second    : %lld", (long long)(ms > 0 ? total * 1000 / ms : total));
    } else if (!strcmp(cmd, "perft")) {
      int d = atoi(line + 5);
      Pos q = root;
      int64_t t0 = now_ms();
      long long count = d > 0 ? (long long)perft(&q, d) : 1;
      say("perft %d %lld (%lld ms)", d, count, (long long)(now_ms() - t0));
    }
  }
  return 0;
}
