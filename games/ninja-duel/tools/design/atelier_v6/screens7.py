# The screens that are still mock-ups, after the review of 26/12: the lens near, the techniques drawn by what they do, a rank that is a moment, each one on a computer and on a phone
from duels6 import *
import duels6
PW=lambda n:cv2.imread(f"pow/{n}.png",-1)
FACE=lambda f:cv2.imread(D8+f"nd_face_{f}.png",-1)
def fg(im,rects):
    s=cv2.resize(im,None,fx=.4,fy=.4,interpolation=cv2.INTER_AREA);M=np.zeros(s.shape[:2],np.uint8)
    for r in rects:
        m=np.zeros(s.shape[:2],np.uint8);a=np.zeros((1,65));b=np.zeros((1,65));cv2.grabCut(s,m,tuple(int(v*.4) for v in r),a,b,4,cv2.GC_INIT_WITH_RECT);M[(m==1)|(m==3)]=255
    return cv2.GaussianBlur(cv2.resize(cv2.dilate(M,np.ones((3,3),np.uint8)),(im.shape[1],im.shape[0])),(0,0),2).astype(np.float32)[...,None]/255
_C={}
def fight(k=0):
    if k not in _C:
        im=cv2.imread("cap/duel.jpg" if k==0 else "cap/impact.jpg");R=[(470,110,420,890),(900,290,310,500)] if k==0 else [(530,10,430,930),(800,130,450,790)]
        m=fg(im,R);_C[k]=(quiet(im)*(1-m)+im*m).astype(np.uint8)
    return _C[k]
duels6.fight=fight
def lone(im):
    """the largest piece alone (no scrap of an elbow beside his neck)"""
    n,l,st,_=cv2.connectedComponentsWithStats((im[...,3]>8).astype(np.uint8));k=1+np.argmax(st[1:,4]);im=im.copy();im[l!=k]=0;x,y,w,h=st[k][:4];return im[y:y+h,x:x+w]
def small(im,z): return cv2.resize(im,(int(im.shape[1]*z/im.shape[0]),int(z)),interpolation=cv2.INTER_AREA)
halo=lambda w:f'stroke="{NIGHT}" stroke-width="{w}" paint-order="stroke" stroke-linejoin="round"'
def tech(s,x,y,z,ic,key,name,cool=0,part=1.,price=None,short=False,ph=False):
    """a technique in a duel: how full its seal is says when it comes back; the seconds over it, nowhere else; its price goes out when he cannot pay it"""
    s.g(f"technique {name}",x,y);s.img(tint(DISC,NIGHT),0,0,z,z,"galet d'encre",.95)
    if part<1:
        n=f"p{len(s.d)}";s.d.append(f'<clipPath id="{n}"><rect x="0" y="{z*(1-part)}" width="{z}" height="{z*part}"/></clipPath>');s.raw(f'<g clip-path="url(#{n})">');s.img(tint(DISC,"#3B549F"),0,0,z,z,"elle revient",.95);s.e()
    else: s.img(tint(DISC,"#2E427E"),z*.05,z*.05,z*.9,z*.9,"prete",.95)
    s.ic(ic,z*.22,z*.20,z*.56,IVORY,.30 if cool else .45 if short else 1)
    if cool: s.t(z/2,z*.66,str(cool),z*.46,700,IVORY,"middle",1,halo(z*.07))
    if key: s.key(-z*.05,-z*.05,key,round(z*.27))
    if price: s.ic("chakra",z*.62,z*.72,z*.24,"#8FC1F7" if not short else "#8C99C8");s.t(z*.90,z*.92,str(price),z*.19,700,"#BFDcFb".upper() if not short else "#8C99C8","start",1,halo(z*.05))
    if name and not ph: s.t(z/2,z+22,name,16.5,700,IVORY if not cool and not short else "#B9C3E4","middle",1,halo(5))
    s.e()
