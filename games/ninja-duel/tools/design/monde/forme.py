"""Les formes de base du kit d'environnement (DESIGN 27/12), dans Blender (bpy 5.3).
   Une piece = {matiere: bmesh}. Axes du jeu : x, y en haut, +z = la facade. 1 unite = 1 stud."""
import bpy,bmesh,math,numpy as np
from mathutils import Vector,Matrix,noise
R=np.random.RandomState
def lerp(a,b,t):return tuple(a[i]+(b[i]-a[i])*t for i in range(3))
class Piece:
    def __init__(s,nom):s.nom=nom;s.bm={};s.M=[Matrix()]
    def push(s,m):s.M.append(s.M[-1]@m)
    def pop(s):s.M.pop()
    def get(s,mat):
        if mat not in s.bm:
            b=bmesh.new();b.loops.layers.color.new('c');s.bm[mat]=b
        return s.bm[mat]
    def add(s,mat,src,col,local=None):
        """src: a bmesh, freed here; col: a colour (0-255) or f(position,normal)->colour"""
        src.normal_update();b=s.get(mat);L=b.loops.layers.color['c'];M=s.M[-1]@(local or Matrix());vs=[b.verts.new(M@v.co) for v in src.verts];src.verts.index_update()
        flip=M.determinant()<0
        for f in src.faces:
            q=[vs[v.index] for v in f.verts];cs=[(col(v.co,v.normal) if callable(col) else col) for v in f.verts]
            if flip:q=q[::-1];cs=cs[::-1]
            try:nf=b.faces.new(q)
            except ValueError:continue
            for l,c in zip(nf.loops,cs):l[L]=(c[0]/255,c[1]/255,c[2]/255,1)
        src.free()
def T(x=0,y=0,z=0):return Matrix.Translation((x,y,z))
def RX(d):return Matrix.Rotation(math.radians(d),4,'X')
def RY(d):return Matrix.Rotation(math.radians(d),4,'Y')
def RZ(d):return Matrix.Rotation(math.radians(d),4,'Z')
W=(255,255,255)
def sh(col,k=.72,h=None):
    """a colour a little darker at the foot"""
    def f(p,n):
        t=1 if h is None else min(1,max(0,p.y/h));q=k+(1-k)*t;return tuple(c*q for c in col)
    return f
def boite(p,mat,c,t,col=W,b=.12,rot=None):
    m=bmesh.new();bmesh.ops.create_cube(m,size=1);bmesh.ops.scale(m,vec=t,verts=m.verts)
    if b:bmesh.ops.bevel(m,geom=m.edges[:],offset=min(b,min(t)*.3),segments=1,affect='EDGES',profile=.5)
    p.add(mat,m,col,T(*c)@(rot or Matrix()))
def cyl(p,mat,a,b,r0,r1=None,col=W,n=12,cap=True):
    a,b=Vector(a),Vector(b);d=b-a;r1=r0 if r1 is None else r1;m=bmesh.new()
    bmesh.ops.create_cone(m,cap_ends=cap,segments=n,radius1=r0,radius2=r1,depth=d.length)
    p.add(mat,m,col,Matrix.Translation((a+b)/2)@d.to_track_quat('Z','Y').to_matrix().to_4x4())
def boule(p,mat,c,r,col=W,sub=2,e=(1,1,1),amp=0,f=.6,seed=0,rot=None):
    m=bmesh.new();bmesh.ops.create_icosphere(m,subdivisions=sub,radius=1)
    for v in m.verts:
        k=1+amp*noise.noise(v.co*f*2+Vector((seed*7.3,seed*3.1,seed)))
        v.co=Vector((v.co.x*r*e[0]*k,v.co.y*r*e[1]*k,v.co.z*r*e[2]*k))
    p.add(mat,m,col,T(*c)@(rot or Matrix()))
def tour(p,mat,prof,col=W,n=16,at=(0,0,0),bosse=None):
    """a lathe: prof=[(rayon,y)...]"""
    m=bmesh.new();rows=[]
    for r,y in prof:
        row=[]
        for i in range(n):
            a=2*math.pi*i/n;q=bosse(a,y) if bosse else 1;row.append(m.verts.new((r*q*math.cos(a),y,-r*q*math.sin(a))))
        rows.append(row)
    for A,B in zip(rows,rows[1:]):
        for i in range(n):m.faces.new((A[i],A[(i+1)%n],B[(i+1)%n],B[i]))
    if prof[0][0]>.02:m.faces.new(rows[0][::-1])
    if prof[-1][0]>.02:m.faces.new(rows[-1])
    p.add(mat,m,col,T(*at))
