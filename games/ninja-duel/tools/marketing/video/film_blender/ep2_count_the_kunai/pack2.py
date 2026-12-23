"""what Blender drew for fight 2 -> one Studio module (NDCM_Ep2Mesh)"""
import pickle,struct,base64,math,re,numpy as np,bpy
from mathutils import Vector,noise as NZ
import bmesh
P=pickle.load(open('clans.pkl','rb'));X=pickle.load(open('props.pkl','rb'));O={}
def nrm(V,T):
    N=np.zeros_like(V);a,b,c=V[T[:,0]],V[T[:,1]],V[T[:,2]];n=np.cross(b-a,c-a)
    for k in range(3):np.add.at(N,T[:,k],n)
    return N/np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-9)
def add(name,on,mat,V,C,T,N=None):V=np.asarray(V,float);T=np.asarray(T);C=np.broadcast_to(np.asarray(C,float),(len(V),3));O[name]=(on,mat,V,C,nrm(V,T) if N is None else np.asarray(N,float),T)
_,_,V,C,N,T=X['X_Kunai'];add('X_Kunai','-','SmoothPlastic',V,np.array(C)*.84,T,N)
# billows: smoke, fire, black smoke with fire in its folds
def billow(k,sub=4):
    bm=bmesh.new();bmesh.ops.create_icosphere(bm,subdivisions=sub,radius=1);o=Vector((k*7.3,k*3.1,k*1.7));V=[];H=[]
    for v in bm.verts:
        p=v.co.copy();h=0;a_=.34;f=1.35
        for _ in range(3):h+=a_*(1-abs(NZ.noise(p*f+o))*2.1);a_*=.5;f*=2.1
        H.append(h);V.append(tuple(p*(.72+h)))
    T=[[l.index for l in f.verts] for f in bm.faces];bm.free();V=np.array(V);H=np.array(H);return V,np.array(T),(H-H.min())/(H.max()-H.min())
ramp=lambda h,st:np.stack([np.interp(h,[s[0] for s in st],[s[1][i] for s in st]) for i in range(3)],1)
for k in range(4):
    V,T,h=billow(k);add(f'S{k}_Smoke','-','SmoothPlastic',V,ramp(h,[(0,(206,190,186)),(.5,(236,226,218)),(1,(252,248,242))]),T)
    add(f'S{k}_Fire','-','Neon',V,ramp(h,[(0,(255,226,120)),(.35,(255,150,34)),(.62,(226,66,10)),(.85,(128,22,6)),(1,(60,12,8))]),T)
    add(f'S{k}_Dark','-','SmoothPlastic',V,ramp(h,[(0,(214,84,22)),(.22,(122,48,26)),(.5,(66,50,48)),(1,(44,38,40))]),T)
from PIL import Image,ImageDraw,ImageFilter
def grid(nu,nv,close=False):return [(i*(nu+1)+j,i*(nu+1)+j+1,(i+1)*(nu+1)+j+1,(i+1)*(nu+1)+j) for i in range(nv) for j in range(nu)]
def tri(q):return [t for a,b,c,d in q for t in((a,b,c),(a,c,d))]
# ---- the blue hour: a dome seen from inside, the last light at +x; a moon as wide as a hand, a few stars
nu,nv=64,36;V=[];C=[];T=[]
st=[(-.25,(60,54,70)),(-.03,(168,122,96)),(.03,(160,110,88)),(.09,(142,98,92)),(.17,(112,86,104)),(.28,(84,76,108)),(.46,(63,67,94)),(.72,(52,57,80)),(1,(47,51,71))]
for i in range(nv+1):
    el=-.25+(math.pi/2+.25)*(i/nv)**1.25
    for j in range(nu+1):
        a_=2*math.pi*j/nu;d=np.array([math.cos(el)*math.cos(a_),math.sin(el),math.cos(el)*math.sin(a_)]);V.append(d);side=.5+.5*d[0]/max(.2,math.cos(el));y_=max(-.25,d[1]);c=ramp(np.array([y_*(1.35-.35*side) if y_>0 else y_]),st)[0];C.append(np.clip(c*(.90+.10*side),0,255))
