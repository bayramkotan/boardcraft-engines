/*
 * BoardCraft Mancala: an engine for the two-row mancala games BoardCraft
 * plays: Turkish mangala (Turkish Intelligence and Mind Games Federation
 * rules), Kalah (6 pits, 4 stones) and Oware / Awale (Abapa). The rules
 * are the same as BoardCraft's own (lib/core/games/mangala.dart).
 *
 * Search: iterative deepening principal variation search with aspiration
 * windows, a transposition table, enhanced transposition cutoffs and extra
 * turns read as the same side moving again. Every score knows whether it
 * is proven (read to the end of the game), so the search stops when the
 * position is solved. Mangala and kalah positions with few stones left in
 * the pits are looked up in tables of their exact values, worked out in the
 * background when the engine starts. Evaluation: a small neural network
 * per game (net.h), trained on the engine's own games.
 *
 * Protocol (UCI style):
 *   uci / isready / ucinewgame / quit / stop / ponderhit
 *   setoption name UCI_Variant value mangala|kalah|oware
 *   setoption name MultiPV value 1..6
 *   setoption name Skill Level value 0..20
 *   setoption name Hash value <MB>
 *   setoption name Threads value <n>
 *   position startpos [moves 3 6 ...]
 *   position fen <14 counts, comma separated> <w|b> [plies without capture]
 *                [moves ...]
 *     places 0-5 first player's pits (from his left), 6 his store,
 *     7-12 second player's pits (from his left), 13 his store
 *   go movetime <ms> | depth <n> | nodes <n> | infinite | wtime .. btime ..
 *   perft <n>, d (board), moves (legal moves), result, eval, bench
 * A move is the pit number 1-6 counted from the mover's left. Scores are
 * the margin at the end in centi-stones, from the side to move; "info
 * string solved" follows when it is proven.
 *
 * Copyright (C) 2026 Bayram Kotan. GPL-3.0-or-later.
 */
#include "common.h"

#include "net.h"

#define NAME "BoardCraft Mancala 2.1"
enum { TURKISH, KALAH, OWARE };
static const char *variant_names[] = {"mangala", "kalah", "oware"};
static int variant = TURKISH;

#define PITS 6
#define INF 30000
/* Oware: more than half of the stones ends the game at once. */
#define WIN 20000
#define MAX_PLY 200
#define OWARE_LIMIT 200

typedef struct {
  int8_t b[14];
  int8_t side;
  int16_t quiet; /* oware: plies since the last capture */
} Pos;

static inline int store_of(int side) { return side == 0 ? 6 : 13; }
static inline int first_pit(int side) { return side == 0 ? 0 : 7; }
static inline int is_pit_of(int i, int side) {
  return side == 0 ? (i >= 0 && i <= 5) : (i >= 7 && i <= 12);
}
static inline int row_sum(const int8_t *b, int side) {
  const int8_t *r = b + first_pit(side);
  return r[0] + r[1] + r[2] + r[3] + r[4] + r[5];
}
static inline int margin(const Pos *p) { return p->b[store_of(p->side)] - p->b[store_of(1 - p->side)]; }

/* Sows pit [pit] of the side to move into [out] (captures and the end
 * sweep included). Returns 1 when the same side moves again; *took gets
 * the stones taken. */
static int sow(const Pos *p, int pit, Pos *out, int *took) {
  *out = *p;
  int8_t *b = out->b;
  int side = p->side, skip = store_of(1 - side), own = store_of(side);
  int n = b[pit], left = n, i = pit, last = pit;
  b[pit] = 0;
  if (variant == TURKISH && n > 1) {
    b[pit]++;
    left--;
  }
  if (variant == OWARE) {
    while (left > 0) {
      if (++i == 14) i = 0;
      if (i == 6 || i == 13 || i == pit) continue;
      b[i]++;
      left--;
      last = i;
    }
  } else {
    while (left > 0) {
      if (++i == 14) i = 0;
      if (i == skip) continue;
      b[i]++;
      left--;
      last = i;
    }
  }
  int t = 0;
  if (variant == OWARE) {
    if (is_pit_of(last, 1 - side)) {
      int sum = 0, j = last;
      while (is_pit_of(j, 1 - side) && (b[j] == 2 || b[j] == 3)) sum += b[j--];
      if (sum > 0 && sum < row_sum(b, 1 - side)) {
        for (int k = last; k > j; k--) b[k] = 0;
        b[own] += sum;
        t = sum;
      }
    }
    *took = t;
    out->side = 1 - side;
    out->quiet = t > 0 ? 0 : p->quiet + 1;
    return 0;
  }
  if (last != own) {
    if (variant == TURKISH && is_pit_of(last, 1 - side) && b[last] % 2 == 0) {
      t = b[last];
      b[own] += t;
      b[last] = 0;
    } else if (is_pit_of(last, side) && b[last] == 1 && b[12 - last] > 0) {
      t = b[12 - last] + 1;
      b[own] += t;
      b[12 - last] = 0;
      b[last] = 0;
    }
  }
  *took = t;
  int a = row_sum(b, 0), c = row_sum(b, 1);
  int end = a == 0 || c == 0;
  if (end) {
    /* Mangala: whoever ran out takes the stones on the other side.
     * Kalah: each player keeps the stones on his own side. */
    int to0 = variant == KALAH ? a : c;
    b[6] += to0;
    b[13] += a + c - to0;
    memset(b, 0, 6);
    memset(b + 7, 0, 6);
  }
  int again = last == own && !end;
  out->side = again ? side : 1 - side;
  out->quiet = 0;
  return again;
}

