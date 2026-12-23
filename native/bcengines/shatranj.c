/*
 * BoardCraft Shatranj: a UCI engine for shatranj (the chess of the
 * Islamic world, old Arabic and Persian chess), makruk (Thai chess) and
 * chaturanga, with the rules BoardCraft uses (lib/core/games/shatranj.dart):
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
 *  chaturanga  shatranj without the bare king rule.
 *
 * Search: iterative deepening principal variation search on bitboards with
 * aspiration windows, a shared transposition table and any number of
 * threads; null move, reverse futility, late move reductions and pruning,
 * singular extensions, static exchange evaluation, killer, counter,
 * capture and continuation history. Evaluation: a small neural network per
 * game (net.h), trained on the engine's own games.
 *
 * UCI options: UCI_Variant (shatranj, makruk, chaturanga), Threads, Hash,
 * MultiPV, Skill Level (0-20; Fairy-Stockfish's negative levels count as
 * 0). FEN as Fairy-Stockfish writes it: shatranj K Q(firzan) B(alfil) N R
 * P, makruk K M(met) S(khon) N R P. Extra commands: d, eval, bench, perft
 * <n>, moves, result.
 *
 * Copyright (C) 2026 Bayram Kotan. GPL-3.0-or-later.
 */
#include "common.h"

#include <math.h>

#include "net.h"

#define NAME "BoardCraft Shatranj 2.0"

enum { PAWN = 1, KNIGHT, ALFIL, ROOK, FERZ, KING, KHON };
enum { SHATRANJ, MAKRUK, CHATURANGA };
static int variant = SHATRANJ;
static const char *variant_names[] = {"shatranj", "makruk", "chaturanga"};

#define MATE 32000
#define MATE_BOUND (MATE - 1000)
#define NONE 32600
#define INF 32500
#define MAX_PLY 120
#define MAX_MOVES 160
#define MAX_THREADS 64

typedef uint64_t BB;
typedef uint16_t Move; /* from | to << 6; 0 none */
#define FROM(m) ((m) & 63)
#define TO(m) ((m) >> 6)
#define MK(f, t) ((Move)((f) | ((t) << 6)))
#define BIT(s) (1ULL << (s))
#define LSB(b) __builtin_ctzll(b)
#define COUNT(b) __builtin_popcountll(b)
#define POP(b) ((b) &= (b) - 1)

/* Squares run from a8 (0) row by row to h1 (63): White moves to lower
 * rows. */
#define R(s) ((s) >> 3)
#define C(s) ((s) & 7)

typedef struct {
  BB pc[8];  /* by type; pc[0]: all pieces */
  BB col[2];
  int8_t b[64]; /* type, negative for black */
  int16_t quiet;
  int8_t side;
  uint64_t hash;
} Pos;

static uint64_t zob[2][8][64], zob_side;
static BB knight_att[64], alfil_att[64], ferz_att[64], king_att[64];
static BB khon_att[2][64], pawn_att[2][64];
static BB ray[4][64]; /* 0 up (lower rows), 1 left, 2 down, 3 right */
static int lmr[64][64];

static void init_tables(void) {
  static const int kn[8][2] = {{-2, -1}, {-2, 1}, {2, -1}, {2, 1}, {-1, -2}, {1, -2}, {-1, 2}, {1, 2}};
  for (int c = 0; c < 2; c++)
    for (int t = 0; t < 8; t++)
      for (int s = 0; s < 64; s++) zob[c][t][s] = rng64();
  zob_side = rng64();
  for (int s = 0; s < 64; s++) {
    int r = R(s), c = C(s);
#define SET(bb, rr, cc) \
  if ((rr) >= 0 && (rr) < 8 && (cc) >= 0 && (cc) < 8) bb |= BIT((rr) * 8 + (cc))
    for (int k = 0; k < 8; k++) SET(knight_att[s], r + kn[k][0], c + kn[k][1]);
    for (int dr = -1; dr <= 1; dr++)
      for (int dc = -1; dc <= 1; dc++)
        if (dr || dc) SET(king_att[s], r + dr, c + dc);
    for (int dr = -1; dr <= 1; dr += 2)
      for (int dc = -1; dc <= 1; dc += 2) {
        SET(ferz_att[s], r + dr, c + dc);
        SET(alfil_att[s], r + 2 * dr, c + 2 * dc);
      }
    for (int sd = 0; sd < 2; sd++) {
      int f = sd == 0 ? -1 : 1;
      SET(pawn_att[sd][s], r + f, c - 1);
      SET(pawn_att[sd][s], r + f, c + 1);
      khon_att[sd][s] = ferz_att[s];
      SET(khon_att[sd][s], r + f, c);
    }
    for (int k = 1; k < 8; k++) {
      SET(ray[0][s], r - k, c);
      SET(ray[1][s], r, c - k);
      SET(ray[2][s], r + k, c);
      SET(ray[3][s], r, c + k);
    }
#undef SET
  }
  for (int d = 1; d < 64; d++)
    for (int m = 1; m < 64; m++) lmr[d][m] = (int)(1024 * (0.55 + log(d) * log(m) / 2.1));
}

static inline BB rook_att(int s, BB occ) {
  BB a = 0, x;
  x = ray[0][s] & occ;
  a |= ray[0][s] ^ (x ? ray[0][63 - __builtin_clzll(x)] : 0);
  x = ray[1][s] & occ;
  a |= ray[1][s] ^ (x ? ray[1][63 - __builtin_clzll(x)] : 0);
  x = ray[2][s] & occ;
  a |= ray[2][s] ^ (x ? ray[2][LSB(x)] : 0);
  x = ray[3][s] & occ;
  a |= ray[3][s] ^ (x ? ray[3][LSB(x)] : 0);
  return a;
}

static inline int promotion_row(int side) {
  return variant == MAKRUK ? (side == 0 ? 2 : 5) : (side == 0 ? 0 : 7);
}

static inline void put(Pos *p, int s, int t, int c) {
  p->pc[t] |= BIT(s);
  p->pc[0] |= BIT(s);
  p->col[c] |= BIT(s);
  p->b[s] = (int8_t)(c ? -t : t);
  p->hash ^= zob[c][t][s];
}
static inline void clear_sq(Pos *p, int s) {
  int x = p->b[s], c = x < 0, t = c ? -x : x;
  p->pc[t] ^= BIT(s);
  p->pc[0] ^= BIT(s);
  p->col[c] ^= BIT(s);
  p->b[s] = 0;
  p->hash ^= zob[c][t][s];
}

static void set_start(Pos *p) {
  static const int back[8] = {ROOK, KNIGHT, ALFIL, FERZ, KING, ALFIL, KNIGHT, ROOK};
  static const int mw[8] = {ROOK, KNIGHT, KHON, KING, FERZ, KHON, KNIGHT, ROOK};
  static const int mb[8] = {ROOK, KNIGHT, KHON, FERZ, KING, KHON, KNIGHT, ROOK};
  memset(p, 0, sizeof *p);
  int mk = variant == MAKRUK;
  for (int c = 0; c < 8; c++) {
    put(p, c, mk ? mb[c] : back[c], 1);
    put(p, (mk ? 16 : 8) + c, PAWN, 1);
    put(p, (mk ? 40 : 48) + c, PAWN, 0);
    put(p, 56 + c, mk ? mw[c] : back[c], 0);
  }
}

/* The pieces of both sides that attack [s], with the board [occ]. */
static inline BB attackers(const Pos *p, int s, BB occ) {
  BB a = (knight_att[s] & p->pc[KNIGHT]) | (king_att[s] & p->pc[KING]) |
         (ferz_att[s] & p->pc[FERZ]) | (alfil_att[s] & p->pc[ALFIL]);
  /* A pawn or khon of a side stands where one of the other side on [s]
   * would strike. */
  a |= pawn_att[1][s] & p->pc[PAWN] & p->col[0];
  a |= pawn_att[0][s] & p->pc[PAWN] & p->col[1];
  a |= khon_att[1][s] & p->pc[KHON] & p->col[0];
  a |= khon_att[0][s] & p->pc[KHON] & p->col[1];
  if ((ray[0][s] | ray[1][s] | ray[2][s] | ray[3][s]) & p->pc[ROOK])
    a |= rook_att(s, occ) & p->pc[ROOK];
  return a;
}
static inline int attacked(const Pos *p, int s, int by) {
  return (attackers(p, s, p->pc[0]) & p->col[by]) != 0;
}
static inline int king_sq(const Pos *p, int side) {
  BB k = p->pc[KING] & p->col[side];
  return k ? LSB(k) : -1;
}
static inline int in_check(const Pos *p) {
  int k = king_sq(p, p->side);
  return k < 0 || attacked(p, k, 1 - p->side);
}
/* Pieces besides the king. */
static inline int men(const Pos *p, int side) { return COUNT(p->col[side] & ~p->pc[KING]); }

