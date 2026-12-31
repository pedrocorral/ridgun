/* tests/runtime/limits.c: the limits a program sets, and what the system refuses it, asked of the runtime alone (core/system.ll, agents.ll, binop.ll).
 * L1  a thread in a `with timeout` gives no other thread a limit: a turn another does meanwhile has none.
 * L2  who takes places of a range has, while it does them, the limit of the thread that offered it, and none of it after; what it nests ends for it alone.
 * L3  a thousand of them nest, each a little shorter than the one around it: at each end the one around is in force again.
 * L4  a limit in the past, however far, has nothing left, and is not taken for none.
 * L5  an answer waited for until a time in the past, however far, is late at once; one whose time has no end within a word is taken when it comes.
 * L6  a mode is one of the six the requirement names; any other text opens nothing, and the answer says so.
 * L7  the first items of a list put back before the rest are the list itself, one item or a thousand; other items are a list of their own.
 * L9  a tensor of 2^59 - 1 elements is asked of the system, which has no such block, and one of 2^59 stops for its count; so does the tensor of many side by side,
 *     also where the bytes of the product are 0 in a word, and none is given a smaller block than its count says.
 * With SHORT, L8: a folder reads as a file that cannot be read, "", and one the system refuses at its second read ends the program (the script gives the runtime the read below).
 * Built with no library and run by run-limits.sh; it ends with the number of the part that fails. */
typedef long I;
typedef volatile I V;
extern I rg_alloc(I), rg_str_alloc(I, I), rg_int(I), rg_drop(I), rg_clone(I);
extern I rg_timeout_enter(I), rg_deadline(void), rg_remaining_ms(void), rg_now_ms(void);
extern void rg_timeout_exit(void), rg_work_settle(void);
extern I rg_start(I), rg_range_offered(I, I, I, I), rg_range_ended(I), rg_part_taken(I);
extern I rg_reply_made(void), rg_reply_put(I, I), rg_reply_taken_within(I, I);
extern I rg_sys_open_mode(I, I), rg_read_file_text(I);
extern I rg_list_alloc(I, I), rg_list_at(I, I), rg_list_drop(I, I), rg_list_concat(I, I);
extern I rg_t_new(I, I), rg_t_over(I, I, I, I), rg_data_new(I), rg_interleave(I, I);
extern void __rg_pal_exit(I);
enum { YES = 6, FUNCTION = 6, HELD = 1 << 20 };
#define INT(n) (((n) << 1) | 1)
#define FAR ((I)1 << 62)
static I call(I n, I a, I b, I c) { I r; __asm__ volatile("syscall" : "=a"(r) : "a"(n), "D"(a), "S"(b), "d"(c) : "rcx", "r11", "memory"); return r; }
static void say(const char *s) { I n = 0; while (s[n]) n++; call(1, 1, (I)s, n); }
static void must(int ok, I part, const char *what) { if (!ok) { say("FAIL  "); say(what); say("\n"); __rg_pal_exit(part); } }
static I text(const char *s) { I n = 0; while (s[n]) n++; I t = rg_str_alloc(n, n); for (I i = 0; i < n; i++) ((char *)(t + 16))[i] = s[i]; return t; }

I unit_read(I fd, I to, I n) { static V reads; I got = call(0, fd, to, n < 5 ? n : 5); return got > 0 && ++reads > 1 ? -5 : got; }

#ifdef SHORT
I rg_program_main(void) {
  must(((I *)rg_read_file_text(text("/")))[1] == 0, 8, "L8 a folder is not read as a file that cannot be");
  rg_read_file_text(text("/etc/passwd")); must(0, 9, "L8 a file refused after its first bytes is given as a shorter one"); return 0; }
