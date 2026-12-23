# What stands in François's village v2, measured from its own geometry (23/12, DEV): the free ground
# (a grid, for the tests and for choosing where people stand and fight) and the plan of its places
# (for the map). Needs the FBX that tools/blender/konoha_v2_export.py wrote from his .blend
# (konoha_v2__lieux_0.fbx, __maisons_0..3, __mur_0, __vie_des_rues_0, __templates_0), numpy and cv2:
#   python3 tools/village/konoha_v2_measure.py <folder of the fbx> <konoha_v3.fbx>
# The second one: what tools/blender/konoha_v3.py (ANIMATEUR, 23/12 15 h: the wall, the gates, the
# Hokage's residence, the academy, the hospital, the arched bridges) writes; it takes the place of the
# pieces Shared/KonohaV2's V.hide names.
# Writes, next to his manifest (docs/reports/village/konoha-v2-2026-12-23/):
#   mesures.json     each place's walls at a body's height: {n, x, z, w, d, deg, kind}, world studs
#   sol_libre.txt    the ground, 4 studs a cell, one line a row (north first), run lengths:
#                    # something stands there, w water, s a street, . open ground, o outside the wall,
#                    b an arched bridge (a body walks up it: no fight, no one standing on it)
import json,math,os,re,struct,sys,zlib
import numpy as np,cv2
HERE=os.path.dirname(os.path.abspath(__file__))
DOC=os.path.join(HERE,'..','..','docs','reports','village','konoha-v2-2026-12-23')
CZ,Y0,K=-2898,.3,25/7          # Shared/DistrictKit's v2at; his plan is in metres
R=900;CELL=4

# ------------------------------------------------ a small reader of binary FBX (triangles in the world)
def parse(path):
    d=open(path,'rb').read();assert d[:18]==b'Kaydara FBX Binary'
    big=struct.unpack('<I',d[23:27])[0]>=7500
    def node(o):
        if big: end,n,_,nl=struct.unpack('<QQQB',d[o:o+25]);o+=25
        else: end,n,_,nl=struct.unpack('<IIIB',d[o:o+13]);o+=13
        if end==0: return None,o
        name=d[o:o+nl].decode();o+=nl;props=[]
        for _ in range(n):
            t=chr(d[o]);o+=1
            if t in 'YIFDL':
                f,s={'Y':('<h',2),'I':('<i',4),'F':('<f',4),'D':('<d',8),'L':('<q',8)}[t]
                props.append(struct.unpack(f,d[o:o+s])[0]);o+=s
            elif t in 'CB': props.append(d[o]);o+=1
            elif t in 'fdlib':
                cnt,enc,cl=struct.unpack('<III',d[o:o+12]);o+=12
                raw=d[o:o+cl];o+=cl
                props.append(np.frombuffer(zlib.decompress(raw) if enc else raw,{'f':'<f4','d':'<f8','l':'<i8','i':'<i4','b':'u1'}[t],cnt))
            else: l=struct.unpack('<I',d[o:o+4])[0];o+=4;props.append(d[o:o+l]);o+=l
        kids=[]
        while o<end:
            k,o=node(o)
            if k is None: break
            kids.append(k)
        return (name,props,kids),end
    o=27;root=[]
    while o<len(d):
        k,o=node(o)
        if k is None: break
        root.append(k)
    return root
def turn(e):
    a,b,c=[math.radians(v) for v in e]
    X=np.array([[1,0,0],[0,math.cos(a),-math.sin(a)],[0,math.sin(a),math.cos(a)]])
    Y=np.array([[math.cos(b),0,math.sin(b)],[0,1,0],[-math.sin(b),0,math.cos(b)]])
    Z=np.array([[math.cos(c),-math.sin(c),0],[math.sin(c),math.cos(c),0],[0,0,1]])
    return Z@Y@X
