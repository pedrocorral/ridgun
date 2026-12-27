/* tests/runtime/ranges.c: the ranges of parallel work alone (src/main/runtime/core/ranges.ll, 16 R15), linked with the runtime of Linux and no program of
   the compiler. What the library does over the entries (`shared`, `parts`, `places` of the prelude) is written here in C, line for line.
   R1 every place of a range is done once: at the lengths 0, 1, 2, 3 and at 2^k and 2^k + 1, with places that cost nothing and places that cost
      about what a worker takes to come, and whatever places its thread gives back
   R2 a thread and a worker at the last one, two or three places of a range, many rounds, the pieces timed so that they meet: every place once
   R3 a place that offers a range of its own, three deep: every place once
   R4 a place that waits for what a later one of the same range sends, from two places to 65: the range ends
   R5 the last thread to go to sleep looks through the ranges while a worker takes a place, offers a range and goes to sleep again: the program is not
      stopped. The two readings are held apart by the hooks run-ranges.sh puts into a copy of the runtime
   R6 what a range costs when nobody comes for it, in ns, at two lengths: said, not judged
   R7 a value each place of a range holds and lets go, two to four of them at one moment: it goes once, with the last of them
   R8 a worker that has looked its last time and is about to sleep, held there while a range is offered whose first place does not end before another thread
      has begun the second: once between its last look and the word that says nobody looks, once between that word and the sleep. It comes
   R9 a holder more made just before the first lets go, and the two let go by two threads: one after the other, and with either of them held between the
      reading of the count and its step while the other lets go. The value stands until both have, and goes once
   R10 the thread that ends the last take of a range, held as soon as the take is off the list of the range, while the thread of the range ends it and gives its memory back,
      which nobody may read from then on: the held thread goes on and reads none of it
   R11 two processors: while the thread of a range looks, at its end, for what the taker offers, a processor is free by the word the taker is told by; the taker gives
      back what it has not begun, and the thread of the range does some of it
   R12 a worker called that does not come, held before it says that it looks: once the time of an answer has passed, the next range offered has another worker
   R13 the one worker with nothing to do is about to end, held there, or before the step by which it ends, while places that wait for each other need one more than
      all the others: another thread is started, or that one is called and does not end
   R14 one worker more than may have nothing to do, and two that have both read that count, held there: one ends and no more
   R15 a worker that says that it looks is counted among those that look: no thread finds it neither on its way nor looking
   R16 a worker given a turn just after it said that it looks, held there until it has it: it is counted no more among those that look, so the next range
      offered has a worker
   R17 a thread started with a turn says so from its start, so nobody who offers places counts on it
   and at the end no function is held by any range. After each part the threads come to rest, and each count of threads is that of the threads in the states
   it names (at_rest.c): a thread left in a count fails the part that left it.
   Run: sh tests/runtime/run-ranges.sh */
typedef long I;
typedef volatile I V;
extern I rg_alloc(I), rg_clone(I), rg_drop(I), rg_free_word(I);
extern I rg_range_offered(I, I, I, I), rg_part_taken(I), rg_rest_given_back(I, I), rg_range_ended(I), rg_asked_word(I);
extern I rg_repr_part_first_offset(void), rg_repr_part_end_offset(void);
extern I rg_pra_queue_made(void), rg_pra_queue_put(I, I), rg_pra_queue_taken(I);
extern I rg_live_total(void);
extern I rg_start(I);
extern I rg_unit_rests(I);
extern I __rg_pal_clock_ns(I), __rg_pal_processors(void);

enum { NO = 2, YES = 6, FUNCTION = 6, HELD = 1 << 20, MOST = 1 << 16 };
#define INT(n) (((n) << 1) | 1)
#define OF(v) ((v) >> 1)
#define WORD(r, o) (*(I *)((r) + (o)))
#define TOLD(w) (*(V *)((w) - 1) > 0)

static I sys(I n, I a, I b, I c) {
  I r;
  __asm__ volatile("syscall" : "=a"(r) : "a"(n), "D"(a), "S"(b), "d"(c) : "rcx", "r11", "memory");
  return r;
}
static I sys4(I n, I a, I b, I c, I d) {
  I r; register I r10 __asm__("r10") = d;
  __asm__ volatile("syscall" : "=a"(r) : "a"(n), "D"(a), "S"(b), "d"(c), "r"(r10) : "rcx", "r11", "memory");
  return r;
}
static void put(const char *s) { I n = 0; while (s[n]) n++; sys(1, 1, (I)s, n); }
static void num(I v) {
  char b[24]; int i = 23; b[i] = 0;
  if (v < 0) { put("-"); v = -v; }
  do { b[--i] = '0' + v % 10; v /= 10; } while (v);
  put(b + i);
}
static void must(int ok, const char *what, I a, I b) {
  if (ok) return;
  put("FAIL  "); put(what); put(": "); num(a); put(" "); num(b); put("\n"); sys(231, 1, 0, 0);
}
static I now(void) { return __rg_pal_clock_ns(0); }
static void spin(I ns) { if (ns) for (I t = now(); now() - t < ns;) __asm__ volatile("pause"); }

