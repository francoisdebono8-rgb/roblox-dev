# The trousers of the validated pictures, made for the game (Client/ClothData5): one cloth from hip to shin, each half going into
# the other at the knee so that a bent leg never shows the skin, then the bands wound round the shin. Same contract as cloth5.py.
import sys,math,base64
import numpy as np
N=44
def ring(hx,hz,r,n=N):
    """a rounded box seen from above: points and outward normals, evenly spaced"""
    P=[];Q=[]
    L=[2*(hx-r),2*(hz-r)];per=2*(L[0]+L[1])+2*math.pi*r
    for i in range(n):
        s=per*(i+.5)/n           # (a point on each corner of a leg)
        # start: middle of the front, going to +x
        s+=L[0]/2
        seq=[("l",0),("c",0),("l",1),("c",1),("l",2),("c",2),("l",3),("c",3)]
        s%=per
        for k,q in seq:
            l=(L[q%2] if k=="l" else math.pi*r/2)
            if s<=l: break
            s-=l
        a=[-math.pi/2,0,math.pi/2,math.pi][q]     # the outward direction of the side (front is -z)
        nx,nz=math.cos(a),math.sin(a);tx,tz=-nz,nx
        c=[(hx-r,-(hz-r)),(hx-r,hz-r),(-(hx-r),hz-r),(-(hx-r),-(hz-r))]
        if k=="l":
            b=[(-(hx-r),-hz),(hx,-(hz-r)),(hx-r,hz),(-hx,hz-r)][q];P.append((b[0]+tx*s,b[1]+tz*s));Q.append((nx,nz))
        else:
            t=a+s/r;P.append((c[q][0]+math.cos(t)*r,c[q][1]+math.sin(t)*r));Q.append((math.cos(t),math.sin(t)))
    return np.array(P),np.array(Q)
TH=np.linspace(0,2*np.pi,N,endpoint=False)
def ridge(x,p=2.2): return (1-np.abs(np.sin(x)))**p
def bump(y,c,w): return np.exp(-((y-c)/w)**2)
def grid(ys,off,sh,hx=.5,hz=.5,r=.05,low=None):
    P,Q=ring(hx,hz,r);V=[];C=[]
    for y in ys:
        o=np.broadcast_to(off(TH,y),(N,));yy=np.full(N,y) if low is None else y+low(y)*np.clip(-P[:,1]/.5,-.4,1);V.append(np.c_[P[:,0]+Q[:,0]*o,yy,P[:,1]+Q[:,1]*o]);C.append(np.broadcast_to(sh(TH,y,o),(N,)))
    n=len(ys);T=[]
    for i in range(n-1):
        for j in range(N):
            a,b,c,d=i*N+j,i*N+(j+1)%N,(i+1)*N+(j+1)%N,(i+1)*N+j
            T+= [(a,b,c),(a,c,d)] if (i+j)%2 else [(a,b,d),(b,c,d)]
    return np.concatenate(V),np.array(T),np.clip(np.concatenate(C),0,1)
def outward(v,t,cx=0,cz=0):
    n=np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]]);c=v[t].mean(1)-np.array([cx,0,cz]);c[:,1]=0
    f=(n*c).sum(1)<0;t=t.copy();t[f]=t[f][:,::-1];return t
def upper(s,loose):
    def off(th,y):
        k=np.clip((.60-y)/1.25,0,1)                                                     # 0 at the hip, 1 past the knee
        o=.040+loose*.075*k
        o=o+loose*(.052*ridge(1.5*th+s*.6-2.2*y,3)*bump(y,.36,.26)                      # pulled from the crotch
          +.050*ridge(2*th-s*1.1+3.4*y,2.6)*bump(y,-.40,.22)                            # broken over the knee
          +.030*ridge(1.5*th+2.0-5.2*y,2.4)*bump(y,-.62,.14))
        return o-.028*np.clip((y-.50)/.10,0,1)-.06*np.clip((y-.62)/.18,0,1)
    def sh(th,y,o): return .74+3.0*(o-off(th,y).mean())+.10*np.clip(y+.3,0,.5)-.22*bump(y,.62,.12)-.10*np.clip((-.62-y)/.1,0,1)
    return grid(np.r_[.80,.70,np.linspace(.605,-.735,21)],off,sh,low=lambda y:-.13*np.clip((-.35-y)/.38,0,1)**2)