def meshes(path):
    root=parse(path);kids=lambda n,k:[c for c in n[2] if c[0]==k]
    objs=[n for n in root if n[0]=='Objects'][0];conns=[n for n in root if n[0]=='Connections'][0]
    geo,mod={},{}
    for n in objs[2]:
        if n[0]=='Geometry': geo[n[1][0]]=(kids(n,'Vertices')[0][1][0].reshape(-1,3),kids(n,'PolygonVertexIndex')[0][1][0])
        elif n[0]=='Model': mod[n[1][0]]=(n[1][1].split(b'\x00')[0].decode(),{q[1][0].decode():q[1][4:] for q in kids(n,'Properties70')[0][2]})
    for c in conns[2]:
        if c[1][0]==b'OO' and c[1][1] in geo and c[1][2] in mod:
            name,p=mod[c[1][2]];v,i=geo[c[1][1]]
            w=(v*np.array(p.get('Lcl Scaling',[1,1,1]),float))@turn(p.get('Lcl Rotation',[0,0,0])).T+np.array(p.get('Lcl Translation',[0,0,0]),float)
            tris,poly=[],[]
            for k in i:
                if k<0:
                    poly.append(-k-1);tris+=[(poly[0],poly[a],poly[a+1]) for a in range(1,len(poly)-1)];poly=[]
                else: poly.append(k)
            w=w+np.array([0,Y0,CZ]);yield name,w,np.array(tris)

