# The steps of a group of `||` lines (design 16 R15; core/ranges.ll, "The room of a group"), gone through in every order: a thread with a group of N lines and H that come to help, each
# with a store buffer, as on x86-64. Lines may read lines before them; a part taken is lines on offer of its taker, in view in its turn; who waits at its end helps others, at most TRIES times.
# Who comes says so by a counted step (`rg_looks_begun`), asks for the barrier, counts itself told, and only then takes the lock and reads what is on offer; it asks for no other until it looks no more, and one
# that comes while another is told asks for none. The thread of the group, while it reads that somebody looks, has a fence between the line it begins and the end it reads.
# While it does what it took its look is lent on, and whoever closes a group may take it back; then it begins another, with a barrier of its own, before it comes to anybody.
# Each line is done once and after those it reads, nobody touches a room its thread has left, and nothing stands still. The model is that of the design session (2026-12-31).
#   group_steps.py LINES HELPERS TRIES READS [FAULT]      READS as 2:0,3:1 (line 2 reads line 0 ...), - for none; FAULT leaves a step out: any (a line that may not begin is taken), no-barrier, no-fence, early (one that comes while another has yet to ask for the barrier asks for none), no-anew (one whose look was taken back comes with no other)
# Not in it: a line that may wait, two groups one inside another, the sleep of a thread that waits for a line, ARM64.
import sys
from functools import lru_cache
N,H,TR=map(int,sys.argv[1:4]); T=H+1; LV=2
READS={q:[] for q in range(N)}
if sys.argv[4]!="-":
    for p in sys.argv[4].split(","):
        a,b=p.split(":"); READS[int(a)].append(int(b))
FAULT=sys.argv[5] if len(sys.argv)>5 else ""
V=[]; 
for t in range(T):
    for l in range(LV): V+=[(x,t,l) for x in("rec","first","end","out","lock")]
    V+=[("mine",t),("lost",t)]     # its look: 1 it looks, 2 lent on; whether one was taken back
V+=[("told",),("coming",)]
V+=[("there",q) for q in range(N)]
ix={v:i for i,v in enumerate(V)}
OPEN0=len(V)          # after the words: whether each range's room is alive
class Bad(Exception): pass
# state: mem, bufs, stacks(per thread: tuple of frames), done, alive, tries
def rd(s,t,v):
    if v[0] in("first","end","out") and not s[4][v[1]*LV+v[2]]: raise Bad("a room is read after it was left: %s"%(v,))
    i=ix[v]
    for (w,x) in reversed(s[1][t]):
        if w==i: return x
    return s[0][i]
def wr(s,t,v,x):
    if v[0] in("first","end","out") and not s[4][v[1]*LV+v[2]]: raise Bad("a room is written after it was left: %s"%(v,))
    b=list(s[1]); b[t]=b[t]+((ix[v],x),); return (s[0],tuple(b))+s[2:]
def flush(s,ts):
    m=list(s[0]); b=list(s[1])
    for t in ts:
        for (w,x) in b[t]: m[w]=x
        b[t]=()
    return (tuple(m),tuple(b))+s[2:]
def atom(s,t,v,d):
    s=flush(s,[t])
    if v[0]=="out" and not s[4][v[1]*LV+v[2]]: raise Bad("out of a room that was left")
    m=list(s[0]); m[ix[v]]+=d; return (tuple(m),)+s[1:]
def top(s,t,f):
    k=list(s[2]); k[t]=k[t][:-1]+(f,); return s[:2]+(tuple(k),)+s[3:]
def push(s,t,f):
    k=list(s[2]); k[t]=k[t]+(f,); return s[:2]+(tuple(k),)+s[3:]
def pop(s,t):
    k=list(s[2]); k[t]=k[t][:-1]; return s[:2]+(tuple(k),)+s[3:]
def alive(s,r,x):
    a=list(s[4]); a[r]=x; return s[:4]+(tuple(a),)+s[5:]
def lock(s,t,r,f):
    s=flush(s,[t]); i=ix[("lock",)+r]
    if s[0][i]: return []
    m=list(s[0]); m[i]=1; return [top((tuple(m),)+s[1:],t,f)]