static inline BB piece_att(int t, int side, int s, BB occ) {
  switch (t) {
  case PAWN: return pawn_att[side][s];
  case KNIGHT: return knight_att[s];
  case ALFIL: return alfil_att[s];
  case ROOK: return rook_att(s, occ);
  case FERZ: return ferz_att[s];
  case KING: return king_att[s];
  default: return khon_att[side][s];
  }
}

/* Pseudo-legal moves: all of them, or captures and promotions only. */
static int gen(const Pos *p, Move *out, int tactical) {
  int n = 0, s = p->side;
  BB own = p->col[s], enemy = p->col[1 - s], occ = p->pc[0];
  BB target = tactical ? enemy : ~own;
  BB pawns = own & p->pc[PAWN];
  int up = s == 0 ? -8 : 8, pr = promotion_row(s);
  while (pawns) {
    int f = LSB(pawns);
    POP(pawns);
    int t = f + up;
    if (t < 0 || t > 63) continue;
    if (!(occ & BIT(t)) && (!tactical || R(t) == pr)) out[n++] = MK(f, t);
    BB a = pawn_att[s][f] & enemy;
    while (a) {
      out[n++] = MK(f, LSB(a));
      POP(a);
    }
  }
  BB rest = own & ~p->pc[PAWN];
  while (rest) {
    int f = LSB(rest);
    POP(rest);
    int t = p->b[f] < 0 ? -p->b[f] : p->b[f];
    BB a = piece_att(t, s, f, occ) & target;
    while (a) {
      out[n++] = MK(f, LSB(a));
      POP(a);
    }
  }
  return n;
}

static inline int type_at(const Pos *p, int s) { return p->b[s] < 0 ? -p->b[s] : p->b[s]; }
static inline int is_capture(const Pos *p, Move m) { return p->b[TO(m)] != 0; }
static inline int is_promotion(const Pos *p, Move m) {
  return type_at(p, FROM(m)) == PAWN && R(TO(m)) == promotion_row(p->side);
}

/* Plays [m] on [q] = a copy of [p]; 0 when it leaves the king in check. */
static inline int make(const Pos *p, Move m, Pos *q) {
  *q = *p;
  int f = FROM(m), t = TO(m), s = p->side;
  int pt = type_at(p, f), cap = p->b[t] != 0;
  if (cap) clear_sq(q, t);
  clear_sq(q, f);
  put(q, t, pt == PAWN && R(t) == promotion_row(s) ? FERZ : pt, s);
  q->quiet = cap || pt == PAWN ? 0 : (int16_t)(p->quiet + 1);
  q->side = (int8_t)(1 - s);
  q->hash ^= zob_side;
  int k = king_sq(q, s);
  return k >= 0 && !attacked(q, k, 1 - s);
}

/* [m] can be played here (a move from the hash table or a killer). */
static int pseudo_legal(const Pos *p, Move m) {
  int f = FROM(m), t = TO(m), s = p->side;
  if (!m || !(p->col[s] & BIT(f)) || (p->col[s] & BIT(t))) return 0;
  int pt = type_at(p, f);
  if (pt == PAWN) {
    if (p->b[t]) return (pawn_att[s][f] & BIT(t)) != 0;
    return t == f + (s == 0 ? -8 : 8);
  }
  return (piece_att(pt, s, f, p->pc[0]) & BIT(t)) != 0;
}

static int legal_moves(const Pos *p, Move *out) {
  Move all[MAX_MOVES];
  int n = gen(p, all, 0), k = 0;
  Pos q;
  for (int i = 0; i < n; i++)
    if (make(p, all[i], &q)) out[k++] = all[i];
  return k;
}

/* Bare king (shatranj): 0 play on, 1 the side to move is bared and has
 * lost, 2 both kings bare (draw). */
static int bare_state(const Pos *p) {
  if (variant != SHATRANJ) return 0;
  int s = p->side;
  if (p->col[s] & ~p->pc[KING]) return 0;
  BB their = p->col[1 - s] & ~p->pc[KING];
  if (!their) return 2;
  if (!(their & (their - 1))) {
    /* One piece left: the king may take it, unless it is guarded. */
    int k = king_sq(p, s), x = LSB(their), ek = king_sq(p, 1 - s);
    if (k >= 0 && (king_att[k] & their) && (ek < 0 || !(king_att[ek] & BIT(x)))) return 0;
  }
  return 1;
}

/* Makruk: the plies without a capture or pawn move at which a pawnless
 * position is drawn; 0 when no count runs. */
static int makruk_limit(const Pos *p) {
  if (p->pc[PAWN]) return 0;
  int a = men(p, 0), b = men(p, 1);
  if (!a && !b) return -1;
  if (a && b) return 128;
  BB strong = p->col[a ? 0 : 1];
  int rooks = COUNT(p->pc[ROOK] & strong), khons = COUNT(p->pc[KHON] & strong);
  int knights = COUNT(p->pc[KNIGHT] & strong);
  int limit = rooks >= 2 ? 8 : rooks == 1 ? 16 : khons >= 2 ? 22 : knights >= 2 ? 32 : khons == 1 ? 44 : 64;
  int left = 2 * (limit - (a + b + 2));
  return left > 0 ? left : -1;
}

static int drawn_by_rule(const Pos *p) {
  if (variant != MAKRUK) return p->quiet >= 140;
  int l = makruk_limit(p);
  return l < 0 || (l > 0 && p->quiet >= l);
}

/* ---------------------------------------------------------- evaluation */

/* pawn, knight, alfil, rook, firzan/met, king, khon */
static const int val[8] = {0, 100, 320, 130, 520, 180, 0, 270};

#ifndef BC_NO_NETS
#include "nets/shatranj.h"
#include "nets/makruk.h"
#include "nets/chaturanga.h"
static const Net *const nets[3] = {&net_shatranj, &net_makruk, &net_chaturanga};
#endif

/* The network's inputs: every piece as (own or enemy, type, square) seen
 * from the side to move, whose pieces always move up the board. */
static int features(const Pos *p, uint16_t *f) {
  int n = 0, s = p->side, flip = s ? 56 : 0;
  BB all = p->pc[0];
  while (all) {
    int sq = LSB(all);
    POP(all);
    int x = p->b[sq], c = x < 0, t = c ? -x : x;
    if (t == KHON) t = ALFIL; /* never both in one game */
    f[n++] = (uint16_t)(((c != s) * 6 + t - 1) * 64 + (sq ^ flip));
  }
  return n;
}
static inline int bucket_of(int pieces) {
  int b = (pieces - 1) / 4;
  return b > 7 ? 7 : b;
}

static int hand_eval(const Pos *p) {
  int score = 0, full = COUNT(p->pc[0]) > 12;
  for (int c = 0; c < 2; c++) {
    int v = 0;
    BB own = p->col[c];
    while (own) {
      int s = LSB(own);
      POP(own);
      int r = R(s), cc = C(s), t = type_at(p, s), rel = c == 0 ? 7 - r : r;
      int centre = 6 - (r < 4 ? 3 - r : r - 4) - (cc < 4 ? 3 - cc : cc - 4);
      v += val[t];
      switch (t) {
      case PAWN: {
        int adv = variant == MAKRUK ? (rel - 2) * 2 : rel - 1;
        if (adv > 0) v += adv * adv * 2;
        if (cc >= 2 && cc <= 5) v += 6;
        if (pawn_att[1 - c][s] & p->pc[PAWN] & p->col[c]) v += 8;
        break;
      }
      case KNIGHT: v += centre * 7 + (rel >= 4 ? 10 : 0); break;
      case ALFIL: v += centre * 3; break;
      case FERZ: v += centre * 5; break;
      case KHON: v += centre * 5 + (rel >= 3 ? 6 : 0); break;
      case ROOK: v += COUNT(rook_att(s, p->pc[0]) & ~p->pc[0]) * 4 + (rel == 6 ? 20 : 0); break;
      case KING:
        if (full) v += -rel * 10 + 8 * COUNT(king_att[s] & p->pc[PAWN] & p->col[c]);
        else v += centre * 6;
      }
    }
    score += c == p->side ? v : -v;
  }
  return score;
}

