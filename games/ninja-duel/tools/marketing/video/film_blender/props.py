"""What they hold, and his tree: drawn here, in the game's axes. props.pkl = {name:(on, material, V, C, N, T)}"""
import sys,os,math,pickle,numpy as np
sys.path[:0]=['/home/claude/cm/serie/j10','/home/claude/roblox-dev/games/ninja-duel/tools/blender']
import bpy
from thief_model import *                                               # M, tube, ball, quads, Draw, mix, sm, kunai...
import rodeur_model as R_M
A=np.array;OUT={}
RED,DRED,INKC,PAPER_,PAPER2,WOODC,GOLDC=A([186,36,40.]),A([120,20,28.]),A([36,28,32.]),A([246,232,200.]),A([222,200,158.]),A([104,66,42.]),A([226,176,88.])
def normals(V,T):
    a,b,c=V[T[:,0]],V[T[:,1]],V[T[:,2]];f=np.cross(b-a,c-a);n=np.zeros_like(V)
    for i in range(3):np.add.at(n,T[:,i],f)
    n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-12);k=np.round(V*2000).astype(int);_,inv=np.unique(k,axis=0,return_inverse=True);inv=inv.ravel();s=np.zeros((inv.max()+1,3));np.add.at(s,inv,n);s/=np.maximum(np.linalg.norm(s,axis=1,keepdims=True),1e-12);s=s[inv];ok=(s*n).sum(1)>.6;n[ok]=s[ok];return n
def keep(name,mm,on='-',mat='SmoothPlastic'):
    V,C,T=mm.out() if hasattr(mm,'out') else mm;V,T=np.asarray(V,float),np.asarray(T,int);a,b,c=V[T[:,0]],V[T[:,1]],V[T[:,2]];T=T[np.linalg.norm(np.cross(b-a,c-a),axis=1)>1e-9];OUT[name]=(on,mat,V,np.clip(np.asarray(C,float),0,255),normals(V,T),T);print(name,len(T))
def rod(mm,p,q,r,c,n=16):p,q=A(p,float),A(q,float);tube(mm,p+(q-p)*np.linspace(0,1,4)[:,None],r,c,n)
def flat(mm,V,T,c):                                                      # a flat drawing seen from +Z, both ways of winding kept right
    V=np.asarray(V,float);T=np.asarray(T,int);a,b,d=V[T[:,0]],V[T[:,1]],V[T[:,2]];w=np.cross(b-a,d-a)[:,2]<0;T=np.where(w[:,None],T[:,::-1],T);mm.v.append(V);mm.c.append(np.broadcast_to(A(c,float),V.shape).copy());mm.t.append(T+mm.n);mm.n+=len(V)
def poly(mm,Q,z,c):Q=np.asarray(Q,float);V=np.c_[np.r_[Q,[Q.mean(0)]],np.full(len(Q)+1,z)];n=len(Q);flat(mm,V,[[i,(i+1)%n,n] for i in range(n)],c)
def ribbon(mm,P,w,z,c,close=False):
    P=np.asarray(P,float);P=np.r_[P,P[:1]] if close else P;t=np.gradient(P,axis=0) if not close else np.r_[[P[1]-P[-2]],P[2:]-P[:-2],[P[1]-P[-2]]];t/=np.linalg.norm(t,axis=1,keepdims=True);n=np.c_[-t[:,1],t[:,0]];w=np.broadcast_to(w,len(P))[:,None]/2;V=np.c_[np.r_[P+n*w,P-n*w],np.full(2*len(P),z)];k=len(P);flat(mm,V,[[i,i+1,k+i+1] for i in range(k-1)]+[[i,k+i+1,k+i] for i in range(k-1)],c)
