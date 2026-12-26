"""Le village (DESIGN 27/12) : ce qui dit ou l'on est, sans etiquette. Pieces posees sur les murs qui existent ; aucune collision nouvelle dans un cercle de duel."""
from forme import *
from foret import feuilles_le_long,herbes,buisson,rocher,lanterne_pierre,couronne,vert
ROUGE=(186,54,40);BLEU=(44,84,128);VERT=(58,122,86);LIN=(244,234,212);NOIR=(48,42,46);OCRE=(222,164,72)
def poteau(p,x,z,h,r=.8,mat='uni',col=(196,60,44)):cyl(p,mat,(x,0,z),(x,h,z),r*1.08,r,laque(col) if mat=='uni' else col,14);cyl(p,'uni',(x,-.2,z),(x,1.1,z),r*1.7,r*1.45,pierre,10)
def etendard(p,w,h,col,signe,bas=None,perche=True,x=0,z=0,y=0):
    """a long cloth hung flat on a wall"""
    p.push(T(x,y,z));g=R(int(abs(x*7+h)))
    def f(u,v):return((u-.5)*w*(1-.04*math.sin(v*3)),h*(1-v),.9+.28*math.sin(v*5+u*2)*v+.12*math.sin(u*9+v*3))
    drap(p,'uni',f,8,18,lambda q:tuple(c*(.84+.16*q.y/h) for c in (bas if bas and (q.y<h*.10 or q.y>h*.955) else col)),.14)
    if perche:
        cyl(p,'bois_sombre',(-w/2-1.2,h+.25,.7),(w/2+1.2,h+.25,.7),.34,None,W,8);cyl(p,'bois_sombre',(-w/2-.5,.0,.95),(w/2+.5,0,.95),.26,None,W,8)
        for s in(-1,1):boule(p,'uni',(s*(w/2+1.3),h+.25,.7),.5,OCRE,1);boite(p,'bois_sombre',(s*(w/2-.4),h+.25,.2),(.5,.8,1.4))
    signe(p,(0,h*.70,1.35));p.pop()
# ------------------------------------------------------------- l'hopital
def hopital_entree(p):
    for x in(-10.5,10.5):poteau(p,x,9.5,15.5,1.0,'uni',(236,240,236));poteau(p,x,.8,15.5,.8,'uni',(236,240,236))
    boite(p,'bois_sombre',(0,15.6,9.5),(25,1.6,1.5));boite(p,'bois_sombre',(0,15.6,.8),(25,1.6,1.5))
    for x in(-10.5,0,10.5):boite(p,'bois_sombre',(x,16.6,5),(1.1,1.1,12.5))
    toit(p,'tole_turquoise',23,11,5.6,17.2,2.6,W,.35);p.push(T(0,0,5.2));p.pop()
    disque(p,'uni',(0,19.6,11.9),4.3,.7,(250,250,244));disque(p,'uni',(0,19.6,11.7),4.8,.6,NOIR);croix(p,'uni',(0,19.6,12.45),5.6,.5,(44,140,98))
    noren(p,19,5.2,14.6,9.7,(248,246,236),4,lambda p,c:croix(p,'uni',c,3.1,.16,(44,140,98)),bord=(44,140,98))
    boite(p,'dallage',(0,.35,5.6),(24,.7,14));boite(p,'dallage',(0,.18,13.6),(27,.36,3))
    for x in(-9.0,9.0):lampion(p,(x,11.6,11.6),1.25,(248,236,196))
    boite(p,'bois_clair',(0,6.6,-.1),(13,13,.7));boite(p,'uni',(0,6.4,.25),(11.6,11.6,.3),(236,232,216),.05)
    for x in(-3.9,0,3.9):boite(p,'bois_sombre',(x,6.4,.5),(.45,11.6,.3))
    for y in(3.4,6.4,9.4):boite(p,'bois_sombre',(0,y,.5),(11.6,.35,.3))
    for x in(-14.5,14.5):pot(p,(x,0,11.4),1.35,'buis')
    for y in(1.6,2.3):boite(p,'bois_clair',(16.6,y if y<2 else 3.2,6.2),(1.9 if y<2 else .35,.4 if y<2 else 1.9,7),W,.08)     # a waiting bench along the wall
    brancard(p,(-17.6,0,7.0))
def brancard(p,c):
    p.push(T(*c)@RY(78))
    for s in(-1,1):cyl(p,'bois_miel',(-5.2,2.5,s*1.4),(5.2,2.5,s*1.4),.22,None,W,8);cyl(p,'bois_sombre',(-3,0,s*1.4),(-3,2.5,s*1.4),.2,None,W,6);cyl(p,'bois_sombre',(3,0,s*1.4),(3,2.5,s*1.4),.2,None,W,6)
    boite(p,'uni',(0,2.75,0),(8,.5,2.7),LIN,.15);boite(p,'uni',(-2.9,3.2,0),(1.7,.6,2.1),(250,250,246),.2);boite(p,'uni',(1.6,3.05,0),(4.6,.25,2.9),(108,160,150),.08);p.pop()
def hopital_drap(p):etendard(p,11,40,(250,248,238),lambda p,c:(croix(p,'uni',c,8.2,.3,(44,140,98)),feuille(p,'uni',(0,c[1]-12,c[2]),5.4,.25,(44,140,98),0)),(44,140,98))
def linge(p,L=30,h=9,genre='draps',seed=1):
    g=R(seed)
    for x in(-L/2,L/2):cyl(p,'bois_sombre',(x,0,0),(x,h+1.2,0),.34,.26,W,7);boite(p,'bois_sombre',(x,h+.4,0),(.4,.4,2.6))
    P=[(-L/2+L*t,h+.35-1.0*4*t*(1-t),0) for t in np.linspace(0,1,14)];tuyau(p,'uni',P,.09,(222,210,180),4);x=-L/2+1.6
    while x<L/2-4:
        w=g.uniform(4.4,6.6) if genre=='draps' else g.uniform(2.2,3.4);H=g.uniform(5.2,6.6) if genre=='draps' else g.uniform(2.8,4.2);t=(x+w/2+L/2)/L;y0=h+.3-4*t*(1-t);k=g.uniform(.5,1.2)
        c=[(252,250,244),(240,246,246),(250,244,226)][g.randint(3)] if genre=='draps' else [ROUGE,BLEU,VERT,LIN,OCRE,(120,92,132)][g.randint(6)]
        drap(p,'uni',lambda u,v,x=x,w=w,y0=y0,H=H,k=k:(x+w*u,y0-H*v,k*math.sin(v*2.6+u*3)*v),6,6,c);x+=w+g.uniform(.5,1.3)
def pot(p,c,s=1,genre='fleur',seed=0):
    x,y,z=c;tour(p,'uni',[(1.15*s,0),(1.55*s,1.5*s),(1.7*s,1.7*s),(1.7*s,2.0*s),(1.35*s,2.0*s)],[(178,98,66),(92,120,132),(206,196,170)][seed%3],12,c);p.push(T(x,y+1.8*s,z))
    if genre=='buis':boule(p,'feuillage',(0,1.6*s,0),1.9*s,vert((110,146,112),(236,246,190),-2*s,2*s),2,(1,1.05,1),.2)
    else:
        herbes(p,seed+3,18,1.1*s,2.2*s);g=R(seed)
        for i in range(7):a=i*.9;boule(p,'uni',(1.0*s*math.cos(a),(1.5+g.uniform(0,1))*s,1.0*s*math.sin(a)),.42*s,[(236,110,120),(250,214,96),(250,246,240),(168,120,200)][seed%4],1,(1,.7,1))
    p.pop()
