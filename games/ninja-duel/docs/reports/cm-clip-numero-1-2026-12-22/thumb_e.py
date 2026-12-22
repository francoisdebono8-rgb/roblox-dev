from edkit import *
src=open('thumbs.py').read().split('if __name__')[0].split('\n',1)[1];exec(src)
q=pick([('e4.mp4',-9.98,-1)],14.95,1.16,60,150)
t=save('NUM',q,['STAY *#1?*'],196,0,190,size=190,big=280,col=(255,214,40))
cv2.imwrite('th.jpg',t,[1,90])