/* Legal moves (pit indices) of [p]; the count. */
static int gen_moves(const Pos *p, int *moves) {
  int f = first_pit(p->side), n = 0;
  int starving = variant == OWARE && row_sum(p->b, 1 - p->side) == 0;
  for (int i = f; i < f + PITS; i++) {
    if (p->b[i] == 0) continue;
    if (starving) {
      Pos q;
      int t;
      sow(p, i, &q, &t);
      if (row_sum(q.b, 1 - p->side) == 0) continue;
    }
    moves[n++] = i;
  }
  return n;
}

/* The game is over (see mangala.dart: MangalaState.over). */
static int game_over(const Pos *p) {
  if (variant != OWARE) return row_sum(p->b, 0) == 0 || row_sum(p->b, 1) == 0;
  if (p->b[6] > 24 || p->b[13] > 24) return 1;
  if (p->quiet >= OWARE_LIMIT) return 1;
  int m[6];
  return gen_moves(p, m) == 0;
}

/* The final margin of a finished game for the side to move. */
static int final_margin(const Pos *p) {
  int a = p->b[6], c = p->b[13];
  if (variant == OWARE && a <= 24 && c <= 24) {
    a += row_sum(p->b, 0);
    c += row_sum(p->b, 1);
  }
  return p->side == 0 ? a - c : c - a;
}

/* ------------------------------------------- tables of solved endings */

/* The exact margin the side to move still makes out of the stones in the
 * pits, for every way to have 1..DB_MAX stones there (his pits first). In
 * mangala and kalah a stone never comes back to a pit without passing a
 * store, so positions cannot repeat and the values are well defined. */
#define DB_MAX 14
#define DB_UNKNOWN 127
static uint32_t binom[DB_MAX + 14][14];
static int8_t *db[2][DB_MAX + 1];
static volatile int db_ready[2] = {0, 0}; /* solved up to this many stones */
static volatile int db_quit = 0;

static void db_init(void) {
  for (int n = 0; n < DB_MAX + 14; n++) {
    binom[n][0] = 1;
    for (int k = 1; k < 14; k++) binom[n][k] = n == 0 ? 0 : binom[n - 1][k - 1] + binom[n - 1][k];
  }
}
static inline uint32_t db_size(int n) { return binom[n + 11][11]; }

/* The rank of twelve counts with [n] stones in all. */
static inline uint32_t db_rank(const int8_t *mine, const int8_t *theirs, int n) {
  uint32_t r = 0;
  int left = n;
  for (int i = 0; i < 11; i++) {
    int c = i < 6 ? mine[i] : theirs[i - 6];
    /* Every way with fewer stones here comes first. */
    int k = 11 - i; /* pits after this one */
    r += binom[left + k][k] - binom[left - c + k][k];
    left -= c;
  }
  return r;
}

/* The work of the background thread uses its own copy of the rules, as
 * the variant played may change meanwhile. */
static int db_sow(int v, const int8_t *in, int pit, int8_t *out, int *gain) {
  int8_t b[13];
  memcpy(b, in, 13); /* 0-5 mine, 6 my store, 7-12 theirs */
  int n = b[pit], i = pit, last = pit;
  b[pit] = 0;
  if (v == TURKISH && n > 1) {
    b[pit] = 1;
    n--;
  }
  while (n > 0) {
    if (++i == 13) i = 0;
    b[i]++;
    n--;
    last = i;
  }
  if (last != 6) {
    if (v == TURKISH && last > 6 && b[last] % 2 == 0) {
      b[6] += b[last];
      b[last] = 0;
    } else if (last < 6 && b[last] == 1 && b[12 - last] > 0) {
      b[6] += b[12 - last] + 1;
      b[12 - last] = b[last] = 0;
    }
  }
  int a = b[0] + b[1] + b[2] + b[3] + b[4] + b[5], c = b[7] + b[8] + b[9] + b[10] + b[11] + b[12];
  *gain = b[6];
  if (a == 0 || c == 0) {
    int me = v == KALAH ? a : c;
    *gain += me - (a + c - me);
    return -1;
  }
  b[6] = 0;
  if (last == 6) {
    memcpy(out, b, 13);
    return 1;
  }
  memcpy(out, b + 7, 6);
  out[6] = 0;
  memcpy(out + 7, b, 6);
  return 0;
}

static int db_solve(int v, const int8_t *b, int n) {
  int8_t *cell = &db[v][n][db_rank(b, b + 7, n)];
  if (*cell != DB_UNKNOWN) return *cell;
  int best = -100;
  for (int i = 0; i < 6; i++) {
    if (!b[i]) continue;
    int8_t q[13];
    int g, x, k = db_sow(v, b, i, q, &g);
    if (k < 0) x = g;
    else {
      int left = 0;
      for (int j = 0; j < 13; j++) left += q[j];
      x = db_solve(v, q, left);
      x = k ? g + x : g - x;
    }
    if (x > best) best = x;
  }
  *cell = (int8_t)best;
  return best;
}