/* A function value of the program: its count, its kind with how many values it holds, its code, those values. The code of a program is called by `tailcc`:
   whoever is called takes the place of its arguments off the stack, which is never less than a word. So the code of each is `program_code`, which calls
   the function in C that lies after the values, where nothing of the runtime reads. */
typedef I (*Code)(I, I, I);
extern char program_code[];
__asm__(".text\nprogram_code:\n  call *32(%rdi)\n  ret $8\n");
static I function(Code code, I a, I b) {
  I *p = (I *)rg_alloc(48);
  p[0] = HELD; p[1] = FUNCTION | 2 << 8; p[2] = (I)program_code; p[3] = INT(a); p[4] = INT(b); p[5] = (I)code;
  return (I)(p + 1);
}
#define PART(f, k) OF(((I *)(f))[2 + (k)])
static void ends(I f, const char *what) { must(((I *)f)[-1] == HELD, what, ((I *)f)[-1], HELD); }

/* ── The library, in C ── */
typedef void (*Piece)(I f, I i);
static void parts(I r, I f, Piece piece) {
  while (rg_part_taken(r) == YES) {
    I b = WORD(r, rg_repr_part_end_offset()), w = rg_asked_word(r);
    for (I a = WORD(r, rg_repr_part_first_offset()); a < b; a++) {
      if (a + 1 < b && TOLD(w)) { rg_rest_given_back(r, INT(a)); break; }
      piece(f, a);
    }
  }
}
static void shared(I lo, I hi, I waits, I f, Piece piece) {
  I r = rg_range_offered(INT(lo), INT(hi), waits, rg_clone(f));
  parts(r, f, piece);
  rg_range_ended(r);
  rg_drop(r);
}
static void pieces(I lo, I hi, I waits, I f, Piece piece) {
  I w = rg_free_word(waits);
  for (I a = lo; a < hi; a++) {
    if (a + 1 < hi && TOLD(w)) { shared(a, hi, waits, f, piece); return; }
    piece(f, a);
  }
}

/* ── R1, R2: every place once ── */
static V seen[MOST + 2];
static I first_thread_id; static V by_others;
static I thread_id(void) { return sys(186, 0, 0, 0); }
static void once(I f, I i) { __atomic_add_fetch(&seen[i], 1, 5); spin(PART(f, 1)); }
static void counted(I f, I i) { if (thread_id() != first_thread_id) __atomic_add_fetch(&by_others, 1, 5); once(f, i); }
static I run_once(I f, I a, I b) { pieces(OF(a), OF(b), NO, f, once); return 0; }
static I run_counted(I f, I a, I b) { pieces(OF(a), OF(b), NO, f, counted); return 0; }
static void all_once(const char *what, I n, I round) {
  for (I i = 0; i < n; i++) { must(seen[i] == 1, what, n, round); seen[i] = 0; }
  must(seen[n] == 0, "a place past the end", n, round);
}
static void r1(void) {
  I light = function(run_once, 0, 0), some = function(run_once, 0, 3000);
  for (I n = 0; n <= 3; n++) for (I k = 0; k < 3000; k++) {
    shared(0, n, k & 1 ? YES : NO, light, once); all_once("R1 a place not done once: length and round", n, k);
    pieces(0, n, NO, light, once); all_once("R1 a place not done once by pieces: length and round", n, k);
  }
  for (I n = 4; n <= MOST; n *= 2) for (I m = n; m <= n + 1 && m <= MOST; m++) for (I k = 0; k < 1 + MOST / n; k++) {
    shared(0, m, NO, light, once); all_once("R1 a place not done once: length and round", m, k);
    if (n <= 1024 && k < 40) { shared(0, m, k & 1 ? YES : NO, some, once); all_once("R1 a place that costs, not done once: length and round", m, k); }
  }
  ends(light, "R1 a function still held"); ends(some, "R1 a function still held");
  put("ok    R1 every place of a range once, 0 to 65536 places\n");
}
static void meeting(I n, I k) {
  I ns = 200 + (k * 37) % 2600, f = function(run_counted, 0, ns);
  shared(0, n, NO, f, counted); all_once("R2 a place not done once: length and round", n, k);
  ends(f, "R2 a function still held");
  ((I *)f)[-1] = 1; rg_drop(f);
}
/* 180000 ranges, and more until another thread did 1000 places: how many that takes says how busy the processors are, and is no fault. In 40 s it comes. */
static void r2(I processors) {
  I made = 180000, begun = now();
  for (I n = 1; n <= 3; n++) for (I k = 0; k < 60000; k++) meeting(n, k);
  for (; processors > 1 && by_others < 1000 && now() - begun < 40000000000; made++) meeting(3, made);
  must(processors < 2 || by_others >= 1000, "R2 places another thread did, so the two met: at least 1000", by_others, processors);
  put("ok    R2 a thread and a worker at the last places, "); num(made); put(" ranges: other threads did "); num(by_others); put(" places\n");
}

