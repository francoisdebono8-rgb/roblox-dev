import numpy as np,pickle,glob,sys
z=np.load(sys.argv[1]);P={};AO={}
for k in '0123456789H':
    w=float(z['w'+k][0]);L=[]
    for v,t,face in((z['p'+k],z['q'+k],False),(z['v'+k],z['t'+k],True)):
        v=v.copy();v[:,0]-=w/2;t3=v[t];n=np.cross(t3[:,1]-t3[:,0],t3[:,2]-t3[:,0]);n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-9)
        V=t3.reshape(-1,3)*[-1,1,-1];V[:,2]+=.05 if not face else 0;c=np.where(np.abs(n[:,2:3])>.5,[[255,250,236]],[[206,186,150]]) if face else np.tile([[24,19,28]],(len(t),1));L.append((V,np.repeat(c,3,0).astype(float)))
    V=np.vstack([a for a,_ in L]);C=np.vstack([b for _,b in L]);P['P_N'+k,'-']=(V,C,np.arange(len(V)).reshape(-1,3));AO['P_N'+k]=np.ones(len(V));print(k,len(V)//3,'faces, largeur %.2f'%w,'haut %.2f'%V[:,1].max())
pickle.dump(P,open('model_num.pkl','wb'));np.savez_compressed('num_baked.npz',**AO)
