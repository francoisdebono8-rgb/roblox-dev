"""La foret d'entree (DESIGN 27/12) : troncs, racines, couronnes, rochers, sous-bois, sentier."""
from forme import *
E_=1.95                                            # HubMap.Scale : les geants gardent leurs collisions (Hub.GIANT)
def vert(lo,hi,h0,h1):
    def f(p,n):
        t=min(1,max(0,(p.y-h0)/(h1-h0)));q=.55*t+.45*(n.y*.5+.5);return lerp(lo,hi,q)
    return f
LO,HI=(88,124,108),(190,212,148)
LIANES=4                                           # (27/12, Francois, on seeing the first trial with five: « un peu moins de lianes »)
def moins_clair(p,ombre=.95,clair=.76):
    """(27/12, Francois: « tout ce qui est en mode jungle un peu moins clair ») the greens only, the light ones most: the shade does not go back to black"""
    for mat,m in p.bm.items():
        base=mat.split(':')[0]
        if base in('ecorce','terre_battue','roche_falaise') or base.startswith('bois'):continue
        L=m.loops.layers.color['c'];vert=base in('feuillage','feuillage_sombre','herbe')
        for f in m.faces:
            for l in f.loops:
                r,g,b,a=l[L]
                if vert or (g>r*1.04 and g>b*1.15):k=ombre+(clair-ombre)*min(1,max(r,g,b));l[L]=(r*k,g*k,b*k,a)
def tronc(p,seed,foot=10.7,neck=6.6,ledge=42.9,top=87.7):
    g=R(seed);ph=g.uniform(0,6,6)
    def sill(a,y):return math.sin(a*13+ph[0]+.9*math.sin(y*.09+a*2)+y*.02)
    def cote(a,y):return 1+.035*sill(a,y)+.025*math.sin(a*5+ph[1]-y*.05)+.012*math.sin(y*.5+a*3)
    def c(q,n):
        a=math.atan2(q.z,q.x);a=-a;k=.60+.40*(sill(a,q.y)*.5+.5)**.7;k*=.86+.14*min(1,q.y/18);m=max(0,1-q.y/9)*.55*(math.sin(a*2+ph[2])*.5+.5);b=lerp((255,236,214),(166,206,120),m);return tuple(k*x for x in b)
    ys=np.r_[np.linspace(0,9,7),np.linspace(12,ledge-3,11)];prof=[(foot*(1+.42*max(0,1-y/9)**2.2)*(1-.05*y/ledge),y) for y in ys]+[(foot*1.05,ledge-1.6),(foot*1.09,ledge-.5),(foot*1.0,ledge),(neck*1.12,ledge+.05),(neck*1.03,ledge+3)]+[(neck*(1-.10*t),ledge+3+(top-ledge-3)*t) for t in np.linspace(.15,1,7)]
    tour(p,'ecorce',prof,c,65,bosse=cote)
    for i in range(7):                              # the roots run out on the ground
        a=i/7*2*math.pi+g.uniform(-.25,.25)+ph[3];L=g.uniform(9,17);w=g.uniform(-.5,.5);P=[];rr=[]
        for t in np.linspace(0,1,9):
            d=foot*.62+(L+foot*.24)*t;b=a+w*t*t;P.append((d*math.cos(b),6.4*(1-t)**2.0+.2-1.2*t**3,d*math.sin(b)));rr.append(3.6*(1-t)**.9+.3)
        tuyau(p,'ecorce',P,rr,lambda q,n:tuple(x*(.70+.30*max(0,n.y)) for x in ((214,226,160) if n.y>.55 else (255,232,208))),7)
    for i in range(5):                              # the head opens in limbs, over the lookout
        a=i*1.2566+ph[5];tuyau(p,'ecorce',[(neck*.55*math.cos(a),top-9,neck*.55*math.sin(a)),(neck*1.15*math.cos(a),top-1,neck*1.15*math.sin(a)),(neck*2.0*math.cos(a+.15),top+8,neck*2.0*math.sin(a+.15)),(neck*3.2*math.cos(a+.25),top+17,neck*3.2*math.sin(a+.25))],[2.7,2.3,1.7,1.0],lambda q,n:(214,192,172),8)
    for i in range(16):                             # moss on the ledge
        a=i/16*2*math.pi;r=foot*g.uniform(.72,1.0);boule(p,'herbe',(r*math.cos(a),ledge+.05,r*math.sin(a)),g.uniform(1.2,2.4),(232,250,190),1,(1,.22,1),.2,1,i)
    for i in range(LIANES):                         # ivy down the trunk
        a=ph[4]+i*1.27;y0=ledge-g.uniform(0,8);L=g.uniform(12,22);P=[(foot*1.04*math.cos(a+.12*math.sin(t*7)),y0-L*t,foot*1.04*math.sin(a+.12*math.sin(t*7))) for t in np.linspace(0,1,10)]
        tuyau(p,'uni',P,.16,(74,92,50),4);feuilles_le_long(p,P,g,44,1.15)