#else
static void nap(I ms) { I t[2] = {ms / 1000, ms % 1000 * 1000000}; call(35, (I)t, 0, 0); }
static int comes(V *what) { for (I k = 0; k < 5000; k++) { if (*what) return 1; nap(1); } return 0; }
/* a function value whose code is a function in C, as in ranges.c */
typedef I (*Code)(I, I, I);
extern char program_code[];
__asm__(".text\nprogram_code:\n  call program_run\n  ret $8\n");
/* A function value is given to its code, which lets it go (16 R2). */
__attribute__((used)) I program_run(I f, I a, I b) { I r = ((Code)*(I *)(f + 32))(f, a, b); rg_drop(f); return r; }
static I function(Code code) { I *p = (I *)rg_alloc(48); p[0] = HELD; p[1] = FUNCTION | 2 << 8; p[2] = (I)program_code; p[3] = INT(0); p[4] = INT(0); p[5] = (I)code; return (I)(p + 1); }
static V turned, seen, before, during, nested, reply;
static I turn(I f, I a, I b) { (void)f; (void)a; (void)b; seen = rg_deadline(); turned = 1; return INT(0); }
static I places(I f, I a, I b) {
  (void)f; (void)a; (void)b; during = rg_deadline(); rg_timeout_enter(1000); nested = rg_deadline(); rg_timeout_exit(); nested = during == rg_deadline() && nested < during; turned = 1; return INT(0); }
static I answers(I f, I a, I b) { (void)f; (void)a; (void)b; nap(20); rg_reply_put(INT(7), reply); return INT(0); }
/* a list of the numbers from `from` on */
static I list(I from, I n) { I l = rg_list_alloc(n, n); for (I i = 0; i < n; i++) *(I *)rg_list_at(l, i) = INT(from + i); return l; }
#define STORE(l) (((I *)(l))[1])
#define KIND(l) (*(I *)(l))

static void limits_of_threads(void) {
  rg_timeout_enter(60000); before = rg_deadline(); rg_start(function(turn));
  must(comes(&turned), 1, "L1 the turn is not done"); must(seen == 0, 1, "L1 a turn of another thread has the limit of this one"); turned = 0;
  I r = rg_range_offered(INT(0), INT(1), YES, function(places));
  must(comes(&turned), 2, "L2 nobody takes the place"); must(during == before, 2, "L2 who takes a place has not the limit of its range"); must(nested, 2, "L2 what a place nests does not end for it");
  rg_range_ended(r); must(rg_deadline() == before, 2, "L2 the thread of the range has another limit after it"); turned = 0; rg_start(function(turn));
  must(comes(&turned) && seen == 0, 2, "L2 who took a place keeps the limit of its range"); rg_timeout_exit(); must(rg_deadline() == 0, 1, "L1 the limit lasts after its end");
}
static void nested_limits(void) {
  static I ends[1000];
  for (I k = 0; k < 1000; k++) { rg_timeout_enter(9000000 - 1000 * k); ends[k] = rg_deadline(); must(k == 0 || ends[k] < ends[k - 1], 3, "L3 a limit is not that of the innermost"); }
  for (I k = 999; k >= 0; k--) { must(rg_deadline() == ends[k], 3, "L3 the limit around one that has ended is not in force again"); rg_timeout_exit(); }
  must(rg_deadline() == 0 && rg_remaining_ms() == -1, 3, "L3 a limit is left when all have ended");
}
static const I past[4] = {0, -5, -FAR, -FAR - FAR};
static void limits_past(void) {
  for (I k = 0; k < 4; k++) { rg_timeout_enter(past[k]); must(rg_remaining_ms() == 0, 4, "L4 a limit in the past is taken for none"); rg_timeout_exit(); }
}
static void answers_awaited(void) {
  I ok = 0;
  for (I k = 0; k < 4; k++) { reply = rg_reply_made(); I late = rg_reply_taken_within(reply, past[k]); rg_reply_put(INT(7), reply); I there = rg_reply_taken_within(reply, past[k]); ok = KIND(there); must(KIND(late) != ok, 5, "L5 an answer nobody gave came"); }
  reply = rg_reply_made(); rg_start(function(answers)); must(KIND(rg_reply_taken_within(reply, FAR + (FAR - 1))) == ok, 5, "L5 an answer waited for with no end in sight is late");
}
static void files_opened(void) {
  static const char *const modes[] = {"r", "w", "a", "rw", "w+", "a+"}, *const others[] = {"", "x", "R", "rb", "r+", "wr", "rw+", "read", " r"};
  for (I k = 0; k < 6; k++) must(rg_sys_open_mode(text("/dev/null"), text(modes[k])) > INT(0), 6, "L6 a mode does not open");
  for (I k = 0; k < 9; k++) must(rg_sys_open_mode(text("/dev/null"), text(others[k])) == INT(-22), 6, "L6 a text that is no mode opens a file");
}
static void lists_put_back(void) {
  static const I counts[] = {1, 4, 5, 64, 1000};
  for (I k = 0; k < 5; k++) {
    I n = counts[k], whole = list(0, n + 10), rest = rg_list_drop(whole, INT(n)), again = rg_list_concat(list(0, n), rg_clone(rest)); must(STORE(again) == STORE(whole), 7, "L7 what is put back on a list is copied");
    I other = list(0, n); *(I *)rg_list_at(other, n - 1) = INT(-1); I new = rg_list_concat(other, rg_clone(rest)); must(STORE(new) != STORE(whole) && *(I *)rg_list_at(new, n - 1) == INT(-1) && *(I *)rg_list_at(new, n) == INT(n), 7, "L7 other items are taken for those of the list"); }
}
/* Whether a program that does this alone stops with status 1 and one message that ends as said; the first two make a tensor of n elements, the others k of n side by side,
 * whose heads say n and whose data nothing reads before the count is asked. */