def pots(p):pot(p,(-3.4,0,0),1.1,'fleur',0);pot(p,(0,0,.5),1.35,'buis',1);pot(p,(3.2,0,-.2),.95,'fleur',2);pot(p,(5.4,0,.4),.75,'fleur',1)
def toit_jardin(p):
    """medicinal herbs in troughs, on the roof"""
    for i in range(3):
        z=i*5-5;boite(p,'bois_miel',(0,1.0,z),(17,2.0,3.0));boite(p,'terre_ombree' if False else 'uni',(0,2.02,z),(16.2,.2,2.3),(92,70,54),.02)
        for k in range(8):p.push(T(-7+k*2,2.1,z));herbes(p,i*9+k,9,.7,[1.6,2.4,1.3][i],(66,116,64),[(168,210,110),(196,180,220),(240,220,120)][i]);p.pop()
# ------------------------------------------------------------- le stade
def nobori(p,h=26,col=ROUGE,seed=0,signe=None):
    cyl(p,'bois_sombre',(0,0,0),(0,h,0),.42,.28,W,8);cyl(p,'bois_sombre',(-.3,h-1,0),(5.4,h-1,0),.2,None,W,6);boule(p,'uni',(0,h+.3,0),.7,OCRE,1)
    g=R(seed);k=g.uniform(0,3);H=h*.66
    drap(p,'uni',lambda u,v:(.45+4.6*u,h-1.2-H*v,.9*math.sin(v*4+u*1.5+k)*u),5,16,lambda q:LIN if (q.y>h-1.2-H*.16) else tuple(c*(.82+.18*(q.y-(h-1.2-H))/H) for c in col),.12)
    if signe:signe(p,(2.7,h-1.2-H*.40,1.15))
def stade_porte(p):
    for s in(-1,1):
        for (y0,y1,r0,r1) in((0,15,4.2,3.4),(15,30,3.4,2.7)):cyl(p,'bois_laque',(s*(19-y0*.06),y0,0),(s*(19-y1*.06),y1,0),r0,r1,(214,76,56),14)
        for y in(1.2,14.6,27.6):cyl(p,'uni',(s*(19-y*.06),y-.9,0),(s*(19-y*.06),y+.9,0),4.45-y*.055,4.4-y*.055,NOIR,14)
        tambour(p,(s*27.5,0,6))
    boite(p,'bois_laque',(0,29.6,0),(46,3.4,4.6),(214,76,56),.3);boite(p,'bois_laque',(0,22.4,0),(40,2.6,3.6),(214,76,56),.3);toit(p,'tuile_ocre',48,9,6.4,32.2,3.4,W,.5)
    disque(p,'uni',(0,26.2,3.2),7.4,1.2,NOIR,36);disque(p,'uni',(0,26.2,3.6),6.7,1.2,LIN,36);kunai(p,'uni',(-1.0,26.4,4.4),13.5,.6,(66,74,92),42,ROUGE);kunai(p,'uni',(1.0,26.4,4.95),13.5,.6,(98,108,126),-42,ROUGE)
    noren(p,30,6.2,20.8,1.6,ROUGE,5,None,bord=LIN)
    for x in(-12,12):lampion(p,(x,17.4,4.6),1.9)
    boite(p,'dallage',(0,.2,5),(50,.4,18))
def tambour(p,c):
    p.push(T(*c));
    for s in(-1,1):boite(p,'bois_sombre',(s*3.6,3.2,0),(.9,6.4,1.4));boite(p,'bois_sombre',(s*3.6,.4,0),(1.2,.8,6))
    boite(p,'bois_sombre',(0,1.6,0),(7,.8,1.0));cyl(p,'bois_laque',(0,6.8,-3.0),(0,6.8,3.0),3.5,None,(196,66,48),20);tour(p,'uni',[(.01,0),(.01,.01)],LIN,4)
    for s in(-1,1):
        cyl(p,'uni',(0,6.8,s*3.0),(0,6.8,s*3.25),3.3,3.2,(240,226,196),20)
        for i in range(14):a=i*.4488;boule(p,'uni',(3.45*math.cos(a),6.8+3.45*math.sin(a),s*2.6),.24,OCRE,1)
    feuille(p,'uni',(0,6.8,3.4),3.4,.2,ROUGE);p.pop()
def fanions(p,L=60,n=14,cols=(ROUGE,LIN,OCRE)):
    P=[(-L/2+L*t,-5*4*t*(1-t),0) for t in np.linspace(0,1,20)];tuyau(p,'uni',P,.12,(70,58,54),4)
    for i in range(n):t=(i+.5)/n;x=-L/2+L*t;y=-20*t*(1-t);plaque(p,'uni',[(x-1.3,y),(x+1.3,y),(x,y-3.6)],.1,cols[i%len(cols)])
# ------------------------------------------------------------- les bains
def vagues(p,c,s=1,col=LIN):
    """steam over water: our own sign for the baths"""
    x,y,z=c
    for i in(-1,0,1):
        P=[(x+i*s*1.0+.34*s*math.sin(t*6.28),y-.4*s+(2.3 if i==0 else 1.8)*s*t,z) for t in np.linspace(0,1,12)];tuyau(p,'uni',P,.24*s,col,6)
    P=[(x+1.9*s*math.cos(t),y-.4*s+1.15*s*math.sin(t)-.25*s,z) for t in np.linspace(math.pi*1.04,math.pi*1.96,14)];tuyau(p,'uni',P,.26*s,col,6)
def bains_porche(p):
    for x in(-12,12):poteau(p,x,10,14,1.0,'bois_sombre',W);poteau(p,x,.8,14,.8,'bois_sombre',W)
    boite(p,'bois_sombre',(0,14.4,10),(28,1.7,1.6));boite(p,'bois_sombre',(0,14.4,.8),(28,1.7,1.6))
    m=bmesh.new();n=22;Z=(-1,14);rows=[]                                                         # a wave-shaped gable (karahafu)
    for i in range(n+1):
        u=i/n*2-1;y=16+5.4*(math.cos(u*math.pi)*.5+.5)**1.1+1.2*max(0,abs(u)-.8)*3;rows.append([m.verts.new((u*16.5,y,z)) for z in Z])
    for A,B in zip(rows,rows[1:]):m.faces.new((A[0],A[1],B[1],B[0]))
    bmesh.ops.recalc_face_normals(m,faces=m.faces)
    if sum(f.normal.y for f in m.faces)<0:bmesh.ops.reverse_faces(m,faces=m.faces)
    r=bmesh.ops.solidify(m,geom=m.faces[:],thickness=.9);bmesh.ops.recalc_face_normals(m,faces=m.faces);p.add('tole_turquoise',m,W)
    tuyau(p,'bois_sombre',[(u*16.4,15.2+5.4*(math.cos(u*math.pi)*.5+.5)**1.1+3.6*max(0,abs(u)-.8),14) for u in np.linspace(-1,1,23)],.75,W,6);plaque(p,'bois_miel',[(-11,15.2),(11,15.2),(6,17),(3,19.4),(0,20.2),(-3,19.4),(-6,17)],.6,W,T(0,0,12.6))
    disque(p,'uni',(0,17.6,13.1),2.5,.4,BLEU);vagues(p,(0,17.0,13.6),.95)
    noren(p,22,6.4,13.6,10.4,BLEU,4,lambda p,c:vagues(p,(c[0],c[1]-.8,c[2]+.1),1.5))
    boite(p,'bois_miel',(0,.5,5.4),(26,1.0,13));boite(p,'dallage',(0,.25,13.4),(24,.5,3.4));boite(p,'bois_clair',(0,6.8,-.1),(16,13,.6))
    for x in(-10,10):lampion(p,(x,10.8,12.2),1.5,(255,206,120))
    for i,(x,y) in enumerate(((15.6,0),(18.6,0),(21.6,0),(17.1,2.2),(20.1,2.2),(18.6,4.4))):seau(p,(x,y,9.5))
    for i in range(3):p.push(T(-18.5-i*.1,0,6+i*2.4));tour(p,'bois_clair',[(1.4,0),(1.5,4.5)],W,12);p.pop()