/* From the side to move, in centipawns. */
static int evaluate(const Pos *p) {
  int v;
#ifndef BC_NO_NETS
  if (nets[variant]->inputs) {
    uint16_t f[64];
    int n = features(p, f);
    v = net_eval(nets[variant], f, n, bucket_of(n));
  } else
#endif
    v = hand_eval(p);
  int mine = men(p, p->side), theirs = men(p, 1 - p->side);
  /* A lone king: drive it to the edge and bring the own king close. */
  if (variant != SHATRANJ && (!mine || !theirs) && !(p->pc[PAWN] & p->col[mine ? 1 - p->side : p->side])) {
    int strong = mine ? p->side : 1 - p->side;
    int wk = king_sq(p, 1 - strong), sk = king_sq(p, strong);
    if (wk >= 0 && sk >= 0) {
      int r = R(wk), c = C(wk);
      int edge = (r < 4 ? 3 - r : r - 4) + (c < 4 ? 3 - c : c - 4);
      int d = abs(R(wk) - R(sk)) + abs(C(wk) - C(sk));
      int x = edge * 20 + (14 - d) * 8;
      v += mine ? x : -x;
    }
  }
  /* Nearer the move limit, nearer a draw. */
  int limit = 140;
  if (variant == MAKRUK) {
    int l = makruk_limit(p);
    if (l > 0) limit = l;
  }
  if (p->quiet > 8) v = v * (limit + 40 - p->quiet) / (limit + 32);
  if (v > MATE_BOUND - 100) v = MATE_BOUND - 100;
  if (v < -MATE_BOUND + 100) v = -MATE_BOUND + 100;
  return v;
}

/* ---------------------------------------------------------- hash table */

/* Four entries to a 64-byte line. The key is stored xored with the data,
 * so an entry torn by two threads does not match. */
typedef struct {
  uint64_t key, data;
} TT;
static TT *tt = NULL;
static uint64_t tt_mask;
static int tt_age = 0;
enum { UPPER = 1, LOWER = 2, EXACT = 3 };

static void tt_alloc(int mb) {
  free(tt);
  tt = table_alloc(mb, sizeof(TT), &tt_mask);
}
static void tt_clear(void) {
  memset(tt, 0, (tt_mask + 1) * sizeof(TT));
  tt_age = 0;
}
static inline int to_tt(int s, int ply) { return s > MATE_BOUND ? s + ply : s < -MATE_BOUND ? s - ply : s; }
static inline int from_tt(int s, int ply) { return s > MATE_BOUND ? s - ply : s < -MATE_BOUND ? s + ply : s; }

typedef struct {
  Move move;
  int score, eval, depth, bound;
} Hit;

/* data: move 16, score 16, eval 16, depth 8, bound 2, age 6 */
static inline int tt_probe(uint64_t h, Hit *o) {
  TT *e = &tt[(h & tt_mask) & ~3ULL];
  for (int i = 0; i < 4; i++) {
    uint64_t d = e[i].data;
    if ((e[i].key ^ d) == h && d) {
      o->move = (Move)d;
      o->score = (int16_t)(d >> 16);
      o->eval = (int16_t)(d >> 32);
      o->depth = (int)((d >> 48) & 255) - 8;
      o->bound = (int)((d >> 56) & 3);
      return 1;
    }
  }
  return 0;
}
static inline void tt_store(uint64_t h, Move m, int score, int eval, int depth, int bound) {
  if (tt_mask < 3) return;
  TT *e = &tt[(h & tt_mask) & ~3ULL], *w = e;
  int worst = 1 << 20;
  for (int i = 0; i < 4; i++) {
    uint64_t d = e[i].data;
    if (!d || (e[i].key ^ d) == h) {
      w = &e[i];
      if (d) {
        if (!m) m = (Move)d;
        if (bound != EXACT && (int)((d >> 48) & 255) - 8 > depth + 3 && (int)(d >> 58) == tt_age) return;
      }
      break;
    }
    int v = (int)((d >> 48) & 255) - 8 * ((tt_age - (int)(d >> 58)) & 63);
    if (v < worst) {
      worst = v;
      w = &e[i];
    }
  }
  uint64_t d = (uint64_t)m | ((uint64_t)(uint16_t)score << 16) | ((uint64_t)(uint16_t)eval << 32) |
               ((uint64_t)(uint8_t)(depth + 8) << 48) | ((uint64_t)bound << 56) | ((uint64_t)tt_age << 58);
  w->data = d;
  w->key = h ^ d;
}

/* -------------------------------------------------------------- search */

typedef struct {
  Move move, excluded, killer[2];
  int eval, piece_to; /* the move played here as piece * 64 + to, -1 none */
  int check;
} Stack;

#define GAME_MAX 2048
typedef struct {
  int id;
  Pos root;
  int64_t nodes;
  int sel;
  uint64_t hist[GAME_MAX + MAX_PLY + 8];
  int hist_len, root_len;
  Stack st[MAX_PLY + 8];
  Move pv[MAX_PLY + 2][MAX_PLY + 2];
  int pv_len[MAX_PLY + 2];
  int16_t quiet_h[2][64][64];
  int16_t capture_h[14][64][8];
  int16_t cont_h[2][14 * 64][14 * 64]; /* after the last move, and the one before */
  Move counter[14 * 64];
  int16_t corr[2][16384]; /* how wrong the evaluation was, by pawns */
  Move skip[8];           /* MultiPV: moves already reported */
  int n_skip;
  Move best;
  int score, depth;
  int root_ok; /* pv[0][0] is a proven move of this window */
} Thread;

static Thread *threads[MAX_THREADS];
static int n_threads = 1;
static int skill = 20, multipv = 1;
static int64_t root_effort[64 * 64];
/* Self-play: no new depth after this many nodes (0 = off). */
static int64_t soft_nodes = 0;

static inline int code_of(const Pos *p, int s) {
  int x = p->b[s];
  return x < 0 ? 6 - x : x - 1; /* 0..13 */
}

static inline void bump(int16_t *h, int bonus) {
  int a = bonus < 0 ? -bonus : bonus;
  *h = (int16_t)(*h + bonus - *h * a / 16384);
}

/* Repetition: once more inside the search, or a second time before it. */
static int repeated(const Thread *t, const Pos *p) {
  int last = t->hist_len - 1, lim = last - p->quiet, seen = 0;
  if (lim < 0) lim = 0;
  for (int i = last - 2; i >= lim; i -= 2)
    if (t->hist[i] == p->hash) {
      if (i >= t->root_len - 1) return 1;
      if (++seen == 2) return 1;
    }
  return 0;
}

/* Static exchange evaluation: [m] wins at least [threshold]. */
static int see(const Pos *p, Move m, int threshold) {
  int f = FROM(m), t = TO(m);
  int gain = val[type_at(p, t)];
  int next = type_at(p, f);
  if (is_promotion(p, m)) {
    gain += val[FERZ] - val[PAWN];
    next = FERZ;
  }
  int bal = gain - threshold;
  if (bal < 0) return 0;
  bal -= next == KING ? 10000 : val[next];
  if (bal >= 0) return 1;
  BB occ = (p->pc[0] ^ BIT(f)) | BIT(t);
  BB att = attackers(p, t, occ) & occ;
  int side = 1 - p->side;
  static const int by_value[7] = {PAWN, ALFIL, FERZ, KHON, KNIGHT, ROOK, KING};
  for (;;) {
    BB mine = att & p->col[side];
    if (!mine) break;
    int pt = KING;
    BB x = 0;
    for (int i = 0; i < 7; i++)
      if ((x = mine & p->pc[by_value[i]])) {
        pt = by_value[i];
        break;
      }
    occ ^= x & -x;
    if (ray[0][t] & p->pc[ROOK] || (ray[1][t] | ray[2][t] | ray[3][t]) & p->pc[ROOK])
      att |= rook_att(t, occ) & p->pc[ROOK];
    att &= occ;
    side = 1 - side;
    bal = -bal - 1 - (pt == KING ? 10000 : val[pt]);
    if (bal >= 0) {
      if (pt == KING && (att & p->col[side])) side = 1 - side;
      break;
    }
  }
  return p->side != side;
}