static I tensors(I n, I k) { static I dims[1]; dims[0] = n; I l = rg_list_alloc(k, k); for (I i = 0; i < k; i++) *(I *)rg_list_at(l, i) = rg_t_over(1, (I)dims, rg_data_new(8), 1); return l; }
static int stops(I n, I k, I lg, const char *end) {
  int ends[2]; char got[200]; I read = 0, r, status = 0, len = 0; call(22, (I)ends, 0, 0); I child = call(57, 0, 0, 0);
  if (child == 0) { call(33, ends[1], 2, 0); if (k == 0) rg_t_new(1, n); else rg_interleave(tensors(n, k), lg); call(231, 0, 0, 0); }
  call(3, ends[1], 0, 0); while (read < 200 && (r = call(0, ends[0], (I)got + read, 200 - read)) > 0) read += r;
  call(3, ends[0], 0, 0); __asm__ volatile("mov %4, %%r10; syscall" : "=a"(r) : "a"(61L), "D"(child), "S"(&status), "r"(0L), "d"(0L) : "rcx", "r10", "r11", "memory");
  while (end[len]) len++;
  if ((status & 0xffff) != 1 << 8 || read < len) return 0;
  for (I i = 0; i < len; i++) if (got[read - len + i] != end[i]) return 0;
  return 1;
}
#define MOST ((I)1 << 59)
static const char far[] = " bytes or more asked for in one block: no address reaches so far\n", over[] = "runtime error: a tensor of more elements than a machine has memory to hold\n";
static void counts_of_elements(void) {
  must(stops(MOST - 1, 0, 0, far), 9, "L9 a tensor of one element under the limit is not asked of the system");
  must(stops(MOST, 0, 0, over) && stops(MOST * 4, 0, 0, over) && stops(-1, 0, 0, over), 9, "L9 a tensor at the limit, or whose bytes are 0 in a word, is not refused for its count");
  for (I lg = 0; lg < 4; lg++) {
    must(stops(MOST / 64, 64, lg, over), 9, "L9 tensors side by side that are at the limit are not refused for their count");
    must(stops(MOST / 2, 64, lg, over), 9, "L9 tensors side by side whose bytes are 0 in a word are not refused for their count"); }
  must(stops(MOST / 64 - 1, 64, 3, far), 9, "L9 tensors side by side under the limit are not asked of the system");
}
/* PARTS says which run, a bit for each from L1 and L2 on: all, but where the script is asked to show one alone */
#ifndef PARTS
#define PARTS 127
#endif
I rg_program_main(void) {
  static void (*const parts[])(void) = {limits_of_threads, nested_limits, limits_past, answers_awaited, files_opened, lists_put_back, counts_of_elements};
  for (I k = 0; k < 7; k++) if (PARTS >> k & 1) parts[k]();
  rg_work_settle(); say("ok    a limit is its thread's, nests without a bound and is never taken for none; a mode is one of six; what is put back on a list is the list; a tensor of a count past the limit is refused\n"); __rg_pal_exit(0); return 0; }
#endif