T=tri(grid(nu,nv));V=np.array(V);T=np.array(T)
if np.einsum('ij,ij->i',np.cross(V[T[:,1]]-V[T[:,0]],V[T[:,2]]-V[T[:,0]]),V[T[:,0]]).mean()>0:T=T[:,::-1]
add('X_Dome','-','Neon',V,np.array(C),T,-V)
n_=64;V=[(0,0,0)];C=[(255,250,232)]
for q,(r,c) in enumerate(((.55,(255,249,228)),(.97,(255,242,208)),(1.,(250,228,186)))):
    for j in range(n_):a_=2*math.pi*j/n_;f=1-.05*(NZ.noise(Vector((r*3*math.cos(a_),r*3*math.sin(a_),2)))>.12);V.append((r*math.cos(a_),r*math.sin(a_),0));C.append(tuple(x*f for x in c))
T=[(0,1+j,1+(j+1)%n_) for j in range(n_)]
for q in range(2):
    for j in range(n_):A_,B_,C_,D_=1+q*n_+j,1+q*n_+(j+1)%n_,1+(q+1)*n_+(j+1)%n_,1+(q+1)*n_+j;T+=[(A_,C_,B_),(A_,D_,C_)]
add('X_Moon','-','Neon',V,C,T,np.tile((0,0,1.),(len(V),1)))
rs=np.random.RandomState(4);V=[];T=[];N=[]
for _ in range(150):
    a_=rs.uniform(0,6.28);el=math.asin(rs.uniform(.28,.98));d=np.array([math.cos(el)*math.cos(a_),math.sin(el),math.cos(el)*math.sin(a_)]);r=rs.choice([.0011,.0016,.0025],p=[.6,.3,.1]);x=np.cross(d,[0,1,.01]);x/=np.linalg.norm(x);y=np.cross(x,d);o=len(V)
    for a,b in((r,0),(0,r),(-r,0),(0,-r)):V.append(d*.97+x*a+y*b);N.append(-d)
    T+=[(o,o+1,o+2),(o,o+2,o+3)]
add('X_Stars','-','Neon',V,(255,250,236),T,N)
# ================================================================= the sand: smooth shapes, combed by fine lines
LTS,MDS,DKS=np.array((160,141,106.)),np.array((147,126,91.)),np.array((121,98,67.))
sst=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((np.asarray(x,float)-a)/(b-a),0,1))
def combed(s,light=1.,w=.42):                                             # colour of a combed surface: s counts the lines
    g=np.sin(2*np.pi*np.asarray(s,float));k=sst(-w-.35,-.05,g);l=np.clip(light,0,1);top=MDS+(LTS-MDS)*np.asarray(l)[...,None] if np.ndim(l) else MDS+(LTS-MDS)*l;return DKS+(top-DKS)*k[...,None],g
