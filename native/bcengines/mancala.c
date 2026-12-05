/*
 * BoardCraft Mancala: an engine for the two-row mancala games BoardCraft
 * plays: Turkish mangala (Turkish Intelligence and Mind Games Federation
 * rules), Kalah (6 pits, 4 stones) and Oware / Awale (Abapa). The rules
 * are the same as BoardCraft's own (lib/core/games/mangala.dart).
 *
 * Search: iterative deepening negamax alpha-beta with principal variation
 * search, a transposition table, history ordering and extra turns read as
 * the same side moving again; positions near the end are solved exactly.
 *
 * Protocol (UCI style):
 *   uci / isready / ucinewgame / quit / stop
 *   setoption name UCI_Variant value mangala|kalah|oware
 *   setoption name MultiPV value 1..6
 *   setoption name Skill Level value 0..20
 *   setoption name Hash value <MB>
 *   position startpos [moves 3 6 ...]
 *   position fen <14 counts, comma separated> <w|b> [plies without capture]
 *                [moves ...]
 *     places 0-5 first player's pits (from his left), 6 his store,
 *     7-12 second player's pits (from his left), 13 his store
 *   go movetime <ms> | depth <n> | infinite | wtime .. btime ..
 *   perft <n>, d (board), moves (legal moves)
 * A move is the pit number 1-6 counted from the mover's left. Scores are
 * in centi-stones from the side to move; "score mate n" is a won (or,
 * negative, lost) game.
 *
 * Copyright (C) 2026 Bayram Kotan. GPL-3.0-or-later.
 */
#include "common.h"

#define NAME "BoardCraft Mancala 1.4"
enum { TURKISH, KALAH, OWARE };
static const char *variant_names[] = {"mangala", "kalah", "oware"};
static int variant = TURKISH;

#define PITS 6
#define MATE 30000
#define MATE_BOUND (MATE - 1000)
#define MAX_PLY 128
#define OWARE_LIMIT 200

typedef struct {
  int8_t b[14];
  int8_t side;
  int16_t quiet; /* oware: plies since the last capture */
} Pos;

static int store_of(int side) { return side == 0 ? 6 : 13; }
static int first_pit(int side) { return side == 0 ? 0 : 7; }
static int is_pit_of(int i, int side) {
  return side == 0 ? (i >= 0 && i <= 5) : (i >= 7 && i <= 12);
}
static int row_sum(const int8_t *b, int side) {
  int f = first_pit(side), n = 0;
  for (int i = f; i < f + PITS; i++) n += b[i];
  return n;
}

/* Sows pit [pit] of the side to move into [out] (captures and the end
 * sweep included). Returns 1 when the same side moves again; *took gets
 * the stones taken. */
