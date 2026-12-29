/* tests/runtime/heap.c: the memory manager alone (src/main/runtime/core/heap.ll), linked with the runtime of Linux and no program of the compiler.
   What a thread holds is read from its own count; that the count is what the system counts is what the cases of TS-VM-005 say.
   H1 after a peak of blocks of 1 MiB let go, a round that takes and lets go one of them holds a chunk: what is cut from a stretch and
      joined to it again in each round does not keep the stretch (FR-VM-005 AC-12, FINDINGS E929)
   H2 a large block and as much in small ones, by turns: once each was made, no round asks for a page or gives one back (AC-18)
   H3 records let go and a rest, at three sizes by turns: the slot holds a chunk each time, the run it cuts from counted in it (AC-2, E930)
   H4 blocks of five kinds of sizes taken and let go at random: each holds what was written; and the free stretches, their order,
      their rings and the sums of each unit agree at every look
   H5 a thread that frees a large block of another, held when it has read whether that one rests, while the rest begins: the pages of the block
      go back to the system, and do not wait with the block for the owner to wake
   Run: sh tests/runtime/run-heap.sh */
typedef long I;
extern I rg_alloc(I), rg_slot(void), *rg_rec_held(I), *rg_rec_hot(I), *rg_rec_oldest(I), *rg_rec_newest(I);
extern void rg_free(I), rg_heap_rest(void), rg_heap_wake(void), rg_heap_enter(void);
extern I rg_thread_start(I, I);

/* the table of a slot, as heap.ll says: its rings of free stretches and the three rows of what is free of each unit, in words */
enum { FIRST = 18, UNITS = 35, RINGS = 17 * 72 + 128 + 2 * 92, AMOUNTS = RINGS + UNITS * UNITS + UNITS, CHUNK = 4 << 20 };
/* the words of a free stretch */
enum { WHAT = 0, OLDER = 1, YOUNGER = 2, BEFORE = 3, AFTER = 4, AGE = 5, UNIT = 6 };
#define WORD(r, k) (((I *)(r))[k])
#define CLASS(r) (WORD(r, WHAT) & 63)
#define SIZE(c) (1L << ((c) - 5))

static I sys(I n, I a, I b, I c) {
  I r;
  __asm__ volatile("syscall" : "=a"(r) : "a"(n), "D"(a), "S"(b), "d"(c) : "rcx", "r11", "memory");
  return r;
}
static void put(const char *s) { I n = 0; while (s[n]) n++; sys(1, 1, (I)s, n); }
static void num(I v) {
  char b[24]; int i = 23; b[i] = 0;
  if (v < 0) { put("-"); v = -v; }
  do { b[--i] = '0' + v % 10; v /= 10; } while (v);
  put(b + i);
}
/* The first thread that finds a fault says it, whole, and ends the program; another that finds one meanwhile stops there */
static volatile I fault_said;
static void must(int ok, const char *what, I a, I b) {
  if (ok) return;
  while (__atomic_exchange_n(&fault_said, 1, 5)) sys(24, 0, 0, 0);
  put("FAIL  "); put(what); put(": "); num(a); put(" "); num(b); put("\n"); sys(231, 1, 0, 0);
}
/* the pages the system gave the process so far, small or large: word 10 of the line. The words are counted from the bracket that ends the name (word 2) */
static I faults(void) {
  char b[512]; I f = sys(2, (I) "/proc/self/stat", 0, 0), n = sys(0, f, (I)b, 511), i = 0, v = 0;
  sys(3, f, 0, 0); must(n > 0, "the state of the process", n, 0);
  while (b[i] != ')') i++;
  for (int k = 0; k < 8; i++) k += b[i] == ' ';
  while (b[i] != ' ') v = v * 10 + b[i++] - '0';
  return v;
}

static I one(I n) { I p = rg_alloc(n); for (I i = 0; i < n; i += 4096) ((volatile char *)p)[i] = 1; return p; }
static I hold[600000];
static void peak(I m, I n) { for (I i = 0; i < m; i++) hold[i] = one(n); for (I i = 0; i < m; i++) rg_free(hold[i]); }
static I held(void) { return *rg_rec_held(rg_slot()); }