FONT=None
def text(mm,s,h,y,z,c,wmax=None):
    global FONT
    FONT=FONT or bpy.data.fonts.load('/home/claude/roblox-dev/games/ninja-duel/tools/marketing/video/fonts/BigShouldersDisplay-Black.ttf')
    cu=bpy.data.curves.new('t','FONT');cu.body=s;cu.font=FONT;cu.size=1;cu.align_x='CENTER';cu.resolution_u=4;cu.space_character=1.05;ob=bpy.data.objects.new('t',cu);bpy.context.scene.collection.objects.link(ob);dg=bpy.context.evaluated_depsgraph_get();me=ob.evaluated_get(dg).to_mesh();me.calc_loop_triangles();V=A([v.co[:] for v in me.vertices]);T=A([t.vertices[:] for t in me.loop_triangles])
    lo,hi=V.min(0),V.max(0);k=h/(hi[1]-lo[1]);kx=min(k,wmax/(hi[0]-lo[0])) if wmax else k;V=np.c_[(V[:,0]-(lo[0]+hi[0])/2)*kx,(V[:,1]-lo[1])*k+y-h/2,np.full(len(V),z)];flat(mm,V,T,c);bpy.data.objects.remove(ob)
bend=lambda V:np.c_[V[:,0],V[:,1],V[:,2]+.10*np.cos(np.clip(V[:,1]/1.25,-1,1)*np.pi/2)-.10+.05*np.cos(V[:,0]/.95*np.pi/2)]
def sheet(draw):
    W_,H_=.95,1.25;s=M();u=np.linspace(-W_,W_,13);v=np.linspace(-H_,H_,25);U,Q=np.meshgrid(u,v,indexing='ij')
    for z,sg in((.012,1),(-.012,-1)):
        C=mix(PAPER_,PAPER2,np.clip(.15+.75*np.maximum(np.abs(U/W_)**6,np.abs(Q/H_)**8)+.10*np.sin(Q*13+U*3)*np.sin(U*9),0,1));V=np.stack([U,Q,np.full_like(U,z)],2).reshape(-1,3);T=quads(13,25);a,b,c=V[T[:,0]],V[T[:,1]],V[T[:,2]];T=np.where((np.cross(b-a,c-a)[:,2]*sg<0)[:,None],T[:,::-1],T);s.v.append(V);s.c.append(C.reshape(-1,3));s.t.append(T+s.n);s.n+=len(V)
    d=M()
    ribbon(d,[(-.84,-1.10),(.84,-1.10),(.84,1.10),(-.84,1.10)],.03,.020,DRED,True);draw(d)
    for i in range(len(d.v)):                                            # what is drawn follows the paper: cut fine enough by its own points
        s.v.append(d.v[i]);s.c.append(d.c[i]);s.t.append(d.t[i]+s.n)
    s.n+=d.n;s.v=[bend(x) for x in s.v]
    for y in(-1.28,1.28):
        rod(s,(-1.06,y,-.06),(1.06,y,-.06),.125,RED,18);rod(s,(-1.0,y,-.06),(1.0,y,-.06),.14,PAPER2*.96,18)
        for x in(-1,1):rod(s,(x*1.04,y,-.06),(x*1.10,y,-.06),.17,GOLDC,18);ball(s,(x*1.17,y,-.06),(.09,.11,.11),RED,14)
    return s
ang=lambda a0,a1,n:np.radians(np.linspace(a0,a1,n))
def ring(d,c,r,w,z,col,n=56,a0=0,a1=360):a=ang(a0,a1,n+1);P=np.c_[c[0]+r*np.cos(a),c[1]+r*np.sin(a)];ribbon(d,P[:-1] if a1-a0==360 else P,w,z,col,a1-a0==360)
def emblem(d,c,s):
    """the village's own sign: a gate and the sun under it (the great gate's sign: plan01), in a sealed ring"""
    q=lambda x,y:(c[0]+x*s,c[1]+y*s);ring(d,c,.50*s,.085*s,.022,RED);ring(d,c,.42*s,.018*s,.022,RED)
    x=np.linspace(-.33,.33,15);ribbon(d,[q(a,.17+.42*a*a) for a in x],.075*s,.024,INKC);ribbon(d,[q(-.22,.07),q(.22,.07)],.045*s,.024,INKC)
    for k in(-1,1):ribbon(d,[q(k*.165,.18),q(k*.19,-.26)],.060*s,.024,INKC)
    poly(d,[q(.085*math.cos(a),-.10+.085*math.sin(a)) for a in ang(0,360,25)[:-1]],.026,RED)
