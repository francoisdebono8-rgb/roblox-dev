"""Three corrections on the settled garments (g/*.pkl), run once after wear.py:
the jacket stops at its bands, the top of each sleeve is a dome, and its pinhole is closed."""
import pickle,numpy as np
def jacket(P):
    def trim(a,b):
        v=P[a]["v"];lim=P[b]["v"][:,2].min()+.05;bad=v[:,2]<lim;c=P[b]["v"].mean(0);v[bad,2]=lim+(v[bad,2]-lim)*.02
        for k in (0,1): v[bad,k]=c[k]+(v[bad,k]-c[k])*.965
    trim("body","hem");trim("slR","cuffR");trim("slL","cuffL")
def shoulder(p):
    v=p["v"];c=np.array([np.sign(v[:,0].mean())*1.52,0.]);d=v[:,:2]-c;r=np.hypot(*d.T);a=np.arctan2(d[:,1],d[:,0])
    m=(r<.40)&(v[:,2]>1.45);g=(r>.36)&(r<.44)&(v[:,2]>1.45);k=np.linalg.lstsq(np.stack([np.ones(g.sum()),np.cos(a[g]),np.sin(a[g])],1),v[g,2],rcond=None)[0]
    base=k[0]+(k[1]*np.cos(a)+k[2]*np.sin(a))*np.clip(r/.4,0,1);dome=base+.055*(1-np.clip(r/.4,0,1)**2);w=np.clip((.40-r)/.10,0,1);w=w*w*(3-2*w);v[m,2]=(v[:,2]*(1-w)+dome*w)[m]
    top=v[:,2]>1.5;q=top&(r<.16);n=np.clip((r-.045)/(.16-.045),0,1)*.16;v[q,:2]=c+d[q]*(n[q]/np.maximum(r[q],1e-6))[:,None];z=top&(np.hypot(*(v[:,:2]-c).T)<1e-4);v[z,2]=v[z,2].max()
for g in ("jacket","haori","gi","highcollar","turtle"):
    G=pickle.load(open(f"g/{g}.pkl","rb"));P={p["name"].split(".")[0]:p for p in G}
    if g=="jacket": jacket(P)
    for s in ("slL","slR"):
        if s in P: shoulder(P[s])
    pickle.dump(G,open(f"g/{g}.pkl","wb"))