from skimage.measure import marching_cubes
def hand(name,curl,thumb,spread,res=.085):
    """a hand: +Y along the fingers, the palm looks to +Z; bones with flesh between them"""
    bones=[];                                                             # (a, b, ra, rb, length already done)
    bones+=[((0,-.75,0),(0,.35,0),.86,.92,0,.62),((-.52,.45,0),(-.62,1.62,.02),.52,.44,.9,.62),((0,.45,-.02),(0,1.72,-.02),.56,.46,.9,.62),((.52,.45,0),(.62,1.62,.02),.52,.44,.9,.62)]
    for x,L,r,a0 in((-.96,1.62,.30,-1),(-.33,2.02,.335,-.3),(.33,2.08,.335,.3),(.95,1.84,.32,1)):
        p=np.array([x*.92,1.72-.10*abs(x),.02]);an=0;s=2.2;fan=a0*spread
        for q,(c,f) in enumerate(zip(curl,(.42,.33,.25))):
            an+=math.radians(c);d=np.array([math.sin(math.radians(fan))*math.cos(an),math.cos(an)*math.cos(math.radians(fan)),math.sin(an)]);e=p+d*L*f;bones.append((tuple(p),tuple(e),r*(1-.10*q),r*(1-.10*(q+1)-.10*(q==2)),s,1.));s+=L*f;p=e
    p=np.array([.70,.20,.10]);s=1.2
    for d,L,r in thumb:d=np.array(d,float);d/=np.linalg.norm(d);e=p+d*L;bones.append((tuple(p),tuple(e),r,r*.88,s,1.));s+=L;p=e
    lo,hi=np.array([-2.4,-1.35,-1.4]),np.array([2.9,4.7,2.9]);g=[np.arange(lo[i],hi[i],res) for i in range(3)];G=np.stack(np.meshgrid(*g,indexing='ij'),-1);D=np.full(G.shape[:3],9.);S=np.zeros(G.shape[:3]);W=np.zeros(G.shape[:3])
    for a,b,ra,rb,s0,flat in bones:
        a,b=np.array(a),np.array(b);ab=b-a;L=np.linalg.norm(ab);u=np.clip(((G-a)@ab)/L**2,0,1);q=G-a-u[...,None]*ab;q=q*np.array([1,1,1/flat]) if flat<1 else q;dd=np.linalg.norm(q,axis=-1)-(ra+(rb-ra)*u);dd=dd*(flat if flat<1 else 1)**.5;k=.20;h=np.clip(.5+.5*(D-dd)/k,0,1);D=D*(1-h)+dd*h-k*h*(1-h);w=np.exp(-np.clip(dd+.1,-.4,3)*5);S+=w*(s0+u*L);W+=w
    S/=W;D=np.maximum(D,-(G[...,1]+1.15));V,T,_,_=marching_cubes(D,0,spacing=(res,)*3);V=V+lo;from scipy.ndimage import map_coordinates as MC
    
    nb=[[] for _ in range(len(V))]
    import scipy.sparse as sp
    E_=np.r_[T[:,[0,1]],T[:,[1,2]],T[:,[2,0]]];A_=sp.coo_matrix((np.ones(len(E_)),(E_[:,0],E_[:,1])),(len(V),)*2).tocsr();A_=((A_+A_.T)>0).astype(float);dg=np.asarray(A_.sum(1)).ravel()[:,None]
    for lam in(.6,-.62)*7:V=V+lam*((A_@V)/dg-V)
    ix=((V-lo)/res).T;s=MC(S,ix,order=1);N=nrm(V,T);cen=np.sign(np.einsum('ij,ij->i',N,np.stack([MC(np.gradient(D,axis=i),ix,order=1) for i in range(3)],1)).mean());N*=cen;T=T if cen>0 else T[:,::-1]
    C,gv=combed(s/.34+.10*np.sin(V[:,0]*2.3),.35+.65*np.clip(.5+.5*N[:,1]+.3*N[:,2],0,1));V=V+N*(.012*gv)[:,None];add(name,'-','SmoothPlastic',V,C,T,N);print(name,len(V),len(T),V.min(0).round(2),V.max(0).round(2))
hand('X_HandO',(10,16,22),[((.86,.58,.14),.80,.36),((.55,.82,.26),.74,.32),((.24,.95,.32),.56,.28)],9)
hand('X_HandF',(62,98,84),[((.62,.70,.45),.62,.34),((-.25,.62,.80),.60,.30),((-.92,.10,.35),.50,.26)],2)
for k in range(2):                                                        # one ring of an arm
    nu,nv=48,14;V=[];S=[]
    for i in range(nv+1):
        y=-.5+i/nv
        for j in range(nu+1):a=2*math.pi*j/nu;r=(1-.10*(abs(2*y))**2.6)*(1+.035*math.sin(3*a+k*2.1)+.02*math.sin(7*a+k));V.append((r*math.cos(a),y,r*math.sin(a)));S.append(y*2.0+.25+.16*math.sin(2*a+k*1.7)+.06*math.sin(5*a+k))
    V=np.array(V);T=tri(grid(nu,nv));N=np.stack([V[:,0],-.25*V[:,1]*0,V[:,2]],1);C,g_=combed(np.array(S),.35+.65*np.clip(.5+.5*V[:,2],0,1)*0+.6);V[:,[0,2]]*=(1+.016*g_)[:,None];o=len(V);Vl=list(map(tuple,V));Cl=list(map(tuple,C));Nl=list(map(tuple,N))
    for sg in(-1,1):
        c=len(Vl);Vl.append((0,.5*sg,0));Cl.append(tuple(MDS));Nl.append((0,sg,0));row=0 if sg<0 else nv
        for j in range(nu+1):Vl.append(tuple(V[row*(nu+1)+j]));Cl.append(tuple(MDS));Nl.append((0,sg,0))
        T+=[(c,c+1+j,c+2+j) for j in range(nu)]
    add('X_Seg%d'%k,'-','SmoothPlastic',Vl,Cl,T,Nl)