static inline int corr_key(const Pos *p) {
  return (int)((p->pc[PAWN] & p->col[0]) * 0x9E3779B97F4A7C15ULL >> 50) ^
         (int)((p->pc[PAWN] & p->col[1]) * 0xC2B2AE3D27D4EB4FULL >> 50);
}
static inline int corrected(const Thread *t, const Pos *p, int raw) {
  int v = raw + t->corr[p->side][corr_key(p) & 16383] / 64;
  if (v > MATE_BOUND - 1) v = MATE_BOUND - 1;
  if (v < -MATE_BOUND + 1) v = -MATE_BOUND + 1;
  return v;
}

typedef struct {
  Move m[MAX_MOVES];
  int s[MAX_MOVES];
  int n;
} List;

static void score_moves(const Thread *t, const Pos *p, List *l, Move ttm, int ply) {
  const Stack *ss = &t->st[ply + 4];
  int c1 = ply >= 0 ? ss[-1].piece_to : -1, c2 = ss[-2].piece_to;
  Move counter = c1 >= 0 ? t->counter[c1] : 0;
  for (int i = 0; i < l->n; i++) {
    Move m = l->m[i];
    int f = FROM(m), to = TO(m), pc = code_of(p, f);
    if (m == ttm) l->s[i] = 1 << 30;
    else if (p->b[to] || is_promotion(p, m)) {
      int v = val[type_at(p, to)] * 32 + t->capture_h[pc][to][type_at(p, to)] / 4;
      if (is_promotion(p, m)) v += 2500;
      l->s[i] = v + (see(p, m, -20) ? 1 << 24 : -(1 << 24));
    } else if (m == ss->killer[0]) l->s[i] = (1 << 22) + 2;
    else if (m == ss->killer[1]) l->s[i] = (1 << 22) + 1;
    else if (m == counter) l->s[i] = 1 << 22;
    else {
      int pt = pc * 64 + to;
      l->s[i] = 2 * t->quiet_h[p->side][f][to] + (c1 >= 0 ? 2 * t->cont_h[0][c1][pt] : 0) +
                (c2 >= 0 ? t->cont_h[1][c2][pt] : 0);
    }
  }
}
static inline Move next_move(List *l, int i, int *score) {
  int b = i;
  for (int k = i + 1; k < l->n; k++)
    if (l->s[k] > l->s[b]) b = k;
  Move m = l->m[b];
  int s = l->s[b];
  l->m[b] = l->m[i];
  l->s[b] = l->s[i];
  l->m[i] = m;
  l->s[i] = s;
  *score = s;
  return m;
}

static inline int out_of_time(Thread *t) {
  if (stop_flag) return 1;
  t->nodes++;
  if (t->id == 0) {
    if (max_nodes && t->nodes * n_threads >= max_nodes) {
      stop_flag = 1;
      return 1;
    }
    if ((t->nodes & 1023) == 0) return time_up();
  }
  return 0;
}

static int qsearch(Thread *t, const Pos *p, int alpha, int beta, int ply) {
  t->pv_len[ply] = ply;
  if (out_of_time(t)) return 0;
  if (ply > t->sel) t->sel = ply;
  int bare = bare_state(p);
  if (bare == 2) return 0;
  if (bare == 1) return -MATE + ply;
  if (drawn_by_rule(p) || repeated(t, p)) return 0;
  if (ply >= MAX_PLY - 1) return evaluate(p);
  Hit h = {0, 0, NONE, -8, 0};
  int hit = tt_probe(p->hash, &h), pvn = beta - alpha > 1;
  if (hit && !pvn) {
    int s = from_tt(h.score, ply);
    if (h.bound == EXACT || (h.bound == LOWER && s >= beta) || (h.bound == UPPER && s <= alpha)) return s;
  }
  int check = in_check(p), best, stand = -NONE, raw = NONE;
  if (check) {
    best = -MATE + ply;
  } else {
    raw = hit && h.eval != NONE ? h.eval : evaluate(p);
    stand = corrected(t, p, raw);
    if (hit) {
      int s = from_tt(h.score, ply);
      if (h.bound == EXACT || (h.bound == LOWER && s > stand) || (h.bound == UPPER && s < stand)) stand = s;
    }
    if (stand >= beta) return stand;
    if (stand > alpha) alpha = stand;
    best = stand;
  }
  Stack *ss = &t->st[ply + 4];
  List l;
  l.n = gen(p, l.m, !check);
  score_moves(t, p, &l, hit ? h.move : 0, ply);
  int a0 = alpha, legal = 0;
  /* Taking the last piece bares the king and wins: never pruned. */
  int baring = variant == SHATRANJ && men(p, 1 - p->side) == 1;
  Move bm = 0;
  for (int i = 0; i < l.n; i++) {
    int sc;
    Move m = next_move(&l, i, &sc);
    if (!baring && best > -MATE_BOUND) {
      if (check) {
        if (legal && !p->b[TO(m)]) break;
      } else {
        if (sc < 0) break; /* loses material */
        if (stand + 180 + val[type_at(p, TO(m))] + (is_promotion(p, m) ? 80 : 0) <= alpha) continue;
      }
    }
    Pos q;
    if (!make(p, m, &q)) continue;
    legal++;
    ss->move = m;
    ss->piece_to = code_of(p, FROM(m)) * 64 + TO(m);
    t->hist[t->hist_len++] = q.hash;
    int v = -qsearch(t, &q, -beta, -alpha, ply + 1);
    t->hist_len--;
    if (stop_flag) return 0;
    if (v > best) {
      best = v;
      if (v > alpha) {
        alpha = v;
        bm = m;
        if (pvn) {
          t->pv[ply][ply] = m;
          for (int x = ply + 1; x < t->pv_len[ply + 1]; x++) t->pv[ply][x] = t->pv[ply + 1][x];
          t->pv_len[ply] = t->pv_len[ply + 1] > ply + 1 ? t->pv_len[ply + 1] : ply + 1;
        }
        if (v >= beta) break;
      }
    }
  }
  tt_store(p->hash, bm, to_tt(best, ply), raw, 0, best >= beta ? LOWER : best > a0 ? EXACT : UPPER);
  return best;
}