static void h1(void) {
  for (I m = 100; m <= 400; m *= 4) {
    peak(m, (1L << 20) + 24);
    for (I i = 0; i < 8 * m; i++) rg_free(one((1L << 20) + 24));
    must(held() <= CHUNK, "H1 bytes held after a peak of so many blocks and rounds of one", held(), m);
  }
  put("ok    H1 a round of one block after a peak holds a chunk\n");
}
static void h2(void) {
  for (I size = 1L << 23; size <= 1L << 25; size *= 4) {
    I asked = 0, had = 0;
    for (I t = 1; t <= 16; t++) {
      rg_free(one(size - 64)); peak(size / 64, 40);
      if (t == 3) { asked = faults(); had = held(); }
      if (t > 3) must(held() == had, "H2 bytes held in a later round, and in the third", held(), had);
    }
    must(faults() - asked <= 2, "H2 pages asked by thirteen rounds of a block of", faults() - asked, size);
  }
  put("ok    H2 two sizes by turns ask for nothing\n");
}
static void h3(void) {
  for (I t = 0; t < 24; t++) {
    peak(200000 * (1 + t % 3), 48); rg_heap_rest(); rg_heap_wake();
    must(held() <= CHUNK, "H3 bytes held after records let go and a rest, round", held(), t);
  }
  put("ok    H3 records let go leave a chunk\n");
}

static I seed = 88172645463325252;
static I rnd(I n) { seed ^= seed << 13; seed ^= (I)((unsigned long)seed >> 7); seed ^= seed << 17; return (seed & 0x7fffffffffffffff) % n; }
enum { LIVE = 3000 };
static I at[LIVE], len[LIVE], mark[LIVE];

/* the free stretches of the slot, read in their order and by their rings, against its sums */
static void account(void) {
  I s = rg_slot(), *t = (I *)*rg_rec_hot(s), of[UNITS], back = 0, age = -1, sum = 0, inrings = 0;
  for (int u = 0; u < UNITS; u++) of[u] = 0;
  for (I r = *rg_rec_oldest(s); r; back = r, r = WORD(r, AFTER)) {
    I c = CLASS(r);
    must((WORD(r, WHAT) & 512) && WORD(r, WHAT) >> 16 == s, "a stretch in the order is free and of its slot", WORD(r, WHAT), r);
    must((r & (SIZE(c) - 1)) == 0, "a stretch lies at a multiple of its size", r, c);
    must(WORD(r, BEFORE) == back, "the one before", WORD(r, BEFORE), back);
    must(WORD(r, AGE) >= age, "the order is by age", WORD(r, AGE), age);
    age = WORD(r, AGE); sum += SIZE(c); of[WORD(r, UNIT) - FIRST] += SIZE(c);
  }
  must(*rg_rec_newest(s) == back, "the newest", *rg_rec_newest(s), back);
  must(sum <= held(), "what is free is held", sum, held());
  for (int u = 0; u < UNITS; u++) {
    I now = t[AMOUNTS + u], older = t[AMOUNTS + UNITS + u], younger = t[AMOUNTS + 2 * UNITS + u];
    must(now == of[u], "what is free of a unit", now, of[u]);
    must(0 <= older && older <= younger && younger <= now, "the least of the older period, of the younger, and what is free", older, younger);
    for (int c = 0; c < UNITS; c++) {
      I youngest = t[RINGS + c * UNITS + u], r = youngest, last = -1;
      if (r) do {
        r = WORD(r, YOUNGER);
        must(CLASS(r) == c + FIRST && WORD(r, UNIT) == u + FIRST, "a ring is of one size and one unit", CLASS(r), WORD(r, UNIT));
        must(WORD(r, AGE) >= last, "a ring is by age", WORD(r, AGE), last);
        last = WORD(r, AGE); inrings += SIZE(c + FIRST);
      } while (r != youngest);
    }
  }
  must(inrings == sum, "every free stretch is in a ring", inrings, sum);
}
static I some(I kind) {
  switch (kind) {
    case 0: return 8 + rnd(200);
    case 1: return 1L << (3 + rnd(18));
    case 2: return 8 + rnd(300000);
    case 3: return 8 + rnd(4000);
    default: return (1L << 16) + rnd(1L << 20);
  }
}
static void h4(I turns, I rests) {
  for (I i = 0; i < turns; i++) {
    I kind = i / (turns / 15) % 5, k = rnd(LIVE);
    if (at[k]) {
      I *p = (I *)at[k];
      for (I j = 0; j < len[k]; j += 1 + len[k] / 7) must(p[j] == (mark[k] ^ j), "H4 what a block holds", k, j);
      must(p[len[k] - 1] == (mark[k] ^ (len[k] - 1)), "H4 the end of a block", k, len[k]);
      rg_free(at[k]); at[k] = 0;
    }
    if (kind != 4 || rnd(8) == 0) {
      I n = (some(kind) + 7) / 8, *p = (I *)rg_alloc(8 * n);
      at[k] = (I)p; len[k] = n; mark[k] = rnd(1L << 62);
      for (I j = 0; j < n; j += 1 + n / 7) p[j] = mark[k] ^ j;
      p[n - 1] = mark[k] ^ (n - 1);
    }
    if (i % 997 == 0) account();
    if (rests && rnd(20000) == 0) { rg_heap_rest(); rg_heap_wake(); account(); }
  }
  for (I k = 0; k < LIVE; k++) if (at[k]) { rg_free(at[k]); at[k] = 0; }
  rg_heap_rest(); rg_heap_wake(); account();
  must(held() <= CHUNK, "H4 bytes held when all is let go", held(), turns);
}

