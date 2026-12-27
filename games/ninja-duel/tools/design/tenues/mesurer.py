# Les vêtements dans 82 animations du jeu, 8 instants, 4 côtés : la peau qui se voit alors qu'elle devrait être cachée, et les
# cuisses qui passent à travers la jupe. python3 mesurer.py avant|apres [UP]  -> /tmp/cz/mesure_<nom>.json
import sys;from banc import *;import banc
from multiprocessing import Pool
TOPS=("Tunic","HighCollar","TrackJacket","Haori","Gi","Turtleneck");NOM=sys.argv[1]
if len(sys.argv)>2: banc.UP=float(sys.argv[2])
P=json.load(open(D+"poses.json"));C=json.load(open(D+("cloth_std.json" if NOM=="avant" else "cloth_rig.json")))
def run(g):
    w=Wear([(p,STD if NOM=="avant" else REFM,(60,80,160)) for p in C if p["model"]==g]);B=np.array(sorted(bare(w)));R=[]
    sk=[i for i,q in enumerate(w.L) if q["on"]=="LowerTorso" and q["slot"]=="Cloth"]
    for c,F in P.items():
        for k,j in enumerate(F):
            W=pose(j);s=[float(skin(w,B,W,az,12,200)[1]) for az in(0,90,180,270)];V=w.at(W);n=b=0
            for i in sk:
                v=V[i];n+=len(v);h=np.zeros(len(v),bool)
                for L in("LeftUpperLeg","RightUpperLeg","LeftLowerLeg","RightLowerLeg"):
                    q=(np.c_[v,np.ones(len(v))]@np.linalg.inv(W[L]).T)[:,:3];h|=(np.abs(q)<np.array(RIG[base(L)])/2-.03).all(1)
                b+=h.sum()
            R.append((c,k,s,round(float(b)/max(n,1),4)))
    return g,R
if __name__=="__main__":
    with Pool(2) as p: O=dict(p.map(run,TOPS,1))
    json.dump(O,open(D+"mesure_"+NOM+(sys.argv[2] if len(sys.argv)>2 else "")+".json","w"));print(NOM,"%-12s %8s %8s %8s %8s"%("","moyenne","pire","% images","jupe"))
    for g,R in O.items():
        a=np.array([x[2] for x in R]);w=max(R,key=lambda x:max(x[2]));print("%-12s %8.3f %8.2f %7.0f%% %7.1f%%"%(g,a.mean(),a.max(),100*(a.max(1)>.05).mean(),100*np.mean([x[3] for x in R])),w[0],w[1],int(np.argmax(w[2]))*90)
