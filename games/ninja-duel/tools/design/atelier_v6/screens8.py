# The screens that were still in the old look (review of 26/12, V8), in the language of V7: each one on a computer (1600 x 900) and a phone (844 x 390).
# One idea a screen, taken from the place it is: the name plates of a dojo (duels), the wall of posters (shop), the bell's ropes (settings), the gate drawn by the brush (loading)...
# Words, prices, ranks and rivals are the game's own (Shared/Shop, Catalog, Ranked, Rivals, Banter). On a phone nothing read is under 13 px, nothing pressed under 44.
from screens7 import *
import screens7
C_=lambda n:cv2.imread(f"cast/{n}.png",-1)
AU=lambda n:cv2.imread(f"au/{n}.png",-1)
OWN=lambda n:cv2.imread(f"own/{n}_b.png",-1)
DIM="#9AA6CF";GREY="#26315C"
_B={}
def hd(n):
    if n not in _B: _B[n]=lone(bust(C_(n) if os.path.exists(f"cast/{n}.png") else P(n),.80,.06))
    return _B[n]
def frame(name,ph): return S(*((844,390) if ph else (1600,900)),name+(" (telephone)" if ph else ""))
def big(n): return bust(C_(n+"_L"),.92,.10)
def nightpage(s,ph,sp=None,at=(.52,.0),z=1.05,c="#4A66B8"):
    W,H=s.w,s.h;s.rect(0,0,W,H,NIGHT,1,0,"la nuit");s.img(tint("ink/ridges.png","#5E79C4"),0,H*.52,W,H*.48,"les cretes",.26);dots(s,0,0,int(W/17)+2,14 if not ph else 8,17,lambda a,b:5.4*(1-b)*(.25+.75*a),IVORY,.08)
    if sp: s.img(tint(cv2.imread(f"ink/sp_{sp}.png",0),c),W*at[0],H*at[1],H*z,H*z,"coup de pinceau",.9)
def head_(s,ph,title,sub=None,purse=None,cap=None):
    """the page's name, the way back, the purse: always in the same places"""
    if not ph:
        s.lame(64,46,title,cap or 58,IVORY,True)
        if sub: s.t(66,142,sub,20,600,PALE)
        if purse: s.t(1536,72,purse,23,700,IVORY,"end");s.ic("shop",1536-len(purse)*13.4-42,48,30,IVORY)
    else:
        s.img(tint(DISC,GREY),16,8,46,46,"retour",1);s.ic("chevron" if "chevron" in IC else "dash",27,19,24,IVORY,1);s.lame(76,12,title,cap or 24,IVORY,True)
        if sub: s.t(77,54,sub,13,600,PALE)
        if purse: s.t(828,32,purse,16,700,IVORY,"end");s.ic("shop",828-len(purse)*9.6-26,16,21,IVORY)
def go(s,ph,x,y,w,t,key=None,fs=None):
    """the one red of the page: what a press does"""
    h=66 if not ph else 50;s.g(f"action : {t}",x,y);s.trait(0,0,w,h,RED,2,.3);s.t(w*.455,h*.63,t,fs or (23 if not ph else 16),700,"#fff","middle");s.e()
    if key and not ph: s.key(x-38,y+20,key,28)
def soft(s,ph,x,y,t,key=None,anchor="start",c=IVORY):
    if key and not ph: s.key(x,y-22,key,28);x+=40
    s.t(x,y,t,20 if not ph else 15,600,c,anchor)
def foot(s,*L):
    x=64
    for k,t in L: s.key(x-40,838,k,28) if len(k)<2 else s.key(x-40,838,k,28);w=28*(1 if len(k)<2 else .42*len(k)+.6);s.t(x-40+w+12,858,t,20,600,IVORY if x<70 else PALE);x+=w+len(t)*10.6+58
def tabs(s,ph,L,on,x,y,step=None):
    fs=21 if not ph else 15
    for i,t in enumerate(L):
        w=len(t)*fs*.56;s.t(x,y,t,fs,700,IVORY if i==on else DIM)
        if i==on: s.line(x-3,y+(9 if not ph else 6),w+8,8 if not ph else 6,IVORY)
        x+=w+(38 if not ph else 24)
def coin(s,x,y,t,fs,c=IVORY,anchor="start"):
    w=len(t)*fs*.56+fs*1.5
    if anchor=="middle": x-=w/2
    if anchor=="end": x-=w
    s.ic("shop",x,y-fs*.98,fs*1.22,c);s.t(x+fs*1.5,y,t,fs,700,c)
def face(s,n,cx,cy,q,c="#2E427E",ring=False,op=1,k=.92):
    if ring: s.img(tint(DISC,IVORY),cx-q*.57,cy-q*.57,q*1.14,q*1.14,"anneau",1)
    s.img(tint(DISC,c),cx-q/2,cy-q/2,q,q,"galet",1);im=hd(n);h=q*k;w=h*im.shape[1]/im.shape[0];m=q*.96
    if w>m: h*=m/w;w=m
    s.img(small(im,min(420,h*2.2)),cx-w/2,cy+q*.42-h,w,h,n,op)
def wrap(t,n):
    L_=[""]
    for w in t.split(" "):
        if len(L_[-1])+len(w)>=n: L_.append(w)
        else: L_[-1]=(L_[-1]+" "+w).strip()
    return L_
def para(s,x,y,t,n,fs,w=500,c=IVORY,lh=1.4,anchor="start",extra=""):
    for i,l in enumerate(wrap(t,n)): s.t(x,y+i*fs*lh,l,fs,w,c,anchor,1,extra)
    return y+len(wrap(t,n))*fs*lh