static void db_walk(int v, int8_t *b, int at, int left, int n) {
  if (db_quit) return;
  if (at == 12) {
    b[12] = (int8_t)left;
    int a = b[0] + b[1] + b[2] + b[3] + b[4] + b[5];
    if (a && a < n) db_solve(v, b, n);
    return;
  }
  int next = at == 5 ? 7 : at + 1;
  for (int c = 0; c <= left; c++) {
    b[at] = (int8_t)c;
    db_walk(v, b, next, left - c, n);
  }
  b[at] = 0;
}

static void *db_main(void *arg) {
  (void)arg;
  /* Small tables of both games first, then the big ones. */
  for (int n = 1; n <= DB_MAX; n++)
    for (int v = 0; v < 2; v++) {
      if (db_quit) return NULL;
      int8_t *t = malloc(db_size(n));
      if (!t) return NULL;
      memset(t, DB_UNKNOWN, db_size(n));
      db[v][n] = t;
      int8_t b[13] = {0};
      db_walk(v, b, 0, n, n);
      if (db_quit) return NULL;
      __sync_synchronize();
      db_ready[v] = n;
    }
  return NULL;
}

/* The exact margin still to come, when the table has it. */
static inline int db_probe(const Pos *p, int stones, int *value) {
  if (variant == OWARE || stones > db_ready[variant]) return 0;
  *value = db[variant][stones][db_rank(p->b + first_pit(p->side), p->b + first_pit(1 - p->side), stones)];
  return 1;
}

/* ------------------------------------------------------------ hashing */

static uint64_t zob[14][128], zob_side;

/* Mangala and kalah: the pits only, as the stones still to come do not
 * depend on the stores; oware (won at 25): everything. */
static inline uint64_t hash_of(const Pos *p) {
  uint64_t h = p->side ? zob_side : 0;
  for (int i = 0; i < 6; i++) h ^= zob[i][p->b[i] & 127] ^ zob[7 + i][p->b[7 + i] & 127];
  if (variant == OWARE) h ^= zob[6][p->b[6] & 127] ^ zob[13][p->b[13] & 127];
  return h;
}

typedef struct {
  uint32_t key;
  int16_t score;
  uint8_t depth; /* SOLVED: read to the end */
  uint8_t flag;  /* 1 exact, 2 lower, 3 upper; move << 2 */
} TT;
#define SOLVED 255

static TT *tt = NULL;
static uint64_t tt_mask = 0;

static void tt_alloc(int mb) {
  free(tt);
  tt = table_alloc(mb, sizeof(TT), &tt_mask);
}
static void tt_clear(void) { memset(tt, 0, (tt_mask + 1) * sizeof(TT)); }

/* --------------------------------------------------------- evaluation */

#ifndef BC_NO_NETS
#include "nets/mangala.h"
#include "nets/kalah.h"
#include "nets/oware.h"
static const Net *const nets[3] = {&net_mangala, &net_kalah, &net_oware};
#endif

#define NET_COUNTS 24
static int features(const Pos *p, uint16_t *f) {
  const int8_t *a = p->b + first_pit(p->side), *c = p->b + first_pit(1 - p->side);
  for (int i = 0; i < 6; i++) {
    f[i] = (uint16_t)(i * NET_COUNTS + (a[i] < NET_COUNTS ? a[i] : NET_COUNTS - 1));
    f[6 + i] = (uint16_t)((6 + i) * NET_COUNTS + (c[i] < NET_COUNTS ? c[i] : NET_COUNTS - 1));
  }
  return 12;
}
static inline int bucket_of(int stones) {
  int b = (stones - 1) / 6;
  return b > 7 ? 7 : b < 0 ? 0 : b;
}

/* What is still to come, by hand (before there was a network). */
static int hand_eval(const Pos *p) {
  const int8_t *a = p->b + first_pit(p->side), *c = p->b + first_pit(1 - p->side);
  int v = 0, mine = 0, yours = 0;
  for (int k = 0; k < 6; k++) mine += a[k], yours += c[k];
  if (variant == OWARE) {
    for (int k = 0; k < 6; k++) {
      v += (c[k] == 1 || c[k] == 2) * 25 - (a[k] == 1 || a[k] == 2) * 25;
      v += (a[k] >= 12) * 30 + (a[k] > 0) * 4;
    }
    return v + (mine - yours) * 6;
  }
  int extra = 0;
  for (int k = 0; k < 6; k++) {
    int reach = variant == TURKISH && a[k] > 1 ? a[k] - 1 : a[k];
    extra += reach == 6 - k;
    if (variant == TURKISH) {
      if (a[k] % 2) v -= (a[k] + 1) * 5;
      if (c[k] % 2) v += (c[k] + 1) * 3;
      if (!a[k]) v += c[5 - k] * 6;
    } else {
      if (!a[k]) v += c[5 - k] * 8;
      if (!c[k]) v -= a[5 - k] * 5;
    }
  }
  if (extra) v += 20 + 10 * extra;
  if (variant == KALAH) v += (mine - yours) * 25;
  else if (mine + yours > 16) v += (mine - yours) * 8;
  else v += mine < yours ? (yours - mine) * 12 : -(mine - yours) * 6;
  return v;
}

