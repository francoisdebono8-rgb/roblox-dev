"""Everything of the episode that Blender drew -> one Studio module (NDCM_Ep1Mesh): the bandit, what they hold, his tree, the forest and the village behind."""
import pickle,struct,base64,math,sys,numpy as np
from film import *
from setb import HOME
X=pickle.load(open('props.pkl','rb'));BD=pickle.load(open('bandit_film.pkl','rb'));D=pickle.load(open('wood.pkl','rb'))
P={}                                                                    # name -> (on, mat, V, C, N, T)
for (n,on,body_),(V,C,N,T) in BD.items():P['B_'+('b' if body_ else '')+n]=(on,'SmoothPlastic',V,C,N,T)
for n,(on,m,V,C,N,T) in X.items():P[n]=(on,'SmoothPlastic',V,C,N,T)
# what the lens sees, ever
cams=[]
for f in np.arange(0,LEN,.12):
    t,nm,c=when(f);e,R,fv=camera(*c(t));cams.append((e+[HOME[0],0,HOME[1]],R,math.tan(math.radians(fv)/2)*1.10))
use=[];S_={}
for a in D['put']:
    m,x,y,z,yaw,s,tag=a;s3=np.array(s if isinstance(s,tuple) else (s,)*3,float)
    if m not in S_:
        V=np.concatenate([p[2] for p in D['models'][m]]);lo,hi=V.min(0),V.max(0);S_[m]=((lo+hi)/2,np.linalg.norm(hi-lo)/2)
    c0,r=S_[m];w=math.radians(yaw);R0=np.array([[math.cos(w),0,math.sin(w)],[0,1,0],[-math.sin(w),0,math.cos(w)]]);c=np.array([x,y,z])+R0@(c0*s3);r=r*s3.max();ok=False
    for e,R,k in cams:
        q=(c-e)@R;d=-q[2]
        if d<-r:continue
        if abs(q[0])<k*.5625*max(d,0)+r*1.15 and abs(q[1])<k*max(d,0)+r*1.15:ok=True;break
    if ok:use.append(a)
ms=sorted({a[0] for a in use});print('kept',len(use),'of',len(D['put']),'| models',len(ms))
for m in ms:
    for neon in(False,True):
        L=[p for p in D['models'][m] if (p[1]=='Neon')==neon and not (m.startswith('Wood') and p[0]=='Ground')]
        if not L:continue
        V,C,N,T,n=[],[],[],[],0
        for _,_,v,c,nn,t in L:V.append(v);C.append(c);N.append(nn);T.append(t+n);n+=len(v)
        P[f'S_{m}'+('*' if neon else '')]=('-','Neon' if neon else 'SmoothPlastic',*map(np.concatenate,(V,C,N,T)))
blob=b'';idx=[]
for name,(on,mat,V,C,N,T) in P.items():
    for q in range(0,len(T),19000):
        t=T[q:q+19000];u,inv=np.unique(t,return_inverse=True);t=inv.reshape(-1,3);v=V[u];lo,hi=v.min(0),v.max(0);c=(lo+hi)/2;h=np.maximum((hi-lo)/2,1e-4);assert len(v)<65536
        b=np.round(((v-c)/h+1)/2*65535).clip(0,65535).astype('<u2').tobytes()+np.round(C[u]).clip(0,255).astype('u1').tobytes()+np.round(N[u]*127).clip(-127,127).astype('i1').tobytes()+t.astype('<u2').tobytes()
        idx.append((name,on,c,h,len(v),len(t),len(blob),mat));blob+=b
b64=base64.b64encode(blob).decode();CH=180000;ch=[b64[i:i+CH] for i in range(0,len(b64),CH)];print('pieces',len(idx),'tris',sum(i[5] for i in idx),'verts',sum(i[4] for i in idx),'MB',round(len(b64)/1e6,1),'chunks',len(ch))
src=open('../j17/NDCM_ClanMeshD.luau').read();i=src.index('M.Index={');j=src.index('M.Ref=')
rows=',\n'.join('\t{name="%s",on="%s",c=Vector3.new(%.5f,%.5f,%.5f),h=Vector3.new(%.5f,%.5f,%.5f),n=%d,m=%d,at=%d,mat="%s"}'%(n,o,*c,*h,a,b_,at,m) for n,o,c,h,a,b_,at,m in idx)
put=',\n'.join('\t{"%s",%.3f,%.3f,%.3f,%.2f,%.4f,%.4f,%.4f}'%(a[0],a[1],a[2],a[3],a[4],*(a[5] if isinstance(a[5],tuple) else (a[5],)*3)) for a in use)
src='-- GENERATED (pack_ep.py) from the Blender scene of episode 1: the bandit, the scrolls, the paper bomb, his tree, the forest and the village behind the gate.\n'+src[src.index('local AS='):i]+'M.Index={\n'+rows+'\n}\nM.Put={\n'+put+'\n}\n'+src[j:]
import re
src=re.sub(r'buffer\.create\(\d+\),0','buffer.create(%d),0'%len(blob),src);src=re.sub(r'for k=1,23 do','for k=1,%d do'%len(ch),src);src=src.replace('table.insert(M.log,tostring(p)) end\n\t\ttask.wait()','table.insert(M.log,s.name.." "..tostring(p)) end\n\t\tM.at=i if i%3==0 then task.wait() end')
assert 'for k=1,%d do'%len(ch) in src
st=lambda x:struct.pack('<I',len(x.encode()))+x.encode();chunk=lambda n,d:n+struct.pack('<III',0,len(d),0)+d
def refs(a):
    d=[a[0]]+[a[i]-a[i-1] for i in range(1,len(a))];z=[((x<<1)^(x>>31))&0xffffffff for x in d];b=[struct.pack('>I',x) for x in z];return b''.join(bytes(q[k] for q in b) for k in range(4))
S=[('NDCM_Ep1Mesh',src)]+[('D%02d'%(i+1),'return "%s"'%c) for i,c in enumerate(ch)];n=len(S);ids=list(range(n))
o=b'<roblox!\x89\xff\r\n\x1a\n'+struct.pack('<HiI',0,1,n)+b'\0'*8+chunk(b'INST',struct.pack('<I',0)+st('ModuleScript')+b'\0'+struct.pack('<I',n)+refs(ids))
o+=chunk(b'PROP',struct.pack('<I',0)+st('Name')+b'\x01'+b''.join(st(a) for a,_ in S))+chunk(b'PROP',struct.pack('<I',0)+st('Source')+b'\x01'+b''.join(st(b) for _,b in S))
o+=chunk(b'PRNT',b'\0'+struct.pack('<I',n)+refs(ids)+refs([-1]+[0]*(n-1)))+chunk(b'END\0',b'</roblox>')
out='/mnt/user-data/outputs/serie/percepteur/NDCM_EP1.rbxm';open(out,'wb').write(o);print(out,round(len(o)/1e6,1),'MB')