def ulti(s,x,y,z,word,on,key="Y",ph=False):
    s.g("l'ultime",x,y);s.img(tint(cv2.imread("ink/sp_shop.png",0),IVORY if on else "#8C99C8"),-z*.16,-z*.16,z*1.32,z*1.32,"l'encre tourne",.95 if on else .4);s.img(tint(DISC,IVORY if on else NIGHT),0,0,z,z,"galet",.98);s.ic("lightning",z*.23,z*.21,z*.54,INK if on else IVORY,1 if on else .6)
    if key: s.key(-z*.04,-z*.02,key,round(z*.23),IVORY if on else INK,INK if on else IVORY)
    w=len(word)*z*.115+z*.32;s.img(tint(STR,RED if on else NIGHT),z/2-w/2,z*.86,w,z*.30,"trait",1);s.t(z/2,z*1.075,word,z*.155,700,"#fff" if on else IVORY,"middle");s.e()
TT=(("fire","1","Phoenix Flower",20),("fire","2","Great Fireball",24),("kunai","3","Wire Trap",16),("lightning","4","Chidori",34))
def combat(k=0,ph=False):
    W,H=(844,390) if ph else (1600,900);s=S(W,H,"Combat"+(", le coup porte" if k else ", en garde")+(" (telephone)" if ph else ""));s.least=0 # (placed in the game at its first sizes, Client/FightTouch: tests/FightHud reads them)
    im=fight(k);h,w=im.shape[:2]
    if ph: c=int(w*390/844);im=im[40:40+c]
    s.img(im,0,0,W,H,"le duel, objectif rapproche (capture Studio, sol assagi)",1,".jpg",90);u=.52 if ph else 1
    side(s,"moi","focus" if not k else "rage","ForgeStudio",.82,.0,.62 if not k else .40,2,False,u,W);side(s,"rival","smug" if not k else "hurt","The Wanderer",.55 if not k else .31,.0 if not k else .55,.8,1,True,u,W)
    s.g("le round",W/2,0);s.img(tint(DISC,NIGHT),-46*u,14*u,92*u,92*u,"galet d'encre",.92);s.t(0,75*u,"58",40*u,800,IVORY,"middle");s.t(0,128*u,"Round 1",max(11,17*u),700,IVORY,"middle",1,halo(5*u));s.e()
    if k:
        x,y=(W*.485,H*.36);s.img(tint(cv2.rotate(cv2.imread("ink/sp_duels.png",0),cv2.ROTATE_180),IVORY),x-150*u,y-160*u,320*u,320*u,"l'impact",.9)
        s.g("la suite",W*(.72 if not ph else .665),H*.30,"rotate(-6)");s.lame(0,0,"7",120*u,IVORY,True,1,out=NIGHT,ow=16*u,shift=1.7);s.t(92*u,104*u,"hits",44*u,800,IVORY,"start",1,halo(11*u));s.e()
    st=[(0,1.,False),(6,.38,False),(0,1.,False),(0,1.,k==1)] if not k else [(3,.55,False),(4,.60,False),(0,1.,False),(0,1.,True)]
    if ph:
        for x,y,q,i in ((742,286,88,"strike"),(676,334,50,"jump"),(664,276,50,"dash"),(790,226,48,"guard"),(612,338,46,"sub")): seal(s,x,y,q,i)
        for (ic,key,n,pr),(cd,pt,sh),(x,y) in zip(TT,st,((604,262),(614,204),(648,156),(702,126))): tech(s,x,y,56,ic,None,n,cd,pt,pr,sh,True)
        ulti(s,776,142,60,"Ready" if not k else "Too far",not k,None,True)
        s.img(tint(DISC,NIGHT),46,238,116,116,"manche",.42);s.img(tint(DISC,IVORY),78,266,54,54,"pouce",.92)
    else:
        for i,((ic,key,n,pr),(cd,pt,sh)) in enumerate(zip(TT,st)): tech(s,1068+i*130,742,104,ic,key,n,cd,pt,pr,sh)
        ulti(s,888,716,138,"Ready" if not k else "Too far",not k)
    return s.out(f"maq/combat{'-impact' if k else ''}{'-telephone' if ph else ''}.svg")
