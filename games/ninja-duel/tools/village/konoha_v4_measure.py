# What a body meets in the village as it stands since 24 and 25/12 (konoha_v4.py's places, the tidied trees,
# the fillings), measured from the repo alone: no FBX, no Studio. (27/12, DEV: the hospital had been rebuilt
# over its duel, a tree planted in the middle of the great crossroads, a grove and a clearing's trunks on two
# starts, and tests/RoundVillage still read the ground of 23/12.) To run again each time the map changes:
#   python3 tools/village/konoha_v4_measure.py        (needs bpy, numpy, cv2; a few seconds)
# Reads   tools/blender/konoha_v4.py (its geometry, rebuilt in memory), src/Shared/KonohaV2.luau (the houses' boxes,
#         the trees and poles where they are), docs/reports/village/konoha-v2-2026-12-23/ (his places' footprints,
#         the plan of his streets and waters, the ground of 23/12 for what stands in his streets)
# Writes  docs/reports/village/konoha-v4-2026-12-24/sol_libre.txt, the format of the first one: 4 studs a cell,
#         a row a line (north first), run lengths: # something stands there between a body's knees and its head,
#         w water, s a street, . open ground, o outside the wall, b an arched bridge
#         toits.json, who and what stands on a landmark's roof: the floor under him and the room round him; and the
#         print of what was measured (konoha_v3.py, konoha_v4.py, KonohaV2.luau): tests/RoundVillage says so when one
#         of them has changed since and this has not been run again
# and prints each duel place of Shared/RoundVillage: how far the first thing stands from its middle, from its two
# starts, from the line between them, from where a rogue waits.
import hashlib,json,math,os,re,subprocess,sys
import numpy as np,cv2
HERE=os.path.dirname(os.path.abspath(__file__));ROOT=os.path.join(HERE,'..','..')
V2=os.path.join(ROOT,'docs','reports','village','konoha-v2-2026-12-23')
V4=os.path.join(ROOT,'docs','reports','village','konoha-v4-2026-12-24')
CZ,Y0,R,CELL,K=-2898,.3,900,4,25/7       # Shared/DistrictKit's v2at; his plan is in metres
LOW,HIGH=1.0,7.5                         # what a body bumps into, over the ground
N=R*2                                    # one stud a pixel
# what stops a body in the landmarks (Server/District.dressV2, group v3)
SOLID=('tuile','tole','toit_planches','enduit','bois','brique','roche','dallage','uni_laque','uni_disque')
solid=lambda n:n.split('__')[1].startswith(SOLID)

def pieces(which):
    """The triangles of a village generator, by piece, in his frame (x east, y north, z up)."""
    out='/tmp/konoha_%s.npz'%which
    code='''import sys,os,numpy as np
sys.path.insert(0,sys.argv[1]);which,out=sys.argv[2],sys.argv[3];sys.argv=[which,"/tmp/konoha_measure"]
import bpy
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
import konoha_v3 as K
if which=="v4":
    import konoha_v4 as V;V.build_all()
else: K.build_all()
res={}
for name,mats in K.OBJ.items():
    for mat,bm in mats.items():
        t=[]
        for f in bm.faces:
            v=[tuple(x.co) for x in f.verts]
            for a in range(1,len(v)-1): t.append((v[0],v[a],v[a+1]))
        if t: res[name+"__"+mat]=np.array(t,np.float32)
np.savez(out,**res)'''
    subprocess.run([sys.executable,'-c',code,os.path.join(ROOT,'tools','blender'),which,out],check=True,stdout=subprocess.DEVNULL)
    return np.load(out)