def invite(d):text(d,'INVITATION',.27,.80,.022,INKC,1.50);emblem(d,(0,.03),1.12);text(d,'TOURNAMENT',.25,-.82,.022,RED,1.50)
def seals(d):
    P_=A([128,92,58.])
    for i,y in enumerate((.72,.0,-.72)):
        c=(0,y);ring(d,c,.305,.050,.022,RED);ring(d,c,.245,.014,.022,RED)
        if i==0:                                                       # water
            for k,o in enumerate((.075,-.01,-.095)):x=np.linspace(-.17+.02*k,.17-.02*k,21);ribbon(d,np.c_[x,y+o+.030*np.sin(x*36)],.034,.024,P_)
        elif i==1:                                                     # sand
            poly(d,[(-.18,y-.10),(.18,y-.10),(.05,y+.04),(-.01,y+.12),(-.07,y+.03)],.024,P_);[poly(d,[(x+.017*math.cos(a),y+z+.017*math.sin(a)) for a in ang(0,360,9)[:-1]],.026,P_) for x,z in((.10,.10),(.155,.05),(.06,.145))]
        else:poly(d,[(.045,y+.17),(-.105,y-.015),(-.01,y-.015)],.024,P_);poly(d,[(-.045,y-.17),(.105,y+.02),(.01,y+.02)],.024,P_)   # storm
bpy.ops.wm.read_factory_settings(use_empty=True)
keep('X_Open',sheet(invite));keep('X_Seals',sheet(seals))
m=M();a=np.linspace(0,2*np.pi*3.1,120);x=np.linspace(-.75,.75,13)      # the rolled scroll: the paper turns on itself
r=.16+.10*a/a.max();AA,X=np.meshgrid(a,x,indexing='ij');RR=np.broadcast_to(r[:,None],AA.shape);P3=np.stack([X,RR*np.cos(AA),RR*np.sin(AA)],2);C=mix(PAPER_,PAPER2,np.clip(.1+.8*np.abs(X/.75)**8+.08*np.sin(X*20),0,1));slab(m,P3,np.stack([0*X,np.cos(AA),np.sin(AA)],2),C,.012,Cb=C*.86)
rod(m,(-.92,0,0),(.92,0,0),.115,RED,18)
for k in(-1,1):rod(m,(k*.80,0,0),(k*.86,0,0),.165,GOLDC,18);ball(m,(k*.97,0,0),(.09,.11,.11),RED,14)
a=np.linspace(0,2*np.pi,40)
for o in(-.045,.045):tube(m,np.c_[np.full(40,o),.275*np.cos(a),.275*np.sin(a)],.045,RED,8)
ball(m,(0,.05,.29),(.13,.13,.05),RED*1.05,18);keep('X_Roll',m)
m=M();R_M.kunai(m,(0,0,.10),(0,0,-1),l=.78,side=(1,0,0));V,C,T=m.out();V=(V-[0,0,.10])*[1.35,1.35,1.12]+[0,0,.06];keep('X_Kunai',(V,C,T));print('kunai',V.min(0).round(2),V.max(0).round(2))
# the paper bomb of the game (Client/NinjaToolsFX.buildTag): the same frame and the same strokes, on a paper that bends
m=M();w,h=.33,1.26;u=np.linspace(-w,w,9);v=np.linspace(-h,0,21);U,Q=np.meshgrid(u,v,indexing='ij')
for z,sg in((.01,1),(-.01,-1)):
    V=np.stack([U,Q,np.full_like(U,z)],2).reshape(-1,3);T=quads(9,21);a,b,c=V[T[:,0]],V[T[:,1]],V[T[:,2]];T=np.where((np.cross(b-a,c-a)[:,2]*sg<0)[:,None],T[:,::-1],T);m.v.append(V);m.c.append(np.broadcast_to(A([250,238,204.]),V.shape).copy());m.t.append(T+m.n);m.n+=len(V)