def seau(p,c):
    tour(p,'bois_clair',[(1.05,0),(1.3,2.1),(1.12,2.1),(1.0,.3)],W,12,c)
    for y in(.5,1.6):tour(p,'uni',[(1.12+.1*y,y-.13),(1.18+.1*y,y),(1.12+.1*y,y+.13)],(140,84,50),12,c)
def bains_lanterne(p):
    """the lantern house on the ridge: red glass lit from inside, seen from the whole quarter"""
    boite(p,'bois_sombre',(0,1.2,0),(17,2.4,17));boite(p,'uni:Neon',(0,7.2,0),(12.4,9.6,12.4),(206,66,42),.1)
    for x in np.linspace(-6.4,6.4,5):
        for z in(-6.4,6.4):boite(p,'bois_sombre',(x,7.2,z),(.7,9.8,.7));boite(p,'bois_sombre',(z,7.2,x),(.7,9.8,.7))
    for y in(4.4,7.4,10.2):
        for s in(-1,1):boite(p,'bois_sombre',(0,y,s*6.45),(13.2,.45,.6));boite(p,'bois_sombre',(s*6.45,y,0),(.6,.45,13.2))
    for s in(-1,1):boite(p,'bois_laque',(0,3.5,s*8.2),(17,.4,.4),ROUGE);boite(p,'bois_laque',(s*8.2,3.5,0),(.4,.4,17),ROUGE)
    toit4(p,'tole_turquoise',13,13,7.5,12.2,3.6,W,.9,.10);cyl(p,'uni',(0,19,0),(0,22.5,0),.4,.2,OCRE,8);boule(p,'uni',(0,22.8,0),.8,OCRE,2)
def vapeur(p,s=1,seed=1):
    g=R(seed);y=0
    for i in range(7):r=s*(1.3+.75*i);boule(p,'fumee',(g.normal(0,.6)*s+i*.9*s,y,g.normal(0,.4)*s),r,(255,255,255),2,(1,.85,1),.35,1.3,seed+i);y+=r*1.05
# ------------------------------------------------------------- l'academie
def cloche(p):
    for x in(-5,5):
        for z in(-3.4,3.4):cyl(p,'bois_laque',(x*1.12,0,z*1.12),(x*.92,17,z*.92),.8,.7,(214,76,56),10)
    for y in(7,16):
        for s in(-1,1):boite(p,'bois_sombre',(0,y,s*3.4),(12,1,.8));boite(p,'bois_sombre',(s*5,y,0),(.8,1,8))
    toit4(p,'tuile_orange',11,8,5,17.4,2.6,W,.7,.12);tour(p,'uni',[(2.5,8.4),(2.6,8.9),(2.2,9.6),(2.0,12.4),(1.5,13.6),(.4,14.2)],(124,146,118),18);cyl(p,'uni',(0,14,0),(0,16.6,0),.2,None,NOIR,6);cyl(p,'bois_clair',(-1.4,10,4.6),(-1.4,10,-1.2),.55,None,W,10)
def cible(p,seed=0):
    for s in(-1,1):cyl(p,'bois_sombre',(s*2.0,0,-1.6),(s*.5,8.4,0),.28,.24,W,6)
    cyl(p,'bois_sombre',(0,0,-3),(0,7,0),.25,None,W,6)
    for i,(r,c) in enumerate(((3.3,(214,180,116)),(2.5,LIN),(1.7,ROUGE),(.8,LIN))):cyl(p,'uni',(0,5.6,.1+i*.09),(0,5.6,.5+i*.09),r,None,c,24)
    g=R(seed)
    for i in range(3):p.push(T(g.normal(0,.9),5.6+g.normal(0,.9),1.6)@RX(90+g.uniform(-12,12)));kunai(p,'uni',(0,0,0),2.6,.2,(120,128,140),180,ROUGE);p.pop()
def mannequin(p):
    cyl(p,'bois_miel',(0,0,0),(0,8.2,0),.9,.8,W,10);cyl(p,'bois_miel',(-3.4,5.6,0),(3.4,5.6,0),.5,None,W,8)
    for y in(2.2,4.4,5.6,7.2):tour(p,'uni',[(1.05,y-.6),(1.2,y),(1.05,y+.6)],(214,190,140),10)
    boule(p,'uni',(0,8.9,0),1.25,(222,196,142),2);tour(p,'uni',[(1.3,9.0),(1.32,9.35),(1.25,9.6)],BLEU,12)
def cerfs_volants(p):
    for i,(x,y,z,c) in enumerate(((-9,2,0,ROUGE),(0,6,3,OCRE),(9,3.4,-2,BLEU))):
        p.push(T(x,y,z)@RZ(-14+i*16));plaque(p,'uni',[(0,4.4),(3.2,1.0),(0,-4.4),(-3.2,1.0)],.12,c);plaque(p,'uni',[(0,2.6),(1.5,.8),(0,-1.4),(-1.5,.8)],.2,LIN);tuyau(p,'uni',[(.5*math.sin(t*5),-4.4-7*t,0) for t in np.linspace(0,1,10)],.1,NOIR,4)
        for k in range(3):plaque(p,'uni',[(-.9,-6-2*k),(.9,-5.4-2*k),(.9,-6.4-2*k),(-.9,-5.4-2*k)],.1,c)
        p.pop()
