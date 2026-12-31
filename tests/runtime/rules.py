# The rules of rules.txt in a copy of the sources, each of them there or not as the environment says, and what the unit files say without each.
#   rules.py write TREE         said first: every rule whose text is not once in its file, and every check named that is not once in its unit. The copy at TREE is changed: every rule of the table asks the environment whether it stands, and every check of the unit files whether it is asked for
#   rules.py units              the unit files of the table, one a line
#   rules.py judge TREE FOLDER  FOLDER holds each unit file built, UNIT.x: every check named holds with all rules there, and fails with the one it is named beside left out
#   rules.py every TREE FOLDER  no judgement: beside each rule that names no check, every check that fails without it. It is how the checks of a rule just written are found
# The table: a rule is its sentence (`rule`), the file of stage 8 it stands in (`in`; one of another folder by its path in lib/), its text on one line (`text`), and what stands there where it can be left out (`left`, one or more
# lines). STANDS is true where the rule is there, GONE where it is left out, EITHER a b is a where it is there and b where it is not. Another `in` below a rule is the same
# rule at a second place. `fails UNIT: CHECK` names a check that fails without the rule, by the beginning of its name: the unit files are those the rules name so.
import re, sys, os, subprocess, time
HERE = os.path.dirname(os.path.abspath(__file__))
STAGE = '/src/main/ridgun/lib/middle/opt/%s.ridgun'
LIBRARY = '/src/main/ridgun/lib/%s.ridgun'
ASKS = '/src/main/ridgun/lib/common/compose.ridgun'
UNIT = '/src/test/ridgun/test %s.ridgun'
CHECK = re.compile(r'^        ([a-z]+[0-9]+) = (.*\b(?:check|clean|refuses|shows|lacks|takes|same|prints count|comes before) .*)$')
SECONDS = 600
SAID = r'''
-- Whether rule n stands: a test leaves one out by its number in the environment. Asked with `?` every rule stands, and each says when it is asked.
fn :: rule stands Int => Bool
      rule stands n =  (sys getenv "RIDGUN_RULE_OUT") ->
        | "?" =>
          echo "#{n}"
          True
        | out => out != (int to str n)

fn :: rule gone Int => Bool
      rule gone n =  not (rule stands n)

fn :: rule between Int A A => A
      rule between n a b =
        | rule stands n => a
        | otherwise => b

-- Whether the check on line k of a unit file is asked for: every one where the environment names none. One that is named says that it runs.
fn :: rule line Int => Bool
      rule line k =  (sys getenv "RIDGUN_RULE_LINES") ->
        | "" => line told k (sys getenv "RIDGUN_RULE_OUT")
        | ks => line named k (str contains ks ",{k},")

fn :: line named Int Bool => Bool
      line named _ False =  False
      line named k True =
        echo "@{k}"
        True

-- Whether one of these checks is asked for, by their lines: a group of checks none of which is asked for is not run. Asked with `?` a group says which they are, for
-- what it works out before its first check is for any of them.
fn :: rule lines [Int] => Bool
      rule lines own =  (sys getenv "RIDGUN_RULE_LINES") ->
        | "" => group told own (sys getenv "RIDGUN_RULE_OUT")
        | ks => list any own (k => str contains ks ",{k},")

fn :: group told [Int] String => Bool
      group told own "?" =
        echo "={str join (own map (k => int to str k)) ","}"
        True
      group told _ _ =  True

fn :: line told Int String => Bool
      line told k "?" =
        echo "@{k}"
        True
      line told _ _ =  True
'''

def table():
    rules = []
    for at, line in enumerate(open(HERE + '/rules.txt', encoding='utf-8').read().split('\n'), 1):
        if not line.strip() or line.startswith('#'): continue
        word, rest = line[:7].strip(), line[7:]
        if word == 'rule': rules.append({'says': rest, 'places': [], 'fails': []})
        elif word == 'in': rules[-1]['places'].append({'file': rest, 'text': None, 'left': []})
        elif word == 'text': rules[-1]['places'][-1]['text'] = rest
        elif word == 'left': rules[-1]['places'][-1]['left'].append(rest)
        elif word == 'fails': rules[-1]['fails'].append(tuple(rest.split(': ', 1)))
        else: sys.exit('FAIL  rules.txt:%d: no such word: %s' % (at, word))
    return rules, list(dict.fromkeys(u for r in rules for u, _ in r['fails']))

