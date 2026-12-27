# Le banc des vêtements (DESIGN, 27/12) : les tenues portées par le corps unique (Server/World.RIG), dans les vraies
# animations du jeu, sans Studio. Il pose les pièces comme Client/OutfitDress (place, skinChain), dessine le corps en
# magenta et compte la peau qui n'est pas nue au repos. Données : poses.luau (lune) -> /tmp/cz.
import json,base64,ctypes,os,subprocess,numpy as np
D="/tmp/cz/";HERE=os.path.dirname(os.path.abspath(__file__))
RIG={"UpperTorso":(2,1.4,1),"LowerTorso":(2,1,1),"UpperArm":(.8,1.1,.8),"LowerArm":(.76,.95,.76),"Hand":(.72,.5,.72),"UpperLeg":(.85,1.1,.85),"LowerLeg":(.8,1.05,.8),"Foot":(.8,.42,1.15),"Head":(1.2,1.2,1.2)}
STD={"UpperTorso":(2,1.6,1),"LowerTorso":(2,.4,1),"UpperArm":(1,1.169,1),"LowerArm":(1,1.052,1),"Hand":(1,.3,1),"UpperLeg":(1,1.217,1),"LowerLeg":(1,1.193,1),"Foot":(1,.3,1),"Head":(1.2,1.2,1.2)}
REFM=dict(RIG,Head=(1.2,1.2,1.2))
def base(n): return n.replace("Left","").replace("Right","")
def size(n): return np.array(RIG[base(n)],float)
# joint : (clip's name, parent, child, C0, C1)
J=[("Root",None,"LowerTorso",(0,0,0),(0,0,0)),("Waist","LowerTorso","UpperTorso",(0,.65,0),(0,-.5,0)),("Neck","UpperTorso","Head",(0,.9,0),(0,-.4,0))]
for s,p in((-1,"Left"),(1,"Right")):
    J+=[(p,"UpperTorso",p+"UpperArm",(s*1.05,.45,0),(-s*.4,.5,0)),(p+"Elbow",p+"UpperArm",p+"LowerArm",(0,-.55,0),(0,.45,0)),(p+"Wrist",p+"LowerArm",p+"Hand",(0,-.48,0),(0,.25,0)),
        (p+"Hip","LowerTorso",p+"UpperLeg",(s*.5,-.55,0),(0,.5,0)),(p+"Knee",p+"UpperLeg",p+"LowerLeg",(0,-.55,0),(0,.5,0)),(p+"Ankle",p+"LowerLeg",p+"Foot",(0,-.5,0),(0,.2,.15))]
def T(v): m=np.eye(4);m[:3,3]=v;return m
def pose(j=None):
    W={}
    for n,a,b,c0,c1 in J:
        m=np.eye(4);c=(j or {}).get(n)
        if c: m[:3,:3]=np.array(c[3:]).reshape(3,3);m[:3,3]=c[:3]
        W[b]=(W[a] if a else np.eye(4))@T(c0)@m@T(-np.array(c1))
    return W
REST=pose()
def unpack(p):
    raw=base64.b64decode(p["d"]);n,m=p["n"],p["m"];q=np.frombuffer(raw,"<u2",n*3).reshape(n,3)/65535*2-1
    c=np.frombuffer(raw,"u1",n*3,n*6).reshape(n,3);t=np.frombuffer(raw,"<u2",m*3,n*9).reshape(m,3).astype(np.int32)
    return q*np.array(p["h"]),c,(t[:,[0,2,1]] if p.get("flip") else t)
