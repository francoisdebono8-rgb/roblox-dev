"""what Blender drew for fight 1 -> one Studio module (NDCM_Ep1bMesh): the rival's scarf and belt, his blade, the kunai, smoke, fire, the evening sky"""
import pickle,struct,base64,math,re,numpy as np,bpy
from mathutils import Vector,noise as NZ
import bmesh
P=pickle.load(open('clans.pkl','rb'));X=pickle.load(open('props.pkl','rb'));O={}
def nrm(V,T):
    N=np.zeros_like(V);a,b,c=V[T[:,0]],V[T[:,1]],V[T[:,2]];n=np.cross(b-a,c-a)
    for k in range(3):np.add.at(N,T[:,k],n)
    return N/np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-9)
def add(name,on,mat,V,C,T,N=None):V=np.asarray(V,float);T=np.asarray(T);C=np.broadcast_to(np.asarray(C,float),(len(V),3));O[name]=(on,mat,V,C,nrm(V,T) if N is None else np.asarray(N,float),T)
for a,b in(('D_Cowl','F_Cowl'),('D_Tail','F_Tail')):
    V,C,T=P[a,'UpperTorso'];C=np.asarray(C,float);add(b,'UpperTorso','SmoothPlastic',V,np.clip(np.array((178,34,32))*(C.mean(1,keepdims=True)/C.mean())**1.1,0,255),T)
V,C,T=P['D_Shock','Head'];add('F_Shock','Head','SmoothPlastic',V,C,T)
a=np.linspace(0,2*np.pi,57);e=lambda s,p:np.sign(s)*np.abs(s)**p;R_=np.stack([e(np.cos(a),.5),e(np.sin(a),.5)],1);V=[];T=[];pr=[(1.10,.63,.36),(1.21,.735,.32),(1.23,.755,.19),(1.21,.735,.06),(1.10,.63,.02)]
for rx,rz,y in pr:V+=[(rx*q[0],y,rz*q[1]) for q in R_]
n=len(a)
for i in range(len(pr)-1):
    for j in range(n-1):p,q,r,s=i*n+j,i*n+j+1,(i+1)*n+j+1,(i+1)*n+j;T+=[(p,q,r),(p,r,s)]
add('F_Belt','LowerTorso','SmoothPlastic',V,(150,30,28),T)
u_,v_=np.meshgrid(np.linspace(0,2*np.pi,41),np.linspace(.0,np.pi/2*.92,12));V=np.stack([.70*np.cos(u_)*np.cos(v_),.60+.47*np.sin(v_),.03+.70*np.sin(u_)*np.cos(v_)],-1).reshape(-1,3);T=[]
for i in range(11):
    for j in range(40):q=i*41+j;T+=[(q,q+1,q+42),(q,q+42,q+41)]
add('F_Cap','Head','SmoothPlastic',V,(85,85,87),T,(V-np.array([0,.55,.03])))
_,_,V,C,N,T=X['X_Kunai'];add('X_Kunai','-','SmoothPlastic',V,C,T,N)
# the blade: +Y from the guard, the edge toward +X
m=16;y=np.linspace(0,4.4,m);b=.012*y**2;V=[];T=[];C=[]
def quad4(o,col):
    for i in range(m-1):
        for j in range(4):A,B_,C_,D=o+4*i+j,o+4*i+(j+1)%4,o+4*i+4+(j+1)%4,o+4*i+4+j;T.extend([(A,B_,C_),(A,C_,D)])
for i in range(m):w=.15 if i<m-2 else (.11 if i==m-2 else .01);V+=[(b[i]-w,y[i],0),(b[i],y[i],-.045),(b[i]+w,y[i],0),(b[i],y[i],.045)];C+=[(150,156,168),(196,202,212),(250,252,255),(196,202,212)]
quad4(0,None)
def bx(lo,hi,c):
    o=len(V)
    for x in(lo[0],hi[0]):
        for y_ in(lo[1],hi[1]):
            for z in(lo[2],hi[2]):V.append((x,y_,z));C.append(c)
    for q in([0,1,3,2],[4,6,7,5],[0,4,5,1],[2,3,7,6],[0,2,6,4],[1,5,7,3]):T.extend([(o+q[0],o+q[1],o+q[2]),(o+q[0],o+q[2],o+q[3])])
bx((-.10,-1.05,-.085),(.10,0,.085),(30,26,34));bx((-.26,-.05,-.22),(.26,.05,.22),(150,112,58));bx((-.11,-1.13,-.095),(.11,-1.03,.095),(150,112,58))
V=np.array(V);T=np.array(T);V2=V[T.ravel()];C2=np.array(C,float)[T.ravel()];T2=np.arange(len(V2)).reshape(-1,3);add('X_Blade','-','Metal',V2,C2,T2)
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
# the evening sky: a dome seen from inside, the sun's side at +x (film axes)
nu,nv=48,28;V=[];C=[];T=[]
st=[(-.25,(120,84,96)),(-.02,(255,176,96)),(.05,(255,150,84)),(.16,(236,112,92)),(.32,(172,82,116)),(.55,(96,70,132)),(1,(44,48,104))]
for i in range(nv+1):
    el=-.25+(math.pi/2+.25)*i/nv
    for j in range(nu+1):
        a_=2*math.pi*j/nu;d=np.array([math.cos(el)*math.cos(a_),math.sin(el),math.cos(el)*math.sin(a_)]);V.append(d);c=ramp(np.array([max(-.25,d[1])]),st)[0];g=max(0,d@np.array([.94,.30,-.12]))**14;C.append(np.clip(c*(1-.16*(1-max(0,d[0])))*(1-g)+np.array([255,226,168])*g,0,255))