def tuyau(p,mat,P,rad,col=W,n=7,cap=True):
    """a tube along points"""
    P=[Vector(q) for q in P];m=bmesh.new();rows=[];up=Vector((0,1,0))
    for i,q in enumerate(P):
        d=(P[min(i+1,len(P)-1)]-P[max(i-1,0)]).normalized();s=d.cross(up)
        if s.length<1e-3:s=d.cross(Vector((1,0,0)))
        s.normalize();u=s.cross(d).normalized();r=rad[i] if hasattr(rad,'__len__') else rad
        rows.append([m.verts.new(q+(s*math.cos(2*math.pi*k/n)+u*math.sin(2*math.pi*k/n))*r) for k in range(n)])
    for A,B in zip(rows,rows[1:]):
        for k in range(n):m.faces.new((A[k],B[k],B[(k+1)%n],A[(k+1)%n]))
    if cap:m.faces.new(rows[0]);m.faces.new(rows[-1][::-1])
    bmesh.ops.recalc_face_normals(m,faces=m.faces);p.add(mat,m,col)
def plaque(p,mat,pts,ep,col=W,at=None):
    """an outline (x,y), extruded along z by ep, its face at +ep/2"""
    from mathutils.geometry import tessellate_polygon
    n=len(pts);s=sum(pts[i][0]*pts[(i+1)%n][1]-pts[(i+1)%n][0]*pts[i][1] for i in range(n));pts=list(pts) if s>0 else list(pts)[::-1]
    m=bmesh.new();a=[m.verts.new((x,y,ep/2)) for x,y in pts];b=[m.verts.new((x,y,-ep/2)) for x,y in pts]
    for t in tessellate_polygon([[Vector((x,y,0)) for x,y in pts]]):
        i,j,k=t;q=(pts[j][0]-pts[i][0])*(pts[k][1]-pts[i][1])-(pts[k][0]-pts[i][0])*(pts[j][1]-pts[i][1])
        if q<0:j,k=k,j
        m.faces.new((a[i],a[j],a[k]));m.faces.new((b[k],b[j],b[i]))
    for i in range(n):m.faces.new((a[i],b[i],b[(i+1)%n],a[(i+1)%n]))
    p.add(mat,m,col,at)
def drap(p,mat,fn,nu,nv,col,ep=.08):
    """a cloth: fn(u,v)->(x,y,z), u and v from 0 to 1; both faces"""
    m=bmesh.new();G=[[m.verts.new(fn(i/nu,j/nv)) for i in range(nu+1)] for j in range(nv+1)]
    for j in range(nv):
        for i in range(nu):m.faces.new((G[j+1][i],G[j+1][i+1],G[j][i+1],G[j][i]))
    r=bmesh.ops.solidify(m,geom=m.faces[:],thickness=ep);bmesh.ops.recalc_face_normals(m,faces=m.faces)
    cc=(lambda q,n:col(q)) if callable(col) else col
    p.add(mat,m,cc)
def toit(p,mat,w,d,h,y,over=1.5,col=W,courbe=.25,bord='bois_sombre',faite=True):
    """a gabled, curved roof, ridge along x"""
    m=bmesh.new();n=6;X=(-w/2-over,w/2+over);rows=[]
    for sd in (-1,1):
        L=[]
        for k in range(n+1):
            u=k/n;z=sd*(d/2+over)*u;yy=y+h*((1-u)**(1+courbe*1.6))+(.5*courbe*2*u**6)
            L.append([m.verts.new((x,yy,z)) for x in X])
        for A,B in zip(L,L[1:]):m.faces.new((A[0],A[1],B[1],B[0]) if sd<0 else (A[1],A[0],B[0],B[1]))
    for f in m.faces:
        f.normal_update()
        if f.normal.y<0:f.normal_flip()
    bmesh.ops.remove_doubles(m,verts=m.verts,dist=1e-3);bmesh.ops.solidify(m,geom=m.faces[:],thickness=-.6);bmesh.ops.recalc_face_normals(m,faces=m.faces);p.add(mat,m,col)
    if faite:
        boite(p,bord,(0,y+h+.35,0),(w+2*over+1,1.0,1.4))
        for s in(-1,1):boite(p,bord,(s*(w/2+over+.3),y+h+.9,0),(1.1,1.8,1.9))
def toit4(p,mat,w,d,h,y,over=2,col=W,courbe=.5,top=0,bord='bois_sombre'):
    """a hipped roof, its corners lifted; top: the share left flat"""
    m=bmesh.new();n=5;rows=[]
    for k in range(n+1):
        u=k/n;s=top+(1-top)*u;ww,dd=(w/2+over)*s,(d/2+over)*s;yy=y+h*(1-u)**(1+courbe)
        c=[(-ww,-dd),(0,-dd),(ww,-dd),(ww,0),(ww,dd),(0,dd),(-ww,dd),(-ww,0)];rows.append([m.verts.new((a,yy+(.9*courbe*2*u**4 if i%2==0 else 0),b)) for i,(a,b) in enumerate(c)])
    for A,B in zip(rows,rows[1:]):
        for i in range(8):m.faces.new((A[i],A[(i+1)%8],B[(i+1)%8],B[i]))
    if top>.02:m.faces.new(rows[0])
    bmesh.ops.remove_doubles(m,verts=m.verts,dist=1e-3);bmesh.ops.recalc_face_normals(m,faces=m.faces)
    if sum(f.normal.y*f.calc_area() for f in m.faces)<0:bmesh.ops.reverse_faces(m,faces=m.faces)
    bmesh.ops.solidify(m,geom=m.faces[:],thickness=.7);bmesh.ops.recalc_face_normals(m,faces=m.faces);p.add(mat,m,col)
