# The choice of his inspiration, in the street, just inside the gate (27/12): the three wait there, the lens walks up to the one he looks at, his words come on the linen of TalkInk.
# The masters are the game's own bodies, as captured in Studio (cap/trio.jpg): nothing of them is drawn or changed. Words: Shared/Inspirations.
from screens8 import *
T_=cv2.imread("cap/trio.jpg")
WHO=[("Legion","The Loudmouth",(662,735),"Loud, reckless and not the sharpest kunai in the pouch.","He never gives up, mostly because he never notices he is losing.","With him: shadow clones, ramen and shouting your attacks."),
     ("Leaf","The Hard Worker",(1475,655),"Cannot do a single jutsu, so he runs five hundred laps before breakfast.","The most motivated boy in Konoha.","With him: pure taijutsu, ankle weights and the springtime of youth!"),
     ("Lion","The Avenger",(2325,750),"Brooding genius with a grudge against the whole world.","Never smiles. Trains out of pure spite.","With him: fire, lightning and a lot of hate.")]
def shot(cx,cy,w,W,H,fx,fy):
    """a lens on (cx,cy), `w` px of the capture wide, that point at (fx,fy) of the frame"""
    h=w*H/W;x=int(min(max(0,cx-fx*w),T_.shape[1]-w));y=int(min(max(0,cy-fy*h),T_.shape[0]-h));return T_[y:y+int(h),x:x+int(w)],x,y,W/w
def pastille(s,x,y,q,i,on):
    (cx,cy)=WHO[i][2];hy=cy-(168 if i!=1 else 95);r=92 if i!=1 else 62;f=T_[hy-r:hy+r,cx-r:cx+r];f=cv2.resize(f,(220,220),interpolation=cv2.INTER_CUBIC);m=np.zeros((220,220),np.uint8);cv2.circle(m,(110,110),104,255,-1,cv2.LINE_AA);f=np.dstack([f,m])
    if on: s.img(tint(DISC,IVORY),x-q*.58,y-q*.58,q*1.16,q*1.16,"anneau",1)
    s.img(f,x-q/2,y-q/2,q,q,WHO[i][1],1 if on else .82)
def row(s,ph,cx,y,on):
    """the eight: three to be met now, five the village keeps for later"""
    q=(66,42)[ph];d=(86,50)[ph];e=(46,28)[ph];g=(58,34)[ph];x=cx-(2*d+(26,14)[ph]+5*g)/2
    s.img(tint(STR,NIGHT),x-q*1.2,y-q*.86,2*d+5*g+q*2.5,q*1.72,"trait d'encre",.90)
    for i in range(3): pastille(s,x+i*d,y,q*(1.14 if i==on else .94),i,i==on)
    for i in range(5): X=x+2*d+(26,14)[ph]+(i+1)*g;s.img(tint(DISC,"#33416F"),X-e/2,y-e/2,e,e,"plus tard",1);s.ic("padlock",X-e*.27,y-e*.28,e*.54,"#AEBADF")
def words(s,ph,i,y,h):
    n,t,_,a,b,c=WHO[i];strip_(s,ph,y,h)
    s.g("son nom",(150,40)[ph],y-(34,18)[ph],"rotate(-2)");s.img(tint(STR,NIGHT),(-40,-20)[ph],(-16,-9)[ph],(330,186)[ph],(84,46)[ph],"trait d'encre",.97);s.t(0,(34,19)[ph],t,(24,15.5)[ph],700,IVORY);s.e()
    s.t((160,46)[ph],y+(80,42)[ph],a,(27,15.5)[ph],700,INK);s.t((160,46)[ph],y+(118,63)[ph],b,(22,14)[ph],500,SOFT);s.t((160,46)[ph],y+(160,86)[ph],c,(22,14)[ph],700,INK)
