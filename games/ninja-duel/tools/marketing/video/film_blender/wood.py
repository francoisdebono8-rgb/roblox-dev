"""The place of the film, in Blender: the game's own forest and gate (tools/blender/plan01_*.py), gathered as arrays.
wood.pkl = {'models':{name:[(piece, material, V, C, N, T)]}, 'put':[(model,x,y,z,yaw,scale,tag)]}"""
import sys,os,math,pickle,numpy as np
T_='/home/claude/roblox-dev/games/ninja-duel/tools/blender';sys.path.insert(0,T_);os.chdir(T_)
import plan01 as P,plan01_village as VI
A=VI.layout();n={}
for a in A:n[a[0]]=n.get(a[0],0)+1
keep=[a for a in A if (a[6]=='forest' or (abs(a[1])<150 and a[3]>-240)) and not (a[6]=='forest' and abs(a[1])>150)]
M={}
for name in sorted({a[0] for a in keep}):
    b=P.build(name);L=[]
    for pc in b.pieces.values():
        V=np.array([tuple(v) for v in pc.v],float);C=np.clip(np.array([c[:3] for c in pc.c],float),0,1)*255;T=np.array(pc.tris(),int)
        if not len(T):continue
        if pc.flat:
            a_,b_,c_=V[T[:,0]],V[T[:,1]],V[T[:,2]];f=np.cross(b_-a_,c_-a_);f/=np.maximum(np.linalg.norm(f,axis=1,keepdims=True),1e-9);I=T.ravel();V,C,N=V[I],C[I],np.repeat(f,3,0);T=np.arange(len(I)).reshape(-1,3)
        elif getattr(pc,'nrm',None):N=np.array([tuple(x) for x in pc.nrm],float)
        else:
            a_,b_,c_=V[T[:,0]],V[T[:,1]],V[T[:,2]];f=np.cross(b_-a_,c_-a_);N=np.zeros_like(V)
            for i in range(3):np.add.at(N,T[:,i],f)
            N/=np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-9)
        k=np.c_[np.round(V*200),np.round(C),np.round(N*60)].astype(np.int32);_,i,inv=np.unique(k,axis=0,return_index=True,return_inverse=True);T2=inv.ravel()[T];ok=(T2[:,0]!=T2[:,1])&(T2[:,1]!=T2[:,2])&(T2[:,0]!=T2[:,2]);T2=T2[ok];_,q=np.unique(np.sort(T2,1),axis=0,return_index=True);T2=T2[np.sort(q)] if not pc.flat else T2;L.append((pc.name,pc.mat,V[i],C[i],N[i],T2))
    M[name]=L
os.chdir('/home/claude/cm/serie/j22');pickle.dump(dict(models=M,put=keep),open('wood.pkl','wb'))
tot=0
for name,L in M.items():
    k=sum(1 for a in keep if a[0]==name);t=sum(len(p[5]) for p in L);v=sum(len(p[2]) for p in L);tot+=t*k;print(f'{name:14s} x{k:3d} tris {t:6d} verts {v:6d} pieces {len(L)}')
print('triangles on the set',tot,'unique verts',sum(len(p[2]) for L in M.values() for p in L),'unique tris',sum(len(p[5]) for L in M.values() for p in L))