ORD=[("phoenix_flower","Phoenix Flower",2,"known","Flames with shuriken hidden inside."),("great_fireball","Great Fireball",1,"known","It grows while you hold it."),("wire_trap","Wire Trap",0,"next","Steel wire that holds him where he stands."),("chidori","Chidori",0,"later","A lightning charge, straight through him."),("curse_mark","Curse Mark",0,"later","Your last strength, paid with your health.")]
def scrollof(s,x,y,w,h,pic,name,lv,state,sel=False,fs=17,ph=False,li=None):
    """one technique, one scroll: what it does is drawn on it; what is not his yet is still in the dark"""
    s.g(name,x,y,"rotate(%s)"%(-1.6 if sel else .8))
    lit=state!="later";s.pan(5,9,w,h,"#0B0F1E","ombre");s.pan(0,0,w,h,LINEN if lit else "#2A3563")
    im=PW(pic);z=w*(.96 if not ph else .92);top=16 if not ph else 8
    if not lit: g=im.copy();a=g[...,3].copy();g[...,:3]=np.array([110,78,62],np.uint8);g[...,3]=(a*.9).astype(np.uint8);im=g
    s.img(small(im,min(420,z*1.6)),w/2-z/2,top,z,z,f"le pouvoir : {name}",1)
    for yy in (-10,h-4): s.rect(-9,yy,w+18,14,WOOD if lit else "#1C2447",1,6,"baton")
    y=top+z+(26 if not ph else 12);words=name.split(" ") if ph and len(name)>9 else [name]
    for q,t in enumerate(words): s.t(w/2,y+q*fs*1.1,t,fs,700,INK if lit else PALE,"middle")
    y+=(len(words)-1)*fs*1.1
    if li:
        L_=[""]
        for t in li.split(" "):
            if len(L_[-1])+len(t)>19: L_.append(t)
            else: L_[-1]=(L_[-1]+" "+t).strip()
        for q,t in enumerate(L_): s.t(w/2,y+27+q*19,t,14.5,500,SOFT if lit else "#8C99C8","middle")
    if state=="known":
        for q in range(3): s.path("M0 -6L5.5 0L0 6L-5.5 0Z",INK,w/2+(q-1)*18,h-22 if not ph else h-14,1.15 if not ph else .7,1 if q<lv else .22,"rang")
    elif state=="next": s.t(w/2,h-16 if not ph else h-15,"1 page",fs*.92,700,SOFT,"middle")
    else: s.ic("padlock",w/2-(11 if not ph else 8),h-38 if not ph else h-25,22 if not ph else 15,PALE,.9)
    s.e()