def feuilles_le_long(p,P,g,n,s,col=((92,146,66),(150,190,84))):
    m=bmesh.new();P=[Vector(q) for q in P]
    for _ in range(n):
        i=g.randint(0,len(P)-1);o=P[i].lerp(P[i+1],g.uniform());out=Vector((o.x,0,o.z)).normalized();t=(Vector((g.normal(0,.5),-.7,g.normal(0,.5)))+out*.35).normalized();b=t.cross(out).normalized();o=o+out*.2+b*g.normal(0,.6);L=s*g.uniform(.7,1.3)
        m.faces.new([m.verts.new(o),m.verts.new(o+t*L*.4+b*L*.3),m.verts.new(o+t*L),m.verts.new(o+t*L*.4-b*L*.3)])
    p.add('uni',m,lambda q,n_:lerp(col[0],col[1],(math.sin(q.x*3.1+q.y*2.3+q.z*1.7)*.5+.5)))
def couronne(p,seed,r,cy,n,etale=1.0,mat='feuillage',nf=260,lo=LO,hi=HI,ep=.5,sub=3):
    """a crown in shelves: flat masses, light on top, blue below"""
    g=R(seed);S=[(0,cy+r*.34,0,r*.72)]
    for i in range(n):
        a=i*2.399+g.uniform(-.3,.3);k=.42+.58*((i+.5)/n)**.6;S.append((r*k*etale*math.cos(a),cy+r*(.30-.62*k)+g.uniform(-.1,.1)*r,r*k*etale*math.sin(a),r*g.uniform(.40,.56)))
    y0=min(s[1]-s[3]*ep for s in S);y1=max(s[1]+s[3]*ep for s in S)
    for i,(x,y,z,s) in enumerate(S):
        e=(1,ep*g.uniform(.9,1.15),1)
        def c(q,nn,y=y):
            t=min(1,max(0,(q.y+y-y0)/(y1-y0)));k=.42*t+.58*(nn.y*.5+.5)**1.25;return lerp(lo,hi,k)
        boule(p,mat,(x,y,z),s,c,sub,e,.34,1.5,seed+i)
        feuilles(p,'uni',(x,y,z),s*1.02,e,int(1.5*nf*(s/r)**1.2),lambda q,nn,y=y:lerp((44,96,50),(150,200,82),min(1,max(0,(q.y+y-y0)/(y1-y0)))),r*.062,seed*13+i,-.55)
