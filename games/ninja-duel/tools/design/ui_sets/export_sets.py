"""The dressing court and the dojo (DESIGN 25/12), from Blender's scene code to the game's packed meshes (Client/MeshKit's format).
   cd tools/design/ui_sets && xvfb-run -a python3 export_sets.py  -> src/Client/UiSetData1.luau, 2, ... (bpy 5.3)   Game axes already: x, y up, -z ahead."""
import base64,os,struct,sys
import glob
import scenes,lib
from scenes import *
lib.TILE.update(n=4,step=.95,k=4)
G={}
def cap(name,L,ink=.04,mat='Toon',smooth=False):G.setdefault('cur',[]).append((name,L,ink,smooth))
scenes.solid=cap;scenes.look=lambda *a,**k:None
def gather(fn,extra=()):
    G.clear();fn()
    for n,L,i in extra:cap(n,L,i)
    return G['cur']
def tris(V,F):
    o=[]
    for f in F:
        f=list(f)
        for i in range(1,len(f)-1):o.append((f[0],f[i],f[i+1]))
    return o
FLIP=[0,0]
def outward(v,T):                                                           # every closed part of a solid turned outward (a lathe or a trunk came inside out: black in the game)
    T=np.array(T);root=list(range(len(v)));key={}
    for i,q in enumerate(np.round(v,3)):root[i]=key.setdefault(tuple(q),i)
    root_=list(root)
    def f(i):
        while root[i]!=i:root[i]=root[root[i]];i=root[i]
        return i
    for a,b,c in T:root[f(a)]=f(b);root[f(b)]=f(c)
    R=np.array([f(t[0]) for t in T])
    for r in set(R):
        k=R==r;t=T[k];m=v[np.unique(t)].mean(0);p,q,w=v[t[:,0]]-m,v[t[:,1]]-m,v[t[:,2]]-m;vol=np.einsum('ij,ij->i',p,np.cross(q,w)).sum()/6
        w_=np.array([[root_[i] for i in x] for x in t]);ed={}
        for x in w_:
            for i in range(3):e_=tuple(sorted((x[i],x[(i+1)%3])));ed[e_]=ed.get(e_,0)+1
        bad=vol<-1e-5
        if any(c_==1 for c_ in ed.values()):                                 # an open sheet has no inside: it faces the reader, or the sky
            s=np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]]).sum(0);i=int(np.argmax(abs(s)))
            if abs(s[i])>.35*np.abs(np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]])).sum() and i>0:bad=s[2]>0 if i==2 else s[1]<0
        FLIP[int(bad)]+=1
        if bad:T[k]=t[:,::-1]
    return [tuple(x) for x in T]
def piece(L,ink):
    V=[];T=[];C=[]
    for v,f,c in L:
        v=np.asarray(v,float);b=len(V);V+=v.tolist();C+=np.broadcast_to(np.asarray(c,float),(len(v),3)).tolist();T+=[(a+b,q+b,r+b) for a,q,r in outward(v,tris(v,f))]
    V=np.array(V);T=np.array(T);C=np.array(C)
    a=V[T[:,1]]-V[T[:,0]];b=V[T[:,2]]-V[T[:,0]];n=np.cross(a,b);k=np.linalg.norm(n,axis=1)>1e-7;T=T[k];n=n[k]
    if ink:                                                                  # the drawn line: a shell pushed out, turned inside out
        key={};idx=np.zeros(len(V),int)
        for i,q in enumerate(np.round(V,3)):idx[i]=key.setdefault(tuple(q),len(key))
        # welded per connected solid would be better; per position is enough for boxes standing apart
        N=np.zeros((len(key),3))
        for j in range(3):np.add.at(N,idx[T[:,j]],n/(np.linalg.norm(n,axis=1,keepdims=True)))
        N/=np.linalg.norm(N,axis=1,keepdims=True)+1e-9;V2=V+N[idx]*ink*1.35
        T=np.r_[T,T[:,::-1]+len(V)];V=np.r_[V,V2];C=np.r_[C,np.broadcast_to((46,36,32),(len(V2),3))]
    return V,T,C
def merge(P):
    V,T,C=[],[],[];b=0
    for v,t,c in P:V.append(v);T.append(t+b);C.append(c);b+=len(v)
    return np.concatenate(V),np.concatenate(T),np.concatenate(C)