/* ── R3: ranges of places that are ranges ── */
static void deep(I f, I i);
static I run_deep(I f, I a, I b) { pieces(OF(a), OF(b), NO, f, deep); return 0; }
static void deep(I f, I i) {
  I level = PART(f, 1), at = PART(f, 0) * 12 + i;
  if (level == 0) { __atomic_add_fetch(&seen[at], 1, 5); spin(100); return; }
  I g = function(run_deep, at, level - 1);
  shared(0, 12, at & 1 ? YES : NO, g, deep);
  ends(g, "R3 a function still held");
  ((I *)g)[-1] = 1; rg_drop(g);
}
static void r3(void) {
  I f = function(run_deep, 0, 2);
  for (I k = 0; k < 400; k++) { shared(0, 12, NO, f, deep); all_once("R3 a place not done once: places and round", 1728, k); }
  ends(f, "R3 a function still held");
  put("ok    R3 a range in each place, three deep: every place once\n");
}

/* ── R4: a place that waits for a later one ── */
static I queue;
static void waiting(I f, I i) {
  I n = PART(f, 0), every = PART(f, 1);
  once(f, i);
  if (i == n - 1) for (I k = 0; k < (every ? n - 1 : 1); k++) rg_pra_queue_put(INT(k), queue);
  else if (every || i == 0) rg_drop(rg_pra_queue_taken(queue));
}
static I run_waiting(I f, I a, I b) { pieces(OF(a), OF(b), YES, f, waiting); return 0; }
static void r4(void) {
  static const I lengths[] = {2, 3, 5, 8, 17, 65};
  for (I j = 0; j < 6; j++) for (I every = 0; every < 2; every++) for (I k = 0; k < 300; k++) {
    I n = lengths[j], f = function(run_waiting, n, every);
    pieces(0, n, YES, f, waiting); all_once("R4 a place not done once: length and round", n, k);
    ends(f, "R4 a function still held");
    ((I *)f)[-1] = 1; rg_drop(f);
  }
  put("ok    R4 places that wait for what the last of them sends: the range ends\n");
}

/* ── R5: between the two readings of the last thread to sleep ── */
enum { IDLE, ASLEEP, BEGUN, READ, AGAIN };
static V stage, forced, hold; static I inner;
/* who waits here sleeps meanwhile, so that on one processor the others run */
static int slept_until(V *what, I at_least, I ns) { I nap[2] = {0, 20000}; for (I t = now(); *what < at_least; sys(35, (I)nap, 0, 0)) if (now() - t > ns) return 0; return 1; }
static int until(I s, I ns) { return slept_until(&stage, s, ns); }
/* before the ranges are read, and after: `run-ranges.sh` calls them from the copy of `rg_none_awake` */
void unit_before(void) {
  if (!hold) return;
  if (thread_id() == first_thread_id) { stage = ASLEEP; until(BEGUN, 3000000); }
  else if (stage == READ) stage = AGAIN;
}
void unit_after(void) {
  if (hold && thread_id() == first_thread_id && stage == BEGUN) { stage = READ; if (until(AGAIN, 3000000)) forced++; }
}
static void within(I f, I i) {
  (void)f;
  if (i == 0) rg_drop(rg_pra_queue_taken(inner));
  else { rg_pra_queue_put(INT(1), queue); rg_pra_queue_put(INT(1), inner); }
}
static I run_within(I f, I a, I b) { pieces(OF(a), OF(b), YES, f, within); return 0; }
static void between(I f, I i) {
  (void)f;
  if (i == 0) { rg_drop(rg_pra_queue_taken(queue)); return; }
  if (stage == ASLEEP) { stage = BEGUN; until(READ, 3000000); }
  I g = function(run_within, 0, 0);
  pieces(0, 2, YES, g, within);
  ends(g, "R5 a function still held");
  ((I *)g)[-1] = 1; rg_drop(g);
}
static I run_between(I f, I a, I b) { pieces(OF(a), OF(b), YES, f, between); return 0; }
static void r5(I processors) {
  I f = function(run_between, 0, 0);
  hold = 1;
  for (I t = now(); forced < 50 && now() - t < 2000000000;) { stage = IDLE; pieces(0, 2, YES, f, between); }
  hold = 0;
  ends(f, "R5 a function still held");
  must(processors < 2 || forced > 0, "R5 rounds in which a worker took, offered and slept between the two readings", forced, processors);
  put("ok    R5 the last thread to sleep reads twice: "); num(forced); put(" rounds with a worker between\n");
}

