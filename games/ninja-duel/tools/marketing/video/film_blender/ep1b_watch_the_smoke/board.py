import sys,cv2,numpy as np
from PIL import Image,ImageDraw,ImageFont
sys.path.insert(0,'../j22')
F='/home/claude/cm/fonts/';w,h=480,853;g=16;cap=92
C=[('k/k1.jpg','La vague','Trente clones, un seul homme'),('k/k2.jpg','La mêlée','Il en prend trois à la fois'),('k/k3.jpg','La lame','Un tour de sabre, ils éclatent'),('k/k4.jpg','Le calme','Il croit que c’est fini'),('k/k5.jpg','Le piège','Chaque clone a laissé un papier'),('k/k6.jpg','Le signe','Le vrai était sur le toit'),('k/k7.jpg','L’explosion','Toute la rue saute'),('k/k8.jpg','Il revient','Il sort des flammes'),('k/k9.jpg','Le choc','Kunai contre sabre'),('k/k10.jpg','Le feu coupé','Il tranche la boule de feu'),('k/k11.jpg','Le coup final','Il était juste derrière')]
W=3*w+4*g;H=4*(h+cap)+5*g+110;im=Image.new('RGB',(W,H),(20,18,22));d=ImageDraw.Draw(im);f=lambda n,s:ImageFont.truetype(F+n,s)
d.text((g+4,18),'ÉPISODE 1 : WATCH THE SMOKE.',font=f('BigShouldersDisplay-Black.ttf',72),fill=(246,236,214))
for i in range(12):
    x=g+(i%3)*(w+g);y=110+g+(i//3)*(h+cap+g)
    if i<11:a=Image.open(C[i][0]).resize((w,h),Image.LANCZOS);t,s=C[i][1:];n=f'{i+1}. '
    else:
        a=Image.new('RGB',(w,h),(58,30,28));tg=Image.open('tag.png').resize((360,720),Image.LANCZOS);a.paste(tg,((w-360)//2,(h-720)//2));t,s,n='Le papier explosif','Notre dessin, kanji 爆','';s='Notre dessin'
    im.paste(a,(x,y));d.text((x+2,y+h+8),n+t,font=f('Figtree-ExtraBold.ttf',32),fill=(255,196,120));d.text((x+2,y+h+48),s,font=f('Figtree-SemiBold.ttf',27),fill=(226,220,212))
im.save('/tmp/board.jpg',quality=90);im.resize((W//2,H//2),Image.LANCZOS).save('/tmp/board_s.jpg',quality=88)
import os;os.makedirs('/mnt/user-data/outputs/serie/ep1b',exist_ok=True);im.save('/mnt/user-data/outputs/serie/ep1b/EP1_WATCH_THE_SMOKE_images_cles.jpg',quality=90)
