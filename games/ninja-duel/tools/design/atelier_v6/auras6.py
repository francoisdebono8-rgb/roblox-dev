# The ten auras of the dressing room, drawn on linen (review of 26/12: "les auras avec leurs petits bonshommes noirs, tres provisoires"):
# him in his white jacket (the ink rendering, as on its neighbours of the rail), as on the drawings of the gestures, and round him what the aura REALLY does in the game (Client/MeritAuraFX, Client/ShopAuraFX), in the ink of the techniques (powers6.py).
#   python3 auras6.py [name,...]  -> au/<name>.png (600 x 900, alpha), then `python3 auras6.py --lua` -> Client/InkAura.luau
import sys,os,math;sys.path.insert(0,"/tmp/dz/v5");sys.path.insert(0,"/tmp/dz/v6")
import powers6 as W
from powers6 import *
LG=dict(RightHip=(14,-4,10),LeftHip=(8,6,-12),RightKnee=(-24,0,0),LeftKnee=(-20,0,0),RightAnkle=(10,0,-9),LeftAnkle=(12,0,11))
POW=dict(Waist=(4,-4,0),Neck=(-10,5,0),Right=(10,0,30),RightElbow=(62,0,-26),RightWrist=(0,0,0),Left=(6,0,-32),LeftElbow=(66,0,26),**LG)
CALM=dict(Waist=(0,4,-3),Neck=(2,-12,2),Right=(5,0,9),RightElbow=(14,0,0),Left=(-3,0,-10),LeftElbow=(16,0,0),**LG)
PALM=dict(Waist=(2,-6,3),Neck=(14,-14,-6),Right=(58,-8,16),RightElbow=(52,0,20),RightWrist=(-24,0,0),Left=(-6,0,-13),LeftElbow=(22,0,0),**LG)
CROSS=dict(Waist=(3,0,0),Neck=(-6,10,3),Right=(38,34,-6),RightElbow=(84,0,-34),Left=(34,-34,6),LeftElbow=(92,0,34),**LG)
WHO=dict(calm=(CALM,"calm"),pow=(POW,"focus"),shut=(POW,"shut"),palm=(PALM,"joy"),cross=(CROSS,"smug"),look=(PALM,"wow"))
CAM,AT=(-3.2,11.6,-.4),(0,0,.05)
def him(k,y=238,z=.70):
    j,f=WHO[k];m=man("au_"+k,j,f,CAM,AT,(.45,.8,.6),52,"jacket","HairShort",(46,48,66));m=cv2.imread(f"pow/m_au_{k}_ink.png",-1);c=m[...,:3].astype(int);h=(c[...,2]-np.maximum(c[...,0],c[...,1])>40);m[h]=np.c_[(c[h]*(.62,.24,.16)+np.outer(c[h][:,2],(.55,.10,.0))).clip(0,255),m[h][:,3]].astype(np.uint8);return put(m,z,450-450*z,y)
P1=lambda x,y,a,n:(x+n*math.cos(math.radians(a)),y+n*math.sin(math.radians(a)))
def ring(l,C,y=804,rx=212,ry=44,w=15):
    for k,c,q in ((1,INK,w+9),(1,C[0],w),(1,C[2],w*.36)):
        l.c.save();l.c.translate(450,y);l.c.scale(1,ry/rx);l.c.new_path();l.c.arc(0,0,rx*k,0,math.tau);l.c.restore();l.c.set_source_rgba(*[v/255 for v in c],1);l.c.set_line_width(q);l.c.stroke()
def lick(l,x,y,h,w,C,sway=14,seed=0,line=9):
    q=R(seed);s=sway*(1 if seed%2 else -1);layers(l,lambda k:tongue([(x,y),(x+s,y-h*.32*(.5+.5*k)),(x-s*.8,y-h*.68*(.45+.55*k)),(x+s*.5,y-h*(.35+.65*k))],w*k),C,line)
VI=((74,70,196),(140,140,246),(228,232,255));GO=((226,150,40),(250,204,92),(255,244,196))
def feet(b,f,C,z=1.):
    for i,(x,h,w) in enumerate(((286,150,58),(338,205,72),(396,128,56),(504,130,56),(560,215,74),(616,150,56))): lick(b if i in (1,2,3,4) else b,x,812,h*z,w*z,C,16,i)
    for i,(x,h,w) in enumerate(((372,74,42),(452,60,38),(534,80,42))): lick(f,x,836,h*z,w*z,C,10,i+3)