HIDE=re.findall(r'"([^"]+)"',re.search(r'^V\.hide=\{(.*?)\}',open(os.path.join(HERE,'..','..','src','Shared','KonohaV2.luau'),encoding='utf-8').read(),re.M).group(1))
gone=lambda name: any(name.startswith(h) for h in HIDE) or '__uni_eau' in name
def main(src,v3):
    F=lambda g: os.path.join(src,'konoha_v2__%s.fbx'%g)
    man=json.load(open(os.path.join(DOC,'manifest.json')));plan=json.load(open(os.path.join(DOC,'konoha_plan.json')))
    # ---- what a body meets between its knees and its head, 2 studs a pixel
    N=R;low=np.zeros((N,N),np.uint8)
    def draw(tri,lo=1.2,hi=7.8):
        y=tri[:,:,1]
        for t in tri[(y.max(1)>lo)&(y.min(1)<hi)]:
            p=np.stack([(t[:,0]+R)/2,(t[:,2]-CZ+R)/2],1);p=np.round(p*16).astype(np.int32)
            cv2.fillConvexPoly(low,p,1,lineType=8,shift=4);cv2.polylines(low,[p],True,1,1,shift=4)
    for g in ('lieux_0','vie_des_rues_0','mur_0','maisons_0','maisons_1','maisons_2','maisons_3'):
        for name,w,t in meshes(F(g)):
            if not gone(name): draw(w[t])
    bridge=np.zeros((N,N),np.uint8);new=list(meshes(v3))
    for name,w,t in new:
        if not name.startswith('pont_'): draw(w[t])
        else:
            p=np.stack([(w[:,0]+R)/2,(w[:,2]-CZ+R)/2],1)
            for q in w[t]: cv2.fillConvexPoly(bridge,np.round(np.stack([(q[:,0]+R)/2,(q[:,2]-CZ+R)/2],1)*16).astype(np.int32),1,lineType=8,shift=4)
    T={name:(w-np.array([0,Y0,CZ]),t) for name,w,t in meshes(F('templates_0'))}
    for p in man['placements']:
        w,x,y,z=p['q']
        Q=np.array([[1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],[2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],[2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)]])
        for part in man['templates'][p['t']]:
            if part in T and 'feuil' not in part:
                v,t=T[part];b=np.stack([v[:,0],-v[:,2],v[:,1]],1)*np.array(p['s'])@Q.T+np.array(p['p'])
                draw(np.stack([b[:,0],b[:,2]+Y0,-b[:,1]+CZ],1)[t])
    px=lambda x,y: (int((x*K+R)/2),int((-y*K+R)/2))
    yy,xx=np.mgrid[0:N,0:N];out=((xx*2-R+1)**2+(yy*2-R+1)**2)>846**2
    fill=low.copy();fill[out]=1
    cv2.floodFill(fill,np.zeros((N+2,N+2),np.uint8),px(0,-60),2)      # from the main street: what is closed is not ground
    water=np.zeros((N,N),np.uint8);street=np.zeros((N,N),np.uint8)
    cv2.polylines(water,[np.array([px(*q) for q in plan['riviere']['points']],np.int32)],False,1,int(plan['riviere']['largeur']*K/2))
    for x,y,r in plan['eaux']: cv2.circle(water,px(x,y),int(r*K/2),1,-1)
    for r in plan['rues']:
        w=int(r['largeur']*K/2)
        if 'cercle' in r: cv2.circle(street,px(*r['cercle'][:2]),int(r['cercle'][2]*K/2),1,w)
        else: cv2.polylines(street,[np.array([px(*q) for q in r['points']],np.int32)],False,1,w)
    rows=[]
    for j in range(0,N,2):
        s=''
        for i in range(0,N,2):
            c=fill[j:j+2,i:i+2]
            if out[j:j+2,i:i+2].all(): s+='o'
            elif (c!=2).any(): s+='#'
            elif bridge[j:j+2,i:i+2].any(): s+='b'
            elif street[j,i]: s+='s'
            elif water[j,i]: s+='w'
            else: s+='.'
        r='';k=0
        while k<len(s):
            e=k
            while e<len(s) and s[e]==s[k]: e+=1
            r+=(str(e-k) if e-k>1 else '')+s[k];k=e
        rows.append(r)
    open(os.path.join(DOC,'sol_libre.txt'),'w').write('\n'.join(rows)+'\n')
    # ---- each place's walls, cut at 4.5 studs
    places={}
    V3={'hokage':2,'academie':3,'hopital':8,'porte_sud':33,'porte_ouest':34,'porte_est':35}
    def numbered():
        for name,w,t in meshes(F('lieux_0')):
            n=int(name[5:7])
            if not gone(name) and not n in (1,6,17,18,32) and not 'vitre' in name and not 'porte__' in name.replace('uni_porte','porte__'): yield n,w,t,4.5
        for name,w,t in new:
            k=re.sub(r'(_c\d+)?__.*','',name);m=name.split('__')[1]
            # (its walls: no swing tree, post, door leaf nor canopy pole)
            # above their stone footings; the gates' two red pillars, under the lintel
            if k in V3 and (m.startswith('enduit') and not k.startswith('porte') or (k.startswith('porte') and m=='uni_laque_rouge')): yield V3[k],w,t,(30 if k.startswith('porte') else 10)
    for n,w,t,cut in numbered():
        q=w[t];d=q[:,:,1]-cut
        for a,b in zip(q,d):
            if b.min()>0 or b.max()<0: continue
            p=[a[i]+(a[(i+1)%3]-a[i])*b[i]/(b[i]-b[(i+1)%3]) for i in range(3) if (b[i]>0)!=(b[(i+1)%3]>0)]
            if len(p)==2: places.setdefault(n,[]).append((p[0][[0,2]],p[1][[0,2]]))
    res=[];F1=lambda v: round(float(v),1)
    for n,segs in sorted(places.items()):
        pts=np.concatenate([np.array(s) for s in segs]);o=pts.min(0)-4;size=np.ceil((pts.max(0)-o+4)*2).astype(int)
        im=np.zeros((size[1],size[0]),np.uint8)
        for a,b in segs: cv2.line(im,tuple(np.round((a-o)*2).astype(int).tolist()),tuple(np.round((b-o)*2).astype(int).tolist()),1,3)
        for c in cv2.findContours(im,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE)[0]:
            h=cv2.convexHull(c);A=cv2.contourArea(h)
            if A<120*4: continue
            (cx,cy),(w,d),deg=cv2.minAreaRect(h)
            round_=abs(w-d)<.06*max(w,d) and A<.86*w*d
            closed=cv2.contourArea(c)>.6*A
            res.append({'n':n,'x':F1(cx/2+o[0]),'z':F1(cy/2+o[1]),'w':F1(w/2),'d':F1(d/2),'deg':0 if round_ else F1(deg),
                        'kind':'round' if round_ else ('hall' if closed else 'walls')})
    json.dump(res,open(os.path.join(DOC,'mesures.json'),'w'),indent=0)
    print(len(rows),'rows',os.path.getsize(os.path.join(DOC,'sol_libre.txt')),'bytes;',len(res),'walls')
    for r in res: print(r)
if __name__=='__main__': main(sys.argv[1],sys.argv[2])