UP=.3        # OutfitDress.SKIN_UP
def sm(x): x=np.clip(x,0,1);return x*x*(3-2*x)
OPEN={"UpperArm":1.15,"LowerArm":1.15,"Hand":1.15}
def place(p,ref):
    """a piece in its limb's own space, as OutfitDress.place (the box) puts it on the one body"""
    v,c,t=unpack(p);on=p["on"];b=base(on);k=np.array(RIG[b])/np.array(ref[b]);o=np.array(p["o"])
    if b in OPEN: k=k*np.array([OPEN[b],1,OPEN[b]])
    if b in("Hand","Foot"): k[1]=min(k[1],max(RIG[b][0]/ref[b][0],RIG[b][2]/ref[b][2])*1.2)
    y0=o[1]-p["h"][1]+ref[b][1]/2
    if b=="LowerTorso" and y0<-.05:                       # what hangs under the hips follows the legs (Dress.legScale)
        L=(RIG["UpperLeg"][1]+RIG["LowerLeg"][1])/(REFM["UpperLeg"][1]+REFM["LowerLeg"][1]);h=v[:,1]+o[1]+ref[b][1]/2
        top=o[1]+p["h"][1]+ref[b][1]/2;nt=top*k[1] if top>0 else top*L;nb=y0*L;yy=nb+(h-y0)/(top-y0)*(nt-nb)-RIG[b][1]/2
        return np.c_[(v[:,0]+o[0])*k[0],yy,(v[:,2]+o[2])*k[2]],c,t
    return (v+o)*k,c,t
class Wear:
    """pieces : [(spec, ref, rgb)] -> per piece, the vertices at rest in the limb and what drives them"""
    def __init__(s,pieces):
        s.L=[];cross=set()
        P=[(p,*place(p,ref),rgb,p.get("item","")) for p,ref,rgb in pieces]
        for p,v,c,t,rgb,it in P:
            if base(p["on"])=="UpperArm" and v[:,1].min()<-.55: cross.add(p["on"].replace("UpperArm",""))
        for p,v,c,t,rgb,it in P:
            on=p["on"];b=base(on);side=on.replace(b,"") if b not in("UpperTorso","LowerTorso","Head") else "";w=[(on,np.ones(len(v)))]
            arm=b in("UpperArm","LowerArm") and side in cross;leg=b in("UpperLeg","LowerLeg")
            if arm or leg:
                K="Arm" if arm else "Leg";U,Lw=side+"Upper"+K,side+"Lower"+K;up="UpperTorso" if arm else "LowerTorso";Sy=RIG["Upper"+K][1]
                if b.startswith("Upper"):
                    d=v[:,1]+.55;bd=max(.1*Sy,.08);wl=np.where(d>=0,.5*(1-sm(d/bd)),.5+.5*sm(-d/bd));wu=UP*(1-sm((.5-v[:,1])/max(.1*Sy,.15)));wu=np.where(wl+wu>.95,np.maximum(0,.95-wl),wu);w=[(U,1-wl-wu),(Lw,wl),(up,wu)]
                else:
                    yj=.45 if arm else .5;d=yj-v[:,1];bd=max(.1*RIG["Lower"+K][1],.08);wr=np.where(d>=0,.5*(1-sm(d/bd)),.5+.5*sm(-d/bd));w=[(U,wr),(Lw,1-wr)]
            s.L.append(dict(on=on,slot=p["slot"],item=it,v=v,c=c,t=t,rgb=rgb,w=w))
    def at(s,W):
        out=[]
        for q in s.L:
            h=np.c_[q["v"],np.ones(len(q["v"]))]@REST[q["on"]].T;r=0
            for n,w in q["w"]: r=r+w[:,None]*(h@(W[n]@np.linalg.inv(REST[n])).T)[:,:3]
            out.append(r)
        return out
# ---- the block body of Roblox : boxes with a soft edge
def rbox(s,r=.07,k=5):
    s=np.array(s)/2;V=[];F=[];n=k+1;g=np.linspace(-1,1,n)
    for a in range(3):
        for sg in(-1,1):
            u,w=np.meshgrid(g,g,indexing="ij");p=np.zeros((n*n,3));p[:,a]=sg;p[:,(a+1)%3]=u.ravel();p[:,(a+2)%3]=w.ravel();b=len(V)*n*n
            for i in range(k):
                for j in range(k):
                    q=[b+i*n+j,b+(i+1)*n+j,b+(i+1)*n+j+1,b+i*n+j+1];q=q if sg>0 else q[::-1];F+= [q[:3],[q[0],q[2],q[3]]]
            V.append(p)
    V=np.concatenate(V)*s;c=np.clip(V,-(s-r),s-r);d=V-c;L=np.linalg.norm(d,axis=1)[:,None];return np.where(L>0,c+d/np.maximum(L,1e-9)*np.minimum(L,r),V),np.array(F,np.int32)