/* ── R6: a range nobody comes for ── */
static V done;
static void nothing(I f, I i) { (void)f; done += i; }
static I run_nothing(I f, I a, I b) { pieces(OF(a), OF(b), NO, f, nothing); return 0; }
static I middle(I n, I waits, I f) {
  I t[9];
  for (I j = 0; j < 9; j++) { I t0 = now(); for (I k = 0; k < 20000; k++) shared(0, n, waits, f, nothing); t[j] = (now() - t0) / 20000; }
  for (I a = 0; a < 9; a++) for (I b = a + 1; b < 9; b++) if (t[b] < t[a]) { I x = t[a]; t[a] = t[b]; t[b] = x; }
  return t[4];
}
static void r6(void) {
  I f = function(run_nothing, 0, 0);
  put("      a range offered, ns: 8 places "); num(middle(8, NO, f)); put(", 64 places "); num(middle(64, NO, f));
  put("; that may wait: 8 places "); num(middle(8, YES, f)); put(", 64 places "); num(middle(64, YES, f)); put("\n");
}

/* ── R7: the last holders of a value ── */
static V given;
static void let_go(I f, I i) { (void)i; spin(PART(f, 1)); rg_drop(given); }
static I run_let_go(I f, I a, I b) { pieces(OF(a), OF(b), NO, f, let_go); return 0; }
static void r7(void) {
  I f = function(run_let_go, 0, 700), live = rg_live_total(), rounds = 0;
  for (I n = 2; n <= 4; n++) for (I k = 0; k < 40000; k++, rounds++) {
    given = function(run_nothing, 0, 0); ((I *)given)[-1] = n;
    shared(0, n, NO, f, let_go);
  }
  ends(f, "R7 a function still held");
  must(live - rg_live_total() == rounds, "R7 values let go, and how many there were", live - rg_live_total(), rounds);
  put("ok    R7 a value goes once, with the last of the places that hold it\n");
}

/* ── R8: a range offered as a worker goes to sleep ── */
enum { NOWHERE, LOOKED, SLEEPS };
enum { CLOSED, OPEN, CAUGHT, OFFERED };
static V gap, at_gap, begun_by_other, caught;
static void held_at(I where) {
  I open = OPEN;
  if (gap == where && __atomic_compare_exchange_n(&at_gap, &open, CAUGHT, 0, 5, 5)) for (I t = now(); at_gap != OFFERED && now() - t < 100000000;);
}
/* `run-ranges.sh` calls them from the copy of `rg_worker_main`: when a look ended with nothing, and before the sleep */
void unit_looked(void) { held_at(LOOKED); }
void unit_sleeps(void) { held_at(SLEEPS); }
static void met(I f, I i) {
  if (i) { begun_by_other = 1; return; }
  if (PART(f, 0)) at_gap = OFFERED;
  for (I t = now(); !begun_by_other;) if (now() - t > 1000000000) must(0, "R8 a range offered as a worker goes to sleep, and nobody came: where, and round", gap, PART(f, 1));
}
static I run_met(I f, I a, I b) { pieces(OF(a), OF(b), YES, f, met); return 0; }
static void meet(I offered, I k) {
  I f = function(run_met, offered, k);
  begun_by_other = 0; shared(0, 2, YES, f, met);
  ends(f, "R8 a function still held");
  ((I *)f)[-1] = 1; rg_drop(f);
}
static void r8(I processors) {
  if (processors < 2) { put("not run  R8: one processor, so no worker is called\n"); return; }
  for (I where = LOOKED; where <= SLEEPS; where++) {
    caught = 0;
    for (I k = 0; k < 5000 && caught < 50; k++) {
      gap = where; at_gap = OPEN;
      meet(0, k);
      for (I t = now(); at_gap != CAUGHT && now() - t < 2000000;);
      if (at_gap == CAUGHT) { caught++; meet(1, k); }
      at_gap = CLOSED; gap = NOWHERE;
    }
    must(caught == 50, "R8 rounds with a worker held as it goes to sleep: where, and how many", where, caught);
  }
  put("ok    R8 a range offered as a worker goes to sleep has a worker: 50 rounds before nobody looks, 50 after\n");
}