def number(text, n):
    for word, call in (('EITHER', 'rule between %d'), ('GONE', '(rule gone %d)'), ('STANDS', '(rule stands %d)')): text = re.sub(r'\b%s\b' % word, call % n, text)
    return text

def read(path): return open(path, encoding='utf-8', errors='replace').read()

# The checks of a unit file as it stands before it is changed, one a line and each counted in a sum: the number of the line, and what stands on it.
def checks(text): return {k: m.group(2) for k, m in ((k, CHECK.match(l)) for k, l in enumerate(text.split('\n'), 1)) if m and re.search(r'[( ]%s( \+|\)|$)' % m.group(1), text, re.M)}

def begins(check, line): return '"' + check in line

def write(tree):
    rules, units = table()
    held, bad = {}, 0
    for n, r in enumerate(rules, 1):
        for p in r['places']:
            path = tree + (LIBRARY if '/' in p['file'] else STAGE) % p['file']
            if path not in held: held[path] = read(path)
            times = held[path].count(p['text'])
            if times != 1: print('FAIL  the rule stands otherwise than this test knows (%d times in %s): %s: %s' % (times, p['file'], r['says'], p['text'])); bad = 1; continue
            if not re.search(r'\b(STANDS|GONE|EITHER)\b', '\n'.join(p['left'])): print('FAIL  the rule is left out always, none of STANDS, GONE and EITHER stands in its place: %s: %s' % (r['says'], p['text'])); bad = 1; continue
            held[path] = held[path].replace(p['text'], number('\n'.join(p['left']), n))
    held[tree + ASKS] = read(tree + ASKS) + SAID
    for u in units:
        text = read(tree + UNIT % u); asked = checks(text)
        for check in (c for r in rules for v, c in r['fails'] if v == u):
            times = sum(begins(check, name) for name in asked.values())
            if times != 1: print('FAIL  %d checks of the unit %s begin so: %s' % (times, u, check)); bad = 1
        with open(tree + UNIT % u + '.lines', 'w', encoding='utf-8') as f: f.write(''.join('%d\t%s\n' % kn for kn in asked.items()))
        held[tree + UNIT % u] = '\n'.join(asking(text.split('\n'), asked))
    for path, text in held.items():
        with open(path, 'w', encoding='utf-8') as f: f.write(text)
    return bad