def dojo(ph=False,sel=2):
    W,H=(844,390) if ph else (1600,900);s=S(W,H,"Le dojo, ses techniques"+(" (telephone)" if ph else ""));s.rect(0,0,W,H,NIGHT,1);s.img(tint("ink/ridges.png","#4A66B8"),0,H*.50,W,H*.50,"les cretes",.26)
    if not ph:
        dots(s,0,0,96,14,17,lambda a,b:5.6*(1-b),IVORY,.08);s.lame(64,50,"TECHNIQUES",54,IVORY,True);s.t(66,146,"The Avenger, level 6",20,600,PALE);s.ic("techniques",1328,46,32,IVORY);s.t(1372,72,"3 pages to spend",22,700,IVORY)
        s.path(path(stroke([(100,470),(420,450),(700,476),(1040,446)],.7,.6,10),1),"#42507F",0,0,1,1,"le fil d'encre");s.path(path(stroke([(100,470),(300,456),(470,462)],.8,1,11),1),IVORY,0,0,1,.9,"ce qu'il sait")
        for i,(p,n,l,st,li) in enumerate(ORD): on=i==sel;w=176 if not on else 196;h=392 if not on else 428;scrollof(s,54+i*202-(10 if on else 0),(250 if i%2==0 else 286)-(22 if on else 0),w,h,p,n,l,st,on,18.5 if not on else 20,False,li)
        p,n,l,st,li=ORD[sel];X=1082
        s.g("la page",X,130);s.pan(6,10,470,690,"#0B0F1E","ombre");s.pan(0,0,470,690,LINEN);s.img(tint(cv2.imread("ink/sp_techniques.png",0),"#9FB2E4"),52,14,370,370,"le coup de pinceau",.75);s.img(small(PW(p),620),56,16,366,366,f"le pouvoir : {n}")
        s.lame(36,392,n.upper(),40,INK,True);s.t(38,468,li,19,600,SOFT)
        for i,(a,b) in enumerate((("Holds him","1 s"),("Chakra","16"),("Back in","8 s"))): s.t(38+i*140,512,a,16,500,SOFT);s.t(38+i*140,540,b,25,700,INK)
        s.rect(36,564,398,2,"#CDBF9F",1,0,"filet");s.t(38,594,"Then: Wire Pin, Wire Cancel",17,600,SOFT);s.trait(206,614,234,60,RED,2,.3);s.t(312,652,"Learn it, 1 page",20,700,"#fff","middle");s.e()
        s.t(64,858,"Back",20,600,IVORY);s.key(24,838,"B",28);s.t(174,858,"Another fighter",20,600,PALE);s.key(134,838,"Q",28)
    else:
        s.t(76,34,"Techniques",21,700,IVORY);s.ic("chevron" if "chevron" in IC else "dash",40,17,22,IVORY,1);s.t(76,51,"The Avenger, level 6",11,600,PALE);s.t(826,34,"3 pages",14,700,IVORY,"end");s.ic("techniques",748,19,18,IVORY)
        for i,(p,n,l,st,_) in enumerate(ORD): on=i==sel;w=86 if not on else 96;h=176 if not on else 196;scrollof(s,34+i*98-(5 if on else 0),(110 if i%2==0 else 124)-(12 if on else 0),w,h,p,n,l,st,on,10.5 if not on else 11.5,True)
        p,n,l,st,li=ORD[sel];s.g("la page",536,68);s.pan(3,5,290,302,"#0B0F1E","ombre");s.pan(0,0,290,302,LINEN);s.img(small(PW(p),300),146,2,136,136,f"le pouvoir : {n}");s.lame(16,22,"WIRE",25,INK,True);s.lame(16,56,"TRAP",25,INK,True);s.t(17,112,"Steel wire that holds",12.5,600,SOFT);s.t(17,128,"him where he stands.",12.5,600,SOFT)
        for i,(a,b) in enumerate((("Holds him","1 s"),("Chakra","16"),("Back in","8 s"))): s.t(17+i*88,156,a,11,500,SOFT);s.t(17+i*88,176,b,17,700,INK)
        s.t(17,206,"Then: Wire Pin, Wire Cancel",11.5,600,SOFT);s.trait(78,226,204,52,RED,2,.3);s.t(172,258,"Learn it, 1 page",15,700,"#fff","middle");s.e()
    return s.out(f"maq/dojo{'-telephone' if ph else ''}.svg")
RK=("Academy","Genin","Chunin","Jonin","Anbu","Kage");RC=("#B98A5A","#C9CED8","#D08B4E","#DDE3EE","#E9B760","#E84B3C")
def crest(s,x,y,z,i,on=True,full=False):
    """the plate of his headband, La Porte cut in it: its metal is his rank (Shared/Ranked.Ranks: wood, iron, bronze, silver, gold, crimson)"""
    c=RC[i] if on else "#3A4676";s.g(f"plaque {RK[i]}",x,y);k=z/100
    s.raw(f'<g transform="scale({k:.3f})"><path d="M-62 -30Q0 -40 62 -30L64 30Q0 40 -64 30Z" fill="{NIGHT}"/><path d="M-57 -26Q0 -35 57 -26L59 26Q0 35 -59 26Z" fill="{c}"/>'+(f'<path d="M-57 -26Q0 -35 57 -26L57.500 -12Q0 -21 -57.500 -12Z" fill="#fff" opacity=".35"/>' if on else "")+f'<circle cx="-47" cy="0" r="4" fill="{NIGHT}"/><circle cx="47" cy="0" r="4" fill="{NIGHT}"/></g>');s.mark(-z*.25,-z*.25,z*.50,NIGHT if on else "#8C99C8",1);s.e()