def portail(p,w=22,h=15,col=(214,76,56),tuile='tuile_orange',signe=None,drapc=None,portes=True):
    """a roofed gate; the sign over it and on its cloth says who lives here"""
    for s in(-1,1):poteau(p,s*w/2,0,h,1.25,'uni',col);boite(p,'enduit_creme',(s*(w/2+4.4),h*.38,0),(6.6,h*.76,2.2));toit(p,tuile,1,1,.1,-50,.1,W,.1,faite=False);p.push(T(s*(w/2+4.4),0,0));toit(p,tuile,6.6,2.4,1.7,h*.76,.9,W,.3,faite=False);p.pop()
    boite(p,'uni',(0,h*.80,0),(w+3,1.3,1.4),laque(col));boite(p,'uni',(0,h+.4,0),(w+6,1.6,2.0),laque(col));toit(p,tuile,w+3,6.5,4.6,h+1.3,2.6,W,.45)
    plaque(p,'bois_miel',[(-3.1,-2.4),(3.1,-2.4),(3.1,2.4),(-3.1,2.4)],.7,W,T(0,h*.92,1.6));boite(p,'bois_sombre',(0,h*.92+2.6,1.6),(6.8,.5,1.0));boite(p,'bois_sombre',(0,h*.92-2.6,1.6),(6.8,.5,1.0))
    if signe:p.push(T(0,h*.92,2.1)@Matrix.Scale(.62,4));signe(p,(0,0,0));p.pop()
    if drapc:noren(p,w-4,h*.34,h*.755,.6,drapc,4,None,bord=LIN);p.push(T(0,h*.58,1.7)@Matrix.Scale(.95,4));signe(p,(0,0,0),LIN) if signe else None;p.pop()
    if portes:
        for s in(-1,1):p.push(T(s*w/2-s*.6,0,-.6)@RY(s*-62));boite(p,'bois_sombre',(-s*w*.23,h*.36,0),(w*.45,h*.72,.6));boite(p,'uni',(-s*w*.23,h*.5,.35),(w*.40,.7,.25),NOIR,.05);boite(p,'uni',(-s*w*.23,h*.2,.35),(w*.40,.7,.25),NOIR,.05);p.pop()
    for s in(-1,1):lampion(p,(s*(w/2-1.4),h*.62,2.2),1.15)
# the estates' signs: drawn by us, none of them is a clan's of the work
def s_lune(p,c,col=(70,104,160)):
    x,y,z=c;plaque(p,'uni',[(x+2.9*math.cos(a),y+2.9*math.sin(a)) for a in np.linspace(.9,5.38,20)]+[(x+1.0+2.2*math.cos(a),y+2.2*math.sin(a)) for a in np.linspace(5.0,1.28,16)],.3,col,T(0,0,z));boule(p,'uni',(x+1.5,y,z),.62,col,1,(1,1,.4))
def s_patte(p,c,col=(150,84,46)):
    x,y,z=c;boule(p,'uni',(x,y-.7,z),1.55,col,2,(1.15,.9,.16))
    for a in(-1.75,-.62,.62,1.75):boule(p,'uni',(x+a,y+1.35-.35*abs(a),z),.72,col,2,(.8,1.1,.3))
def s_marmite(p,c,col=(196,72,48)):
    x,y,z=c;plaque(p,'uni',[(x+2.5*math.cos(a),y-.2+2.3*math.sin(a)) for a in np.linspace(math.pi,2*math.pi,16)],.3,col,T(0,0,z));boite(p,'uni',(x,y+.15,z),(6.2,.7,.35),col,.05)
    for i in(-1,0,1):tuyau(p,'uni',[(x+i*1.4+.25*math.sin(t*6.3),y+1.0+1.7*t,z) for t in np.linspace(0,1,8)],.2,col,5)
def s_bois(p,c,col=(84,116,62)):
    x,y,z=c
    for s in(-1,1):
        tuyau(p,'uni',[(x+s*.35,y-2.4,z),(x+s*1.1,y-.6,z),(x+s*2.4,y+.8,z),(x+s*2.3,y+2.8,z)],[.34,.32,.28,.14],col,6);tuyau(p,'uni',[(x+s*1.1,y-.6,z),(x+s*.7,y+1.0,z),(x+s*1.0,y+2.4,z)],[.28,.24,.12],col,6);tuyau(p,'uni',[(x+s*2.0,y+.4,z),(x+s*3.3,y+1.0,z)],[.24,.12],col,6)
def s_fleur(p,c,col=(206,96,140)):
    x,y,z=c
    for i in range(5):a=i*1.2566+math.pi/2;feuille(p,'uni',(x+1.55*math.cos(a),y+1.55*math.sin(a),z),2.6,.28,col,math.degrees(a)-90)
    disque(p,'uni',(x,y,z+.15),.75,.35,OCRE,14)
def s_ruche(p,c,col=(206,150,54)):
    x,y,z=c
    for (a,b) in((0,0),(1.65,.95),(-1.65,.95),(0,1.9),(1.65,-.95),(-1.65,-.95),(0,-1.9)):plaque(p,'uni',[(x+a+.95*math.cos(t),y+b+.95*math.sin(t)) for t in np.linspace(0,2*math.pi,7)[:-1]],.3,col,T(0,0,z))
def s_vague(p,c,col=(60,92,140)):vagues(p,(c[0],c[1]-.8,c[2]),1.25,col)
def s_flamme(p,c,col=(206,76,44)):
    x,y,z=c;plaque(p,'uni',[(x+a,y+b) for a,b in((0,2.9),(.9,1.5),(1.3,1.9),(2.0,.2),(1.7,-1.5),(.7,-2.5),(-.7,-2.5),(-1.7,-1.5),(-1.9,.1),(-1.2,1.0),(-.9,.4))],.3,col,T(0,0,z));plaque(p,'uni',[(x+a,y+b) for a,b in((0,.8),(.9,-.8),(.5,-2.0),(-.5,-2.0),(-.9,-.8))],.36,OCRE,T(0,0,z+.08))
# ------------------------------------------------------------- le cimetiere
def stele(p,seed=0):
    g=R(seed);w=[2.4,2.0,2.8,2.2][seed%4];h=[6.6,7.6,5.4,6.0][seed%4];c=pierre
    boite(p,'uni',(0,.5,0),(w+2,1.0,3.4),c);boite(p,'uni',(0,1.4,0),(w+.9,.9,2.4),c)
    if seed%4==2:plaque(p,'uni',[(-w/2,0),(w/2,0)]+[(w/2*math.cos(a),h-w/2+w/2*math.sin(a)) for a in np.linspace(0,math.pi,10)],1.3,c,T(0,1.8,0))
    elif seed%4==1:tour(p,'uni',[(w*.45,1.8),(w*.4,1.8+h),(.05,1.8+h+1.0)],c,4)
    else:boite(p,'uni',(0,1.8+h/2,0),(w,h,1.4),c,.35)
    for i in range(2 if w<2.3 else 3):
        x=(i-(.5 if w<2.3 else 1))*w*.27
        for k in range(5):boite(p,'uni',(x+.05*math.sin(k*3+i),1.8+h*(.80-.115*k),.74 if seed%4!=1 else .95-.02*k),(.30-.08*(k%2),h*.055,.08),(92,90,96),.01)
    boule(p,'herbe',(w*.4,1.9,.9),.6,(214,232,160),1,(1,.4,.8))
    if g.uniform()<.7:
        for s in(-1,1):tour(p,'uni',[(.28,1.0),(.36,2.0)],(92,120,132),8,(s*(w/2+.5),0,1.2));[boule(p,'uni',(s*(w/2+.5)+.3*math.cos(k*2),2.5+.3*k,1.2+.3*math.sin(k*2)),.32,[(246,240,232),(236,110,120),(250,214,96)][(seed+k)%3],1) for k in range(3)]
    tour(p,'uni',[(.5,1.0),(.6,1.5)],(120,110,104),10,(0,0,1.5));[cyl(p,'uni',(k*.18,1.4,1.5),(k*.3,2.6,1.5),.04,None,(150,70,56),4) for k in(-1,0,1)]