/* The stones still to come, in centi-stones for the side to move. */
static int evaluate(const Pos *p) {
  int stones = row_sum(p->b, 0) + row_sum(p->b, 1), v;
#ifndef BC_NO_NETS
  if (nets[variant]->inputs) {
    uint16_t f[12];
    v = net_eval(nets[variant], f, features(p, f), bucket_of(stones));
  } else
#endif
    v = hand_eval(p);
  int most = stones * 100;
  return v > most ? most : v < -most ? -most : v;
}

/* ------------------------------------------------------------- search */

/* Everything one searching thread keeps for itself; the hash table and
 * the position at the root are shared. */
typedef struct {
  int id;
  int64_t nodes;
  int history[14];
  int pv[MAX_PLY + 2][MAX_PLY + 2], pv_len[MAX_PLY + 2];
  int root_excluded[6], n_excluded;
  int sel_depth;
  int proven; /* the last score returned was read to the end */
  uint64_t path[MAX_PLY + 8];
} Search;
#define MAX_THREADS 64
static Search main_search, *threads[MAX_THREADS] = {&main_search};
static int n_threads = 1;
/* Outside the search everything uses the first thread's. */
static Search *const S = &main_search;

static int skill = 20, multipv = 1;
static Pos root;
static uint64_t game_hist[1024]; /* oware: the positions before the root */
static int game_len = 0;
static int64_t soft_nodes = 0;

static inline int tick(Search *S) {
  if (stop_flag) return 1;
  S->nodes++;
  if (max_nodes && S->nodes >= max_nodes) stop_flag = 1;
  else if ((S->nodes & 2047) == 0) time_up();
  return stop_flag;
}

/* Scores are margins at the end of the game (stores included), oware wins
 * by reaching 25 WIN less the plies to it. */
static int search(Search *S, const Pos *p, int depth, int alpha, int beta, int ply) {
  S->pv_len[ply] = ply;
  S->proven = 0;
  if (tick(S)) return 0;
  if (ply > S->sel_depth) S->sel_depth = ply;
  int now = margin(p) * 100;
  int s0 = row_sum(p->b, 0), s1 = row_sum(p->b, 1), stones = s0 + s1;
  if (variant == OWARE) {
    if (p->b[6] > 24 || p->b[13] > 24) {
      S->proven = 1;
      return margin(p) > 0 ? WIN - ply : -WIN + ply;
    }
    if (p->quiet >= OWARE_LIMIT) {
      S->proven = 1;
      return final_margin(p) * 100;
    }
  } else {
    if (s0 == 0 || s1 == 0) {
      S->proven = 1;
      return now;
    }
    int x;
    if (ply > 0 && db_probe(p, stones, &x)) {
      S->proven = 1;
      return now + x * 100;
    }
    /* Nobody can make more than every stone left. */
    if (now + stones * 100 <= alpha || now - stones * 100 >= beta) {
      S->proven = 1;
      return now + stones * 100 <= alpha ? now + stones * 100 : now - stones * 100;
    }
  }
  uint64_t h = hash_of(p);
  if (variant == OWARE && ply > 0) {
    /* A cycle: the game ends, each player takes his own side. */
    int seen = 0;
    for (int k = ply - 2; k >= 0; k -= 2) seen += 2 * (S->path[k] == h);
    for (int k = game_len - 1; k >= 0 && k >= game_len - p->quiet && seen < 2; k--) seen += game_hist[k] == h;
    if (seen >= 2) return final_margin(p) * 100;
  }
  S->path[ply] = h;
  if (ply >= MAX_PLY - 1) return now + evaluate(p);
  /* Relative scores in the table where the stores do not matter. */
  int base = variant == OWARE ? 0 : now;
  TT *slot = &tt[h & tt_mask], entry = *slot;
  const TT *e = &entry;
  uint32_t key = (uint32_t)(h >> 32);
  int tt_move = -1, want = depth < 0 ? 0 : depth;
  if (e->key == key && e->flag) {
    tt_move = first_pit(p->side) + (e->flag >> 2);
    if (ply > 0 && (e->depth == SOLVED || e->depth >= want)) {
      int s = e->score + base, f = e->flag & 3;
      if (variant == OWARE && e->score > WIN - 1000) s = e->score - ply;
      if (variant == OWARE && e->score < -WIN + 1000) s = e->score + ply;
      if (f == 1 || (f == 2 && s >= beta) || (f == 3 && s <= alpha)) {
        S->proven = e->depth == SOLVED;
        return s;
      }
    }
  }
  int best = -INF, best_move = -1, a0 = alpha, all_proven = 1, best_proven = 0;
  if (depth <= 0) {
    /* The horizon: captures and extra turns are played out. */
    best = now + evaluate(p);
    all_proven = 0;
    if (best >= beta || depth <= -8) return best;
    if (best > alpha) alpha = best;
  }

  int m[6], n = gen_moves(p, m);
  if (n == 0) { /* oware */
    S->proven = 1;
    return final_margin(p) * 100;
  }
  Pos child[6];
  int score[6], again[6], took[6];
  for (int k = 0; k < n; k++) {
    again[k] = sow(p, m[k], &child[k], &took[k]);
    score[k] = (m[k] == tt_move ? 1 << 28 : 0) + (again[k] ? 1 << 24 : 0) + (took[k] << 18) + S->history[m[k]];
    if (again[k]) score[k] += (m[k] - first_pit(p->side)) << 16; /* the nearest pit first */
  }
  for (int k = 0; k < n; k++) {
    int b = k;
    for (int i = k + 1; i < n; i++)
      if (score[i] > score[b]) b = i;
    if (b != k) {
      int t;
      Pos q = child[k];
      child[k] = child[b];
      child[b] = q;
      t = score[k], score[k] = score[b], score[b] = t;
      t = again[k], again[k] = again[b], again[b] = t;
      t = took[k], took[k] = took[b], took[b] = t;
      t = m[k], m[k] = m[b], m[b] = t;
    }
    if (ply == 0) {
      int skip = 0;
      for (int x = 0; x < S->n_excluded; x++) skip |= S->root_excluded[x] == m[k];
      if (skip) continue;
    }
    if (depth <= 0 && !again[k] && !took[k]) continue;
    const Pos *q = &child[k];
    int nd = depth - (again[k] && depth > 0 && ply < 60 ? 0 : 1), v;
    int first = best_move < 0;
#define DOWN(d, lo, hi) (again[k] ? search(S, q, d, lo, hi, ply + 1) : -search(S, q, d, -(hi), -(lo), ply + 1))
    if (first || depth <= 0) {
      v = DOWN(nd, alpha, beta);
    } else {
      int red = depth >= 3 && !took[k] && !again[k] ? (k >= 3 && depth >= 6 ? 2 : 1) : 0;
      v = DOWN(nd - red, alpha, alpha + 1);
      if (red && v > alpha && !S->proven && !stop_flag) v = DOWN(nd, alpha, alpha + 1);
      if (v > alpha && v < beta && !stop_flag) v = DOWN(nd, alpha, beta);
    }
#undef DOWN
    if (stop_flag) return 0;
    all_proven &= S->proven;
    if (v > best || best_move < 0) {
      if (v > best) {
        best = v;
        best_proven = S->proven;
      }
      best_move = m[k];
      if (v > alpha || ply == 0) {
        S->pv[ply][ply] = m[k];
        for (int x = ply + 1; x < S->pv_len[ply + 1]; x++) S->pv[ply][x] = S->pv[ply + 1][x];
        S->pv_len[ply] = S->pv_len[ply + 1] > ply + 1 ? S->pv_len[ply + 1] : ply + 1;
      }
    }
    if (v > alpha) alpha = v;
    if (alpha >= beta) {
      if (depth > 0) {
        S->history[m[k]] += depth * depth;
        if (S->history[m[k]] > 60000)
          for (int i = 0; i < 14; i++) S->history[i] /= 2;
      }
      break;
    }
  }
  if (ply == 0 && best == -INF) return -INF; /* every move reported */
  /* Proven: a cut by a proven move, or every move proven. */
  S->proven = best >= beta ? best_proven : all_proven;
  if (depth <= 0 && best_move < 0) best_move = first_pit(p->side);
  if (!(ply == 0 && S->n_excluded) && (depth > 0 || S->proven)) {
    int s = best - base;
    if (variant == OWARE && best > WIN - 1000) s = best + ply;
    if (variant == OWARE && best < -WIN + 1000) s = best - ply;
    if (e->key == key || e->depth != SOLVED || S->proven || (S->nodes & 3) == 0) {
      entry.key = key;
      entry.score = (int16_t)s;
      entry.depth = S->proven ? SOLVED : (uint8_t)want;
      entry.flag = (uint8_t)((best >= beta ? 2 : best <= a0 ? 3 : 1) | (best_move - first_pit(p->side)) << 2);
      *slot = entry; /* eight bytes at once */
    }
  }
  return best;
}