for i in range(nv):
    for j in range(nu):p,q,r,s=i*(nu+1)+j,i*(nu+1)+j+1,(i+1)*(nu+1)+j+1,(i+1)*(nu+1)+j;T+=[(p,q,r),(p,r,s)]
V=np.array(V);T=np.array(T);
if np.einsum('ij,ij->i',np.cross(V[T[:,1]]-V[T[:,0]],V[T[:,2]]-V[T[:,0]]),V[T[:,0]]).mean()>0:T=T[:,::-1]
add('X_Dome','-','Neon',V,np.array(C),T,-V)
def fix(V,T,N):                                                          # triangles turned the way their normals look
    f=np.einsum('ij,ij->i',np.cross(V[T[:,1]]-V[T[:,0]],V[T[:,2]]-V[T[:,0]]),N[T].sum(1))<0;T=T.copy();T[f]=T[f][:,::-1];return T
blob=b'';idx=[]
for name,(on,mat,V,C,N,T) in O.items():
    T=fix(V,T,N) if name!='F_Belt' else T;lo,hi=V.min(0),V.max(0);c=(lo+hi)/2;h=np.maximum((hi-lo)/2,1e-4)
    if name=='F_Belt':N=nrm(V,T);s=np.sign(np.einsum('ij,ij->i',N[:,[0,2]],V[:,[0,2]]).mean());N=N*s;T=T if s>0 else T[:,::-1]
    b=np.round(((V-c)/h+1)/2*65535).clip(0,65535).astype('<u2').tobytes()+np.round(C).clip(0,255).astype('u1').tobytes()+np.round(N*127).clip(-127,127).astype('i1').tobytes()+T.astype('<u2').tobytes();idx.append((name,on,c,h,len(V),len(T),len(blob),mat));blob+=b
b64=base64.b64encode(blob).decode();CH=180000;ch=[b64[i:i+CH] for i in range(0,len(b64),CH)];print('pieces',len(idx),'tris',sum(i[5] for i in idx),'MB',round(len(b64)/1e6,2),'chunks',len(ch))
src=open('../j17/NDCM_ClanMeshD.luau').read();i=src.index('M.Index={');j=src.index('M.Ref=');rows=',\n'.join('\t{name="%s",on="%s",c=Vector3.new(%.5f,%.5f,%.5f),h=Vector3.new(%.5f,%.5f,%.5f),n=%d,m=%d,at=%d,mat="%s"}'%(n,o,*c,*h,a_,b_,at,mt) for n,o,c,h,a_,b_,at,mt in idx)
src='-- GENERATED (pack_b.py) from Blender: fight 1, WATCH THE SMOKE.\n'+src[src.index('local AS='):i]+'M.Index={\n'+rows+'\n}\n'+src[j:];src=re.sub(r'buffer\.create\(\d+\),0','buffer.create(%d),0'%len(blob),src);src=re.sub(r'for k=1,23 do','for k=1,%d do'%len(ch),src)
def rbxm(mods,out):
    """mods: [(name, source)], the first one is the parent of the others"""
    st=lambda x:struct.pack('<I',len(x.encode()))+x.encode();chunk=lambda n,d:n+struct.pack('<III',0,len(d),0)+d
    def refs(a):d=[a[0]]+[a[i]-a[i-1] for i in range(1,len(a))];z=[((x<<1)^(x>>31))&0xffffffff for x in d];b=[struct.pack('>I',x) for x in z];return b''.join(bytes(q[k] for q in b) for k in range(4))
    n=len(mods);ids=list(range(n));o=b'<roblox!\x89\xff\r\n\x1a\n'+struct.pack('<HiI',0,1,n)+b'\0'*8+chunk(b'INST',struct.pack('<I',0)+st('ModuleScript')+b'\0'+struct.pack('<I',n)+refs(ids))
    o+=chunk(b'PROP',struct.pack('<I',0)+st('Name')+b'\x01'+b''.join(st(a) for a,_ in mods))+chunk(b'PROP',struct.pack('<I',0)+st('Source')+b'\x01'+b''.join(st(b) for _,b in mods))
    o+=chunk(b'PRNT',b'\0'+struct.pack('<I',n)+refs(ids)+refs([-1]+[0]*(n-1)))+chunk(b'END\0',b'</roblox>');open(out,'wb').write(o);print(out,round(len(o)/1e6,2),'MB')
if __name__=='__main__':rbxm([('NDCM_Ep1bMesh2',src)]+[('D%02d'%(i+1),'return "%s"'%c) for i,c in enumerate(ch)],'/mnt/user-data/outputs/serie/percepteur/NDCM_EP1B2.rbxm')
