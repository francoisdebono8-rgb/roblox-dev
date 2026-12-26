from huds6 import *
D8="/home/claude/roblox-dev/games/ninja-duel/assets/ui/v2/"
P=lambda n:cv2.imread(f"port/{n}.png",-1)
def bust(im,keep=.62,fade=.16):
    im=crop(im);im=im[:int(im.shape[0]*keep)].copy();h=im.shape[0];n=int(h*fade);im[h-n:,:,3]=(im[h-n:,:,3]*np.linspace(1,0,n)[:,None]**.8).astype(np.uint8);return im
def crop(im): a=im[...,3]>8;y,x=np.where(a);return im[y.min():y.max()+1,x.min():x.max()+1]
def quiet(im,k=.62):
    """the paving as it is asked for: its joints lighter, its stones closer to each other (contrast x .38), nothing else touched"""
    h,w=im.shape[:2];hs=cv2.cvtColor(im,cv2.COLOR_BGR2HSV);y=np.arange(h)[:,None]/h
    m=((hs[...,1]<120)&(y>.565)).astype(np.uint8)*255;m[int(h*.86):]=np.where(hs[int(h*.86):,:,1]<150,255,m[int(h*.86):])
    sk=cv2.inRange(hs,(8,40,200),(30,150,255))   # his skin, his shoes keep theirs
    blk=(hs[...,2]<46).astype(np.uint8)*255;keep=cv2.dilate(cv2.morphologyEx(cv2.bitwise_or(sk*0,blk),cv2.MORPH_OPEN,np.ones((9,9),np.uint8)),np.ones((9,9),np.uint8))
    m[keep>0]=0;m=cv2.morphologyEx(m,cv2.MORPH_CLOSE,np.ones((15,15),np.uint8));m=cv2.morphologyEx(m,cv2.MORPH_OPEN,np.ones((21,21),np.uint8));m[keep>0]=0
    m=cv2.GaussianBlur(m,(0,0),3).astype(np.float32)[...,None]/255
    low=cv2.GaussianBlur(cv2.bilateralFilter(im,9,60,9),(0,0),38).astype(np.float32);t=low*k+im.astype(np.float32)*(1-k)
    return (im*(1-m)+t*m).clip(0,255).astype(np.uint8)
def fight(k=0): return quiet(cv2.imread("cap/duel.jpg" if k==0 else "cap/impact.jpg"))
def bar(s,x,y,w,h,f,c,flip=False,back="#0C1020",lag=None):
    """a life is one stroke of the brush: what is lost stays as its dry trace"""
    d=path(trait(300,56,3,.10),1);tr=lambda g:(f"translate({x+w} {y}) scale(-{g*w/300:.4f} {h/56:.4f})" if flip else f"translate({x} {y}) scale({g*w/300:.4f} {h/56:.4f})")
    s.raw(f'<path id="fond" d="{d}" fill="{back}" opacity=".82" transform="{tr(1)}"/>')
    n=f"b{len(s.d)}"
    for g,cc in ((lag,"#F3EAD8"),(f,c)):
        if not g: continue
        s.d.append(f'<clipPath id="{n}{int(g*1000)}"><rect x="{(x+w-g*w) if flip else x}" y="{y-10}" width="{g*w}" height="{h+20}"/></clipPath>');s.raw(f'<g clip-path="url(#{n}{int(g*1000)})"><path id="vie" d="{d}" fill="{cc}" transform="{tr(1)}"/></g>')