/* ── R9: two holders let a value go ── */
/* The order that breaks a count which is no locked one: a thread reads two holders, the other thread lets go, and the first writes the count worked out from
   what it had read. `run-ranges.sh` calls `unit_count_read` from the copy of `rg_rc_dec`, between the reading of a count and what is done by it: there a
   thread is held until the other has let go. A count read as one has no such order: who reads it holds the value alone, and nobody can come to hold it but through it. */
enum { APART, FIRST_HELD, SECOND_HELD };
static V second, cell, held_thread, stood, other_gone;
void unit_count_read(I a) {
  if (!held_thread || a != cell || thread_id() != held_thread) return;
  stood = 1;
  for (I t = now(); !other_gone;) if (now() - t > 1000000000) must(0, "R9 a thread held between the reading of a count and its step, and the other did not let go", a, 0);
}
static void two_holders(I f, I i) {
  I way = PART(f, 0);
  if (i == 0) second = rg_clone(given);
  for (I t = now(); !second;) if (now() - t > 1000000000) must(0, "R9 a second holder: none made in round", PART(f, 1), way);
  I mine = second;
  must(PART(mine, 0) == 77, "R9 a value read by one of its two holders", PART(mine, 0), 77);
  if (way == i + 1) { cell = mine - 8; held_thread = thread_id(); rg_drop(mine); held_thread = 0; must(stood == 1, "R9 the count was not read where a thread is held", way, stood); return; }
  if (way != APART) for (I t = now(); !stood;) if (now() - t > 1000000000) must(0, "R9 the other holder never read the count: round, and which is held", PART(f, 1), way);
  if (way == APART && i == 1) {
    for (I t = now(); !other_gone;) if (now() - t > 1000000000) must(0, "R9 the first holder did not let go in round", PART(f, 1), way);
    must(((I *)mine)[-1] == 1 && PART(mine, 0) == 77, "R9 the holders left of a value with two, once the first let go", ((I *)mine)[-1], 1);
  }
  rg_drop(mine); other_gone = 1;
}
static I run_two(I f, I a, I b) { pieces(OF(a), OF(b), YES, f, two_holders); return 0; }
static void r9(I processors) {
  I live = rg_live_total(), gone = 0;
  for (I way = APART; way <= (processors < 2 ? APART : SECOND_HELD); way++)
    for (I k = 0; k < 2000; k++) {
      I f = function(run_two, way, k);
      given = function(run_nothing, 77, 0); ((I *)given)[-1] = 1;
      second = 0; stood = 0; other_gone = 0;
      shared(0, 2, YES, f, two_holders);
      ends(f, "R9 a function still held");
      ((I *)f)[-1] = 1; rg_drop(f); gone += 2;
      must(live - rg_live_total() == gone, "R9 a value with two holders let go by both and still there, or gone twice: which is held, and round", way, k);
    }
  put(processors < 2 ? "ok    R9 a value of one holder that had two stands until both let go, one after the other\n"
                     : "ok    R9 a value of one holder that had two stands until both let go: apart, and with either held between the reading of the count and its step\n");
}

static int comes(V *what, I at_least, I ns) { for (I t = now(); *what < at_least;) if (now() - t > ns) return 0; return 1; }
static void gone_function(I f, const char *what) { ends(f, what); ((I *)f)[-1] = 1; rg_drop(f); }

/* ── R10: nothing of a range is read once its last take is off its list ── */
enum { PAGE = 4096, SECOND = 1000000000 };
enum { FREE_TO_GO, WANTED, OFF_LIST, LET_GO };
static V last_take, parts_over, memory_gone;
/* `run-ranges.sh` calls them from the copy of `rg_take_ended`: when the take is off the list, and when the lock is let go */
void unit_take_off(void) { if (last_take == WANTED && thread_id() != first_thread_id) { last_take = OFF_LIST; comes(&memory_gone, 1, SECOND); } }
void unit_take_let(void) { if (last_take == OFF_LIST && thread_id() != first_thread_id) last_take = LET_GO; }
static void a_read(int s) { (void)s; must(0, "R10 the thread that ended the last take read the range after its memory was given back: length of a page", PAGE, 0); }
static void taken_last(I f, I i) {
  (void)f;
  if (i) { begun_by_other = 1; comes(&parts_over, 1, SECOND); return; }
  must(comes(&begun_by_other, 1, SECOND), "R10 nobody came for the second place", i, 0);
}
static I run_taken_last(I f, I a, I b) { pieces(OF(a), OF(b), YES, f, taken_last); return 0; }
static void r10(I processors) {
  if (processors < 2) { put("not run  R10: one processor, so no take is held\n"); return; }
  I act[4] = {(I)a_read, 0x04000000, (I)a_read, 0}, was[4];
  sys4(13, 11, (I)act, (I)was, 8);
  for (I k = 0; k < 200; k++) {
    I f = function(run_taken_last, 0, k);
    begun_by_other = 0; parts_over = 0; memory_gone = 0; last_take = WANTED;
    I r = rg_range_offered(INT(0), INT(2), YES, rg_clone(f));
    parts(r, f, taken_last); parts_over = 1;
    must(comes(&last_take, OFF_LIST, SECOND), "R10 the last take was not ended in round", k, last_take);
    rg_range_ended(r); rg_drop(r);
    I page = r & -PAGE;
    must(sys(10, page, PAGE, 0) == 0, "R10 a page is not closed: round", k, page);
    memory_gone = 1;
    int let = comes(&last_take, LET_GO, SECOND);
    must(sys(10, page, PAGE, 3) == 0, "R10 a page is not opened: round", k, page);
    must(let, "R10 the thread that ended the last take did not go on: round", k, last_take);
    last_take = FREE_TO_GO;
    gone_function(f, "R10 a function still held");
  }
  sys4(13, 11, (I)was, 0, 8);
  put("ok    R10 nothing of a range is read once its last take is off its list: 200 rounds with its memory closed\n");
}

