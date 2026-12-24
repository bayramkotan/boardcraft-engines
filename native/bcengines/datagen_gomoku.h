/*
 * Self-play for the gomoku networks (compiled only with -DBC_DATAGEN):
 *   classics datagen gomoku|gomokustd <file> <seconds> <nodes a move> <seed>
 * The features are the shapes of gomoku.h (one entry for every empty point
 * with a shape), first the side to move's, then the other side's.
 */
static int datagen_gomoku(int std, const char *file, int seconds, int64_t budget, uint64_t seed) {
  FILE *f = fopen(file, "ab");
  int64_t end = now_ms() + (int64_t)seconds * 1000;
  rng_state ^= seed * 0x9E3779B97F4A7C15ULL + 12345;
  for (int i = 0; i < 10; i++) rng64();
  g_prepare(std);
  g_tables(8);
  static GBoard g;
  static uint8_t buf[GCELLS][8 + 2 * 256];
  static int side[GCELLS];
  long long written = 0, games = 0, wdl[3] = {0};
  infinite_go = 0;
  hard_ms = soft_ms = NO_LIMIT;
  while (now_ms() < end) {
    g_clear();
    g_setup(&g, std);
    int n = 0, res = -1, plies = 2 + (int)(rng64() % 6), first = 1;
    /* A few stones close to each other, anywhere but at the very edge. */
    int cr = 4 + (int)(rng64() % 7), cc = 4 + (int)(rng64() % 7);
    for (int i = 0; i < plies;) {
      int rr = cr + (int)(rng64() % 7) - 3, c2 = cc + (int)(rng64() % 7) - 3, s = rr * GN + c2;
      if (g.b[s]) continue;
      g_play(&g, s);
      i++;
    }
    while (g.stones < 200) {
      if (g.winner >= 0) {
        res = g.winner;
        break;
      }
      stop_flag = 0;
      max_nodes = budget;
      start_ms = now_ms();
      GLineOut l[8];
      int list[GCELLS], k = g_moves(&S->g, &g, 0, -1, list, 6);
      l[0] = (GLineOut){list[0], 0};
      int got = g_think(&S->g, &g, 1, 40, 0, l), mv = l[0].move, sc = got ? l[0].score : 0;
      max_nodes = 0;
      stop_flag = 0;
      if (first && abs(sc) > 700) break;
      first = 0;
      if (abs(sc) > GWIN_BOUND) {
        res = sc > 0 ? g.side : 1 - g.side;
        break;
      }
      int you = 1 - g.side;
      if (got && !g.count[you][GC_FIVE] && !g.count[g.side][GC_OPEN4]) {
        uint8_t *r = buf[n];
        uint16_t fe[256];
        int m = 0;
        for (int p = 0; p < 2; p++)
          for (int s = 0; s < GCELLS && m < 255; s++) {
            int x = g.combo[p ? you : g.side][s];
            if (!g.b[s] && x >= GF_FIRST) fe[m++] = (uint16_t)(p * GF_N + x);
          }
        int16_t s16 = (int16_t)(sc > 3000 ? 3000 : sc < -3000 ? -3000 : sc), h;
        int hv = g_by_hand(&g);
        h = (int16_t)(hv > 3000 ? 3000 : hv < -3000 ? -3000 : hv);
        r[0] = (uint8_t)m;
        r[1] = (uint8_t)g_bucket(&g);
        memcpy(r + 2, &s16, 2);
        r[5] = 1;
        memcpy(r + 6, fe, (size_t)m * 2);
        memcpy(r + 6 + 2 * m, &h, 2);
        side[n++] = g.side;
      }
      if (k > 1 && g.stones < 30 && rng64() % 14 == 0 && !g.count[you][GC_FIVE]) mv = list[rng64() % (uint64_t)k];
      g_play(&g, mv);
    }
    if (n) {
      games++;
      wdl[res == 0 ? 0 : res == 1 ? 2 : 1]++;
    }
    for (int i = 0; i < n; i++) {
      buf[i][4] = (uint8_t)(int8_t)(res < 0 ? 0 : res == side[i] ? 1 : -1);
      fwrite(buf[i], 1, 8 + 2 * (size_t)buf[i][0], f);
    }
    written += n;
  }
  fclose(f);
  fprintf(stderr, "%s: %lld positions, %lld games, first +%lld =%lld -%lld\n", file, written, games, wdl[0], wdl[1], wdl[2]);
  return 0;
}