# the wall: a shell bent away from the lens at its sides, small hooks along its crest; its face looks to -Z
nu,nv=110,96;U,W=np.meshgrid(np.linspace(-1,1,nu+1),np.linspace(0,1,nv+1));H=3.5*(1-.16*np.abs(U)**2.4)+.10*np.sin(U*9)+.06*np.sin(U*23+1);R=6.;a=U*.64;y=-.35+(H+.35)*W;x=R*np.sin(a);z=R*(1-np.cos(a));r=np.hypot(x*.9-.2,(y-1.5)*1.15);edge=sst(1.,.93,np.abs(U))*sst(1.,.955,W);C,g_=combed(r/.46+.10*np.sin(x*2.1),.30+.70*W);dd=.44*edge**.5+.040*g_*edge
n3=np.stack([-np.sin(a),0*a,-np.cos(a)],2);P3=np.stack([x,y,z],2);V=(P3+n3*dd[...,None]).reshape(-1,3);C=C.reshape(-1,3)*(1-.0*edge.reshape(-1,1));T=np.array(tri(grid(nu,nv)));Vb=(P3-n3*(.24*edge**.5)[...,None]).reshape(-1,3);o=len(V);N1=nrm(V,T);s=np.sign(np.einsum('ij,ij->i',N1,n3.reshape(-1,3)).mean());N1*=s;V=np.r_[V,Vb];C=np.r_[C,np.tile(MDS*.9,(o,1))];N=np.r_[N1,-n3.reshape(-1,3)];T=np.r_[T,T+o];V=list(map(tuple,V));C=list(map(tuple,C));N=list(map(tuple,N));T=[tuple(t) for t in T]
rk=np.random.RandomState(7)
def hook(b,L,w,side):
    o=len(V);q=np.linspace(0,1,9);an=.15+1.9*q;P_=np.stack([side*L*.5*q,L*(np.sin(an)-np.sin(an[0]))*.62+.25*L*q*(1-q),-L*(.10*q+.62*(np.cos(an[0])-np.cos(an))*.55)],1)+b
    for i in range(9):
        rr=w*(1-q[i]**1.5)+.008
        for j in range(8):aa=2*math.pi*j/8;V.append((P_[i,0]+rr*math.cos(aa),P_[i,1]+rr*.35*math.sin(aa)*0,P_[i,2]+rr*math.sin(aa)));N.append((math.cos(aa),.25,math.sin(aa)));C.append(tuple(MDS+(LTS-MDS)*min(1,q[i]*1.6)))
    for i in range(8):
        for j in range(8):A_,B_,C_,D_=o+8*i+j,o+8*i+(j+1)%8,o+8*i+8+(j+1)%8,o+8*i+8+j;T.extend([(A_,B_,C_),(A_,C_,D_)])
for k in range(0):uu=-.93+1.86*(k+.5)/20+.02*rk.randn();hh=3.5*(1-.16*abs(uu)**2.4)+.10*math.sin(uu*9);aa=uu*.64;hook(np.array([R*math.sin(aa),hh-.16,R*(1-math.cos(aa))-.10]),.42+.34*rk.rand(),.17,.35*rk.randn())
add('X_Wall','-','SmoothPlastic',V,C,T,N)
# a plate: a small dome toward +Z, a torn rim
nr,na=26,72;V=[];S=[];L_=[]
for f in(1,-1):
    for i in range(nr+1):
        q=i/nr
        for j in range(na+1):a=2*math.pi*j/na;rim=1+.07*math.sin(5*a+.6)+.05*math.sin(11*a+2)+.03*math.sin(17*a);rr=q*rim;V.append((rr*math.cos(a),rr*math.sin(a),(.20*(1-q*q)+.11*(1-q**6)**.5 if f>0 else .20*(1-q*q)-.09*(1-q**6)**.5)));S.append(rr*4.6+.25+.05*math.sin(4*a));L_.append(1-.6*q)