def mantle(b,C,k=1.,seed=2):
    q=R(seed);s=[]
    for i,(x,y) in enumerate(((292,560),(268,430),(300,330),(352,240),(410,190),(490,190),(548,240),(600,330),(632,430),(608,560))):
        h=(150+60*math.sin(i*.35*math.pi)+q.uniform(-16,30))*k;s.append((x,y+40,h,86))
    for i,(x,y,h,w) in enumerate(s): b.poly(tongue([(x,y),(x+(x-450)*.10,y-h*.4),(x+(x-450)*.02+(12 if i%2 else -12),y-h)],w),INK,12)
    P=[(300,800),(262,620),(246,440),(292,300),(372,206),(450,180),(528,206),(608,300),(654,440),(638,620),(600,800)];b.poly(cr(P,12).tolist(),INK,12)
    for t,c in ((1.,C[0]),(.74,C[1]),(.44,C[2])):
        for i,(x,y,h,w) in enumerate(s): b.poly(tongue([(x+(450-x)*(1-t)*.25,y+20*(1-t)),(x+(x-450)*.10*t,y-h*.4*t),(x+(x-450)*.02+(12 if i%2 else -12),y-h*t)],w*t),c)
        b.poly(cr([(450+(x-450)*(.80+.20*t),y+(1-t)*46) for x,y in P],12).tolist(),c)
def leaf(l,x,y,r,a,C,line=7):
    A=math.radians(a);T=lambda u,v:(x+u*math.cos(A)-v*math.sin(A),y+u*math.sin(A)+v*math.cos(A))
    top=[T(-r,0),T(-r*.3,-r*.46),T(r*.4,-r*.40),T(r,0)];bot=[T(r,0),T(r*.4,r*.40),T(-r*.3,r*.46),T(-r,0)];l.poly(cr(top,8).tolist()+cr(bot,8).tolist(),C[0],line);l.poly(cr(top,8).tolist(),C[1])
def petal(l,x,y,r,a,line=7):
    A=math.radians(a);T=lambda u,v:(x+(u*math.cos(A)-v*math.sin(A))*r,y+(u*math.sin(A)+v*math.cos(A))*r)
    P=cr([T(-1,0),T(-.35,-.62),T(.55,-.60),T(1.02,-.22)],7).tolist()+[T(.72,0)]+cr([T(1.02,.22),T(.55,.60),T(-.35,.62),T(-1,0)],7).tolist();l.poly(P,(244,150,186),line);l.poly(cr([T(-1,0),T(-.35,-.62),T(.55,-.60),T(1.02,-.22)],7).tolist()+[T(.72,0)],(253,206,222))
def none(): b=L();b.poly([(450+176*math.cos(a),806+30*math.sin(a)) for a in np.linspace(0,math.tau,60)],(198,184,156));return b,him("calm"),L()
def ember(): b,f=L(),L();ring(b,FIRE);feet(b,f,FIRE);[star_(f,x,y,r,FIRE) for x,y,r in ((236,560,13),(662,500,15),(284,420,10),(616,640,11))];return b,him("pow"),f
def star_(l,x,y,r,C): l.poly([(x,y-r*1.5),(x+r*.8,y),(x,y+r*1.5),(x-r*.8,y)],C[1],6)
def storm(): b,f=L(),L();ring(b,VI);mantle(b,VI,1.);feet(b,f,VI,.86);return b,him("pow"),f
def legend():
    b,f=L(),L();ring(b,GO,w=18);mantle(b,GO,1.18,5);feet(b,f,GO,.95);G=((92,150,70),(150,196,96))
    for x,y,r,a in ((226,650,30,-60),(676,600,32,-120),(214,400,27,-30),(684,360,29,-140),(276,196,24,-70),(630,170,26,-110)): leaf(f,x,y,r,a,G)
    return b,him("shut"),f
def sakura():
    b,f=L(),L()
    for x,y,r,a in ((262,150,36,30),(400,84,28,100),(560,120,38,60),(668,250,30,140),(214,330,30,80),(664,520,34,20),(236,560,33,120),(650,740,28,70)): petal(b,x,y,r,a)
    for x,y,r,a in ((296,700,38,150),(610,392,30,40),(330,404,26,60)): petal(f,x,y,r,a)
    return b,him("palm"),f
