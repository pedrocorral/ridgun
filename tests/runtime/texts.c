/* tests/runtime/texts.c: the comparison of two texts alone (runtime/core/binop.ll), over texts laid by hand.
 * X1  every length from 0 to 72 and every place of a byte that differs, by its lowest bit and by its highest: equal exactly when every
 *     byte is, whatever lies after the last byte in either block; the order of the two is that of their bytes.
 * X2  a text whose last word is the last of the memory it lies in: nothing after it is read.
 * X3  texts of two lengths, one the start of the other, are two texts.
 * X4  the block of a text the runtime makes, of every length to 5 000 and of a buffer turned into one, begins at a multiple of 8 and is of
 *     whole words: the last word of a text may be read whole.
 * Built with no library and run by run-texts.sh; it ends with the number of the part that fails. */
typedef unsigned long long W; typedef long long I; typedef unsigned char B;
extern I rg_str_alloc(I, I); extern I rg_str_cap(I); extern void rg_buf_init(I, I); extern void rg_buf_bytes(I, I, I); extern I rg_buf_str(I); extern I rg_text_equal(I, I); extern I rg_text_compare(I, I); extern void __rg_pal_exit(I);
static I call6(I n, I a, I b, I c, I d, I e, I f) {
  I r; register I r10 __asm__("r10") = d; register I r8 __asm__("r8") = e; register I r9 __asm__("r9") = f;
  __asm__ volatile("syscall" : "=a"(r) : "a"(n), "D"(a), "S"(b), "d"(c), "r"(r10), "r"(r8), "r"(r9) : "rcx", "r11", "memory"); return r; }
static void say(const char *s) { I n = 0; while (s[n]) n++; call6(1, 1, (I)s, n, 0, 0, 0); }
static int same(I a, I b) { return (int)(rg_text_equal(a, b) & 1); }
/* a text of n bytes in block w: byte i is 1 + 37 i, and what the last word holds after them is `after` */
static I text(W *w, I n, B after) {
  B *p = (B *)(w + 3); I room = (n + 7) & ~7LL; w[0] = 1; w[1] = 1; w[2] = (W)n;
  for (I i = 0; i < room; i++) p[i] = i < n ? (B)(1 + 37 * i) : after;
  return (I)(w + 1); }
static W one[16], two[16];
static int bytes(void) {
  static const B rest[3] = { 0, 0x5a, 0xff };
  for (I n = 0; n <= 72; n++) for (int g = 0; g < 9; g++) {
    I a = text(one, n, rest[g / 3]), b = text(two, n, rest[g % 3]);
    if (!same(a, b) || !same(b, a) || !same(a, a) || rg_text_compare(a, b) != 0) return 0;
    for (I p = 0; p < n; p++) for (int bit = 1; bit <= 128; bit *= 128) {
      B *q = (B *)(two + 3) + p, was = *q; *q = was ^ (B)bit;
      I o = rg_text_compare(a, b); int below = was < *q;
      if (same(a, b) || same(b, a) || (o < 0) != below || o == 0) return 0;
      *q = was; } }
  return 1; }
static int edge(void) {
  I size = 4096, at = call6(9, 0, 2 * size, 3, 0x22, -1, 0);
  if (at < 0 || call6(10, at + size, size, 0, 0, 0, 0) != 0) return 0;
  for (I n = 0; n <= 72; n++) {
    I room = 24 + ((n + 7) & ~7LL); I a = text((W *)(at + size - room), n, 7), b = text(two, n, 9);
    if (!same(a, b) || !same(b, a) || rg_text_compare(a, b) != 0) return 0; }
  return 1; }
static int starts(void) {
  for (I n = 0; n <= 72; n++) for (I m = 0; m <= 72; m++) {
    I a = text(one, n, 1), b = text(two, m, 1); I o = rg_text_compare(a, b);
    if (same(a, b) != (n == m) || (o < 0) != (n < m) || (o > 0) != (n > m)) return 0; }
  return 1; }
static int whole(void) {
  static B bytes[5000]; W buffer[8];
  for (I n = 0; n <= 5000; n++) {
    I made = rg_str_alloc(n, n), room = rg_str_cap(made);
    if (made % 8 != 0 || room < n || room % 8 != 0) return 0;
    rg_buf_init((I)buffer, 16); rg_buf_bytes((I)buffer, (I)bytes, n); made = rg_buf_str((I)buffer); room = rg_str_cap(made);
    if (made % 8 != 0 || room < n || room % 8 != 0) return 0; }
  return 1; }
I rg_program_main(void) {
  static int (*const part[4])(void) = { bytes, edge, starts, whole };
  static const char *const good[4] = { "ok    X1 equal exactly when every byte is\n", "ok    X2 nothing after the last word is read\n", "ok    X3 the start of a text is another text\n", "ok    X4 the block of a text is of whole words\n" };
  for (int k = 0; k < 4; k++) { if (!part[k]()) { say("FAIL  X"); static char d[3] = "0\n"; d[0] = (char)('1' + k); say(d); __rg_pal_exit(k + 1); } say(good[k]); }
  __rg_pal_exit(0); return 0; }