def lower(s,loose,end):
    top=.66
    def off(th,y):
        k=np.clip((top-y)/(top-end),0,1);puff=math.sin(math.pi*min(1,k*.93+.12))
        k=np.maximum(k,0);o=.050-.050*np.clip((y-.62)/.3,0,1)+(1-np.clip((y-.54)/.3,0,1))*loose*(.070*puff+.050*ridge(3*th+s*.4+1.2*y,2.0)*k**1.5*(1-.35*k)+.045*ridge(1.5*th-.8*s-4.0*y,2.6)*bump(k,.42,.24))
        pinch=np.clip((k-.86)/.14,0,1);return o*(1-pinch)+(.046+.008*ridge(3*th+s*.4,1.6))*pinch
    def sh(th,y,o):
        k=(top-y)/(top-end);return .74+2.8*(o-off(th,y).mean())-.30*np.clip((k-.80)/.2,0,1)-.12*np.clip((.10-k)/.10,0,1)
    return grid(np.r_[.90,.79,np.linspace(top,end,19)],off,sh,low=lambda y:.06*np.clip((y-.5)/.3,0,1))
def bands(s,y0,y1,n):
    V=[];T=[];C=[];b=0;h=(y0-y1)/n
    P,Q=ring(.5,.5,.05)
    for k in range(n):
        y=y0-h*(k+.5);ph=(k%2)*math.pi+.5*s+k*.7
        rows=[(.62,.056,.62),(.40,.070,.95),(-.25,.074,1.0),(-.62,.062,.78)]
        for i,(u,o,c) in enumerate(rows):
            yy=y+u*h+.018*np.cos(TH-ph);V.append(np.c_[P[:,0]+Q[:,0]*(o+.004*(k%2)),yy,P[:,1]+Q[:,1]*(o+.004*(k%2))]);C.append(np.full(N,c)*(1-.05*(k%3)))
        for i in range(3):
            for j in range(N):
                a,d=b+i*N+j,b+(i+1)*N+j;a2,d2=b+i*N+(j+1)%N,b+(i+1)*N+(j+1)%N;T+=[(a,a2,d2),(a,d2,d)]
        b+=4*N
    return np.concatenate(V),np.array(T),np.concatenate(C)
def hips(n=14):
    def off(th,y): return .046+.010*ridge(2*th+3*y,2)*np.clip((.10-y)/.3,0,1)
    def sh(th,y,o): return .80-.20*np.clip((-.12-y)/.1,0,1)-.12*(abs(y-.13)<.012)
    return grid(np.array([.215,.17,.142,.13,.118,.05,-.02,-.09,-.15,-.215]),off,sh,1.0,.5,.05)
def pocket(s):
    """a pocket on the outside of the thigh: a box with a flap"""
    V=[];T=[];C=[];b=0
    for (y0,y1,z0,z1,o0,o1,c) in [(.02,-.34,-.27,.27,.05,.150,.9),(.06,-.08,-.29,.29,.06,.172,1.0)]:
        q=[(y0,z0),(y0,z1),(y1,z1),(y1,z0)];k=.03
        for o,sk,cc in((o0,0,.45),(o1-.02,0,.8),(o1,k,c)):
            for (y,z) in q: V.append((s*(.5+o),y-math.copysign(sk,y-(y0+y1)/2),z-math.copysign(sk,z)));C.append(cc)
        for r in(0,1):
            for j in range(4): a,d=b+r*4+j,b+r*4+4+j;a2,d2=b+r*4+(j+1)%4,b+r*4+4+(j+1)%4;T+=[(a,a2,d2),(a,d2,d)]
        T+=[(b+8,b+9,b+10),(b+8,b+10,b+11)];b+=12
    v=np.array(V,float);t=np.array(T);m=np.array([s*.4,(-.16),0]);n=np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]]);f=(n*(v[t].mean(1)-m)).sum(1)<0;t[f]=t[f][:,::-1]
    return v,t,np.array(C)