/* ── R11: who looks at the end of its range is no thread that runs ── */
static V watched, end_looks, word_read, first_did;
/* `run-ranges.sh` calls it from the copy of `rg_range_ended`, at each turn of the look */
void unit_end_looks(void) { if (watched && thread_id() == first_thread_id) { end_looks = 1; comes(&word_read, 1, SECOND); } }
static void given_back(I f, I i) {
  int mine = thread_id() == first_thread_id;
  if (i == 0) must(comes(&begun_by_other, 1, SECOND), "R11 nobody came for the upper half: round", PART(f, 1), 0);
  if (i >= 4 && mine) first_did = 1;
  if (i == 4) {
    begun_by_other = 1;
    must(comes(&end_looks, 1, SECOND), "R11 the thread of the range did not look at its end: round", PART(f, 1), 0);
    I w = rg_free_word(NO);
    must(TOLD(w), "R11 a thread that looks at the end of its range is counted as one that runs: the word of the processors free, and round", *(V *)(w - 1), PART(f, 1));
    word_read = 1;
  }
  if (i == 5 && !mine) must(comes(&first_did, 1, SECOND), "R11 the thread of the range did nothing of what the taker gave back: round", PART(f, 1), 0);
}
static I run_given_back(I f, I a, I b) { pieces(OF(a), OF(b), NO, f, given_back); return 0; }
static void r11(I processors) {
  if (processors != 2) { put("not run  R11: not two processors\n"); return; }
  for (I k = 0; k < 500; k++) {
    I f = function(run_given_back, 0, k);
    begun_by_other = 0; end_looks = 0; word_read = 0; first_did = 0; watched = 1;
    shared(0, 8, NO, f, given_back);
    watched = 0;
    gone_function(f, "R11 a function still held");
  }
  put("ok    R11 a thread that looks at the end of its range leaves its processor free by the word, and does what the taker gives back: 500 rounds\n");
}

/* ── R12: a call nobody answers ── */
static V hold_answer, held_back, all_begun, lets_go, end_goes, wants_said, hold_said, said_held, turn_came;
/* `run-ranges.sh` calls it from the copy of `rg_worker_main`, before a worker says that it looks. The one held leaves its processor to others */
void unit_answers(void) {
  I one = 1, ms[2] = {0, 1000000};
  if (!hold_answer || !__atomic_compare_exchange_n(&hold_answer, &one, 0, 0, 5, 5)) return;
  held_back = 1;
  for (I t = now(); held_back && now() - t < SECOND;) sys(35, (I)ms, 0, 0);
}
/* `n` places that all wait until the last of them has begun, which lets a worker held as it ends go on when it is told to (R13), and from which on a worker that says
   that it looks is held when one is wanted (R16): before it the range needs each of them */
