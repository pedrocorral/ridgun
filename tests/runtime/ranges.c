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
   R8 a worker whose look has ended with nothing, held while work is offered, a range whose first place does not end before another thread has begun the second, or a turn: before
      it is counted no more among those that look, between that step and its last reading of the offers, and before it sleeps. Somebody comes
   R9 a holder more made just before the first lets go, and the two let go by two threads: one after the other, and with either of them held between the
      reading of the count and its step while the other lets go. The value stands until both have, and goes once
   R10 the thread that ends the last take of a range, held as soon as the take is off the list of the range, while the thread of the range ends it and gives its memory back,
      which nobody may read from then on: the held thread goes on and reads none of it
   R11 two processors: while the thread of a range looks, at its end, for what the taker offers, a processor is free by the word the taker is told by; the taker gives
      back what it has not begun, and the thread of the range does some of it
   R12 the other side: the thread that offers, held before its offer is written and between that and its reading of who looks, until the worker that looked has gone. Somebody comes
   R13 workers past their grace, held before they ask how many are parked: one of them, the first of the list, the second, the one in the middle or the last, goes on and ends, and the
      list is whole after it; then the others, of which as many stay as there are processors
   R14 workers called again half a grace after their work: all are there when a grace has passed since the first call. Past the last, as many as there are processors sleep on
   R15 two processors: a worker about to take places, held until the thread that slept is back and another turn runs: it takes none
   R16 a worker that took a turn is counted no more among those that look, so the next range offered has a worker
   R17 two processors: the thread that calls a worker, held before it wakes it, while another thread lets its processor go and reads the offers: it calls no second one
   R18 more turns than processors, none of which ends before all have begun: each has a thread
   R19 two processors, and all threads held to one: a worker takes places of the ranges of the thread whose processor it stands on
   R20 a worker held where it found nothing to take: it is counted as one that looks, so a range offered then calls no other. One held with
   places set apart for it, and no processor free, while the thread of the range comes to its end: that thread runs them
   R21 a thread that offers a range, held before it reads who looks until its one place is taken: it calls nobody, since nothing is left to come for
   R22 two processors: a taker offers a range while the thread it took from sleeps at the end of its own: that thread is rung, and no worker is called beside it
   R23 a thread that ended the last turn there was, held there while another turn begins and the first thread waits for the turns: it lets go of a wait that is not its own of nothing,
   and the end of that other turn ends the wait
   R24 the lines of a group in the room of its thread, two to eight, some of which read others, timed so that their thread and the others meet: every line once, after those it reads,
      with their values
   R25 a line that has a group of its own, three deep: every line once
   and at the end no function is held by any range. After each part the threads come to rest, and each count of threads is the number of the threads
   it names (at_rest.c): a thread left in a count fails the part that left it.
   Run: sh tests/runtime/run-ranges.sh */
typedef long I;
typedef volatile I V;
extern I rg_alloc(I), rg_clone(I), rg_drop(I), rg_free_word(I);
extern I rg_range_offered(I, I, I, I), rg_part_taken(I), rg_rest_given_back(I, I), rg_range_ended(I), rg_asked_word(I);
extern I rg_repr_part_first_offset(void), rg_repr_part_end_offset(void);
extern I rg_room_opened(I, I, I), rg_room_put(I, I, I), rg_room_ended(I);
extern I rg_room_mine(I, I), rg_repr_room_head(void), rg_repr_room_word_offset(void);
extern I rg_pra_queue_made(void), rg_pra_queue_put(I, I), rg_pra_queue_taken(I);
extern I rg_live_total(void);
extern I rg_start(I);
extern void rg_work_settle(void);
extern I rg_unit_rests(I), rg_record_here(void);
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
/* The first thread that finds a fault says it, whole, and ends the program; another that finds one meanwhile stops there */
static volatile I fault_said;
static void must(int ok, const char *what, I a, I b) {
  if (ok) return;
  while (__atomic_exchange_n(&fault_said, 1, 5)) sys(24, 0, 0, 0);
  put("FAIL  "); put(what); put(": "); num(a); put(" "); num(b); put("\n"); sys(231, 1, 0, 0);
}
static I now(void) { return __rg_pal_clock_ns(0); }
/* work of a given length: it keeps its processor */
static void spin(I ns) { if (ns) for (I t = now(); now() - t < ns;) __asm__ volatile("pause"); }
/* A thread held until another has come to a place sleeps on the word that says so. One that turned instead would keep the processor the other may be ready on: on two processors, with a
   program of another on one of them, the test would then measure itself. Whoever writes such a word wakes who sleeps on it; one the runtime writes wakes nobody, so no sleep is longer than 20 us */
static void naps(I ns) { if (ns > 0) { I nap[2] = {0, ns}; sys(35, (I)nap, 0, 0); } }
static int comes(V *what, I at_least, I ns) {
  I most[2] = {0, 20000};
  for (I t = now(), is; (is = *what) < at_least; sys4(202, (I)what, 128, (int)is, (I)most)) if (now() - t > ns) return 0;
  return 1;
}
static void wakes(V *what) { sys(202, (I)what, 129, 1 << 30); }
static void tells(V *what, I is) { __atomic_store_n(what, is, 5); wakes(what); }

/* A function value of the program: its count, its kind with how many values it holds, its code, those values. The code of a program is called by `tailcc`:
   whoever is called takes the place of its arguments off the stack, which is never less than a word. So the code of each is `program_code`, which calls
   `program_run`: that calls the function in C that lies after the values, where nothing of the runtime reads, and then lets the function value go, which
   whoever applies one gives to its code (16 R2). */
