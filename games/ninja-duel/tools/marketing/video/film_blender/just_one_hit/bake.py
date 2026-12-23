"""the .blend -> Studio: what the two bodies, the hat and the lens do, frame by frame (60 a second), as one text"""
import bpy,os,base64,struct,numpy as np,sys
from film import *
M=np.array([[1,0,0],[0,0,-1],[0,1,0]],float);bpy.ops.wm.open_mainfile(filepath=os.path.abspath('NinjaDuel_JustOneHit.blend'));sc=bpy.context.scene;N=sc.frame_end+1
from blend import FULL,face
obs={(w,i):bpy.data.objects[f'{w}_{FULL[b[4]]}'] for w in('me','foe') for i,b in enumerate(B)};hat_=bpy.data.objects['hat'];cam=bpy.data.objects['lens']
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
raw=bytearray();h=tr(hat_);c=tr(cam);fov=2*np.degrees(np.arctan(12/ch(cam.data)['lens',0]))
c=(c[0],qm(c[1],np.broadcast_to(qrot(-90,0,0),c[1].shape)))   # a lens keeps its own axes: only the world turns
for f in(0,200,900):
    e_,R_,_=camera(*when(f/60)[2](when(f/60)[0]));assert abs(qmat(c[1][f]/np.linalg.norm(c[1][f]))-R_).max()<1e-3,(f,qmat(c[1][f]),R_)
err=0
for f in range(N):
    for w in('me','foe'):
        raw+=struct.pack('<3f',*R[w,0][0][f])
        for i in range(15):
            q=R[w,i][1][f]
            if i:q=qm(cq(R[w,PAR[i]][1][f]),q)
            q=q/np.linalg.norm(q);raw+=struct.pack('<4h',*(int(round(v*32767)) for v in q))
    raw+=struct.pack('<3f',*h[0][f])+struct.pack('<4h',*(int(round(v*32767)) for v in h[1][f]/np.linalg.norm(h[1][f])))
    raw+=struct.pack('<3f',*c[0][f])+struct.pack('<4h',*(int(round(v*32767)) for v in c[1][f]/np.linalg.norm(c[1][f])))+struct.pack('<f',fov[f])
    # the check: the body rebuilt from its turns falls where Blender has it
    for w,a in(('me',me),('foe',foe)):
        qs=np.zeros((15,4));qs[:,3]=1
        for i,b in enumerate(B):qs[IX[b[0]]]=R[w,i][1][f] if i==0 else qm(cq(R[w,PAR[i]][1][f]),R[w,i][1][f])
        q0=qs.copy();q0[0]=[0,0,0,1];pt=fk(qmat(nrm(qs[None,0])[0]),R[w,0][0][f],q0,np.zeros(3));err=max(err,max(np.linalg.norm(pt[i][1]-R[w,i][0][f]) for i in range(15)))
print('frames',N,'bytes',len(raw),'per frame',len(raw)//N,'largest gap to Blender %.4f'%err)
NAMES=[b[0] for b in B];b64=base64.b64encode(bytes(raw)).decode()
shots='{ '+', '.join('{ "%s", %.4f }'%(n,min(a for a,_,_,_,m,_ in MAP if m==n)) for n,_,_ in SH)+' }'
fc=[];last=None
for f in range(N):
    v=face(when(f/60)[0])
    if v!=last:fc.append((f/60,{'':'None','AvAngry':'Angry','AvWide':'Wide','AvYell':'Yell','AvSad':'Sad'}[v]));last=v
dust=[]
for t,p,s,n in DUST:
    for a,b_,t0,sp,nm,_ in MAP:
        if t0<=t<t0+(b_-a)*sp and nm not in('p1','p2','p3','hook'):dust.append((a+(t-t0)/sp,p,s,n,sp))
src='-- GENERATED from NinjaDuel_JustOneHit.blend (bake.py). Do not edit by hand.\nlocal F = { fps = 60, n = %d, stride = %d, joints = { %s },\n\tshots = %s,\n\tfaces = { %s },\n\tdust = { %s } }\n'%(N,len(raw)//N,', '.join('"%s"'%n for n in NAMES),shots,', '.join('{ %.3f, "%s" }'%x for x in fc),', '.join('{ %.3f, %.2f, %.2f, %.2f, %.2f, %d, %.2f }'%(t,*p,s,n,sp) for t,p,s,n,sp in dust))
open('fight_data.luau','w').write(src+'F.data = "'+b64+'"\nreturn F\n');print('module',len(src)+len(b64))
