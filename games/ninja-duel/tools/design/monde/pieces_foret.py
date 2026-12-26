from foret import *
def pieces():
    L=[]
    def P(n,f,*a,**k):p=Piece(n);f(p,*a,**k);moins_clair(p);L.append(p)
    for i in(1,2,3):P('Tronc%d'%i,tronc,i)
    P('Cime1',couronne,11,34,16,9);P('Cime2',couronne,23,30,18,8);P('Cime3',couronne,37,38,14,10)
    def arbre(p,seed,h,r):
        g=R(seed);x=g.uniform(-1.5,1.5);tuyau(p,'ecorce',[(0,-1,0),(.2,1.2,0),(x*.3,h*.3,.4),(x,h*.62,.2),(x*1.2,h*.85,0)],[2.9,1.9,1.35,1.0,.6],lambda q,n:tuple(v*(.72+.28*(math.sin(math.atan2(q.z,q.x)*6)*.5+.5)) for v in ((214,228,166) if q.y<2.4 else (255,236,214))),12)
        for i in range(5):a=i*1.256+seed;tuyau(p,'ecorce',[(1.2*math.cos(a),1.6,1.2*math.sin(a)),(2.9*math.cos(a),.5,2.9*math.sin(a)),(4.4*math.cos(a+.2),-.4,4.4*math.sin(a+.2))],[1.0,.6,.2],(230,220,180),6)
        for i in range(3):a=i*2.1+seed;tuyau(p,'ecorce',[(x*.8,h*.5,.2),(x+r*.35*math.cos(a),h*.66,r*.35*math.sin(a)),(x+r*.6*math.cos(a),h*.80,r*.6*math.sin(a))],[.75,.5,.25],(255,236,214),6)
        p.push(T(x,0,0));couronne(p,seed,r,h*.86,6,nf=150,sub=2,ep=.6);p.pop()
    P('Arbre1',arbre,3,34,12);P('Arbre2',arbre,8,41,13.5);P('Arbre3',arbre,14,28,10.5)
    for i in(1,2,3):P('Rocher%d'%i,rocher,i*5,1.0*(3.2,4.4,2.4)[i-1],(.75,.95,.6)[i-1])
    P('Fougere1',fougere,1,1.0);P('Fougere2',fougere,2,1.35,11);P('Herbes1',herbes,1);P('Herbes2',herbes,2,34,3.2,2.6);P('Buisson1',buisson,1,1.2);P('Buisson2',buisson,2,1.0,(250,238,240));P('Buisson3',buisson,3,.9,(226,92,64))
    P('Champis',champis,4,1.1);P('Couche',tronc_couche,2);P('Souche',souche,1);P('Lanterne',lanterne_pierre);P('Poteau',poteau_porte);P('Corde',corde,70,7,10);P('Sentier',sentier);P('Sol',sol);P('Bord1',pierre_bord,1);P('Bord2',pierre_bord,9);P('Camp',camp)
    def branche(p,L=60):
        g=R(5);P_=[(.5*math.sin(t*6),-1.75+.35*math.sin(t*4),-L/2+L*t) for t in np.linspace(0,1,15)]
        tuyau(p,'ecorce',P_,[2.2+1.4*abs(2*t-1)**2.5 for t in np.linspace(0,1,15)],lambda q,n:tuple(v*(.72+.28*(n.y*.5+.5)) for v in (255,232,208)),12)
        m=bmesh.new();K=22
        r=[[m.verts.new((s*(3.4+.7*noise.noise(Vector((i*.6,s,0))))*(1 if j else 0)+(0),.02+(0 if j else .28)+.12*noise.noise(Vector((i*.5,j,3))),-L/2+L*i/K)) for s,j in ((-1,1),(0,0),(1,1))] for i in range(K+1)]
        for A,B in zip(r,r[1:]):
            for k in(0,1):m.faces.new((A[k],B[k],B[k+1],A[k+1]))
        p.add('herbe',m,(226,244,176))
        m=bmesh.new()
        for i in range(50):
            z=g.uniform(-L/2,L/2);s=g.choice([-1,1]);o=Vector((s*g.uniform(2.6,3.4),.1,z));t=Vector((s*.5,-1,g.normal(0,.3))).normalized();b=Vector((0,0,1));k=g.uniform(.9,2.6);m.faces.new([m.verts.new(o),m.verts.new(o+t*k*.4+b*k*.22),m.verts.new(o+t*k),m.verts.new(o+t*k*.4-b*k*.22)])
        p.add('uni',m,(116,164,70))
    P('Branche',branche)
    return L