def street_(s,ph,blur=0,dim=0,k="cap/street.jpg",dy=0):
    im=cv2.imread(k);h,w=im.shape[:2]
    if ph: c=int(w*390/844);t=min(h-c,max(0,(h-c)//2+dy));im=im[t:t+c]
    if blur: im=cv2.GaussianBlur(cv2.resize(im,(s.w,int(s.w*im.shape[0]/im.shape[1]))),(0,0),blur if not ph else blur*.6)
    s.img(im,0,0,s.w,s.h,"le village (capture Studio)",1,".jpg",84)
    if dim: s.rect(0,0,s.w,s.h,NIGHT,dim,0,"voile de nuit")
def blade_(s,x0,x1,c=NIGHT,op=1,left=False):
    W,H=s.w,s.h;night(s,c,x0,x1,left,op);e=.010 if W>1000 else .009;s.raw(f'<path id="la lame" d="M{W*(x0-e)} 0L{W*x0} 0L{W*x1} {H}L{W*(x1-e*.6)} {H}Z" fill="{IVORY}"/>')
def poster(s,x,y,w,h,pic,name,price,rot=0,on=False,ph=False,tag=None,col="#9FB2E4",sp="duels",fs=None):
    """one offer, one poster on the market's wall: what it is, worn by him"""
    fs=fs or (18 if not ph else 13);s.g(f"affiche {name}",x,y,f"rotate({rot})");s.pan(5,8,w,h,"#0B0F1E","ombre");s.pan(0,0,w,h,LINEN);b=h-(fs*3.6 if name else 0)
    s.img(tint(cv2.imread(f"ink/sp_{sp}.png",0),col),w*.02,b*.03,w*.96,b*.94,"coup de pinceau",.75);im=crop(pic);z=b*.93;zw=z*im.shape[1]/im.shape[0]
    if zw>w*.94: z*=w*.94/zw;zw=w*.94
    s.img(small(im,min(900,z*1.8)),w/2-zw/2,b*.97-z,zw,z,name or "le dessin")
    for sx in (w*.08,w*.92): s.path("M0 -5A5 5 0 1 1 -.01 -5Z","#6E4028",sx,9,1 if not ph else .7,1,"clou")
    if name:
        s.t(w/2,h-fs*2.0,name,fs,700,INK,"middle")
        if tag: s.t(w/2,h-fs*.62,tag,fs*.94,600,SOFT,"middle")
        else: coin(s,w/2,h-fs*.62,price,fs*.96,SOFT,"middle")
    s.e()
def fuse(s,x,y,w,h,f,c=IVORY,back="#0B0F1E"):
    """the time left is a stroke that burns out"""
    bar(s,x,y,w,h,f,c,back=back)
# ------------------------------------------------------------------ the fights
RV=[("riku","Clumsy Riku",1310,"11"),("sumi","Sumi",1290,"12"),("moi_smug","You",1262,"13"),("jun","Jun the Echo",1244,"14"),("yuki","Paper Yuki",1231,"15")]
def duels_(ph=False):
    """a dojo hangs its people's names by rank: he takes the place of the one he beats"""
    s=frame("Les duels, l'echelle du village",ph);nightpage(s,ph,"duels",(.60,.02) if not ph else (.60,-.06),.98)
    W,H=s.w,s.h;head_(s,ph,"DUELS",None,None,58 if not ph else 26);L_=["Ranked","The eight","Players","Tournament","Tables"]
    tabs(s,ph,L_[:4] if ph else L_,0,66 if not ph else 214,150 if not ph else 32)
    x0,dx,w,h,y0=(64,184,156,392,238) if not ph else (24,100,90,206,84)
    s.rect(x0-20,y0-16 if not ph else y0-9,dx*5+(16 if not ph else 6),12 if not ph else 7,WOOD,1,5,"le rail");sel=1
    for i,(f,n,r,pl) in enumerate(RV):
        on=i==sel;me=n=="You";g=1.08 if on else 1;ww,hh=w*g,h*g;s.g(f"plaque de {n}",x0+i*dx-(ww-w)/2,y0);s.rect(ww*.30,-12 if not ph else -7,3 if not ph else 2,16 if not ph else 10,WOOD,1,1,"cordon");s.rect(ww*.70,-12 if not ph else -7,3 if not ph else 2,16 if not ph else 10,WOOD,1,1,"cordon")
        s.pan(4,7,ww,hh,"#0B0F1E","ombre");s.pan(0,0,ww,hh,LINEN if (on or me) else "#CFC6B2");q=ww*.86
        face(s,f,ww/2,q*.60 if not ph else q*.56,q*(.96 if not ph else .92),"#8FA3DA" if not me else "#2E427E")
        fs=20 if not ph else 13.5;y=q*(1.20 if not ph else 1.16);nn=wrap(n,9);[s.t(ww/2,y+(26 if not ph else 12)+j*fs*1.12,t,fs,700,INK,"middle") for j,t in enumerate(nn)]
        s.t(ww/2,hh-(48 if not ph else 27),str(r),24 if not ph else 15,700,INK,"middle");s.t(ww/2,hh-(20 if not ph else 10),f"No. {pl}" if not ph else f"No. {pl}",16 if not ph else 13,600,SOFT,"middle")
        if me: s.line(ww*.18,hh+(8 if not ph else 3),ww*.64,9 if not ph else 6,IVORY)
        s.e()
    if not ph:
        crest(s,128,752,104,2,True);s.t(200,744,"Chunin, 60 more to Jonin",26,700,IVORY);s.t(200,776,"You may fight the two above you and the two below",18,500,PALE)
        im=big("sumi");z=600;ww=z*im.shape[1]/im.shape[0];s.img(small(im,900),1318-ww/2,70,ww,z,"son rival")
        s.g("ses mots",1010,176);s.img(tint(STR,NIGHT),-46,-44,450,92,"trait d'encre",.94);s.t(0,8,"« You drop your guard. »",24,700,IVORY);s.e()
        s.lame(1056,628,"SUMI",74,IVORY,True,1,out=NIGHT,ow=16);s.t(1060,742,"Genin, fights like the Perfect Brother",20,600,IVORY)
        s.g("ce qui se joue",1060,762);s.ic("trophy",0,4,30,IVORY);s.t(42,28,"+22 or -9",20,700,IVORY);s.ic("shop",190,4,30,IVORY);s.t(232,28,"35 Ryō a win",20,700,IVORY);s.e()
        go(s,ph,1240,808,318,"Challenge her","A");foot(s,("B","Back"),("Q","Look for a player instead"))
    else:
        s.t(26,336,"Chunin, 60 more to Jonin",15.5,700,IVORY);s.t(26,356,"The two above you, the two below",13,500,PALE)
        im=big("sumi");z=252;ww=z*im.shape[1]/im.shape[0];s.img(small(im,480),706-ww/2,34,ww,z,"son rival")
        s.g("ses mots",548,76);s.img(tint(STR,NIGHT),-22,-21,212,46,"trait d'encre",.94);s.t(0,5,"« You drop your guard. »",13.5,700,IVORY);s.e()
        s.lame(546,252,"SUMI",36,IVORY,True,1,out=NIGHT,ow=9);s.t(549,308,"+22 or -9, 35 Ryō a win",14,600,IVORY);go(s,ph,634,328,200,"Challenge her")
    return s.out(f"maq8/duels{'-telephone' if ph else ''}.svg")
PL=[("mimi","Mimi_Lune","Friend, in your village","go"),("pogo","xX_Pogo_Xx","In your village","ok"),("hana","HanaTheCat","Friend, in another village","ok"),("goro","BigGoro77","In a duel","no"),("nao","nao.exe","In your village","ok"),("nobu","sleepy_nobu","Do not disturb","no")]
def players(ph=False):
    """a face first, then a name: he picks someone, not a line in a table"""
    s=frame("Les joueurs en ligne",ph);nightpage(s,ph,"map",(.60,-.02),.9);head_(s,ph,"DUELS",None,None,58 if not ph else 26);tabs(s,ph,["Ranked","The eight","Players","Tournament"]+([] if ph else ["Tables"]),2,66 if not ph else 214,150 if not ph else 32)
    cw,ch,x0,y0=(500,168,64,214) if not ph else (268,80,20,74)
    for i,(f,n,st,a) in enumerate(PL if not ph else PL):
        x,y=x0+(i%2 if not ph else i%2)*cw,y0+(i//2)*ch;q=132 if not ph else 66;on=i==0;s.g(f"joueur {n}",x,y)
        if on: s.img(tint(STR,"#4A66B8"),-18 if not ph else -8,8 if not ph else 4,cw*1.02,q*.94,"celui qu'il vise",.6)
        face(s,f,q/2,q/2,q,"#8FA3DA" if a!="no" else "#3A4676",on,1 if a!="no" else .55);s.t(q+(24 if not ph else 12),q*.48,n,23 if not ph else 15.5,700,IVORY if a!="no" else DIM);s.t(q+(24 if not ph else 12),q*.48+(28 if not ph else 19),st,17 if not ph else 13,500,PALE if a!="no" else DIM);s.e()
    if not ph:
        im=big("mimi");z=560;w=z*im.shape[1]/im.shape[0];s.img(small(im,900),1318-w/2,86,w,z,"celle qu'il vise");s.lame(1096,598,"MIMI LUNE",52,IVORY,True,1,out=NIGHT,ow=14);s.t(1100,690,"Genin, 7 wins in a row",20,600,IVORY);s.t(1100,720,"First to two rounds, in the street she is in",18,500,PALE);go(s,ph,1240,790,318,"Challenge her","A")
        s.g("ne pas deranger",64,744);s.ic("lock",0,0,32,IVORY);s.t(46,24,"Do not disturb me",20,600,IVORY);s.img(tint(DISC,GREY),270,-4,40,40,"coupe",1);s.t(322,24,"off",19,600,PALE);s.e()
        s.g("un ami par son code",470,744);s.ic("players",0,0,32,IVORY);s.t(46,24,"Play a friend with a code",20,600,IVORY);s.e();foot(s,("B","Back"))
    else:
        im=big("mimi");z=214;w=z*im.shape[1]/im.shape[0];s.img(small(im,420),712-w/2,44,w,z,"celle qu'il vise");s.lame(598,238,"MIMI LUNE",28,IVORY,True,1,out=NIGHT,ow=8);s.t(600,290,"Genin, 7 wins in a row",13.5,600,IVORY);go(s,ph,634,322,200,"Challenge her");s.t(26,352,"Do not disturb me, off",14.5,600,IVORY);s.t(330,352,"Play with a code",14.5,600,IVORY)
    return s.out(f"maq8/joueurs{'-telephone' if ph else ''}.svg")
def ranks(ph=False):
    s=frame("Les classements",ph);nightpage(s,ph,"settings",(-.10,.30),.74);head_(s,ph,"DUELS",None,None,58 if not ph else 26);tabs(s,ph,["Ranked","The eight","Players","Tables"] if ph else ["Ranked","The eight","Players","Tournament","Tables"],3 if ph else 4,66 if not ph else 214,150 if not ph else 32)
    # the first three stand on one stroke each, tall as their place
    for f,n,v,x,h,c in ((("yuki","Paper Yuki","1,912",92,250,"#C9D3F0"),("sumi","Sumi","2,044",280,330,"#E9B760"),("riku","Clumsy Riku","1,870",468,200,"#D08B4E")) if not ph else (("yuki","Paper Yuki","1,912",20,96,"#C9D3F0"),("sumi","Sumi","2,044",122,132,"#E9B760"),("riku","Clumsy Riku","1,870",224,74,"#D08B4E"))):
        b=812 if not ph else 356;w=168 if not ph else 94;s.path(path(trait(300,56,4,.12),1),"#2E427E",x+w,b-h,w/56,1,"son rang",h/300,90);q=150 if not ph else 78;face(s,f,x+w/2,b-h-q*.42,q,"#8FA3DA");s.t(x+w/2,b-h+(62 if not ph else 38),n if not ph else n.split(" ")[-1],19 if not ph else 13.5,700,IVORY,"middle");s.t(x+w/2,b-h+(94 if not ph else 57),v,25 if not ph else 15,700,c,"middle")
    fs=20 if not ph else 14;x=720 if not ph else 344;tabs(s,ph,["Rating","Wins","Streak"],0,x,236 if not ph else 82);s.t(1536 if not ph else 826,236 if not ph else 82,"All time",fs,600,PALE,"end")
    for i,(f,p,n,v) in enumerate((("jun","4","Jun the Echo","1,801"),("mimi","5","Mimi_Lune","1,766"),("goro","6","BigGoro77","1,702"),("nao","7","nao.exe","1,688"),("moi_smug","13","You","1,262"))):
        y=(270+i*98) if not ph else (96+i*51);me=n=="You"
        if me: y+=(16 if not ph else 4);s.pan(x-14,y-4,(832 if not ph else 498),92 if not ph else 48,LINEN)
        k=INK if me else IVORY;s.t(x+(20 if not ph else 10),y+(54 if not ph else 28),p,24 if not ph else 16,700,k,"middle");face(s,f,x+(98 if not ph else 54),y+(44 if not ph else 23),82 if not ph else 44,"#8FA3DA");s.t(x+(166 if not ph else 90),y+(54 if not ph else 28),n,23 if not ph else 15.5,700,k);s.t(1522 if not ph else 822,y+(54 if not ph else 28),v,24 if not ph else 16,700,k,"end")
        if me: s.t(1400 if not ph else 756,y+(54 if not ph else 28),"60 more to Jonin",17 if not ph else 13,600,SOFT,"end")
    if not ph: foot(s,("B","Back"),("Q","This week"))
    return s.out(f"maq8/classement{'-telephone' if ph else ''}.svg")
def cup(ph=False):
    """eight set out at the foot of the hill, one goes through the gate: every match won lights a stretch of the way"""
    s=frame("Le tournoi, le tableau",ph);nightpage(s,ph,None);W,H=s.w,s.h;q_=cv2.imread("ink/sp_map.png",0);q_=q_[:int(q_.shape[0]*.55)];s.img(tint(q_,"#4A66B8"),W*.5-H*.45,-H*.10,H*.90,H*.495,"coup de pinceau",.9);m=OWN("map");z=380 if not ph else 176;s.img(small(m,700),W/2-z/2,-6 if not ph else -12,z,z,"la Porte, au bout du chemin")
    head_(s,ph,"TOURNAMENT","Semi-finals" if not ph else None,None,50 if not ph else 24)
    E_=["ken","moi_focus","hana","sumi","goro","jun","mimi","wataru"];N_=["Ken","You","Hana","Sumi","Goro","Jun","Mimi","Wataru"];q=112 if not ph else 58;X=[130+i*191 for i in range(8)] if not ph else [54+i*105 for i in range(8)];y0,y1,y2,y3=(708,540,404,326) if not ph else (318,232,172,140)
    k=9 if not ph else 5
    def seg(P_,on): s.path(path(stroke(P_,.8,.9,k+(3 if on else 0)),1),IVORY if on else "#42507F",0,0,1,1,"le chemin gagne" if on else "le chemin")
    won={1:1,3:1,5:1,6:1};M1=[(X[2*i]+X[2*i+1])/2 for i in range(4)];M2=[(M1[0]+M1[1])/2,(M1[2]+M1[3])/2]
    for i in range(8): 
        if i not in won: seg([(X[i],y0-q*.5),(X[i],y1+(20 if not ph else 10)),(M1[i//2],y1)],False)
    for i in (0,1): seg([(M2[i],y2),(M2[i],y3+8),(W/2,y3-(10 if not ph else 2))],False)
    for i in range(4): seg([(M1[i],y1),(M1[i],y2+(18 if not ph else 8)),(M2[i//2],y2)],False)
    for i in won: seg([(X[i],y0-q*.5),(X[i],y1+(20 if not ph else 10)),(M1[i//2],y1)],True)
    for i in range(8):
        me=i==1;on=i in won;face(s,E_[i],X[i],y0,q*(1.12 if me else 1),"#8FA3DA" if on else "#3A4676",me,1 if on else .45);s.t(X[i],y0+q*(.80 if not ph else .82),N_[i],19 if not ph else 13.5,700,IVORY if on else DIM,"middle")
    for i,f in enumerate(("moi_focus","sumi","jun","mimi")): face(s,f,M1[i],y1,84 if not ph else 44,"#8FA3DA",i==0)
    for i in (0,1): s.img(tint(DISC,GREY),M2[i]-(28 if not ph else 16),y2-(28 if not ph else 16),56 if not ph else 32,56 if not ph else 32,"a jouer",1);s.ic("duels",M2[i]-(16 if not ph else 9),y2-(16 if not ph else 9),32 if not ph else 18,IVORY)
    if not ph:
        s.t(66,186,"It closes on Sunday at 9 pm",18,500,PALE);s.g("ce que ca rapporte",66,226);[(s.ic(ic,0,i*42,30,IVORY),s.t(44,24+i*42,t,19,600,IVORY)) for i,(ic,t) in enumerate((("trophy","A title for the week"),("shop","300 Ryō, 150 for the finalist")))];s.e()
        s.t(1536,86,"Next, for you",19,600,PALE,"end");s.t(1536,122,"Sumi, in the great street",26,700,IVORY,"end");go(s,ph,1240,146,318,"Fight Sumi","A");foot(s,("B","Leave the tournament"),("Q","Watch Jun and Mimi"))
    else: s.t(77,58,"Semi-finals, closes Sunday at 9 pm",13,600,PALE);s.t(828,28,"Next, Sumi in the great street",14,700,IVORY,"end");go(s,ph,636,40,196,"Fight Sumi");s.t(828,112,"Watch the other one",14,600,PALE,"end")
    return s.out(f"maq8/tournoi{'-telephone' if ph else ''}.svg")
BR=[("Fire",[("Phoenix Flower",10,1),("Great Fireball",15,1),("Dragon Flame",20,0)]),("Lightning",[("Chidori",25,1),("Chidori Stream",15,0),("From a wall run",10,1)]),("Wire",[("Wire Trap",10,1),("Wire Pin",10,1),("Wire Cancel",10,0)]),("Body",[("Lion Combo",15,1),("Air fan",10,0),("Quick hands",10,0)])]
def entry(ph=False):
    """what he takes with him hangs on the line; what he leaves stays in the dark"""
    s=frame("Le tournoi, l'inscription",ph);nightpage(s,ph,"techniques",(.0,.02),.94);head_(s,ph,"TOURNAMENT" if not ph else "TOURNAMENT",None,None,50 if not ph else 24);W,H=s.w,s.h
    im=crop(C_("o_collar"));z=690 if not ph else 292;w=z*im.shape[1]/im.shape[0];s.img(small(im,1100),(60 if not ph else 4),(196 if not ph else 88),w,z,"lui, pret")
    x=(620,300)[ph];s.t(x,(98,40)[ph],"Everyone enters with 100 points" if not ph else "100 points for everyone",27 if not ph else 17,700,IVORY);s.t(x,(130,60)[ph],"All your techniques are open. Choose what comes with you",18.5 if not ph else 13,500,PALE)
    bar(s,x,(156,72)[ph],(700,390)[ph],(30,18)[ph],.95,IVORY,back="#26315C");s.t(x+(724,402)[ph],(180,87)[ph],"95 of 100",(22,14.5)[ph],700,IVORY)
    for i,(b,L_) in enumerate(BR):
        X=x+i*(236,134)[ph];s.t(X,(248,116)[ph],b,(21,14.5)[ph],700,IVORY)
        for j,(n,c,on) in enumerate(L_):
            y=(270+j*142) if not ph else (126+j*62);w_,h_=(214,120) if not ph else (124,54);s.g(f"{n}, {c} points",X,y)
            if on: s.pan(3,5,w_,h_,"#0B0F1E","ombre");s.pan(0,0,w_,h_,LINEN)
            else: s.pan(0,0,w_,h_,"#222C55")
            s.t((16,9)[ph],(40,22)[ph],n,(19,13)[ph],700,INK if on else IVORY,op=1 if on else .8);s.t((16,9)[ph],(68,40)[ph],f"{c} points",(16.5,13)[ph],600,SOFT if on else DIM)
            if on: s.ic("check" if "check" in IC else "pin",w_-(42,24)[ph],h_-(42,24)[ph],(28,18)[ph],INK)
            s.e()
    s.t(x,(732,332)[ph],"5 points left. Wire Cancel needs 10",(19,14)[ph],600,PALE)
    if not ph: go(s,ph,1240,790,318,"Enter","A");s.t(620,840,"Best choice for me",20,600,IVORY);s.key(580,818,"X",28);s.t(860,840,"Empty it",20,600,PALE);s.key(820,818,"Y",28);s.t(1000,840,"Back",20,600,PALE);s.key(960,818,"B",28)
    else: go(s,ph,640,336,192,"Enter");s.t(300,366,"Best choice for me",15,600,IVORY);s.t(470,366,"Empty it",15,600,PALE)
    return s.out(f"maq8/inscription{'-telephone' if ph else ''}.svg")
# ------------------------------------------------------------------ the market
OF=[("o_haori","Short Haori","600","#A9BBE8","duels"),("o_jacket","Track Jacket","600","#E3B7A9","shop"),("o_gi","Training Gi","600","#B9C6EC","map"),("o_collar","High Collar","600","#C4BBDD","techniques"),("o_turtle","Teal Turtleneck","600","#A7D3CF","dressing")]
def shop(ph=False,sel=0):
    """the market pastes its posters on the wall by the stall; the one he looks at comes off the wall"""
    s=frame("Le marche (Ryo), le mur d'affiches",ph);street_(s,ph,8,.74);W,H=s.w,s.h;s.img(tint("ink/panel.png","#0F1430"),W*.36,0,W*.64,H,"l'ombre du mur",.55)
    head_(s,ph,"MARKET",None,"1,240",58 if not ph else 25);tabs(s,ph,["Outfits","Hair","Chakra","Poses","Auras","Weapons"],0,66 if not ph else 238,150 if not ph else 32)
    if not ph:
        poster(s,84,206,410,604,C_("o_haori"),None,None,-2.2,True,False,None,"#A9BBE8","duels")
        for i,(f,n,p,c,sp) in enumerate(OF[1:]+[("moi_garde","Navy Tunic",None,"#B9C6EC","settings")]):
            if i>=5: break
            x=846+(i%3)*236;y=196+(i//3)*312;poster(s,x,y,206,286,C_(f) if f[0]=="o" else P(f),n,p,(1.4,-1.8,1.1,-1.2,2.0)[i],False,False,None if p else "Yours",c,sp)
        poster(s,1318,508,206,286,C_("thug"),"Plum Turtleneck","600",-1.4,False,False,None,"#D8B9C6","shop")
        s.g("ce que c'est",540,430);s.lame(0,0,"SHORT",60,IVORY,True,1,out=NIGHT,ow=14);s.lame(0,84,"HAORI",60,IVORY,True,1,out=NIGHT,ow=14);s.e();s.t(542,632,"Indigo, three more colours",19,600,IVORY)
        for i,c in enumerate(("#8FB4C6","#C95B4E","#4E5A8C","#D8CDB4")): s.img(tint(DISC,IVORY if i==0 else NIGHT),540+i*58,650,48,48,"teinte",1);s.path("M0 -15A15 15 0 1 1 -.01 -15Z",c,564+i*58,674)
        coin(s,542,752,"600",32);s.t(542,782,"Stays yours, a look only",17.5,500,PALE);go(s,ph,540,800,270,"Buy it","A");foot(s,("B","Back"))
    else:
        poster(s,40,76,196,276,C_("o_haori"),None,None,-2,True,True,None,"#A9BBE8","duels");s.lame(250,92,"SHORT",27,IVORY,True,1,out=NIGHT,ow=8);s.lame(250,130,"HAORI",27,IVORY,True,1,out=NIGHT,ow=8)
        for i,c in enumerate(("#8FB4C6","#C95B4E","#4E5A8C","#D8CDB4")): s.img(tint(DISC,IVORY if i==0 else NIGHT),248+i*44,178,40,40,"teinte",1);s.path("M0 -12A12 12 0 1 1 -.01 -12Z",c,268+i*44,198)
        coin(s,252,254,"600",20);s.t(252,278,"Stays yours",13.5,600,PALE);go(s,ph,244,296,176,"Buy it")
        for i,(f,n,p,c,sp) in enumerate(OF[1:]): poster(s,452+(i%4)*0+(i%2)*188,76+(i//2)*156,172,146,C_(f),n,p,(1.2,-1.4,-1,1.3)[i],False,True,None,c,sp)
    return s.out(f"maq8/marche{'-telephone' if ph else ''}.svg")
def ryo(ph=False):
    s=frame("La boutique (Robux), les bourses de Ryo",ph);street_(s,ph,8,.74);head_(s,ph,"SHOP",None,"1,240",58 if not ph else 25);tabs(s,ph,["Fighters","Outfits","Rare looks","VIP","Ryō"],4,66 if not ph else 238,150 if not ph else 32)
    for i,(a,p,z) in enumerate((("1,000","000 Robux",.62),("3,000","000 Robux",.80),("8,000","000 Robux",1.))):
        x,y,w,h=(96+i*330,(236,214,192)[i],286,(420,462,506)[i]) if not ph else (28+i*184,(98,88,78)[i],166,(206,226,246)[i]);on=i==1;s.g(f"bourse {a}",x,y,f"rotate({(-1.4,.8,-1)[i]})");s.pan(5,8,w,h,"#0B0F1E","ombre");s.pan(0,0,w,h,LINEN if on else "#D9CFBB");s.img(tint(cv2.imread("ink/sp_shop.png",0),"#A9BBE8"),w*.04,h*.03,w*.92,w*.92,"coup de pinceau",.7);q=w*z*.92;s.img(small(OWN("shop"),600),w/2-q/2,w*.50-q/2,q,q,"les pieces")
        s.lame(w/2,h-(142 if not ph else 72),a,38 if not ph else 20,INK,on,1,"middle");s.t(w/2,h-(40 if not ph else 20),p,21 if not ph else 14.5,700,SOFT,"middle");s.e()
    x=1112 if not ph else 590;s.t(x,(262,108)[ph],"Playing pays too",(27,17)[ph],700,IVORY)
    for i,(ic,t,v) in enumerate((("strike","A duel won","40"),("here","The first win of the day","120"),("trophy","The tournament","300"),("way","The next rank","700"))):
        y=(306+i*62) if not ph else (124+i*42);s.ic(ic,x,y,(32,21)[ph],IVORY);s.t(x+(48,30)[ph],y+(24,16)[ph],t,(20,14)[ph],600,IVORY);s.t((1536,828)[ph],y+(24,16)[ph],v,(21,15)[ph],700,IVORY,"end")
    s.t((436,220)[ph] if not ph else 28,(776,350)[ph],"Roblox asks you to confirm" if ph else "The price is the one of the game's Roblox page",(18,13.5)[ph],500,PALE,"start" if ph else "start")
    go(s,ph,(1240,634)[ph],(790,322)[ph],(318,198)[ph],"Get 3,000 Ryō","A")
    if not ph: s.t(436,804,"Roblox asks you to confirm. Nothing is paid before that",18,500,PALE);foot(s,("B","Back"))
    return s.out(f"maq8/boutique{'-telephone' if ph else ''}.svg")
def buy(ph=False):
    s=frame("L'achat, la question",ph);street_(s,ph,9,.80);W,H=s.w,s.h;s.img(tint("ink/sp_duels.png","#4A66B8"),W*.02,-H*.04,H*1.1,H*1.1,"coup de pinceau",.55)
    poster(s,*((210,120,470,660) if not ph else (64,34,222,318)),C_("o_haori"),None,None,-2.6,True,ph,None,"#A9BBE8","duels");x=(800,372)[ph]
    s.lame(x,(206,56)[ph],"SHORT HAORI",(62,31)[ph],IVORY,True);s.t(x+2,(330,120)[ph],"Yours for good, in indigo",(24,15.5)[ph],600,IVORY);s.t(x+2,(366,140)[ph],"It is a look: it changes nothing in a duel",(19,13.5)[ph],500,PALE)
    y=(440,176)[ph];s.t(x+2,y,"In your purse",(19,13.5)[ph],500,PALE);coin(s,x+2,y+(42,26)[ph],"1,240",(30,19)[ph]);X=x+(200,122)[ph];s.path(path(stroke([(0,0),((70,44)[ph],-3),((130,82)[ph],1)],.8,.7,(9,6)[ph]),1),IVORY,X,y+(32,19)[ph],1,.9,"ce qui part");X+=(170,104)[ph];s.t(X,y,"After",(19,13.5)[ph],500,PALE);coin(s,X,y+(42,26)[ph],"640",(30,19)[ph])
    go(s,ph,x-10,(576,244)[ph],(420,236)[ph],"Buy it for 600 Ryō","A");soft(s,ph,x+(36,250)[ph] if not ph else x+250,(706,276)[ph],"Not now",None)
    if not ph: s.key(x-4,684,"B",28)
    return s.out(f"maq8/achat{'-telephone' if ph else ''}.svg")
def bought(ph=False):
    s=frame("L'achat, c'est a lui",ph);street_(s,ph,9,.72);W,H=s.w,s.h;s.raw(f'<path id="le lin, un seul coup" d="M0 {H*.22}L{W} {H*.08}L{W} {H*.80}L0 {H*.92}Z" fill="{IVORY}"/>');s.img(tint("ink/sp_map.png","#4A66B8"),W*.50,-H*.10,H*1.15,H*1.15,"coup de pinceau",.95)
    im=crop(C_("o_haori"));z=H*.98;w=z*im.shape[1]/im.shape[0];s.img(small(im,1100),W*.735-w/2,H*.04,w,z,"lui, dedans");s.g("a lui",W*.075,H*.34,"rotate(-4.5)");s.lame(0,0,"IT IS YOURS",(80,40)[ph],INK,True,1,shift=1.7,gap=.6);s.t((4,2)[ph],(136,72)[ph],"Short Haori, indigo",(27,16.5)[ph],700,INK);s.t((4,2)[ph],(170,92)[ph],"The tailor keeps it with your clothes",(19,13.5)[ph],500,SOFT);s.e()
    go(s,ph,(110,56)[ph],(674,296)[ph],(330,204)[ph],"Wear it now");(s.key(72,694,"A",28,IVORY,INK) if not ph else None);s.t((500,284)[ph],(717,328)[ph],"Back to the market",(20,15)[ph],600,INK if not ph else INK);coin(s,(1536,828)[ph],(72,32)[ph],"640",(23,16)[ph],IVORY,"end");return s.out(f"maq8/achat-fait{'-telephone' if ph else ''}.svg")
# ------------------------------------------------------------------ settings
def rope(s,ph,x,y,w,name,v,ic,on=False):
    """a bell's rope: the bead is where he leaves it"""
    s.g(f"corde {name}",x,y);s.ic(ic,0,-(30,19)[ph],(34,23)[ph],IVORY);s.t((52,34)[ph],-(4,2)[ph],name,(22,15)[ph],700,IVORY);X=(232,136)[ph];s.path(path(stroke([(X,-(12,7)[ph]),(X+w*.5,-(8,5)[ph]),(X+w,-(12,7)[ph])],.9,.9,(8,5)[ph]),1),"#42507F",0,0,1,1,"la corde");s.path(path(stroke([(X,-(12,7)[ph]),(X+w*v*.5,-(9,5)[ph]),(X+w*v,-(11,6)[ph])],.9,1,(12,8)[ph]),1),IVORY,0,0,1,1,"ce qu'il a mis");q=(58,40)[ph] if on else (46,34)[ph];s.img(tint(DISC,IVORY),X+w*v-q/2,-(11,6)[ph]-q/2,q,q,"le grain",1)
    if on: s.line(X+w*v-q*.30,-(11,6)[ph]-2,q*.6,(8,6)[ph],RED)
    s.t(X+w+(38,22)[ph],-(4,2)[ph],f"{int(v*100)}",(23,15.5)[ph],700,IVORY);s.e()
def toggle(s,ph,x,y,name,on,sub=None):
    s.g(f"choix {name}",x,y);q=(44,32)[ph];s.img(tint(DISC,IVORY if on else GREY),0,-(32,22)[ph],q,q,"galet",1)
    if on: s.ic("check" if "check" in IC else "pin",q*.22,-(32,22)[ph]+q*.22,q*.56,INK)
    s.t((62,44)[ph],0 if not sub else -(10,7)[ph],name,(21,15)[ph],700,IVORY)
    if sub: s.t((62,44)[ph],(16,11)[ph],sub,(17,13)[ph],500,PALE)
    s.e()
def settings(ph=False):
    s=frame("Les reglages",ph);street_(s,ph,0,.10);blade_(s,.44 if not ph else .36,.28 if not ph else .235);W,H=s.w,s.h
    s.d.append(f'<clipPath id="nr"><path d="M{W*(.44,.36)[ph]} 0L{W} 0L{W} {H}L{W*(.28,.235)[ph]} {H}Z"/></clipPath>');s.raw('<g clip-path="url(#nr)">');s.img(tint("ink/ridges.png","#5E79C4"),W*.28,H*.55,W*.74,H*.46,"les cretes",.26);dots(s,W*.5,0,int(W*.5/17)+1,12 if not ph else 7,17,lambda a,b:5.4*(1-b)*a,IVORY,.08);z=(372,136)[ph];s.img(tint("ink/sp_settings.png","#4A66B8"),W-z*1.08,H-z*(1.16,1.12)[ph],z*1.1,z*1.1,"coup de pinceau",.9);s.img(small(OWN("settings"),620),W-z*.93,H-z*(1.04,1.0)[ph],z*.86,z*.86,"la cloche");s.e()
    im=crop(C_("listen"));z=H*.88;w=z*im.shape[1]/im.shape[0];s.img(small(im,1000),(40,4)[ph],H*.15,w,z,"lui, il ecoute");x=(664,282)[ph]
    s.lame(x+(56,30)[ph],(54,16)[ph],"SETTINGS",(62,29)[ph],IVORY,True)
    for i,(n,v,ic) in enumerate((("Sound",.8,"settings"),("Music",.5,"wind"),("Street",.65,"players"),("Camera",.45,"here"))): rope(s,ph,x-(0,-14)[ph]-i*(14,5)[ph],(236+i*84) if not ph else (94+i*46),(500,300)[ph],n,v,ic,i==0)
    y=(578,280)[ph];toggle(s,ph,x-(62,14)[ph],y,"Calm screen",False,"No shake, no wide camera moves");toggle(s,ph,x-(84,26)[ph],y+(86,42)[ph],"Do not disturb",True,"No one asks you for a duel")
    if not ph: s.t(604,766,"What each key does",21,700,IVORY);s.key(560,744,"X",30);s.t(890,766,"Tell us about a problem",21,700,IVORY);s.key(846,744,"Y",30);s.t(560,858,"Back",20,600,IVORY);s.key(520,836,"B",28);s.t(676,858,"Left and right pull the rope",20,600,PALE)
    else: s.t(256,368,"What each button does",15,700,IVORY);s.t(446,368,"Tell us about a problem",15,700,IVORY);s.img(tint(DISC,NIGHT),14,8,46,46,"retour",.95);s.ic("chevron",25,19,24,IVORY)
    return s.out(f"maq8/reglages{'-telephone' if ph else ''}.svg")
def controls(ph=False):
    s=frame("Les commandes",ph)
    if not ph:
        nightpage(s,ph,None);head_(s,ph,"CONTROLS","Keyboard and mouse. Take your pad in hand and this page follows");K_=[("Move",[("W A S D","Walk"),("Shift","Run, held"),("Space","Jump"),("C","Let go of a wall")]),("Strike",[("Click","Strike"),("R click","Heavy blow"),("V","Grab and throw"),("E","Chase him")]),("Defend",[("F","Guard, held"),("Q","Dodge"),("X","Swap out, when hit"),("G","Fake a heavy blow")]),("Powers",[("1 2 3 4","Your techniques"),("Y","Your last strength"),("Z","Chakra, held"),("R","Throw a tool")])]
        for i,(n,L_) in enumerate(K_):
            x=64+i*376;s.t(x,234,n,27,700,IVORY);s.line(x-2,246,90,8,IVORY)
            for j,(k,t) in enumerate(L_): y=286+j*66;w=40*(1 if len(k)<2 else .32*len(k)+.7);s.rect(x,y,w,40,IVORY,1,6,"touche");s.t(x+w/2,y+27,k,19,700,INK,"middle");s.t(x+w+16,y+27,t,19,600,IVORY)
        s.t(64,604,"The Avenger's strings",27,700,IVORY);s.line(62,616,268,8,IVORY)
        for i,(n,L_) in enumerate((("Launch him",("Click","Click","R click")),("Get behind him",("Click","Click","Q")),("Sweep his legs",("Click","Click","Click","R click")))):
            x=64+i*500;s.t(x,662,n,20,700,IVORY);X=x
            for k in L_: w=38*(1 if len(k)<2 else .32*len(k)+.7);s.rect(X,680,w,38,IVORY,1,6,"touche");s.t(X+w/2,706,k,18,700,INK,"middle");X+=w+14
        foot(s,("B","Back"),("Q","Another fighter"))
    else:
        im=fight(0);h,w=im.shape[:2];c=int(w*390/844);s.img(im[40:40+c],0,0,844,390,"le duel",1,".jpg",84);s.rect(0,0,844,390,NIGHT,.80,0,"voile de nuit");head_(s,ph,"CONTROLS","Your thumbs, where they already are")
        s.img(tint(DISC,GREY),46,238,116,116,"manche",1);s.img(tint(DISC,IVORY),78,266,54,54,"pouce",.95);s.t(104,376,"Move. Push far to run",13.5,700,IVORY,"middle")
        T_=[(742,286,88,"strike","Strike",786,384,"middle"),(676,334,50,"jump","Jump",668,364,"end"),(664,276,50,"dash","Dash",652,306,"end"),(790,226,48,"guard","Guard",784,222,"end"),(612,338,46,"sub","Swap",604,366,"end")]
        for x,y,q,i,n,tx,ty,a in T_: seal(s,x,y,q,i)
        for x,y,ic in ((604,262,"fire"),(614,204,"fire"),(648,156,"kunai"),(702,126,"lightning")): s.img(tint(DISC,"#2E427E"),x,y,56,56,"technique",1);s.ic(ic,x+13,y+12,30,IVORY)
        s.img(tint(DISC,IVORY),776,142,60,60,"l'ultime",1);s.ic("lightning",790,155,32,INK)
        for t,x,y,a,P_ in (("Strike",560,384,"end",[(566,380),(660,386),(752,366)]),("Jump",560,356,"end",[(566,352),(630,356),(676,358)]),("Swap out, when hit",560,328,"end",[(566,325),(590,336),(614,352)]),("Dash, dodge",560,298,"end",[(566,294),(610,304),(664,302)]),("Your four techniques",560,262,"end",[(566,258),(590,268),(606,282)]),("Your last strength",560,132,"end",[(566,128),(680,130),(778,164)]),("Guard, held",560,100,"end",[(566,96),(800,100),(818,226)])):
            s.t(x,y,t,14.5,700,IVORY,a,1,halo(4));s.path(path(stroke(P_,.8,.5,4),1),IVORY,0,0,1,.75,"fil")
        s.t(24,122,"Right thumb on the picture: look around",14.5,600,IVORY);s.t(24,146,"Run at a wall: run up it",14.5,600,IVORY)
    return s.out(f"maq8/commandes{'-telephone' if ph else ''}.svg")
# ------------------------------------------------------------------ the way in
def loading(ph=False):
    """the brush draws the gate while the village is built behind it: the stroke under the name is how far it is"""
    s=frame("Le chargement",ph);nightpage(s,ph,None);W,H=s.w,s.h;s.img(tint("ink/sp_map.png","#4A66B8"),W*.5-H*.56,-H*.10,H*1.12,H*1.12,"coup de pinceau",.95);z=H*.70;s.img(small(OWN("map"),900),W/2-z/2,H*.01,z,z,"La Porte, peinte trait par trait")
    c=(112,52)[ph];_,wd=word("NINJA DUEL");w=wd*c/14;s.lame(W/2-w/2,H*(.655,.650)[ph],"NINJA DUEL",c,IVORY,True,1,out=NIGHT,ow=(22,11)[ph],shift=1.7,gap=.62);y=H*.655+c*1.24;s.path(path(trait(300,24,3,.18),1),"#42507F",W/2-w/2,y,(18,9)[ph]/24,1,"ce qui reste",w/300);s.d.append(f'<clipPath id="av"><rect x="{W/2-w/2}" y="{y-6}" width="{w*.62}" height="40"/></clipPath>');s.raw('<g clip-path="url(#av)">');s.path(path(trait(300,24,3,.18),1),RED,W/2-w/2,y,(18,9)[ph]/24,1,"ce qui est pret",w/300);s.e()
    s.t(W/2,H*(.905,.925)[ph],"Guard at the last moment: the blow comes back to him",(23,15)[ph],600,IVORY,"middle");s.t(W/2,H*(.945,.975)[ph],"The market is opening",(17,13)[ph],500,DIM,"middle");return s.out(f"maq8/chargement{'-telephone' if ph else ''}.svg")
def create(ph=False):
    s=frame("L'arrivee, qui es-tu",ph);street_(s,ph,3,.12);blade_(s,.62 if not ph else .56,.44 if not ph else .42);W,H=s.w,s.h;s.d.append(f'<clipPath id="nc"><path d="M{W*(.62,.56)[ph]} 0L{W} 0L{W} {H}L{W*(.44,.42)[ph]} {H}Z"/></clipPath>');s.raw('<g clip-path="url(#nc)">');s.img(tint("ink/ridges.png","#5E79C4"),W*.42,H*.56,W*.6,H*.46,"les cretes",.26);s.img(tint("ink/sp_dressing.png","#4A66B8"),W-H*.72,-H*.12,H*.74,H*.74,"coup de pinceau",.55);s.e()
    im=crop(C_("gate"));z=H*.90;w=z*im.shape[1]/im.shape[0];s.img(small(im,1100),(150,56)[ph],H*.13,w,z,"lui, a la porte");s.g("le garde",(96,14)[ph],(118,20)[ph] if not ph else 64);s.img(tint(STR,NIGHT),(-50,-20)[ph],(-46,-24)[ph],(520,268)[ph],(96,50)[ph],"trait d'encre",.94);s.t(0,(8,5)[ph],"« The guards want a face. »",(25,14.5)[ph],700,IVORY);s.e()
    x=(1000,482)[ph];s.lame(x-(20,10)[ph],(58,16)[ph],"WHO ARE YOU?",(58,28)[ph],IVORY,True);tabs(s,ph,["Outfit","Hair","Colour","Headband"],1,x-(56,14)[ph],(170,76)[ph])
    for i,f in enumerate(("moi_calm","ken","nao","riku","sumi","goro")):
        q=(150,82)[ph];X=x-(40,6)[ph]+(i%3)*(178,104)[ph]-(i//3)*(26,6)[ph];Y=(216,92)[ph]+(i//3)*(172,92)[ph];on=i==1;face(s,f,X+q/2,Y+q/2,q,"#8FA3DA",on)
        if on: s.line(X+q*.2,Y+q*1.02,q*.6,(9,6)[ph],RED if False else IVORY)
    s.t(x-(96,14)[ph],(606,302)[ph],"Bowl cut",(26,17)[ph],700,IVORY);s.t(x-(96,14)[ph],(638,321)[ph],"« Your mom would love it. »",(19,13.5)[ph],500,PALE)
    if not ph: s.t(912,744,"Surprise me",20,600,IVORY);s.key(872,722,"X",28);go(s,ph,1240,790,318,"That's me","A")
    else: s.t(468,358,"Surprise me",15,600,IVORY);go(s,ph,640,330,192,"That's me")
    return s.out(f"maq8/creation{'-telephone' if ph else ''}.svg")
def strip_(s,ph,y,h,rot=-.7): s.g("le lin des paroles",0,0,f"rotate({rot} {s.w/2} {y+h/2})");s.pan((106,24)[ph]+4,y+8,s.w-(212,48)[ph],h,"#0B0F1E","ombre");s.pan((106,24)[ph],y,s.w-(212,48)[ph],h,LINEN);s.e()
def talk_(ph=False):
    """he is there, in the street, the words under him: no frame round a portrait"""
    s=frame("Un dialogue, le garde de la porte",ph);street_(s,ph,2.2,.06);W,H=s.w,s.h;im=crop(C_("guard"));z=H*1.12;w=z*im.shape[1]/im.shape[0];s.img(small(im,1100),W*(.60,.60)[ph],H*.07,w,z,"le garde, vu de pres");y,h=(604,214) if not ph else (258,112);strip_(s,ph,y,h)
    s.g("son nom",(150,40)[ph],y-(34,18)[ph],"rotate(-2)");s.img(tint(STR,NIGHT),(-40,-20)[ph],(-16,-9)[ph],(330,178)[ph],(84,46)[ph],"trait d'encre",.97);s.t(0,(34,19)[ph],"The Gatekeeper",(24,15.5)[ph],700,IVORY);s.e()
    s.t((160,46)[ph],y+(98,54)[ph],"New face. Good. You look like you can fall down stairs.",(28,16.5)[ph],700,INK);s.t((160,46)[ph],y+(138,77)[ph],"Three ninja are waiting past the gate. Pick the one you want to be like.",(23,14)[ph],500,SOFT)
    s.g("la suite",W-(230,92)[ph],y+(156,76)[ph]);s.trait(0,0,(64,34)[ph],(18,11)[ph],RED,3,.2,-6);s.e()
    if not ph: s.key(W-312,y+146,"E",32,LINEN,INK);s.t(160,868,"Hold E to pass",18,600,IVORY,"start",1,halo(5))
    else: s.t(826,28,"Pass",15,700,IVORY,"end",1,halo(4))
    return s.out(f"maq8/dialogue{'-telephone' if ph else ''}.svg")
def racket(ph=False):
    s=frame("Un choix, la bande de la ruelle",ph);street_(s,ph,2.2,.10);W,H=s.w,s.h;im=crop(C_("thug"));z=H*1.08;w=z*im.shape[1]/im.shape[0];s.img(small(im,1100),W*(.10,.10)[ph],H*.06,w,z,"le voyou, vu de pres");s.g("ses mots",W*(.36,.36)[ph],H*.15);s.img(tint(STR,NIGHT),(-60,-28)[ph],(-54,-28)[ph],(660,366)[ph],(116,60)[ph],"trait d'encre",.95);s.t(0,(10,6)[ph],"« Toll street. Eighty Ryō, please. »",(29,16.5)[ph],700,IVORY);s.e()
    x=(880,430)[ph]
    for i,(k,n,sub,ic) in enumerate((("1","Fight him","Win, and you take 120 of his","duels"),("2","Pay","80 of your 1,240 Ryō","shop"),("3","Run","If you are fast enough","run"))):
        y=(330+i*138) if not ph else (112+i*76);s.g(f"choix {n}",x-i*(18,7)[ph],y)
        if i==0: s.trait(-30,-12 if not ph else -6,(560,346)[ph],(122,66)[ph],RED,2,.26)
        else: s.img(tint(STR,NIGHT),-30,-8 if not ph else -5,(590,366)[ph],(116,64)[ph],"trait d'encre",.94)
        s.ic(ic,(26,14)[ph],(24,12)[ph],(52,30)[ph],"#fff" if i==0 else IVORY);s.t((104,58)[ph],(48,26)[ph],n,(28,17)[ph],700,"#fff" if i==0 else IVORY);s.t((104,58)[ph],(78,45)[ph],sub,(18,13.5)[ph],600,"#fff" if i==0 else PALE)
        if not ph: s.key(-14,38,k,30)
        s.e()
    s.g("le temps qui reste",x-(60,20)[ph],(772,342)[ph]);fuse(s,0,0,(560,340)[ph],(22,12)[ph],.62,IVORY);s.t(0,(54,30)[ph],"Then he swings first",(19,13.5)[ph],600,IVORY,"start",1,halo((5,4)[ph]));s.e();return s.out(f"maq8/choix{'-telephone' if ph else ''}.svg")
def first(ph=False):
    """one thing at a time, on the thing itself, gone once it is done"""
    s=frame("Le premier combat, la consigne au bon moment",ph);im=fight(0);h,w=im.shape[:2];W,H=s.w,s.h;c=int(w*390/844);s.img(im if not ph else im[40:40+c],0,0,W,H,"le premier duel (capture Studio)",1,".jpg",88);u=.52 if ph else 1
    side(s,"moi","focus","You",.90,.0,.62,2,False,u,W);side(s,"rival","smug","The bandit",.72,.0,.5,1,True,u,W)
    s.g("la consigne",W*(.315,.30)[ph],H*(.665,.60)[ph]);s.img(tint(STR,NIGHT),(-70,-34)[ph],(-30,-16)[ph],(700,384)[ph],(150,82)[ph],"trait d'encre",.96)
    if not ph: s.key(0,18,"F",56);s.t(80,42,"Hold it when his arm goes up",28,700,IVORY);s.t(80,76,"The guard stops everything but a throw",19,500,PALE)
    else: s.ic("guard",0,6,34,IVORY);s.t(46,22,"Hold Guard when his arm goes up",15.5,700,IVORY);s.t(46,42,"It stops everything but a throw",13.5,500,PALE)
    s.e();s.g("ou il en est",W*.5-(66,38)[ph],(168,88)[ph]);
    for i in range(4): s.path("M0 -9L8 0L0 9L-8 0Z",IVORY,i*(44,25)[ph],0,(1,.7)[ph],1 if i<2 else .35,"etape")
    s.e()
    if ph:
        for x,y,q,i in ((742,286,88,"strike"),(676,334,50,"jump"),(664,276,50,"dash")): seal(s,x,y,q,i,None,0,False)
        s.img(tint(DISC,IVORY),738,196,78,78,"le bouton dont on parle",1);s.ic("guard",757,214,40,INK);s.img(tint(DISC,NIGHT),46,238,116,116,"manche",.42);s.img(tint(DISC,IVORY),78,266,54,54,"pouce",.92)
    else: s.t(1536,862,"I know how to fight",19,700,IVORY,"end",1,halo(5));s.key(1300,840,"P",28)
    return s.out(f"maq8/premier-combat{'-telephone' if ph else ''}.svg")
# ------------------------------------------------------------------ on the village's screen
def hud8(s,ph):
    W=s.w;z=106 if ph else 206;m=14 if ph else 34;mini(s,W-z-m,m-(4 if ph else 6),z,(0,-3080),330 if not ph else 300,"Main street",-18,ph,(z*.70,z*.26));menub(s,W-z-m-(58 if ph else 84),m-(2 if ph else 2),50 if ph else 70,not ph)
    if ph:
        for x,y,q,i in ((738,284,84,"strike"),(672,328,50,"jump"),(668,262,50,"dash"),(716,214,50,"guard"),(782,206,50,"chakra")): seal(s,x,y,q,i)
        s.img(tint(DISC,NIGHT),46,238,116,116,"manche",.42);s.img(tint(DISC,IVORY),78,266,54,54,"pouce",.92)
def news(ph=False):
    s=frame("Les gains : la bourse, une nouvelle",ph);street_(s,ph,0,0,dy=60);hud8(s,ph);W,H=s.w,s.h
    s.g("la bourse",(64,24)[ph],(40,14)[ph]);s.img(tint(STR,NIGHT),(-58,-28)[ph],(-22,-10)[ph],(560,310)[ph],(116,62)[ph],"trait d'encre",.95);s.ic("shop",0,(14,8)[ph],(44,27)[ph],IVORY);s.t((60,37)[ph],(47,28)[ph],"1,280",(29,18)[ph],700,IVORY);s.t((160,96)[ph],(46,28)[ph],"+40",(21,14.5)[ph],700,PALE);bar(s,(60,37)[ph],(62,37)[ph],(200,112)[ph],(12,8)[ph],.72,"#6FB1F5");s.t((226,138)[ph],(46,28)[ph],"Level 6",(16,13)[ph],600,PALE);s.e()
    x,y,w,h=(996,300,540,136) if not ph else (330,124,316,80);s.g("la nouvelle",x,y,"rotate(-1.2)");s.pan(5,8,w,h,"#0B0F1E","ombre");s.pan(0,0,w,h,LINEN);q=(124,72)[ph];s.img(small(PW("wire_trap"),300),(8,5)[ph],(4,3)[ph],q,q,"ce qu'elle ouvre");s.t((146,84)[ph],(50,30)[ph],"You can learn Wire Trap",(23,15)[ph],700,INK);s.t((146,84)[ph],(82,49)[ph],"One page, and you have three",(18,13.5)[ph],500,SOFT);s.trait((146,84)[ph],(98,58)[ph],(110,64)[ph],(16,10)[ph],RED,3,.2,-1)
    if not ph: s.key(w-52,h-50,"E",32,LINEN,INK)
    s.e();return s.out(f"maq8/nouvelle{'-telephone' if ph else ''}.svg")
def level(ph=False):
    s=frame("Un niveau de plus",ph);street_(s,ph,2,.10,dy=60);W,H=s.w,s.h;s.raw(f'<path id="la bande de nuit" d="M0 {H*.30}L{W} {H*.17}L{W} {H*.66}L0 {H*.79}Z" fill="{NIGHT}" opacity=".97"/>');pass
    import auras6;b_,_m,f_=auras6.storm();bk=crop(b_.im());im=crop(C_("o_collar"));z=H*.84;w=z*im.shape[1]/im.shape[0];zz=z*1.22;zw=zz*bk.shape[1]/bk.shape[0];s.img(small(bk,900),W*.765-zw/2,H*.985-zz+H*.0,zw,zz,"son chakra");s.img(small(im,1000),W*.765-w/2,H*.955-z,w,z,"lui, son chakra monte");s.g("le niveau",W*.07,H*.36,"rotate(-5.2)");q=s.lame(0,0,"LEVEL 7",(136,62)[ph],IVORY,True,1,shift=1.7,gap=.62);s.line((4,2)[ph],(158,72)[ph],q,(16,8)[ph],IVORY);s.e()
    s.g("ce qu'il ouvre",W*.078,H*.70,"rotate(-5.2)");s.t(0,0,"The Avenger, three pages to spend",(25,15.5)[ph],700,IVORY);s.e();go(s,ph,(1240,640)[ph],(796,326)[ph],(318,192)[ph],"See what is new","A");s.t((64,24)[ph],(858,372)[ph],"Keep walking",(20,15)[ph],600,IVORY,"start",1,halo((5,4)[ph]))
    return s.out(f"maq8/niveau{'-telephone' if ph else ''}.svg")
def invite(ph=False):
    s=frame("Un defi recu",ph);street_(s,ph,0,0,dy=60);hud8(s,ph);x,y,w,h=(64,64,700,214) if not ph else (20,14,440,122)
    s.g("le defi",x,y,"rotate(-.9)");s.pan(6,9,w,h,"#0B0F1E","ombre");s.pan(0,0,w,h,LINEN);q=(178,104)[ph];s.img(tint(DISC,"#8FA3DA"),(14,8)[ph],(16,9)[ph],q,q,"galet",1);im=hd("mimi");hh=q*1.02;ww=hh*im.shape[1]/im.shape[0];s.img(small(im,460),(14,8)[ph]+q/2-ww/2,(6,3)[ph],ww,hh,"celle qui defie");X=(212,122)[ph]
    s.t(X,(56,32)[ph],"Mimi_Lune wants to fight you",(26,16.5)[ph],700,INK);s.t(X,(86,51)[ph],"Genin, first to two rounds",(18,13.5)[ph],500,SOFT);s.trait(X-(8,5)[ph],(112,64)[ph],(236,146)[ph],(58,46)[ph],RED,2,.3);s.t(X+(116,62)[ph],(150,93)[ph],"Fight her",(21,15.5)[ph],700,"#fff","middle");s.t(X+(300,164)[ph],(150,93)[ph],"Not now",(20,15.5)[ph],700,INK)
    if not ph: s.key(X+14,129,"E",26);s.key(X+262,129,"X",26,LINEN,INK)
    fuse(s,X,(186,109)[ph],w-X-(30,18)[ph],(12,7)[ph],.70,INK,"#CDBF9F");s.e();return s.out(f"maq8/defi{'-telephone' if ph else ''}.svg")
def notices(ph=False):
    """one form for all that the village tells him: a stroke of night, a sign, one line, at most one thing to do"""
    s=frame("Les annonces : un seul trait, un signe, une phrase",ph);street_(s,ph,0,.05,dy=60);hud8(s,ph)
    L_=[("strike","Clumsy Riku hit you. Hit him back to fight",.8,None),("duels","Asked Sumi for a duel. Waiting for her",None,"Take it back"),("players","Paper Yuki said no",None,None),("close","Nothing is being saved right now. You can play",None,None),("shop","Not enough Ryō, 360 short",None,"See what pays")]
    for i,(ic,t,f,a) in enumerate(L_[:5] if not ph else L_[:5]):
        y=(48+i*122) if not ph else (12+i*50);fs=(24,15)[ph];w=len(t)*fs*.53+(180,92)[ph]+(len(a)*fs*.52+(40,22)[ph] if a else 0);s.g(f"annonce {i+1}",(64,24)[ph],y);s.img(tint(STR,NIGHT),(-56,-28)[ph],(-14,-6)[ph],w/.70,(104,50)[ph],"trait d'encre",.95);s.ic(ic,0,(16,7)[ph],(42,25)[ph],IVORY);s.t((60,36)[ph],(47,25)[ph],t,fs,700,IVORY)
        if a: s.t((60,36)[ph]+len(t)*fs*.53+(34,18)[ph],(47,25)[ph],a,fs*.92,700,"#A9BBE8")
        if f: fuse(s,(60,36)[ph],(62,33)[ph],(420,250)[ph],(10,6)[ph],f)
        s.e()
    return s.out(f"maq8/annonces{'-telephone' if ph else ''}.svg")
# ------------------------------------------------------------------ yes, no, not yet
def ask(ph,n,title,lines,yes,no,pic,sp,face_="lui",back=None,keys=("A","B"),extra=None,pz=1.):
    s=frame(n,ph);W,H=s.w,s.h
    if back is None: street_(s,ph,8,.40)
    else:
        im=cv2.GaussianBlur(cv2.resize(back,(960,540)),(0,0),5);c=int(960*390/844);s.img(im if not ph else im[40:40+c],0,0,W,H,"le terrain, flou",1,".jpg",80);s.rect(0,0,W,H,NIGHT,.40,0,"voile")
    s.raw(f'<path id="la bande de nuit" d="M0 {H*.24}L{W} {H*.12}L{W} {H*.80}L0 {H*.90}Z" fill="{NIGHT}" opacity=".97"/><path id="son bord" d="M0 {H*.24-(6,3)[ph]}L{W} {H*.12-(6,3)[ph]}L{W} {H*.12}L0 {H*.24}Z" fill="{IVORY}"/>');s.img(tint(f"ink/sp_{sp}.png","#4A66B8"),W*.60,H*.02,H*.94,H*.94,"coup de pinceau",.9);im=crop(pic);z=H*.90*pz;w=z*im.shape[1]/im.shape[0];s.img(small(im,1000),W*.775-w/2,H*.50-z/2,w,z,face_)
    s.g("ce qui est dit",W*.075,H*.36,"rotate(-3.2)");s.lame(0,0,title,(74,35)[ph],IVORY,True,1,shift=1.6,gap=.58)
    y=(134,66)[ph]
    for i,l in enumerate(lines): s.t((3,2)[ph],y+i*(34,20)[ph],l,(25,16)[ph] if i==0 else (20,14)[ph],700 if i==0 else 500,IVORY if i==0 else PALE)
    if extra: extra(s,(3,2)[ph],y+len(lines)*(34,20)[ph])
    s.e();go(s,ph,(110,52)[ph],(650,284)[ph],(390,216)[ph],yes,keys[0]);s.t((560,290)[ph],(692,315)[ph],no,(22,15.5)[ph],700,IVORY)
    if not ph: s.key(518,670,keys[1],28)
    return s
def confirm(ph=False): return ask(ph,"Une confirmation : quitter le duel","LEAVE THE DUEL?",["It counts as a loss: 9 points of your rank","Sumi keeps the round she won"],"Stay and fight","Leave",P("moi_garde"),"duels","lui",fight(0),("A","B"),None,1.02).out(f"maq8/confirmation{'-telephone' if ph else ''}.svg")
def error(ph=False): return ask(ph,"Une erreur : le village ne repond pas","NO ANSWER",["The village did not hear you. Nothing was paid","Your Ryō and your clothes are as they were"],"Ask again","Back to the village",OWN("settings"),"settings","la cloche, muette",None,("A","B"),None,.86).out(f"maq8/erreur{'-telephone' if ph else ''}.svg")
def locked(ph=False):
    im=PW("curse_mark").copy();a=im[...,3].copy();im[...,:3]=np.array([110,78,62],np.uint8);im[...,3]=(a*.95).astype(np.uint8)
    def ex(s,x,y): bar(s,x,y+(4,2)[ph],(420,226)[ph],(24,14)[ph],.66,IVORY,back="#26315C");s.t(x+(440,238)[ph],y+(24,14)[ph],"6 of 9",(20,14)[ph],700,IVORY)
    s=ask(ph,"Pas encore a lui : une technique verrouillee","NOT YET",["The Curse Mark comes at level 9","You are level 6. A duel against a player counts twice"],"Find a duel","Back",im,"techniques","ce qu'il ne sait pas encore",None,("A","B"),ex,.92);z=(96,50)[ph];s.img(tint(DISC,IVORY),s.w*.775-z/2,s.h*.50-z/2,z,z,"galet",1);s.ic("padlock",s.w*.775-z*.28,s.h*.50-z*.29,z*.56,INK);return s.out(f"maq8/verrouille{'-telephone' if ph else ''}.svg")
ALL=[duels_,players,ranks,cup,entry,shop,ryo,buy,bought,settings,controls,loading,create,talk_,racket,first,news,level,invite,notices,confirm,error,locked]
if __name__=="__main__":
    os.makedirs("maq8",exist_ok=True);w=sys.argv[1].split(",") if len(sys.argv)>1 else None;L_=[f for f in ALL if not w or f.__name__ in w];F=[]
    for f in L_: F+=[f(),f(True)]
    shots(F);N_=[os.path.basename(p)[:-4] for p in F]
    r=lambda n:(lambda a:cv2.resize(a,(1000,int(a.shape[0]*1000/a.shape[1])),interpolation=cv2.INTER_AREA))(cv2.imread(f"maq8/{n}.png"))
    for i in range(0,len(N_),4):
        R_=[np.vstack([r(N_[j]),r(N_[j+1])]) for j in range(i,min(i+4,len(N_)),2)];cv2.imwrite(f"m8_{i//4}.jpg",np.hstack(R_))
    print(len(N_),"screens",(len(N_)+3)//4,"boards")