def rocher(p,seed,s,plat=.7,mousse=True):
    g=R(seed);m=bmesh.new();bmesh.ops.create_icosphere(m,subdivisions=3,radius=1);pl=[(Vector(g.normal(size=3)).normalized(),g.uniform(.62,.86)) for _ in range(9)]
    for v in m.verts:
        q=v.co.copy()
        for n,d in pl:
            k=q.dot(n)-d
            if k>0:q-=n*k*.92
        q*=1+.05*noise.noise(q*3+Vector((seed,0,0)));v.co=Vector((q.x*s,(q.y+.45)*s*plat,q.z*s))
    h=s*plat*1.3
    m2=m.copy();p.add('roche_falaise',m,lambda q,n:tuple(x*(.62+.38*max(0,n.y*.5+.5)) for x in (255,246,232)))
    if mousse:
        m2.normal_update()
        bmesh.ops.delete(m2,geom=[f for f in m2.faces if f.normal.y<.55 or f.calc_center_median().y<h*.38],context='FACES')
        for v in m2.verts:v.co+=Vector((0,.09*s*.5+.12,0))+v.normal*.05
        p.add('herbe',m2,(222,240,170))
def fougere(p,seed,s=1,n=9):
    g=R(seed)
    m=bmesh.new()
    for i in range(n):
        a=i/n*2*math.pi+g.uniform(-.2,.2);L=s*g.uniform(3.2,4.6);h=s*g.uniform(1.8,2.8);d=Vector((math.cos(a),0,math.sin(a)));b=Vector((-d.z,0,d.x));K=9
        P=[d*L*t+Vector((0,h*math.sin(t*2.35)*1.0,0)) for t in np.linspace(0,1,K+1)]
        for k in range(1,K+1):
            w=s*.95*math.sin(math.pi*(.12+.86*k/K))**.8;o=P[k-1];e=P[k]
            for sg in(-1,1):m.faces.new([m.verts.new(o),m.verts.new(o.lerp(e,.5)+b*sg*w*.6+Vector((0,-.10*w,0))),m.verts.new(e+b*sg*w+(e-o)*.8+Vector((0,-.30*w,0))),m.verts.new(e)])
    p.add('uni',m,lambda q,n_:lerp((52,104,52),(142,190,80),min(1,(abs(q.x)+abs(q.z))/(4.2*s))))
def herbes(p,seed,n=26,ray=2.2,h=1.9,c0=(70,112,52),c1=(164,196,88)):
    g=R(seed);m=bmesh.new()
    for i in range(n):
        a=g.uniform(0,6.283);r=ray*math.sqrt(g.uniform());o=Vector((r*math.cos(a),0,r*math.sin(a)));H=h*g.uniform(.6,1.25);b=g.uniform(0,6.283);w=Vector((math.cos(b),0,math.sin(b)))*.16;k=Vector((g.normal(0,.35),0,g.normal(0,.35)))*H
        q=[m.verts.new(o-w),m.verts.new(o+w),m.verts.new(o+w*.6+k*.35+Vector((0,H*.6,0))),m.verts.new(o+k+Vector((0,H,0))),m.verts.new(o-w*.6+k*.35+Vector((0,H*.6,0)))];m.faces.new(q)
    p.add('uni',m,lambda q,n_:lerp(c0,c1,min(1,q.y/h)))
def buisson(p,seed,s=1,fleurs=None):
    g=R(seed)
    for i in range(6):
        a=i*2.4;k=0 if i==0 else 1.5*s;r=s*g.uniform(1.5,2.1);c=(k*math.cos(a),r*.55,k*math.sin(a));boule(p,'feuillage',c,r,vert((110,146,112),(255,255,214),-r,r),2,(1,.85,1),.3,1.4,seed+i)
        feuilles(p,'uni',c,r*1.03,(1,.85,1),34,lambda q,n:lerp((50,104,50),(156,204,84),min(1,max(0,q.y/r*.5+.5))),.95*s,seed*5+i,-.2)
        if fleurs:
            for _ in range(5):
                b=g.uniform(0,6.283);y=g.uniform(.1,.9);q=math.sqrt(1-y*y);boule(p,'uni',(c[0]+r*q*math.cos(b),c[1]+r*.85*y,c[2]+r*q*math.sin(b)),.28*s,fleurs,1,(1,.7,1))
