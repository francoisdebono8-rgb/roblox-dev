from edkit import *
src=open('thumbs.py').read().split('if __name__')[0].split('\n',1)[1];exec(src)
q=pick([('r5.mp4',-500,-1)],504.6,1.16,60,150)
t=save('NUMR',q,['STAY *#1?*'],196,0,190,size=190,big=280,col=(255,214,40))
cv2.imwrite('th.jpg',t,[1,90])
