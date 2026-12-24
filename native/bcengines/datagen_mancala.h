/*
 * Self-play for the networks (compiled only with -DBC_DATAGEN):
 *   mancala datagen <variant> <file> <seconds> <nodes a move> <seed>
 * The network learns what is still to come (the margin at the end less
 * the margin now), so score and result are both written relative to it.
 */
static int datagen(int argc, char **argv) {
  if (argc < 5) return 1;
  for (int v = 0; v < 3; v++)
    if (ieq(argv[0], variant_names[v])) variant = v;
  FILE *f = fopen(argv[1], "ab");
  int64_t end = now_ms() + atoll(argv[2]) * 1000, budget = atoll(argv[3]);
  rng_state ^= (uint64_t)atoll(argv[4]) * 0x9E3779B97F4A7C15ULL + 12345;
  for (int i = 0; i < 10; i++) rng64();
  long long written = 0, games = 0;
  static uint8_t buf[600][6 + 2 * 12];
  static int side[600], now[600], mix[600];
  infinite_go = 0;
  hard_ms = soft_ms = NO_LIMIT;
  tt_alloc(8);
  while (now_ms() < end) {
    tt_clear();
    set_start(&root);
    game_len = 0;
    int n = 0, plies = 2 + (int)(rng64() % 10);
    for (int ply = 0; ply < 400 && result() == -2; ply++) {
      int m[6], k = gen_moves(&root, m), mv = m[rng64() % (uint64_t)k], t;
      int stones = row_sum(root.b, 0) + row_sum(root.b, 1);
      if (variant != OWARE && stones <= DB_MAX) {
        /* The rest is known: the game ends here. */
        break;
      }
      if (ply >= plies) {
        stop_flag = 0;
        max_nodes = 0;
        soft_nodes = budget;
        start_ms = now_ms();
        S->nodes = 0;
        memset(S->history, 0, sizeof S->history);
        Line l[6];
        l[0].move = mv;
        iterate(S, l, 1, 60, 1);
        soft_nodes = 0;
        if (n < 600 && abs(l[0].score) < WIN - 1000) {
          uint16_t fe[12];
          uint8_t *r = buf[n];
          features(&root, fe);
          r[0] = 12;
          r[1] = (uint8_t)bucket_of(stones);
          r[5] = 0;
          memcpy(r + 6, fe, 24);
          now[n] = margin(&root) * 100;
          mix[n] = l[0].score - now[n];
          side[n++] = root.side;
        }
        mv = l[0].move;
        if (rng64() % 16 == 0) mv = m[rng64() % (uint64_t)k];
      }
      remember(&root);
      Pos q;
      sow(&root, mv, &q, &t);
      root = q;
    }
    int x, d = final_margin(&root) * 100, stones = row_sum(root.b, 0) + row_sum(root.b, 1);
    if (variant != OWARE && stones && !game_over(&root) && db_probe(&root, stones, &x)) d = (margin(&root) + x) * 100;
    if (root.side) d = -d; /* for the first player */
    games++;
    for (int i = 0; i < n; i++) {
      int rel = (side[i] == 0 ? d : -d) - now[i];
      int16_t v = (int16_t)((mix[i] * 7 + rel * 3) / 10);
      memcpy(buf[i] + 2, &v, 2);
      buf[i][4] = (uint8_t)(int8_t)(rel > 0 ? 1 : rel < 0 ? -1 : 0);
      fwrite(buf[i], 1, 30, f);
    }
    written += n;
  }
  fclose(f);
  fprintf(stderr, "%s: %lld positions, %lld games\n", argv[0], written, games);
  return 0;
}