# The checks `main` makes itself, parted by the values they read: two checks that read one value lie in one part, and a part none of whose checks is asked for is not run. Else
# a program that main compiles for one check is compiled for every rule, and does not end where it is the rule left out that ends it. The lines of `main`, with the sum
# of the parts in the place of its own checks, and the function that holds the parts.
def apart(lines, asked):
    at = next(k for k, l in enumerate(lines) if l == '      main =') + 1
    end = next(k for k in range(at, len(lines)) if not lines[k].startswith('        '))
    tail = next(k for k in range(at, end) if re.match(r'        (fails = |report \()', lines[k]))
    held = []
    for k in range(at, tail):
        bound = re.match(r'        ((?:_|[a-z]\w*)(?:, (?:_|[a-z]\w*))*) = ', lines[k])
        if bound: held.append((set(bound.group(1).split(', ')) - {'_'}, [k]))
        elif held and re.match(r'         |        --|$', lines[k]): held[-1][1].append(k)
        else: sys.exit('FAIL  `main` has a line that binds nothing: ' + lines[k].strip())
    # a word with `_` is a name of its own, or a value at the letters after it
    def read_in(line): return set(n for w in re.findall(r'\b[a-z]\w*', ' '.join(p if p[:1] != '"' else ' '.join(re.findall(r'(?<!\\)\{[^}]*\}', p)) for p in re.findall(r'"(?:\\.|[^"\\])*"|[^"]+', line))) for n in (w, w.split('_')[0]))
    def words(k): return read_in(lines[k])
    part = list(range(len(held)))
    def top(i):
        while part[i] != i: i = part[i]
        return i
    for i, (_, ks) in enumerate(held):
        read = set().union(*(words(k) for k in ks))
        for j in range(i):
            if held[j][0] & read: part[top(i)] = top(j)
    parts = {}
    for i in range(len(held)): parts.setdefault(top(i), []).append(i)
    out, sums = [], []
    for ks, own in ((sorted(k for i in v for k in held[i][1]), [n for i in v for n in held[i][0]]) for v in parts.values()):
        mine = [k + 1 for k in ks if k + 1 in asked]
        if not mine: continue
        sums.append(len(sums) + 1)
        out += ['fn :: checks apart%d => Int' % len(sums), '      checks apart%d =' % len(sums), '        | rule lines %s =>' % mine]
        out += ['  ' + l for k in ks for l in one(lines[k], k + 1, asked)]
        out += ['          ' + ' + '.join(re.match(r'        ([a-z0-9]+)', lines[k - 1]).group(1) for k in mine), '        | otherwise => 0', '']
    gone = {n for v in parts.values() for i in v for n in held[i][0]}
    last = lines[tail:end]
    lost = [n for n in re.findall(r'(?<=[ (])[a-z][a-z0-9]*(?= \+|\)$|$)', last[0]) if n in gone and not any(re.match(r'        %s = ' % n, lines[k - 1]) for k in asked)]
    if lost: sys.exit('FAIL  `main` adds up what this test does not know for checks: ' + ' '.join(lost))
    last[0] = re.sub(r'(?<=[ (])([a-z][a-z0-9]*)(?= \+|\)$|$)', lambda m: '0' if m.group(1) in gone else m.group(1), last[0])
    last[0] = re.sub(r'(fails = |report \()', lambda m: m.group(1) + ''.join('(checks apart%d) + ' % n for n in sums), last[0], count=1)
    last[0] = re.sub(r' \+ 0(?= |\)|$)', '', last[0])
    # a name of several words is no reader of the values called as its words are
    names = sorted({m.group(1) for m in (re.match(r'fn :: ([a-z][a-z0-9]*(?: [a-z][a-z0-9]*)+)', l) for l in lines) if m}, key=len, reverse=True)
    told = re.compile(r'\b(?:%s)\b' % '|'.join(names + [r'checks apart\d+']))
    def handed(line): return read_in(told.sub('', line))
    kept, read = [], set().union(*(handed(l) for l in last))
    for own, ks in reversed(held):
        if own & read:
            kept = [lines[k] for k in ks] + kept
            read |= set().union(*(handed(lines[k]) for k in ks))
    return at, end, kept + last + [''] + out[:-1]

# The functions that only add checks up, by their names: the lines each goes over, and the checks on them with those of the functions of this kind it calls.
def groups(lines, asked):
    held = {}
    for k in range(len(lines) - 1):
        name = re.match(r'^fn :: (.*) => Int$', lines[k])
        if not name or lines[k + 1] != '      %s =' % name.group(1): continue
        end = next((j for j in range(k + 2, len(lines)) if not lines[j].startswith('        ')), len(lines))
        held[name.group(1)] = (k, end, {n for n in asked if k + 1 < n - 1 < end})
    called = {g: {h for h in held if any('(%s)' % h in lines[j] for j in range(k + 2, end))} for g, (k, end, _) in held.items()}
    def under(g, seen):
        for h in called[g] - seen: seen = under(h, seen | {h})
        return seen
    return {k: (end, sorted(set().union(*(held[h][2] for h in under(g, {g}))))) for g, (k, end, _) in held.items()}

# The lines of a unit file with each check asked for by its line, and each function that only adds checks up asked for by those under it.
def asking(lines, asked):
    out, k = [], 0
    at, past, main = apart(lines, asked)
    held = groups(lines, asked)
    while k < len(lines):
        end, under = held.get(k, (0, []))
        if under:
            out += [lines[k], lines[k + 1], '        | rule lines %s =>' % under] + ['  ' + l for j in range(k + 2, end) for l in one(lines[j], j + 1, asked)] + ['        | otherwise => 0']
            k = end
        elif k == at: out += main; k = past
        else: out += one(lines[k], k + 1, asked); k += 1
    return out

def one(line, k, asked):
    m = CHECK.match(line) if k in asked else None
    return ['        %s = (rule line %d) ->' % (m.group(1), k), '          | True => ' + m.group(2), '          | False => 0'] if m else [line]

