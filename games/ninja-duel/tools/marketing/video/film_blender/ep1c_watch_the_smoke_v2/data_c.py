"""data_b.py N : the fight, frame by frame (60 a second of film), as text for Studio -> NDCM_Ep1cDataN"""
import sys,struct,base64,cv2,numpy as np
from film import *
v=sys.argv[1];FP=60;N=int(LEN*FP);TT=[when(f/FP) for f in range(N)]
i16=lambda q:struct.pack('<4h',*(int(round(x*32767)) for x in q/np.linalg.norm(q)));PAR=[None if b[1] is None else [c[0] for c in B].index(b[1]) for b in B];cq=lambda q:q*np.array([-1,-1,-1,1])
def bodyb(pt):
    q=[matq(r) for r,_ in pt];o=struct.pack('<3f',*pt[0][1])
    for i in range(15):o+=i16(q[i] if i==0 else qm(cq(q[PAR[i]]),q[i]))
    return o
thing=lambda q:struct.pack('<3f',*q[1])+i16(matq(q[0])) if q is not None else struct.pack('<3f',1e6,0,0)+i16(np.array([0,0,0,1.]))
raw=bytearray();cl=[]
for f,(t,nm,cm) in enumerate(TT):
    e,R,fv=camera(*cm(t));raw+=struct.pack('<3f',*e)+i16(matq(R))+struct.pack('<f',fv)+bodyb(me.parts(t))+bodyb(foe.parts(t))+thing(blade(t))+thing(knife(t) if nm in('rush','lock','clang') else None)+thing(paper(t) if nm in('alone','papers') else None)+thing(log(t) if nm in('clang','log') else None)
st=len(raw)//N;slots=[];tail=bytearray();rows=[]
for c in sorted(CL_,key=lambda c:c.T0):
    fs=[f for f,(t,nm,_) in enumerate(TT) if c.on(t) and nm in('wave','brawl','blade','stab')]
    if not fs:continue
    a,b=fs[0],fs[-1]
    k=next((i for i,x in enumerate(slots) if x<a-1),None)
    if k is None:slots.append(b);k=len(slots)-1
    else:slots[k]=b
    rows.append((k+1,a,b,len(raw)+len(tail)))
    for f in range(a,b+1):tail+=bodyb(c.parts(min(TT[f][0],c.T1-1e-4)))
raw+=tail;print('film',round(LEN,2),'frames',N,'stride',st,'clones',len(rows),'slots',len(slots),'bytes',len(raw))
F_=lambda t:(ft(t) or (None,))[0]
def lst(it,fm):return '{ '+', '.join('{ '+fm%tuple(x)+' }' for x in it)+' }'
shots=[(nm,min(a for a,_,_,_,m,_ in MAP if m==nm),max(b for _,b,_,_,m,_ in MAP if m==nm),*show(ps[0][0],nm)) for nm,ps,_ in SH]
bur=[(F_(T),*p,max(s,.1),ft(T)[1]) for T,p,s,_ in BURST if ft(T)]
dust=[(F_(T),*p,s,n,ft(T)[1]) for T,p,s,n in DUST if ft(T)]
tags=[(x,y,z,a,F_(l)) for x,y,z,a,l in TAGS]
fb=[]
for f,(t,nm,_) in enumerate(TT):
    q=fireball(t)
    if q and nm in('breath','cut'):fb.append((f/FP,*q[0],q[1],q[2]))
S0={n:min(a for a,_,_,_,m,_ in MAP if m==n) for n,_,_ in SH};key=dict(title=0,draw=F_(E0+.62),papers=S0['papers'],lit=F_(LIT),sign=F_(G0+.54),boom=F_(BOOM+.001),land=F_(H0+.54),back=S0['back'],stab=F_(STAB),rush=S0['rush'],lock=F_(LOCK),brk=F_(BRK),ca=F_(CA),cb=F_(CB),thr=F_(THR),poof=F_(POOF+.001),log_=S0['log'],slide=S0['slide'],down=F_(A1+.22),chakra=S0['chakra'],aura=F_(AURA),s1=F_(SG[0]),s2=F_(SG[1]),s3=F_(SG[2]),breath=S0['breath'],fire0=F_(FIRE0),off=F_(OFF+.02),cut0=S0['cut'],free=F_(FREE),cut=F_(CUT),slip=S0['slip'],sl=F_(SL),hit=F_(HIT),fall=F_(HIT+.61),stick=F_(STICK),end_=S0['end'],wait=F_(WAITT),stop=LEN);KEY=key
spk=[(F_(LOCK),*crossing(LOCK+.05),1.),(F_(CA),*crossing(CA),1.),(F_(CB),*crossing(CB),1.)];mx=dict(mx=MX,hx=HX,logx=LOGX)
im=cv2.imread('tag.png');im=cv2.resize(im,(192,384),interpolation=cv2.INTER_AREA)[:,:,::-1];Z=im.reshape(-1,3).astype(np.float32);_,lab,cen=cv2.kmeans(Z,16,None,(3,30,.5),2,cv2.KMEANS_PP_CENTERS);lab=lab.ravel().astype(np.uint8);pk=(lab[::2]<<4|lab[1::2]).tobytes()
src='-- GENERATED (data_b.py) from fight 1, WATCH THE SMOKE. Do not edit by hand.\nlocal F = { fps = 60, n = %d, stride = %d, len = %.4f, joints = { %s },\n\tshots = %s,\n\tclones = %s,\n\tslots = %d,\n\tbursts = %s,\n\tdust = %s,\n\ttags = %s,\n\tball = %s,\n\twait = %s,\n\tsparks = %s, mx = %.2f, hx = %.2f, logx = %.2f,\n\tkey = { %s },\n\tpal = %s, tw = 192, th = 384,\n\ttagpx = "%s" }\n'%(N,st,LEN,', '.join('"%s"'%b[0] for b in B),lst(shots,'"%s", %.4f, %.4f, %s, %s').replace('True','true').replace('False','false'),lst(rows,'%d, %d, %d, %d'),len(slots),lst(bur,'%.3f, %.2f, %.2f, %.2f, %.2f, %.2f'),lst(dust,'%.3f, %.2f, %.2f, %.2f, %.2f, %d, %.2f'),lst(tags,'%.2f, %.3f, %.2f, %.1f, %.3f'),lst(fb,'%.3f, %.2f, %.2f, %.2f, %.2f, %.2f'),lst(WAIT,'"%s", %.2f, %.2f, %.1f'),lst(spk,'%.3f, %.2f, %.2f, %.2f, %.2f'),MX,HX,LOGX,', '.join('%s = %.4f'%(k,x) for k,x in key.items()),lst(cen.tolist(),'%d, %d, %d'),base64.b64encode(pk).decode())
b64=base64.b64encode(bytes(raw)).decode();CH=180000;ch=[b64[i:i+CH] for i in range(0,len(b64),CH)];src+='local o = {} for i = 1, %d do o[i] = require(script:WaitForChild(string.format("D%%02d", i))) end\nF.data = table.concat(o)\nreturn F\n'%len(ch)
print(key);g=open('pack_c.py').read();exec(g[g.index('def rbxm('):g.index("if __name__=='__main__'")])
n='NDCM_Ep1cData'+v;rbxm([(n,src)]+[('D%02d'%(i+1),'return "%s"'%c) for i,c in enumerate(ch)],f'/mnt/user-data/outputs/serie/percepteur/{n}.rbxm')