BODY={b:rbox(s) for b,s in RIG.items()}
PARTS=[b for _,_,b,_,_ in J]
SRC=r"""
#include <math.h>
void ras(const float*v,const int*t,int m,int W,int H,float*z,int*id){for(int k=0;k<m;k++){const float*a=v+3*t[3*k],*b=v+3*t[3*k+1],*c=v+3*t[3*k+2];
float A=(b[0]-a[0])*(c[1]-a[1])-(b[1]-a[1])*(c[0]-a[0]);if(fabsf(A)<1e-9f)continue;
int x0=fmaxf(0,floorf(fminf(a[0],fminf(b[0],c[0])))),x1=fminf(W-1,ceilf(fmaxf(a[0],fmaxf(b[0],c[0])))),y0=fmaxf(0,floorf(fminf(a[1],fminf(b[1],c[1])))),y1=fminf(H-1,ceilf(fmaxf(a[1],fmaxf(b[1],c[1]))));
for(int y=y0;y<=y1;y++)for(int x=x0;x<=x1;x++){float w0=((b[0]-x)*(c[1]-y)-(b[1]-y)*(c[0]-x))/A,w1=((c[0]-x)*(a[1]-y)-(c[1]-y)*(a[0]-x))/A,w2=1-w0-w1;if(w0<-1e-5f||w1<-1e-5f||w2<-1e-5f)continue;
float d=w0*a[2]+w1*b[2]+w2*c[2];int i=y*W+x;if(d<z[i]){z[i]=d;id[i]=k;}}}}
"""
so=D+"ras.so"
if not os.path.exists(so): open(D+"ras.c","w").write(SRC);subprocess.check_call(["gcc","-O3","-march=native","-ffast-math","-shared","-fPIC",D+"ras.c","-o",so,"-lm"])
_l=ctypes.CDLL(so)
def raster(v,t,N): 
    z=np.full(N*N,1e9,np.float32);i=np.full(N*N,-1,np.int32);v=np.ascontiguousarray(v,np.float32);t=np.ascontiguousarray(t,np.int32);P=ctypes.c_void_p
    _l.ras(v.ctypes.data_as(P),t.ctypes.data_as(P),len(t),N,N,z.ctypes.data_as(P),i.ctypes.data_as(P));return z.reshape(N,N),i.reshape(N,N)
def cam(az,el):
    a,e=np.radians(az),np.radians(el);f=-np.array([np.sin(a)*np.cos(e),np.sin(e),-np.cos(a)*np.cos(e)]);r=np.cross(f,[0,1,0]);r/=np.linalg.norm(r);return np.array([r,np.cross(r,f),f])
def view(wear,W,az,el,N=360,span=6.4,ctr=None,parts=PARTS,cloth=None):
    """-> depth, owner (part index, or 100+piece, -1), the seen point in its limb's space, its normal, the tint"""
    R=cam(az,el);V=[];F=[];own=[];loc=[];b=0;tint=[];C=np.array(ctr if ctr is not None else W["UpperTorso"][:3,3]*.5+W["LowerTorso"][:3,3]*.5+np.array([0,-.35,0]))
    for n in parts:
        v,f=BODY[base(n)];V.append((np.c_[v,np.ones(len(v))]@W[n].T)[:,:3]);loc.append(v);F.append(f+b);own.append(np.full(len(f),PARTS.index(n)));tint.append(np.full((len(v),3),255.));b+=len(v)
    if wear is not None:
        for i,(q,v) in enumerate(zip(wear.L,wear.at(W))):
            if cloth is not None and not cloth(q): continue
            V.append(v);loc.append(q["v"]);F.append(q["t"]+b);own.append(np.full(len(q["t"]),100+i));tint.append(q["c"].astype(float));b+=len(v)
    V=np.concatenate(V);F=np.concatenate(F);own=np.concatenate(own);loc=np.concatenate(loc);tint=np.concatenate(tint);c=(V-C)@R.T;k=N/span;s=np.c_[c[:,0]*k+N/2,N/2-c[:,1]*k,c[:,2]]
    z,i=raster(s,F,N);m=i>=0;f=F[i[m]];a=s[f];yy,xx=np.nonzero(m);A=(a[:,1,0]-a[:,0,0])*(a[:,2,1]-a[:,0,1])-(a[:,1,1]-a[:,0,1])*(a[:,2,0]-a[:,0,0])
    w0=((a[:,1,0]-xx)*(a[:,2,1]-yy)-(a[:,1,1]-yy)*(a[:,2,0]-xx))/A;w1=((a[:,2,0]-xx)*(a[:,0,1]-yy)-(a[:,2,1]-yy)*(a[:,0,0]-xx))/A;w=np.stack([w0,w1,1-w0-w1],1)[:,:,None]
    vn=np.zeros_like(V);nn=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]])
    for q in range(3): np.add.at(vn,F[:,q],nn)
    nr=(vn[f]*w).sum(1);nr/=np.linalg.norm(nr,axis=1)[:,None]+1e-9;nr*=np.where((nr@R[2])>0,-1,1)[:,None]
    O=np.full((N,N),-1);O[m]=own[i[m]];P=np.zeros((N,N,3));P[m]=(loc[f]*w).sum(1);NN=np.zeros((N,N,3));NN[m]=nr;TT=np.zeros((N,N,3));TT[m]=(tint[f]*w).sum(1);return z,O,P,NN,TT