def named(tree, u): return {int(k): name for k, name in (l.split('\t', 1) for l in read(tree + UNIT % u + '.lines').split('\n') if l)}

# What unit u says with the rule `out` left out, of the checks on the lines given: the lines with FAIL, and how it ended, or that some of the checks never ran.
def run(folder, u, out, lines, seconds=SECONDS):
    env = {k: os.environ[k] for k in ('PATH', 'HOME', 'XDG_CACHE_HOME', 'RIDGUNC') if k in os.environ}
    env.update(RIDGUN_RULE_OUT=out, RIDGUN_RULE_LINES=''.join(',%d' % k for k in lines) + ',' if lines else '')
    try: p = subprocess.run([folder + '/' + u + '.x'], env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=seconds)
    except subprocess.TimeoutExpired: return [], 'does not end in %d s' % seconds
    said = p.stdout.decode('utf-8', 'replace')
    failed, last = [l for l in said.split('\n') if 'FAIL' in l], said.strip().split('\n')[-1]
    if p.returncode not in (0, 1) or not re.search(r'\[(PASS|FAIL)\] ', last): return failed, 'ends with %d: %s' % (p.returncode, last[:200])
    idle = sorted(set(lines) - {int(k) for k in re.findall(r'^@(\d+)$', said, re.M)})
    return failed, 'the checks on lines %s do not run' % idle if idle else ''

def judge(tree, folder):
    rules, units = table()
    names, bad = {u: named(tree, u) for u in units}, 0
    def at(u, check): return [k for k, name in names[u].items() if begins(check, name)]
    for u in units:
        asked = sorted({k for r in rules for v, check in r['fails'] if v == u for k in at(u, check)})
        if not asked: continue
        failed, end = run(folder, u, 'none', asked)
        if failed or end: print('FAIL  the unit %s with every rule there: %s %s' % (u, end, ' | '.join(failed)[:600])); bad = 1
    for n, r in enumerate(rules, 1):
        if not r['fails']: print('FAIL  no check is named for the rule: ' + r['says']); bad = 1
        for u in sorted({u for u, _ in r['fails']}):
            mine = [c for v, c in r['fails'] if v == u]
            failed, end = run(folder, u, str(n), [k for c in mine for k in at(u, c)])
            for c in mine:
                if any(c in l for l in failed): print('ok    "%s" fails without: %s' % (c, r['says']))
                else: print('FAIL  "%s" does not fail without: %s %s' % (c, r['says'], end)); bad = 1
    return bad

def every(tree, folder):
    rules, units = table()
    met = {}
    for u in units:
        env = dict(os.environ, RIDGUN_RULE_OUT='?', RIDGUN_RULE_LINES=''); of = []
        p = subprocess.Popen([folder + '/' + u + '.x'], env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        for l in p.stdout:
            if l[:1] == b'@': of = [int(l[1:])]
            elif re.match(rb'=\d+(,\d+)*$', l.strip()): of = [int(k) for k in l[1:].split(b',')]
            elif l[:1] == b'#': met.setdefault((int(l[1:]), u), set()).update(of)
        p.wait()
    for n, r in enumerate(rules, 1):
        if r['fails']: continue
        print('rule %d %s' % (n, r['says']))
        for u in units:
            ks = sorted(met.get((n, u), ()))
            if not ks: continue
            # the checks that ask for it, forty at a time from all over the file, until some fail
            parts = max(1, -(-len(ks) // 40)); tried, began = 0, time.time()
            for i in range(parts):
                mine = ks[i::parts]; tried += len(mine); failed, end = run(folder, u, str(n), mine, 120)
                if failed or end: break
            print('  %s: asked in %d checks, %d of %d tried fail in %.0f s %s' % (u, len(ks), len(failed), tried, time.time() - began, end))
            for l in failed: print('    ' + l[:260])
        sys.stdout.flush()
    return 0

if __name__ == '__main__':
    what = sys.argv[1]
    if what == 'units': print('\n'.join(table()[1])); sys.exit(0)
    sys.stdout.reconfigure(line_buffering=True)
    sys.exit({'write': write, 'judge': judge, 'every': every}[what](*sys.argv[2:]))