G_=tri(grid(na,nr));T=G_+[tuple(x+(nr+1)*(na+1) for x in t[::-1]) for t in G_];V=np.array(V);C,g_=combed(np.array(S),np.array(L_));q_=np.hypot(V[:,0],V[:,1]);h_=(nr+1)*(na+1);V[:h_,2]+=.020*g_[:h_]*(q_[:h_]<.93);N=nrm(V,np.array(T));N[:h_]*=np.sign(N[:h_,2].mean());N[h_:]*=-np.sign(N[h_:,2].mean());add('X_Plate','-','SmoothPlastic',V,C,T,N)
# a spike, a star, a lump, slabs of the street, the post
nu,nv=28,30;V=[];S=[]
for i in range(nv+1):
    q=i/nv
    for j in range(nu+1):a=2*math.pi*j/nu;r=.5*(1-q)**.72*(1+.05*math.sin(3*a+q*5));V.append((r*math.cos(a)+.16*q*q,q,r*math.sin(a)));S.append(q*5+a/(2*math.pi)*1)
T=tri(grid(nu,nv));V=np.array(V);C,g_=combed(np.array(S),np.repeat(np.linspace(.1,1,nv+1),nu+1));N=np.stack([V[:,0]-.16*V[:,1]**2,.35+0*V[:,1],V[:,2]],1);N/=np.linalg.norm(N,axis=1,keepdims=True);add('X_Spike','-','SmoothPlastic',V,C,T,N)
V=[];C=[];T=[];N=[]
def star2(q):a=q%(math.pi/2)-math.pi/4;return .30+.66*(abs(a)/(math.pi/4))**2.3
for f in(1,-1):
    o=len(V)
    for i in range(9):
        for j in range(97):a=2*math.pi*j/96;k=.16/ star2(a)+(1-.16/star2(a))*i/8;r=star2(a)*k;V.append((r*math.cos(a),r*math.sin(a),f*.10*(1-(i/8)**1.5)+f*.004));c=combed(np.array([r*4.2]),1-.5*i/8)[0][0];C.append(tuple(c*(1 if i>0 else .7)));N.append((.35*math.cos(a)*i/8,.35*math.sin(a)*i/8,f))
    T+=[tuple(x+o for x in t) for t in tri(grid(96,8))]
add('X_Star','-','SmoothPlastic',V,C,T,N)
for k in range(3):
    V,T,h=billow(k+13,2);C,_=combed(h*3.0,h);add('X_Chunk%d'%k,'-','SmoothPlastic',V*np.array([1,.8,.9]),C,T)
for k in range(3):                                                        # +Y outward and up, its face looks to +Z
    rk=np.random.RandomState(20+k);m_=7;a=np.sort(rk.uniform(0,.5,m_)+np.arange(m_)*2*math.pi/m_);p=np.stack([np.cos(a)*(.62+.2*rk.rand(m_)),np.sin(a)*(.92+.2*rk.rand(m_))],1);V=[];C=[];T=[];N=[]
    def face(pts,c):
        o=len(V);n=np.cross(np.array(pts[1])-pts[0],np.array(pts[2])-pts[0]);n=n/np.linalg.norm(n);ct=np.mean(pts,0);n=n if n@ct>0 else -n
        for q in pts:V.append(tuple(q));C.append(c);N.append(tuple(n))
        T.extend([(o,o+i,o+i+1) for i in range(1,len(pts)-1)])
    f1=[(x*.93,y*.93,.24) for x,y in p];f2=[(x,y,.14) for x,y in p];f3=[(x*.94,y*.94,-.24) for x,y in p];face(f1,(226,206,170));face(f3[::-1],(120,100,92))
    for i in range(m_):j=(i+1)%m_;face([f1[i],f2[i],f2[j],f1[j]],(204,182,150));face([f2[i],f3[i],f3[j],f2[j]],(150,126,112))
    add('X_Slab%d'%k,'-','SmoothPlastic',V,C,T,N)
