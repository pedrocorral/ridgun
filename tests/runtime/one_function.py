# one_function.py add SRC           a function more in the sources SRC (src/main/ridgun), called where the version is printed
# one_function.py compare A B       the texts LLVM reads of the two trees, function by function: 0 when they differ in the one added and the one that calls it alone
# one_function.py moved B OUT       the text B with two lines of one function each in the place of the other: what the comparison must see
# tests/runtime/run-one-function.sh reads it.
import re, sys, difflib
from collections import Counter

def replaced(path, a, b):
    s = open(path, encoding='utf-8').read()
    if s.count(a) != 1: sys.exit('FAIL  one function: %s holds %d times: %s' % (path, s.count(a), a))
    open(path, 'w', encoding='utf-8').write(s.replace(a, b))

def add(root):
    a = 'fn :: toolchain version => String\n'
    replaced(root + '/lib/common/version.ridgun', a, '''fn :: toolchain letters Int String => String
      toolchain letters n told =
        | n <= 0 => told
        | otherwise => toolchain letters (n - 1) (told + (int to str n))

''' + a)
    replaced(root + '/ridgunc/main.ridgun', 'echo "ridgunc {toolchain version} ', 'echo "ridgunc {toolchain letters (list len (cli args)) (toolchain version)} ')

def functions(path):
    out, body = [], None
    for l in open(path, encoding='latin-1'):
        if l.startswith('define '): body = []
        if body is not None: body.append(l)
        if l.startswith('}') and body is not None: out.append(''.join(body)); body = None
    return out

# the text with no number that a declaration more moves: those of the names of functions, of the texts of a pool and of the notes of LLVM
def bare(s): return re.sub(r'!\d+', '!', re.sub(r'@(rg_p|rg_pool|rg_v)[\w.$]*', r'@\1', s))

# whose a function is: the number in the source that each name made of it ends with, its copies, its codes and the loops taken out of it with it
def owner(t):
    name = re.match(r'define .*?@([\w.$]+)\(', t)[1]
    return (re.findall(r'o(\d{6,})\.', name)[-1:] or [name])[0]

def compare(p, q):
    a, b = functions(p), functions(q)
    if len(a) < 5000: sys.exit('FAIL  one function: only %d functions were read of the compiler' % len(a))
    A, B = Counter(map(bare, a)), Counter(map(bare, b)); x, y = A - B, B - A
    mine, theirs = {owner(f) for f in a if bare(f) in x}, {owner(f) for f in b if bare(f) in y}
    print('one function more: %d functions and %d, of which %d the same but for the numbers in their names' % (len(a), len(b), sum((A & B).values())))
    if len(mine) == 1 and mine <= theirs and len(theirs - mine) == 1:
        print('ok    one function: the one added and the one that calls it, %s, are the only ones with another text' % sorted(mine)[0]); return
    print('FAIL  one function: %d functions of the source have another text and not one, and %d are new and not one' % (len(mine), len(theirs - mine)))
    rest = [f for f in b if bare(f) in y]
    for f in [f for f in a if bare(f) in x][:6]:
        g = next((g for g in rest if owner(g) == owner(f)), '')
        for l in [l for l in difflib.unified_diff(bare(f).split('\n'), bare(g).split('\n'), lineterm='', n=0) if l[:3] not in ('---', '+++', '@@ ')][:4]: print('   ', l[:200])
    sys.exit(1)

def moved(p, out):
    t = open(p, encoding='latin-1').read(); fs = functions(p)
    for f in fs:
        L = f.split('\n')
        for i in range(1, len(L) - 2):
            if L[i].startswith('  ') and L[i + 1].startswith('  ') and bare(L[i]) != bare(L[i + 1]) and ' = ' in L[i] and ' = ' in L[i + 1]:
                M = L[:i] + [L[i + 1], L[i]] + L[i + 2:]
                open(out, 'w', encoding='latin-1').write(t.replace(f, '\n'.join(M), 1)); return
    sys.exit('FAIL  one function: no function has two lines to move')

{'add': add, 'compare': compare, 'moved': moved}[sys.argv[1]](*sys.argv[2:])