/* ── H5 ── */
static volatile int pushes, reads, goes, freed;
static void waits(volatile int *what, int is) { while (*what < is) sys(202, (I)what, 0, *what); }
static void tells(volatile int *what, int is) { __atomic_store_n(what, is, 5); sys(202, (I)what, 1, 1 << 30); }
/* `run-heap.sh` calls it from the copy of `rg_remote_push`, after the word of the owner was read */
void unit_pushes(void) {
  int one = 1;
  if (!__atomic_compare_exchange_n(&pushes, &one, 0, 0, 5, 5)) return;
  tells(&reads, reads + 1); waits(&goes, reads);
}
static void other(I none) {
  (void)none; rg_heap_enter();
  for (int k = 0;; k++) { waits(&freed, 2 * k + 1); rg_free(hold[0]); tells(&freed, 2 * k + 2); }
}
/* the pages of n bytes from p that are in memory */
static I there(I p, I n) {
  static char in[1 << 14]; I c = 0, m = n >> 12;
  must(sys(27, p & -4096, n, (I)in) == 0, "H5 the pages of a block", p, n);
  for (I i = 0; i < m; i++) c += in[i] & 1;
  return c;
}
static void h5(void) {
  rg_thread_start((I)other, 0);
  for (int k = 0; k < 32; k++) {
    I n = (1L << 20) << k % 4, p = hold[0] = one(n + 24);
    pushes = 1; tells(&freed, 2 * k + 1); waits(&reads, k + 1);
    rg_heap_rest(); tells(&goes, k + 1); waits(&freed, 2 * k + 2);
    must(there(p, n) <= 2, "H5 pages of a block still in memory while its owner rests, and its bytes", there(p, n), n);
    rg_heap_wake();
  }
  put("ok    H5 a block freed while its owner begins to rest goes back: 32 blocks of 1 to 8 MiB\n");
}

I rg_program_main(void) {
  for (I i = 0; i < 600000; i += 512) hold[i] = 0;
  h1(); h2(); h3();
  h4(1500000, 1); h4(3000000, 0);
  put("ok    H4 blocks at random hold what was written, and the account agrees\n");
  h5();
  return 0;
}