def feuilles(p,mat,c,r,e,n,col,taille=1.4,seed=0,bas=-.35):
    """pointed leaves on a crown's skin: they break the round outline"""
    q=R(seed);m=bmesh.new();cl=m.loops.layers.color.new('k')
    for _ in range(n):
        a=q.uniform(0,2*math.pi);y=q.uniform(bas,1);k=math.sqrt(max(0,1-y*y));d=Vector((k*math.cos(a),y,k*math.sin(a)));o=Vector((d.x*r*e[0],d.y*r*e[1],d.z*r*e[2]))*q.uniform(.94,1.05)
        t=(d+Vector((q.normal(0,.35),q.normal(-.25,.3),q.normal(0,.35)))).normalized();s=t.cross(Vector((q.normal(),q.normal(),q.normal()))).normalized();L=taille*q.uniform(.7,1.4);w=L*.34
        v=[m.verts.new(o-t*L*.2),m.verts.new(o+t*L*.35+s*w),m.verts.new(o+t*L),m.verts.new(o+t*L*.35-s*w)];m.faces.new(v)
    p.add(mat,m,col,T(*c))
def pierre(q,n):k=.60+.40*max(0,n.y*.5+.5);k*=.93+.07*noise.noise(Vector((q.x*1.7,q.y*1.7,q.z*1.7)));return(196*k,192*k,186*k)
def laque(col):return lambda q,n:tuple(c*(.80+.20*(n.y*.5+.5)) for c in col)
# ---------------------------------------------------------------- les signes, a nous
def croix(p,mat,c,s,ep,col):
    a,b=s*.17,s/2;plaque(p,mat,[(-a,-b),(a,-b),(a,-a),(b,-a),(b,a),(a,a),(a,b),(-a,b),(-a,a),(-b,a),(-b,-a),(-a,-a)],ep,col,T(*c))
def disque(p,mat,c,r,ep,col,n=28):plaque(p,mat,[(r*math.cos(2*math.pi*i/n),r*math.sin(2*math.pi*i/n)) for i in range(n)],ep,col,T(*c))
def kunai(p,mat,c,L,ep,col,ang=0,col2=(70,60,60)):
    M=T(*c)@RZ(ang);h=L*.5;plaque(p,mat,[(0,h),(L*.11,L*.12),(L*.035,-L*.02),(-L*.035,-L*.02),(-L*.11,L*.12)],ep,col,M);plaque(p,mat,[(-L*.03,0),(-L*.03,-L*.34),(L*.03,-L*.34),(L*.03,0)],ep*.8,col2,M)
    a=[(L*.07*math.cos(t),-L*.41+L*.07*math.sin(t)) for t in np.linspace(0,2*math.pi,14)[:-1]];plaque(p,mat,a,ep*.8,col2,M)
def feuille(p,mat,c,s,ep,col,ang=0):
    P=[(0,-s/2)]+[(s*.36*math.sin(math.pi*t)**.8,-s/2+s*t) for t in np.linspace(.08,.92,9)]+[(0,s/2)]+[(-s*.36*math.sin(math.pi*t)**.8,-s/2+s*t) for t in np.linspace(.92,.08,9)];plaque(p,mat,P,ep,col,T(*c)@RZ(ang))
def lampion(p,c,s=1,col=(232,96,52)):
    x,y,z=c;tour(p,'uni:Neon',[(.45*s,-.95*s),(.86*s,-.6*s),(1*s,-.2*s),(1*s,.2*s),(.86*s,.6*s),(.45*s,.95*s)],col,12,c)
    cyl(p,'uni',(x,y+.93*s,z),(x,y+1.2*s,z),.5*s,None,(52,40,40),10);cyl(p,'uni',(x,y-1.2*s,z),(x,y-.93*s,z),.5*s,None,(52,40,40),10);cyl(p,'uni',(x,y+1.2*s,z),(x,y+2.*s,z),.06*s,None,(52,40,40),5)
def noren(p,w,h,y,z,col,n=3,signe=None,x=0,bord=None):
    """a door cloth in strips, in a light wind"""
    a=w/n;cyl(p,'bois_sombre',(x-w/2-.8,y+.15,z),(x+w/2+.8,y+.15,z),.28,None,W,8)
    for i in range(n):
        x0=x-w/2+a*i+.08;x1=x0+a-.16;g=R(i+int(w*7));k=g.uniform(.2,.6)
        def f(u,v,x0=x0,x1=x1,k=k):return(x0+(x1-x0)*u,y-h*v,z+k*math.sin(v*2.2+i)*v+.16*math.sin(u*math.pi*2+i)*v)
        drap(p,'uni',f,6,6,(lambda q:tuple(c*(.86+.14*min(1,(q.y-(y-h))/h)) for c in (bord if bord and q.y<y-h+h*.16 else col))))
    if signe:signe(p,(x,y-h*.48,z+.75))