def champis(p,seed,s=1):
    g=R(seed)
    for i in range(6):
        x,z=g.normal(0,.9*s,2);h=s*g.uniform(.5,1.5);r=s*g.uniform(.45,.95);tour(p,'uni',[(r*.32,0),(r*.24,h)],(238,226,200),8,(x,0,z));tour(p,'uni',[(r,h-.04),(r*.92,h+r*.28),(r*.55,h+r*.55),(.03,h+r*.64)],lambda q,n:lerp((206,196,172),(214,84,52),1 if n.y>-.1 else 0),12,(x,0,z))
        for k in range(4):a=k*1.7+i;boule(p,'uni',(x+r*.6*math.cos(a),h+r*.47,z+r*.6*math.sin(a)),r*.13,(250,238,214),1,(1,.6,1))
def tronc_couche(p,seed,L=20,r=2.3):
    g=R(seed);P=[(-L/2+L*t,r*.8+.25*math.sin(t*5+seed),.5*math.sin(t*3)) for t in np.linspace(0,1,8)];tuyau(p,'ecorce',P,[r*q for q in (1.08,1,.97,.98,.94,.95,.9,.93)],lambda q,n:tuple(x*(.7+.3*max(0,n.y)) for x in ((206,228,150) if n.y>.6 else (255,232,208))),12)
    for s in(-1,1):
        x=-L/2 if s<0 else L/2;disque_x(p,'bois_clair',(x+s*.06,r*.8+.25*math.sin((0 if s<0 else 5)+seed),.0 if s<0 else .5*math.sin(3)),r*.86)
    tuyau(p,'ecorce',[(L*.15,r*1.4,.6),(L*.2,r*2.4,1.6),(L*.27,r*2.9,2.9)],[.75,.55,.3],(255,232,208),7)
    p.push(T(-L*.2,r*1.55,.8));champis(p,seed,.7);p.pop()
def disque_x(p,mat,c,r):cyl(p,mat,(c[0]-.1,c[1],c[2]),(c[0]+.1,c[1],c[2]),r,None,(255,240,214),14)
def souche(p,seed):
    tour(p,'ecorce',[(4.4,0),(3.3,1),(2.9,3),(3,4.6)],(255,232,208),16,bosse=lambda a,y:1+.09*math.sin(a*6+seed));cyl(p,'bois_clair',(0,4.5,0),(0,4.8,0),2.8,None,(255,240,214),16)
    for i in range(5):a=i*1.256;tuyau(p,'ecorce',[(3*math.cos(a),1.4,3*math.sin(a)),(5*math.cos(a),.5,5*math.sin(a)),(6.6*math.cos(a+.2),-.3,6.6*math.sin(a+.2))],[1.1,.7,.3],(240,226,190),6)
def lanterne_pierre(p):
    c=pierre
    tour(p,'uni',[(2.0,0),(2.1,.7),(1.35,1.1),(.9,1.6),(.78,2.6),(.92,3.0),(.78,3.4),(.75,4.6),(1.2,5.0),(1.75,5.4),(1.75,5.8)],c,8)
    for i in range(4):
        a=math.pi/4+i*math.pi/2;boite(p,'uni',(1.2*math.cos(a),6.85,1.2*math.sin(a)),(.45,2.1,.45),c)
    boule(p,'uni:Neon',(0,6.8,0),.74,(255,190,92),2);toit4(p,'uni',2.9,2.9,1.5,7.9,.75,c,.35);tour(p,'uni',[(.45,9.2),(.62,9.7),(.45,10.1),(.05,10.8)],c,8);boule(p,'herbe',(.8,8.7,.6),.8,(200,220,150),1,(1,.3,1))
