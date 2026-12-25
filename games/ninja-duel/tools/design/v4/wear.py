# Ninja Duel V4: one mesh per garment. Its cloth is simulated on the game's block body, at rest; the same
# mesh is photographed alone (the thumbnail) and worn, bent by the body's own joints (whole sleeves).
import sys;sys.path.insert(0,"/tmp/dz")
import bpy,math,numpy as np,pickle,os,time
from mathutils import Vector,Matrix,noise
import cloth as K
from cloth import C,mesh,fabric,solid,freeze,ribbon,clear
OUT="/tmp/dz/v4/g/";os.makedirs(OUT,exist_ok=True)
# the block body, in studs: z up here, front -y (centre of the lower torso at 0)
K.BODY=[(-1.9,.98,.52),(-.9,.98,.52),(-.3,.97,.50),(.1,.98,.50),(.8,1.0,.50),(1.5,1.0,.50)]
P4=5.0
_se=K.se
def se(a,b,t,p=None): return _se(a,b,t,P4 if p is None else p)
K.se=se
def torso_rings(hem,ease,flare,top=True,n=128,nz=60,neck=(.50,.42,1.86)):
    R=[]
    for i in range(nz):
        z=K.lerp(hem,1.55,i/(nz-1));a,b=K.interp(K.BODY,z);f=max(0,(-.25-z))/.9*flare
        R.append([Vector((*se(a+ease+f,b+ease+f*.9,k/n*math.tau),z)) for k in range(n)])
    if top:
        m=16
        for i in range(1,m+1):
            u=i/m;a=K.lerp(1.0+ease,neck[0],u);b=K.lerp(.5+ease,neck[1],u**1.2);z=K.lerp(1.55,neck[2],1-(1-u)**2.6)
            R.append([Vector((*se(a,b,k/n*math.tau,K.lerp(P4,2.4,u)),z)) for k in range(n)])
    return R
K.torso_rings=torso_rings
def sleeve_rings(s,length,r0,r1,n=64,nz=64):
    # along the hanging arm (centre 1.5, from the shoulder 1.84 to the wrist -.42)
    z1=1.62-length*2.12;R=[]
    for i,(z,r) in enumerate([(1.905,.02),(1.90,.18),(1.885,.34),(1.84,.46),(1.76,.52)]): R.append([Vector((s*1.52+se(r,r,k/n*math.tau,3.0)[0],se(r,r,k/n*math.tau,3.0)[1],z)) for k in range(n)])
    for i in range(nz):
        t=i/(nz-1);z=K.lerp(1.68,z1,t);r=K.lerp(r0,r1,t);R.append([Vector((s*1.52+se(r,r,k/n*math.tau,3.0)[0],se(r,r,k/n*math.tau,3.0)[1],z)) for k in range(n)])
    return R
def form(arms=True):
    o,_=mesh("form",[[Vector((*se(a-.0,b-.0,k/64*math.tau),z)) for k in range(64)] for z,a,b in ((-2.2,.96,.50),(-.4,.96,.49),(1.5,.99,.49),(1.72,.95,.46),(1.8,.5,.4))]);L=[o]
    if arms:
        for s in (-1,1): L.append(mesh("arm",[[Vector((s*1.52+se(r,r,k/32*math.tau,3.2)[0],se(r,r,k/32*math.tau,3.2)[1],z)) for k in range(32)] for z,r in ((-1.0,.44),(-.3,.445),(1.6,.455),(1.78,.40),(1.84,.2))])[0])
    for c in L: c.modifiers.new("c","COLLISION");c.collision.thickness_outer=.012;c.hide_render=True
    return L
def drape(o,pf,grow,frames=30,stiff=9,bend=.5): K.pin(o,pf);K.sim(o,grow,stiff,bend,frames)
def body(hem,mat,ease=.045,flare=.12,waist=None,grow=-.06,neck=(.50,.42,1.86),front=None,arm=None):
    R=torso_rings(hem,ease,flare,neck=neck);n=128;drop=None
    if front: drop=lambda p,k,i:abs(((k+.5)/n*math.tau-1.5*math.pi+math.pi)%math.tau-math.pi)<front
    if arm: drop=lambda p,k,i:abs(p.x)>.86 and (p.y/arm[1])**2+((p.z-arm[0])/arm[2])**2<1
    o,_=mesh("body",R,drop=drop)
    def pf(co,i):
        k=i//n
        if k>=len(R)-7: return 1
        if arm and abs(co.x)>.80 and .7<(co.y/arm[1])**2+((co.z-arm[0])/arm[2])**2<1.7: return 1
        if waist is not None and k<60 and abs(R[k][0].z-waist)<.10: return .9
        return 0
    drape(o,pf,grow);return o