static const char *move_name(const Pos *p, int pit, char *s) {
  s[0] = (char)('1' + pit - first_pit(p->side));
  s[1] = 0;
  return s;
}

static int parse_move(const Pos *p, const char *t) {
  int k = atoi(t);
  if (k < 1 || k > 6) return -1;
  int pit = first_pit(p->side) + k - 1;
  int m[6], n = game_over(p) ? 0 : gen_moves(p, m);
  for (int i = 0; i < n; i++)
    if (m[i] == pit) return pit;
  return -1;
}

static void print_info(Search *S, int depth, int k, int score, int solved, const int *line, int len) {
  char text[1024], s[4];
  int o = 0, t;
  Pos q = root, r;
  text[0] = 0;
  for (int i = 0; i < len && o < 1000; i++) {
    if (parse_move(&q, move_name(&q, line[i], s)) < 0) break;
    o += snprintf(text + o, sizeof text - (size_t)o, " %s", s);
    sow(&q, line[i], &r, &t);
    q = r;
  }
  /* Lines cut short by the tables go on with their moves. */
  for (int i = len; i < 30 && o < 1000 && !game_over(&q); i++) {
    int stones = row_sum(q.b, 0) + row_sum(q.b, 1), x, best = -1000, mv = -1;
    if (db_probe(&q, stones, &x)) {
      int m[6], n = gen_moves(&q, m);
      for (int j = 0; j < n; j++) {
        int again = sow(&q, m[j], &r, &t), y = 0, left = row_sum(r.b, 0) + row_sum(r.b, 1);
        int d = r.b[store_of(q.side)] - r.b[store_of(1 - q.side)];
        if (left && !game_over(&r)) db_probe(&r, left, &y);
        y = again ? d + y : d - y;
        if (y > best) best = y, mv = m[j];
      }
    } else {
      uint64_t h = hash_of(&q);
      const TT *e = &tt[h & tt_mask];
      if (e->key == (uint32_t)(h >> 32) && e->flag) mv = first_pit(q.side) + (e->flag >> 2);
    }
    if (mv < 0 || parse_move(&q, move_name(&q, mv, s)) < 0) break;
    o += snprintf(text + o, sizeof text - (size_t)o, " %s", s);
    sow(&q, mv, &r, &t);
    q = r;
  }
  int64_t ms = now_ms() - start_ms, all = 0;
  for (int i = 0; i < n_threads; i++) all += threads[i]->nodes;
  char sc[32];
  if (score > WIN - 1000) snprintf(sc, sizeof sc, "mate %d", (WIN - score + 1) / 2);
  else if (score < -WIN + 1000) snprintf(sc, sizeof sc, "mate -%d", (WIN + score + 1) / 2);
  else snprintf(sc, sizeof sc, "cp %d", score);
  say("info depth %d seldepth %d multipv %d score %s nodes %lld nps %lld time %lld pv%s", depth, S->sel_depth, k, sc,
      (long long)all, (long long)(ms > 0 ? all * 1000 / ms : all), (long long)ms, text);
  if (solved && k == 1) say("info string solved: %s by best play", score > 0 ? "won" : score < 0 ? "lost" : "drawn");
}