G=.06
def vox(n,p): return (PARTS.index(n)*10**6+(np.floor((p[:,0]+1.2)/G).astype(int)*10000+np.floor((p[:,1]+1.2)/G).astype(int)*100+np.floor((p[:,2]+1.2)/G).astype(int)))
SKIN=["UpperTorso","LowerTorso","LeftUpperArm","RightUpperArm","LeftLowerArm","RightLowerArm"]
def bare(wear):
    """what is bare by design : seen at rest from round and above, each limb looked at without its neighbours"""
    S=set()
    side=lambda n:n[:4] if n[:4]=="Left" else n[:5]
    for grp,ok in [([n],(lambda q:"Torso" in q["on"]) if "Torso" in n else (lambda q,n=n:q["on"].startswith(side(n)) and "Arm" in q["on"])) for n in SKIN]:
        for az in range(0,360,30):
            for el in(-12,15,50):
                _,O,P,_,_=view(wear,REST,az,el,300,5,parts=grp,cloth=ok)
                for n in grp:
                    m=O==PARTS.index(n)
                    if m.any():
                        p=P[m]
                        for d in np.array(np.meshgrid([-G,0,G],[-G,0,G],[-G,0,G])).reshape(3,-1).T: S.update(np.unique(vox(n,p+d)).tolist())
    return S
def skin(wear,B,W,az,el,N=300):
    """-> image of the skin that should not be seen, and its size in square studs"""
    z,O,P,Nn,T_=view(wear,W,az,el,N);bad=np.zeros((N,N),bool)
    for n in SKIN:
        m=O==PARTS.index(n)
        if m.any(): k=vox(n,P[m]);bad[m]=~np.isin(k,B)
    # a line of one pixel at an edge is no hole
    e=bad[1:-1,1:-1]&(bad[:-2,1:-1]&bad[2:,1:-1]|bad[1:-1,:-2]&bad[1:-1,2:]);r=np.zeros_like(bad);r[1:-1,1:-1]=e
    return r,r.sum()*(6.4/N)**2,(z,O,P,Nn,T_)
def shade(O,Nn,TT,wear,bad=None,skinc=(238,205,160)):
    N=len(O);im=np.full((N,N,3),(236,234,228),float);L=np.array([-.45,.75,-.5]);L/=np.linalg.norm(L);l=(.62+.38*np.clip(Nn@L*1.2+.25,0,1))[:,:,None]
    for i,q in enumerate(wear.L):
        m=O==100+i;im[m]=(np.array(q["rgb"])*TT[m]/255*l[m])
    m=(O>=0)&(O<100);im[m]=np.array(skinc)*l[m]
    if bad is not None: im[bad]=(255,0,200)
    e=np.zeros((N,N),bool);e[1:,:]|=(O[1:]//100!=O[:-1]//100);e[:,1:]|=(O[:,1:]//100!=O[:,:-1]//100);e[1:,:]|=(O[1:]<0)!=(O[:-1]<0);e[:,1:]|=(O[:,1:]<0)!=(O[:,:-1]<0);im[e&~(bad if bad is not None else False)]=(24,20,30)
    return im.clip(0,255).astype(np.uint8)
