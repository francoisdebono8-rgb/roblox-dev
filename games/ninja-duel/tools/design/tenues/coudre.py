# Les six hauts du DESIGN, recousus sur le corps unique (Server/World.RIG, 27/12) : le tissu est simulé sur ce corps-là,
# plus sur les tailles standard de Roblox. Mêmes coupes et couleurs que la V4 validée (tools/design/v4/wear.py).
#   python3 coudre.py tunic,gi,...   -> /tmp/cz/g/<nom>.pkl
import sys,os;sys.path.insert(0,"/tmp/dz");sys.path.insert(0,"/tmp/dz/v4");A=sys.argv[1] if len(sys.argv)>1 else "";sys.argv=sys.argv[:1]
from wear import *
import wear as WR
OUT="/tmp/cz/g/";os.makedirs(OUT,exist_ok=True);WR.OUT=OUT
TOP,BOT,WAIST,AX=1.85,-.5,.65,1.45          # the torso's top and bottom, the waist's joint, the arm's axis
NECK=(.52,.44,1.91)
K.BODY=[(-1.9,.97,.52),(-.9,.98,.51),(-.3,1.0,.50),(1.7,1.0,.50)]
def h(z): return WAIST+(z-.2)*(TOP-WAIST)/1.6 if z>.2 else WAIST+(z-.2)*1.1      # a height on the old form -> on this one
def line(hem,t,cut=1):
    # the hem : shorter over the thighs (the front) and notched at the sides, longer behind : a raised knee has less cloth to go through
    c,q=math.cos(t),math.sin(t);return hem+cut*(.09-.09*q+.11*math.exp(-((1-abs(c))/.10)**2))
CUT=[0]
def tr(hem,ease,flare,top=True,n=128,nz=60,neck=NECK):
    R=[]
    for i in range(nz):
        z=K.lerp(hem,1.62,i/(nz-1));f=max(0,(-.25-z))/.7*flare;a,b=K.interp(K.BODY,z);R.append([Vector((*se(a+ease+f,b+ease+f*.9,k/n*math.tau),z if z>.1 or not CUT[0] else .1+(z-.1)*(line(hem,k/n*math.tau,CUT[0])-.1)/(hem-.1))) for k in range(n)])
    if top:
        for i in range(1,17):
            u=i/16;a=K.lerp(1.0+ease,neck[0],u);b=K.lerp(.5+ease,neck[1],u**1.2);z=K.lerp(1.62,neck[2],1-(1-u)**2.8);R.append([Vector((*se(a,b,k/n*math.tau,K.lerp(P4,2.4,u)),z)) for k in range(n)])
    return R
WR.torso_rings=K.torso_rings=tr
def sl(s,z1,r0,r1,n=64,nz=64):
    R=[];ring=lambda r,z,p:R.append([Vector((s*AX+se(r,r,k/n*math.tau,p)[0],se(r,r,k/n*math.tau,p)[1],z)) for k in range(n)])
    for z,r in ((1.735,.02),(1.733,.18),(1.725,.32),(1.70,.41),(1.64,.455)): ring(r,z,3.4)
    for i in range(nz): t=i/(nz-1);ring(K.lerp(r0,r1,t),K.lerp(1.58,z1,t),K.lerp(4.2,3.2,t))
    return R
WR.sleeve_rings=sl
def frm(arms=True):
    L=[mesh("form",[[Vector((*se(a,b,k/64*math.tau),z)) for k in range(64)] for z,a,b in ((-2.2,.95,.50),(-.5,.97,.49),(1.62,.99,.49),(1.79,.95,.46),(1.86,.5,.4))])[0]]
    for s in(-1,1): L.append(mesh("arm",[[Vector((s*AX+se(r,r,k/32*math.tau,4.5)[0],se(r,r,k/32*math.tau,4.5)[1],z)) for k in range(32)] for z,r in ((-.95,.36),(-.38,.37),(.55,.38),(1.58,.39),(1.65,.34),(1.67,.1))])[0])
    for c in L: c.modifiers.new("c","COLLISION");c.collision.thickness_outer=.012;c.hide_render=True
    return L