def free(s,t,r,f): return top(wr(s,t,("lock",)+r,0),t,f)
def looked(s,t): return rd(s,t,("told",)) or rd(s,t,("coming",))
def begins(s,t,g,then):     # the steps of one that is to look: told at once beside another that is, else after its barrier
    if rd(s,t,("told",)) or (FAULT=="early" and rd(s,t,("coming",))): return [top(atom(atom(s,t,("told",),1),t,("mine",t),1),t,g(then))]
    return [top(atom(s,t,("coming",),1),t,g("Hbar"))]
def lends(s,t): return atom(s,t,("mine",t),1) if rd(s,t,("mine",t))==1 else s     # it does what it took: its look may be taken back
def looks(s,t):             # whether it is among those that look once it goes on with a look it lent, if nobody took that back
    if rd(s,t,("mine",t))==2: return atom(s,t,("mine",t),-1),True
    return s,rd(s,t,("mine",t))==1 or FAULT=="no-anew" and rd(s,t,("lost",t))==1
def ready(s,t,q): return all(rd(s,t,("there",p)) for p in READS[q])
def move(s,t):
    if not s[2][t]: return []
    f=s[2][t][-1]; pc=f[0]; l=sum(1 for g in s[2][t] if g[0][0]=="O")-1
    if pc[0]=="O":     # it holds range r=(t,l): lines q..n; `back` the range it took them from
        _,q,n,back=f; r=(t,l); g=lambda p,q=q:(p,q,n,back)
        if pc=="Ooffer":
            s=alive(s,t*LV+l,1); s=wr(wr(wr(s,t,("first",)+r,q),t,("end",)+r,n),t,("out",)+r,0); return [top(wr(s,t,("rec",)+r,1),t,g("Onext"))]
        if pc=="Onext": return [top(s,t,g("Oclose"))] if q==n else [top(wr(s,t,("first",)+r,q+1),t,g("Oseen"))]
        if pc=="Oseen": return [top(s,t,g("Ofence" if looked(s,t) and FAULT!="no-fence" else "Oask"))]
        if pc=="Ofence": return [top(flush(s,[t]),t,g("Oask"))]
        if pc=="Oask": return [top(s,t,g("Orun" if q<rd(s,t,("end",)+r) else "Oslow"))]
        if pc=="Oslow": return lock(s,t,r,g("Oslow2"))
        if pc=="Oslow2": return [free(s,t,r,g("Orun" if q<rd(s,t,("end",)+r) else "Oclose"))]
        if pc=="Orun":
            if not ready(s,t,q): return []     # it waits for a line below
            if s[3][q]: raise Bad("line %d is done twice"%q)
            d=list(s[3]); d[q]=1; s=s[:3]+(tuple(d),)+s[4:]
            return [top(wr(s,t,("there",q),1),t,g("Onext",q+1))]
        if pc=="Oclose": return [top(wr(s,t,("rec",)+r,0),t,g("Olook"))]
        if pc=="Olook": return [top(s,t,g("Owait" if looked(s,t) else "Oout"))]
        if pc=="Owait": return lock(s,t,r,g("Owait2"))
        if pc=="Owait2":     # it has paid for who looks: it may take back a look that is lent on
            s=flush(s,[t]); return [free(s,t,r,g("Oout"))]+[free(atom(atom(s,t,("mine",v),-2),t,("lost",v),1-s[0][ix[("lost",v)]]),t,r,g("Oless")) for v in range(T) if s[0][ix[("mine",v)]]==2]
        if pc=="Oless": return [top(atom(s,t,("told",),-1),t,g("Oout"))]
        if pc=="Oout":
            if rd(s,t,("out",)+r)==0:
                s=alive(s,t*LV+l,0)
                if back is None:
                    if not all(s[3]): raise Bad("the group ended and a line was not done")
                    if rd(s,t,("mine",t)): s=atom(atom(s,t,("mine",t),-rd(s,t,("mine",t))),t,("told",),-1)
                    return [pop(s,t)]
                return lock(lends(s,t),t,back,g("Ogone"))
            return helps(s,t) if l+1<LV else []
        if pc=="Ogone":
            s=atom(s,t,("out",)+back,-1)
            s=wr(s,t,("lock",)+back,0); return [pop(s,t)]
    _,r,m,e,own=f; g=lambda p,m=m,e=e:(p,r,m,e,own)     # own: the range at whose end t waits, whose lock it holds; none for a worker
    if pc=="Hsay":
        s,l=looks(s,t); return [top(s,t,g("Hlock"))] if l else begins(s,t,g,"Hlock")
    if pc=="Hbar": return [top(s if FAULT=="no-barrier" else flush(s,range(T)),t,g("Htell"))]
    if pc=="Htell":
        s=flush(s,[t]); m0=list(s[0]); m0[ix[("coming",)]]-=1; m0[ix[("told",)]]+=1; m0[ix[("mine",t)]]=1; s=(tuple(m0),)+s[1:]
        return [pop(s,t)] if own else [top(s,t,g("Hlock"))]
    if pc=="Hown": return lock(s,t,own,g("Htook"))
    if pc=="Htook":     # does the thread of r hold a take of the range own still? No take of it ends while its lock is held
        if not any(k[0][0]=="O" and k[3]==own for k in s[2][r[0]]): return [pop(wr(s,t,("lock",)+own,0),t)]
        s,l=looks(s,t)
        return [top(s,t,g("Hlock"))] if l else begins(wr(s,t,("lock",)+own,0),t,g,"Hback")
    if pc=="Hback": return [pop(s,t)]
    if pc=="Hlock": return lock(s,t,r,g("Hrec"))
    if pc=="Hrec": return [top(s,t,g("Hsize" if rd(s,t,("rec",)+r) else "Hoff"))]
    if pc=="Hsize":
        a,b=rd(s,t,("first",)+r),rd(s,t,("end",)+r); c=[x for x in range(a,b) if x<=a+(b-a)//2 and ready(s,t,x)]
        c=c or [x for x in range(a,b) if ready(s,t,x)][:1]
        if FAULT=="any": c=list(range(a,min(b,a+(b-a)//2+1)))
        if not c: return [top(s,t,g("Hoff"))]
        return [top(flush(wr(s,t,("end",)+r,c[-1]),[t]),t,g("Hsure",c[-1],b))]
    if pc=="Hsure":
        if rd(s,t,("first",)+r)>m: return [top(wr(s,t,("end",)+r,e),t,g("Hoff",0,0))]
        return [top(atom(s,t,("out",)+r,1),t,g("Hoff"))]
    if pc=="Hoff":
        s=free(s,t,r,g("Hleft")); return [top(wr(s,t,("lock",)+own,0),t,g("Hleft"))] if own else [s]
    if pc=="Hleft":
        s=pop(s,t)
        return [push(lends(s,t),t,("Ooffer",m,e,r))] if e else [s]
def helps(s,t):
    out=[]; own=(t,sum(1 for g in s[2][t] if g[0][0]=="O")-1) if s[2][t] else None
    if s[5][t]:
        k=list(s[5]); k[t]-=1
        for v in range(T):
            if v!=t:
                for l in range(LV):
                    if rd(s,t,("rec",v,l)): out.append(push(s[:5]+(tuple(k),),t,("Hown" if own else "Hsay",(v,l),0,0,own)))
    return out
def steps(s):
    out=[]
    for t in range(T):
        out+=move(s,t) if s[2][t] else (helps(s,t) if t else [])
        if t and not s[2][t] and rd(s,t,("mine",t)): out.append(atom(atom(s,t,("mine",t),-rd(s,t,("mine",t))),t,("told",),-1))     # it looks no more
        if s[1][t]:
            w,x=s[1][t][0]; v=V[w]
            if v[0] in("first","end","out") and v[1]!=t and not s[4][v[1]*LV+v[2]]:
                raise Bad("a write reaches a room that was left: %s"%(v,))
            m=list(s[0]); m[w]=x; b=list(s[1]); b[t]=b[t][1:]; out.append((tuple(m),tuple(b))+s[2:])
    return out
start=(tuple([0]*len(V)),((),)*T,((("Ooffer",0,N,None),),)+((),)*H,(0,)*N,(0,)*(T*LV),(TR,)*T)
seen={start:None}; todo=[start]; ends=0; name=" ".join(sys.argv[1:])
while todo:
    s=todo.pop()
    try: nx=steps(s)
    except Bad as e:
        print(name,"WRONG:",e,";",len(seen),"states"); x=s
        sys.exit(1)
    if not nx:
        if any(s[2]): print(name,"STANDS STILL",s[2],s[3]); sys.exit(1)
        ends+=1
    for n in nx:
        if n not in seen: seen[n]=None; todo.append(n)
    if len(seen)>3500000: print(name,"too many, right so far"); sys.exit(2)
print(name,"right in all of",len(seen),"states,",ends,"ends")