d=M();ribbon(d,[(-w+.03,-h+.03),(w-.03,-h+.03),(w-.03,-.03),(-w+.03,-.03)],.055,.016,RED,True)
cx,cy,rr_=-.02,-.76,.185;poly(d,[(cx+rr_*math.cos(a),cy+rr_*math.sin(a)) for a in ang(0,360,31)[:-1]],.018,A([44,30,34.]))   # a bomb, so that anyone knows what it is
poly(d,[(cx+.045,cy+.165),(cx+.125,cy+.125),(cx+.155,cy+.190),(cx+.075,cy+.230)],.018,A([44,30,34.]));t_=np.linspace(0,1,9);ribbon(d,np.c_[cx+.115+.07*t_,cy+.20+.17*np.sin(t_*1.9)],.034,.018,RED)
for a_ in range(0,360,60):poly(d,[(cx+.19+.03*math.cos(math.radians(a_-40)),cy+.375+.03*math.sin(math.radians(a_-40))),(cx+.19+.095*math.cos(math.radians(a_)),cy+.375+.095*math.sin(math.radians(a_))),(cx+.19+.03*math.cos(math.radians(a_+40)),cy+.375+.03*math.sin(math.radians(a_+40)))],.019,RED)
poly(d,[(cx-.085+.035*math.cos(a),cy+.075+.045*math.sin(a)) for a in ang(0,360,13)[:-1]],.021,A([250,238,204.]))
for y in(-.17,-1.09):xx=np.linspace(-.17,.17,5);ribbon(d,np.c_[xx,0*xx+y],.050,.018,RED)
n=d.n
for i in range(len(d.v)):
    for s_ in(1,-1):V=d.v[i]*[s_,1,s_];m.v.append(V);m.c.append(d.c[i]);m.t.append(d.t[i]+m.n);m.n=m.n+len(V) if False else m.n;m.t[-1]=d.t[i]-d.t[i].min()+sum(len(x) for x in m.v[:-1])
m.v=[np.c_[x[:,0],x[:,1],x[:,2]+.045*np.sin(x[:,1]*4.2+.4)*np.clip(-x[:,1]*3,0,1)] for x in m.v];tot=sum(len(x) for x in m.v);tube(m,A([[-.05,.02,.02],[0,.05,.03],[.05,.02,.02]]),.045,RED,8) if False else None;keep('X_Tag',m)
# ---------------------------------------------------------------- the bandit's other faces
q=np.linspace(0,2*np.pi,34,endpoint=False);INK_=A([22,18,24.]);HR2=A([22,18,26.])
def shock():
    mm=M();D=Draw(mm)
    for k in(-1,1):
        cx,cy=k*.215,.075;e=np.stack([cx+.140*np.cos(q),cy+.150*np.sin(q)],1);D.fill((e-[cx,cy])*1.13+[cx,cy],INK_,.008);D.fill(e,A([250,246,236.]),.012);D.fill(np.stack([cx+.034*np.cos(q),cy+.040*np.sin(q)],1),INK_,.018);D.line(A([[.07,.30],[.20,.345],[.34,.29]])*A([k,1]),.075,.045,.02,HR2,.016,24)
    e=np.stack([.115*np.cos(q),-.285+.125*np.sin(q)],1);D.fill(e*[1.14,1]+[0,0],INK_,.008);D.fill(np.stack([.075*np.cos(q),-.335+.050*np.sin(q)],1),A([196,72,72.]),.013)
    D.line([[-.315,.300],[-.265,.130],[-.285,-.040],[-.235,-.200]],.022,.014,.022,A([196,96,84.]),.006,30);return mm
