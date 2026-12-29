/* tests/runtime/at_rest.c: the three counts of the word of the threads are the numbers of the threads they name, and the list of the parked holds the workers asleep with nothing
   to do (src/main/runtime/core/agents.ll, "Who runs, who looks and who sleeps"), read when all threads are at rest. Linked with the tests of the threads and of the ranges, on a
   runtime whose words are seen (at_rest.sh). */
typedef long I;
extern volatile I rg_threads, rg_pool, rg_live, rg_jobs_active, rg_turns_count, rg_records, rg_parked[4];
extern I __rg_pal_clock_ns(I), __rg_pal_processors(void);
/* the words of a record: the next one, whether it is of a worker, the word a parked worker sleeps on, its place on the list of the parked */
enum { NEXT = 0, IS_WORKER = 12, CALLED = 128, PARKED_NEXT = 168 };
/* the words of a list: its first record, and how many lie on it */
enum { FIRST = 0, COUNT = 3 };
enum { LOW = 0xffffffff, THREADS = (1 << 20) - 1, LIMIT = 3000000000 };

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
static int same(const char *what, I said, I there, int say) {
  if (say) { put(said == there ? "      " : "  !!  "); put(what); put(": "); num(said); put(", there are "); num(there); put("\n"); }
  return said == there;
}
/* `own`: the threads the test started for itself. They run its work and are not counted in the word; they are awake */
static int counted(I own, int say) {
  I owed = -rg_pool, parked = 0, called = 0;
  for (I r = rg_parked[FIRST]; r; r = *(volatile I *)(r + PARKED_NEXT) & -2) { parked++; if (*(volatile int *)(r + CALLED)) called++; }
  int ok = same("processors free, of the word", -(owed >> 40), __rg_pal_processors() - 1, say);
  ok &= same("threads that look at the end of a range, of the word", owed >> 20 & THREADS, 0, say);
  ok &= same("workers that look, of the word", owed & THREADS, 0, say);
  ok &= same("workers, less those of the test", rg_threads - own, parked, say);
  ok &= same("how many the list of the parked says it holds", rg_parked[COUNT], parked, say);
  ok &= same("workers parked and called", called, 0, say);
  ok &= same("turns in the queue", rg_turns_count, 0, say);
  ok &= same("threads awake", rg_live & LOW, 1 + own, say);
  return ok & same("twice the turns that have not ended, and one while the end of the program waits", rg_jobs_active, 0, say);
}
/* how many records of workers there are: a span each, kept for the next thread when its own ends */
I rg_unit_spans(void) {
  I n = 0;
  for (I r = rg_records; r; r = *(volatile I *)(r + NEXT)) if (*(int *)(r + IS_WORKER)) n++;
  return n;
}
/* 1 once the threads are at rest and each count is right. A count goes right within the steps under way, and a wrong one stays wrong: so it is read again until
   it is right, for as long as nothing needs to come to rest; then the words are said, and it is 0 */
I rg_unit_rests(I own) {
  I nap[2] = {0, 20000};
  for (I t = __rg_pal_clock_ns(0); __rg_pal_clock_ns(0) - t < LIMIT; sys(35, (I)nap, 0, 0)) if (counted(own, 0)) return 1;
  counted(own, 1);
  return 0;
}