typedef I (*Code)(I, I, I);
extern char program_code[];
__asm__(".text\nprogram_code:\n  call program_run\n  ret $8\n");
__attribute__((used)) I program_run(I f, I a, I b) { I r = ((Code)WORD(f, 32))(f, a, b); rg_drop(f); return r; }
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
static int until(I s, I ns) { return comes(&stage, s, ns); }
/* before the ranges are read, and after: `run-ranges.sh` calls them from the copy of `rg_none_awake` */
void unit_before(void) {
  if (!hold) return;
  if (thread_id() == first_thread_id) { tells(&stage, ASLEEP); until(BEGUN, 3000000); }
  else if (stage == READ) tells(&stage, AGAIN);
}
void unit_after(void) {
  if (hold && thread_id() == first_thread_id && stage == BEGUN) { tells(&stage, READ); if (until(AGAIN, 3000000)) forced++; }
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
  if (stage == ASLEEP) { tells(&stage, BEGUN); until(READ, 3000000); }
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

/* ── R8: work offered as a worker goes to sleep ── */
/* The two kinds of work: a range whose first place waits until another thread has begun the second, and a turn */
enum { A_RANGE, A_TURN };
enum { NOWHERE, LOOKED, LEFT, SLEEPS };
enum { CLOSED, OPEN, CAUGHT, OFFERED };
static V gap, at_gap, begun_by_other, caught, left_looks, went_to_sleep;
static void gone_function(I f, const char *what) { ends(f, what); ((I *)f)[-1] = 1; rg_drop(f); }
static void held_at(I where) {
  I open = OPEN;
  if (gap == where && __atomic_compare_exchange_n(&at_gap, &open, CAUGHT, 0, 5, 5)) { wakes(&at_gap); comes(&at_gap, OFFERED, 100000000); }
}
/* `run-ranges.sh` calls them from the copy of `rg_worker_main`: when a look ended with nothing, between the step by which the worker is counted no more and its
   last reading of the offers, and before the sleep */
void unit_looked(void) { held_at(LOOKED); }
void unit_left(void) { __atomic_add_fetch(&left_looks, 1, 5); wakes(&left_looks); held_at(LEFT); }
void unit_sleeps(void) { __atomic_add_fetch(&went_to_sleep, 1, 5); wakes(&went_to_sleep); held_at(SLEEPS); }
static void met(I f, I i) {
  if (i) { tells(&begun_by_other, 1); return; }
  if (PART(f, 0)) tells(&at_gap, OFFERED);
  must(comes(&begun_by_other, 1, 1000000000), (const char *)PART(f, 1), A_RANGE, gap);
}
static I run_met(I f, I a, I b) { pieces(OF(a), OF(b), YES, f, met); return 0; }
static I run_begun(I f, I a, I b) { (void)f; (void)a; (void)b; tells(&begun_by_other, 1); return 0; }
/* work of a kind is offered, `offered` is whether the hold of a worker ends with it, and somebody comes for it */
static void meet(I kind, I offered, const char *what) {
  I f = function(kind == A_RANGE ? run_met : run_begun, offered, 0);
  begun_by_other = 0;
  if (kind == A_RANGE) { ((I *)f)[3] = INT((I)what); shared(0, 2, YES, f, met); }
  else { rg_start(rg_clone(f)); if (offered) tells(&at_gap, OFFERED); must(comes(&begun_by_other, 1, 1000000000), what, kind, gap); for (I t = now(); ((V *)f)[-1] != HELD && now() - t < 1000000000; naps(20000)); }
  gone_function(f, "a function still held");
}
static void r8(I processors) {
  if (processors < 2) { put("not run  R8: one processor, so no worker is called\n"); return; }
  for (I kind = A_RANGE; kind <= A_TURN; kind++) for (I where = LOOKED; where <= SLEEPS; where++) {
    caught = 0;
    for (I k = 0; k < 5000 && caught < 50; k++) {
      gap = where; at_gap = OPEN;
      meet(A_RANGE, 0, "R8 a range offered, and nobody came");
      comes(&at_gap, CAUGHT, 2000000);
      if (at_gap == CAUGHT) { caught++; meet(kind, 1, "R8 work offered as a worker goes to sleep, and nobody came: kind, and where it was held"); }
      at_gap = CLOSED; gap = NOWHERE;
    }
    must(caught == 50, "R8 rounds with a worker held as it goes to sleep: where, and how many", where, caught);
  }
  put("ok    R8 a range and a turn offered as a worker goes to sleep have a worker: 50 rounds each before it is counted no more, after it, and before the sleep\n");
}

/* ── R9: two holders let a value go ── */
/* The order that breaks a count which is no locked one: a thread reads two holders, the other thread lets go, and the first writes the count worked out from
   what it had read. `run-ranges.sh` calls `unit_count_read` from the copy of `rg_rc_dec`, between the reading of a count and what is done by it: there a
   thread is held until the other has let go. A count read as one has no such order: who reads it holds the value alone, and nobody can come to hold it but through it. */
enum { APART, FIRST_HELD, SECOND_HELD };
static V second, cell, held_thread, stood, other_gone;
void unit_count_read(I a) {
  if (!held_thread || a != cell || thread_id() != held_thread) return;
  tells(&stood, 1);
  must(comes(&other_gone, 1, 1000000000), "R9 a thread held between the reading of a count and its step, and the other did not let go", a, 0);
}
static void two_holders(I f, I i) {
  I way = PART(f, 0);
  if (i == 0) tells(&second, rg_clone(given));
  must(comes(&second, 1, 1000000000), "R9 a second holder: none made in round", PART(f, 1), way);
  I mine = second;
  must(PART(mine, 0) == 77, "R9 a value read by one of its two holders", PART(mine, 0), 77);
  if (way == i + 1) { cell = mine - 8; held_thread = thread_id(); rg_drop(mine); held_thread = 0; must(stood == 1, "R9 the count was not read where a thread is held", way, stood); return; }
  if (way != APART) must(comes(&stood, 1, 1000000000), "R9 the other holder never read the count: round, and which is held", PART(f, 1), way);
  if (way == APART && i == 1) {
    must(comes(&other_gone, 1, 1000000000), "R9 the first holder did not let go in round", PART(f, 1), way);
    must(((I *)mine)[-1] == 1 && PART(mine, 0) == 77, "R9 the holders left of a value with two, once the first let go", ((I *)mine)[-1], 1);
  }
  rg_drop(mine); tells(&other_gone, 1);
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

/* ── R10: nothing of a range is read once its last take is off its list ── */
enum { PAGE = 4096, SECOND = 1000000000 };
enum { FREE_TO_GO, WANTED, OFF_LIST, LET_GO };
static V last_take, parts_over, memory_gone;
/* `run-ranges.sh` calls them from the copy of `rg_take_ended`: when the take is off the list, and when the lock is let go */
void unit_take_off(void) { if (last_take == WANTED && thread_id() != first_thread_id) { tells(&last_take, OFF_LIST); comes(&memory_gone, 1, SECOND); } }
void unit_take_let(void) { if (last_take == OFF_LIST && thread_id() != first_thread_id) tells(&last_take, LET_GO); }
static void a_read(int s) { (void)s; must(0, "R10 the thread that ended the last take read the range after its memory was given back: length of a page", PAGE, 0); }
static void taken_last(I f, I i) {
  (void)f;
  if (i) { tells(&begun_by_other, 1); comes(&parts_over, 1, SECOND); return; }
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
    parts(r, f, taken_last); tells(&parts_over, 1);
    must(comes(&last_take, OFF_LIST, SECOND), "R10 the last take was not ended in round", k, last_take);
    rg_range_ended(r); rg_drop(r);
    I page = r & -PAGE;
    must(sys(10, page, PAGE, 0) == 0, "R10 a page is not closed: round", k, page);
    tells(&memory_gone, 1);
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
void unit_end_looks(void) { if (watched && thread_id() == first_thread_id) { tells(&end_looks, 1); comes(&word_read, 1, SECOND); } }
static void given_back(I f, I i) {
  int mine = thread_id() == first_thread_id;
  if (i == 0) must(comes(&begun_by_other, 1, SECOND), "R11 nobody came for the upper half: round", PART(f, 1), 0);
  if (i >= 4 && mine) tells(&first_did, 1);
  if (i == 4) {
    tells(&begun_by_other, 1);
    must(comes(&end_looks, 1, SECOND), "R11 the thread of the range did not look at its end: round", PART(f, 1), 0);
    I w = rg_free_word(NO);
    must(TOLD(w), "R11 a thread that looks at the end of its range is counted as one that runs: the word of the processors free, and round", *(V *)(w - 1), PART(f, 1));
    tells(&word_read, 1);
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

/* ── R12: who offers writes the offer, and then reads who looks ── */
/* `run-ranges.sh` calls it from the copies of `rg_range_offered` and `rg_start`: before the offer is written (1), and between that and the reading of the word (2). The thread that
   offers is held there until the worker that looked is counted no more; before the offer is written, until it has read the offers for the last time as well, so what is written then it
   has not seen */
static V holds_offer, seen_to_leave, until_taken, was_taken;
void unit_offers(I where) {
  if (holds_offer != where || thread_id() != first_thread_id) return;
  holds_offer = 0;
  if (until_taken) { was_taken = comes(&begun_by_other, 1, 2000000) && comes((V *)(rg_free_word(NO) - 1), 1, 2000000); return; }
  I left = left_looks + 1, sleeps = went_to_sleep + 1;
  if (comes(&left_looks, left, 2000000) && (where != 1 || comes(&went_to_sleep, sleeps, 2000000))) seen_to_leave++;
}
static void r12(I processors) {
  if (processors < 2) { put("not run  R12: one processor, so no worker is called\n"); return; }
  for (I kind = A_RANGE; kind <= A_TURN; kind++) for (I where = 1; where <= 2; where++) {
    seen_to_leave = 0;
    for (I k = 0; k < 5000 && seen_to_leave < 50; k++) {
      meet(A_RANGE, 0, "R12 a range offered, and nobody came");
      holds_offer = where;
      meet(kind, 0, "R12 work offered while the worker that looked went to sleep, and nobody came: kind, and 0");
      holds_offer = 0;
    }
    must(seen_to_leave == 50, "R12 rounds with a thread held as it offers: where, and how many", where, seen_to_leave);
  }
  put("ok    R12 a range and a turn have a worker when the one that looked goes to sleep as they are offered: 50 rounds each before the offer is written, 50 after\n");
}

/* `n` places that all wait until the last of them has begun, so `n` threads run them */
static V all_begun;
static void all_in(I f, I i) {
  I n = PART(f, 1); (void)i;
  if (__atomic_add_fetch(&all_begun, 1, 5) < n) rg_drop(rg_pra_queue_taken(queue));
  else for (I k = 1; k < n; k++) rg_pra_queue_put(INT(1), queue);
}
static I run_all_in(I f, I a, I b) { pieces(OF(a), OF(b), YES, f, all_in); return 0; }
static void all_in_once(I n, const char *what) { I g = function(run_all_in, 0, n); all_begun = 0; shared(0, n, YES, g, all_in); gone_function(g, what); }

/* ── How long a worker stays parked: R13 and R14 ── */
extern V rg_parked[4];
extern void rg_lock(I), rg_unlock(I);
enum { PARKED_NEXT = 168, PARKED_BEFORE = 176, GRACE = 100000000 };
#define SEEN(r, at) (*(V *)((r) + (at)))
/* a list is read with its lock: a record that leaves is counted out before the others are joined, and that is one step only for whoever has it */
#define PARKED_LOCK ((I)&rg_parked[2])
/* the record at a place of the list of the parked. The list read back is the one read forward */
static I parked_at(I place) {
  I before = 0, found = 0, n = 0;
  rg_lock(PARKED_LOCK);
  for (I r = rg_parked[0]; r; r = SEEN(r, PARKED_NEXT) & -2) {
    if (before) must(SEEN(r, PARKED_BEFORE) == before, "R13 a record of the list of the parked names another than the one before it: its place, and the records there are", n, rg_parked[3]);
    if (n == place) found = r;
    before = r; n++;
  }
  must(n == rg_parked[3] && (!n || rg_parked[1] == before), "R13 records on the list of the parked, and how many it says", n, rg_parked[3]);
  rg_unlock(PARKED_LOCK);
  return found;
}
/* until no more are parked than there are processors: the others have ended, each past its grace, and as many sleep on with no limit */
static void only_kept(I processors, const char *what) {
  for (I t = now(); rg_parked[3] > processors; naps(20000)) must(now() - t < 5000000000, what, rg_parked[3], processors);
  naps(GRACE + GRACE / 5);
  must(rg_unit_rests(0) && rg_parked[3] == processors, what, rg_parked[3], processors);
}
/* `run-ranges.sh` calls it from the copy of `rg_worker_main`, where a worker has slept for its grace and nobody has called it. It is held there until it is the one chosen, or all go on */
static V hold_grace, grace_held, chosen;
void unit_grace(I me) {
  if (!hold_grace) return;
  __atomic_add_fetch(&grace_held, 1, 5);
  for (I t = now(); hold_grace && chosen != me; naps(20000)) must(now() - t < 5000000000, "R13 a worker held at the end of its grace: workers held, and parked", grace_held, rg_parked[3]);
}
static void r13(I processors) {
  /* this part begins with more parked than there are processors, whatever ran before it */
  all_in_once(processors + 5, "R13 a function still held");
  /* the first of the list, the one behind it, the one in the middle and the last */
  for (I k = 0; k < 12; k++) {
    only_kept(processors, "R13 workers parked before the work, and processors");
    hold_grace = 1; grace_held = 0; chosen = 0;
    /* more threads than are parked, so all of them are called and each comes to its grace */
    all_in_once(processors + 5, "R13 a function still held");
    must(rg_unit_rests(0), "R13 the threads do not come to rest: round", k, 0);
    I there = rg_parked[3], places[4] = {0, 1, there / 2, there - 1}, r = parked_at(places[k % 4]);
    must(there >= processors + 4, "R13 workers parked, and those the work had", there, processors + 4);
    must(comes(&grace_held, there, 5000000000), "R13 workers held at the end of their grace, and parked", grace_held, there);
    chosen = r;
    for (I t = now(); rg_parked[3] == there; naps(20000)) must(now() - t < 5000000000, "R13 the worker chosen lies on the list still: its place, and the workers parked", places[k % 4], there);
    /* reads the list with its lock, so what the worker that leaves does to it is whole when its own record is asked */
    parked_at(0);
    must(!SEEN(r, PARKED_NEXT) && rg_parked[3] == there - 1, "R13 workers parked once one has ended, and one less than before", rg_parked[3], there - 1);
    hold_grace = 0;
    only_kept(processors, "R13 workers parked once those past their grace have been let go, and processors");
    parked_at(0);
  }
  put("ok    R13 a worker past its grace leaves the list from where it lies, and as many stay as there are processors: 12 rounds\n");
}

/* ── R14: a worker called within its grace has its whole grace again ── */
static void r14(I processors) {
  I n = processors + 5, seen = 0;
  for (I k = 0; k < 40 && seen < 5; k++) {
    all_in_once(n, "R14 a function still held");
    I first = now(); naps(GRACE / 2);
    I called = now(); all_in_once(n, "R14 a function still held");
    I again = now(); naps(first + GRACE + GRACE / 5 - again);
    I parked = rg_parked[3];
    /* a round in which the machine kept this thread from its processor for so long says nothing */
    if (called - first < GRACE * 8 / 10 && now() - called < GRACE * 9 / 10) { seen++; must(parked >= n - 1, "R14 workers parked past the grace of their first work and within that of their last, and those it had", parked, n - 1); }
    only_kept(processors, "R14 workers that sleep on with no limit, and processors");
  }
  must(seen == 5, "R14 rounds within the grace, of 40", seen, 5);
  put("ok    R14 workers called within their grace are kept, the others end when it is past, and as many as there are processors sleep on: 5 rounds\n");
}

/* ── R15: places are taken only while a processor is free ── */
static V holds_claim, claim_held, claim_goes, claim_more, busy, busy_ends;
/* `run-ranges.sh` calls it from the copy of `rg_places_taken`, where places are set apart for a worker that is not at work yet; `claim_more` is the time it stays there once let go */
void unit_claims(void) {
  I one = 1;
  if (!holds_claim || !__atomic_compare_exchange_n(&holds_claim, &one, 0, 0, 5, 5)) return;
  tells(&claim_held, 1); comes(&claim_goes, 1, 1000000000); spin(claim_more);
}
/* it holds a processor, and wakes the first thread once a worker is about to take */
static I run_busy(I f, I a, I b) {
  (void)f; (void)a; (void)b;
  tells(&busy, 1); comes(&claim_held, 1, 1000000000); rg_pra_queue_put(INT(1), queue); comes(&busy_ends, 1, 1000000000);
  return 0;
}
static void crowded(I f, I i) {
  if (i) { tells(&begun_by_other, thread_id() != first_thread_id); return; }
  holds_claim = 1; rg_drop(rg_pra_queue_taken(queue));
  must(claim_held, "R15 the first thread slept, and no worker came for its places: round", PART(f, 1), 0);
  tells(&claim_goes, 1); spin(500000);
  must(!begun_by_other, "R15 a worker took places while no processor was free: round", PART(f, 1), 0);
}
static I run_crowded(I f, I a, I b) { pieces(OF(a), OF(b), YES, f, crowded); return 0; }
static void r15(I processors) {
  if (processors != 2) { put("not run  R15: not two processors\n"); return; }
  I t = function(run_busy, 0, 0);
  for (I k = 0; k < 100; k++) {
    I f = function(run_crowded, 0, k);
    busy = 0; busy_ends = 0; claim_held = 0; claim_goes = 0; begun_by_other = 0;
    rg_start(rg_clone(t)); must(comes(&busy, 1, 1000000000), "R15 a turn did not begin: round", k, 0);
    shared(0, 2, YES, f, crowded);
    tells(&busy_ends, 1); must(rg_unit_rests(0), "R15 the threads do not come to rest: round", k, 0);
    gone_function(f, "R15 a function still held");
  }
  gone_function(t, "R15 a turn still held");
  put("ok    R15 a worker takes no places when the thread that slept is back first: 100 rounds\n");
}

/* ── R16: who took a turn looks no more ── */
static void r16(I processors) {
  if (processors < 2) { put("not run  R16: one processor, so no worker is called\n"); return; }
  for (I k = 0; k < 300; k++) {
    meet(A_TURN, 0, "R16 a turn started, and nobody ran it: kind, and 0"); spin((k % 60) * 1000);
    meet(A_RANGE, 0, "R16 nobody came for a range offered after a turn: 0, and 0");
  }
  put("ok    R16 a worker that took a turn is counted no more among those that look: 300 rounds\n");
}

/* ── R17: who calls counts the one it calls first ── */
static V counts_calls, calls, sleeps_again, lane, comes_seen;
/* `run-ranges.sh` calls it from the copy of `rg_worker_comes`: a worker was called and has not been woken yet. The first that calls is held there until the first
   thread has slept once more, which lets a processor go and reads what lies on offer */
void unit_comes(void) {
  __atomic_add_fetch(&comes_seen, 1, 5);
  if (!counts_calls || __atomic_add_fetch(&calls, 1, 5) != 1) return;
  rg_pra_queue_put(INT(1), lane);
  if (thread_id() != first_thread_id) { comes(&sleeps_again, 1, 1000000000); spin(200000); }
}
static void placed(I f, I i) { (void)f; (void)i; }
static I run_placed(I f, I a, I b) { pieces(OF(a), OF(b), YES, f, placed); return 0; }
static V one_called;
static I run_offers(I f, I a, I b) {
  I w = rg_free_word(NO), g = function(run_placed, 0, 0); (void)a; (void)b;
  /* the first thread sleeps: a processor is free */
  comes((V *)(w - 1), 1, 1000000000);
  spin(20000);
  counts_calls = 1; I r = rg_range_offered(INT(0), INT(2), YES, rg_clone(g)); I made = calls; counts_calls = 0;
  must(made <= 1, "R17 workers called for one range, the second while the first was on its way: how many, and round", made, PART(f, 1));
  one_called += made;
  parts(r, g, placed); rg_range_ended(r); rg_drop(r); gone_function(g, "R17 a function still held");
  rg_pra_queue_put(INT(1), lane); rg_pra_queue_put(INT(1), lane);
  return 0;
}
static void r17(I processors) {
  if (processors != 2) { put("not run  R17: not two processors\n"); return; }
  one_called = 0;
  for (I k = 0; k < 2000 && one_called < 100; k++) {
    I t = function(run_offers, 0, k);
    calls = 0; sleeps_again = 0; lane = rg_pra_queue_made();
    rg_start(rg_clone(t));
    rg_drop(rg_pra_queue_taken(lane)); tells(&sleeps_again, 1);
    rg_drop(rg_pra_queue_taken(lane));
    must(rg_unit_rests(0), "R17 the threads do not come to rest: round", k, 0);
    rg_drop(lane); gone_function(t, "R17 a turn still held");
  }
  must(one_called == 100, "R17 rounds with a worker called", one_called, 100);
  put("ok    R17 a worker on its way is counted, so of two threads one calls: 100 rounds\n");
}

/* ── R18: a turn has a thread whatever else runs ── */
static V turns_begun;
static I run_together(I f, I a, I b) {
  (void)a; (void)b;
  __atomic_add_fetch(&turns_begun, 1, 5); wakes(&turns_begun);
  must(comes(&turns_begun, PART(f, 1), 3000000000), "R18 turns that run at one time, and how many were started", turns_begun, PART(f, 1));
  return 0;
}
static void r18(I processors) {
  I n = processors + 3, t = function(run_together, 0, n);
  for (I k = 0; k < 100; k++) {
    turns_begun = 0;
    for (I j = 0; j < n; j++) rg_start(rg_clone(t));
    must(comes(&turns_begun, n, 3000000000), "R18 turns begun, and how many were started", turns_begun, n);
    must(rg_unit_rests(0), "R18 the threads do not come to rest: round", k, 0);
  }
  gone_function(t, "R18 a turn still held");
  put("ok    R18 three turns more than processors, none of which ends before all have begun: 100 rounds\n");
}

/* ── R19: a watch once begun is ended on the processor it began on ── */
/* All threads on one processor while the word counts two: the worker called stands where the thread stands whose range it watches. Each range ends in a tenth of the time the
   system gives a thread at once, so a watch that gives the processor up between its two readings most often finds another range at the second. So a share is asked for, one place
   taken for four ranges offered: held, the watch took one for two (1000 of 1802 to 2118 ranges, seventeen runs); given up, one for nine at the most (1000 of 8757, seventeen runs) */
static I pinned[8], pins, one_processor[16], every_processor[16];
static V taken_beside;
static void pin(I thread, I *to) { must(sys(203, thread, 128, (I)to) >= 0, "R19 a thread is not set to its processor", thread, 0); }
static void beside(I f, I i) {
  I me = thread_id(), k = 0; (void)i;
  if (me != first_thread_id) {
    while (k < pins && pinned[k] != me) k++;
    if (k < pins) __atomic_add_fetch(&taken_beside, 1, 5);
    else if (k < 8) { pinned[k] = me; pin(me, one_processor); pins++; }
  }
  spin(PART(f, 1));
}
static I run_beside(I f, I a, I b) { pieces(OF(a), OF(b), NO, f, beside); return 0; }
static void r19(I processors) {
  if (processors != 2) { put("not run  R19: not two processors\n"); return; }
  int here; sys(309, (I)&here, 0, 0); sys(204, 0, 128, (I)every_processor); one_processor[here / 64] = 1L << (here % 64);
  I f = function(run_beside, 0, 10000), made = 0;
  pin(0, one_processor);
  for (; made < 4000 && taken_beside < 1000; made++) shared(0, 20, NO, f, beside);
  must(taken_beside >= 1000, "R19 places taken by a worker on the processor of the thread that offers, and ranges offered", taken_beside, made);
  pin(0, every_processor); for (I k = 0; k < pins; k++) { I e = sys(203, pinned[k], 128, (I)every_processor); must(e >= 0 || e == -3, "R19 a thread is not given all processors back", pinned[k], e); }
  gone_function(f, "R19 a function still held");
  put("ok    R19 a worker takes of a range though it stands on the processor of its thread: 1000 places of "); num(made); put(" ranges\n");
}

/* ── R20: who finds nothing to take has looked all the while ── */
extern V rg_pool;
static V holds_nothing, nothing_held, nothing_goes, called_beside;
/* `run-ranges.sh` calls it from the copy of `rg_places_taken`, where nothing was found; `looks` 1 for a worker that looks */
void unit_nothing(I looks) {
  I one = 1;
  if (!looks || !holds_nothing || !__atomic_compare_exchange_n(&holds_nothing, &one, 0, 0, 5, 5)) return;
  tells(&nothing_held, 1); comes(&nothing_goes, 1, 1000000000);
}
/* the one place of its range, which its thread has begun: whoever comes for more finds none. While that worker is held a second range is offered, for which it is there */
static void barren(I f, I i) {
  (void)i;
  nothing_held = 0; nothing_goes = 0; holds_nothing = 1;
  if (comes(&nothing_held, 1, 20000000)) {
    must(-rg_pool & 0xfffff, "R20 a worker that found nothing is not counted as one that looks: the word of the threads, and round", rg_pool, PART(f, 1));
    I was = comes_seen, g = function(run_placed, 0, 0), r = rg_range_offered(INT(0), INT(2), NO, rg_clone(g));
    must(comes_seen == was, "R20 a worker called while one looks that found nothing: how many, and round", comes_seen - was, PART(f, 1));
    called_beside++; tells(&nothing_goes, 1); parts(r, g, placed); rg_range_ended(r); rg_drop(r); gone_function(g, "R20 a function still held");
  }
  holds_nothing = 0; tells(&nothing_goes, 1);
}
static I run_barren(I f, I a, I b) { pieces(OF(a), OF(b), NO, f, barren); return 0; }
/* the thread of a range comes to its end while its last place is set apart for a worker that no processor is free for: it finds the place again, and nobody else runs it */
static V last_done;
static void outlasted(I f, I i) {
  if (i) { last_done++; tells(&begun_by_other, thread_id() != first_thread_id); return; }
  holds_claim = 1; rg_drop(rg_pra_queue_taken(queue));
  must(claim_held, "R20 the first thread slept, and no worker came for its places: round", PART(f, 1), 0);
  tells(&claim_goes, 1);
}
static I run_outlasted(I f, I a, I b) { pieces(OF(a), OF(b), YES, f, outlasted); return 0; }
static void r20_given_back(I processors) {
  if (processors != 2) { put("not run  R20, places given back: not two processors\n"); return; }
  I t = function(run_busy, 0, 0);
  claim_more = 100000;
  for (I k = 0; k < 100; k++) {
    I f = function(run_outlasted, 0, k);
    busy = 0; busy_ends = 0; claim_held = 0; claim_goes = 0; begun_by_other = 0; last_done = 0;
    rg_start(rg_clone(t)); must(comes(&busy, 1, 1000000000), "R20 a turn did not begin: round", k, 0);
    shared(0, 2, YES, f, outlasted);
    must(last_done == 1 && !begun_by_other, "R20 a place set apart and given back while its thread came to the end of its range: times it was run, and round", last_done, k);
    tells(&busy_ends, 1); must(rg_unit_rests(0), "R20 the threads do not come to rest: round", k, 0);
    gone_function(f, "R20 a function still held");
  }
  claim_more = 0; gone_function(t, "R20 a turn still held");
  put("ok    R20 a place given back while its thread came to the end of its range is run by that thread: 100 rounds\n");
}
static void r20(I processors) {
  if (processors < 2) { put("not run  R20: one processor, so no worker is called\n"); return; }
  for (I k = 0; k < 2000 && called_beside < 100; k++) {
    I f = function(run_barren, 0, k); shared(0, 1, NO, f, barren);
    must(rg_unit_rests(0), "R20 the threads do not come to rest: round", k, 0); gone_function(f, "R20 a function still held");
  }
  must(called_beside == 100, "R20 rounds with a worker held that found nothing", called_beside, 100);
  put("ok    R20 a worker that finds nothing to take was counted as one that looks: 100 rounds\n");
}

/* ── R21: nobody is called for places that are gone ── */
/* The thread that offers is held after its offer is written and before it reads who looks (`unit_offers`, 2), until a worker that looked has taken the one place and waits in it: no
   worker looks, a processor is free, and there is nothing left to come for */
static void gone_place(I f, I i) {
  (void)f; (void)i;
  if (thread_id() == first_thread_id) { tells(&first_did, 1); return; }
  tells(&begun_by_other, 1); rg_drop(rg_pra_queue_taken(queue));
}
static I run_gone_place(I f, I a, I b) { pieces(OF(a), OF(b), YES, f, gone_place); return 0; }
static void r21(I processors) {
  if (processors < 2) { put("not run  R21: one processor, so no worker is called\n"); return; }
  I seen = 0;
  for (I k = 0; k < 5000 && seen < 100; k++) {
    I f = function(run_gone_place, 0, k);
    meet(A_RANGE, 0, "R21 a range offered, and nobody came");
    I was = comes_seen;
    begun_by_other = 0; first_did = 0; was_taken = 0; until_taken = 1; holds_offer = 2;
    I r = rg_range_offered(INT(0), INT(1), YES, rg_clone(f));
    until_taken = 0; holds_offer = 0;
    if (was_taken) { must(comes_seen == was, "R21 workers called for a range whose one place was taken: how many, and round", comes_seen - was, k); seen++; }
    parts(r, f, gone_place);
    if (!first_did) rg_pra_queue_put(INT(1), queue);
    rg_range_ended(r); rg_drop(r);
    must(rg_unit_rests(0), "R21 the threads do not come to rest: round", k, 0); gone_function(f, "R21 a function still held");
  }
  must(seen == 100, "R21 rounds with the place taken before its thread read who looks", seen, 100);
  put("ok    R21 a range whose places are taken as it is offered calls nobody: 100 rounds\n");
}

/* ── R22: a thread rung is called ── */
static V *first_waits_for;
static void rung_for(I f, I i) {
  if (thread_id() == first_thread_id) { must(comes(&begun_by_other, 1, SECOND), "R22 nobody came for the second place: round", PART(f, 1), 0); return; }
  (void)i; tells(&begun_by_other, 1);
  for (I t = now(); !(*first_waits_for & 1); naps(20000)) must(now() - t < SECOND, "R22 the thread of the range does not sleep at its end: round", PART(f, 1), *first_waits_for);
  I was = comes_seen, g = function(run_placed, 0, 0), r = rg_range_offered(INT(0), INT(2), NO, rg_clone(g));
  must(comes_seen == was, "R22 workers called beside a thread that was rung: how many, and round", comes_seen - was, PART(f, 1));
  parts(r, g, placed); rg_range_ended(r); rg_drop(r); gone_function(g, "R22 a function still held");
}
static I run_rung_for(I f, I a, I b) { pieces(OF(a), OF(b), YES, f, rung_for); return 0; }
static void r22(I processors) {
  if (processors != 2) { put("not run  R22: not two processors\n"); return; }
  first_waits_for = (V *)(rg_record_here() + 480);
  for (I k = 0; k < 100; k++) {
    I f = function(run_rung_for, 0, k);
    begun_by_other = 0; shared(0, 2, YES, f, rung_for);
    must(rg_unit_rests(0), "R22 the threads do not come to rest: round", k, 0); gone_function(f, "R22 a function still held");
  }
  put("ok    R22 a thread asleep at the end of its range is rung, and no worker is called beside it: 100 rounds\n");
}

/* ── R23: the last turn rings for the wait that is its own ── */
extern V rg_live;
static V holds_end, end_held, end_goes, turns_done;
/* `run-ranges.sh` calls it from the copy of `rg_work_ended`, after the step by which the turn has ended. The thread held is counted as one that looks, so the turn started meanwhile
   waits for it, and is counted awake; once the first thread sleeps those two are all that is counted awake, and the held one goes on */
void unit_turn_ended(void) {
  I one = 1;
  if (!holds_end || !__atomic_compare_exchange_n(&holds_end, &one, 0, 0, 5, 5)) return;
  tells(&end_held, 1); comes(&end_goes, 1, SECOND);
  for (I t = now(); (rg_live & 0xffffffff) > 2; naps(20000)) must(now() - t < SECOND, "R23 the first thread does not wait for the turns: awake, and 0", rg_live & 0xffffffff, 0);
}
/* the second turn lasts a millisecond: what the held thread did to the wait is done by then, whichever thread runs this one */
static I run_ending(I f, I a, I b) {
  (void)a; (void)b;
  if (PART(f, 0)) naps(1000000);
  __atomic_add_fetch(&turns_done, 1, 5);
  return INT(0);
}
static void r23(I processors) {
  if (processors < 1) return;
  for (I k = 0; k < 100; k++) {
    I f = function(run_ending, 0, k), g = function(run_ending, 1, k);
    end_held = 0; end_goes = 0; turns_done = 0; holds_end = 1;
    rg_start(rg_clone(f)); must(comes(&end_held, 1, SECOND), "R23 a turn did not end: round", k, 0);
    rg_start(rg_clone(g)); tells(&end_goes, 1);
    rg_work_settle();
    must(turns_done == 2, "R23 the wait for the turns ended before them: turns done, and round", turns_done, k);
    must(rg_unit_rests(0), "R23 the threads do not come to rest: round", k, 0);
    gone_function(f, "R23 a turn still held"); gone_function(g, "R23 a turn still held");
  }
  put("ok    R23 a turn that ended before the wait for the turns began does not end that wait, nor count its thread awake: 100 rounds\n");
}

/* ── R24, R25: the room of a group, as the code of a program lays it: a head, the state of each line, the value of each, the lists of the lines read ── */
typedef struct { I n; signed char reads[8][4]; } Group;   /* the lines each reads, up to three, ended by -1 */
static const Group shapes[] = {
  { 2, {{-1}, {-1}} },
  { 3, {{-1}, {-1}, {0, -1}} },
  { 4, {{-1}, {-1}, {0, 1, -1}, {-1}} },
  { 5, {{-1}, {0, -1}, {0, -1}, {1, 2, -1}, {-1}} },
  { 8, {{-1}, {-1}, {-1}, {0, 1, 2, -1}, {-1}, {3, 4, -1}, {-1}, {5, 6, -1}} },
  { 6, {{-1}, {0, -1}, {0, -1}, {1, -1}, {-1}, {-1}} },
};
#define SHAPES (I)(sizeof shapes / sizeof shapes[0])
enum { HEAD = 16, ROOM = HEAD + 2 * 8 + 8 * 4 };
static V lines_by_others;
static I line_length(I q, I ns) { return ns ? 100 + (q * 977 + ns * 37) % 2600 : 0; }
/* line q of a group of shape s in room c: what it gives is one more than the sum of what it reads and its number; at a depth it makes a group of its own first */
static I grouped(I s, I ns, I deep);
static I line_done(I *c, I s, I q, I ns, I deep) {
  I v = q + 1;
  for (const signed char *r = shapes[s].reads[q]; *r >= 0; r++) {
    must(__atomic_load_n(&c[HEAD + *r], 2) == 0, "R24 a line begun before one it reads has ended: shape and line", s, q);
    v += OF(c[HEAD + shapes[s].n + *r]);
  }
  __atomic_add_fetch(&c[ROOM + q], 1, 5);
  spin(line_length(q, ns));
  if (deep) v += grouped((s + q) % SHAPES, ns, deep - 1) & 0;
  return v;
}
static I run_line(I f, I room, I q) {
  I *c = (I *)(room - rg_repr_room_word_offset());
  __atomic_add_fetch(&lines_by_others, 1, 5);
  rg_room_put(room, OF(q), INT(line_done(c, PART(f, 0), OF(q), PART(f, 1) & 0xffff, PART(f, 1) >> 16)));
  return 0;
}
static I grouped(I s, I ns, I deep) {
  I c[ROOM + 8], n = shapes[s].n, at = HEAD + 2 * n, want[8], sum = 0;
  must(rg_repr_room_head() == HEAD * 8, "R24 the head of a room", rg_repr_room_head(), HEAD * 8);
  for (I i = 0; i < HEAD; i++) c[i] = 0x7770777077707770; /* what a frame holds before */
  c[5] = n; c[6] = c[8] = 0;
  for (I q = 0; q < n; q++) {
    I m = 0, from = at;
    c[ROOM + q] = 0;
    for (want[q] = q + 1; shapes[s].reads[q][m] >= 0; m++) { c[++at] = shapes[s].reads[q][m]; want[q] += want[shapes[s].reads[q][m]]; }
    c[HEAD + q] = m ? (I)&c[from] : (I)&c[6];
    if (m) { c[from] = m; at++; }
  }
  I room = (I)c + rg_repr_room_word_offset(), f = function(run_line, s, ns | deep << 16);
  I early = (s + ns) % 3 ? -1 : n - 1; /* a line whose value is there before the group is offered */
  if (early >= 0 && shapes[s].reads[early][0] < 0) { rg_room_put(room, early, INT(early + 1)); c[ROOM + early] = 1; }
  rg_room_opened(room, f, n);
  for (I q = 0; q < n; q++) {
    I v;
    if (q == 0 || rg_room_mine(room, q) == YES) { v = INT(line_done(c, s, q, ns, deep)); rg_room_put(room, q, v); }
    else v = c[HEAD + n + q];
    must(OF(v) == want[q], "R24 a line gives another value: shape and line", s, q);
    must(c[ROOM + q] == 1, "R24 a line not done once: shape and line", s, q);
    sum += OF(v);
  }
  rg_room_ended(room);
  ends(f, "R24 a function still held"); ((I *)f)[-1] = 1; rg_drop(f);
  return sum;
}
static void r24(I processors) {
  I made = 0, begun = now();
  for (I k = 0; k < 40000; k++) for (I s = 0; s < SHAPES; s++, made++) grouped(s, k % 8 ? 0 : (k + 1) & 0xffff, 0);
  for (I k = 0; k < 20000; k++, made++) grouped(k % SHAPES, (k + 1) & 0xffff, 0);
  for (; processors > 1 && lines_by_others < 1000 && now() - begun < 40000000000; made++) grouped(made % SHAPES, made % 60000 + 1, 0);
  must(processors < 2 || lines_by_others >= 1000, "R24 lines another thread did, so the two met: at least 1000", lines_by_others, processors);
  put("ok    R24 every line of a group once, "); num(made); put(" groups: other threads did "); num(lines_by_others); put(" lines\n");
}
static void r25(void) {
  for (I k = 0; k < 400; k++) grouped(k % SHAPES, k % 5 ? k + 1 : 0, 2);
  put("ok    R25 groups in the lines of groups, three deep\n");
}

static void rested(I part) {
  if (rg_unit_rests(0)) return;
  put("FAIL  R"); num(part); put(" leaves a count of threads that is not the number of the threads it names\n"); sys(231, 1, 0, 0);
}
/* `ONLY` is the one part asked for, 0 for all */
#define RUN(part, does) if (ONLY == 0 || ONLY == part) { does; rested(part); }

I rg_program_main(void) {
  I p = __rg_pal_processors();
  first_thread_id = thread_id(); queue = rg_pra_queue_made(); inner = rg_pra_queue_made();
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
  RUN(17, r17(p))
  RUN(18, r18(p))
  RUN(19, r19(p))
  RUN(20, r20(p); r20_given_back(p))
  RUN(21, r21(p))
  RUN(22, r22(p))
  RUN(23, r23(p))
  RUN(24, r24(p))
  RUN(25, r25())
  if (ONLY == 0) { r6(); rested(6); }
  return 0;
}