def flamme_memoire(p):
    """the stone that holds a flame: the only bright thing here"""
    c=pierre
    for i,(r,y) in enumerate(((9,0),(7.2,1.0),(5.4,2.0))):cyl(p,'uni',(0,y,0),(0,y+1.0,0),r,None,c,8)
    P=[]
    for s in(-1,1):plaque(p,'uni',[(s*.6,3),(s*3.6,3),(s*4.3,8),(s*3.4,13),(s*1.4,18),(s*2.3,12.5),(s*2.5,8),(s*1.6,5)],2.2,c)
    for (h,r,cc) in((6.2,1.5,(255,132,48)),(4.4,1.05,(255,196,84)),(2.6,.6,(255,240,170))):tour(p,'uni:Neon',[(r*.6,4.6),(r,5.8),(r*.6,4.6+h*.6),(.03,4.6+h)],cc,10,bosse=lambda a,y:1+.16*math.sin(a*3+y))
def erable(p,seed=2):
    tuyau(p,'ecorce',[(0,-1,0),(.4,3,.2),(-1.2,8,0),(1.6,14,.6),(.6,19,0)],[2.4,1.6,1.35,1.0,.6],(214,200,200),12)
    for a in(.4,2.4,4.4):tuyau(p,'ecorce',[(0,9,0),(4.2*math.cos(a),13.4,4.2*math.sin(a)),(8*math.cos(a),16,8*math.sin(a))],[.85,.55,.25],(214,200,200),7)
    g=R(seed);S=[(0,22,0,7)]+[(8.4*math.cos(i*1.05),17.6+1.6*math.sin(i*2.3),8.4*math.sin(i*1.05),5.0) for i in range(6)]
    for i,(x,y,z,s) in enumerate(S):
        boule(p,'uni',(x,y,z),s,lambda q,n,y=y:lerp((122,34,36),(226,84,46),min(1,max(0,.35*(q.y+y-13)/14+.6*(n.y*.5+.5)))),3,(1,.55,1),.42,1.8,seed+i);feuilles(p,'uni',(x,y,z),s*1.02,(1,.55,1),330,lambda q,n:lerp((168,44,38),(248,140,62),math.sin(q.x*3+q.z*5)*.5+.5),.95,seed+i*3,-.8)
# ------------------------------------------------------------- les commerces
def auvent(p,w=16,d=6,col=ROUGE,col2=LIN,h=9.5):
    n=int(w/2)
    for i in range(n):
        x0=-w/2+w*i/n;x1=x0+w/n;drap(p,'uni',lambda u,v,x0=x0,x1=x1:(x0+(x1-x0)*u,h+1.6-2.8*v-.0-(.7*math.sin(u*math.pi) if v>.95 else 0),d*v),3,5,col if i%2==0 else col2,.12)
    for s in(-1,1):cyl(p,'bois_sombre',(s*w/2,h+1.5,0),(s*w/2,h-1.0,d),.18,None,W,6);cyl(p,'bois_sombre',(s*w/2,h-5,.2),(s*w/2,h-1.1,d-.4),.16,None,W,6)
    cyl(p,'bois_sombre',(-w/2,h-1.15,d-.1),(w/2,h-1.15,d-.1),.2,None,W,6)
def bol(p,s=1):
    """the ramen bowl over the counter, its noodles lifted by two sticks"""
    p.push(Matrix.Scale(s,4));tour(p,'uni',[(2.0,0),(2.2,.5),(3.6,1.6),(4.9,3.5),(5.3,5.2),(5.0,5.2),(4.5,4.7)],lambda q,n:LIN if q.y>4.5 else (ROUGE if 3.5<q.y<=4.5 else (40,44,62)),24);cyl(p,'uni',(0,4.4,0),(0,4.7,0),4.7,None,(226,164,82),24)
    for i in range(16):
        a=i*.72;r=1.2+2.2*((i*37)%10)/10;P=[(r*math.cos(a+t*1.9),4.75+.3*math.sin(t*3.1),r*math.sin(a+t*1.9)) for t in np.linspace(0,1,8)];tuyau(p,'uni',P,.24,(250,222,142),5)
    for k in range(7):x=-.9+.3*k;tuyau(p,'uni',[(1.6+x*.6,4.6,.3*math.sin(k)),(1.3+x*.8,7.4,.2),(1.4+x*.5,10.0,0),(1.7+x*.5,10.3,-.6),(1.8+x*.5,8.6,-1.0)],.22,(250,222,142),5)
    for z in(-.45,.45):cyl(p,'bois_laque',(-1.0,10.4,z),(11.5,13.6,z*2.4),.22,.36,(196,66,48),6)
    for (x,z,r) in((-2.6,1.6,1.25),(-1.2,2.9,1.05)):cyl(p,'uni',(x,4.8,z),(x,5.15,z),r,None,(250,246,240),16);boule(p,'uni',(x,5.2,z),r*.36,(236,120,130),1,(1,.4,1))
    boule(p,'uni',(-2.5,5.2,-1.6),1.5,(250,246,236),2,(1,.55,1.15));boule(p,'uni',(-2.5,5.75,-1.6),.75,(250,176,60),2,(1,.5,1));plaque(p,'uni',[(-1.6,0),(1.6,0),(1.6,3.6),(-1.6,3.6)],.15,(38,66,52),T(.3,4.4,-3.4)@RX(-14));p.pop()
def ramen_devant(p):
    noren(p,20,4.6,11.4,3.6,ROUGE,5,None,bord=LIN);p.push(T(0,9.3,4.4));
    p.pop();boite(p,'bois_miel',(0,3.9,2.6),(20,.6,3.0));boite(p,'bois_sombre',(0,1.9,2.0),(20,3.6,.5))
    for i in range(5):x=-8+4*i;cyl(p,'bois_sombre',(x,0,6),(x,2.4,6),.35,None,W,8);cyl(p,'uni',(x,2.4,6),(x,2.9,6),1.15,None,ROUGE,14)
    for x in(-11.6,11.6):lampion(p,(x,9.0,4.4),1.7)
    for (x,c) in((-5,(60,70,96)),(3,ROUGE)):p.push(T(x,4.2,2.8));tour(p,'uni',[(.5,0),(1.1,.8),(1.15,1.0),(.9,.9)],c,12);boule(p,'uni',(0,.85,0),.85,(240,206,130),1,(1,.4,1));p.pop()
def brochette(p,s=1):
    p.push(Matrix.Scale(s,4));cyl(p,'bois_clair',(0,-3,0),(0,14.4,0),.28,.2,W,8)
    for y,c in((3.2,(236,150,160)),(7.0,(250,244,228)),(10.8,(150,186,104))):boule(p,'uni',(0,y,0),2.05,lambda q,n,c=c:tuple(v*(.80+.20*(n.y*.5+.5)) for v in c),3,(1,.95,1),.03)
    p.pop()
