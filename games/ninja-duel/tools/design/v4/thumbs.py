from hero import *
def hanger():
    w=M_("hw",(196,142,88),.4,0,.0);n=26
    for i in (0,):
        R=[]
        for k in range(n+1):
            t=2*k/n-1;x=1.36*t;y=1.80-.26*abs(t)**1.6;r=.085*(1-.35*abs(t)**4);R.append([(x,y+r*1.3*math.sin(a),-.02+r*math.cos(a)) for a in [q/14*math.tau for q in range(14)]])
        PZ.tube("h",R,lambda v:v,w,True,14)
    m=M_("hk",(120,116,112),.3,.8,0,False);R=[];P=[(0,1.80),(0,2.32)]+[(.20-.20*math.cos(a),2.36+.20*math.sin(a)) for a in np.linspace(0,math.pi*1.25,14)]
    for i,(x,y) in enumerate(P):
        a=np.array(P[max(0,i-1)]);b=np.array(P[min(len(P)-1,i+1)]);d=(b-a)/np.linalg.norm(b-a);u=np.array([-d[1],d[0]]);R.append([(x+u[0]*.035*math.cos(q),y+u[1]*.035*math.cos(q),.035*math.sin(q)) for q in [k/10*math.tau for k in range(10)]])
    PZ.tube("hk",R,lambda v:v,m,True,10)
def th(n,ang,path,size,sm,hang,tint=None):
    wipe();M=mats(None,0,dict(Right=(0,0,11),Left=(0,0,-11),RightElbow=(0,0,-4),LeftElbow=(0,0,4)))
    for S,q in (("Right",-1),("Left",1)):
        T=Matrix.Translation(Vector((q*.24,-.07,0)))
        for k in (S,S+"Elbow",S+"Wrist"):
            if k in M: M[k]=T@M[k]
    dress(n,M,tint)
    if hang: hanger()
    a=math.radians(ang);d=14.5;c=(math.sin(a)*d,math.cos(a)*d,1.6)
    setup(size,sm,c,(0,0,.62 if hang else .55),88);shot(path)
if __name__=="__main__":
    from acts import CRIM
    os.makedirs("t",exist_ok=True);w=int(sys.argv[1])
    J=[(n,0,f"t/face_{n}.png",620,24,False,None) for n in ("tunic","highcollar","jacket","haori","gi","turtle")]
    J=[(n,16,f"t/face_{n}.png",620,24,False,None) for n in ("tunic","highcollar","jacket","haori","gi","turtle")]+[(n,a,f"t/hang_{n}_{i}.png",460,12,True,None) for n in ("tunic","highcollar","jacket","haori","gi","turtle") for i,a in enumerate((8,20,32,44,56,66))]
    J+=[("jacket",16,"t/face_jacketred.png",620,24,False,CRIM),("jacket",8,"t/hang_jacketred_0.png",460,12,True,CRIM)]
    for i,j in enumerate(J):
        if i%2==w and not os.path.exists(j[2]): th(*j)