def inkwash():
    b,f=L(),L();D=((30,30,38),(66,66,82),(112,114,134))
    for P,w in (([(356,420),(262,360),(286,250),(196,150),(230,60)],92),([(330,440),(214,440),(196,330),(132+70,250)],62),([(400,380),(352,260),(410,150),(352,52)],66),([(544,420),(640,360),(610,250),(704,150),(668,56)],92),([(570,440),(686,440),(706,330),(700,240)],62),([(500,380),(548,260),(490,140),(552,48)],66)): layers(b,lambda k,P=P,w=w:tongue(P,w*k),D,8)
    q=R(4)
    for i in range(12): x,y=q.uniform(190,710),q.uniform(70,330);r=q.uniform(5,12);b.poly([(x+r*math.cos(a),y+r*math.sin(a)) for a in np.linspace(0,math.tau,14)],D[0])
    return b,him("cross"),f
def fireflies():
    b,f=L(),L();Y=((214,178,52),(250,226,110),(255,252,214))
    def go(l,x,y,r):
        for k,c,a in ((2.5,Y[1],.30),(1.7,Y[1],.45)): l.poly([(x+r*k*math.cos(t),y+r*k*math.sin(t)) for t in np.linspace(0,math.tau,30)],c,0,a)
        for k,c in ((1,INK),(.80,Y[0]),(.62,Y[2])): l.poly([(x+r*k*math.cos(t),y+r*k*math.sin(t)) for t in np.linspace(0,math.tau,24)],c)
    def orb(l,a0,a1,rx,ry,y,w):
        P=[(450+rx*math.cos(math.radians(a)),y+ry*math.sin(math.radians(a))) for a in np.linspace(a0,a1,9)];l.poly(tongue(P,w)[:],INK,5);l.poly(tongue(P,w),Y[1]);return P[0]
    for l,a0,a1,rx,ry,y,w in ((b,-20,-150,232,60,530,13),(f,160,42,226,58,560,15),(b,-40,-140,190,44,380,10),(f,150,70,214,52,690,12)): x0=orb(l,a0,a1,rx,ry,y,w);go(l,*x0,24)
    for x,y,r in ((240,250,17),(642,210,20),(300,120,13),(576,96,14)): go(b,x,y,r)
    return b,him("look"),f
def frost():
    b,f=L(),L();I_=((122,186,226),(186,224,246),(244,252,255))
    def gem(l,x,y,h,w,a):
        A=math.radians(a);T=lambda u,v:(x+u*math.cos(A)+v*math.sin(A),y+u*math.sin(A)-v*math.cos(A));l.poly([T(-w,0),T(-w*.8,h*.62),T(0,h),T(w*.8,h*.62),T(w,0)],I_[1],9);l.poly([T(0,0),T(0,h),T(w*.8,h*.62),T(w,0)],I_[0]);l.poly([T(-w*.55,h*.12),T(-w*.45,h*.55),T(-w*.12,h*.70),T(-w*.15,h*.12)],I_[2])
    for x,h,w,a in ((250,170,30,-30),(312,250,36,-13),(588,264,38,12),(652,176,30,30)): gem(b,x,822,h,w,a)
    for x,y,r,s in ((270,806,58,1),(360,822,66,2),(462,830,70,3),(566,822,64,4),(644,806,54,5)): f.poly(blob(x,y,r,s,8,.10,None,.52),INK,8)
    for k,c in ((1.,I_[1]),(.66,I_[2])):
        for x,y,r,s in ((270,806,58,1),(360,822,66,2),(462,830,70,3),(566,822,64,4),(644,806,54,5)): f.poly(blob(x,y-6*(1-k),r*k,s,8,.10,None,.52),c)
    for x,y,r in ((236,480,20),(664,430,22),(286,300,14),(612,250,16)):
        for t in range(3):
            a=math.radians(t*60+90);f.c.set_line_width(12);f.c.set_source_rgba(*[v/255 for v in INK],1);f.c.move_to(x-r*math.cos(a),y-r*math.sin(a));f.c.line_to(x+r*math.cos(a),y+r*math.sin(a));f.c.stroke()
        for t in range(3):
            a=math.radians(t*60+90);f.c.set_line_width(5.5);f.c.set_source_rgba(*[v/255 for v in I_[2]],1);f.c.move_to(x-r*math.cos(a),y-r*math.sin(a));f.c.line_to(x+r*math.cos(a),y+r*math.sin(a));f.c.stroke()
    return b,him("cross"),f