nu,nv=40,60;V=[];C=[];H_=8.4
for i in range(nv+1):
    y=H_*i/nv
    for j in range(nu+1):
        a=2*math.pi*j/nu;g=abs(NZ.noise(Vector((math.cos(a)*3.4,y*.35,math.sin(a)*3.4))));r=.50*(1-.05*max(0,.3-g)/.3);w_=3.0<y<5.2;c=np.array((112,78,50.))+np.array((52,40,28.))*min(1,g/.4)
        if w_:q=math.sin((y-3.0)*2*math.pi/.22+a*.0);r=.60+.05*q;c=np.array((190,158,104.))*(.72+.28*(.5+.5*q))
        if y>H_-.12:r*=.92
        V.append((r*math.cos(a),y,r*math.sin(a)));C.append(tuple(c))
T=tri(grid(nu,nv));N=[(x,0,z) for x,_,z in V];o=len(V);V.append((0,H_,0));C.append((214,176,124));N.append((0,1,0))
for j in range(nu+1):x,_,z=V[nv*(nu+1)+j];V.append((x,H_,z));C.append((206,166,114));N.append((0,1,0))
T+=[(o,o+1+j,o+2+j) for j in range(nu)];add('X_Post','-','SmoothPlastic',V,np.array(C)*.74,T,N)
# ---- the metal plates: the surface of the cloth, a little in front of it; the sign is engraved
def sign(kind,W_=1240,H_=430):
    im=Image.new('L',(W_,H_),0);d=ImageDraw.Draw(im);cx=W_/2;w=30
    if kind=='door':                                                      # « La Porte »: two leaning pillars, a wave for a beam, a lantern
        d.line([(cx-150,352),(cx-108,120)],fill=255,width=w);d.line([(cx+150,352),(cx+108,120)],fill=255,width=w)
        pts=[(cx-205+410*i/60,104-26*math.sin(math.pi*2*i/60)-18*math.sin(math.pi*i/60)) for i in range(61)];d.line(pts,fill=255,width=w+4,joint='curve')
        d.line([(cx,112),(cx,190)],fill=255,width=16);d.ellipse((cx-44,186,cx+44,284),outline=255,width=20);d.ellipse((cx-14,220,cx+14,250),fill=255)
    elif kind=='dune':                                                    # the rival's village: two dunes and the wind over them (ours)
        P_=lambda y0,h,w_,x0:[(cx-w_+2*w_*i/50,y0-h*math.exp(-((i/50-.5-x0)/.20)**2)) for i in range(51)]
        d.line(P_(330,120,215,-.10),fill=255,width=w,joint='curve');d.line(P_(262,132,150,.16),fill=255,width=w-6,joint='curve');d.arc((cx-60,58,cx+60,178),150,390,fill=255,width=22)
    else:
        d.line([(cx-190,350),(cx-60,92),(cx-20,170)],fill=255,width=w,joint='curve');d.line([(cx+190,350),(cx+60,92),(cx+20,170)],fill=255,width=w,joint='curve')
        for k in(-1,0,1):d.line([(cx+k*44,(196 if k else 150)),(cx+k*50,352)],fill=255,width=18)
    return im