static int sow(const Pos *p, int pit, Pos *out, int *took) {
  *out = *p;
  int8_t *b = out->b;
  int side = p->side;
  int n = b[pit], left = n, i = pit;
  int last = pit;
  b[pit] = 0;
  if (variant == TURKISH && n > 1) {
    b[pit]++;
    left--;
  }
  while (left > 0) {
    i = (i + 1) % 14;
    if (i == store_of(1 - side)) continue;
    if (variant == OWARE && (i == 6 || i == 13 || i == pit)) continue;
    b[i]++;
    left--;
    last = i;
  }
  int own = store_of(side);
  int t = 0;
  switch (variant) {
  case TURKISH:
    if (is_pit_of(last, 1 - side) && b[last] % 2 == 0) {
      t = b[last];
      b[own] += t;
      b[last] = 0;
    } else if (is_pit_of(last, side) && b[last] == 1) {
      int o = 12 - last;
      if (b[o] > 0) {
        t = b[o] + 1;
        b[own] += t;
        b[o] = 0;
        b[last] = 0;
      }
    }
    break;
  case KALAH:
    if (is_pit_of(last, side) && b[last] == 1) {
      int o = 12 - last;
      if (b[o] > 0) {
        t = b[o] + 1;
        b[own] += t;
        b[o] = 0;
        b[last] = 0;
      }
    }
    break;
  case OWARE:
    if (is_pit_of(last, 1 - side)) {
      int sum = 0, j = last;
      while (is_pit_of(j, 1 - side) && (b[j] == 2 || b[j] == 3)) {
        sum += b[j];
        j--;
      }
      if (sum > 0 && sum < row_sum(b, 1 - side)) {
        for (int k = last; k > j; k--) b[k] = 0;
        b[own] += sum;
        t = sum;
      }
    }
    break;
  }
  *took = t;
  if (variant == OWARE) {
    out->side = 1 - side;
    out->quiet = t > 0 ? 0 : p->quiet + 1;
    return 0;
  }
  int a = row_sum(b, 0), c = row_sum(b, 1);
  int end = a == 0 || c == 0;
  if (end) {
    /* Mangala: whoever ran out takes the stones on the other side.
     * Kalah: each player keeps the stones on his own side. */
    for (int s = 0; s < 2; s++) {
      int taker = variant == KALAH ? s : 1 - s;
      int f = first_pit(s);
      for (int k = f; k < f + PITS; k++) {
        b[store_of(taker)] += b[k];
        b[k] = 0;
      }
    }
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
  if (variant != OWARE)
    return row_sum(p->b, 0) == 0 || row_sum(p->b, 1) == 0;
  if (p->b[6] > 24 || p->b[13] > 24) return 1;
  if (p->quiet >= OWARE_LIMIT) return 1;
  int m[6];
  return gen_moves(p, m) == 0;
}

static void final_stores(const Pos *p, int *a, int *c) {
  *a = p->b[6];
  *c = p->b[13];
  if (variant == OWARE && *a <= 24 && *c <= 24) {
    *a += row_sum(p->b, 0);
    *c += row_sum(p->b, 1);
  }
}

/* ------------------------------------------------------------ hashing */

static uint64_t zob[14][64], zob_side;

static uint64_t hash_of(const Pos *p) {
  uint64_t h = p->side ? zob_side : 0;
  for (int i = 0; i < 14; i++) h ^= zob[i][p->b[i] & 63];
  return h;
}

typedef struct {
  uint64_t key;
  int16_t score;
  int8_t depth;
  uint8_t flag; /* 1 exact, 2 lower, 3 upper */
  int8_t move;
} TT;

static TT *tt = NULL;
static uint64_t tt_mask = 0;

static void tt_alloc(int mb) {
  if (mb < 1) mb = 1;
  if (mb > 1024) mb = 1024;
  uint64_t n = 1;
  while (n * 2 * sizeof(TT) <= (uint64_t)mb << 20) n *= 2;
  free(tt);
  tt = calloc(n, sizeof(TT));
  tt_mask = n - 1;
}

static void tt_clear(void) { memset(tt, 0, (tt_mask + 1) * sizeof(TT)); }

static int to_tt(int s, int ply) {
  return s > MATE_BOUND ? s + ply : s < -MATE_BOUND ? s - ply : s;
}
static int from_tt(int s, int ply) {
  return s > MATE_BOUND ? s - ply : s < -MATE_BOUND ? s + ply : s;
}

/* --------------------------------------------------------- evaluation */

/* From the side to move; 100 = one stone. */
static int evaluate(const Pos *p) {
  const int8_t *b = p->b;
  int me = p->side, you = 1 - me;
  int v = (b[store_of(me)] - b[store_of(you)]) * 100;
  int mine = row_sum(b, me), yours = row_sum(b, you);
  int fm = first_pit(me), fy = first_pit(you);
  switch (variant) {
  case TURKISH:
  case KALAH: {
    int turkish = variant == TURKISH;
    /* Moves ending in the own store give another move. */
    int extra = 0;
    for (int k = 0; k < PITS; k++) {
      int n = b[fm + k];
      if (!n) continue;
      int reach = turkish ? (n == 1 ? 1 : n - 1) : n;
      if (reach == 6 - k) extra++;
    }
    v += extra > 0 ? 30 + 10 * (extra - 1) : 0;
    if (turkish) {
      /* The opponent takes even counts he makes in my pits: odd pits
       * he can reach are a risk, and so are mine for him. */
      for (int k = 0; k < PITS; k++) {
        int n = b[fm + k];
        if (n % 2) v -= (n + 1) * 5;
        int e = b[fy + k];
        if (e % 2) v += (e + 1) * 3;
      }
      /* Whoever empties his row first takes the stones across: near the
       * end, a thin own row is worth the stones on the other side. */
      if (mine + yours <= 16) {
        if (mine < yours) v += (yours - mine) * 12;
        else v -= (mine - yours) * 6;
      } else {
        v += (mine - yours) * 8;
      }
      /* An own empty pit across a full one: the capture is near. */
      for (int k = 0; k < PITS; k++) {
        int i = fm + k;
        if (b[i] == 0 && b[12 - i] > 0) v += b[12 - i] * 6;
      }
    } else {
      /* Kalah: what is left on a side goes to its owner. */
      v += (mine - yours) * 25;
      for (int k = 0; k < PITS; k++) {
        int i = fm + k;
        if (b[i] == 0) v += b[12 - i] * 8;
        int j = fy + k;
        if (b[j] == 0) v -= b[12 - j] * 5;
      }
    }
    break;
  }
  case OWARE:
    /* Pits of one or two stones are taken when an enemy stone lands. */
    for (int k = 0; k < PITS; k++) {
      int n = b[fm + k];
      if (n == 1 || n == 2) v -= 25;
      int e = b[fy + k];
      if (e == 1 || e == 2) v += 25;
      /* A big pit (a "kroo") laps the board and lands on the far side. */
      if (n >= 12) v += 30;
    }
    v += (mine - yours) * 6;
    /* Mobility: running out of moves is the end. */
    {
      int m[6];
      Pos q = *p;
      v += gen_moves(&q, m) * 4;
    }
    break;
  }
  /* Oware: the opponent's best capture if he moved now; the side to
     move can often answer it, so it counts half (measured: no gain in
     mangala and kalah). */
  if (variant == OWARE) {
    Pos q = *p;
    q.side = you;
    int m[6], n = gen_moves(&q, m), worst = 0;
    for (int k = 0; k < n; k++) {
      Pos r;
      int t;
      sow(&q, m[k], &r, &t);
      if (t > worst) worst = t;
    }
    v -= worst * 50;
  }
  return v;
}

static int terminal_score(const Pos *p, int ply) {
  int a, c;
  final_stores(p, &a, &c);
  int d = p->side == 0 ? a - c : c - a;
  if (d == 0) return 0;
  /* A win: the faster the better. */
  return d > 0 ? MATE - ply * 2 : -MATE + ply * 2;
}

/* A store holding more than half of all stones has won: stores only
 * grow. 0 when nothing is decided yet. */
static int decided(const Pos *p, int ply) {
  int total = 0;
  for (int i = 0; i < 14; i++) total += p->b[i];
  int me = p->b[store_of(p->side)], you = p->b[store_of(1 - p->side)];
  if (me * 2 > total) return MATE - ply * 2 - 1;
  if (you * 2 > total) return -MATE + ply * 2 + 1;
  return 0;
}

/* ------------------------------------------------------------- search */

static int64_t nodes;
static int history[2][14];
static int pv[MAX_PLY][MAX_PLY], pv_len[MAX_PLY];
static int root_excluded[6], n_excluded;
static int skill = 20;
static int multipv = 1;
static Pos root;
static int sel_depth;

/* Positions on the way from the root (cycles end an oware game; the rest
 * of the games cannot repeat). */
static uint64_t path[MAX_PLY + 8];

static int order_moves(const Pos *p, int *m, int n, int tt_move) {
  int score[6];
  for (int k = 0; k < n; k++) {
    int i = m[k];
    Pos q;
    int took;
    int again = sow(p, i, &q, &took);
    int s = history[p->side][i];
    if (i == tt_move) s += 1 << 28;
    if (again) s += 1 << 26;
    s += took << 20;
    score[k] = s;
  }
  for (int a = 1; a < n; a++) {
    int sm = score[a], mm = m[a], b = a - 1;
    while (b >= 0 && score[b] < sm) {
      score[b + 1] = score[b];
      m[b + 1] = m[b];
      b--;
    }
    score[b + 1] = sm;
    m[b + 1] = mm;
  }
  return n;
}

/* At the horizon: captures and extra turns are played out (a few plies),
   so a line does not stop just before a big capture. */
static int qsearch(const Pos *p, int alpha, int beta, int ply, int qply) {
  pv_len[ply] = ply;
  if ((++nodes & 1023) == 0 && time_up()) return 0;
  if (stop_flag) return 0;
  if (game_over(p)) return terminal_score(p, ply);
  int dec = decided(p, ply);
  if (dec) return dec;
  int stand = evaluate(p);
  if (stand >= beta || qply >= 4 || ply >= MAX_PLY - 1) return stand;
  if (stand > alpha) alpha = stand;
  int m[6];
  int n = gen_moves(p, m);
  for (int k = 0; k < n; k++) {
    Pos q;
    int took;
    int again = sow(p, m[k], &q, &took);
    if (!again && took <= 0) continue;
    int v = again ? qsearch(&q, alpha, beta, ply + 1, qply + 1)
                  : -qsearch(&q, -beta, -alpha, ply + 1, qply + 1);
    if (stop_flag) return 0;
    if (v >= beta) return v;
    if (v > alpha) alpha = v;
  }
  return alpha;
}

static int search(const Pos *p, int depth, int alpha, int beta, int ply) {
  pv_len[ply] = ply;
  if ((++nodes & 1023) == 0 && time_up()) return 0;
  if (stop_flag) return 0;
  if (ply > sel_depth) sel_depth = ply;
  if (game_over(p)) return terminal_score(p, ply);
  if (ply > 0) {
    int dec = decided(p, ply);
    if (dec) return dec;
  }
  uint64_t h = hash_of(p);
  if (variant == OWARE && ply > 0) {
    for (int k = ply - 2; k >= 0; k--)
      if (path[k] == h) {
        /* A cycle: the game ends, each player takes his own side. */
        int a = p->b[6] + row_sum(p->b, 0), c = p->b[13] + row_sum(p->b, 1);
        int d = p->side == 0 ? a - c : c - a;
        return d == 0 ? 0 : d > 0 ? MATE - ply * 2 : -MATE + ply * 2;
      }
  }
  path[ply] = h;
  if (ply >= MAX_PLY - 1) return evaluate(p);
  if (depth <= 0) return qsearch(p, alpha, beta, ply, 0);

  TT *e = &tt[h & tt_mask];
  int tt_move = -1;
  if (e->key == h) {
    tt_move = e->move;
    if (ply > 0 && e->depth >= depth) {
      int s = from_tt(e->score, ply);
      if (e->flag == 1) return s;
      if (e->flag == 2 && s >= beta) return s;
      if (e->flag == 3 && s <= alpha) return s;
    }
  }

  int m[6];
  int n = gen_moves(p, m);
  order_moves(p, m, n, tt_move);
  int best = -MATE * 2, best_move = m[0], a0 = alpha, first = 1;
  for (int k = 0; k < n; k++) {
    if (ply == 0) {
      int skip = 0;
      for (int x = 0; x < n_excluded; x++) skip |= root_excluded[x] == m[k];
      if (skip) continue;
    }
    Pos q;
    int took;
    int again = sow(p, m[k], &q, &took);
    int v;
    /* An extra turn costs no depth while the line is short. */
    int nd = depth - 1 + (again && ply < 2 * depth ? 1 : 0);
    if (again) {
      if (first) v = search(&q, nd, alpha, beta, ply + 1);
      else {
        v = search(&q, nd, alpha, alpha + 1, ply + 1);
        if (v > alpha && v < beta) v = search(&q, nd, alpha, beta, ply + 1);
      }
    } else {
      if (first) v = -search(&q, nd, -beta, -alpha, ply + 1);
      else {
        /* Late quiet moves (no capture, no extra turn) first one ply
           shallower; searched again in full when they look better. */
        int red = 0;
        if (depth >= 4 && k >= 2 && took <= 0 && m[k] != tt_move) red = 1;
        v = -search(&q, nd - red, -alpha - 1, -alpha, ply + 1);
        if (red && v > alpha) v = -search(&q, nd, -alpha - 1, -alpha, ply + 1);
        if (v > alpha && v < beta) v = -search(&q, nd, -beta, -alpha, ply + 1);
      }
    }
    if (stop_flag) return 0;
    first = 0;
    if (v > best) {
      best = v;
      best_move = m[k];
      pv[ply][ply] = m[k];
      for (int x = ply + 1; x < pv_len[ply + 1]; x++) pv[ply][x] = pv[ply + 1][x];
      pv_len[ply] = pv_len[ply + 1] > ply + 1 ? pv_len[ply + 1] : ply + 1;
    }
    if (v > alpha) alpha = v;
    if (alpha >= beta) {
      history[p->side][m[k]] += depth * depth;
      break;
    }
  }
  if (best == -MATE * 2) return 0; /* every root move excluded */
  e->key = h;
  e->score = (int16_t)to_tt(best, ply);
  e->depth = (int8_t)depth;
  e->flag = best >= beta ? 2 : best <= a0 ? 3 : 1;
  e->move = (int8_t)best_move;
  return best;
}

static const char *move_name(const Pos *p, int pit) {
  static char buf[8][16];
  static int k = 0;
  char *s = buf[k++ & 7];
  snprintf(s, 16, "%d", pit - first_pit(p->side) + 1);
  return s;
}

static int parse_move(const Pos *p, const char *t);

static void print_info(int depth, int k, int score, int *line, int len) {
  char text[2048];
  int o = 0;
  Pos q = root;
  for (int i = 0; i < len && o < 2000; i++) {
    o += snprintf(text + o, sizeof text - o, " %s", move_name(&q, line[i]));
    Pos r;
    int t;
    sow(&q, line[i], &r, &t);
    q = r;
    if (game_over(&q)) break;
  }
  /* Lines cut short by the hash table go on with its moves. */
  for (int i = len; i < 40 && o < 2000 && !game_over(&q); i++) {
    TT *e = &tt[hash_of(&q) & tt_mask];
    if (e->key != hash_of(&q) || parse_move(&q, move_name(&q, e->move)) < 0) break;
    o += snprintf(text + o, sizeof text - o, " %s", move_name(&q, e->move));
    Pos r;
    int t;
    sow(&q, e->move, &r, &t);
    q = r;
  }
  text[o] = 0;
  int64_t ms = now_ms() - start_ms;
  char sc[32];
  if (score > MATE_BOUND) snprintf(sc, sizeof sc, "mate %d", ((MATE - score) / 2 + 1) / 2);
  else if (score < -MATE_BOUND) {
    int moves = (MATE + score) / 4;
    snprintf(sc, sizeof sc, "mate -%d", moves < 1 ? 1 : moves);
  }
  else snprintf(sc, sizeof sc, "cp %d", score);
  say("info depth %d seldepth %d multipv %d score %s nodes %lld nps %lld time %lld pv%s",
      depth, sel_depth, k, sc, (long long)nodes,
      (long long)(ms > 0 ? nodes * 1000 / ms : nodes), (long long)ms, text);
}

static void *search_main(void *arg) {
  (void)arg;
  nodes = 0;
  memset(history, 0, sizeof history);
  int m[6];
  int n = gen_moves(&root, m);
  if (n == 0 || game_over(&root)) {
    say("info depth 0 score cp 0");
    say("bestmove (none)");
    return NULL;
  }
  int lines = multipv < n ? multipv : n;
  int inf = infinite_go;
  /* Weak levels: a shallow search and noise on the root scores. */
  int depth_cap = skill >= 20 ? MAX_PLY - 8 : 1 + skill;
  int noise = skill >= 20 ? 0 : (20 - skill) * 18;
  int best = m[0], best_score = 0;
  int scores[6], moves_k[6];
  int64_t last_info = 0;
  for (int depth = 1; depth <= max_depth && depth <= depth_cap; depth++) {
    n_excluded = 0;
    int done_lines = 0;
    for (int k = 0; k < lines; k++) {
      sel_depth = 0;
      int v = search(&root, depth, -MATE * 2, MATE * 2, 0);
      if (stop_flag) {
        /* Time ran out inside this depth: the best move searched in full
           here is kept (the previous best is searched first). */
        if (k == 0 && pv_len[0] > 0) best = pv[0][0];
        break;
      }
      moves_k[k] = pv[0][0];
      scores[k] = v;
      root_excluded[n_excluded++] = pv[0][0];
      print_info(depth, k + 1, v, pv[0], pv_len[0]);
      done_lines++;
      if (k == 0) {
        best = pv[0][0];
        best_score = v;
      }
    }
    if (stop_flag) break;
    (void)last_info;
    /* A proven result needs no deeper search. */
    if (best_score > MATE_BOUND || best_score < -MATE_BOUND) {
      if (!infinite_go) break;
    }
    if (!infinite_go && now_ms() - start_ms > soft_ms * 6 / 10) break;
    (void)done_lines;
  }
  if (noise > 0) {
    /* Pick among the root moves with noise (a full width score each). */
    n_excluded = 0;
    int pick = best, pick_v = -MATE * 3;
    int saved = stop_flag;
    stop_flag = 0;
    infinite_go = 1; /* a short exact pass, no time check */
    for (int k = 0; k < n; k++) {
      Pos q;
      int t;
      int again = sow(&root, m[k], &q, &t);
      int d = skill / 3;
      int v = again ? search(&q, d, -MATE * 2, MATE * 2, 1)
                    : -search(&q, d, -MATE * 2, MATE * 2, 1);
      if (v > -MATE_BOUND && v < MATE_BOUND) v += (int)(rng64() % (2 * noise + 1)) - noise;
      if (v > pick_v) {
        pick_v = v;
        pick = m[k];
      }
    }
    infinite_go = inf;
    stop_flag = saved;
    best = pick;
  }
  (void)scores;
  (void)moves_k;
  /* "go infinite" answers only after "stop". */
  while (inf && !stop_flag) {
    struct timespec t = {0, 5000000};
    nanosleep(&t, NULL);
  }
  say("bestmove %s", move_name(&root, best));
  return NULL;
}

/* ------------------------------------------------------------ commands */

static void set_start(Pos *p) {
  memset(p, 0, sizeof *p);
  for (int i = 0; i < 14; i++) p->b[i] = 4;
  p->b[6] = p->b[13] = 0;
}

/* A move token (1-6) of [p]; -1 when it is not a legal move. */
static int parse_move(const Pos *p, const char *t) {
  int k = atoi(t);
  if (k < 1 || k > 6) return -1;
  int pit = first_pit(p->side) + k - 1;
  int m[6], n = gen_moves(p, m);
  for (int i = 0; i < n; i++)
    if (m[i] == pit) return pit;
  return -1;
}

static void cmd_position(char *line) {
  char *save = NULL;
  char *t = next_token(line, &save); /* "position" */
  t = next_token(NULL, &save);
  Pos p;
  set_start(&p);
  if (t && !strcmp(t, "fen")) {
    char *counts = next_token(NULL, &save);
    char *side = next_token(NULL, &save);
    if (counts) {
      int i = 0;
      for (char *c = counts; *c && i < 14;) {
        p.b[i++] = (int8_t)atoi(c);
        while (*c && *c != ',' && *c != '/') c++;
        if (*c) c++;
      }
    }
    p.side = side && (side[0] == 'b' || side[0] == '1') ? 1 : 0;
    t = next_token(NULL, &save);
    if (t && strcmp(t, "moves")) {
      p.quiet = (int16_t)atoi(t);
      t = next_token(NULL, &save);
    }
  } else if (t && !strcmp(t, "startpos")) {
    t = next_token(NULL, &save);
  }
  if (t && !strcmp(t, "moves")) {
    while ((t = next_token(NULL, &save)) != NULL) {
      int pit = parse_move(&p, t);
      if (pit < 0) break;
      Pos q;
      int took;
      sow(&p, pit, &q, &took);
      p = q;
    }
  }
  root = p;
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
  printf("  ");
  for (int i = 12; i >= 7; i--) printf("%3d", p->b[i]);
  printf("\n%3d%18s%3d\n  ", p->b[13], "", p->b[6]);
  for (int i = 0; i <= 5; i++) printf("%3d", p->b[i]);
  printf("\n%s to move, variant %s, quiet %d, over %d\n",
         p->side ? "second" : "first", variant_names[variant], p->quiet,
         game_over(p));
  fflush(stdout);
}

int main(void) {
  setvbuf(stdin, NULL, _IONBF, 0);
  for (int i = 0; i < 14; i++)
    for (int k = 0; k < 64; k++) zob[i][k] = rng64();
  zob_side = rng64();
  tt_alloc(16);
  set_start(&root);
  char line[8192];
  while (fgets(line, sizeof line, stdin)) {
    char cmd[32] = {0};
    sscanf(line, "%31s", cmd);
    if (!strcmp(cmd, "uci")) {
      say("id name " NAME);
      say("id author Bayram Kotan");
      say("option name UCI_Variant type combo default mangala var mangala var kalah var oware");
      say("option name MultiPV type spin default 1 min 1 max 6");
      say("option name Skill Level type spin default 20 min 0 max 20");
      say("option name Hash type spin default 16 min 1 max 1024");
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
        for (int v = 0; v < 3; v++)
          if (ieq(value, variant_names[v])) variant = v;
        if (ieq(value, "awale") || ieq(value, "abapa")) variant = OWARE;
        tt_clear();
      } else if (ieq(name, "MultiPV")) {
        multipv = atoi(value);
        if (multipv < 1) multipv = 1;
        if (multipv > 6) multipv = 6;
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
      int m[6], n = game_over(&root) ? 0 : gen_moves(&root, m);
      char buf[64];
      int o = 0;
      for (int k = 0; k < n; k++) o += snprintf(buf + o, sizeof buf - o, " %s", move_name(&root, m[k]));
      buf[o] = 0;
      say("moves%s", buf);
    } else if (!strcmp(cmd, "perft")) {
      int d = atoi(line + 5);
      int64_t t0 = now_ms();
      long long count = (long long)perft(&root, d);
      say("perft %d %lld (%lld ms)", d, count, (long long)(now_ms() - t0));
    } else if (!strcmp(cmd, "bench")) {
      /* A fixed search of each rule set's start, like Stockfish's bench. */
      stop_search();
      int saved = variant, saved_skill = skill, saved_pv = multipv;
      Pos saved_root = root;
      skill = 20;
      multipv = 1;
      long long total = 0;
      int64_t t0 = now_ms();
      for (int v = 0; v < 3; v++) {
        variant = v;
        tt_clear();
        set_start(&root);
        char go[] = " depth 13";
        parse_go(go, 1);
        start_search();
        wait_search();
        total += nodes;
      }
      int64_t ms = now_ms() - t0;
      variant = saved;
      skill = saved_skill;
      multipv = saved_pv;
      root = saved_root;
      tt_clear();
      say("===========================");
      say("Total time (ms) : %lld", (long long)ms);
      say("Nodes searched  : %lld", total);
      say("Nodes/second    : %lld", (long long)(ms > 0 ? total * 1000 / ms : total));
    } else if (!strcmp(cmd, "fen")) {
      char buf[128];
      int o = 0;
      for (int i = 0; i < 14; i++) o += snprintf(buf + o, sizeof buf - o, "%s%d", i ? "," : "", root.b[i]);
      say("fen %s %c %d over %d", buf, root.side ? 'b' : 'w', root.quiet, game_over(&root));
    }
  }
  return 0;
}