typedef struct {
  int move, score, solved;
} Line;

/* Iterative deepening; the lines found (best first) and their number. */
static int iterate(Search *S, Line *out, int lines, int cap, int quiet) {
  int got = 0;
  /* Helper threads start a step apart, so they are not all alike. */
  for (int depth = 1 + (S->id & 1); depth <= cap; depth++) {
    S->n_excluded = 0;
    Line now[6];
    int k, solved = 1;
    for (k = 0; k < lines; k++) {
      S->sel_depth = 0;
      int prev = k < got ? out[k].score : 0, d = 60, lo = -INF, hi = INF, v;
      if (depth >= 4 && k < got && abs(prev) < WIN - 1000) lo = prev - d, hi = prev + d;
      for (;;) {
        v = search(S, &root, depth, lo, hi, 0);
        if (stop_flag) break;
        d *= 3;
        if (v <= lo && lo > -INF) lo = d > 2000 ? -INF : v - d;
        else if (v >= hi && hi < INF) hi = d > 2000 ? INF : v + d;
        else break;
      }
      if (stop_flag || v == -INF) break;
      now[k] = (Line){S->pv[0][0], v, S->proven};
      solved &= S->proven;
      S->root_excluded[S->n_excluded++] = S->pv[0][0];
      if (!quiet && k < multipv) print_info(S, depth, k + 1, v, S->proven, S->pv[0], S->pv_len[0]);
    }
    if (stop_flag) break;
    memcpy(out, now, sizeof(Line) * (size_t)k);
    got = k;
    if (solved || (S->n_excluded == 1 && lines == 1 && S->proven)) break;
    if (soft_nodes && S->nodes >= soft_nodes) break;
    if (!infinite_go && now_ms() - start_ms > soft_ms * 55 / 100) break;
  }
  return got;
}

/* Helper threads search the same position with tables of their own and
 * leave what they find in the shared hash table. */
static void *helper_main(void *arg) {
  Search *S = arg;
  Line l[6];
  memset(S->history, 0, sizeof S->history);
  iterate(S, l, 1, MAX_PLY - 20, 1);
  return NULL;
}

static void set_threads(int n) {
  if (n > MAX_THREADS) n = MAX_THREADS;
  while (n_threads > n) free(threads[--n_threads]);
  while (n_threads < n) {
    Search *t = calloc(1, sizeof(Search));
    if (!t) return;
    t->id = n_threads;
    threads[n_threads++] = t;
  }
}

static void *search_main(void *arg) {
  (void)arg;
  for (int i = 0; i < n_threads; i++) threads[i]->nodes = 0;
  memset(S->history, 0, sizeof S->history);
  int m[6], n = gen_moves(&root, m);
  if (n == 0 || (variant != OWARE && game_over(&root))) {
    say("info depth 0 score cp %d", final_margin(&root) * 100);
    hold_answer();
    say("bestmove (none)");
    return NULL;
  }
  Line l[6];
  pthread_t helper[MAX_THREADS];
  int running = 0;
  l[0].move = m[0];
  char s[4];
  if (skill >= 20) {
    int cap = max_depth < MAX_PLY - 20 ? max_depth : MAX_PLY - 20;
    int lines = multipv < n ? multipv : n;
    if (variant == OWARE && game_over(&root)) lines = 0;
    for (int i = 1; i < n_threads && lines && !max_nodes; i++) {
      if (big_thread(&helper[running], helper_main, threads[i])) break;
      running++;
    }
    iterate(S, l, lines, cap, 0);
  } else {
    /* Weak levels: a shallow look at every move and a noisy pick. */
    int cap = 1 + skill / 3, noise = (20 - skill) * 22, pick_v = -INF * 2;
    if (max_depth < cap) cap = max_depth;
    int got = iterate(S, l, n, cap, 0), pick = l[0].move;
    for (int k = 0; k < got; k++) {
      int v = l[k].score + (int)(rng64() % (uint64_t)(2 * noise + 1)) - noise;
      if (v > pick_v) pick_v = v, pick = l[k].move;
    }
    l[0].move = pick;
  }
  hold_answer();
  stop_flag = 1;
  for (int i = 0; i < running; i++) pthread_join(helper[i], NULL);
  say("bestmove %s", move_name(&root, l[0].move, s));
  return NULL;
}