def progression(ph=False):
    W,H=(844,390) if ph else (1600,900);u=.46 if ph else 1;s=S(W,H,"La progression"+(" (telephone)" if ph else ""));s.rect(0,0,W,H,NIGHT,1);dots(s,0,0,int(W/17)+2,20 if not ph else 9,17,lambda a,b:5.6*(1-b)*(.3+.7*a),IVORY,.08);s.img(tint("ink/ridges.png","#6F8BD2"),-W*.02,H*.36,W*1.05,H*.66,"les cretes",.40)
    m=cv2.imread("own/map_b.png",-1);z=(560,250)[ph];s.img(tint("ink/sp_map.png","#4A66B8"),W-z*1.06,-z*.02,z*1.05,z*1.05,"coup de pinceau",.9);s.img(small(m,620),W-z*.98,z*.02,z*.90,z*.90,"la Porte, en haut du chemin")
    P_=[(110,742),(330,718),(570,632),(810,624),(1010,528),(1200,462)] if not ph else [(64,322),(196,312),(330,272),(462,262),(576,214),(684,176)]
    w=12 if not ph else 7;s.path(path(stroke(P_,.8,.9,w),1),"#42507F",0,0,1,1,"le chemin");a,b=P_[2],P_[3];mid=(a[0]+(b[0]-a[0])*.62,a[1]+(b[1]-a[1])*.62+(4 if not ph else 1));s.path(path(stroke(P_[:3]+[mid],.8,1,w+2),1),IVORY,0,0,1,1,"ce qu'il a fait")
    for i,((x,y),n) in enumerate(zip(P_,RK)): done=i<=2;crest(s,x,y,(104 if i==2 else 78)*(u if not ph else .60),i,done);s.t(x,y+(62 if not ph else 32),n,19 if not ph else 12,700,IVORY if done else "#9AA6CF","middle")
    im=lone(bust(P("moi_smug")));q=(210,104)[ph];s.img(small(im,q*2),a[0]-q*im.shape[1]/im.shape[0]/2,a[1]-(52 if not ph else 28)-q*.96,q*im.shape[1]/im.shape[0],q,"lui, sur le chemin")
    if not ph:
        s.lame(64,54,"CHUNIN",92,IVORY,True);s.line(62,162,420,14);s.t(66,216,"60 more to Jonin",30,700,IVORY);s.t(66,250,"Two wins, if they are your rank",19,500,PALE)
        s.g("ce qui attend a Jonin",64,300);s.t(0,20,"Waiting for you there",19,600,PALE)
        for i,(ic,t) in enumerate((("trophy","The silver plate"),("shop","700 Ryō"),("players","55 Ryō a win, not 35"))): s.ic(ic,0,40+i*46,32,IVORY);s.t(48,64+i*46,t,20,600,IVORY)
        s.e();s.trait(1262,800,300,64,RED,2,.3);s.t(1398,841,"Find a ranked duel",22,700,"#fff","middle");s.t(64,860,"Back",20,600,IVORY);s.key(24,840,"B",28)
    else:
        s.lame(76,18,"CHUNIN",40,IVORY,True);s.t(78,84,"60 more to Jonin",16,700,IVORY);s.t(78,102,"Two wins, if they are your rank",11.5,500,PALE);s.ic("chevron" if "chevron" in IC else "dash",42,26,22,IVORY)
        for i,(ic,t) in enumerate((("trophy","The silver plate"),("shop","700 Ryō"),("players","55 Ryō a win"))): s.ic(ic,322,24+i*26,18,IVORY);s.t(350,38+i*26,t,13,600,IVORY)
        s.trait(636,326,194,48,RED,2,.3);s.t(724,356,"Ranked duel",15,700,"#fff","middle")
    return s.out(f"maq/progression{'-telephone' if ph else ''}.svg")