def plate(name,src,kind,y0,y1,X0,lift):
    B_=np.array(P[src,'Head'][0]);nu,nv=96,32;im=sign(kind).resize((nu+1,nv+1),Image.LANCZOS);S=np.asarray(im).astype(float)/255
    xs=np.linspace(-X0,X0,nu+1);zs=[];
    for x in xs:s=(abs(B_[:,0]-x)<.05)&(B_[:,1]>y0-.03)&(B_[:,1]<y1+.03)&(B_[:,2]<-.35);zs.append(B_[s][:,2].min() if s.any() else np.nan)
    zs=np.array(zs);ok=~np.isnan(zs);c=np.polyfit(xs[ok]**2,zs[ok],2);zf=lambda x:np.polyval(c,x*x)-lift;V=[];C=[];rad=.11
    for i in range(nv+1):
        y=y1-(y1-y0)*i/nv
        for j,x in enumerate(xs):
            ex=max(0,abs(x)-(X0-rad));ey=max(0,abs(y-(y0+y1)/2)-((y1-y0)/2-rad));o=math.hypot(ex,ey);k=1 if o<=rad else rad/o
            xx=math.copysign(min(abs(x),X0-rad)+ex*k,x);yy=(y0+y1)/2+math.copysign(min(abs(y-(y0+y1)/2),(y1-y0)/2-rad)+ey*k,y-(y0+y1)/2);e=min(X0-abs(xx),(y1-y0)/2-abs(yy-(y0+y1)/2),rad-min(rad,o)+.0 if o>0 else 9);b=min(1,max(0,e)/.035)
            rv=min(math.hypot(abs(xx)-(X0-.10),yy-(y1-.085)),math.hypot(abs(xx)-(X0-.10),yy-(y0+.085)));V.append((xx,yy,zf(xx)+.03*(1-b)+.016*S[i,j]-(.022*max(0,1-(rv/.038)**2) if rv<.038 else 0)))
            g=196+26*math.sin(xx*3+yy*5)*.4-34*(yy<(y0+y1)/2)*(((y0+y1)/2-yy)/((y1-y0)/2))-50*(1-b);col=np.array([g*.96,g*.99,g*1.06]);col=col*(1-S[i,j])+np.array([38,42,54])*S[i,j]
            if rv<.05:col=col*(.62 if rv>.038 else 1.08)
            C.append(tuple(np.clip(col,0,255)))
    T=tri(grid(nu,nv));N=nrm(np.array(V),np.array(T));N=N if N[:,2].mean()<0 else -N;add(name,'Head','SmoothPlastic',V,C,T,N)
plate('A_Plate','A_Band','door',.30,.66,.60,.035);plate('D_Plate','D_Hood','dune',.34,.74,.58,.03)
# ---- chakra: a flame around a body, two shells that turn against each other, and small blue flames
def aura(name,seed,R1,H1,tongues,twist):
    nu,nv=120,40;V=[];C=[]
    for i in range(nv+1):
        v=i/nv
        for j in range(nu+1):
            a=2*math.pi*j/nu;t=.5+.5*math.sin(tongues*a+1.4*math.sin(2*a+seed));t2=.5+.5*math.sin((2*tongues+1)*a+seed*2.1);top=H1*(.50+.34*t+.16*t2);aa=a+twist*v
            r=R1*(.72+.46*math.sin(math.pi*min(1,v*1.15)**.75))*(1-.62*v**2.2)*(1+.12*(t-.5)*math.sin(math.pi*v)*2);V.append((r*math.cos(aa),top*v,r*math.sin(aa)));C.append(ramp(np.array([min(1,v*.86+.16*(1-t))]),[(0,(176,232,255)),(.16,(96,196,255)),(.45,(36,128,255)),(.78,(20,70,226)),(1,(16,34,160))])[0])
    T=tri(grid(nu,nv));N=[(-x,-.15,-z) if name=='X_AuraA' else (x,0.15,z) for x,_,z in V];add(name,'-','Neon',V,C,T,N)
aura('X_AuraA',.4,2.35,8.8,6,1.1);aura('X_AuraB',2.2,1.75,7.0,5,-1.3)
for k in range(2):
    V,T,h=billow(k+5,3);add(f'S{k}_Blue','-','Neon',V,ramp(h,[(0,(236,250,255)),(.35,(120,206,255)),(.65,(40,126,250)),(1,(18,52,190))]),T)
for k in range(2):
    V,T,h=billow(k+9,2);add(f'X_Peb{k}','-','SmoothPlastic',V*np.array([1,.72,.86]),ramp(h,[(0,(150,136,128)),(1,(206,190,172))]),T)