/* ------------------------------------------------------------ commands */

static void set_start(Pos *p) {
  memset(p, 0, sizeof *p);
  for (int i = 0; i < 14; i++) p->b[i] = 4;
  p->b[6] = p->b[13] = 0;
}

static int read_fen(char *counts, char *side, Pos *p) {
  memset(p, 0, sizeof *p);
  int i = 0, total = 0;
  for (char *c = counts; *c; i++) {
    if (i == 14 || *c < '0' || *c > '9') return 0;
    int v = atoi(c);
    if ((total += v) > 120) return 0;
    p->b[i] = (int8_t)v;
    while (*c >= '0' && *c <= '9') c++;
    if (*c && *c != ',' && *c != '/') return 0;
    if (*c) c++;
  }
  p->side = side && (side[0] == 'b' || side[0] == '1');
  return i == 14;
}

/* Oware ends when a position comes back a third time. A GUI that sends
 * only positions: one that follows from the last keeps the history. */
static void remember(const Pos *p) {
  if (game_len == 1024) {
    memmove(game_hist, game_hist + 256, sizeof(uint64_t) * 768);
    game_len = 768;
  }
  game_hist[game_len++] = hash_of(p);
}
static int same(const Pos *a, const Pos *b) {
  return !memcmp(a->b, b->b, 14) && a->side == b->side && a->quiet == b->quiet;
}
static int follows(const Pos *to) {
  int m[6], n = gen_moves(&root, m), t;
  Pos p, q;
  for (int i = 0; i < n; i++) {
    sow(&root, m[i], &p, &t);
    if (same(&p, to)) {
      remember(&root);
      return 1;
    }
    int m2[6], k = gen_moves(&p, m2);
    for (int j = 0; j < k; j++) {
      sow(&p, m2[j], &q, &t);
      if (same(&q, to)) {
        remember(&root);
        remember(&p);
        return 1;
      }
    }
  }
  return 0;
}

static void cmd_position(char *line) {
  char *save = NULL;
  next_token(line, &save); /* "position" */
  char *t = next_token(NULL, &save);
  Pos p;
  set_start(&p);
  int fen = t && !strcmp(t, "fen");
  if (fen) {
    char *counts = next_token(NULL, &save), *side = next_token(NULL, &save);
    if (!counts || !read_fen(counts, side, &p)) {
      say("info string bad position");
      return;
    }
    t = next_token(NULL, &save);
    if (t && strcmp(t, "moves")) {
      p.quiet = (int16_t)(atoi(t) < 0 ? 0 : atoi(t) > 1000 ? 1000 : atoi(t));
      t = next_token(NULL, &save);
    }
  } else {
    t = next_token(NULL, &save);
  }
  if (!fen || t || (!same(&p, &root) && !(variant == OWARE && follows(&p)))) game_len = 0;
  if (t && !strcmp(t, "moves")) {
    while ((t = next_token(NULL, &save)) != NULL) {
      int pit = parse_move(&p, t), took;
      if (pit < 0) {
        say("info string illegal move %s", t);
        break;
      }
      remember(&p);
      Pos q;
      sow(&p, pit, &q, &took);
      p = q;
    }
  }
  root = p;
}

/* -2 going on, -1 drawn, 0 / 1 the winner (for match scripts). */
static int result(void) {
  if (!game_over(&root)) {
    int seen = 0;
    uint64_t h = hash_of(&root);
    for (int i = 0; variant == OWARE && i < game_len; i++) seen += game_hist[i] == h;
    if (seen < 2) return -2;
  }
  int d = final_margin(&root);
  return d == 0 ? -1 : (d > 0) == (root.side == 0) ? 0 : 1;
}

static int64_t perft(const Pos *p, int depth) {
  if (depth == 0) return 1;
  if (game_over(p)) return 0;
  int m[6], n = gen_moves(p, m);
  if (depth == 1) return n;
  int64_t s = 0;
  for (int k = 0; k < n; k++) {
    Pos q;
    int t;
    sow(p, m[k], &q, &t);
    s += perft(&q, depth - 1);
  }
  return s;
}

static void show(const Pos *p) {
  const int8_t *b = p->b;
  say("  %3d%3d%3d%3d%3d%3d\n%3d%18s%3d\n  %3d%3d%3d%3d%3d%3d\n%s to move, variant %s, quiet %d, over %d", b[12], b[11],
      b[10], b[9], b[8], b[7], b[13], "", b[6], b[0], b[1], b[2], b[3], b[4], b[5], p->side ? "second" : "first",
      variant_names[variant], p->quiet, game_over(p));
}

