# asked_texts.py BEFORE NOW: what the compiler tells its user is not made less than it was unless a row says why (FINDINGS E1096, E1103)
#   BEFORE and NOW are two trees, of the version before and of this one. A message is a text of src/main whole, however it is written: texts joined by `+`, a name of its function that stands for a
#   text, a call of a function that gives one. What is no text there, and every number, is a hole, which any text may fill, for a test says what stood there.
# A test asks for a text: a string of a unit or a script, or an expected line of a case. What a message says of it is the letters of it that are letters of the message, where the text holds the
# message or lies in it (`letters said`). A text is said less when a message of the version before is there no more, and none of today says as many letters of the text as that one. It is refused
#   - when a test of today asks so, and
#   - when a test of the version before did and no test of today does: the test was made to ask for less with the message,
# unless tests/changed-texts.txt of NOW names the text with its row of docs/compiler/FINDINGS.md: `<row> <text>`. A line of it that speaks of nothing that is said less is refused too: the list is
# of this version alone.
import glob,os,re,sys
LEAST=12     # letters of a text asked for, and letters of it a message says before the two are one: fewer are a word, which any text may hold
MADE=re.compile(r'src/main/.*(?:x86rt|arm64rt|wasmrt|prelude)\.ridgun$')     # files written by a script from others
QUOTED=re.compile(r'"((?:[^"\\]|\\.)*)"')
MARK='\0'
def read(path):
    try: return open(path,encoding='utf-8').read()
    except (UnicodeDecodeError,IsADirectoryError): return ''
def files(tree,*places): return sorted(f[len(tree)+1:] for p in places for f in glob.glob(tree+'/'+p+'/**/*',recursive=True) if os.path.isfile(f))
def plain(text): return text.replace('\\"','"')
def numbered(text): return re.sub(r'[0-9]+',MARK,plain(text))

# ── The sources read ──
# The tokens of a text: ('text', parts), each part a string or the tokens of a hole; ('group', tokens); ('word', w); ('op', o). A text goes on through the texts in its holes.
WORD=re.compile(r'[^\W\d]\w*|\d\w*'); OP=re.compile(r'[^\s\w"()\[\]{}]+')
def tokens(s,i=0,end=''):
    out=[]
    while i<len(s):
        c=s[i]
        if c==end: return out,i+1
        if c=='"': parts,i=text_of(s,i+1); out.append(('text',parts))
        elif c in '([{': inner,i=tokens(s,i+1,{'(':')','[':']','{':'}'}[c]); out.append(('group',inner))
        elif WORD.match(s,i): m=WORD.match(s,i); out.append(('word',m.group())); i=m.end()
        elif OP.match(s,i):
            m=OP.match(s,i)
            for o in re.findall(r',|[^,]+',m.group()): out.append(('op',o))
            i=m.end()
        else: i+=1
    return out,i
def text_of(s,i):
    parts=[]; now=''
    while i<len(s) and s[i]!='"':
        if s[i]=='\\': now+=s[i:i+2]; i+=2
        elif s[i]=='{': inner,i=tokens(s,i+1,'}'); parts+=[now,inner]; now=''
        else: now+=s[i]; i+=1
    return parts+[now],i+1

# The lines of a function, one that is open in a bracket joined with those that close it; the comments are out.
def lines(body):
    out=[]; held=''
    for l in body.split('\n'):
        if l.lstrip().startswith('--'): continue
        held=held+' '+l if held else l
        bare=re.sub(r'"(?:[^"\\]|\\.)*"','',held)
        if sum(bare.count(c) for c in '([')<=sum(bare.count(c) for c in ')]'): out.append(held); held=''
    return out+([held] if held else [])
class Function:
    def __init__(self,body,file=''):
        self.file=file; self.lines=[t for t in (tokens(l)[0] for l in lines(body)) if t]; self.names={}
        for i,t in enumerate(self.lines):
            if len(t)>2 and t[0][0]=='word' and t[1]==('op','='): self.names.setdefault(t[0][1],[]).append((i,t[2:]))
    # what a name stands for at line i: the last it was given before it, and the line; none for a parameter
    def named(self,w,i): return next(((ts,k) for k,ts in reversed(self.names.get(w,[])) if k<i),None)
# Where some tokens stand: the function, the line, what each parameter was given there, with the place it was given at, and the functions that were called to come here. A name stands for what an
# earlier line gives, and a parameter for what lies where the call is, so only a call can come round to itself: one of a function that is on its way already is followed no more, and that is said.
class At:
    def __init__(self,g,i,given=(),on=()): self.g=g; self.i=i; self.given=dict(given); self.on=on
    def named(self,w): return self.given[w] if w in self.given else (lambda f: f and (f[0],At(self.g,f[1],self.given,self.on)))(self.g.named(w,self.i))