def grill(p):
    """the grill house: a big flame over the door, a hood that smokes"""
    disque(p,'uni',(0,6,0),5.0,.8,NOIR,28);disque(p,'uni',(0,6,.35),4.5,.8,LIN,28);p.push(T(0,6.1,1.0)@Matrix.Scale(1.45,4));s_flamme(p,(0,0,0));p.pop()
    for a in(-24,24):p.push(T(0,6,-.6)@RZ(a));cyl(p,'bois_clair',(0,-7.6,0),(0,7.6,0),.22,None,W,6);[boite(p,'uni',(0,y,0),(1.7,1.5,1.0),(136,66,44) if k%2==0 else (120,160,84),.3) for k,y in enumerate((5.0,6.6,-5.2,-6.7))];p.pop()
def fleurs_devant(p):
    for i,(y,z) in enumerate(((.9,5.4),(2.3,3.7),(3.8,2.0))):
        boite(p,'bois_miel',(0,y-.3,z),(19,.4,1.9));boite(p,'bois_sombre',(-9,y/2-.2,z),(.4,y,.4));boite(p,'bois_sombre',(9,y/2-.2,z),(.4,y,.4))
        for k in range(8):pot(p,(-8+k*2.28,y-.1,z),.55,'fleur',i*5+k*3)
    g=R(4)
    for x in(-7.5,0,7.5):
        cyl(p,'uni',(x,11.8,3),(x,9.6,3),.06,None,NOIR,4);tour(p,'uni',[(.7,8.6),(1.3,9.4),(1.2,9.5)],(140,92,58),10,(x,0,3))
        for k in range(16):a=k*.8;r=1.2*math.sqrt((k+1)/16);boule(p,'uni',(x+r*math.cos(a),9.9-.05*k+g.uniform(-.2,.4),3+r*math.sin(a)),.46,[(206,120,200),(250,206,220),(168,150,226)][k%3],1,(1,.75,1))
        for k in range(5):a=k*1.26;P=[(x+1.3*math.cos(a),9.5,3+1.3*math.sin(a)),(x+1.8*math.cos(a),8.6,3+1.8*math.sin(a)),(x+1.8*math.cos(a),7.2-k*.3,3+1.8*math.sin(a))];tuyau(p,'uni',P,.09,(92,146,70),4)
def enseigne_kunai(p):
    boite(p,'bois_sombre',(0,9,-.3),(1.0,1.0,5.6));cyl(p,'uni',(0,8.6,2.2),(0,7.4,2.2),.09,None,NOIR,4);p.push(T(0,3.0,2.2)@RY(90));kunai(p,'uni',(0,0,0),9.5,.7,(120,130,146),180,ROUGE);p.pop()
def enseigne_fil(p):
    boite(p,'bois_sombre',(0,9,-.3),(1.0,1.0,5.6));p.push(T(0,4.6,2.2)@RY(90));cyl(p,'bois_miel',(0,-2.2,0),(0,-1.6,0),2.0,None,W,16);cyl(p,'bois_miel',(0,1.6,0),(0,2.2,0),2.0,None,W,16);[tour(p,'uni',[(1.35,y),(1.6,y+.2),(1.35,y+.4)],ROUGE,14) for y in np.linspace(-1.6,1.2,8)]
    p.push(RZ(28));cyl(p,'uni',(0,-4.4,1.7),(0,4.4,1.7),.10,.2,(196,200,210),6);p.pop();cyl(p,'uni',(0,2.2,0),(0,4.0,0),.09,None,NOIR,4);p.pop()
# ------------------------------------------------------------- la vie des rues
def caisses(p,seed=1):
    g=R(seed);F=[(214,92,60),(240,176,72),(120,160,74),(150,74,110),(236,220,180)]
    for i,(x,y,z,a) in enumerate(((0,0,0,6),(4.2,0,.4,-8),(1.9,2.4,.1,14))):
        p.push(T(x,y,z)@RY(a))
        for s in(-1,1):[boite(p,'bois_miel',(0,.5+.75*k,s*1.55),(3.7,.55,.25)) for k in range(3)];[boite(p,'bois_miel',(s*1.8,.5+.75*k,0),(.25,.55,3.0)) for k in range(3)]
        boite(p,'bois_sombre',(0,.15,0),(3.7,.3,3.2));c=F[(i+seed)%5]
        for k in range(13):boule(p,'uni',(g.uniform(-1.3,1.3),2.0+g.uniform(0,.5),g.uniform(-1.1,1.1)),g.uniform(.45,.62),c,1,(1,.9,1))
        p.pop()
    tour(p,'uni',[(1.2,0),(1.5,1.0),(1.3,2.0),(.9,2.4),(1.1,2.8)],(196,170,118),10,(-3.6,0,.8))
def tonneaux(p):
    for (x,y,z) in((0,0,0),(3.7,0,.3),(1.7,4.0,.1)):
        tour(p,'bois_miel',[(1.45,y),(1.8,y+1.1),(1.85,y+2.0),(1.8,y+2.9),(1.45,y+4)],W,14,(x,0,z))
        for k in(.6,3.4):tour(p,'uni',[(1.68,y+k-.18),(1.78,y+k),(1.68,y+k+.18)],(196,160,96),14,(x,0,z))
    croix_corde=None;disque(p,'uni',(0,2.0,1.95),1.0,.12,LIN,16);feuille(p,'uni',(0,2.0,2.05),1.4,.1,ROUGE)
def charrette(p):
    boite(p,'bois_miel',(0,3.0,0),(9,.5,5));[boite(p,'bois_miel',(0,3.9,s*2.5),(9,1.4,.35)) for s in(-1,1)];boite(p,'bois_miel',(-4.5,3.9,0),(.35,1.4,5))
    for s in(-1,1):
        z=s*3.1;[cyl(p,'bois_sombre',(-.8,2.4,z),(-.8+2.2*math.cos(a),2.4+2.2*math.sin(a),z),.16,None,W,5) for a in np.linspace(0,2*math.pi,9)[:-1]];P=[(-.8+2.3*math.cos(a),2.4+2.3*math.sin(a),z) for a in np.linspace(0,2*math.pi,21)];tuyau(p,'bois_sombre',P,.3,W,6,False);cyl(p,'bois_sombre',(-.8,2.4,z-.4),(-.8,2.4,z+.4),.5,None,W,8);cyl(p,'bois_miel',(4,3,s*1.8),(10.5,3.6,s*1.6),.24,None,W,6)
    g=R(3)
    for k in range(6):x=-3+k*1.35;tour(p,'uni',[(1.2,0),(1.45,.9),(1.2,1.9),(.5,2.4),(.75,2.8)],(206,184,134) if k%2 else (176,150,104),9,(x,3.2,(-1)**k*1.1))
