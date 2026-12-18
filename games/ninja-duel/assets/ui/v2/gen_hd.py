import cv2,numpy as np,math
ns={}
exec(open('gen.py').read().replace("O='out/'","O='/tmp/genjunk/'"),ns)
noise=ns['noise'];brush=ns['brush'];ring=ns['ring'];disc=ns['disc']
O='hd/'
def save(name,a):
    a=np.clip(a,0,1); h,w=a.shape
    img=np.zeros((h,w,4),np.uint8); img[...,:3]=255; img[...,3]=(a*255).astype(np.uint8)
    cv2.imwrite(O+name,img)
# menu edge, vertical 512x1024: ink fills left, edge near x=380
H,W=1024,512
xs=np.arange(W)[None,:]
edge=380+30*(noise(H,1,6,1,1)[:,0:1]-.5)*2+10*(noise(H,1,30,1,2)[:,0:1]-.5)*2
a=np.clip((edge-xs)/60.0,0,1)
fib=noise(H,W,H//2,10,3)
a=np.clip((a+0.45*(fib-0.5))*1.5-0.1,0,1); a=cv2.GaussianBlur(a,(0,0),1.2)
save('nd_ink_edge.png',a)
s=brush(1024,160,120,0.04,0.30,0.35,11,5); s=cv2.GaussianBlur(s,(0,0),2); save('nd_ink_smear.png',s)
save('nd_ink_underline.png',brush(512,32,13,0.08,0.4,0.4,21,2))
b=brush(1536,300,250,0.12,0.18,0.25,31,10); b=cv2.GaussianBlur(b,(0,0),18)
h,w=b.shape; yy,xx=np.mgrid[0:h,0:w].astype(np.float32); e=((xx-w/2)/(w/2))**2+((yy-h/2)/(h/2))**2
save('nd_ink_band.png',np.clip(b*1.15,0,1)*np.clip((1-e)/.45,0,1)**1.2)
save('nd_ink_ring.png',ring(512,236,13,-80,-55,5)); save('nd_ink_ring_small.png',ring(256,116,8,-80,-50,6))
save('nd_ink_disc.png',disc(256,108,8))
sp=np.zeros((256,256),np.float32); r2=np.random.default_rng(3)
for k in range(30):
    r=abs(r2.normal(0,62)); th=r2.random()*6.28
    cv2.circle(sp,(int(128+r*math.cos(th)),int(128+r*math.sin(th))),int(max(1,8-r/18+r2.random()*3)),1.0,-1,cv2.LINE_AA)
save('nd_ink_splat.png',sp)
print('masks ok')