static void all_in(I f, I i) {
  I n = PART(f, 1); (void)i;
  if (__atomic_add_fetch(&all_begun, 1, 5) < n) rg_drop(rg_pra_queue_taken(queue));
  else { if (lets_go) end_goes = 1; if (wants_said) hold_said = 1; for (I k = 1; k < n; k++) rg_pra_queue_put(INT(1), queue); }
}
static I run_all_in(I f, I a, I b) { pieces(OF(a), OF(b), YES, f, all_in); return 0; }
static void all_in_once(I n, const char *what) { I g = function(run_all_in, 0, n); all_begun = 0; shared(0, n, YES, g, all_in); gone_function(g, what); }
static void answered(I f, I i) {
  if (i) { begun_by_other = 1; return; }
  must(comes(&begun_by_other, 1, SECOND / 2), "R12 a worker called did not come, and no other was called: round, and still held", PART(f, 1), held_back);
}
static I run_answered(I f, I a, I b) { pieces(OF(a), OF(b), YES, f, answered); return 0; }
static void r12(I processors) {
  if (processors < 2) { put("not run  R12: one processor, so no worker is called\n"); return; }
  I caught_calls = 0;
  for (I k = 0; k < 2000 && caught_calls < 50; k++) {
    /* two workers and more, by three places of which two sleep until the third has begun; and all of them asleep */
    I n = function(run_nothing, 0, 0), f = function(run_answered, 0, k);
    all_in_once(3, "R12 a function still held");
    spin(300000);
    held_back = 0; hold_answer = 1;
    shared(0, 2, NO, n, nothing);
    if (comes(&held_back, 1, 5000000)) { caught_calls++; spin(200000); begun_by_other = 0; shared(0, 2, YES, f, answered); }
    hold_answer = 0; held_back = 0;
    gone_function(n, "R12 a function still held"); gone_function(f, "R12 a function still held");
  }
  must(caught_calls == 50, "R12 rounds with a worker held before it answers", caught_calls, 50);
  put("ok    R12 a call nobody answers holds back no other: 50 rounds with the worker called held\n");
}

/* ── R13: the one worker with nothing to do is about to end ── */
enum { NOT_ASKED, AFTER_ITS_STEP, BEFORE_ITS_STEP };
static V hold_end, end_held;
/* `run-ranges.sh` calls it from the copy of `rg_worker_main`, before the step by which a worker ends and after it. The one held before it goes on when it is called */
void unit_ends(I where, volatile int *state) {
  I one = where, nap[2] = {0, 20000};
  if (hold_end != where || !__atomic_compare_exchange_n(&hold_end, &one, NOT_ASKED, 0, 5, 5)) return;
  end_held = 1;
  for (I t = now(); !end_goes && (where == AFTER_ITS_STEP || *state == 1); sys(35, (I)nap, 0, 0))
    must(now() - t < SECOND, "R13 a worker that ends kept another from being started: held after its step (1) or before (2), and places begun", where, all_begun);
}
static void r13(I processors) {
  for (I where = AFTER_ITS_STEP; where <= BEFORE_ITS_STEP; where++) {
    I held = 0;
    for (I k = 0; k < 2000 && held < 25; k++) {
      /* one worker more than may have nothing to do, so one ends */
      end_held = 0; end_goes = 0; lets_go = 0; hold_end = where;
      all_in_once(processors + 2, "R13 a function still held");
      if (slept_until(&end_held, 1, 20000000)) {
        /* the place begun last ends the hold: with the held worker, or one started for it */
        held++; lets_go = 1; all_in_once(processors + 2, "R13 a function still held");
      }
      hold_end = NOT_ASKED; end_goes = 1;
    }
    must(held == 25, "R13 rounds with a worker held as it ends", held, 25);
  }
  put("ok    R13 a worker about to end keeps no other from being started: 25 rounds held after its last step, 25 before\n");
}

/* ── R14: no more workers end than are too many ── */
extern V rg_threads;
static V hold_two, read_it; static I threads_at_first;
/* `run-ranges.sh` calls it from the copy of `rg_worker_main`, after a worker has read how many have nothing to do */
void unit_counted(I idle, I most) {
  if (!hold_two || idle <= most) return;
  if (__atomic_add_fetch(&read_it, 1, 5) <= 2) slept_until(&read_it, 2, 20000000);
}
static void r14(I processors) {
  if (processors < 2) { put("not run  R14: one processor, so no two workers are asleep\n"); return; }
  I both = 0, nap[2] = {0, 1000000};
  for (I k = 0; k < 2000 && both < 25; k++) {
    read_it = 0; hold_two = 1;
    all_in_once(processors + 2, "R14 a function still held");
    if (slept_until(&read_it, 2, 30000000)) {
      both++; sys(35, (I)nap, 0, 0);
      I left = rg_threads - threads_at_first;
      must(left >= processors, "R14 more workers ended than were too many: left, and processors", left, processors);
    }
    hold_two = 0;
  }
  must(both == 25, "R14 rounds with two workers held after the same count", both, 25);
  put("ok    R14 no more workers end than are too many: 25 rounds with two that read the same count\n");
}

