import sys;sys.argv=['x','real','none']
exec(open('edit_f.py').read().split("def sound(path):")[0])
f=E.grab(E.scene(.45));f=sharp(grade(cv2.LUT(f,GAM),1.08,1.28));f=zoom(f,1.17,-10,150)
# light in the gap between the foot and the eye; the rest falls back
yy,xx=np.mgrid[0:H,0:W].astype(np.float32);g=np.exp(-(((xx-470)/430)**2+((yy-1010)/380)**2));f=np.clip(f*(0.74+.72*g[...,None]),0,255).astype(np.uint8)
im=words(['HE ONLY NEEDED','*ONE HIT.*'],size=140,big=300,col=GO);im=im.resize((960,int(im.height*960/im.width)),Image.LANCZOS)
over(f,im,(W-im.width)//2,285);cv2.imwrite('cv2.jpg',f,[1,95])
q=f.copy();cv2.rectangle(q,(0,240),(1079,1680),(0,0,255),6);cv2.imwrite('cv2_p.jpg',cv2.resize(np.hstack([f,q]),(1080,960),interpolation=cv2.INTER_AREA));print(im.size)
