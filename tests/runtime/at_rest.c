/* tests/runtime/at_rest.c: each count of threads the runtime keeps is that of the threads in the states it names (src/main/runtime/core/agents.ll, "The states of a
   thread"), read when all threads are at rest. Linked with the tests of the threads and of the ranges, on a runtime whose counts are seen (at_rest.sh). */
typedef long I;
extern volatile I rg_threads, rg_idle, rg_looking, rg_processors_free, rg_live, rg_jobs_active, rg_records;
extern I __rg_pal_clock_ns(I), __rg_pal_processors(void);
/* the words of a record: the next one, whether it is of a worker, its state */
enum { NEXT = 0, IS_WORKER = 12, STATE = 128, STATES = 7 };
enum { ENDED, NOTHING_TO_DO, CALLED, STARTED, GIVEN, AT_WORK, LOOKS };
enum { LOW = 0xffffffff, LIMIT = 3000000000 };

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
/* `own`: the threads the test started for itself. They run its work and claim no run; they are awake, and in the state they were started in */
static int counted(I own, int say) {
  I in[STATES] = {0}, live = rg_live & LOW, free = rg_processors_free, ends = -free & LOW;
  for (I r = rg_records; r; r = *(volatile I *)(r + NEXT)) if (*(int *)(r + IS_WORKER)) in[*(volatile int *)(r + STATE)]++;
  int ok = same("workers called, at work or looking, at rest", in[CALLED] + in[AT_WORK] + in[LOOKS], 0, say);
  ok &= same("workers started or given a turn, at rest, less those of the test", in[STARTED] + in[GIVEN] - own, 0, say);
  ok &= same("rg_threads", rg_threads, in[NOTHING_TO_DO] + own, say);
  ok &= same("rg_idle", rg_idle, in[NOTHING_TO_DO], say);
  ok &= same("rg_looking", rg_looking, in[LOOKS], say);
  ok &= same("rg_processors_free, processors less threads that run", (free + ends) >> 32, __rg_pal_processors() - 1, say);
  ok &= same("rg_processors_free, threads that look at the end of a range", ends, 0, say);
  ok &= same("rg_live", live, 1 + own, say);
  return ok & same("rg_jobs_active", rg_jobs_active, 0, say);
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