static int search(Thread *t, const Pos *p, int depth, int alpha, int beta, int ply, int cut) {
  if (depth <= 0) return qsearch(t, p, alpha, beta, ply);
  t->pv_len[ply] = ply;
  if (out_of_time(t)) return 0;
  if (ply > t->sel) t->sel = ply;
  Stack *ss = &t->st[ply + 4];
  int pvn = beta - alpha > 1, root = ply == 0;
  Move excluded = ss->excluded;
  if (!root) {
    int bare = bare_state(p);
    if (bare == 2) return 0;
    if (bare == 1) return -MATE + ply;
    if (repeated(t, p)) return 0;
    if (drawn_by_rule(p)) {
      if (in_check(p)) {
        Move x[MAX_MOVES];
        if (!legal_moves(p, x)) return -MATE + ply;
      }
      return 0;
    }
    if (ply >= MAX_PLY - 1) return evaluate(p);
    if (alpha < -MATE + ply) alpha = -MATE + ply;
    if (beta > MATE - ply - 1) beta = MATE - ply - 1;
    if (alpha >= beta) return alpha;
  }
  Hit h = {0, 0, NONE, -8, 0};
  int hit = !excluded && tt_probe(p->hash, &h);
  int tts = hit ? from_tt(h.score, ply) : NONE;
  Move ttm = root && t->depth > 0 && t->n_skip == 0 && t->best ? t->best : hit ? h.move : 0;
  if (hit && !pvn && h.depth >= depth && p->quiet < 100 &&
      (h.bound == EXACT || (h.bound == LOWER && tts >= beta) || (h.bound == UPPER && tts <= alpha)))
    return tts;

  int check = ss->check = in_check(p);
  int raw = NONE, ev;
  if (check) ev = ss->eval = -NONE;
  else if (excluded) ev = ss->eval;
  else {
    raw = hit && h.eval != NONE ? h.eval : evaluate(p);
    ev = ss->eval = corrected(t, p, raw);
    if (hit && (h.bound == EXACT || (h.bound == LOWER && tts > ev) || (h.bound == UPPER && tts < ev))) ev = tts;
  }
  int improving = !check && ply >= 2 && ss[-2].eval != -NONE && ss->eval > ss[-2].eval;
  ss[1].excluded = 0;
  ss[2].killer[0] = ss[2].killer[1] = 0;
  int baring = variant == SHATRANJ && men(p, 1 - p->side) == 1;

  if (!pvn && !check && !excluded) {
    /* Far above beta near the leaves. */
    if (depth <= 8 && ev - 75 * (depth - improving) >= beta && ev < MATE_BOUND && beta > -MATE_BOUND)
      return beta + (ev - beta) / 3;
    /* Far below alpha: only captures could help. */
    if (depth <= 3 && !baring && ev + 220 * depth + 80 < alpha) {
      int v = qsearch(t, p, alpha, alpha + 1, ply);
      if (v <= alpha) return v;
    }
    /* Null move, with pieces besides pawns: the slow pieces of these
     * games know zugzwang, so deep ones are verified. */
    if (depth >= 3 && ev >= beta && ss->eval >= beta - 20 * depth + 100 && ss[-1].move && beta > -MATE_BOUND &&
        COUNT(p->col[p->side] & ~p->pc[PAWN] & ~p->pc[KING]) >= 2) {
      int r = 3 + depth / 4 + (ev - beta > 600 ? 3 : (ev - beta) / 200);
      Pos q = *p;
      q.side = (int8_t)(1 - p->side);
      q.hash ^= zob_side;
      q.quiet = 0;
      ss->move = 0;
      ss->piece_to = -1;
      t->hist[t->hist_len++] = q.hash;
      int v = -search(t, &q, depth - r, -beta, -beta + 1, ply + 1, !cut);
      t->hist_len--;
      if (stop_flag) return 0;
      if (v >= beta) {
        if (v > MATE_BOUND) v = beta;
        if (depth < 10) return v;
        Move keep = ss[-1].move;
        ss[-1].move = 0; /* no second null move in the check */
        int w = search(t, p, depth - r, beta - 1, beta, ply, 0);
        ss[-1].move = keep;
        if (stop_flag) return 0;
        if (w >= beta) return v;
        t->pv_len[ply] = ply;
      }
    }
  }
  if (!ttm && depth >= 4 && (pvn || cut)) depth--;

  List l;
  l.n = gen(p, l.m, 0);
  score_moves(t, p, &l, ttm, ply);
  int best = -NONE, legal = 0, a0 = alpha;
  Move bm = 0, quiets[64], caps[32];
  int nq = 0, nc = 0;
  int c1 = ss[-1].piece_to, c2 = ss[-2].piece_to;
  int skip_quiets = 0;
  for (int i = 0; i < l.n; i++) {
    int sc;
    Move m = next_move(&l, i, &sc);
    if (m == excluded) continue;
    if (root) {
      int s = 0;
      for (int x = 0; x < t->n_skip; x++) s |= t->skip[x] == m;
      if (s) continue;
    }
    int cap = p->b[TO(m)] != 0, tactical = cap || is_promotion(p, m);
    int pt = code_of(p, FROM(m)) * 64 + TO(m);
    if (skip_quiets && !tactical && m != ttm) continue;
    int hs = tactical ? 0
                      : 2 * t->quiet_h[p->side][FROM(m)][TO(m)] + (c1 >= 0 ? 2 * t->cont_h[0][c1][pt] : 0) +
                            (c2 >= 0 ? t->cont_h[1][c2][pt] : 0);
    if (!root && best > -MATE_BOUND && !baring) {
      int rd = depth - lmr[depth > 63 ? 63 : depth][legal + 1 > 63 ? 63 : legal + 1] / 1024;
      if (rd < 0) rd = 0;
      if (!tactical) {
        if (!check && legal >= (4 + depth * depth) / (2 - improving)) {
          skip_quiets = 1;
          continue;
        }
        if (!check && rd <= 7 && ss->eval + 110 + 95 * rd + hs / 160 <= alpha) {
          skip_quiets = 1;
          continue;
        }
        if (rd <= 4 && hs < -5200 * rd - 1500) continue;
        if (rd <= 8 && !see(p, m, -28 * rd * rd)) continue;
      } else if (depth <= 7 && sc < 0 && !see(p, m, -85 * depth)) {
        continue;
      }
    }
    Pos q;
    if (!make(p, m, &q)) continue;
    legal++;
    int gives = in_check(&q), ext = 0;
    /* Singular: every other move is clearly worse than the hash move. */
    if (!root && m == ttm && depth >= 7 && !excluded && hit && h.depth >= depth - 3 && (h.bound & LOWER) &&
        tts > -MATE_BOUND && tts < MATE_BOUND && ply < 2 * t->depth) {
      int sb = tts - 2 * depth;
      ss->excluded = m;
      int v = search(t, p, (depth - 1) / 2, sb - 1, sb, ply, cut);
      ss->excluded = 0;
      if (stop_flag) return 0;
      t->pv_len[ply] = ply;
      if (v < sb) ext = !pvn && v < sb - 18 ? 2 : 1;
      else if (sb >= beta) return sb;
      else if (tts >= beta) ext = -1;
    } else if (gives && see(p, m, 0) && ply < 2 * t->depth) {
      ext = 1;
    }
    ss->move = m;
    ss->piece_to = pt;
    t->hist[t->hist_len++] = q.hash;
    int64_t n0 = t->nodes;
    int nd = depth - 1 + ext, v = 0;
    if (depth >= 2 && legal > 1 + root + pvn && (!tactical || sc < 0)) {
      int r = lmr[depth > 63 ? 63 : depth][legal > 63 ? 63 : legal];
      r += (cut ? 1100 : 0) - (pvn ? 1000 : 0) + (improving ? 0 : 500) - (gives ? 700 : 0) - (check ? 500 : 0);
      if (tactical) r -= 700;
      else r -= hs / 14;
      if (m == ss->killer[0] || m == ss->killer[1]) r -= 900;
      r /= 1024;
      if (r < 0) r = 0;
      int rd = nd - r;
      if (rd < 1) rd = 1;
      if (rd > nd) rd = nd;
      v = -search(t, &q, rd, -alpha - 1, -alpha, ply + 1, 1);
      if (v > alpha && rd < nd) {
        if (v > best + 60) nd++;
        else if (v < best + 8) nd--;
        if (nd > rd) v = -search(t, &q, nd, -alpha - 1, -alpha, ply + 1, !cut);
      }
    } else if (!pvn || legal > 1) {
      v = -search(t, &q, nd, -alpha - 1, -alpha, ply + 1, !cut);
    }
    if (pvn && (legal == 1 || v > alpha)) v = -search(t, &q, nd, -beta, -alpha, ply + 1, 0);
    t->hist_len--;
    if (stop_flag) return 0;
    if (root && t->id == 0) root_effort[m & 4095] += t->nodes - n0;
    if (v > best) {
      best = v;
      if (v > alpha) {
        bm = m;
        if (pvn) {
          t->pv[ply][ply] = m;
          for (int x = ply + 1; x < t->pv_len[ply + 1]; x++) t->pv[ply][x] = t->pv[ply + 1][x];
          t->pv_len[ply] = t->pv_len[ply + 1] > ply + 1 ? t->pv_len[ply + 1] : ply + 1;
          if (root) t->root_ok = 1;
        }
        if (v >= beta) break;
        alpha = v;
      }
    }
    if (m != bm) {
      if (tactical && nc < 32) caps[nc++] = m;
      else if (!tactical && nq < 64) quiets[nq++] = m;
    }
  }
  if (!legal) {
    if (excluded) return alpha;
    if (root && t->n_skip) return -INF;
    /* No move: shatranj loses (mate or stalemate); in makruk mate loses
     * and stalemate draws. */
    return variant == MAKRUK && !check ? 0 : -MATE + ply;
  }
  if (best == -NONE) best = a0; /* everything was pruned */
  if (best >= beta && bm) {
    int bonus = depth * 170 - 60;
    if (bonus > 2000) bonus = 2000;
    int pt = code_of(p, FROM(bm)) * 64 + TO(bm);
    if (!p->b[TO(bm)] && !is_promotion(p, bm)) {
      if (ss->killer[0] != bm) {
        ss->killer[1] = ss->killer[0];
        ss->killer[0] = bm;
      }
      if (c1 >= 0) t->counter[c1] = bm;
      bump(&t->quiet_h[p->side][FROM(bm)][TO(bm)], bonus);
      if (c1 >= 0) bump(&t->cont_h[0][c1][pt], bonus);
      if (c2 >= 0) bump(&t->cont_h[1][c2][pt], bonus);
      for (int i = 0; i < nq; i++) {
        int x = code_of(p, FROM(quiets[i])) * 64 + TO(quiets[i]);
        bump(&t->quiet_h[p->side][FROM(quiets[i])][TO(quiets[i])], -bonus);
        if (c1 >= 0) bump(&t->cont_h[0][c1][x], -bonus);
        if (c2 >= 0) bump(&t->cont_h[1][c2][x], -bonus);
      }
    } else {
      bump(&t->capture_h[pt / 64][TO(bm)][type_at(p, TO(bm))], bonus);
    }
    for (int i = 0; i < nc; i++)
      bump(&t->capture_h[code_of(p, FROM(caps[i]))][TO(caps[i])][type_at(p, TO(caps[i]))], -bonus);
  }
  int bound = best >= beta ? LOWER : bm ? EXACT : UPPER;
  if (!excluded && !(root && t->n_skip)) {
    if (!check && !(bm && p->b[TO(bm)]) && best < MATE_BOUND && best > -MATE_BOUND &&
        !(bound == LOWER && best <= ss->eval) && !(bound == UPPER && best >= ss->eval)) {
      int16_t *c = &t->corr[p->side][corr_key(p) & 16383];
      int w = depth > 15 ? 16 : depth + 1, d = (best - ss->eval) * 64;
      if (d > 64 * 200) d = 64 * 200;
      if (d < -64 * 200) d = -64 * 200;
      *c = (int16_t)((*c * (256 - w) + d * w) / 256);
    }
    tt_store(p->hash, bm, to_tt(best, ply), raw, depth, bound);
  }
  return best;
}