def linge_rue(p):linge(p,26,.1,'habits',5)
def corde_linge(p,L=34,seed=5):
    g=R(seed);P=[(-L/2+L*t,-2.2*4*t*(1-t),0) for t in np.linspace(0,1,16)];tuyau(p,'uni',P,.09,(222,210,180),4);x=-L/2+3
    while x<L/2-4:
        t=(x+1.6+L/2)/L;y0=-8.8*t*(1-t)-.1;k=g.randint(3);c=[ROUGE,BLEU,VERT,LIN,OCRE,(120,92,132),(236,240,240)][g.randint(7)];a=g.uniform(.3,.9)
        if k==0:                                                    # a tunic, arms out
            plaque(p,'uni',[(x+.7,y0),(x+2.7,y0),(x+4.0,y0-.6),(x+3.7,y0-1.8),(x+2.8,y0-1.4),(x+2.9,y0-4.4),(x+.5,y0-4.4),(x+.6,y0-1.4),(x-.3,y0-1.8),(x-.6,y0-.6)],.22,c);w=3.6
        elif k==1:w=3.0;drap(p,'uni',lambda u,v,x=x,y0=y0:(x+w*u,y0-3.8*v,a*math.sin(v*2.6+u*3)*v),5,5,c)
        else:plaque(p,'uni',[(x,y0),(x+2.4,y0),(x+2.7,y0-4.6),(x+1.5,y0-4.6),(x+1.2,y0-1.8),(x+.9,y0-4.6),(x-.3,y0-4.6)],.22,c);w=2.8
        x+=w+g.uniform(.9,2.0)
def parasol(p):
    cyl(p,'bois_sombre',(0,0,0),(0,12,0),.28,None,W,8);n=16;m=bmesh.new();c=m.verts.new((0,13,0));R1=[m.verts.new((3.4*math.cos(i/n*6.2832),12.3,3.4*math.sin(i/n*6.2832))) for i in range(n)];R2=[m.verts.new((7.2*math.cos(i/n*6.2832),10.2-(.35 if i%2 else 0),7.2*math.sin(i/n*6.2832))) for i in range(n)]
    for i in range(n):m.faces.new((c,R1[(i+1)%n],R1[i]));m.faces.new((R1[i],R1[(i+1)%n],R2[(i+1)%n],R2[i]))
    bmesh.ops.recalc_face_normals(m,faces=m.faces);bmesh.ops.solidify(m,geom=m.faces[:],thickness=.14);p.add('uni',m,lambda q,nn:LIN if 2.6<math.hypot(q.x,q.z)<3.5 else tuple(v*(1 if nn.y>0 else .7) for v in ROUGE))
    for s in(-1,1):boite(p,'bois_miel',(0,2.4,s*4.2),(9,.5,2.4));[boite(p,'bois_sombre',(x,1.1,s*4.2),(.5,2.2,2.0)) for x in(-3.6,3.6)];boite(p,'uni',(0,2.72,s*4.2),(5.6,.18,2.4),ROUGE,.03)
    tour(p,'uni',[(.5,0),(.75,.4),(.8,.9),(.6,.9)],(92,120,132),10,(1.4,2.8,4.2));p.push(T(-1.2,2.8,4.2)@Matrix.Scale(.13,4)@RZ(-70));brochette(p);p.pop()
def chat(p,col=(238,170,92)):
    boule(p,'uni',(0,1.0,0),1.15,col,2,(1.55,.8,.95));boule(p,'uni',(1.6,1.75,.2),.72,col,2);[plaque(p,'uni',[(-.24,0),(.24,0),(0,.55)],.2,col,T(1.6+s*.36,2.3,.2)) for s in(-1,1)];tuyau(p,'uni',[(-1.6,.9,0),(-2.5,.6,.5),(-2.7,.0,.9),(-2.4,-.9,1.0)],[.28,.24,.2,.14],col,6);boule(p,'uni',(1.95,1.62,.72),.2,(250,240,224),1);[tuyau(p,'uni',[(1.42+k*.36,1.86,.86),(1.52+k*.36,1.8,.9),(1.62+k*.36,1.86,.86)],.045,NOIR,4) for k in(0,1)]
def lierre(p,w=12,h=16,seed=1,fleur=None):
    """a climbing plant, flat on a wall"""
    g=R(seed)
    for i in range(6):
        x=g.uniform(-w/2,w/2);P=[(x+1.6*math.sin(t*4+i)*t,h*t*g.uniform(.6,1.0),.3) for t in np.linspace(0,1,9)];tuyau(p,'uni',P,[.22*(1-.6*t) for t in np.linspace(0,1,9)],(108,82,60),5)
    m=bmesh.new()
    for _ in range(620):
        u=g.normal(0,.27);y=h*abs(g.beta(1.3,1.5));x=max(-w/2,min(w/2,u*w));L=g.uniform(.8,1.5);a=g.uniform(-2.4,-.7);o=Vector((x,y,g.uniform(.25,.8)));t=Vector((math.cos(a),math.sin(a),.25)).normalized();b=Vector((-t.y,t.x,.1));m.faces.new([m.verts.new(o),m.verts.new(o+t*L*.4+b*L*.34),m.verts.new(o+t*L),m.verts.new(o+t*L*.4-b*L*.34)])
    p.add('uni',m,lambda q,n:lerp((44,96,50),(148,192,86),min(1,max(0,.42+.55*noise.noise(Vector((q.x*3.7,q.y*3.7,1)))+.35*(q.y/h-.4)))))
    if fleur:
        for _ in range(26):boule(p,'uni',(g.normal(0,.25)*w,h*g.uniform(.1,.9),.95),.42,fleur,1,(1,1,.6))
def pin(p,seed=4):
    """a tended pine leaning over a wall"""
    tuyau(p,'ecorce',[(0,-1,0),(.6,5,.6),(-1.4,10,2.0),(1.2,15,4.6),(4.2,18.4,7.4)],[1.6,1.25,1.05,.85,.45],(230,196,176),10)
    for i,(x,y,z,s) in enumerate(((4.6,19.6,7.8,5.0),(-3.6,13.2,3.4,4.2),(6.6,15.0,5.0,3.8),(-1.0,17.8,7.6,3.8))):
        tuyau(p,'ecorce',[(0,y-4,z*.5),(x*.6,y-1.6,z*.8),(x,y-.4,z)],[.6,.42,.2],(230,196,176),6);boule(p,'feuillage_sombre',(x,y,z),s,vert((120,150,130),(226,246,196),-2,2),2,(1.15,.30,1),.25,1.6,i);feuilles(p,'uni',(x,y,z),s,(1.15,.34,1),150,lambda q,n:lerp((40,88,62),(112,164,92),min(1,max(0,q.y/1.4+.5))),1.1,i,-.3)
def panneau(p):
    """the missions' board, papers pinned under a little roof"""
    for s in(-1,1):cyl(p,'bois_sombre',(s*6,0,0),(s*6,11,0),.5,.45,W,8)
    boite(p,'bois_miel',(0,6.2,0),(12.6,6.6,.6));toit(p,'tuile_verte',13,3.2,2.2,10.6,1.4,W,.4);g=R(2)
    for i in range(9):x=-4.8+(i%5)*2.4+g.uniform(-.3,.3);y=7.6 if i<5 else 4.7;p.push(T(x,y,.42+i*.01)@RZ(g.uniform(-8,8)));boite(p,'uni',(0,0,0),(1.7,2.3,.08),LIN if i%3 else (236,206,150),.01);[boite(p,'uni',(-.1,.6-.4*k,.06),(1.1-.25*(k%2),.1,.04),(110,96,92),.005) for k in range(4)];boule(p,'uni',(0,.95,.12),.14,ROUGE,1);p.pop()
