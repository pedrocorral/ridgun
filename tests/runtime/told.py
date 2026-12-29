# told.py LINES: runs what src/test/ridgun/told.ridgun prints. An operation whose comparison is taken away has to say the same with it and without
# it, for every pair of words below; one that keeps it and leaves the flags as they were has to differ somewhere, or this would see no wrong answer.
import ctypes, itertools, mmap, sys
WORDS = [0, 1, 2, 5, 7, 256, 1000, (1 << 64) - 7, (1 << 64) - 1000, 1 << 31, 1 << 32, 1 << 40, 1 << 55, 1 << 62, 1 << 63, (1 << 63) + 1, (1 << 64) - 1, (1 << 64) - 256, 0xFFFFFFFF00000000]
SEEN = {0: 'zero', 1: 'one', 1 << 63: 'the highest bit alone', 1 << 32: 'a lower half of zeros'}
page = mmap.mmap(-1, 4096, prot=mmap.PROT_READ | mmap.PROT_WRITE | mmap.PROT_EXEC)
kind = ctypes.CFUNCTYPE(ctypes.c_uint64, ctypes.c_uint64, ctypes.c_uint64, ctypes.POINTER(ctypes.c_uint64))
start = ctypes.addressof(ctypes.c_char.from_buffer(page))
def ran(code):
    page[0:len(code)] = code
    f = kind(start)
    return [f(a, b, ctypes.byref(ctypes.c_uint64(b))) for a, b in itertools.product(WORDS, WORDS)]
bad = taken = kept = 0
for line in open(sys.argv[1], encoding='utf-8'):
    name, left, asked, bare = line.rstrip('\n').split(';')
    one, two = (ran(bytes(int(x) for x in s.split(','))) for s in (asked, bare))
    if left == 'True':
        taken += 1
        never = name.startswith('alu1 by ')  # an or with a number that is not zero leaves no zero
        if one != two or len(set(one)) != (1 if never else 2):
            bad += 1
            print('FAIL  %s: its comparison is taken away and %s' % (name, 'the answers differ' if one != two else 'every answer is the same'))
    else:
        kept += 1
        if name != 'a product' and one == two:
            bad += 1
            print('FAIL  %s: its comparison is kept and no pair of words needs it' % name)
made = {a ^ b for a, b in itertools.product(WORDS, WORDS)}
for w in SEEN:
    if w not in made: bad += 1; print('FAIL  no pair of words leaves ' + SEEN[w])
if not (taken and kept): bad += 1; print('FAIL  %d operations without the comparison and %d with it' % (taken, kept))
if not bad: print('ok    %d operations say whether their word is zero, with the comparison and without it, on %d pairs of words; %d keep it' % (taken, len(WORDS) ** 2, kept))
sys.exit(1 if bad else 0)
