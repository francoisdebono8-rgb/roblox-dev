"""quick look with boxes: python3 kv.py out.jpg cols  t[:yaw[:dist[:h]]] ...   (or f123 for a picture of the film)"""
import sys
from fight import *
import pz
out,cols=sys.argv[1],int(sys.argv[2]);ready();L=[]
import inspect
bodyf=lambda V,p,w:pz.body(V,p,w,False)
for a in sys.argv[3:]:
    p=a.split(':');W,H=300,534
    if a[0]=='f':
        import film;t,nm,cam,s=film.when(int(p[0][1:])/30);e,at,fov,roll=cam(t);lab='%s %s %.2f'%(p[0],nm,t)
    else:
        t=float(p[0]);y=float(p[1]) if len(p)>1 else 0;d=float(p[2]) if len(p)>2 else 13;h=float(p[3]) if len(p)>3 else 3.2;cx=(me.root(t)[0][0]+foe.root(t)[0][0])/2;at=np.array([cx,3.6,0]);e=np.array([cx+d*math.sin(math.radians(y)),h,d*math.cos(math.radians(y))]);fov,roll=44,0;lab='%.2f y%d'%(t,y)
    V=View(pz.camera(e,at,fov,roll),W,H);im=np.zeros((H,W,3),np.uint8);ground(V,im);A=[me,foe]+([c for c in CL_] if BURST<t<CRASH else [])
    for q in A:shadow(V,im,q.parts(t))
    for q in A:bodyf(V,q.parts(t),'me' if q is not foe else 'foe') if 1 else 0
    V.draw(im);cv2.putText(im,lab,(5,18),0,.5,(0,0,0),3);cv2.putText(im,lab,(5,18),0,.5,(255,255,255),1);L.append(im)
while len(L)%cols:L.append(L[0]*0)
cv2.imwrite(out,np.vstack([np.hstack(L[i:i+cols]) for i in range(0,len(L),cols)]),[1,85])
