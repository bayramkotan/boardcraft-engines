/*
 * Self-play for the networks (compiled only with -DBC_DATAGEN):
 *   draughts datagen <variant> <file> <seconds> <nodes a move> <seed>
 * Writes the records tool/train/bctrain.c reads: positions in which
 * nobody can take, with the score of a short search, the result of the
 * game and the evaluation by hand, to which the network adds the rest.
 */
static int datagen(int argc, char **argv) {
  if (argc < 5) return 1;
  for (int v = 0; v < NVARIANTS; v++)
    if (ieq(argv[0], variant_names[v])) set_variant(v);
  FILE *f = fopen(argv[1], "ab");
  if (!f) return 1;
  int64_t end = now_ms() + atoll(argv[2]) * 1000, budget = atoll(argv[3]);
  rng_state ^= (uint64_t)atoll(argv[4]) * 0x9E3779B97F4A7C15ULL + 12345;
  for (int i = 0; i < 10; i++) rng64();
  tt_alloc(8);
  long long written = 0, games = 0, wdl[3] = {0};
  static uint8_t buf[400][8 + 2 * 100];
  static int side[400];
  static Move ms[MAXM];
  infinite_go = 0;
  hard_ms = soft_ms = NO_LIMIT;
  while (now_ms() < end) {
    clear_tables();
    set_start(&pos);
    hist_len = 0;
    int n = 0, res = -2, high = 0, high_side = 0, first = 1;
    int plies = 4 + (int)(rng64() % 9);
    for (int ply = 0; ply < 260; ply++) {
      List l = {ms, 0};
      generate(&pos, &l);
      if (!l.n) {
        res = 1 - pos.side;
        break;
      }
      if (root_draw()) {
        res = -1;
        break;
      }
      Move mv;
      if (ply < plies) {
        mv = l.m[rng64() % (uint64_t)l.n];
      } else {
        stop_flag = 0;
        max_nodes = 0;
        soft_nodes = budget;
        start_ms = now_ms();
        tt_age = (tt_age + 1) & 63;
        prepare_root(S);
        iterate(S, 1, 40, 0);
        soft_nodes = 0;
        mv = S->rm[0].m;
        int sc = S->rm[0].prev;
        if (first && abs(sc) > 250) break; /* a decided opening */
        first = 0;
        if (!l.m[0].nc && !can_capture(&pos, 1 - pos.side) && abs(sc) < 5000 && n < 400) {
          uint16_t fe[100];
          int k = features(&pos, fe);
          uint8_t *r = buf[n];
          int16_t s16 = (int16_t)(sc > 3000 ? 3000 : sc < -3000 ? -3000 : sc), h = (int16_t)hand_eval(&pos);
          r[0] = (uint8_t)k;
          r[1] = (uint8_t)bucket_of(k);
          memcpy(r + 2, &s16, 2);
          r[5] = 1;
          memcpy(r + 6, fe, (size_t)k * 2);
          memcpy(r + 6 + 2 * k, &h, 2);
          side[n++] = pos.side;
        }
        int ws = sc > 0 ? pos.side : 1 - pos.side;
        if (abs(sc) > 1500 && (high == 0 || ws == high_side)) {
          high_side = ws;
          if (++high >= (abs(sc) > MATE_BOUND ? 2 : 10)) {
            res = ws;
            break;
          }
        } else {
          high = 0;
        }
        /* Now and then another move, for variety. */
        if (l.n > 1 && ply < 50 && rng64() % 24 == 0) mv = S->rm[rng64() % (uint64_t)(l.n < 4 ? l.n : 4)].m;
      }
      if (hist_len < 4096) hist[hist_len++] = pos.hash;
      Pos q;
      play(&pos, &mv, &q);
      pos = q;
    }
    if (res == -2) res = -1;
    games++;
    wdl[res == 0 ? 0 : res == -1 ? 1 : 2] += n > 0;
    for (int i = 0; i < n; i++) {
      buf[i][4] = (uint8_t)(int8_t)(res == -1 ? 0 : res == side[i] ? 1 : -1);
      fwrite(buf[i], 1, 8 + 2 * (size_t)buf[i][0], f);
    }
    written += n;
  }
  fclose(f);
  fprintf(stderr, "%s: %lld positions, %lld games, first +%lld =%lld -%lld\n", argv[0], written, games, wdl[0], wdl[1], wdl[2]);
  return 0;
}