def side(s,who,state,name,life,lag,ck,subs,flip,k=1.,W=1600):
    X=lambda x,w=0:(W-x-w) if flip else x
    s.img(tint(cv2.flip(STR,1) if flip else STR,NIGHT),X(96*k,560*k),20*k,560*k,112*k,"trait d'encre",.80)
    z=166*k;im=bust(P(f"{who}_{state}"));ww=z*im.shape[1]/im.shape[0]
    s.img(tint(DISC,"#2E427E" if not flip else "#5A2B3A"),X(8*k,178*k),6*k,178*k,178*k,"galet d'encre",.95);s.img(cv2.resize(im,(int(im.shape[1]*.6),int(im.shape[0]*.6)),interpolation=cv2.INTER_AREA),X(96*k-ww/2,ww),14*k,ww,z,f"portrait, {state}")
    s.t(X(196*k),49*k,name,max(12.5,24*k),800,IVORY,"end" if flip else "start")
    bar(s,X(188*k,430*k),58*k,430*k,30*k,life,"#F3EAD8" if False else "#5BC07A" if life>.35 else "#F0A63C",flip,lag=lag)
    bar(s,X(190*k,270*k),94*k,270*k,13*k,ck,"#6FB1F5",flip)
    for i in range(2): s.ic("sub",X((478+i*32)*k,26*k),90*k,26*k,IVORY,1 if i<subs else .3)
def hud(k=0,ph=False):
    W,H=(844,390) if ph else (1600,900);s=S(W,H,"HUD de combat"+(" (telephone)" if ph else "")+(", le coup porte" if k else ""));im=fight(k);h,w=im.shape[:2]
    if ph: c=int(w*390/844);im=im[60:60+c]
    s.img(im,0,0,W,H,"le duel (capture Studio)",1,".jpg",90);u=.52 if ph else 1
    side(s,"moi","focus" if not k else "rage","FORGESTUDIO",.82,.0,.62,2,False,u,W);side(s,"rival","calm" if not k else "hurt","THE WANDERER",.55 if not k else .31,.0 if not k else .55,.8,1,True,u,W)
    s.g("le round",W/2,0);s.img(tint(DISC,NIGHT),-46*u,14*u,92*u,92*u,"galet d'encre",.92);s.lame(0,42*u,"58",34*u,IVORY,False,1,"middle");s.t(0,126*u,"Round 1",max(11,17*u),700,IVORY,"middle",1,f'stroke="{NIGHT}" stroke-width="{5*u}" paint-order="stroke" stroke-linejoin="round"');s.e()
    if k:
        s.img(tint(cv2.rotate(cv2.imread("ink/sp_duels.png",0),cv2.ROTATE_180),IVORY),W*.40-130*u,H*.44-150*u,300*u,300*u,"l'impact",.92)
        s.g("la suite",W*(.60 if not ph else .60),H*.33,"rotate(-6)");s.lame(0,0,"7",120*u,IVORY,True,1,out=NIGHT,ow=16*u,shift=1.7);s.lame(84*u,62*u,"HITS",42*u,IVORY,True,1,out=NIGHT,ow=11*u);s.line(0,134*u,214*u,12*u);s.e()
    if ph:
        for x,y,q,i,kk in ((742,288,86,"strike",0),(674,332,50,"jump",0),(664,266,50,"dash",0),(700,204,50,"guard",0),(766,214,58,"heavy",0),(606,330,46,"sub",0)): seal(s,x,y,q,i)
        for i,(ic,cd) in enumerate((("fire",0),("wind",6),("lightning",0),("water",0))): seal(s,520-i*0+(-0)+[0,58,116,174][i]-0,150-0+0,44,ic,None,cd) if False else seal(s,[596,638,694,756][i],[262,196,144,130][i],48,ic,None,cd)
        s.img(tint(DISC,NIGHT),46,238,116,116,"manche",.42);s.img(tint(DISC,IVORY),78,266,54,54,"pouce",.92)
    else:
        for i,(ic,kk,cd,nm) in enumerate((("fire","1",0,"Fireball"),("wind","2",6,"Gale palm"),("lightning","3",0,"Thunder step"),("water","4",0,"Water wall"))):
            x=1128+i*106;seal(s,x,756,86,ic,kk,cd);s.t(x+43,862,nm,14.5,700,IVORY,"middle",1,f'stroke="{NIGHT}" stroke-width="4.5" paint-order="stroke" stroke-linejoin="round"')
        s.g("l'ultime",980,716);s.img(tint(DISC,"#F3EAD8"),0,0,126,126,"galet");s.ic("chakra",32,30,62,INK);s.key(-4,-4,"Y",30,IVORY,INK);s.trait(-4,118,134,26,RED,6,.3,-3);s.t(56,138,"Ready",16,700,"#fff","middle");s.e()
    return s.out(f"maq/combat{'-impact' if k else ''}{'-telephone' if ph else ''}.svg")