P=lambda x,y:(x+R,-y+R)
def fill(im,points,v=1): cv2.fillPoly(im,[np.round(np.array(p,float)*16).astype(np.int32) for p in points],v,shift=4)
def draw(im,tris,lo=LOW,hi=HIGH):
    z=tris[:,:,2]
    for t in tris[(z.max(1)>lo)&(z.min(1)<hi)]:
        poly=[tuple(map(float,p)) for p in t]
        for lim,sign in ((lo,1),(hi,-1)):
            out=[]
            for i,a in enumerate(poly):
                b=poly[(i+1)%len(poly)];da,db=(a[2]-lim)*sign,(b[2]-lim)*sign
                if da>=0: out.append(a)
                if (da>=0)!=(db>=0): k=da/(da-db);out.append(tuple(a[j]+(b[j]-a[j])*k for j in range(3)))
            poly=out
            if not poly: break
        if len(poly)<2: continue
        q=np.round(np.array([P(p[0],p[1]) for p in poly])*16).astype(np.int32)
        cv2.fillConvexPoly(im,q,1,lineType=8,shift=4);cv2.polylines(im,[q],True,1,1,shift=4)

def village():
    src=open(os.path.join(ROOT,'src','Shared','KonohaV2.luau'),encoding='utf-8').read()
    def rows(name):
        i=src.index('V.'+name+'={');j=src.index('\n',i) if name=='clear' else src.index('\nV.',i)
        return [[x.strip().strip('"') for x in r.split(',')] for r in re.findall(r'\{([^{}]+)\}',src[i:j])]
    clear=set(rows('clear')[0])
    houses=[(r[15],[float(x) for x in r[:15]]) for r in rows('houses') if len(r)>=16]
    placed=[(r[0],[float(x) for x in r[1:13]],float(r[13]) if len(r)>13 else 1.) for r in rows('placements') if len(r)>=13]
    return [h for h in houses if h[0] not in clear],[h for h in houses if h[0] in clear],placed
def box(im,f):
    c=np.array([f[0],-f[2]]);ax=np.array([f[3],-f[9]]);az=np.array([f[5],-f[11]])
    fill(im,[[P(*(c+ax*sx*f[12]/2+az*sz*f[14]/2)) for sx,sz in ((-1,-1),(1,-1),(1,1),(-1,1))]])
TRUNK={'arbre':1.25,'poteau':.5}         # (the lanterns hang 17 over the street)