/* ── R15: counted before it says so ── */
static V has_said;
/* `run-ranges.sh` calls it from the copy of `rg_worker_main`, after the step by which a worker says that it looks: whether it said so, and how many are counted */
void unit_says(I says, I counted, volatile int *state) {
  I one = 1, nap[2] = {0, 20000};
  if (!says) return;
  must(counted >= 1, "R15 a worker says that it looks and nobody is counted: counted, and said before", counted, has_said);
  __atomic_add_fetch(&has_said, 1, 5);
  if (!hold_said || !__atomic_compare_exchange_n(&hold_said, &one, 0, 0, 5, 5)) return;
  said_held = 1;
  for (I t = now(); *state == 6 && now() - t < SECOND;) sys(35, (I)nap, 0, 0);
  turn_came = *state != 6;
}
static void r15(I processors) {
  if (processors < 2) { put("not run  R15: one processor, so no worker is called\n"); return; }
  has_said = 0;
  for (I k = 0; k < 2000 && has_said < 100; k++) { all_in_once(3, "R15 a function still held"); spin(100000); }
  must(has_said >= 100, "R15 workers that said that they look", has_said, 100);
  put("ok    R15 a worker is counted among those that look before it says so: 100 times and more\n");
}

/* ── R16: who said that it looks leaves by the look ── */
static I run_turn(I f, I a, I b) { (void)f; (void)a; (void)b; return 0; }
static void turned(I f, I i) {
  if (i) { begun_by_other = 1; return; }
  must(comes(&begun_by_other, 1, SECOND / 2), "R16 nobody came for a range offered after a worker was given a turn as it said that it looks: round", PART(f, 1), 0);
}
static I run_turned(I f, I a, I b) { pieces(OF(a), OF(b), YES, f, turned); return 0; }
static void r16(I processors) {
  if (processors < 2) { put("not run  R16: one processor, so no worker is called\n"); return; }
  I both = 0, t = function(run_turn, 0, 0);
  for (I k = 0; k < 2000 && both < 25; k++) {
    said_held = 0; turn_came = 0; wants_said = 1;
    all_in_once(3, "R16 a function still held");
    if (comes(&said_held, 1, 5000000)) {
      /* those before it on the list of the workers are given one too, until it is its turn */
      for (I n = 0; !turn_came && n < 200; n++) { rg_start(t); spin(20000); }
      if (slept_until(&turn_came, 1, 20000000)) {
        I f = function(run_turned, 0, k);
        both++; must(rg_unit_rests(0), "R16 a worker given a turn as it said that it looks is still counted among those that look: round", k, 0);
        begun_by_other = 0; shared(0, 2, YES, f, turned); gone_function(f, "R16 a function still held");
      }
    }
    wants_said = 0; hold_said = 0;
  }
  must(both == 25, "R16 rounds with a worker given a turn as it said that it looks", both, 25);
  put("ok    R16 a worker given a turn as it says that it looks is counted no more among those that look: 25 rounds\n");
}

/* ── R17: what a thread was started for ── */
static V started_with, turns_go;
/* `run-ranges.sh` calls it from the copy of `rg_worker_main`, where a thread started with a turn begins */
void unit_starts(volatile int *state) {
  must(*state == 4, "R17 a thread started with a turn says another thing until it begins: its state, and how many did not", *state, started_with);
  __atomic_add_fetch(&started_with, 1, 5);
}
static I run_waits(I f, I a, I b) { (void)f; (void)a; (void)b; slept_until(&turns_go, 1, SECOND); return 0; }
static void r17(void) {
  I t = function(run_waits, 0, 0);
  for (I k = 0; k < 20; k++) {
    I at = started_with; turns_go = 0;
    /* each worker with nothing to do is given one first, and the turns hold them */
    for (I n = 0; started_with == at && n < 200; n++) { rg_start(t); slept_until(&started_with, at + 1, 1000000); }
    must(started_with > at, "R17 no thread was started for a turn: round", k, 0);
    turns_go = 1; I nap[2] = {0, 2000000}; sys(35, (I)nap, 0, 0);
  }
  put("ok    R17 a thread started with a turn says so from its start: 20 rounds\n");
}

static void rested(I part) {
  if (rg_unit_rests(0)) return;
  put("FAIL  R"); num(part); put(" leaves a count of threads that is not that of the threads in the states it names\n"); sys(231, 1, 0, 0);
}
/* `ONLY` is the one part asked for, 0 for all */
#define RUN(part, does) if (ONLY == 0 || ONLY == part) { does; rested(part); }

I rg_program_main(void) {
  I p = __rg_pal_processors();
  first_thread_id = thread_id(); threads_at_first = rg_threads; queue = rg_pra_queue_made(); inner = rg_pra_queue_made();
  if (ONLY == 0) { r1(); rested(1); r2(p); rested(2); r3(); rested(3); r4(); rested(4); r5(p); rested(5); r7(); rested(7); }
  RUN(8, r8(p))
  RUN(9, r9(p))
  RUN(10, r10(p))
  RUN(11, r11(p))
  RUN(12, r12(p))
  RUN(13, r13(p))
  RUN(14, r14(p))
  RUN(15, r15(p))
  RUN(16, r16(p))
  RUN(17, r17())
  if (ONLY == 0) { r6(); rested(6); }
  return 0;
}
