# asked_texts.py BEFORE NOW: what the compiler tells its user is not made less than it was unless a row says why (FINDINGS E1096)
#   BEFORE and NOW are two trees, of the version before and of this one. A message is a text of src/main; a hole `{...}` of it and a number are one mark, for a test says the number that stood there.
# A message is gone when no message of today holds it, nor do several said one after the other: the end of one, whole ones, the beginning of one (`joined`). A test asks for a text, a string of a unit or a
# script or an expected line of a case; it asks for one that is gone when it is a part of it or holds it. That is refused
#   - when a test of today asks so, and
#   - when a test of the version before did and no test of today does: the test was made to ask for less with the message,
# unless tests/changed-texts.txt of NOW names the text with its row of docs/compiler/FINDINGS.md: `<row> <text>`. A line of it that speaks of nothing that is gone is refused too: the list is of this
# version alone.
import glob,os,re,sys
STRING=re.compile(r'"((?:[^"\\]|\\.)*)"'); LEAST=12; PART=8     # letters of a text asked for, and of a part of a joined one: a shorter one is a word, which any text may hold
MADE=re.compile(r'src/main/.*(?:x86rt|arm64rt|wasmrt|prelude)\.ridgun$')     # files written by a script from others
def read(path):
    try: return open(path,encoding='utf-8').read().split('\n')
    except (UnicodeDecodeError,IsADirectoryError): return []
def files(tree,*places): return sorted(f[len(tree)+1:] for p in places for f in glob.glob(tree+'/'+p+'/**/*',recursive=True) if os.path.isfile(f))
def plain(text): return text.replace('\\"','"')
MARK='\0'
def marked(text): return re.sub(r'\{[^{}]*\}|[0-9]+',MARK,plain(text))
# The messages of a tree.
def messages(tree):
    out=set()
    for f in files(tree,'src/main/ridgun'):
        if f.endswith('.ridgun') and not MADE.match(f):
            for l in read(tree+'/'+f):
                if not l.lstrip().startswith('--'): out|={marked(x) for x in STRING.findall(l)}
    return out-{''}
# Every text a test of a tree asks for, with the first place that does.
def asked(tree):
    out={}
    for f in files(tree,'src/test','tests'):
        if '/installed/' in f or f=='tests/changed-texts.txt' or '/__pycache__/' in f: continue
        for i,l in enumerate(read(tree+'/'+f),1):
            for x in [plain(x) for x in STRING.findall(l)]+re.findall(r"'((?:[^'\\]|\\.)*)'",l)+re.findall(r'^--\s+(?:expect-build-error:\s*)?(.*)$',l):
                if len(x)>=LEAST: out.setdefault(marked(x),(f'{f}:{i}',x))
    return out
# Whether messages said one after the other hold a text: it begins in the end of one, goes on with whole ones and ends in the beginning of one, each part of it PART letters at least; the mark that
# closes what a message opened, a letter or two, may stand alone at its end.
def joined(text,here):
    ends=[k for k in range(PART,len(text)) if any(m.endswith(text[:k]) for m in here)]; done=set()
    while ends:
        k=ends.pop(); done.add(k); rest=text[k:]
        if any(m.startswith(rest) for m in here) if len(rest)>=PART else len(rest)<=2 and rest in here: return True
        ends+=[k+len(m) for m in here if len(m)>=PART and rest.startswith(m) and k+len(m)<len(text) and k+len(m) not in done]
    return False
def main(before,now):
    was,here=messages(before),messages(now); H='\n'.join(sorted(here)); A,B=asked(before),asked(now); rows='\n'.join(read(now+'/docs/compiler/FINDINGS.md')); asks='\n'.join(B)
    known={}; bad=0; found={}
    for l in read(now+'/tests/changed-texts.txt'):
        if l and l[0]!='#': row,_,text=l.partition(' '); known[marked(text)]=(row,text)
    gone=[m for m in was if len(m)>=LEAST and m not in H and not joined(m,here)]
    # what a test asks of a message that is gone, when it is said no more: the text asked for, or the message it holds
    def lost(x):
        for g in gone:
            if x in g and x not in H and not joined(x,here) or len(g)>=2*PART and g in x: return True
        return False
    for x,(at,said) in B.items():
        if lost(x): found[x]=(at+' asks for it',said)
    for x,(at,said) in A.items():
        if x not in asks and lost(x): found[x]=(at+' asked for it in the version before',said)
    for x,(at,said) in sorted(found.items()):
        if x not in known: print(f'FAIL  asked texts: no message says "{said}", as one did in the version before: {at}, and no row says why'); bad+=1
        elif f'\n| {known[x][0]} |' not in rows: print(f'FAIL  asked texts: {known[x][0]}, which is to say why "{said}" is gone, is no row of FINDINGS'); bad+=1
        else: print(f'ok    asked texts: {known[x][0]} says why "{said}" is gone')
    for x in sorted(set(known)-set(found)): print(f'FAIL  asked texts: tests/changed-texts.txt names "{known[x][1]}", which no test asked for or a message still says'); bad+=1
    print(f'{"FAIL" if bad else "ok  "}  asked texts: {len(was)} messages before and {len(here)} now, {len(gone)} gone, {len(B)} texts asked for: {len(found)} said no more, {bad} with nothing that says why')
    return 1 if bad else 0
if __name__=='__main__': sys.exit(main(sys.argv[1].rstrip('/'),sys.argv[2].rstrip('/')))