/* ---------------------------------------------------------------- UCI */

static Pos game_pos;
static uint64_t game_hist[GAME_MAX];
static int game_len = 0;

static void sq_name(int sq, char *out) {
  out[0] = (char)('a' + C(sq));
  out[1] = (char)('8' - R(sq));
  out[2] = 0;
}

/* A pawn reaching its promotion row gets the letter UCI asks for, the one
 * Fairy-Stockfish writes: q (firzan) in shatranj and chaturanga, m (met)
 * in makruk. */
static void move_str(const Pos *p, Move m, char *out) {
  sq_name(FROM(m), out);
  sq_name(TO(m), out + 2);
  int x = p->b[FROM(m)];
  if ((x == PAWN && R(TO(m)) == promotion_row(0)) || (x == -PAWN && R(TO(m)) == promotion_row(1))) {
    out[4] = variant == MAKRUK ? 'm' : 'q';
    out[5] = 0;
  }
}

static Move parse_move(const Pos *p, const char *t) {
  if (strlen(t) < 4 || t[0] < 'a' || t[0] > 'h' || t[1] < '1' || t[1] > '8' || t[2] < 'a' || t[2] > 'h' ||
      t[3] < '1' || t[3] > '8')
    return 0;
  Move x = MK((t[0] - 'a') + ('8' - t[1]) * 8, (t[2] - 'a') + ('8' - t[3]) * 8);
  Move m[MAX_MOVES];
  int n = legal_moves(p, m);
  for (int i = 0; i < n; i++)
    if (m[i] == x) return x;
  return 0;
}

static void score_text(int v, char *o, size_t n) {
  if (v > MATE_BOUND) snprintf(o, n, "mate %d", (MATE - v + 1) / 2);
  else if (v < -MATE_BOUND) snprintf(o, n, "mate -%d", (MATE + v + 1) / 2);
  else snprintf(o, n, "cp %d", v);
}

static int64_t all_nodes(void) {
  int64_t n = 0;
  for (int i = 0; i < n_threads; i++) n += threads[i]->nodes;
  return n;
}

static void print_info(Thread *t, int depth, int k, int score, const Move *line, int len, const char *bound) {
  char text[1024];
  int o = 0;
  Pos p = t->root, q;
  text[0] = 0;
  for (int i = 0; i < len && o < 1000; i++) {
    char s[8];
    if (!pseudo_legal(&p, line[i]) || !make(&p, line[i], &q)) break;
    move_str(&p, line[i], s);
    o += snprintf(text + o, sizeof text - (size_t)o, " %s", s);
    p = q;
    if (bare_state(&p)) break;
  }
  int64_t ms = now_ms() - start_ms, n = all_nodes();
  char sc[32];
  score_text(score, sc, sizeof sc);
  int full = 0;
  for (int i = 0; i < 1000 && (uint64_t)i <= tt_mask; i++) full += tt[i].data && (int)(tt[i].data >> 58) == tt_age;
  say("info depth %d seldepth %d multipv %d score %s%s nodes %lld nps %lld hashfull %d time %lld pv%s", depth, t->sel,
      k, sc, bound, (long long)n, (long long)(ms > 0 ? n * 1000 / ms : n), full, (long long)ms, text);
}

typedef struct {
  Move move;
  int score;
} RootLine;

static void iterate(Thread *t, int lines, int depth_cap, RootLine *out, int *got) {
  int main_t = t->id == 0, stable = 0, last_score = 0;
  *got = 0;
  for (int depth = 1; depth <= depth_cap; depth++) {
    /* Helper threads skip some depths, so they are not all alike. */
    if (!main_t && depth > 1 && ((depth + t->id) / (1 + t->id % 3)) % 2 == 0 && depth < depth_cap) continue;
    t->n_skip = 0;
    int k;
    RootLine now[8];
    for (k = 0; k < lines; k++) {
      t->sel = 0;
      int prev = k < *got ? out[k].score : 0, d = 14;
      int lo = -INF, hi = INF, v, fail = 0;
      if (depth >= 5 && k < *got && prev > -MATE_BOUND && prev < MATE_BOUND) {
        d += prev * prev / 20000;
        lo = prev - d < -INF ? -INF : prev - d;
        hi = prev + d > INF ? INF : prev + d;
      }
      for (;;) {
        t->hist_len = t->root_len;
        t->root_ok = 0;
        int sd = depth - (fail > 3 ? 3 : fail);
        v = search(t, &t->root, sd < 1 ? 1 : sd, lo, hi, 0, 0);
        if (stop_flag) break;
        if (v <= lo && lo > -INF) {
          hi = (lo + hi) / 2;
          lo = v - d < -INF ? -INF : v - d;
          fail = 0;
        } else if (v >= hi && hi < INF) {
          hi = v + d > INF ? INF : v + d;
          fail++;
          if (t->pv_len[0] > 0 && k == 0) t->best = t->pv[0][0];
        } else {
          break;
        }
        d += d / 2;
        if (d > 600) lo = -INF, hi = INF;
      }
      if (stop_flag) {
        /* Cut off inside this depth: a move that has beaten the window
         * here is a proven improvement; anything less is not. */
        if (k == 0 && t->root_ok && t->pv_len[0] > 0) t->best = t->pv[0][0];
        break;
      }
      if (t->pv_len[0] == 0) break;
      now[k].move = t->pv[0][0];
      now[k].score = v;
      t->skip[t->n_skip++] = t->pv[0][0];
      if (main_t && k < multipv && !soft_nodes) print_info(t, depth, k + 1, v, t->pv[0], t->pv_len[0], "");
      if (k == 0) {
        stable = t->pv[0][0] == t->best ? stable + 1 : 0;
        t->best = t->pv[0][0];
        t->score = v;
        t->depth = depth;
      }
    }
    if (stop_flag) break;
    memcpy(out, now, sizeof(RootLine) * (size_t)k);
    *got = k;
    if (!main_t) continue;
    if (infinite_go) continue;
    if (soft_nodes && t->nodes >= soft_nodes) break;
    if (t->score > MATE_BOUND && depth > (MATE - t->score) + 2) break;
    if (t->score < -MATE_BOUND && depth > (MATE + t->score) + 4) break;
    if (hard_ms < NO_LIMIT) {
      /* Less time for a move that is clearly best and has been for a
       * while, more when the score falls or the move changes. */
      int64_t used = now_ms() - start_ms;
      double f = 1.0;
      if (soft_ms < hard_ms) {
        double share = (double)root_effort[t->best & 4095] / (double)(t->nodes + 1);
        f = (1.75 - share) * (stable > 6 ? 0.72 : stable > 2 ? 0.9 : 1.2);
        if (depth > 5 && t->score < last_score - 25) f *= 1.35;
        if (f > 2.2) f = 2.2;
      }
      last_score = t->score;
      if ((double)used > (double)soft_ms * f * 0.65) break;
    }
  }
}