def night(s,c=NIGHT,x0=.5,x1=.5,left=False,op=1):
    W,H=s.w,s.h;s.raw(f'<path id="la nuit" opacity="{op}" d="'+(f"M0 0L{W*x0} 0L{W*x1} {H}L0 {H}Z" if left else f"M{W*x0} 0L{W} 0L{W} {H}L{W*x1} {H}Z")+f'" fill="{c}"/>')
def versus():
    s=S(1600,900,"L'affiche du duel");im=street("356238f5");s.img(cv2.GaussianBlur(im,(0,0),5),0,0,1600,900,"le village, flou",1,".jpg",80)
    night(s,"#1B2650",.62,.40,True,.96);night(s,"#3A1A2A",.62,.40,False,.96)
    s.d.append('<clipPath id="g"><path d="M0 0L992 0L640 900L0 900Z"/></clipPath><clipPath id="d"><path d="M992 0L1600 0L1600 900L640 900Z"/></clipPath>')
    s.raw('<g clip-path="url(#g)">');dots(s,0,0,60,34,17,lambda a,b:6*(1-a)*(1-b*.7),"#6F8BD2",.22);s.img(tint("ink/sp_duels.png","#4A66B8"),-160,60,1000,900,"coup de pinceau",.9);im=crop(P("moi_garde"));z=860;s.img(im,84,196,z*im.shape[1]/im.shape[0],z,"lui");s.e()
    s.raw('<g clip-path="url(#d)">');dots(s,820,0,50,34,17,lambda a,b:6*a*(1-b*.7),"#E08C7C",.20);s.img(tint(cv2.flip(cv2.imread("ink/sp_duels.png",0),1),"#8E3B52"),760,20,1000,900,"coup de pinceau",.9);im=crop(P("rival_garde"));w=z*im.shape[1]/im.shape[0];s.img(im,1540-w,120,w,z,"son rival");s.e()
    s.raw(f'<path id="la lame" d="M986 0L998 0L646 900L634 900Z" fill="{IVORY}"/>')
    s.g("les noms");s.lame(56,60,"FORGESTUDIO",74,IVORY,True,1,out=NIGHT,ow=16);s.t(60,176,"Chunin, 12 wins in a row",22,600,PALE);w=s.lame(1544,690,"THE WANDERER",74,IVORY,True,1,"end",out="#2A1220",ow=16);s.t(1544,806,"Wants your headband",22,600,"#F2C9BF","end");s.e()
    s.g("contre",816,450,"rotate(-8)");s.img(tint(DISC,IVORY),-92,-92,184,184,"galet");s.ic("duels",-52,-54,104,INK);s.e()
    s.t(700,862,"The great bridge, first to two rounds",20,600,"#F2C9BF");return s.out("maq/affiche.svg")