def choose(ph=False,i=0):
    """one of the three, near: he fills the street, what he brings is said by him, what to do is beside him"""
    s=frame(f"Le choix du modele, {WHO[i][1]}",ph);W,H=s.w,s.h;(cx,cy)=WHO[i][2];lens=((980,1000),(720,740),(900,900))[i][ph];im,x0,y0,k=shot(cx,cy,lens,W,H,.27,((.50,.52),(.50,.52),(.58,.68))[i][ph])
    s.img(cv2.resize(im,(W*(1,2)[ph],H*(1,2)[ph]),interpolation=cv2.INTER_CUBIC),0,0,W,H,"le village et les trois maitres (capture Studio)",1,".jpg",92)
    row(s,ph,W*(.70,.66)[ph],(82,40)[ph],i);y,h=(638,204) if not ph else (270,104);words(s,ph,i,y,h)
    x=(880,438)[ph]
    for j,(kk,n,sub,ic) in enumerate((("E","He's my inspiration","His techniques become yours to learn","check" if "check" in IC else "pin"),("2","Try his kit","In training, nothing at stake","duels"),("3","Later","Go and see the other two first","run"))):
        yy=(192+j*138) if not ph else (80+j*62);w_=(640,392)[ph];s.g(f"choix {n}",x-j*(18,7)[ph],yy)
        if j==0: s.trait(-30,-12 if not ph else -6,w_,(122,60)[ph],RED,2,.26)
        else: s.img(tint(STR,NIGHT),-30,-8 if not ph else -5,(700,410)[ph],(116,58)[ph],"trait d'encre",.94)
        s.ic(ic,(26,14)[ph],(24,10)[ph],(52,28)[ph],"#fff" if j==0 else IVORY);s.t((104,56)[ph],(48,23)[ph],n,(28,16.5)[ph],700,"#fff" if j==0 else IVORY);s.t((104,56)[ph],(78,41)[ph],sub,(18,13.2)[ph],600,"#fff" if j==0 else IVORY,"start",1,halo((5,3.4)[ph]) if j else f'stroke="{RED}" stroke-width="{(5,3.4)[ph]}" paint-order="stroke" stroke-linejoin="round"')
        if not ph: s.key(-14,38,kk,30)
        s.e()
    if not ph: s.key(160,858,"A",28);s.key(194,858,"D",28);s.t(234,878,"Look at the next one",18,600,IVORY,"start",1,halo(5))
    else:
        for X,r,n in ((26,180,"le precedent"),(330,0,"le suivant")): s.g(n,X+22,150,f"rotate({r})");s.img(tint(DISC,NIGHT),-23,-23,46,46,"rond",.9);s.path("M-5 -9L7 0L-5 9",IVORY,0,0,1,1,"chevron");s.e()
    return s.out(f"maq8/choix-maitre{'' if i==0 else '-'+WHO[i][0].lower()}{'-telephone' if ph else ''}.svg")
def arrive(ph=False):
    """as he comes through the gate: the three, the street behind them, one line; he walks up to the one he likes"""
    s=frame("Le choix du modele, l'arrivee",ph);W,H=s.w,s.h;w=(2090,2300)[ph];im,x0,y0,k=shot(1475,700,w,W,H,.5,.52);s.img(cv2.resize(im,(W*(1,2)[ph],H*(1,2)[ph]),interpolation=cv2.INTER_AREA),0,0,W,H,"le village et les trois maitres (capture Studio)",1,".jpg",92)
    for (n,t,(cx,cy),*_ ) in WHO:
        X=(cx-x0)*k;Y=(cy-(300 if n!="Leaf" else 185)-y0)*k;q=len(t)*(14.2,9.8)[ph]+(70,40)[ph];s.g(f"nom {t}",X-q/2,Y-(34,20)[ph]);s.img(tint(STR,NIGHT),0,0,q,(50,30)[ph],"trait d'encre",.95);s.t(q*.43,(33,20)[ph],t,(20,13.5)[ph],700,IVORY,"middle");s.e()
    s.g("ce qu'on lui demande",W*.5,H*(.86,.84)[ph]);s.img(tint(STR,NIGHT),(-400,-216)[ph],(-46,-26)[ph],(800,432)[ph],(118,66)[ph],"trait d'encre",.95);s.t(0,(2,0)[ph],"Which one do you want to be like?",(29,17)[ph],700,IVORY,"middle");s.t(0,(36,20)[ph],"Walk up to him, he will tell you",(19,13.5)[ph],500,PALE,"middle");s.e()
    return s.out(f"maq8/choix-maitre-arrivee{'-telephone' if ph else ''}.svg")
def deposer(F,D="/home/claude/roblox-dev/games/ninja-duel/docs/design/systeme/maquettes/a-integrer/"):
    """the drawings, their pictures and their measures into the library, without touching the other screens (library6 rewrites them all)"""
    import re,json,shutil
    from playwright.sync_api import sync_playwright
    JS=re.search(r'JS="""(.*?)"""',open("library6.py").read(),re.S)[1];M=json.load(open(D+"mesures.json"))
    with sync_playwright() as p:
        b=p.chromium.launch();g=b.new_page()
        for f in F:
            n=os.path.basename(f)[:-4];t=open(f).read();w,h=[int(v) for v in re.search(r'width="(\d+)" height="(\d+)"',t).groups()];g.set_viewport_size(dict(width=w,height=h));g.set_content(f'<body style="margin:0">{t}</body>');M[n]=dict(cadre=[w,h],calques=[{**c,"dans":c.get("dans")} if "dans" not in c else c for c in g.evaluate(JS)]);shutil.copy(f,D);cv2.imwrite(D+n+".jpg",cv2.imread(f[:-4]+".png"),[1,88])
        b.close()
    open(D+"mesures.json","w").write("{\n"+",\n".join(f'"{n}":{{"cadre":{json.dumps(v["cadre"])},"calques":[\n'+",\n".join(json.dumps(c,ensure_ascii=False) for c in v["calques"])+"\n]}" for n,v in M.items())+"\n}\n")
if __name__=="__main__":
    F=[arrive(),arrive(True)]+[choose(p,i) for i in range(3) for p in (False,True)];shots(F,1);print(len(F))
    if "--deposer" in sys.argv: deposer(F)
