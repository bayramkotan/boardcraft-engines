/*
 * Self-play for the networks (compiled only with -DBC_DATAGEN):
 *   shatranj datagen <variant> <file> <seconds> <nodes a move> <seed>
 * Writes the records tool/train/bctrain.c reads: quiet positions with the
 * score of a short search and the result of the game.
 */
static int datagen(int argc, char **argv) {
  if (argc < 5) return 1;
  for (int v = 0; v < 3; v++)
    if (ieq(argv[0], variant_names[v])) variant = v;
  FILE *f = fopen(argv[1], "ab");
  int64_t end = now_ms() + atoll(argv[2]) * 1000, budget = atoll(argv[3]);
  rng_state ^= (uint64_t)atoll(argv[4]) * 0x9E3779B97F4A7C15ULL + 12345;
  for (int i = 0; i < 10; i++) rng64();
  tt_alloc(16);
  long long written = 0, games = 0, wdl[3] = {0};
  static uint8_t buf[600][6 + 2 * 64];
  static int side[600];
  Thread *t = threads[0];
  infinite_go = 0;
  hard_ms = soft_ms = NO_LIMIT;
  while (now_ms() < end) {
    new_game();
    set_start(&game_pos);
    history_start();
    int n = 0, res = -2, plies = 5 + (int)(rng64() % 7), high = 0, high_side = 0;
    for (int ply = 0; ply < 500; ply++) {
      res = result();
      if (res != -2) break;
      Move m[MAX_MOVES], mv;
      int nm = legal_moves(&game_pos, m);
      if (ply < plies) {
        mv = m[rng64() % (uint64_t)nm];
      } else {
        stop_flag = 0;
        max_nodes = 0;
        soft_nodes = budget;
        start_ms = now_ms();
        tt_age = (tt_age + 1) & 63;
        prepare(t);
        t->best = m[0];
        RootLine l[8];
        int got;
        iterate(t, 1, 40, l, &got);
        soft_nodes = 0;
        mv = t->best;
        int sc = t->score;
        if (ply == plies && abs(sc) > 500) break; /* a decided opening */
        if (!in_check(&game_pos) && !is_capture(&game_pos, mv) && !is_promotion(&game_pos, mv) &&
            abs(sc) < 3000 && n < 600) {
          uint16_t fe[64];
          int k = features(&game_pos, fe);
          uint8_t *r = buf[n];
          int16_t s16 = (int16_t)sc;
          r[0] = (uint8_t)k;
          r[1] = (uint8_t)bucket_of(k);
          memcpy(r + 2, &s16, 2);
          r[5] = 0;
          memcpy(r + 6, fe, (size_t)k * 2);
          side[n++] = game_pos.side;
        }
        /* Clearly won for a while: no need to play it out. */
        int ws = sc > 0 ? game_pos.side : 1 - game_pos.side;
        if (abs(sc) > 2200 && (high == 0 || ws == high_side)) {
          high_side = ws;
          if (++high >= 6) {
            res = ws;
            break;
          }
        } else {
          high = 0;
        }
      }
      Pos q;
      make(&game_pos, mv, &q);
      game_pos = q;
      history_add();
    }
    if (res == -2) res = -1;
    games++;
    wdl[res == 0 ? 0 : res == -1 ? 1 : 2] += n > 0;
    for (int i = 0; i < n; i++) {
      buf[i][4] = (uint8_t)(int8_t)(res == -1 ? 0 : res == side[i] ? 1 : -1);
      fwrite(buf[i], 1, 6 + 2 * (size_t)buf[i][0], f);
    }
    written += n;
  }
  fclose(f);
  fprintf(stderr, "%s: %lld positions, %lld games, first +%lld =%lld -%lld\n", argv[0], written, games, wdl[0], wdl[1], wdl[2]);
  return 0;
}