def compact(V,T,C):
    u,inv=np.unique(np.c_[np.round(V,3),np.round(C)],axis=0,return_inverse=True);return u[:,:3],inv.reshape(-1)[T],u[:,3:]
def pack(name,V,T,C,mat='SmoothPlastic',o_=None):
    o_=o_ or {};more=('' if o_.get('smooth') else 'flat=true,')+('tex="%s",axis="%s",tile=%g,'%(o_['tex'],o_['axis'],o_['tile']) if 'tex' in o_ else '')
    V,T,C=compact(V,T,C);lo,hi=V.min(0),V.max(0);o=(lo+hi)/2;h=np.maximum((hi-lo)/2,1e-3);q=np.clip(np.round(((V-o)/h+1)/2*65535),0,65535).astype('<u2');assert len(V)<65535 and len(T)<20000,(name,len(V),len(T))
    d=q.tobytes()+np.clip(np.round(C),0,255).astype(np.uint8).tobytes()+T.astype('<u2').tobytes()
    return '{name="%s",mat="%s",%so={%.4f,%.4f,%.4f},h={%.4f,%.4f,%.4f},n=%d,m=%d,\n\t\td="%s"}'%(name,mat,more,*o,*h,len(V),len(T),base64.b64encode(d).decode()),len(V),len(T)
OUT=[]
def group(model,cur,plan):
    for nm,names,*mt in plan:
        P=[piece(L,i) for n,L,i,s in cur if n in names]
        if not P:print('!',nm);continue
        s,nv,nt=pack(nm,*merge(P),*mt);OUT.append((model,s));print(model,nm,nv,nt,len(s)//1000,'k')
import salle as S_
sh=shuriken((0,0,0),.55,.2,(0,0));P=piece(sh,.03);t,_,_=pack('Blade',*P);OUT.append(('UiShuriken',t))
for m,D_ in (('UiSalle',S_.salle()),('UiPost',S_.post()),('UiLamp',S_.lampion()),('UiRoll',S_.rolled(True)),('UiRollShut',S_.rolled(False)),('UiTie',S_.tie())):
    for nm,(L,i,mt) in D_.items():
        t,nv,nt=pack(nm,*piece(L,i),mt);h=len(L)//2
        for t,nv,nt in ([(t,nv,nt)] if len(t)<170000 else [pack(nm+k_,*piece(l_,i),mt) for k_,l_ in (('A',L[:h]),('B',L[h:]))]):OUT.append((m,t));print(m,nm,nv,nt,len(t)//1000,'k')
import props
for nm,L,i in (('UiEma',props.ema(True),.035),('UiEmaDark',props.ema(False),.035),('UiScroll',props.scroll(),.035),('UiMakimono',props.makimono(),.035),('UiSign',props.sign(),.035),('UiKnotTied',props.knot3(True),.03),('UiKnotPoint',props.knot3(False),.03)):
    t,nv,nt=pack('All',*piece(L,i),'Wood' if nm in('UiEma','UiEmaDark') else 'SmoothPlastic');OUT.append((nm,t));print(nm,nv,nt,len(t)//1000,'k')
import atelier
for m,fn in atelier.ALL.items():                                          # the tailor's workshop: no ink line, the village's own surfaces
    for nm,(L,mt,o_) in fn().items():
        if not L:continue
        t,nv,nt=pack(nm,*piece(L,0),mt,o_);OUT.append((m,t));print(m,nm,nv,nt,len(t)//1000,'k')
D=os.path.join(lib.HERE,'..','..','..','src','Client','');mods=[[]];size=0
for f in glob.glob(D+'UiSetData*.luau'):os.remove(f)
for m,s in OUT:
    if size+len(s)>170000 and mods[-1]:mods.append([]);size=0
    mods[-1].append((m,s));size+=len(s)
for i,q in enumerate(mods):
    n='UiSetData%d'%(i+1);open(D+n+'.luau','w').write('-- Generated by tools/design/ui_sets/export_sets.py (DESIGN 25/12). Do not edit: re-run the script.\n-- {model, piece} pairs: the tailor\'s workshop, the dojo, its straw target, a shuriken (Client/MeshKit\'s packing).\nreturn {\n'+''.join('\t{"%s",%s},\n'%(m,s) for m,s in q)+'}\n')
    print(n,sum(len(s) for _,s in q)//1000,'k')
print('kept, turned',FLIP)