static void *helper_main(void *arg) {
  Thread *t = arg;
  RootLine l[8];
  int got;
  iterate(t, 1, MAX_PLY - 10, l, &got);
  return NULL;
}

static void clear_thread(Thread *t) {
  int id = t->id;
  memset(t, 0, sizeof *t);
  t->id = id;
}

static void set_threads(int n) {
  if (n < 1) n = 1;
  if (n > MAX_THREADS) n = MAX_THREADS;
  while (n_threads > n) {
    free(threads[--n_threads]);
    threads[n_threads] = NULL;
  }
  if (!threads[0]) threads[0] = calloc(1, sizeof(Thread));
  if (!threads[0]) exit(1);
  while (n_threads < n) {
    Thread *t = calloc(1, sizeof(Thread));
    if (!t) break;
    t->id = n_threads;
    threads[n_threads++] = t;
  }
}

static void prepare(Thread *t) {
  t->root = game_pos;
  t->nodes = 0;
  t->sel = t->n_skip = t->depth = 0;
  t->best = 0;
  t->score = 0;
  memcpy(t->hist, game_hist, sizeof(uint64_t) * (size_t)game_len);
  t->hist_len = t->root_len = game_len;
  memset(t->st, 0, sizeof t->st);
  for (int i = 0; i < MAX_PLY + 8; i++) {
    t->st[i].piece_to = -1;
    t->st[i].eval = -NONE;
  }
  t->st[3].move = 1; /* a null move may follow the root's parent */
}

static void *search_main(void *arg) {
  (void)arg;
  Thread *t = threads[0];
  Move m[MAX_MOVES];
  int n = legal_moves(&game_pos, m);
  if (n == 0) {
    say("info depth 0 score %s", variant == MAKRUK && !in_check(&game_pos) ? "cp 0" : "mate 0");
    hold_answer();
    say("bestmove (none)");
    return NULL;
  }
  tt_age = (tt_age + 1) & 63;
  memset(root_effort, 0, sizeof root_effort);
  for (int i = 0; i < n_threads; i++) prepare(threads[i]);
  t->best = m[0];
  /* Weak levels: a shallow search, and a noisy pick among its lines. */
  int want = skill < 20 && multipv < 4 ? 4 : multipv;
  int lines = want < n ? want : n;
  int cap = skill >= 20 ? MAX_PLY - 10 : 1 + skill / 3;
  if (max_depth < cap) cap = max_depth;
  pthread_t helper[MAX_THREADS];
  int running = 0;
  for (int i = 1; i < n_threads && skill >= 20 && !max_nodes; i++) {
    if (big_thread(&helper[running], helper_main, threads[i])) break;
    running++;
  }
  RootLine l[8];
  int got = 0;
  iterate(t, lines, cap, l, &got);
  hold_answer();
  stop_flag = 1;
  for (int i = 0; i < running; i++) pthread_join(helper[i], NULL);
  Move best = t->best;
  if (skill < 20 && got > 0) {
    int noise = (20 - skill) * 12, pick_v = -NONE * 2;
    for (int k = 0; k < got; k++) {
      int v = l[k].score;
      if (v > -MATE_BOUND && v < MATE_BOUND) v += (int)(rng64() % (uint64_t)(2 * noise + 1)) - noise;
      if (v > pick_v) {
        pick_v = v;
        best = l[k].move;
      }
    }
  }
  char s[8], s2[8];
  move_str(&game_pos, best, s);
  Pos q;
  if (best == t->pv[0][0] && t->pv_len[0] > 1 && make(&game_pos, best, &q) && pseudo_legal(&q, t->pv[0][1])) {
    move_str(&q, t->pv[0][1], s2);
    say("bestmove %s ponder %s", s, s2);
  } else {
    say("bestmove %s", s);
  }
  return NULL;
}

/* Fairy-Stockfish letters; F/A/E and the makruk names are read too. */
static int piece_of(char ch) {
  switch (ch >= 'a' ? ch - 32 : ch) {
  case 'P': return PAWN;
  case 'N': return KNIGHT;
  case 'B': case 'A': case 'E': return variant == MAKRUK ? KHON : ALFIL;
  case 'R': return ROOK;
  case 'Q': case 'F': case 'M': return FERZ;
  case 'K': return KING;
  case 'S': return KHON;
  }
  return 0;
}

/* 0 when [fen] is not a position this game can be in. */
static int load_fen(Pos *p, const char *fen) {
  memset(p, 0, sizeof *p);
  int r = 0, c = 0;
  const char *x = fen;
  for (; *x && *x != ' '; x++) {
    if (*x == '/') {
      if (c != 8) return 0;
      r++;
      c = 0;
    } else if (*x >= '1' && *x <= '8') {
      c += *x - '0';
    } else if (*x == '~' || *x == '+') {
      continue; /* a promoted piece */
    } else {
      int t = piece_of(*x);
      if (!t || r > 7 || c > 7) return 0;
      put(p, r * 8 + c, t, *x >= 'a');
      c++;
    }
    if (c > 8 || r > 7) return 0;
  }
  if (r != 7 || c != 8) return 0;
  for (int s = 0; s < 2; s++)
    if (COUNT(p->pc[KING] & p->col[s]) != 1) return 0;
  while (*x == ' ') x++;
  p->side = *x == 'b';
  if (p->side) p->hash ^= zob_side;
  /* castling and en passant fields, then the quiet plies */
  for (int field = 0; *x;) {
    while (*x && *x != ' ') x++;
    while (*x == ' ') x++;
    if (++field == 3 && *x >= '0' && *x <= '9') {
      int q = atoi(x);
      p->quiet = (int16_t)(q > 1000 ? 1000 : q);
      break;
    }
  }
  /* The side that has just moved may not be in check. */
  int k = king_sq(p, 1 - p->side);
  return !attacked(p, k, p->side);
}

static void history_start(void) {
  game_len = 0;
  game_hist[game_len++] = game_pos.hash;
}
static void history_add(void) {
  if (game_len == GAME_MAX) {
    memmove(game_hist, game_hist + 512, sizeof(uint64_t) * (GAME_MAX - 512));
    game_len -= 512;
  }
  game_hist[game_len++] = game_pos.hash;
}

/* A GUI that sends only the position each time leaves the engine blind to
 * repetitions. When the new position follows from the last one by one or
 * two moves, the game goes on and its history is kept. */
static int follows(const Pos *to) {
  Move a[MAX_MOVES], b[MAX_MOVES];
  Pos p, q;
  int n = legal_moves(&game_pos, a);
  for (int i = 0; i < n; i++) {
    make(&game_pos, a[i], &p);
    if (p.hash == to->hash && p.quiet == to->quiet) {
      game_pos = p;
      history_add();
      return 1;
    }
  }
  if (to->side != game_pos.side) return 0;
  for (int i = 0; i < n; i++) {
    make(&game_pos, a[i], &p);
    int k = legal_moves(&p, b);
    for (int j = 0; j < k; j++) {
      make(&p, b[j], &q);
      if (q.hash == to->hash && q.quiet == to->quiet) {
        game_pos = p;
        history_add();
        game_pos = q;
        history_add();
        return 1;
      }
    }
  }
  return 0;
}

static void cmd_position(char *line) {
  char *mv = strstr(line, " moves");
  if (mv) *mv = 0;
  char *f = strstr(line, " fen ");
  Pos p;
  if (f) {
    if (!load_fen(&p, f + 5)) {
      say("info string bad position");
      return;
    }
    int same = p.hash == game_pos.hash && p.quiet == game_pos.quiet;
    if (mv || (!same && !follows(&p))) {
      game_pos = p;
      history_start();
    }
  } else {
    set_start(&game_pos);
    history_start();
  }
  if (!mv) return;
  char *save = NULL;
  for (char *t = next_token(mv + 6, &save); t; t = next_token(NULL, &save)) {
    Move m = parse_move(&game_pos, t);
    if (!m) {
      say("info string illegal move %s", t);
      break;
    }
    Pos q;
    make(&game_pos, m, &q);
    game_pos = q;
    history_add();
  }
}