/* A fixed search of each rule set's start, like Stockfish's bench. */
static void bench(Search *S, int depth) {
  int saved = variant, saved_skill = skill, saved_pv = multipv;
  Pos saved_root = root;
  skill = 20;
  multipv = 1;
  int64_t total = 0, t0 = now_ms();
  for (int v = 0; v < 3; v++) {
    variant = v;
    tt_clear();
    set_start(&root);
    game_len = 0;
    char go[32];
    snprintf(go, sizeof go, " depth %d", depth);
    parse_go(go, 1);
    start_search();
    wait_search();
    total += S->nodes;
  }
  int64_t ms = now_ms() - t0;
  variant = saved;
  skill = saved_skill;
  multipv = saved_pv;
  root = saved_root;
  tt_clear();
  say("===========================");
  say("Total time (ms) : %lld", (long long)ms);
  say("Nodes searched  : %lld", (long long)total);
  say("Nodes/second    : %lld", (long long)(ms > 0 ? total * 1000 / ms : total));
}

#ifdef BC_DATAGEN
#include "datagen_mancala.h"
#endif

int main(int argc, char **argv) {
  for (int i = 0; i < 14; i++)
    for (int k = 0; k < 128; k++) zob[i][k] = rng64();
  zob_side = rng64();
  net_init();
  db_init();
  tt_alloc(16);
  set_start(&root);
  pthread_t db_thread;
  int db_running = !big_thread(&db_thread, db_main, NULL);
#ifdef BC_DATAGEN
  if (argc > 1 && !strcmp(argv[1], "datagen")) {
    if (db_running) pthread_join(db_thread, NULL);
    return datagen(argc - 2, argv + 2);
  }
#endif
  if (argc > 1 && !strcmp(argv[1], "bench")) {
    bench(S, argc > 2 ? atoi(argv[2]) : 18);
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
      say("option name UCI_Variant type combo default mangala var mangala var kalah var oware");
      say("option name MultiPV type spin default 1 min 1 max 6");
      say("option name Skill Level type spin default 20 min 0 max 20");
      say("option name Threads type spin default 1 min 1 max %d", MAX_THREADS);
      say("option name Hash type spin default 16 min 1 max 4096");
      say("option name Clear Hash type button");
      say("uciok");
    } else if (!strcmp(cmd, "isready")) {
      say("readyok");
    } else if (!strcmp(cmd, "ucinewgame")) {
      stop_search();
      tt_clear();
      game_len = 0;
      set_start(&root);
    } else if (!strcmp(cmd, "setoption")) {
      char name[64], value[64];
      if (!parse_setoption(line, name, sizeof name, value, sizeof value)) continue;
      stop_search();
      if (ieq(name, "UCI_Variant")) {
        int was = variant;
        for (int v = 0; v < 3; v++)
          if (ieq(value, variant_names[v])) variant = v;
        if (ieq(value, "awale") || ieq(value, "abapa")) variant = OWARE;
        if (was != variant) tt_clear();
        set_start(&root);
        game_len = 0;
      } else if (ieq(name, "MultiPV")) {
        multipv = atoi(value) < 1 ? 1 : atoi(value) > 6 ? 6 : atoi(value);
      } else if (ieq(name, "Skill Level")) {
        skill = atoi(value) < 0 ? 0 : atoi(value) > 20 ? 20 : atoi(value);
      } else if (ieq(name, "Threads")) {
        if (atoi(value) > 0) set_threads(atoi(value));
      } else if (ieq(name, "Hash")) {
        if (atoi(value) > 0) tt_alloc(atoi(value));
      } else if (ieq(name, "Clear Hash")) {
        tt_clear();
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
    } else if (!strcmp(cmd, "ponderhit")) {
      ponder_hit();
    } else if (!strcmp(cmd, "quit")) {
      break;
    } else if (!strcmp(cmd, "d")) {
      show(&root);
    } else if (!strcmp(cmd, "eval")) {
      say("eval %d (from the side to move)", margin(&root) * 100 + evaluate(&root));
    } else if (!strcmp(cmd, "side")) {
      say("side %d", root.side);
    } else if (!strcmp(cmd, "result")) {
      say("result %d", result());
    } else if (!strcmp(cmd, "db")) {
      /* Waits for the tables and checks their sizes. */
      if (db_running) pthread_join(db_thread, NULL);
      db_running = 0;
      say("db mangala %d kalah %d stones", db_ready[0], db_ready[1]);
    } else if (!strcmp(cmd, "moves")) {
      int m[6], n = game_over(&root) ? 0 : gen_moves(&root, m);
      char buf[64], s[4];
      int o = 0;
      for (int k = 0; k < n; k++) o += snprintf(buf + o, sizeof buf - (size_t)o, " %s", move_name(&root, m[k], s));
      buf[o] = 0;
      say("moves%s", buf);
    } else if (!strcmp(cmd, "perft")) {
      stop_search();
      int d = atoi(line + 5);
      int64_t t0 = now_ms();
      long long count = perft(&root, d < 0 ? 0 : d);
      say("perft %d %lld (%lld ms)", d, count, (long long)(now_ms() - t0));
    } else if (!strcmp(cmd, "bench")) {
      stop_search();
      int d = atoi(line + 5);
      bench(S, d > 0 ? d : 18);
    } else if (!strcmp(cmd, "fen")) {
      char buf[128];
      int o = 0;
      for (int i = 0; i < 14; i++) o += snprintf(buf + o, sizeof buf - (size_t)o, "%s%d", i ? "," : "", root.b[i]);
      say("fen %s %c %d over %d", buf, root.side ? 'b' : 'w', root.quiet, game_over(&root));
    }
  }
  stop_search();
  db_quit = 1;
  if (db_running) pthread_join(db_thread, NULL);
  return 0;
}