def rankup(ph=False):
    """the passage: the only screen where everything is loud. Four beats: the old plate splits under the blade, the new one is struck, he answers, what he gains falls"""
    W,H=(844,390) if ph else (1600,900);u=.44 if ph else 1;s=S(W,H,"Le passage de rang"+(" (telephone)" if ph else ""));s.rect(0,0,W,H,IVORY,1);dots(s,0,0,int(W/17)+2,int(H/14.6)+2,17,lambda a,b:7.*abs(b-.5)*2*(.35+.65*abs(a-.5)*2),NIGHT,.16)
    s.raw(f'<path id="la nuit, un seul coup" d="M0 {H*.30}L{W} {H*.02}L{W} {H*.74}L0 {H*.98}Z" fill="{NIGHT}"/>');s.img(tint("ink/sp_duels.png","#4A66B8"),W*.46,-H*.08,H*1.16,H*1.16,"coup de pinceau",.95)
    im=crop(P("moi_victoire"));z=H*1.02;w=z*im.shape[1]/im.shape[0];s.img(small(im,min(1300,z*1.4)),W*.735-w/2,H*.02,w,z,"lui")
    s.g("la plaque",W*.265,H*.40,"rotate(-7)");crest(s,0,0,430*u,3,True);s.e()
    # what is left of the one before, cut in two
    for sg in (-1,1): s.g("l'ancienne plaque, tranchee",W*(.105 if sg<0 else .44),H*(.24 if sg<0 else .575),f"rotate({-24 if sg<0 else 18})",.9);s.raw(f'<clipPath id="h{sg}"><rect x="{-90*u if sg<0 else 0}" y="{-60*u}" width="{90*u}" height="{120*u}"/></clipPath><g clip-path="url(#h{sg})">');crest(s,0,0,118*u,2,True);s.e();s.e()
    s.g("le rang",W*.055,H*.635,"rotate(-7.4)");q=s.lame(0,0,"JONIN",150*u,IVORY,True,1,out=NIGHT,ow=24*u,shift=1.8,gap=.62);s.line(4*u,172*u,q+20*u,18*u);s.e()
    L=(("trophy","The silver plate"),("shop","+700 Ryō"),("players","55 Ryō a win"));x=W*(.175 if not ph else .19);fs=20 if not ph else 13
    s.g("ce qu'il gagne",0,H*(.968 if not ph else .978));
    for ic,t in L: s.ic(ic,x,-24*(1 if not ph else .62),32 if not ph else 18,NIGHT);s.t(x+(44 if not ph else 24),0,t,fs,700,NIGHT);x+=len(t)*fs*.55+(72 if not ph else 36)
    s.e();s.trait(W-(330 if not ph else 200),H-(92 if not ph else 58),300 if not ph else 184,66 if not ph else 46,RED,2,.3);s.t(W-(190 if not ph else 114),H-(50 if not ph else 29),"Carry on",22 if not ph else 14.5,700,"#fff","middle");return s.out(f"maq/passage-de-rang{'-telephone' if ph else ''}.svg")