/* -2 going on, -1 drawn, 0 / 1 the winner (for match scripts). */
static int result(void) {
  Move m[MAX_MOVES];
  const Pos *p = &game_pos;
  if (!legal_moves(p, m)) return variant == MAKRUK && !in_check(p) ? -1 : 1 - p->side;
  int b = bare_state(p);
  if (b) return b == 2 ? -1 : 1 - p->side;
  if (drawn_by_rule(p)) return -1;
  int seen = 0;
  for (int i = 0; i < game_len; i++) seen += game_hist[i] == p->hash;
  return seen >= 3 ? -1 : -2;
}

static int64_t perft(const Pos *p, int depth) {
  if (depth == 0) return 1;
  if (bare_state(p)) return 0;
  Move m[MAX_MOVES];
  int n = legal_moves(p, m);
  if (depth == 1) return n;
  int64_t s = 0;
  for (int i = 0; i < n; i++) {
    Pos q;
    make(p, m[i], &q);
    s += perft(&q, depth - 1);
  }
  return s;
}

static void show(const Pos *p) {
  static const char *w = " PNBRQKS";
  char out[256];
  int o = 0;
  for (int r = 0; r < 8; r++) {
    for (int c = 0; c < 8; c++) {
      int x = p->b[r * 8 + c];
      char ch = x ? w[abs(x)] : '.';
      if (variant == MAKRUK && abs(x) == FERZ) ch = 'M';
      if (x < 0) ch = (char)(ch + 32);
      out[o++] = ch;
      out[o++] = c == 7 ? '\n' : ' ';
    }
  }
  out[o] = 0;
  say("%s%s to move, %s, quiet %d, check %d", out, p->side ? "black" : "white", variant_names[variant], p->quiet,
      in_check(p));
}

static void new_game(void) {
  tt_clear();
  for (int i = 0; i < n_threads; i++) clear_thread(threads[i]);
}

/* A fixed search of a few positions of the three games. */
static void bench(int depth) {
  static const struct {
    int variant;
    const char *fen;
  } set[] = {
      {SHATRANJ, "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w - - 0 1"},
      {SHATRANJ, "r1b1kb1r/1p1q2pp/p1n1pn2/2pp1p2/3P1P2/2P1PN2/PP1NQ1PP/R1B1KB1R w - - 0 9"},
      {SHATRANJ, "4k3/2r5/8/3n4/8/2N5/4R3/4K3 w - - 0 40"},
      {MAKRUK, "rnsmksnr/8/pppppppp/8/8/PPPPPPPP/8/RNSKMSNR w - - 0 1"},
      {MAKRUK, "r1s1k2r/3mn3/p1psp1pp/1p1p1p2/3P1P2/PPP1PSPP/2NM4/R1SK3R w - - 0 14"},
      {CHATURANGA, "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w - - 0 1"},
  };
  int v0 = variant, s0 = skill, m0 = multipv;
  skill = 20;
  multipv = 1;
  int64_t total = 0, t0 = now_ms();
  for (size_t i = 0; i < sizeof set / sizeof *set; i++) {
    variant = set[i].variant;
    new_game();
    load_fen(&game_pos, set[i].fen);
    history_start();
    char go[32];
    snprintf(go, sizeof go, " depth %d", depth);
    parse_go(go, game_pos.side == 0);
    start_search();
    wait_search();
    total += all_nodes();
  }
  int64_t ms = now_ms() - t0;
  variant = v0;
  skill = s0;
  multipv = m0;
  new_game();
  set_start(&game_pos);
  history_start();
  say("===========================");
  say("Total time (ms) : %lld", (long long)ms);
  say("Nodes searched  : %lld", (long long)total);
  say("Nodes/second    : %lld", (long long)(ms > 0 ? total * 1000 / ms : total));
}

#ifdef BC_DATAGEN
#include "datagen_shatranj.h"
#endif

int main(int argc, char **argv) {
  init_tables();
  net_init();
  tt_alloc(32);
  set_threads(1);
  set_start(&game_pos);
  history_start();
#ifdef BC_DATAGEN
  if (argc > 1 && !strcmp(argv[1], "datagen")) return datagen(argc - 2, argv + 2);
#endif
  if (argc > 1 && !strcmp(argv[1], "bench")) {
    bench(argc > 2 ? atoi(argv[2]) : 14);
    return 0;
  }
  static char line[65536];
  while (fgets(line, sizeof line, stdin)) {
    squeeze(line);
    char cmd[32] = {0};
    sscanf(line, "%31s", cmd);
    if (!strcmp(cmd, "uci")) {
      say("id name " NAME);
      say("id author Bayram Kotan");
      say("option name UCI_Variant type combo default shatranj var shatranj var makruk var chaturanga");
      say("option name Threads type spin default 1 min 1 max %d", MAX_THREADS);
      say("option name Hash type spin default 32 min 1 max 4096");
      say("option name Clear Hash type button");
      say("option name Ponder type check default false");
      say("option name MultiPV type spin default 1 min 1 max 8");
      say("option name Skill Level type spin default 20 min -20 max 20");
      say("uciok");
    } else if (!strcmp(cmd, "isready")) {
      say("readyok");
    } else if (!strcmp(cmd, "ucinewgame")) {
      stop_search();
      new_game();
      set_start(&game_pos);
      history_start();
    } else if (!strcmp(cmd, "setoption")) {
      char name[64], value[64];
      if (!parse_setoption(line, name, sizeof name, value, sizeof value)) continue;
      stop_search();
      if (ieq(name, "UCI_Variant")) {
        for (int v = 0; v < 3; v++)
          if (ieq(value, variant_names[v]) && v != variant) {
            variant = v;
            new_game();
          }
        set_start(&game_pos);
        history_start();
      } else if (ieq(name, "MultiPV")) {
        multipv = atoi(value) < 1 ? 1 : atoi(value) > 8 ? 8 : atoi(value);
      } else if (ieq(name, "Skill Level")) {
        skill = atoi(value) < 0 ? 0 : atoi(value) > 20 ? 20 : atoi(value);
      } else if (ieq(name, "Hash")) {
        if (atoi(value) > 0) tt_alloc(atoi(value));
      } else if (ieq(name, "Threads")) {
        if (atoi(value) > 0) set_threads(atoi(value));
      } else if (ieq(name, "Clear Hash")) {
        new_game();
      }
    } else if (!strcmp(cmd, "position")) {
      stop_search();
      cmd_position(line);
    } else if (!strcmp(cmd, "go")) {
      stop_search();
      parse_go(line + 2, game_pos.side == 0);
      start_search();
    } else if (!strcmp(cmd, "stop")) {
      stop_search();
    } else if (!strcmp(cmd, "ponderhit")) {
      ponder_hit();
    } else if (!strcmp(cmd, "quit")) {
      break;
    } else if (!strcmp(cmd, "d")) {
      show(&game_pos);
    } else if (!strcmp(cmd, "eval")) {
      say("eval %d (from the side to move)", evaluate(&game_pos));
    } else if (!strcmp(cmd, "result")) {
      say("result %d", result());
    } else if (!strcmp(cmd, "side")) {
      say("side %d", game_pos.side);
    } else if (!strcmp(cmd, "moves")) {
      Move m[MAX_MOVES];
      int n = bare_state(&game_pos) ? 0 : legal_moves(&game_pos, m);
      char buf[2048];
      int o = 0;
      for (int i = 0; i < n; i++) {
        char s[8];
        move_str(&game_pos, m[i], s);
        o += snprintf(buf + o, sizeof buf - (size_t)o, " %s", s);
      }
      buf[o] = 0;
      say("moves%s", buf);
    } else if (!strcmp(cmd, "bench")) {
      stop_search();
      int d = atoi(line + 5);
      bench(d > 0 ? d : 14);
    } else if (!strcmp(cmd, "perft")) {
      stop_search();
      int d = atoi(line + 5);
      int64_t t0 = now_ms();
      long long count = perft(&game_pos, d < 0 ? 0 : d);
      say("perft %d %lld (%lld ms)", d, count, (long long)(now_ms() - t0));
    }
  }
  stop_search();
  return 0;
}
