import cv2, numpy as np, math
rng=np.random.default_rng(7)
O='out/'
def noise(h,w,cells_h,cells_w,seed):
    r=np.random.default_rng(seed).random((cells_h,cells_w)).astype(np.float32)
    return cv2.resize(r,(w,h),interpolation=cv2.INTER_CUBIC)
def save_mask(name,a):
    a=np.clip(a,0,1)
    h,w=a.shape
    img=np.zeros((h,w,4),np.uint8); img[...,:3]=255; img[...,3]=(a*255).astype(np.uint8)
    cv2.imwrite(O+name,img)
def streaks(h,w,seed,n=60):
    s=noise(h,w,max(2,h//3),6,seed)
    return s
# 1 menu edge 640x849
H,W=849,640
ys=np.arange(H)[:,None]; xs=np.arange(W)[None,:]
edge=470+38*(noise(H,1,6,1,1)[:,0:1]-.5)*2+14*(noise(H,1,30,1,2)[:,0:1]-.5)*2
t=(edge-xs)/70.0
a=np.clip(t,0,1)
fib=noise(H,W,H//2,10,3)
a=np.clip((a+0.45*(fib-0.5))*1.5-0.1,0,1)
a=cv2.GaussianBlur(a,(0,0),1.2)
save_mask('ink_edge.png',a)
# brush stroke generator
def brush(w,h,thick,taper_l,taper_r,dry,seed,wave=2.0):
    ss=4; W2,H2=w*ss,h*ss
    xs=np.linspace(0,1,W2)[None,:]; ys=np.arange(H2)[:,None]/ss
    c=h/2+wave*np.sin(xs*math.pi*1.3+seed)
    prof=np.minimum(np.clip(xs/taper_l,0,1)**0.5, np.clip((1-xs)/taper_r,0,1)**0.8)
    half=thick/2*prof*(0.92+0.16*noise(1,W2,1,8,seed))
    d=np.abs(ys-c)-half
    a=np.clip(.5-d,0,1)
    st=noise(H2,W2,max(3,h),5,seed+1)
    dryzone=np.clip((xs-(1-dry))/dry,0,1)
    a=a*np.clip(1-dryzone*1.6*(st<0.55+0.0)*(1),0,1)
    a=a*np.clip(1-dryzone*(1-st)*0.9,0,1)
    a=cv2.resize(a.astype(np.float32),(w,h),interpolation=cv2.INTER_AREA)
    return a
save_mask('smear.png',brush(560,84,64,0.04,0.30,0.35,11,3))
save_mask('underline.png',brush(420,22,9,0.08,0.4,0.4,21,1.5))
save_mask('band.png',brush(1500,260,220,0.12,0.18,0.25,31,10))
save_mask('slash.png',brush(600,12,4,0.4,0.4,0.15,41,0.5))
# ring
def ring(S,R,th,gap0,gap1,seed):
    ss=4; img=np.zeros((S*ss,S*ss),np.float32); c=S*ss/2
    n=900
    for i in range(n):
        ang=gap1+(360-(gap1-gap0))*i/n
        p=i/n
        w=th*(0.55+0.45*math.sin(math.pi*min(1,p*1.2)))*(0.9+0.2*rng.random())
        rr=R+0.8*math.sin(p*9)
        x=c+rr*ss*math.cos(math.radians(ang)); y=c+rr*ss*math.sin(math.radians(ang))
        if p>0.85 and rng.random()<(p-0.85)*5: continue
        cv2.circle(img,(int(x),int(y)),max(1,int(w*ss/2)),1.0,-1,cv2.LINE_AA)
    return cv2.resize(img,(S,S),interpolation=cv2.INTER_AREA)
save_mask('ring.png',ring(200,92,5.5,-80,-55,5))
save_mask('ring_small.png',ring(80,35,3.2,-80,-50,6))
# disc wash
def disc(S,R,seed):
    ys,xs=np.mgrid[0:S,0:S].astype(np.float32); c=S/2
    ang=np.arctan2(ys-c,xs-c); r=np.hypot(xs-c,ys-c)
    nn=noise(64,1,9,1,seed)[:,0]
    idx=((ang+math.pi)/(2*math.pi)*63).astype(int)
    edge=R*(1+0.06*(nn[idx]-.5)*2)
    a=np.clip((edge-r)/2.0,0,1)
    a*=0.88+0.12*noise(S,S,8,8,seed+1)
    for k in range(5):
        th=rng.random()*6.28; rr=R*(1.08+rng.random()*.15)
        cv2.circle(a,(int(c+rr*math.cos(th)),int(c+rr*math.sin(th))),int(1+rng.random()*2.5),0.9,-1,cv2.LINE_AA)
    return a
save_mask('disc.png',disc(200,84,8))
# splatter
sp=np.zeros((160,160),np.float32)
for k in range(26):
    r=abs(rng.normal(0,40)); th=rng.random()*6.28
    cv2.circle(sp,(int(80+r*math.cos(th)),int(80+r*math.sin(th))),int(max(1,5-r/12+rng.random()*2)),1.0,-1,cv2.LINE_AA)
save_mask('splat.png',sp)
# faces cutout
for n in ['minato','kakashi','lee','naruto','sasuke','itachi','gaara','neji']:
    im=cv2.imread(f'/home/claude/nd/face_{n}.jpg'); im=cv2.resize(im,(320,320),interpolation=cv2.INTER_CUBIC)
    hsv=cv2.cvtColor(im,cv2.COLOR_BGR2HSV)
    b,g,r=[im[...,i].astype(int) for i in range(3)]
    bg=((b>r+18)&(hsv[...,2]>130)&(hsv[...,1]>18)).astype(np.uint8)
    # bg connected to border only
    ff=bg.copy(); m=np.zeros((322,322),np.uint8)
    lab_n,lab=cv2.connectedComponents(bg)
    border=set(np.unique(np.concatenate([lab[0],lab[-1],lab[:,0],lab[:,-1]])))-{0}
    bgm=np.isin(lab,list(border)).astype(np.uint8)
    bgm=cv2.morphologyEx(bgm,cv2.MORPH_OPEN,np.ones((3,3),np.uint8))
    fg=(1-bgm).astype(np.float32)
    fg=cv2.GaussianBlur(fg,(0,0),1.0)
    out=np.dstack([im,(fg*255).astype(np.uint8)])
    cv2.imwrite(O+f'cut_{n}.png',out)
print('ok')