def fix(V,T,N):                                                          # triangles turned the way their normals look
    f=np.einsum('ij,ij->i',np.cross(V[T[:,1]]-V[T[:,0]],V[T[:,2]]-V[T[:,0]]),N[T].sum(1))<0;T=T.copy();T[f]=T[f][:,::-1];return T
blob=b'';idx=[]
for name,(on,mat,V,C,N,T) in O.items():
    T=fix(V,T,N);lo,hi=V.min(0),V.max(0);c=(lo+hi)/2;h=np.maximum((hi-lo)/2,1e-4)
    if name=='F_Belt':N=nrm(V,T);s=np.sign(np.einsum('ij,ij->i',N[:,[0,2]],V[:,[0,2]]).mean());N=N*s;T=T if s>0 else T[:,::-1]
    b=np.round(((V-c)/h+1)/2*65535).clip(0,65535).astype('<u2').tobytes()+np.round(C).clip(0,255).astype('u1').tobytes()+np.round(N*127).clip(-127,127).astype('i1').tobytes()+T.astype('<u2').tobytes();idx.append((name,on,c,h,len(V),len(T),len(blob),mat));blob+=b
b64=base64.b64encode(blob).decode();CH=180000;ch=[b64[i:i+CH] for i in range(0,len(b64),CH)];print('pieces',len(idx),'tris',sum(i[5] for i in idx),'MB',round(len(b64)/1e6,2),'chunks',len(ch))
src=open('/home/claude/cm/serie/j17/NDCM_ClanMeshD.luau').read();i=src.index('M.Index={');j=src.index('M.Ref=');rows=',\n'.join('\t{name="%s",on="%s",c=Vector3.new(%.5f,%.5f,%.5f),h=Vector3.new(%.5f,%.5f,%.5f),n=%d,m=%d,at=%d,mat="%s"}'%(n,o,*c,*h,a_,b_,at,mt) for n,o,c,h,a_,b_,at,mt in idx)
src='-- GENERATED (pack2.py) from Blender: fight 2, COUNT THE KUNAI.\n'+src[src.index('local AS='):i]+'M.Index={\n'+rows+'\n}\n'+src[j:];src=re.sub(r'buffer\.create\(\d+\),0','buffer.create(%d),0'%len(blob),src);src=re.sub(r'for k=1,23 do','for k=1,%d do'%len(ch),src)
def rbxm(mods,out):
    """mods: [(name, source)], the first one is the parent of the others"""
    st=lambda x:struct.pack('<I',len(x.encode()))+x.encode();chunk=lambda n,d:n+struct.pack('<III',0,len(d),0)+d
    def refs(a):d=[a[0]]+[a[i]-a[i-1] for i in range(1,len(a))];z=[((x<<1)^(x>>31))&0xffffffff for x in d];b=[struct.pack('>I',x) for x in z];return b''.join(bytes(q[k] for q in b) for k in range(4))
    n=len(mods);ids=list(range(n));o=b'<roblox!\x89\xff\r\n\x1a\n'+struct.pack('<HiI',0,1,n)+b'\0'*8+chunk(b'INST',struct.pack('<I',0)+st('ModuleScript')+b'\0'+struct.pack('<I',n)+refs(ids))
    o+=chunk(b'PROP',struct.pack('<I',0)+st('Name')+b'\x01'+b''.join(st(a) for a,_ in mods))+chunk(b'PROP',struct.pack('<I',0)+st('Source')+b'\x01'+b''.join(st(b) for _,b in mods))
    o+=chunk(b'PRNT',b'\0'+struct.pack('<I',n)+refs(ids)+refs([-1]+[0]*(n-1)))+chunk(b'END\0',b'</roblox>');open(out,'wb').write(o);print(out,round(len(o)/1e6,2),'MB')
if __name__=='__main__':rbxm([('NDCM_Ep2Mesh2',src)]+[('D%02d'%(i+1),'return "%s"'%c) for i,c in enumerate(ch)],'/mnt/user-data/outputs/serie/percepteur/NDCM_EP2M2.rbxm')
