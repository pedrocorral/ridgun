# one_function.py add SRC           a function more in the sources SRC (src/main/ridgun), called where the version is printed
# one_function.py compare A B       the texts LLVM reads of the two trees, function by function: 0 when they differ in the one added and the one that calls it alone
# one_function.py moved B OUT       the text B with two lines of one function each in the place of the other: what the comparison must see
# one_function.py twins             whose the functions of a few texts written here are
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

# The functions of the source that the texts `more` holds beyond those of `less` are of. With the names left out two functions may have one text (two entries that ask the
# same and call their rounds), so a text there was once more is of the one it was not of before, and not of every one that has it.
def besides(more, less):
    def of(fs):
        held = {}
        for f in fs: held.setdefault(bare(f), []).append(owner(f))
        return held
    M, L = of(more), of(less); found = set()
    for t, has in M.items():
        had = L.get(t, [])
        if len(has) > len(had): found |= set(has) - set(had) or set(has)
    return found

def compare(p, q):
    a, b = functions(p), functions(q)
    if len(a) < 5000: sys.exit('FAIL  one function: only %d functions were read of the compiler' % len(a))
    A, B = Counter(map(bare, a)), Counter(map(bare, b)); x, y = A - B, B - A
    mine, theirs = besides(a, b), besides(b, a)
    print('one function more: %d functions and %d, of which %d the same but for the numbers in their names' % (len(a), len(b), sum((A & B).values())))
    if len(mine) == 1 and mine <= theirs and len(theirs - mine) == 1:
        print('ok    one function: the one added and the one that calls it, %s, are the only ones with another text' % sorted(mine)[0]); return
    print('FAIL  one function: %d functions of the source have another text and not one, and %d are new and not one: %s' % (len(mine), len(theirs - mine), ', '.join(sorted(re.match(r'define .*?@([\w.$]+)\(', f)[1] for f in b if bare(f) in y and owner(f) not in mine)[:8])))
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

# Texts of a few functions written here: the added one has the text of another, and then a third function of the source has one more too.
def twins():
    def text(name, called): return 'define i64 @rg_p_%s(i64 %%a) {\n  %%r = call i64 @rg_p_%s(i64 %%a)\n  ret i64 %%r\n}\n' % (name, called)
    before = [text('o1000001.', 'bo1000001.'), text('o1000002.', 'bo1000002.'), text('o2000001.', 'bo2000001.')]
    if besides(before + [text('o3000001.', 'bo3000001.')], before) != {'3000001'}: sys.exit('FAIL  one function: one more with the text of another is taken for more than itself')
    if besides(before + [text('o3000001.', 'bo3000001.'), text('ro2000001.', 'bo2000001.')], before) != {'3000001'}: sys.exit('FAIL  one function: a copy of one that has the same text already is another function of the source')
    if besides(before + [text('o3000001.', 'bo3000001.'), text('o4000001.', 'bo4000001.')], before) != {'3000001', '4000001'}: sys.exit('FAIL  one function: two more are taken for one')
    print('ok    one function: one more with the text of another is itself alone, and two more are two')

{'add': add, 'compare': compare, 'moved': moved, 'twins': twins}[sys.argv[1]](*sys.argv[2:])
