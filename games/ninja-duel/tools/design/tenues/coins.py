# Les coins du buste (31/12, DESIGN) : le tissu qui rentre vers le cou laissait sortir la pointe de l'épaule du corps en
# blocs, un point de peau vu par le DEV sur VICTORY. Chaque triangle du tissu passe au-dessus du corps (LOW), les autres
# couches qui sont là suivent. Repasse sur Client/ClothData1..n ; à relancer après `alleger.py --poser`.
#   python3 coins.py          mesure seulement
#   python3 coins.py --poser  écrit
import sys,re,glob,os,base64,numpy as np
HERE=os.path.dirname(os.path.abspath(__file__));D=os.path.join(HERE,"../../../src/Client/")
HALF=np.array([1.0,.7,.5]);R=.07;LOW=.022          # Server/World.RIG.UpperTorso ; le bord doux d'un bloc
PIECE=re.compile(r'\{"(\w+)","UpperTorso","(Cloth|Under)",\{name="[^"]*",mat="\w+",both=true,o=\{([^}]*)\},h=\{([^}]*)\},n=(\d+),m=(\d+),\s*d="([^"]*)"\}\}')
def out(p):
    """la distance au corps, et par où en sortir"""
    q=np.abs(p)-(HALF-R);o=np.maximum(q,0);L=np.linalg.norm(o,axis=1);d=L+np.minimum(q.max(1),0)-R
    g=np.where((L>1e-6)[:,None],o/(L[:,None]+1e-9),np.eye(3)[q.argmax(1)]);return d,g*np.sign(p)
k=12;W=np.array([(i/k,j/k,1-i/k-j/k) for i in range(k+1) for j in range(k+1-i)])
def seen(v,t):
    """les points de chaque triangle, aux épaules (le cou reste ouvert, le bas est sous la ceinture)"""
    p=np.einsum("sk,tkc->tsc",W,v[t]);d,g=out(p.reshape(-1,3));q=p.reshape(-1,3);d=np.where((q[:,1]>.35)&(np.abs(q[:,0])>.68),d,9);return p,d.reshape(len(t),-1),g.reshape(len(t),-1,3)
LAYER={("Haori","Under"):-9,("Haori","Cloth"):.035}      # le maillot reste où il est : le haori le couvre aux épaules
def clear(v,t,low=LOW):
    v=v.copy()
    for _ in range(60):
        _,d,g=seen(v,t);need=np.clip(low-d,0,None);need[d<-.2]=0      # (un revers rentré loin sous le corps n'est pas à sortir)
        if need.max()<1e-3: break
        push=np.zeros_like(v);n=np.zeros(len(v))
        for a in range(3):
            w=need*W[:,a];i=w.argmax(1);r=np.arange(len(t));m=w[r,i]>0
            np.add.at(push,t[m,a],(g[r,i]*need[r,i][:,None])[m]);np.add.at(n,t[m,a],1)
        v+=push/np.maximum(n,1)[:,None]
    return v
def redo(m):
    o,h=(np.array(list(map(float,m[i].split(",")))) for i in(3,4));n,c=int(m[5]),int(m[6]);raw=base64.b64decode(m[7])
    v=(np.frombuffer(raw,"<u2",n*3).reshape(n,3)/65535*2-1)*h+o;t=np.frombuffer(raw,"<u2",c*3,n*9).reshape(c,3).astype(int)
    a=seen(v,t)[1];w=clear(v,t,LAYER.get((m[1],m[2]),LOW));b=seen(w,t)[1];bad=lambda d:int(((d<0)&(d>-.2)).any(1).sum())
    print("%-12s %-6s triangles sous la peau : %3d -> %d ; le plus grand pas %.3f"%(m[1],m[2],bad(a),bad(b),np.linalg.norm(w-v,axis=1).max()))
    lo,hi=w.min(0),w.max(0);o2=(lo+hi)/2;h2=np.maximum((hi-lo)/2,1e-3);q=np.clip(np.round(((w-o2)/h2+1)/2*65535),0,65535).astype("<u2")
    d=base64.b64encode(q.tobytes()+raw[n*6:]).decode();f=lambda x:"%.4f,%.4f,%.4f"%tuple(x)
    return m[0].replace("o={"+m[3]+"}","o={"+f(o2)+"}").replace("h={"+m[4]+"}","h={"+f(h2)+"}").replace(m[7],d)
if __name__=="__main__":
    for p in sorted(glob.glob(D+"ClothData*.luau")):
        s=open(p).read();r=PIECE.sub(redo,s)
        if "--poser" in sys.argv and r!=s: open(p,"w").write(r)