def thunder():
    b,f=L(),L()
    bolts(b,[bolt((370,400),(210,130),3,34,6),bolt((420,330),(380,40),5,28,6),bolt((530,400),(690,130),7,34,6),bolt((480,330),(530,40),9,28,6),bolt((340,470),(190,420),11,24,5),bolt((560,470),(712,420),13,24,5),bolt((350,600),(212,690),15,22,5),bolt((550,600),(690,690),17,22,5)])
    bolts(f,[bolt((320,392),(452,352),21,18,5,.2),bolt((452,352),(584,394),22,18,5,.2)]);return b,him("pow"),f
def shadow():
    b,f=L(),L();Z=((52,34,78),(98,66,142),(154,118,196))
    for P,w in (([(330,810),(236,720),(270,600),(196,480)],96),([(400,800),(330,660),(380,540),(316,420)],84),([(570,810),(664,720),(630,600),(704,480)],96),([(500,800),(570,660),(520,540),(584,420)],84)): layers(b,lambda k,P=P,w=w:tongue(P,w*k),Z,9)
    F=((262,800,54,1),(350,818,68,2),(452,828,72,3),(554,818,66,4),(642,800,54,5));[f.poly(blob(x,y,r,s,8,.12,None,.60),INK,9) for x,y,r,s in F]
    for k,c in ((1.,Z[0]),(.70,Z[1]),(.38,Z[2])): [f.poly(blob(x,y-8*(1-k),r*k,s,8,.12,None,.60),c) for x,y,r,s in F]
    for P,w in (([(396,800),(352,740),(392,676)],40),([(512,800),(556,730),(510,664)],42)): layers(f,lambda k,P=P,w=w:tongue(P,w*k),Z,7)
    return b,him("cross"),f