def drapeau(p,col=ROUGE):nobori(p,34,col,3,lambda p,c:feuille(p,'uni',c,4.2,.2,LIN))
def chiens(p):
    """kennels, bowls and a gnawed bone"""
    for i,x in enumerate((0,8.4)):p.push(T(x,0,0));boite(p,'bois_miel',(0,2.4,0),(5.6,4.8,6));disque(p,'uni',(0,2.5,3.05),1.7,.12,(44,36,38),18);toit(p,'toit_planches',5.8,6.2,2.6,4.8,.8,W,.2);p.push(T(0,5.9,3.7)@Matrix.Scale(.34,4));s_patte(p,(0,0,0),LIN);p.pop();tour(p,'uni',[(1.2,0),(.95,.8),(.8,.8),(.8,.3)],BLEU if i else ROUGE,12,(3.4,0,5));p.pop()
def marmite(p):
    """a pot as wide as a man is tall, over its fire"""
    for i in range(3):a=i*2.094+.5;cyl(p,'uni',(4.6*math.cos(a),0,4.6*math.sin(a)),(.4*math.cos(a),12,.4*math.sin(a)),.3,.24,NOIR,6)
    cyl(p,'uni',(0,12,0),(0,8.2,0),.1,None,NOIR,4);tour(p,'uni',[(.8,1.8),(3.0,2.5),(4.1,4.4),(4.0,6.2),(3.5,7.0),(4.0,7.5),(3.6,7.5)],(66,62,70),20);cyl(p,'uni',(0,6.8,0),(0,7.1,0),3.5,None,(226,150,76),18);[boule(p,'uni',(2*math.cos(k*1.3),7.2,2*math.sin(k*1.3)),.6,[(240,120,70),(250,240,220),(130,170,80)][k%3],1,(1,.6,1)) for k in range(6)]
    [tour(p,'uni:Neon',[(.8,.2),(1.0,.8),(.4,1.9),(.02,2.6)],c,8,(math.cos(k*2.1)*1.3,0,math.sin(k*2.1)*1.3)) for k,c in enumerate(((255,120,40),(255,180,70),(255,140,50)))];[cyl(p,'ecorce',(2.8*math.cos(k*1.05),.3,2.8*math.sin(k*1.05)),(0,.5,0),.42,.3,(140,110,96),6) for k in range(6)]
def ruches(p):
    for i,(x,h) in enumerate(((0,1),(4.6,1.25),(9.0,.95))):[tour(p,'uni',[(1.9*h*k0,1.6+y),(2.05*h*k0,1.6+y+.45),(1.9*h*k0,1.6+y+.9)],(222,176,92) if k%2 else (204,154,74),14,(x,0,0)) for k,(k0,y) in enumerate(((1,0),(1.05,.9),(.95,1.8),(.74,2.7),(.42,3.5)))];boite(p,'bois_sombre',(x,.8,0),(4.6,1.6,4.0));disque(p,'uni',(x,2.4,2.0*h),.55,.2,NOIR,12)
def ponton(p):
    for i in range(12):boite(p,'bois_miel',(0,1.5,1.2+i*2.0),(9,.5,1.7),W,.08,RY((i*37%5)-2))
    for z in(2,12,23):[cyl(p,'bois_sombre',(s*4.4,-3,z),(s*4.4,3.6 if z>20 else 2.2,z),.5,None,W,8) for s in(-1,1)]
    lampion(p,(4.4,6.2,23),1.0);cyl(p,'bois_sombre',(4.4,3.4,23),(4.4,8.6,23),.22,None,W,6);seau(p,(-2.6,1.75,20));cyl(p,'bois_clair',(-3.6,1.8,16),(-6.5,7.5,27),.12,.06,W,5)
def barque(p):
    m=bmesh.new();rows=[]
    for i in range(13):
        t=i/12*2-1;w=2.6*(1-abs(t)**2.6)+.25;y=1.5+1.5*abs(t)**3;rows.append([m.verts.new((-w,y,t*9)),m.verts.new((-w*.72,.1+1.1*abs(t)**3,t*8.6)),m.verts.new((w*.72,.1+1.1*abs(t)**3,t*8.6)),m.verts.new((w,y,t*9))])
    for A,B in zip(rows,rows[1:]):
        for k in range(3):m.faces.new((A[k],B[k],B[k+1],A[k+1]))
    bmesh.ops.solidify(m,geom=m.faces[:],thickness=.25);bmesh.ops.recalc_face_normals(m,faces=m.faces);p.add('bois_miel',m,W)
    for z in(-3.4,2.6):boite(p,'bois_sombre',(0,1.2,z),(4.2,.3,1.3))
    cyl(p,'bois_clair',(-1.4,1.6,-5),(3.6,2.2,6),.14,None,W,6);lampion(p,(0,5.0,7.6),.8);tuyau(p,'bois_sombre',[(0,1.6,8.4),(0,5.6,9.0),(0,6.3,7.6)],.16,W,6)
def nenuphars(p):
    g=R(6)
    for i in range(16):
        x,z=g.uniform(-9,9,2);r=g.uniform(1.0,2.1);a=g.uniform(0,6);plaque(p,'uni',[(0,0)]+[(r*math.cos(a+t),r*math.sin(a+t)) for t in np.linspace(.3,6.0,14)],.12,lerp((70,132,74),(128,178,86),g.uniform()),T(x,.1+.02*i%3,z)@RX(-90))
        if i%3==0:[feuille(p,'uni',(x+.55*math.cos(k*1.05),.75,z+.55*math.sin(k*1.05)),1.3,.2,(248,204,220),0) for k in range(6)];boule(p,'uni',(x,.6,z),.42,OCRE,1)
def teintures(p):
    """dyed cloths drying over the river: the craftsmen's quarter"""
    for x in(-13,0,13):
        for z in(-1.6,1.6):cyl(p,'bois_clair',(x,0,z*1.5),(x,23,z*.4),.42,.32,W,8)
    for y in(22,13.5):cyl(p,'bois_clair',(-15,y,0),(15,y,0),.36,None,W,8)
    for i,(x,c,c2) in enumerate(((-10.6,BLEU,LIN),(-7.6,(92,136,176),None),(-4.4,LIN,BLEU),(3.0,ROUGE,LIN),(6.0,(222,120,84),None),(9.4,(120,72,120),LIN))):
        H=[17,15,18,17,14,18][i];a=.5+.2*i
        def cc(q,c=c,c2=c2,H=H):
            t=(22-q.y)/H;return (c2 if c2 and (abs(t-.72)<.07 or abs(t-.88)<.03) else tuple(v*(1-.12*t) for v in c))
        drap(p,'uni',lambda u,v,x=x,H=H,a=a:(x-1.3+2.7*u,22-H*v,1.3*math.sin(v*2.4+u*1.2+a)*v+.4),5,26,cc,.12)
    for x in(-18,18.5):p.push(T(x,0,2));tour(p,'bois_miel',[(2.2,0),(2.6,3.4),(2.3,3.4),(2.2,2.9)],W,14);cyl(p,'uni',(0,2.7,0),(0,2.95,0),2.3,None,BLEU if x<0 else ROUGE,16);cyl(p,'bois_clair',(-.6,2.6,0),(1.8,6.4,.6),.16,None,W,6);p.pop()
def mur_fissure(p):pass