WR.form=frm
def body(hem,mat,ease=.05,flare=.12,waist=None,grow=-.05,front=None,arm=None,cut=0):
    CUT[0]=cut;R=tr(hem,ease,flare);CUT[0]=0;n=128;drop=None
    if front: drop=lambda p,k,i:abs(((k+.5)/n*math.tau-1.5*math.pi+math.pi)%math.tau-math.pi)<front
    if arm: drop=lambda p,k,i:abs(p.x)>.86 and (p.y/arm[1])**2+((p.z-arm[0])/arm[2])**2<1
    o,_=mesh("body",R,drop=drop)
    def pf(co,i):
        k=i//n
        if k>=len(R)-9: return 1
        if arm and abs(co.x)>.80 and .7<(co.y/arm[1])**2+((co.z-arm[0])/arm[2])**2<1.7: return 1
        if waist is not None and k<60 and abs(R[k][0].z-waist)<.09: return .9
        return 0
    drape(o,pf,grow);return o
def sleeves(z1,r,grow,cuffpin=False):
    L=[]
    for s in(-1,1):
        R=sl(s,z1,*r);o,_=mesh("sl"+("R" if s>0 else "L"),R);N=len(R);drape(o,lambda co,i:1 if (i//64<12 or (cuffpin and i//64>=N-2)) else 0,grow);L.append(o)
    return L
def collar(h_,lean,open_,mat,neck=(.80,.70,1.86),thick=.05,flare=0,z0=-.08): return K.collar(h_,lean,open_,mat,neck=neck,thick=thick,flare=flare,z0=z0)
def rb(name,path,*a,**k): return ribbon(name,[(x,h(z)) for x,z in path],*a,**k)
BELT=.46
def finish(o,mat,thick=.035,lv=1):                 # one sheet of cloth : the game shows both its sides
    o.data.materials.append(mat);q=o.modifiers.new("ss","SUBSURF");q.levels=q.render_levels=lv
    for v in o.data.vertices: v.co+=v.normal*thick*.5
WR.K.finish=K.finish=finish
G=WR.G;G.clear()
def g(f): G[f.__name__]=f;return f
HEM=-.88
@g
def tunic(cl=(44,56,98),t2=(104,122,178),be=(218,66,50)):
    m,t,b=fabric("cl",C(*cl)),fabric("tr",C(*t2)),fabric("be",C(*be));form=frm();a=(1.22,.42,.52);o=body(HEM,m,cut=1,flare=.12,waist=BELT,arm=a);settle([o],m)
    rb("l1",[(-.46,1.80),(-.36,1.46),(.05,.95),(.45,.45),(.62,.22)],.21,t,[o]);rb("l2",[(.48,1.80),(.38,1.46),(.12,1.10),(-.04,.92)],.21,t,[o],off=.014)
    K.belt(BELT,.38,b,[o]);knot(-.36,BELT,b,1.2,((-.12,-.56),(.10,-.66)))
@g
def highcollar(cl=(40,54,116),be=(34,34,42)):
    m,b=fabric("cl",C(*cl)),fabric("be",C(*be));frm();o=body(HEM,m,cut=1,flare=.12,waist=BELT);S=sleeves(.70,(.465,.52),-.05);settle([o]+S,m);collar(.50,.03,.34,m,flare=.16,thick=.06);K.belt(BELT,.32,b,[o],rows=2);knot(.36,BELT,b,1.1)
@g
def jacket(cl=(242,124,34),tr_=(36,48,104)):
    m,t=fabric("cl",C(*cl)),fabric("tr",C(*tr_));z=solid("zi",C(206,210,218),.3,.7);frm();o=body(-.44,m,ease=.065,flare=0,grow=-.04);S=sleeves(-.30,(.465,.455),-.09,True);settle([o]+S,m)
    collar(.34,.02,.17,t,flare=.06,thick=.07)
    rb("zip",[(0,1.74),(0,1.2),(0,.4),(0,-.62)],.13,t,[o],off=.03);rb("zz",[(0,1.74),(0,1.2),(0,.4),(0,-.62)],.045,z,[o],off=.055,thick=.02);girdle(o,-.50,-.26,t)
    for q in S:
        x=AX if q.data.vertices[0].co.x>0 else -AX;c="R" if x>0 else "L";girdle(q,-.40,-.20,t,x,0,"cuff"+c,.02,64);girdle(q,.98,1.12,t,x,0,"band"+c,.012,64)
    rb("yk",[(-1.02,1.10),(-.5,1.06),(-.08,1.05)],.13,t,[o],off=.022);rb("yk2",[(1.02,1.10),(.5,1.06),(.08,1.05)],.13,t,[o],off=.022)
@g
def haori(cl=(166,208,226),t2=(244,240,230),un=(44,48,66)):
    u,m,t=fabric("un",C(*un)),fabric("cl",C(*cl)),fabric("tr",C(*t2));frm();i,_=mesh("under",tr(-.62,.012,0));K.finish(i,u,.02)
    o=body(-1.02,m,cut=.8,ease=.085,flare=.20,front=.36,grow=-.04);S=sleeves(-.02,(.47,.58),-.04);K.bake(30)
    for x in [o]+S: freeze(x);x.data.materials.clear();K.RAW[x.name]=[v.co.copy() for v in x.data.vertices];K.finish(x,m,.035)
    n=128;vs=K.RAW[o.name];R=len(vs)//n;ks=[k for k in range(n) if abs(((k+.5)/n*math.tau-1.5*math.pi+math.pi)%math.tau-math.pi)>=.36]
    for s in(-1,1):
        k0=min([k for k in ks if (vs[k].x>0)==(s>0) and vs[k].y<0],key=lambda k:abs(vs[k].x));e=[vs[j*n+k0].copy() for j in range(R)]
        for _ in range(8): e=[(e[max(0,j-1)]+e[j]*2+e[min(R-1,j+1)])/4 for j in range(R)]
        b,_=mesh("band",[[Vector((p.x+s*.24*(j/6-.5),p.y-.05-.02*math.sin(j/6*math.pi),p.z)) for j in range(7)] for p in e],close=False);b.data.materials.append(t);q=b.modifiers.new("t","SOLIDIFY");q.thickness=.05;q.offset=0;q=b.modifiers.new("s","SUBSURF");q.levels=q.render_levels=1
    bpy.context.view_layer.update();rb("cord",[(-.30,.72),(-.14,.62),(0,.60),(.14,.62),(.30,.72)],.05,t,[o,i],off=.14,thick=.05)
@g
def gi(cl=(228,223,211),be=(40,38,44)):
    m,b,t=fabric("cl",C(*cl)),fabric("be",C(*be)),fabric("tr",C(240,236,226));frm();o=body(HEM,m,cut=1,flare=.12,waist=BELT,grow=-.04);S=sleeves(.12,(.468,.52),-.05);settle([o]+S,m)
    rb("l2",[(.48,1.80),(.38,1.46),(.12,1.08),(0,.90)],.24,t,[o],off=.015,thick=.05);rb("l1",[(-.46,1.80),(-.36,1.46),(.02,.95),(.42,.45),(.60,.22)],.24,t,[o],thick=.05);K.belt(BELT,.30,b,[o],rows=2);knot(0,BELT,b,1.15,((-.26,-.52),(.26,-.58)),-.68)
@g
def turtle(cl=(136,72,142)):
    m=fabric("cl",C(*cl));frm();o=body(-.60,m,ease=.05,flare=0,grow=-.07);S=sleeves(-.33,(.46,.44),-.11,True);settle([o]+S,m);collar(.28,.0,0,m,neck=(.76,.68,1.86),thick=.09,flare=.02)
if __name__=="__main__":
    for n in (A.split(",") if A else list(G)): WR.bake(n)