def measure():
    new,before=pieces('v4'),pieces('v3');houses,gone,placed=village()
    man=json.load(open(os.path.join(V2,'manifest.json')));plan=json.load(open(os.path.join(V2,'konoha_plan.json')))
    L=lambda:np.zeros((N,N),np.uint8)
    stands=L();bridge=L()
    for n in new.files:
        if n.startswith('pont_'):
            for t in new[n]: cv2.fillConvexPoly(bridge,np.round(np.array([P(float(p[0]),float(p[1])) for p in t])*16).astype(np.int32),1,shift=4)
        elif solid(n): draw(stands,new[n])
    for _,f in houses: box(stands,f)
    for k,f,s in placed:
        r=TRUNK.get(k.split('_')[0])
        if r and f[1]<8: cv2.circle(stands,tuple(int(round(v)) for v in P(f[0],-f[2])),max(1,round(r*s)),1,-1)
        elif k.startswith('maison'): cv2.circle(stands,tuple(int(round(v)) for v in P(f[0],-f[2])),19,1,-1)
    old=np.zeros((N//CELL,N//CELL),np.uint8)
    for j,line in enumerate(l for l in open(os.path.join(V2,'sol_libre.txt')).read().split('\n') if l):
        i=0
        for n,ch in re.findall(r'(\d*)([#ws.ob])',line):
            n=int(n) if n else 1;old[j,i:i+n]=ch=='#';i+=n
    old=cv2.resize(old,(N,N),interpolation=cv2.INTER_NEAREST)
    # his own places, under their roofs: what the ground of 23/12 (his meshes cut at a body's height) says is solid
    his=L()
    for rings in json.load(open(os.path.join(V2,'lieux_emprise.json'))): fill(his,[[P(*p) for p in ring] for ring in rings])
    # (less those that a landmark, the gates or the duel arena have replaced: KonohaV2's V.hide)
    src=open(os.path.join(ROOT,'src','Shared','KonohaV2.luau'),encoding='utf-8').read()
    hidden={int(n) for n in re.findall(r'"LIEU_(\d+)_"',re.search(r'^V\.hide=\{(.*?)\}',src,re.M).group(1))}
    replaced=L()
    for m in json.load(open(os.path.join(V2,'mesures.json'))):
        if m['n'] in hidden:
            q=cv2.boxPoints(((m['x']+R,m['z']-CZ+R),(m['w']+10,m['d']+10),m['deg']));cv2.fillConvexPoly(replaced,np.round(q).astype(np.int32),1)
    stands[(his>0)&(old>0)&(replaced==0)]=1
    # the duel arena at V.arena (Server/District.arenaV4): its wall you run on, open to the south
    A=[float(v) for v in re.search(r'^V\.arena=\{x=([-\d.]+),y=([-\d.]+),scale=([\d.]+)\}',src,re.M).groups()]
    ring=L();c=tuple(int(round(v)) for v in P(A[0],A[1]));inner,outer=145*A[2],145*A[2]+2+18*A[2]
    cv2.circle(ring,c,int(round(outer)),1,-1);cv2.circle(ring,c,int(round(inner)),0,-1)
    cv2.fillConvexPoly(ring,np.array([c]+[(int(c[0]+200*math.sin(b)),int(c[1]+200*math.cos(b))) for b in (-math.pi/24,math.pi/24)],np.int32),0)
    cv2.circle(replaced,c,int(round(outer)),1,-1);stands[ring>0]=1
    # what stood on 23/12 and that nothing above explains: the pieces of his streets (benches, carts, stalls), read
    # from the ground of that day; not where a tree, a house or a landmark of that day has gone since
    was=L()
    for n in before.files:
        if not n.startswith('pont_'): draw(was,before[n],.5,12)
    for _,f in gone: box(was,f)
    for p in man['placements']: cv2.circle(was,tuple(int(round(v)) for v in P(p['p'][0],p['p'][1])),20 if p['t'].startswith('maison') else 5,1,-1)
    was=cv2.dilate(was,np.ones((9,9),np.uint8));was[replaced>0]=1
    street_things=old.copy()
    street_things[(was>0)|(cv2.dilate(stands,np.ones((9,9),np.uint8))>0)]=0
    stands[street_things>0]=1
    # closed yards are no ground: what the main street does not reach (his own estates have their gates, open under
    # their lintels: those of 23/12 stay as they were read)
    yy,xx=np.mgrid[0:N,0:N];out=((xx-R+.5)**2+(yy-R+.5)**2)>846**2
    f=stands.copy();f[out]=1
    cv2.floodFill(f,np.zeros((N+2,N+2),np.uint8),tuple(int(v) for v in P(0,-60*K)),2)
    closed=((stands>0)|((f!=2)&(old>0)&(replaced==0)))&~out
    water,street=L(),L();px=lambda x,y:tuple(int(round(v)) for v in P(x*K,y*K))
    cv2.polylines(water,[np.array([px(*q) for q in plan['riviere']['points']],np.int32)],False,1,int(plan['riviere']['largeur']*K))
    for x,y,r in plan['eaux']: cv2.circle(water,px(x,y),int(r*K),1,-1)
    for r in plan['rues']:
        w=int(r['largeur']*K)
        if 'cercle' in r: cv2.circle(street,px(*r['cercle'][:2]),int(r['cercle'][2]*K),1,w)
        else: cv2.polylines(street,[np.array([px(*q) for q in r['points']],np.int32)],False,1,w)
    lines=[]
    for j in range(0,N,CELL):
        s=''
        for i in range(0,N,CELL):
            c=(slice(j,j+CELL),slice(i,i+CELL));m=(j+CELL//2,i+CELL//2)
            s+='o' if out[c].all() else '#' if closed[c].any() else 'b' if bridge[c].any() else 's' if street[m] else 'w' if water[m] else '.'
        lines.append(''.join((str(len(g)) if len(g)>1 else '')+g[0] for g in (x.group(0) for x in re.finditer(r'(.)\1*',s))))
    path=os.path.join(V4,'sol_libre.txt');open(path,'w').write('\n'.join(lines)+'\n')
    print(len(lines),'rows,',os.path.getsize(path),'bytes;',int(street_things.sum()),'studs² of street things kept from 23/12')
    return stands,closed

def roofs(new):
    """Each place and each person up on a landmark: {y: the floor under it, free: the room round it at a body's height}."""
    tris=np.concatenate([new[n] for n in new.files if solid(n)]).astype(float)
    src=open(os.path.join(ROOT,'src','Shared','RoundVillage.luau'),encoding='utf-8').read();out={}
    spots=[(m[1],m[2],m[3],m[4]) for m in re.finditer(r'key="(\w+)",at=at\(([-\d.]+),([-\d.]+),([-\d.]+)\)[^\n]*up=true',src)]
    spots+=[(m[1],m[2],m[3],m[4]) for m in re.finditer(r'(\w+)=\{place="[^"]+",at=at\(([-\d.]+),([-\d.]+),([-\d.]+)\)[^\n]*roof=true',src)]
    for name,x,z,y in spots:
        x,z,y=float(x),float(z),float(y);p=np.array([x,CZ-z])
        near=tris[(np.abs(tris[:,:,0]-x).min(1)<80)&(np.abs(tris[:,:,1]-p[1]).min(1)<80)]
        if not len(near): continue
        a,b,c=near[:,0],near[:,1],near[:,2];u,v,w=b[:,:2]-a[:,:2],c[:,:2]-a[:,:2],p-a[:,:2]
        den=u[:,0]*v[:,1]-v[:,0]*u[:,1];flat=np.abs(den)>1e-9;den[~flat]=1
        s,t=(w[:,0]*v[:,1]-v[:,0]*w[:,1])/den,(u[:,0]*w[:,1]-w[:,0]*u[:,1])/den
        h=(a[:,2]+s*(b[:,2]-a[:,2])+t*(c[:,2]-a[:,2]))[flat&(s>=-1e-6)&(t>=-1e-6)&(s+t<=1+1e-6)]
        h=h[h<=y-Y0+6]                    # what is under him, not a roof over his head
        if not len(h): continue           # (a house's roof: its box, tests/RoundVillage)
        im=np.zeros((N,N),np.uint8);draw(im,near,float(h.max())+LOW,float(h.max())+HIGH)
        out[name]={'y':round(float(h.max())+Y0,2),'free':round(float(cv2.distanceTransform(1-im,cv2.DIST_L2,5)[tuple(int(round(q)) for q in P(x,p[1]))[::-1]]),1)}
    prints={f:hashlib.sha256(open(os.path.join(ROOT,f),'rb').read()).hexdigest() for f in ('tools/blender/konoha_v3.py','tools/blender/konoha_v4.py','src/Shared/KonohaV2.luau')}
    json.dump({'roofs':out,'measured':prints},open(os.path.join(V4,'toits.json'),'w'),indent=1,sort_keys=True);open(os.path.join(V4,'toits.json'),'a').write('\n')
    for k,v in out.items(): print('%-13s on a roof %s up, %s free round it'%(k,v['y'],v['free']))

def places(closed):
    D=cv2.distanceTransform((~closed).astype(np.uint8),cv2.DIST_L2,5)
    far=lambda x,z:round(float(D[int(round(z-CZ+R)),int(round(x+R))]),1)
    src=open(os.path.join(ROOT,'src','Shared','RoundVillage.luau'),encoding='utf-8').read()
    for l in src[src.index('R.Streets={'):src.index('local function fight(key)')].split('\n'):
        m=re.search(r'key="(\w+)",at=at\(([-\d.]+),([-\d.]+)(?:,([-\d.]+))?\),radius=([\d.]+),free=([\d.]+).*?axis=(\w),start=([\d.]+)',l)
        if not m: continue
        x,z,s=float(m[2]),float(m[3]),float(m[8]);d=(1,0) if m[7]=='X' else (0,1);st=re.search(r'stand=\{([-\d.]+),([-\d.]+)\}',l)
        if m[4]: print('%-13s a roof, %s studs up'%(m[1],m[4]));continue
        line=[far(x+d[0]*s*q/10,z+d[1]*s*q/10) for q in range(-10,11)]
        print('%-13s middle %5.1f (written %s)  starts %5.1f  between %5.1f  rogue %s'%(m[1],far(x,z),m[6],min(line[0],line[-1]),min(line),far(float(st[1]),float(st[2])) if st else '-'))
if __name__=='__main__': places(measure()[1]);roofs(np.load('/tmp/konoha_v4.npz'))