def soot():
    mm=M();D=Draw(mm)
    for k in(-1,1):
        cx,cy=k*.215,.06;e=np.stack([cx+.135*np.cos(q),cy+.135*np.sin(q)],1);D.fill(e,A([250,246,236.]),.040)
        t=np.linspace(0,1,60);w=t*2*np.pi*2.1*k;D.line(np.c_[cx+.105*t*np.cos(w),cy+.105*t*np.sin(w)],.020,.020,.020,INK_,.050,60)
    x=np.linspace(-.17,.17,17);D.line(np.c_[x,-.28+.030*np.sin(x*44)],.034,.034,.034,A([250,246,236.]),.040,40);return mm
keep('B_Shock',shock(),'Head');keep('B_Dizzy',soot(),'Head')
BD=pickle.load(open('bandit.pkl','rb'));V,C,N,T=BD['Head','Head',True];OUT['B_Soot']=('Head','SmoothPlastic',V*1.018,np.broadcast_to(A([44,38,40.]),V.shape)*(.85+.3*np.random.RandomState(2).rand(len(V)))[:,None],N,T)
# ---------------------------------------------------------------- his tree, made as the forest's giants are (plan01_trees)
import plan01_trees as TR
from mathutils import Vector as Ve
f=TR.Field((-9,-3,-9),(26,30,9),.42);o=lambda x,y,z:Ve((x,y,z))            # its own axis at the origin; film: (-16.8, 0, -1)
f.cone(o(0,-2,0),o(0,7,0),3.55,3.15,1.6,.35,.4,3);f.cone(o(0,7,0),o(0,19,0),3.15,2.5,1.6,.35,.4,3);f.cone(o(0,19,0),o(.6,29,-.5),2.5,1.7,1.4,.3,.3,3)
for a_ in(75,125,170,215,262):
    a=math.radians(a_);L=6.4;mid=o(math.cos(a)*4.0,1.3,-math.sin(a)*4.0);f.cone(o(math.cos(a)*2,5,-math.sin(a)*2),mid,1.5,1.05,1.8);f.cone(mid,o(math.cos(a+.15)*L,-1.2,-math.sin(a+.15)*L),1.05,.4,1.0)
f.cone(o(1.5,8.4,-.4),o(9,10.35,-.75),1.35,.72,1.6,.12,.2,5);f.cone(o(9,10.35,-.75),o(21.6,10.62,-.75),.70,.40,.8,.06,.2,6);f.cone(o(1,14,0),o(8,19,3),1.4,.6,1.4)
LD,LS=1.5,.75
clouds=[(o(22.6,11.5,-1.6),(2.3,1.0,1.8),.55),(o(20.2,12.3,-2.6),(1.9,.9,1.6),.8),(o(9.5,20.5,3.6),(6,3,5),.6),(o(13.5,13.0,-4.4),(2.6,1.2,1.8),.4)]
f.rough(.16,.9);b1=TR.bark_piece('Bark',f,5200,moss=.6,ground=1.5);b2=TR.leaves_piece('Leaves',clouds,LD,LS,TR.GREEN,seed=9)
for nm,pc,mat in(('X_Bark',b1,'Wood'),('X_Leaves',b2,'Grass')):
    V=A([tuple(v) for v in pc.v]);C=A([c[:3] for c in pc.c])*255;T=A(pc.tris(),int)
    if getattr(pc,'nrm',None):N=A([tuple(x) for x in pc.nrm])
    else:N=normals(V,T)
    OUT[nm]=('-',mat,V,C,N,T);print(nm,len(T),V.min(0).round(1),V.max(0).round(1))
pickle.dump(OUT,open('props.pkl','wb'))