# What a tree says: every message, a tuple of its letters between two holes. A function gives the text of its one clause, with what its call gives it; one of several clauses gives a hole. A name
# two files have is the one of the file that calls it.
class Sources:
    def __init__(self,tree):
        self.gives={}; self.functions=[]; self.said=set(); self.round={}; self.met=set()
        for f in files(tree,'src/main/ridgun'):
            if not f.endswith('.ridgun') or MADE.match(f): continue
            for body in re.split(r'(?m)^(?=fn :: )',read(tree+'/'+f)):
                g=Function(body,f); self.functions.append(g); m=re.match(r'fn :: ((?:[a-z]\w* ?)+)',body)
                if not m or len(g.lines)<2: continue
                name=tuple(m.group(1).split()); clauses=[(i,t) for i,t in enumerate(g.lines) if i and tuple(w for k,w in t[:len(name)] if k=='word')==name and ('op','=') in t]; gives=None
                if len(clauses)==1:
                    i,t=clauses[0]; k=t.index(('op','=')); gives=(t[len(name):k],)+((t[k+1:],g,i) if t[k+1:] else (g.lines[-1],g,len(g.lines)-1))
                self.gives.setdefault(name,{})[f]=gives
        for g in self.functions:
            for i,t in enumerate(g.lines): self.messages(t,At(g,i,(),(g,)))
    # what an operand calls: the tokens it gives and where they stand, its parameters given; None when it calls nothing that is known
    def called(self,x,g):
        ws=[]
        for k,v in x:
            if k!='word': break
            ws.append(v)
        at=len(x)>1 and ws and g.named(ws[0])
        if at and len(at[0])==1 and at[0][0][0]=='group' and ('op','=>') in at[0][0][1]:     # a function its own function names
            made=at[0][0][1]; k=made.index(('op','=>')); return made[k+1:],At(at[1].g,at[1].i,{**at[1].given,**self.taken(made[:k],x[1:],g)},at[1].on)
        for n in range(len(ws),0,-1):
            by=self.gives.get(tuple(ws[:n]))
            if by:
                gives=by[g.g.file] if g.g.file in by else next(iter(by.values())) if len(by)==1 else None
                if gives and gives[2] in g.on: self.met.add(' '.join(ws[:n])); return None
                return gives and (gives[1],At(gives[2],gives[3],self.taken(gives[0],x[n:],g),g.on+(gives[2],)))
        return None
    def taken(self,params,args,g): return {p[1]:([a],g) for p,a in zip(params,args) if p[0]=='word'}
    # the texts of a run of tokens: each chain of `+` is one message, and what is an argument of a call is one of its own; a call that is given a text says what its function says with it
    def messages(self,ts,g):
        for chain in self.chains(ts):
            self.say([p for x in chain for p in self.parts(x,g)])
            for x in chain:
                if any(p for a in x[1:] for p in self.parts([a],g)) and (to:=self.called(x,g)): self.messages(*to)
                for k,v in x:
                    if k=='group': self.messages(v,g)
                    elif k=='text':
                        if len(x)>1: self.say(self.parts([(k,v)],g))
                        for h in v:
                            if isinstance(h,list): self.messages(h,g)
    # a message, and the functions it came round to while it was read: what they give is a hole of it that says nothing
    def say(self,parts):
        m=self.joined(parts)
        if any(m): self.said.add(m)
        if self.met and sum(map(size,m))>=LEAST: self.round.setdefault(m,set()).update(self.met)
        self.met=set()
    def chains(self,ts):
        out=[[[]]]
        for t in ts:
            if t==('op','+'): out[-1].append([])
            elif t[0]=='op': out.append([[]])
            else: out[-1][-1].append(t)
        return out
    # the parts of one operand: letters, and None where a hole is
    def parts(self,x,g):
        if not x: return [None]
        if len(x)==1:
            k,v=x[0]
            if k=='text': return [p for h in v for p in ([numbered(h)] if isinstance(h,str) else self.value(h,g))]
            if k=='group': return self.value(v,g)
            if at:=g.named(v): return self.value(*at)
        to=self.called(x,g); return self.value(*to) if to else [None]
    # a run of tokens that is one chain gives its parts; any other is a hole. A `g` is where they stand (`At`)
    def value(self,ts,g):
        cs=self.chains(ts); return [p for x in cs[0] for p in self.parts(x,g)] if len(cs)==1 else [None]
    def joined(self,parts):
        out=['']
        for p in parts:
            if p is None: out.append('')
            else:
                ls=p.split(MARK); out[-1]+=ls[0]; out+=ls[1:]
        # holes side by side are one, but the first and the last letters may be none: the message begins or ends in a hole
        return tuple([out[0]]+[l for l in out[1:-1] if l]+[out[-1]]) if len(out)>1 else tuple(out)

