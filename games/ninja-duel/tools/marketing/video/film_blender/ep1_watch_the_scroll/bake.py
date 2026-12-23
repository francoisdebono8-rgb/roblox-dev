"""the .blend -> Studio: what the two bodies, the hat and the lens do, frame by frame (60 a second), as one text"""
import bpy,os,base64,struct,numpy as np,sys
from film import *
M=np.array([[1,0,0],[0,0,-1],[0,1,0]],float);bpy.ops.wm.open_mainfile(filepath=os.path.abspath('NinjaDuel_Ep1_WatchTheScroll.blend'));sc=bpy.context.scene;N=sc.frame_end+1
from blend import FULL
obs={(w,i):bpy.data.objects[f'{w}_{FULL[b[4]]}'] for w in('me','foe') for i,b in enumerate(B)};PR=['X_Open','X_Seals','X_Roll','X_Kunai','X_Tag'];cam=bpy.data.objects['lens']
def ch(ob):
    a=ob.animation_data.action;out={}
    for l in a.layers:
        for st in l.strips:
            for bag in st.channelbags:
                for fc in bag.fcurves:c=np.empty(2*len(fc.keyframe_points),np.float32);fc.keyframe_points.foreach_get('co',c);out[fc.data_path,fc.array_index]=c[1::2]
    return out
def tr(ob):
    c=ch(ob);loc=np.stack([c['location',i] for i in range(3)],1)@M;w,x,y,z=[c['rotation_quaternion',i] for i in range(4)]
    return loc,np.stack([x,z,-y,w],1)                                   # back to the game's axes: (x,y,z) of Blender is (x,-z,y) of the game
R={k:tr(o) for k,o in obs.items()};PAR=[None if b[1] is None else [c[0] for c in B].index(b[1]) for b in B]
cq=lambda q:q*np.array([-1,-1,-1,1]);nrm=lambda q:q/np.linalg.norm(q,axis=1,keepdims=True)
raw=bytearray();c=tr(cam);fov=2*np.degrees(np.arctan(12/ch(cam.data)['lens',0]))
c=(c[0],qm(c[1],np.broadcast_to(qrot(-90,0,0),c[1].shape)))   # a lens keeps its own axes: only the world turns
for f in(0,200,900):
    e_,R_,_=camera(*when(f/60)[2](when(f/60)[0]));assert abs(qmat(c[1][f]/np.linalg.norm(c[1][f]))-R_).max()<1e-3,(f,qmat(c[1][f]),R_)
pr={}
for n in PR:o=bpy.data.objects[n];k=ch(o);l,q=tr(o);pr[n]=(l,q,np.stack([k['scale',0],k['scale',2]],1),k['hide_render',0]<.5)
err=0;i16=lambda q:struct.pack('<4h',*(int(round(v*32767)) for v in q/np.linalg.norm(q)))
for f in range(N):
    for w in('me','foe'):
        raw+=struct.pack('<3f',*R[w,0][0][f])
        for i in range(15):
            q=R[w,i][1][f]
            if i:q=qm(cq(R[w,PAR[i]][1][f]),q)
            raw+=i16(q)
    raw+=struct.pack('<3f',*c[0][f])+i16(c[1][f])+struct.pack('<f',fov[f])
    for n in PR:l,q,s,v=pr[n];raw+=struct.pack('<3f',*l[f])+i16(q[f])+struct.pack('<2f',s[f,0] if v[f] else 0,s[f,1])
    for w,a in(('me',me),('foe',foe)):
        qs=np.zeros((15,4));qs[:,3]=1
        for i,b in enumerate(B):qs[IX[b[0]]]=R[w,i][1][f] if i==0 else qm(cq(R[w,PAR[i]][1][f]),R[w,i][1][f])
        q0=qs.copy();q0[0]=[0,0,0,1];pt=fk(qmat(nrm(qs[None,0])[0]),R[w,0][0][f],q0,np.zeros(3));err=max(err,max(np.linalg.norm(pt[i][1]-R[w,i][0][f]) for i in range(15)))
print('frames',N,'bytes',len(raw),'per frame',len(raw)//N,'largest gap to Blender %.4f'%err)
NAMES=[b[0] for b in B];b64=base64.b64encode(bytes(raw)).decode()
shots='{ '+', '.join('{ "%s", %.4f }'%(n,min(a for a,_,_,_,m,_ in MAP if m==n)) for n,_,_ in SH)+' }'
def runs(fn):
    o=[];last=None
    for f in range(N):
        v=fn(when(f/60)[0])
        if v!=last:o.append((f/60,v));last=v
    return ', '.join('{ %.3f, "%s" }'%x for x in o)
fm=runs(lambda t:{'':'None','AvAngry':'Angry','AvWide':'Wide'}[face_me(t)]);ff=runs(face_foe)
from blend import BLAST
def film_t(t,skip=('p1','p2','hook')):
    for a,b_,t0,sp,nm,_ in MAP:
        if t0<=t<t0+(b_-a)*sp and nm not in skip:return a+(t-t0)/sp,sp
dust=[(film_t(t),p,s,n) for t,p,s,n in DUST if film_t(t)];dust=[(x[0],*p,s,n,x[1]) for x,p,s,n in dust]
bl=[(film_t(t)[0],k,*p,s,*d,z,life) for k,t,p,s,d,z,life in BLAST]
fu=[(film_t(AW+.13)[0],film_t(BOOM)[0])]
ps=dict(tide=dict(Waist=(3,0,0),Right=(-54,56,-10),RightElbow=(66,0,0),Left=(-54,-56,10),LeftElbow=(66,0,0)),sand=dict(Waist=(4,0,0),Right=(44,-40,20),RightElbow=(104,0,0),Left=(44,40,-20),LeftElbow=(104,0,0)),storm=dict(Waist=(2,0,0),Right=(6,0,16),RightElbow=(16,0,0),Left=(6,0,-16),LeftElbow=(16,0,0)))
wt=', '.join('{ kind = "%s", x = %.2f, z = %.2f, face = %.1f, pose = { %s } }'%(k,x,z,fa,', '.join('%s = { %g, %g, %g }'%(j,*a) for j,a in ps[k].items())) for k,x,z,fa in WAIT)
src='-- GENERATED from NinjaDuel_Ep1_WatchTheScroll.blend (bake.py). Do not edit by hand.\nlocal F = { fps = 60, n = %d, stride = %d, joints = { %s },\n\tshots = %s,\n\tfaces = { %s },\n\tfoeFaces = { %s },\n\tprops = { %s },\n\tdust = { %s },\n\tblast = { %s },\n\tboom = %.3f, seals = %.3f,\n\twait = { %s } }\n'%(N,len(raw)//N,', '.join('"%s"'%n for n in NAMES),shots,fm,ff,', '.join('"%s"'%n for n in PR),', '.join('{ %.3f, %.2f, %.2f, %.2f, %.2f, %d, %.2f }'%x for x in dust),', '.join('{ %.3f, "%s", %.2f, %.2f, %.2f, %.2f, %.2f, %.2f, %.2f, %.2f, %.2f }'%x for x in bl),film_t(BOOM+.001)[0],film_t(M0)[0],wt)
open('fight_data.luau','w').write(src+'F.data = "'+b64+'"\nreturn F\n');print('module',len(src)+len(b64))