def sleeves(length,mat,r=(.53,.53),grow=-.10,cuffpin=True):
    L=[]
    for s in (-1,1):
        R=sleeve_rings(s,length,*r);n=64;o,_=mesh("sl"+("R" if s>0 else "L"),R);N=len(R)
        drape(o,lambda co,i:1 if (i//n<10 or (cuffpin and i//n>=N-2)) else 0,grow);L.append(o)
    return L
def tubeband(s,z0,z1,r,mat,name="cuff",x=1.52):
    R=[[Vector((s*x+se(q,q,k/64*math.tau,3.0)[0],se(q,q,k/64*math.tau,3.0)[1],z)) for k in range(64)] for z,q in ((z0,r-.05),(z0+.01,r),(z0+(z1-z0)*.5,r+.02),(z1-.01,r),(z1,r-.05))]
    o,_=mesh(name,R);o.data.materials.append(mat);q=o.modifiers.new("s","SUBSURF");q.levels=q.render_levels=1;return o
def ringband(z0,z1,off,mat,name="hem",tilt=0):
    R=[]
    for u,e in ((0,-.04),(.06,.02),(.5,.045),(.94,.02),(1,-.04)):
        z=K.lerp(z0,z1,u);a,b=K.interp(K.BODY,z);R.append([Vector((*se(a+off+e,b+off+e,k/128*math.tau),z+tilt*math.cos(k/128*math.tau))) for k in range(128)])
    o,_=mesh(name,R);o.data.materials.append(mat);q=o.modifiers.new("s","SUBSURF");q.levels=q.render_levels=1;return o
def girdle(o,z0,z1,mat,cx=0,cy=0,name="hem",off=.02,n=96,seg=8):
    # a band of cloth on the settled one: as far out as it goes, evened
    def rad(z):
        rr=[]
        for k in range(n):
            t=k/n*math.tau;d=Vector((math.cos(t),math.sin(t),0));ok,loc,_,_=o.ray_cast(Vector((cx+d.x*3,cy+d.y*3,z)),-d);rr.append(math.hypot(loc.x-cx,loc.y-cy) if ok else 0)
        m=sorted(rr)[n//2];return [r if r>m*.6 else m for r in rr]
    b=[max(q) for q in zip(*[rad(K.lerp(z0,z1,u)) for u in (.05,.3,.55,.8,.95)])]
    for _ in range(4): b=[max(b[k],(b[k-1]+b[(k+1)%n])/2)*.6+.4*(b[k-1]+b[(k+1)%n])/2 for k in range(n)]
    R=[]
    for i in range(seg+1):
        u=i/seg;e=.045*math.sin(u*math.pi)**.5+off if 0<i<seg else -.03
        R.append([Vector((cx+(b[k]+e)*math.cos(k/n*math.tau),cy+(b[k]+e)*math.sin(k/n*math.tau),K.lerp(z0,z1,u))) for k in range(n)])
    x,_=mesh(name,R);x.data.materials.append(mat);q=x.modifiers.new("s","SUBSURF");q.levels=q.render_levels=1;return x
def collar(h,lean,open_,mat,neck=(.50,.42,1.86),thick=.05,flare=0,z0=-.05): return K.collar(h,lean,open_,mat,neck=neck,thick=thick,flare=flare,z0=z0)
def settle(objs,mat,frames=30,thick=.03,mats=None):
    K.bake(frames)
    for o in objs:
        freeze(o);o.data.materials.clear();K.finish(o,(mats or {}).get(o.name,mat),thick)
    bpy.context.view_layer.update()
def knot(x,z,m,s=1.1,tails=((-.12,-.60),(.10,-.72)),y=-.66): K.knot(x,z,m,s,y=y,tails=tails)
G={}
def g(f): G[f.__name__]=f;return f
@g
def jacket(cl=(242,124,34),tr=(36,48,104)):
    m,t=fabric("cl",C(*cl)),fabric("tr",C(*tr));z=solid("zi",C(206,210,218),.3,.7);form();o=body(-.42,m,ease=.06,flare=0,grow=-.045);S=sleeves(.93,m,(.535,.52),-.11);settle([o]+S,m)
    collar(.44,.02,.17,t,neck=(.80,.74,1.80),flare=.07,thick=.07,z0=-.10);ribbon("zip",[(0,1.72),(0,1.2),(0,.4),(0,-.40)],.13,t,[o],off=.03);ribbon("zz",[(0,1.72),(0,1.2),(0,.4),(0,-.40)],.045,z,[o],off=.055,thick=.02)
    girdle(o,-.46,-.20,t)
    for q in S:
        sx=1.52 if q.data.vertices[0].co.x>0 else -1.52;c="R" if sx>0 else "L";girdle(q,-.36,-.12,t,sx,0,"cuff"+c,.02,64);girdle(q,1.00,1.15,t,sx,0,"band"+c,.012,64)
    ribbon("yk",[(-1.02,1.10),(-.5,1.06),(-.08,1.05)],.13,t,[o],off=.022);ribbon("yk2",[(1.02,1.10),(.5,1.06),(.08,1.05)],.13,t,[o],off=.022)
@g
def tunic(cl=(44,56,98),tr=(104,122,178),be=(218,66,50)):
    m,t,b=fabric("cl",C(*cl)),fabric("tr",C(*tr)),fabric("be",C(*be));form();a=(1.18,.40,.60);o=body(-.98,m,flare=.20,waist=-.08,grow=-.05,arm=a);settle([o],m)
    ribbon("l1",[(-.46,1.80),(-.36,1.46),(.05,.95),(.45,.45),(.66,.10)],.21,t,[o]);ribbon("l2",[(.48,1.80),(.38,1.46),(.12,1.10),(-.04,.92)],.21,t,[o],off=.014);pass
    K.belt(-.10,.40,b,[o]);knot(-.36,-.10,b,1.25)
@g
def highcollar(cl=(40,54,116),be=(34,34,42)):
    m,b=fabric("cl",C(*cl)),fabric("be",C(*be));form();o=body(-.94,m,flare=.18,waist=-.08,grow=-.05);S=sleeves(.48,m,(.56,.62),-.07,False);settle([o]+S,m);collar(.62,.03,.34,m,neck=(.80,.74,1.80),flare=.20,thick=.06,z0=-.10);K.belt(-.10,.32,b,[o],rows=2);knot(.36,-.10,b,1.1)
@g
def haori(cl=(166,208,226),tr=(244,240,230),un=(44,48,66)):
    u,m,t=fabric("un",C(*un)),fabric("cl",C(*cl)),fabric("tr",C(*tr));form();i,_=mesh("under",torso_rings(-.60,.0,0));K.finish(i,u,.02)
    o=body(-1.10,m,ease=.075,flare=.24,front=.36,grow=-.045);S=sleeves(.74,m,(.58,.74),-.05,False);K.bake(30)
    for x in [o]+S: freeze(x);x.data.materials.clear();K.RAW[x.name]=[v.co.copy() for v in x.data.vertices];K.finish(x,m,.035)
    n=128;vs=K.RAW[o.name];R=len(vs)//n;ks=[k for k in range(n) if abs(((k+.5)/n*math.tau-1.5*math.pi+math.pi)%math.tau-math.pi)>=.36]
    for s in (-1,1):
        k0=min([k for k in ks if (vs[k].x>0)==(s>0) and vs[k].y<0],key=lambda k:abs(vs[k].x));e=[vs[j*n+k0].copy() for j in range(R)]
        for _ in range(8): e=[(e[max(0,j-1)]+e[j]*2+e[min(R-1,j+1)])/4 for j in range(R)]
        b,_=mesh("band",[[Vector((p.x+s*.24*(j/6-.5),p.y-.05-.02*math.sin(j/6*math.pi),p.z)) for j in range(7)] for p in e],close=False);b.data.materials.append(t);q=b.modifiers.new("t","SOLIDIFY");q.thickness=.05;q.offset=0;q=b.modifiers.new("s","SUBSURF");q.levels=q.render_levels=1
    bpy.context.view_layer.update();ribbon("cord",[(-.30,.62),(-.14,.50),(0,.48),(.14,.50),(.30,.62)],.05,t,[o,i],off=.14,thick=.05);pass
@g
def gi(cl=(228,223,211),be=(40,38,44)):
    m,b,t=fabric("cl",C(*cl)),fabric("be",C(*be)),fabric("tr",C(240,236,226));form();o=body(-.96,m,flare=.20,waist=-.08,grow=-.045);S=sleeves(.66,m,(.56,.60),-.06,False);settle([o]+S,m)
    ribbon("l2",[(.48,1.80),(.38,1.46),(.12,1.08),(0,.90)],.24,t,[o],off=.015,thick=.05);ribbon("l1",[(-.46,1.80),(-.36,1.46),(.02,.95),(.42,.45),(.62,.10)],.24,t,[o],thick=.05);pass;K.belt(-.10,.30,b,[o],rows=2);knot(0,-.10,b,1.2,((-.28,-.58),(.28,-.64)),-.68)
@g
def turtle(cl=(136,72,142)):
    m=fabric("cl",C(*cl));form();o=body(-.60,m,ease=.045,flare=0,grow=-.09);S=sleeves(.95,m,(.525,.505),-.13);settle([o]+S,m);collar(.36,.0,0,m,neck=(.77,.72,1.80),thick=.09,flare=.02,z0=-.08)
def bake(n):
    clear();t=time.time();G[n]();dg=bpy.context.evaluated_depsgraph_get();out=[]
    for o in bpy.context.scene.objects:
        if o.type!="MESH" or o.name.startswith(("form","arm")): continue
        me=bpy.data.meshes.new_from_object(o.evaluated_get(dg));M=o.matrix_world
        v=np.array([M@q.co for q in me.vertices],np.float32);f=[tuple(p.vertices) for p in me.polygons];mt=o.data.materials[0];b=mt.node_tree.nodes["Principled BSDF"]
        mix=[x for x in mt.node_tree.nodes if x.type=="MIX"];c=tuple(mix[0].inputs[7].default_value)[:3] if mix else tuple(b.inputs["Base Color"].default_value)[:3]
        out.append(dict(name=o.name,v=v,f=f,col=c,metal=b.inputs["Metallic"].default_value))
    pickle.dump(out,open(OUT+n+".pkl","wb"));print("OK",n,round(time.time()-t,1),sum(len(p["v"]) for p in out),flush=True)
if __name__=="__main__":
    for n in sys.argv[1].split(","): bake(n)