OUT=[];ALL={}
def put(model,on,sl,v,t,c,turn=True):
    if turn: t=outward(v,t)
    lo,hi=v.min(0),v.max(0);o=(lo+hi)/2;h=np.maximum((hi-lo)/2,1e-3)
    col=np.clip(255*(.30+.70*np.clip(c,0,1)),0,255).round().astype(np.uint8);q=np.clip(np.round(((v-o)/h+1)/2*65535),0,65535).astype("<u2")
    d=base64.b64encode(q.tobytes()+np.repeat(col[:,None],3,1).tobytes()+t.astype("<u2").tobytes()).decode()
    OUT.append('{"%s","%s","%s",{name="%s_%s_5",mat="Fabric",both=true,o={%.4f,%.4f,%.4f},h={%.4f,%.4f,%.4f},n=%d,m=%d,\n\t\td="%s"}}'%(model,on,sl,on,sl,*o,*h,len(v),len(t),d))
    ALL.setdefault(model,[]).append((on,sl,v,t,c))
def belt(y,h,o=.052):
    """a band round the waist"""
    P,Q=ring(1.0,.5,.05);V=[];C=[];T=[]
    rows=[(h,o-.012,.6),(h*.72,o,1.0),(-h*.72,o,1.0),(-h,o-.012,.6)]
    for u,k,c in rows: V.append(np.c_[P[:,0]+Q[:,0]*k,np.full(N,y+u),P[:,1]+Q[:,1]*k]);C.append(np.full(N,c))
    for i in range(3):
        for j in range(N): a,d=i*N+j,(i+1)*N+j;a2,d2=i*N+(j+1)%N,(i+1)*N+(j+1)%N;T+=[(a,a2,d2),(a,d2,d)]
    return np.concatenate(V),np.array(T),np.concatenate(C)
def pleat(th,s): return np.abs(((th*7/(2*np.pi)+.25*s)%1)-.5)*2      # the hakama's deep folds, straight down
def hakama(s,part):
    ys=np.r_[.80,.70,np.linspace(.605,-.735,17)] if part=="u" else np.r_[.90,.79,np.linspace(.66,-.42,15)]
    def off(th,y):
        k=np.clip((.60-y)/2.40,0,1) if part=="u" else np.clip((1.80-y)/2.40,0,1)
        o=.036+.20*k**.8+.085*k**.7*(pleat(th,s)-.5)
        return o-(.035*np.clip((y-.50)/.2,0,1) if part=="u" else .11*np.clip((y-.50)/.3,0,1))
    def sh(th,y,o):
        k=np.clip((.60-y)/2.4,0,1) if part=="u" else np.clip((1.80-y)/2.4,0,1)
        return .62+.38*pleat(th,s)**.7*min(1,.35+k*2)+.38*(1-min(1,.35+k*2))*.5
    low=(lambda y:-.10*np.clip((-.35-y)/.38,0,1)**2) if part=="u" else (lambda y:.06*np.clip((y-.5)/.3,0,1))
    return grid(ys,off,sh,low=low)
def shorts(s,end,flare):
    """to `end` on the thigh, open below"""
    def off(th,y):
        k=np.clip((.60-y)/(.60-end),0,1);return .040+flare*k+.040*ridge(1.5*th+s*.6-2.2*y,3)*bump(y,.36,.26)+.030*ridge(2.5*th+s,2)*k-.028*np.clip((y-.50)/.10,0,1)-.06*np.clip((y-.62)/.18,0,1)
    def sh(th,y,o): return .80+2.6*(o-off(th,y).mean())-.20*bump(y,.62,.12)-.12*(abs(y-end-.07)<.02)
    return grid(np.r_[.80,.70,np.linspace(.605,end+.10,12),end+.08,end+.06,end],off,sh)
