from edkit import *
def pick(src,sc,z=1.08,dx=0,dy=0,r=0):
    q=Edit(src,0,[(0,1,1)]).grab(sc);q=zoom(q,z,dx,dy,r);q=grade(q,1.14,1.16,6);b=cv2.GaussianBlur(q,(0,0),2.2);return vig(cv2.addWeighted(q,1.7,b,-.7,0),.8)
def save(n,q,rows,cy,crop,cy2,extra=None,**k):
    if extra:extra(q)
    t=words(rows,**k);f=q.copy();over(f,t,(W-t.width)//2,cy-t.height//2);cv2.imwrite(f'{n}_mini.jpg',f,[1,93])
    c=q[crop:crop+1440].copy();over(c,t,(W-t.width)//2,cy2-t.height//2);cv2.imwrite(f'{n}_couv.jpg',c,[1,93]);h=lambda x:cv2.resize(x,(int(x.shape[1]*760/x.shape[0]),760),interpolation=cv2.INTER_AREA);return np.hstack([h(f),h(c)])
import importlib.util
sys.argv=['x','a3.mp4','1.47','none'];sp=importlib.util.spec_from_file_location('ea','edit_a.py');ea=importlib.util.module_from_spec(sp);sp.loader.exec_module(ea)
def nums(q):
    for n,x in((1,196),(2,540),(3,884)):im=ea.tag(n);over(q,im,x-im.width//2,1390-im.height//2)
o=[save('REAL',pick([('a3.mp4',1.47,-1)],2.2,1.04,0,40),['WHICH *ONE?*'],330,215,150,nums,size=200,big=220),
 save('WALL',pick([('b5.mp4',-8.30,-1)],11.9,1.06,0,150),['*MY* *WALL.*'],250,120,170,size=230,big=230,col=(255,88,66)),
 save('RACE',pick([('c4.mp4',-8.64,-1)],12.16,1.10,40,70),['TOO *EARLY.*'],300,190,140,size=190,big=214)]
cv2.imwrite('th.jpg',np.hstack(o),[1,90])