from menus6 import dots
def select():
    s=S(1600,900,"Le choix du combattant");im=street("23ae3f50");s.img(cv2.GaussianBlur(im,(0,0),6),0,0,1600,900,"le village, flou",1,".jpg",80);s.rect(0,0,1600,900,NIGHT,.55);night(s,NIGHT,.60,.42)
    s.raw(f'<path id="la lame" d="M948 0L964 0L678 900L668 900Z" fill="{IVORY}"/>');s.img(tint("ink/ridges.png","#5E79C4"),720,560,880,340,"les cretes",.26);dots(s,900,0,44,20,17,lambda a,b:6*(1-b)*a,IVORY,.10)
    s.img(tint("ink/sp_techniques.png","#4A66B8"),-20,30,880,880,"coup de pinceau",.85);im=crop(P("moi_garde"));z=800;s.img(im,90,120,z*im.shape[1]/im.shape[0],z,"le combattant choisi")
    names=[("naruto","THE LOUDMOUTH",1),("sasuke","THE AVENGER",1),("lee","THE HARD WORKER",1),("neji","THE FATED GENIUS",0),("gaara","THE SAND",0),("kakashi","THE COPYCAT",0),("itachi","THE MIRAGE",0),("minato","THE FLASH",0)]
    s.g("les huit")
    for i,(f,n,own) in enumerate(names):
        x=930+(i%4)*150-(i//4)*60;y=150+(i//4)*164;on=i==2;z=132 if on else 118;s.img(tint(DISC,IVORY if on else "#26315C"),x-z/2+59,y-z/2+59,z,z,"galet",1);a=cv2.imread(D8+f"nd_face_{f}.png",-1);s.img(cv2.resize(a,(220,220),interpolation=cv2.INTER_AREA),x+59-z*.40,y+59-z*.42,z*.80,z*.80,n,1 if own else .45)
        if not own: s.ic("padlock",x+80,y+78,30,IVORY,.9)
    s.e()
    s.g("sa fiche",0,0);s.lame(842,498,"THE HARD WORKER",50,IVORY,True);s.line(840,560,560,12);s.t(842,606,"No ninjutsu. Only work, and a kick you hear before you see it.",19,500,PALE)
    for i,(n,v) in enumerate((("Taijutsu",.95),("Speed",.8),("Range",.25),("Chakra",.35))):
        x=836-i*12+(i%2)*0;y=640+i*36;s.t(830-i*12,y+16,n,17,600,IVORY);bar(s,930-i*12,y,300,20,v,"#F3EAD8",back="#2A3560")
    s.e()
    for i,(ic,n) in enumerate((("wind","Leaf whirlwind"),("dash","Second wind"),("strike","Drunken fist"))): seal(s,1290,632+i*54,46,ic,None,0,True,"#2E427E");s.t(1350,662+i*54,n,18,600,IVORY)
    s.trait(1240,806,300,66,RED,2,.3);s.t(1376,848,"Fight with him",23,700,"#fff","middle");s.lame(842,56,"WHO DO YOU FOLLOW?",34,IVORY,False,.95) if False else s.lame(1000,56,"CHOOSE YOUR FIGHTER",34,IVORY,False,.95);return s.out("maq/combattants.svg")
def over(win=True):
    s=S(1600,900,"Victoire" if win else "Defaite");im=fight(1);s.img(cv2.GaussianBlur(im,(0,0),4) if win else cv2.cvtColor(cv2.cvtColor(cv2.GaussianBlur(im,(0,0),4),cv2.COLOR_BGR2GRAY),cv2.COLOR_GRAY2BGR),0,0,1600,900,"le terrain",1,".jpg",80)
    c=IVORY if win else "#10142A";s.raw(f'<path id="la bande" d="M0 300L1600 120L1600 700L0 880Z" fill="{c}" opacity="{.97 if win else .93}"/><path id="fil" d="M0 286L1600 106L1600 114L0 294ZM0 886L1600 706L1600 714L0 894Z" fill="{NIGHT if win else IVORY}"/>')
    if win: dots(s,700,90,56,40,17,lambda a,b:6.4*a*(1-abs(b-.5)*1.4),NIGHT,.12)
    s.img(tint("ink/sp_map.png" if win else "ink/sp_dressing.png","#2E427E" if win else "#3A4676"),760,10,900,900,"coup de pinceau",.95);n="moi_victoire" if win else "moi_genou";im=crop(P(n));z=900 if win else 700;w=z*im.shape[1]/im.shape[0];s.img(im,1210-w/2,40 if win else 190,w,z,"lui")
    k=NIGHT if win else IVORY
    s.g("le verdict",96,400 if win else 420,"rotate(-6.4)");W=s.lame(0,0,"VICTORY" if win else "DEFEATED",150 if win else 128,k,True,1,shift=1.8,gap=.62)
    if win: s.line(6,174,W,18)
    s.e()
    s.g("ce qu'il gagne",120,664 if win else 640,"rotate(-6.4)");s.t(0,0,"Two rounds to one, 1 min 42" if win else "He had 12% left. You were that close.",24,600,k)
    L=(("shop","+180"),("trophy","+22"),("techniques","+1 page")) if win else (("shop","+40"),("trophy","-9"),("strike","Best combo 7"))
    x=0
    for ic,t in L: s.ic(ic,x,26,34,k);s.t(x+46,52,t,26,700,k);x+=70+len(t)*15.5+30
    s.e()
    s.trait(1240,790,320,70,RED,2,.3);s.t(1386,834,"Fight again" if win else "Take your revenge",23,700,"#fff","middle");s.t(60,850,"Back to the village",21,600,NIGHT if win else IVORY);return s.out("maq/victoire.svg" if win else "maq/defaite.svg")
def dojo():
    """his scrolls, hung in the dojo: one is a technique; the line between them is what leads to what"""
    s=S(1600,900,"Le dojo, ses techniques");s.rect(0,0,1600,900,NIGHT,1);s.img(tint("ink/ridges.png","#4A66B8"),0,430,1600,470,"les cretes",.28);dots(s,0,0,96,14,17,lambda a,b:5.6*(1-b),IVORY,.08)
    s.lame(64,54,"TECHNIQUES",56,IVORY,True);s.line(62,122,410,12);s.ic("chakra",1310,50,34,IVORY);s.t(1356,76,"3 pages to spend",22,700,IVORY)
    T=[("fire","Fireball",2,170,330),("fire","Phoenix rain",1,450,250),("fire","Dragon breath",0,730,200),("lightning","Thunder step",1,450,520),("lightning","Storm blade",0,730,470),("wind","Gale palm",3,170,600),("wind","Vacuum cut",0,730,690)]
    def th(a,b): x0,y0,x1,y1=T[a][3]+58,T[a][4],T[b][3]-58,T[b][4];s.path(path(stroke([(x0,y0),((x0+x1)/2,(y0*2+y1)/3+6),(x1,y1)],.9,.5,7),1),IVORY if T[b][2] else "#5A6796",0,0,1,.85,"fil d'encre")
    for a,b in ((0,1),(1,2),(1,4) if False else (3,4),(0,3),(5,3) if False else (5,6)): th(a,b)
    for i,(ic,n,l,x,y) in enumerate(T):
        on=i==3;s.g(n,x,y,"rotate(%s)"%(-2+i%3*2))
        if on: s.img(tint("ink/sp_shop.png","#4A66B8"),-170,-160,340,340,"coup de pinceau",.8)
        h=150 if l or on else 110;s.pan(-50,-h/2+8,100,h-10,LINEN if l or on else "#38446F");s.rect(-60,-h/2-6,120,16,"#0B0F1E" if l or on else "#232C52",1,6,"rouleau");s.rect(-66,-h/2-3,132,10,WOOD if l or on else "#232C52",1,4,"bois");s.ic(ic,-30,-h/2+26,60,INK if l or on else "#8C99C8")
        for q in range(3): s.path("M0 -7L6 0L0 7L-6 0Z",INK if (l or on) else "#8C99C8",(q-1)*20,h/2-24,1,1 if q<l else .22,"rang")
        s.e();s.t(x,y+(h/2)+28,n,17,600,IVORY if l or on else "#9AA6CF","middle")
    s.g("la page",1000,176);s.img(cv2.resize(cv2.imread("own/techniques_b.png",-1),(620,620),interpolation=cv2.INTER_AREA),40,-10,520,520,"le rouleau",.0);s.pan(0,0,520,600,LINEN);s.ic("lightning",36,40,64);s.lame(118,48,"THUNDER STEP",38,INK,True);s.line(116,98,346,10);s.t(38,152,"You are behind him before he hears it.",20,600,SOFT)
    for i,(a,b,c) in enumerate((("Damage","14","18"),("Chakra","30","26"),("Back in","8 s","7 s"))): y=208+i*46;s.t(38,y,a,20,500,SOFT);s.t(300,y,b,20,600,SOFT,"end");s.ic("dash",322,y-17,20,SOFT);s.t(420,y,c,23,700,INK,"end")
    s.img(cv2.resize(cv2.imread("/tmp/dz/v5/ink/signs.png",-1)[380:],(400,360),interpolation=cv2.INTER_AREA),250,346,250,226,"les signes");s.trait(36,496,230,60,RED,2,.3);s.t(140,534,"Learn, 1 page",20,700,"#fff","middle");s.e()
    return s.out("maq/dojo.svg")
WOOD="#6E4028"
def progress():
    s=S(1600,900,"La progression, la montee vers la Porte");s.rect(0,0,1600,900,NIGHT,1);dots(s,0,0,96,20,17,lambda a,b:5.6*(1-b)*(.3+.7*a),IVORY,.08);s.img(tint("ink/ridges.png","#6F8BD2"),-40,330,1680,590,"les cretes",.40)
    im=cv2.imread("own/map_b.png",-1);s.img(tint("ink/sp_map.png","#4A66B8"),1010,20,600,600,"coup de pinceau",.9);s.img(cv2.resize(im,(620,620),interpolation=cv2.INTER_AREA),1040,40,520,520,"la Porte")
    s.lame(64,54,"CHUNIN",96,IVORY,True);s.line(62,166,430,16);s.t(66,216,"340 more to reach Jonin",23,600,PALE)
    P_=[(90,770),(330,740),(560,650),(780,660),(980,560),(1190,520)];s.path(path(stroke(P_,.8,.9,12),1),"#42507F",0,0,1,1,"le chemin");s.path(path(stroke(P_[:3]+[(660,652)],.8,1,12),1),IVORY,0,0,1,1,"ce qu'il a fait")
    for i,((x,y),n) in enumerate(zip(P_,("Academy","Genin","Chunin","Jonin","Anbu","Kage"))):
        done=i<=2;z=96 if i==2 else 70;s.img(tint(DISC,IVORY if done else "#26315C"),x-z/2,y-z/2,z,z,"galet");s.ic("map" if i==5 else "trophy" if i>2 else "duels",x-z*.26,y-z*.27,z*.52,INK if done else "#8C99C8");s.t(x,y+z/2+26,n,18,700,IVORY if done else "#9AA6CF","middle")
    im=bust(P("moi_smug"));s.img(im,560-105*im.shape[1]/im.shape[0],392,210*im.shape[1]/im.shape[0],210,"lui");s.g("ce qui vient",64,280);s.t(0,20,"At Jonin",19,600,PALE)
    for i,(ic,t) in enumerate((("dressing","The captain's vest"),("techniques","A second nature"),("players","Ranked tournaments"))): s.ic(ic,0,44+i*50,34,IVORY);s.t(50,69+i*50,t,20,600,IVORY)
    s.e();return s.out("maq/progression.svg")
if __name__=="__main__":
    f=[hud(),hud(1),hud(0,True),versus(),select(),over(),over(False),dojo(),progress()];shots(f)
    r=lambda n,w:(lambda a:cv2.resize(a,(w,int(a.shape[0]*w/a.shape[1])),interpolation=cv2.INTER_AREA))(cv2.imread(f"maq/{n}.png"))
    N=[("combat","combat-impact"),("affiche","combattants"),("victoire","defaite"),("dojo","progression")]
    for i in (0,2): cv2.imwrite(f"d{i}.jpg",np.vstack([np.hstack([r(a,1000) for a in p]) for p in N[i:i+2]]))