# ── What the tests ask ──
def asked(tree):
    out={}
    for f in files(tree,'src/test','tests'):
        if '/installed/' in f or f=='tests/changed-texts.txt' or '/__pycache__/' in f: continue
        for i,l in enumerate(read(tree+'/'+f).split('\n'),1):
            for x in [plain(x) for x in QUOTED.findall(l)]+re.findall(r"'((?:[^'\\]|\\.)*)'",l)+re.findall(r'^--\s+(?:expect-build-error:\s*)?(.*)$',l):
                if len(x)>=LEAST: out.setdefault(numbered(x),(f'{f}:{i}',x))
    return out
# The letters a piece says: none when it is only marks, for a point or a space between two holes is in every text.
def size(l): return len(l) if re.search(r'[^\W_]',l) else 0
# How many letters of text x message m says: x holds the whole of it, or lies in it from some letter on; 0 when neither.
def letters_said(x,m):
    if all(l in x for l in m):
        at=0
        for l in m:
            at=x.find(l,at)
            if at<0: break
            at+=len(l)
        else: return sum(map(size,m))
    if len(m)==1: return len(x) if x in m[0] else 0
    best=0
    for i,l in enumerate(m):
        if x in l: return len(x)
        starts=([(0,0,i)] if i else [])+[(n,n,i+1) for n in range(1,min(len(x),len(l))+1) if l.endswith(x[:n])]
        for at,said,j in starts:
            while j<len(m) and (k:=x.find(m[j],at))>=0: at=k+len(m[j]); said+=size(m[j]); j+=1
            # it ends inside the next letters of the message, or in the hole before them
            if j<len(m): said+=max((n for n in range(0,min(len(m[j]),len(x)-at)+1) if x.endswith(m[j][:n])),default=0)
            best=max(best,said)
    return best
def main(before,now):
    old,new=Sources(before),Sources(now); was,here=old.said,new.said; A,B=asked(before),asked(now); rows=read(now+'/docs/compiler/FINDINGS.md'); asks='\n'.join(B); bad=0; known={}; found={}
    for l in read(now+'/tests/changed-texts.txt').split('\n'):
        if l and l[0]!='#': row,_,text=l.partition(' '); known[numbered(text)]=(row,text)
    gone=[m for m in was-here if sum(map(size,m))>=LEAST]
    def less(x):
        then=max((letters_said(x,m) for m in gone if any(l and (l in x or x in l) for l in m)),default=0)
        return then>=LEAST and max((letters_said(x,m) for m in here if sum(map(size,m))>=LEAST),default=0)<then
    for x,(at,said) in B.items():
        if less(x): found[x]=(at+' asks for it',said)
    for x,(at,said) in A.items():
        if x not in asks and less(x): found[x]=(at+' asked for it in the version before',said)
    for x,(at,said) in sorted(found.items()):
        if x not in known: print(f'FAIL  asked texts: no message says "{said}", as one did in the version before: {at}, and no row says why'); bad+=1
        elif f'\n| {known[x][0]} |' not in rows: print(f'FAIL  asked texts: {known[x][0]}, which is to say why "{said}" is gone, is no row of FINDINGS'); bad+=1
        else: print(f'ok    asked texts: {known[x][0]} says why "{said}" is gone')
    for x in sorted(set(known)-set(found)): print(f'FAIL  asked texts: tests/changed-texts.txt names "{known[x][1]}", which no test asked for or a message still says'); bad+=1
    for m,fs in sorted(new.round.items()): print(f'note  asked texts: "{" … ".join(m)}" is read in part: {", ".join(sorted(fs))} calls itself, and what it gives there is a hole')
    print(f'{"FAIL" if bad else "ok  "}  asked texts: {len(was)} messages before and {len(here)} now, {len(gone)} gone, {len(B)} texts asked for: {len(found)} said no more, {bad} with nothing that says why')
    return 1 if bad else 0
if __name__=='__main__': sys.exit(main(sys.argv[1].rstrip('/'),sys.argv[2].rstrip('/')))