A_=dict(AuraNone=none,AuraEmber=ember,AuraStorm=storm,AuraLegend=legend,AuraSakura=sakura,AuraInk=inkwash,AuraFireflies=fireflies,AuraFrost=frost,AuraThunder=thunder,AuraShadow=shadow)
def lua():
    """the same small form as Client/InkPictures (4 bits a channel, turned by half on both axes for the linen's planar texture), its own module: opened only by the dressing room's aura rail"""
    import base64;from backports import zstd
    o="-- Generated by tools/design/atelier_v6/auras6.py (DESIGN 26/12, V8). Do not edit: re-run the script.\n-- The auras drawn on linen, by the id of the look (Shared/CatalogStyle, Shared/Catalog); same form as Client/InkPictures.\nreturn {\n"
    for n in A_:
        a=cv2.imread(f"au/{n}.png",-1);LN=np.array([204,221,238]);q=a[...,3:].astype(float)/255;c=(a[...,:3]*q+LN*(1-q));sq=np.zeros((960,960,3));sq[:]=LN;sq[30:930,180:780]=c
        im=np.roll(cv2.resize(sq.astype(np.uint8),(384,384),interpolation=cv2.INTER_AREA)[:,::-1],(192,192),(0,1));q=((np.dstack([im,np.full((384,384),255,np.uint8)]).astype(int)+8)//17).clip(0,15).astype(np.uint8)[...,[2,1,0,3]]
        d=base64.b64encode(zstd.compress((q[...,0]|(q[...,1]<<4)).tobytes()+(q[...,2]|(q[...,3]<<4)).tobytes(),19)).decode();o+=f'\t{n}={{384,384,"{d}"}},\n'
    open("/home/claude/roblox-dev/games/ninja-duel/src/Client/InkAura.luau","w").write(o+"}\n");print("InkAura",len(o)//1000,"k")
def chakra():
    """white: it is told its colour in the game (ImageColor3); it climbs from his two fists (he stands before it)"""
    b=L();C=((150,150,150),(206,206,206),(255,255,255))
    for s in (-1,1):
        X=lambda u:450+s*u
        for i,(x,y,h,w) in enumerate(((118,470,150,54),(196,476,170,58),(152,470,300,84))): lick(b,X(x),y,h,w,C,22,i+(1 if s>0 else 2),8)
        layers(b,lambda k,s=s:tongue([(X(150),440),(X(250),380),(X(236),250),(X(160),150)],46*k),C,8)
        for x,y,r in ((250,200,11),(120,96,9),(270,330,8)): star_(b,X(x),y,r,C)
    return b
def flame():
    """white, for the five natures: the mantle of the level gained (Client/GainInk), told its colour in the game (ImageColor3)"""
    C=((150,150,150),(206,206,206),(255,255,255));b,f=L(),L();ring(b,C);mantle(b,C,1.);feet(b,f,C,.86);return b,None,f
FX=dict(Flame=flame,Ember=ember,Storm=storm,Legend=legend,Sakura=sakura,Ink=inkwash,Fireflies=fireflies,Frost=frost,Thunder=thunder,Shadow=shadow)
def fx():
    """the same auras without him: they rise behind the real one, on the tailor's cloth (Client/Dressing, D:shine) -> Client/InkFlare.luau"""
    import base64;from backports import zstd
    global him;him=lambda k,y=238,z=.70:None
    o="-- Generated by tools/design/atelier_v6/auras6.py --fx (DESIGN 26/12, V8). Do not edit: re-run the script.\n-- What an aura and a chakra are, drawn without him: they rise behind him in the dressing room. Same form as Client/InkPictures.\nreturn {\n";T=[]
    for n in [*FX,"Chakra"]:
        if n=="Chakra": a=chakra().im()
        else: b,_,f=FX[n]();a=over(b.im(),f.im())
        a=brushed(a,7)[:,150:750] if n!="Chakra" else a[:,150:750];cv2.imwrite(f"au/fx_{n}.png",a)
        q=a.astype(float);k=q[...,3:]/255;pm=cv2.resize(np.dstack([q[...,:3]*k,k*255]),(288,432),interpolation=cv2.INTER_AREA);al=pm[...,3:];im=np.dstack([np.where(al>2,pm[...,:3]*255/np.maximum(al,1),24),al])
        v=((im+8)//17).clip(0,15).astype(np.uint8)[...,[2,1,0,3]];v[v[...,3]==0]=(1,1,1,0)
        d=base64.b64encode(zstd.compress((v[...,0]|(v[...,1]<<4)).tobytes()+(v[...,2]|(v[...,3]<<4)).tobytes(),19)).decode();o+=f'\tFlare{n}={{288,432,"{d}"}},\n'
        g=np.array([48,26,20] if n not in ("Ink","Shadow") else [204,221,238]);T.append((im[...,:3]*(al/255)+g*(1-al/255)).clip(0,255).astype(np.uint8))
    open("/home/claude/roblox-dev/games/ninja-duel/src/Client/InkFlare.luau","w").write(o+"}\n");print("InkFlare",len(o)//1000,"k");T+=[T[0]*0]*(-len(T)%6);cv2.imwrite("fx.jpg",np.vstack([np.hstack(T[i:i+6]) for i in range(0,len(T),6)]))
if __name__=="__main__":
    os.makedirs("au",exist_ok=True);w=[a for a in sys.argv[1:] if a[0]!="-"]
    if "--lua" in sys.argv: lua();sys.exit()
    if "--fx" in sys.argv: fx();sys.exit()
    for n in (w[0].split(",") if w else A_):
        b,m,f=A_[n]();o=over(over(b.im(),m),f.im());cv2.imwrite(f"au/{n}.png",brushed(o,7)[:,150:750]);print("OK",n,flush=True)
    T=[]
    for n in A_:
        a=cv2.imread(f"au/{n}.png",-1).astype(float);q=a[...,3:]/255;T.append(cv2.resize(a[...,:3]*q+np.array([204,221,238])*(1-q),(300,450),interpolation=cv2.INTER_AREA))
    big=np.vstack([np.hstack(T[:5]),np.hstack(T[5:])]);tiny=np.hstack([cv2.resize(t,(84,126),interpolation=cv2.INTER_AREA) for t in T]);tiny=cv2.copyMakeBorder(tiny,0,0,0,big.shape[1]-tiny.shape[1],cv2.BORDER_CONSTANT,value=(204,221,238));cv2.imwrite("au.jpg",np.vstack([big,tiny]))