def poteau_porte(p):
    """the wayside mark: our gate's sign, cut in a plank"""
    tuyau(p,'ecorce',[(0,-.5,0),(.12,4,0),(0,9.6,0)],[.62,.55,.5],(255,236,214),8);plaque(p,'bois_miel',[(-3.6,7.2),(2.6,7.0),(4.1,8.3),(2.7,9.6),(-3.6,9.5)],.6,W,T(.6,0,.75))
    r=(182,52,38);plaque(p,'uni',[(-1.2,7.55),(-.95,7.55),(-.7,8.8),(-1.0,8.8)],.2,r,T(0,0,1.15));plaque(p,'uni',[(1.0,7.55),(1.25,7.55),(1.05,8.8),(.75,8.8)],.2,r,T(0,0,1.15));plaque(p,'uni',[(-1.6,8.8),(-.8,8.62),(0,8.7),(.9,8.62),(1.7,8.85),(1.6,9.15),(0,9.0),(-1.5,9.12)],.2,r,T(0,0,1.15));boule(p,'uni:Neon',(.02,8.15,1.2),.2,(255,186,90),1)
    tuyau(p,'uni',[(-.6,6.9,.3),(.5,6.8,.6),(.6,6.95,-.4),(-.5,7.0,-.5),(-.6,6.9,.3)],.14,(206,186,140),5)
def corde(p,L=62,fleche=6,n=9):
    """the rope between the first two giants: here the wood ends and the path begins"""
    P=[(x,-fleche*(1-(2*x/L)**2),0) for x in np.linspace(-L/2,L/2,26)]
    for k in(0,2.09,4.19):tuyau(p,'uni',[(x,y+.42*math.sin(i*1.1+k),.42*math.cos(i*1.1+k)) for i,(x,y,z) in enumerate(P)],.42,(214,194,146),6)
    for i in range(n):
        x=-L/2+L*(i+.5)/n;y=-fleche*(1-(2*x/L)**2)-.4
        z=[(0,0),(1.3,-1.2),(-.1,-2.4),(1.2,-3.6),(0,-4.9)];m=bmesh.new()
        for (a,b),(c,d) in zip(z,z[1:]):m.faces.new([m.verts.new((x+a-.7,y+b,.05*i%3*.1)),m.verts.new((x+a+.7,y+b,.1)),m.verts.new((x+c+.7,y+d,.12)),m.verts.new((x+c-.7,y+d,.02))])
        p.add('uni',m,(250,242,222))
def sentier(p,L=430,w=6.2,seed=3,clair=(23.5,48),n=184,dz=39):
    """the path and its clearing in one worn shape; x across, z along (its middle at 0). clair: (radius/1, its z)"""
    m=bmesh.new();rows=[];K=8                       # dz: how far its far end was carried on, up to the gate's sill
    for i in range(n+1):
        z=-L/2+L*i/n+dz;f=noise.noise(Vector((z*.045,seed,0)));cx=2.2*noise.noise(Vector((z*.02,9,0)));d=abs(z-clair[1]);R_=clair[0]*2;ex=math.sqrt(max(0,R_*R_-d*d)) if d<R_ else 0
        l=max(w+4.6*f+2.0*noise.noise(Vector((z*.28,1,0))),ex*(1+.10*noise.noise(Vector((z*.11,4,0)))));r=max(w+4.6*noise.noise(Vector((z*.045,seed+5,0)))+2.0*noise.noise(Vector((z*.28,6,0))),ex*(1+.10*noise.noise(Vector((z*.11,8,0)))))
        rows.append([m.verts.new((cx+(-l if k<K/2 else r)*abs(k/K*2-1) ,.10*(1-abs(k/K*2-1)**3),z-dz)) for k in range(K+1)])
    for A,B in zip(rows,rows[1:]):
        for k in range(K):m.faces.new((A[k],B[k],B[k+1],A[k+1]))
    bmesh.ops.recalc_face_normals(m,faces=m.faces)
    if sum(f.normal.y for f in m.faces)<0:bmesh.ops.reverse_faces(m,faces=m.faces)
    E=set(v.index for v in m.verts)
    p.add('terre_battue',m,lambda q,nn:lerp((150,168,104),(250,236,214),min(1,q.y/.05)))
