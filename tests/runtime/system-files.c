/* tests/runtime/system-files.c: what the runtime reads of the files of the system (runtime/posix/posix.ll), over files the script writes.
 * N1  the name of a user on the first line, on one in the middle and on the last, which has no end of line.
 * N2  the address of a host on the first line, on one in the middle and on the last.
 * N3  a user no line has: the number as a text.
 * N4  the groups of the user on the first line, on one in the middle and on the last: the one whose number is that of the user.
 * N5  the address of a host no line has, asked of the server the last line of a file names: a process of this program that answers one question.
 * N6  a program run and waited for ends with its status; where the system keeps the end of no child (SIGCHLD ignored) none is told: -1.
 * N7  a program becomes no user and no group of a number that names none: -1, what the system reads as "leave it", and one past 32 bits.
 * N8  a line of 5 000 bytes read with nothing shown, from its input, is given whole.
 * User k has the name `uk` and the group `gk`; host k has the name `hk` and the address 10 and the three low bytes of k. The first of each is 1000.
 * Built with no library and run by run-system-files.sh; it ends with the number of the part that fails. */
typedef long long I; typedef unsigned char B;
extern I rg_str_alloc(I, I); extern I rg_int(I); extern I rg_sys_username(I); extern I rg_net_resolve(I); extern I rg_sys_user_groups(I); extern I rg_shell_exec(I); extern I rg_sys_setresuid(I); extern I rg_sys_setresgid(I); extern I rg_sys_read_pass(I);
extern void __rg_pal_exit(I);
static I call3(I n, I a, I b, I c) { I r; __asm__ volatile("syscall" : "=a"(r) : "a"(n), "D"(a), "S"(b), "d"(c) : "rcx", "r11", "memory"); return r; }
static void say(const char *s) { I n = 0; while (s[n]) n++; call3(1, 1, (I)s, n); }
/* `head` and the digits of n, `at` written; the length */
static I written(B *at, const char *head, I n) {
  B back[20]; I k = 0, m = 0; while (head[m]) { at[m] = (B)head[m]; m++; }
  do { back[k++] = (B)('0' + n % 10); n /= 10; } while (n); while (k) at[m++] = back[--k]; return m; }
static I dotted(B *at, I n) { I m = written(at, "10.", n >> 16); m += written(at + m, ".", (n >> 8) & 255); return m + written(at + m, ".", n & 255); }
/* whether the text t is the n bytes at p */
static int is(I t, const B *p, I n) { if (((I *)t)[1] != n) return 0; for (I i = 0; i < n; i++) if (((B *)(t + 16))[i] != p[i]) return 0; return 1; }
static I text(const B *p, I n) { I t = rg_str_alloc(n, n); for (I i = 0; i < n; i++) ((B *)(t + 16))[i] = p[i]; return t; }
static int user(I k) { B name[32]; return is(rg_sys_username(rg_int(k)), name, written(name, "u", k)); }
static int host(I k) { B name[32], ip[32]; I n = written(name, "h", k); return is(rg_net_resolve(text(name, n)), ip, dotted(ip, k)); }
/* whether the list of the groups of user k is the one text `gk`: a list is a store and its first place, the store its items and its end */
static int groups(I k) {
  B user[32], group[32]; I n = written(user, "u", k), m = written(group, "g", k); I *l = (I *)rg_sys_user_groups(text(user, n)), *st = (I *)l[1];
  return st[2] - l[2] == 1 && is(((I *)st[1])[l[2]], group, m); }
static I call(I n, I a, I b, I c, I d, I e, I f) {
  I r; register I r10 __asm__("r10") = d; register I r8 __asm__("r8") = e; register I r9 __asm__("r9") = f;
  __asm__ volatile("syscall" : "=a"(r) : "a"(n), "D"(a), "S"(b), "d"(c), "r"(r10), "r"(r8), "r"(r9) : "rcx", "r11", "memory"); return r; }