WHO=[("naruto","THE LOUDMOUTH",1),("sasuke","THE AVENGER",1),("lee","THE HARD WORKER",1),("neji","THE FATED GENIUS",0),("gaara","THE UNTOUCHABLE",0),("kakashi","THE COPYCAT",0),("itachi","THE PERFECT BROTHER",0),("minato","THE YELLOW FLASH",0)]
def select(ph=False,sel=1):
    """a fighter says who he is before he says what he does: his stance, his words, his two first techniques drawn"""
    W,H=(844,390) if ph else (1600,900);s=S(W,H,"Le choix du combattant"+(" (telephone)" if ph else ""));im=cv2.imread("cap/village.jpg");s.img(cv2.GaussianBlur(cv2.resize(im,(800,450)),(0,0),4),0,0,W,W*.5625,"le village, flou",1,".jpg",80);s.rect(0,0,W,H,NIGHT,.50);night(s,NIGHT,.60,.42)
    s.raw(f'<path id="la lame" d="M{W*.592} 0L{W*.602} 0L{W*.424} {H}L{W*.417} {H}Z" fill="{IVORY}"/>');s.img(tint("ink/ridges.png","#5E79C4"),W*.45,H*.62,W*.55,H*.38,"les cretes",.26)
    z=H*1.0;s.img(tint("ink/sp_duels.png","#4A66B8"),-W*.02,H*.0,z,z,"coup de pinceau, le sien",.9);im=cv2.imread("pow/m_stand.png",-1)[:,::-1];s.img(crop(im),W*.05,H*.17,z*.82*crop(im).shape[1]/crop(im).shape[0],z*.82,"le combattant choisi, dans sa garde")
    if not ph:
        s.g("ses mots",470,118);s.img(tint(STR,NIGHT),-40,-46,430,92,"trait d'encre",.92);s.t(0,8,"« Don't get in my way. »",25,700,IVORY);s.e()
        s.g("les huit")
        for i,(f,n,own) in enumerate(WHO):
            x=962+(i%4)*146-(i//4)*54;y=76+(i//4)*136;on=i==sel;q=126 if on else 108;s.img(tint(DISC,IVORY if on else "#26315C"),x-q/2+54,y-q/2+54,q,q,"galet",1);s.img(small(FACE(f),220),x+54-q*.40,y+54-q*.42,q*.80,q*.80,n,1 if own else .42)
            if not own: s.ic("padlock",x+76,y+74,26,IVORY,.9)
        s.e();s.g("sa fiche");s.lame(842,392,WHO[sel][1],58,IVORY,True);s.line(838,466,470,13);s.t(828,516,"Lightning in hand. Trains out of pure spite.",22,600,IVORY);s.t(816,546,"Kick him into the air, follow him up there, finish it.",18,500,PALE)
        for i,(p,n) in enumerate((("phoenix_flower","Phoenix Flower"),("great_fireball","Great Fireball"))): x=806+i*214;s.pan(x+3,582,190,190,"#0B0F1E","ombre");s.pan(x,576,190,190,LINEN);s.img(small(PW(p),340),x+4,574,182,182,f"le pouvoir : {n}");s.t(x+95,798,n,17,700,IVORY,"middle")
        for i,(n,v) in enumerate((("Hands",.70),("Range",.80),("Speed",.75),("Hard to learn",.55))): y=590+i*46;s.t(1250,y+15,n,17,600,IVORY);bar(s,1384,y,176,18,v,IVORY,back="#2A3560")
        s.e();s.trait(1226,806,322,70,RED,2,.3);s.t(1374,850,"Fight like him",24,700,"#fff","middle")
    else:
        s.g("ses mots",212,44);s.img(tint(STR,NIGHT),-22,-24,230,48,"trait d'encre",.92);s.t(0,5,"« Don't get in my way. »",13.5,700,IVORY);s.e()
        for i,(f,n,own) in enumerate(WHO):
            x=494+i*42-(0);y=16;on=i==sel;q=48 if on else 38;s.img(tint(DISC,IVORY if on else "#26315C"),x-q/2+20,y-q/2+20,q,q,"galet",1);s.img(small(FACE(f),110),x+20-q*.40,y+20-q*.42,q*.8,q*.8,n,1 if own else .42)
        s.lame(470,82,WHO[sel][1],32,IVORY,True);s.line(468,123,252,7);s.t(462,148,"Lightning in hand. Trains out of pure spite.",13.5,600,IVORY);s.t(456,166,"Kick him into the air, follow, finish it.",11.5,500,PALE)
        for i,(p,n) in enumerate((("phoenix_flower","Phoenix Flower"),("great_fireball","Great Fireball"))): x=438+i*116-(0);s.pan(x,184,104,104,LINEN);s.img(small(PW(p),200),x+2,182,100,100,f"le pouvoir : {n}");s.t(x+52,304,n,11.5,700,IVORY,"middle")
        for i,(n,v) in enumerate((("Hands",.70),("Range",.80),("Speed",.75),("Hard",.55))): y=190+i*26;s.t(686,y+10,n,12,600,IVORY);bar(s,736,y,92,11,v,IVORY,back="#2A3560")
        s.trait(634,322,196,52,RED,2,.3);s.t(724,354,"Fight like him",15.5,700,"#fff","middle")
    return s.out(f"maq/combattants{'-telephone' if ph else ''}.svg")
def phone_versus():
    W,H=844,390;s=S(W,H,"L'affiche du duel (telephone)");night(s,"#1B2650",.60,.42,True,1);night(s,"#3A1A2A",.60,.42,False,1);s.d.append(f'<clipPath id="g"><path d="M0 0L{W*.60} 0L{W*.42} {H}L0 {H}Z"/></clipPath><clipPath id="d"><path d="M{W*.60} 0L{W} 0L{W} {H}L{W*.42} {H}Z"/></clipPath>')
    s.raw('<g clip-path="url(#g)">');s.img(tint("ink/sp_duels.png","#4A66B8"),-60,10,460,420,"coup de pinceau",.9);im=crop(P("moi_garde"));z=392;s.img(small(im,800),92,66,z*im.shape[1]/im.shape[0],z,"lui");s.e();s.raw('<g clip-path="url(#d)">');s.img(tint(cv2.flip(cv2.imread("ink/sp_duels.png",0),1),"#8E3B52"),430,0,460,420,"coup de pinceau",.9);im=crop(P("rival_garde"));w=z*im.shape[1]/im.shape[0];s.img(small(im,800),790-w,34,w,z,"son rival");s.e()
    s.raw(f'<path id="la lame" d="M{W*.597} 0L{W*.606} 0L{W*.424} {H}L{W*.418} {H}Z" fill="{IVORY}"/>');s.lame(64,20,"FORGESTUDIO",31,IVORY,True,1,out=NIGHT,ow=8);s.t(66,72,"Chunin, 12 wins in a row",12.5,600,PALE);s.lame(822,312,"THE WANDERER",31,IVORY,True,1,"end",out="#2A1220",ow=8);s.t(822,364,"Wants your headband",12.5,600,"#F2C9BF","end")
    s.g("contre",W*.512,H*.5,"rotate(-8)");s.img(tint(DISC,IVORY),-40,-40,80,80,"galet");s.ic("duels",-23,-24,46,INK);s.e();return s.out("maq/affiche-telephone.svg")
def phone_over(win=True):
    W,H=844,390;s=S(W,H,("Victoire" if win else "Defaite")+" (telephone)");im=fight(1);im=im[80:80+int(1920*390/844)];im=cv2.GaussianBlur(cv2.resize(im,(844,390)),(0,0),2.4);im=im if win else cv2.cvtColor(cv2.cvtColor(im,cv2.COLOR_BGR2GRAY),cv2.COLOR_GRAY2BGR);s.img(im,0,0,W,H,"le terrain",1,".jpg",82)
    c=IVORY if win else "#10142A";k=NIGHT if win else IVORY;s.raw(f'<path id="la bande" d="M0 116L{W} 36L{W} 306L0 372Z" fill="{c}" opacity="{.97 if win else .93}"/>');s.img(tint("ink/sp_map.png" if win else "ink/sp_dressing.png","#2E427E" if win else "#3A4676"),410,-10,410,410,"coup de pinceau",.95);im=crop(P("moi_victoire" if win else "moi_genou"));z=392 if win else 310;w=z*im.shape[1]/im.shape[0];s.img(small(im,800),650-w/2,8 if win else 76,w,z,"lui")
    s.g("le verdict",64,160 if win else 168,"rotate(-5.4)");q=s.lame(0,0,"VICTORY" if win else "DEFEATED",70 if win else 58,k,True,1,shift=1.8,gap=.62)
    if win: s.line(3,82,q,9)
    s.e();s.g("ce qu'il gagne",70,286 if win else 280,"rotate(-5.4)");s.t(0,0,"Two rounds to one, 1 min 42" if win else "He had 12% left. That close.",13.5,600,k);x=0
    for ic,t in ((("shop","+180"),("trophy","+22"),("techniques","+1 page")) if win else (("shop","+40"),("trophy","-9"),("strike","Best combo 7"))): s.ic(ic,x,12,19,k);s.t(x+25,27,t,14.5,700,k);x+=40+len(t)*8.6+18
    s.e();s.trait(640,330,190,50,RED,2,.3);s.t(727,361,"Fight again" if win else "Take your revenge",15 if win else 14,700,"#fff","middle");s.t(64,380,"Back to the village",13,600,IVORY,"start",1,halo(4));return s.out(f"maq/{'victoire' if win else 'defaite'}-telephone.svg")
if __name__=="__main__":
    f=[combat(),combat(1),combat(0,True),combat(1,True),dojo(),dojo(True),progression(),progression(True),rankup(),rankup(True),select(),select(True),versus(),phone_versus(),over(),over(False),phone_over(),phone_over(False)];shots(f)
    r=lambda n,w=1000:(lambda a:cv2.resize(a,(w,int(a.shape[0]*w/a.shape[1])),interpolation=cv2.INTER_AREA))(cv2.imread(f"maq/{n}.png"))
    row=lambda *n:(lambda L:np.hstack([cv2.copyMakeBorder(x,0,max(y.shape[0] for y in L)-x.shape[0],0,0,cv2.BORDER_CONSTANT) for x in L]))([r(x) for x in n])
    cv2.imwrite("s1.jpg",np.vstack([row("combat","combat-impact"),row("combat-telephone","combat-impact-telephone")]));cv2.imwrite("s2.jpg",np.vstack([row("dojo","combattants"),row("dojo-telephone","combattants-telephone")]));cv2.imwrite("s3.jpg",np.vstack([row("progression","passage-de-rang"),row("progression-telephone","passage-de-rang-telephone")]));cv2.imwrite("s4.jpg",np.vstack([row("affiche","victoire"),row("affiche-telephone","victoire-telephone"),row("defaite","defaite-telephone")]))