def sol(p,w=420,L=372,n=42):
    m=bmesh.new();G=[[m.verts.new((-w/2+w*i/n,0,-L/2+L*j/n)) for i in range(n+1)] for j in range(n+1)]
    for A,B in zip(G,G[1:]):
        for i in range(n):m.faces.new((A[i],B[i],B[i+1],A[i+1]))
    p.add('herbe',m,lambda q,nn:lerp((112,142,84),(186,200,128),min(1,max(0,.5+.9*noise.noise(Vector((q.x*.018,q.z*.018,2)))+.4*noise.noise(Vector((q.x*.07,q.z*.07,5)))))))
def pierre_bord(p,seed):
    g=R(seed)
    for i in range(7):
        x,z=g.uniform(-4,4),g.uniform(-.7,.7);boule(p,'roche_falaise',(x,.15,z),g.uniform(.35,.95),lambda q,n:tuple(v*(.66+.34*(n.y*.5+.5)) for v in (255,248,236)),1,(1,.6,.85),.25,1,seed+i)
def camp(p):
    """the bandit's camp: a patched sheet on a rope, what he took, his fire"""
    tuyau(p,'ecorce',[(-7,-.4,0),(-6.8,9.4,.2)],.4,(255,236,214),7);tuyau(p,'ecorce',[(7,-.4,0),(6.9,8.4,-.2)],.4,(255,236,214),7);tuyau(p,'uni',[(-7,9,0),(0,8.1,0),(7,8.1,0)],.13,(200,180,136),5)
    def f(u,v):
        x=-6.6+13.2*u;t=v*2-1;return(x,8.4-.9*math.sin(u*math.pi)*.8-7.7*abs(t)**.9,t*6.2)
    drap(p,'uni',f,12,12,lambda q:lerp((150,132,98),(196,176,134),min(1,q.y/8)),.12)
    for u0,v0,du,dv,col in ((.26,.66,.19,.15,(150,64,52)),(.68,.82,.17,.14,(116,120,84)),(.60,.24,.16,.14,(98,108,128))): # his patches, sewn on
        drap(p,'uni',lambda u,v,a=(u0,v0,du,dv):(lambda q,s:(q[0],q[1]+.05,q[2]+s*.17))(f(a[0]+a[2]*u,a[1]+a[3]*v),1 if a[1]>.5 else -1),4,4,lambda q,c=col:c,.1)
    for (x,z,s,a) in ((9.6,2.5,3,14),(12.2,.6,2.4,-20),(10.4,1.2,2.2,30)):
        y=s/2 if x!=10.4 else 4.1;boite(p,'bois_miel',(x,y,z),(s,s,s),W,.1,RY(a))
        for k in(-1,1):boite(p,'bois_sombre',(x,y+k*s*.42,z),(s+.16,s*.12,s+.16),W,.05,RY(a))
    boule(p,'uni',(13.6,1.3,4),1.5,(164,142,98),2,(1,.9,1),.15);cyl(p,'uni',(13.6,2.4,4),(13.6,3.1,4),.42,.7,(150,126,84),8)
    for i in range(9):a=i*.698;boule(p,'roche_falaise',(2.6*math.cos(a),.35,9.5+2.6*math.sin(a)),.75,(230,222,212),1,(1,.75,1),.2,1,i)
    for i in range(4):a=i*1.6;cyl(p,'ecorce',(1.5*math.cos(a),.2,9.5+1.5*math.sin(a)),(-.4*math.cos(a),1.7,9.5-.4*math.sin(a)),.34,.26,(120,96,84),6)
    for i,(h,c) in enumerate(((2.8,(255,120,40)),(2.1,(255,176,64)),(1.3,(255,232,140)))):tour(p,'uni:Neon',[(.9-.22*i,.4),(1.05-.25*i,1.0),(.5-.1*i,1.0+h*.6),(.03,1.0+h)],c,8,(0,0,9.5),lambda a,y:1+.2*math.sin(a*3+y))
    kunai(p,'uni',(-4.2,2.0,8),3.2,.22,(150,156,164),168)
def bannieres(p):
    pass