def tight(s,part):
    ys=np.r_[.80,.70,np.linspace(.605,-.70,11)] if part=="u" else np.r_[.88,.76,np.linspace(.64,-.50,11)]
    def off(th,y): return .030-.02*np.clip((y-.6)/.2,0,1)+(0 if part=="u" else -.002)+.012*ridge(2*th+3*y,2)*bump(y,-.55 if part=="u" else .5,.2)
    def sh(th,y,o): return np.full(N,.86)+4*(o-np.mean(off(th,y)))
    return grid(ys,off,sh,low=lambda y:-.12*np.clip((-.35-y)/.38,0,1)**2 if part=="u" else .05*np.clip((y-.5)/.3,0,1))
def weights():
    def off(th,y): return .075+.045*(1-abs((y+.2207)/.17)**4)
    def sh(th,y,o): return 1-.35*(np.abs(((th*6/(2*np.pi))%1)-.5)<.045)-.25*(abs(y+.2207)>.15)
    return grid(np.linspace(-.39,-.05,9),off,sh)
def both(model,slot,part,make,n=None):
    for side,s in(("Right",1),("Left",-1)):
        q=make(s)
        if s<0: q[0][:,0]*=-1
        put(model,side+part,slot,*q)
for model,loose,end,wrap in(("Pants",.85,-.02,"Tie"),("WrapPants",1.15,.16,"Wrap"),("CargoPants",1.0,-.40,"Tie")):
    put(model,"LowerTorso","Cloth",*hips())
    both(model,"Cloth","UpperLeg",lambda s:upper(s,loose));both(model,"Cloth","LowerLeg",lambda s:lower(s,loose,end))
    both(model,wrap,"LowerLeg",lambda s:bands(s,end+.05,-.50,{"Pants":5,"WrapPants":6,"CargoPants":2}[model]))
    if model=="CargoPants":
        for side,s in(("Right",1),("Left",-1)): put(model,side+"UpperLeg","Pocket",*pocket(s),turn=False)
put("Hakama","LowerTorso","Cloth",*hips());put("Hakama","LowerTorso","Belt",*belt(.06,.10))
both("Hakama","Cloth","UpperLeg",lambda s:hakama(s,"u"));both("Hakama","Cloth","LowerLeg",lambda s:hakama(s,"l"))
put("LongShorts","LowerTorso","Cloth",*hips());put("LongShorts","LowerTorso","Belt",*belt(.06,.075))
both("LongShorts","Cloth","UpperLeg",lambda s:shorts(s,-.70,.10))
put("Shorts","LowerTorso","Cloth",*hips());both("Shorts","Cloth","UpperLeg",lambda s:shorts(s,-.20,.09))
both("Shorts","Wrap","LowerLeg",lambda s:bands(s,.52,-.50,8))
put("Leggings","LowerTorso","Cloth",*hips());both("Leggings","Cloth","UpperLeg",lambda s:tight(s,"u"));both("Leggings","Cloth","LowerLeg",lambda s:tight(s,"l"));both("Leggings","Weights","LowerLeg",lambda s:weights())
for model in ALL: print(model,sum(len(p[3]) for p in ALL[model]))
if __name__=="__main__":
    D="/home/claude/roblox-dev/games/ninja-duel/src/Client/"
    M=[[]];n=0
    for q in OUT:
        if n+len(q)>170000: M.append([]);n=0
        M[-1].append(q);n+=len(q)
    for i,q in enumerate(M): open(D+f"ClothData{i+5}.luau","w").write("-- Generated by tools/design/atelier_v5/legs5.py (DESIGN, V5). Do not edit: re-run the script.\n-- {model, body part, colour slot, piece}: the trousers, as the tops of ClothData1-4 (a proposal, Client/Cloth).\nreturn {\n"+"".join("\t"+z+",\n" for z in q)+"}\n")
    print(len(M),sum(map(len,OUT))//1000,"k")