/* a process that answers one question at PORT of 127.0.0.1 with the address 10.1.2.3; its number, or less than 1 */
static I server(void) {
  B at[16] = { 2, 0, PORT >> 8, PORT & 255, 127, 0, 0, 1 }; I fd = call(41, 2, 2, 0, 0, 0, 0);
  if (fd < 0 || call(49, fd, (I)at, 16, 0, 0, 0) < 0) return 0;
  I child = call(57, 0, 0, 0, 0, 0, 0); if (child) { call(3, fd, 0, 0, 0, 0, 0); return child; }
  static const B answer[16] = { 0xC0, 12, 0, 1, 0, 1, 0, 0, 0, 0, 0, 4, 10, 1, 2, 3 }; B m[512]; int size = 16;
  I n = call(45, fd, (I)m, 496, 0, (I)at, (I)&size); if (n < 12) call(60, 1, 0, 0, 0, 0, 0);
  m[2] = 0x81; m[3] = 0x80; m[7] = 1; for (I i = 0; i < 16; i++) m[n + i] = answer[i];
  call(44, fd, (I)m, n + 16, 0, (I)at, 16); call(60, 0, 0, 0, 0, 0, 0); return 0; }
#if !defined LAST || !defined PORT
#error the script gives the number of the last line and the port of the server
#endif
I rg_program_main(void) {
  B none[32]; I n = written(none, "", LAST + 1);
  if (!user(1000) || !user((1000 + LAST) / 2) || !user(LAST)) { say("FAIL  N1 a user is not found\n"); __rg_pal_exit(1); }
  if (!host(1000) || !host((1000 + LAST) / 2) || !host(LAST)) { say("FAIL  N2 a host is not found\n"); __rg_pal_exit(2); }
  if (!is(rg_sys_username(rg_int(LAST + 1)), none, n)) { say("FAIL  N3 a user no line has is given a name\n"); __rg_pal_exit(3); }
  if (!groups(1000) || !groups((1000 + LAST) / 2) || !groups(LAST)) { say("FAIL  N4 the group of a user is not found\n"); __rg_pal_exit(4); }
  I child = server(); if (child < 1) { say("FAIL  N5 the server is not started\n"); __rg_pal_exit(5); }
  int known = is(rg_net_resolve(text((const B *)"asked", 5)), (const B *)"10.1.2.3", 8); call(62, child, 9, 0, 0, 0, 0); call(61, child, 0, 0, 0, 0, 0);
  if (!known) { say("FAIL  N5 the server of the last line is not asked\n"); __rg_pal_exit(5); }
  I run = text((const B *)"exit 3", 6), leave[4] = { 1, 0, 0, 0 }; I ended = rg_shell_exec(run);
  call(13, 17, (I)leave, 0, 8, 0, 0); I untold = rg_shell_exec(run); leave[0] = 0; call(13, 17, (I)leave, 0, 8, 0, 0);
  if (ended != rg_int(3) || untold != rg_int(-1)) { say("FAIL  N6 the end of a program is told otherwise than it was\n"); __rg_pal_exit(6); }
  if (rg_sys_setresuid(rg_int(-1)) != rg_int(-1) || rg_sys_setresuid(rg_int(4294967295)) != rg_int(-1) || rg_sys_setresgid(rg_int(4294967296)) != rg_int(-1)) {
    say("FAIL  N7 a program is told it became a user or a group no number names\n"); __rg_pal_exit(7); }
  int ends[2]; static B line[5001]; for (I i = 0; i < 5000; i++) line[i] = (B)('a' + i % 26);
  line[5000] = 10; call(22, (I)ends, 0, 0, 0, 0, 0); call(1, ends[1], (I)line, 5001, 0, 0, 0); call(33, ends[0], 0, 0, 0, 0, 0);
  if (!is(rg_sys_read_pass(text((const B *)"", 0)), line, 5000)) { say("FAIL  N8 a long line is cut\n"); __rg_pal_exit(8); }
  say("ok    a program that ends, one whose end is not told, a number that names no one and a line of 5 000 bytes are each said as they are\n");
  say("ok    each user, host and group of the files is found, one no line has is not, and the server of the last line is asked\n"); __rg_pal_exit(0); return 0; }
