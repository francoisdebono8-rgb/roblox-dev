from svg6 import *
from wash import noise,sm
import json,os
D="/tmp/claude-tool-results/9addf9dd-2fba-5cc6-9c14-efcdcc255262/";import glob
street=lambda k:cv2.imread(glob.glob(D+f"*{k}*")[0])
MJ=json.load(open("map.json"));MAP=cv2.imread("map.png")
def maptile(x,z,studs,px,seed=1,round_=1.):
    """the village painted, seen through a patch of ink: its edge is a brush's, no frame"""
    s=MJ["n"]/(2*MJ["half"]);cx,cy=(x+MJ["half"])*s,(z-MJ["cz"]+MJ["half"])*s;r=studs/2*s;M=np.float32([[px/(2*r),0,px/2-cx*px/(2*r)],[0,px/(2*r),px/2-cy*px/(2*r)]]);t=cv2.warpAffine(MAP,M,(px,px),flags=cv2.INTER_CUBIC,borderMode=cv2.BORDER_REPLICATE)
    y,xx=np.mgrid[0:px,0:px].astype(np.float32);u,v=(xx-px/2)/(px/2),(y-px/2)/(px/2);rr=np.hypot(u,v);a=np.arctan2(v,u);q=np.random.RandomState(seed);w=sum(q.uniform(.4,1)*np.sin(a*k+q.uniform(0,6.3))/k for k in (2,3,5,9,14))
    e=.86+.045*w+.03*(noise(px,px,9,9,seed)-.5);ink=sm(-rr,-e-.05,-e+.0);inn=sm(-rr,-e+.045,-e+.075)
    c=np.array([48,26,20],np.float32);o=t*inn[...,None]+c*(1-inn[...,None]);return np.dstack([o,ink*255]).clip(0,255).astype(np.uint8)
def disc(px=200,seed=3,dry=.35):
    y,x=np.mgrid[0:px,0:px].astype(np.float32);u,v=(x-px/2)/(px/2),(y-px/2)/(px/2);rr=np.hypot(u,v);a=np.arctan2(v,u);q=np.random.RandomState(seed);w=sum(q.uniform(.4,1)*np.sin(a*k+q.uniform(0,6.3))/k for k in (2,3,4,7,12))
    e=.88+.05*w+.035*(noise(px,px,7,7,seed)-.5);m=sm(-rr,-e-.03,-e+.02);st=noise(px,px,px*.7,3.2,seed+4);st=cv2.warpAffine(st,cv2.getRotationMatrix2D((px/2,px/2),24,1.2),(px,px),borderMode=cv2.BORDER_REFLECT);m*=1-dry*sm(st,.60,.86)*sm(rr,.45,.95);return (m*255).clip(0,255).astype(np.uint8)
cv2.imwrite("ink/disc.png",disc(256))
STR=cv2.imread("ink/stroke.png",0);DISC=cv2.imread("ink/disc.png",0)
def arrow(s,x,y,z,rot=0):
    s.raw(f'<g id="lui" transform="translate({x} {y}) rotate({rot}) scale({z/24})"><path d="M0 -13L9.500 10Q0 5 -9.500 10Z" fill="{INK}" stroke="{IVORY}" stroke-width="3" stroke-linejoin="round" paint-order="stroke"/></g>')
def mini(s,x,y,z,pos,studs,name,rot,ph=False,goal=None):
    s.g("la carte peinte",x,y);s.img(maptile(*pos,studs,int(z*2)),0,0,z,z,"le village peint")
    if goal: s.trait(goal[0]-13,goal[1]-5,30,11,RED,3,.2,-14)
    arrow(s,z/2,z/2,22 if not ph else 17,rot)
    w=(len(name)*9.2+46) if not ph else len(name)*6.4+26;s.img(tint(STR,NIGHT),z/2-w/2-8,z-(12 if not ph else 10),w+22,34 if not ph else 22,"trait d'encre",.95);s.t(z/2,z+(11 if not ph else 5.5),name,16 if not ph else 11,600,IVORY,"middle");s.e()
def menub(s,x,y,z,key=True):
    s.g("bouton Menu",x,y);s.img(tint(DISC,NIGHT),0,0,z,z,"galet d'encre",.96);s.mark(z*.22,z*.20,z*.56,IVORY)
    if key: s.key(z*.70,z*.66,"N",22)
    s.e()
def goal(s,x,y,full=True,ph=False,k=1.):
    """what is asked of him: a stroke of night ink, laid, then lifted"""
    if ph: k=.62
    s.g("l'objectif",x,y,f"scale({k})");s.img(tint(STR,NIGHT),-58,-14,640,132,"trait d'encre",.95);s.ic("way",6,24,46,IVORY);w=s.lame(68,24,"Choose your inspiration",27,IVORY);s.t(69,79,"The Loudmouth, the Avenger or the Hard Worker",16,500,PALE);s.e()
def way(s,x,y,dist,k=1.):
    s.g("la piste",x,y,f"scale({k})");s.trait(-32,-12,66,24,RED,4,.25,-8);s.t(0,38,dist,17,700,IVORY,"middle",1,f'stroke="{NIGHT}" stroke-width="5" stroke-linejoin="round" paint-order="stroke"');s.e()
def talk(s,x,y,name,what,key="E",k=1.):
    s.g("parler",x,y,f"scale({k})");_,w=word(name);W=w*24/14;s.lame(-W/2,-30,name,24,IVORY,False,1,"start",NIGHT,9)
    s.trait(-84,8,176,46,RED,2,.3,0)
    if key: s.key(-62,18,key,26,RED if False else INK,IVORY)
    s.t(-24 if key else -14,38,what,20,700,"#FFFFFF");s.e()
def seal(s,x,y,z,ic,key=None,cool=0,on=True,c=NIGHT):
    s.g(f"sceau {ic}",x,y);s.img(tint(DISC,c),0,0,z,z,"galet d'encre",.93 if on else .55);s.ic(ic,z*.24,z*.23,z*.52,IVORY,1 if on and not cool else .38)
    if cool: s.t(z/2,z*.64,str(cool),z*.40,700,IVORY,"middle")
    if key: s.key(-z*.04,-z*.04,key,round(z*.30))
    s.e()
def village(state,ph=False):
    W,H=(844,390) if ph else (1600,900);n={"objectif":"nouvel objectif","repos":"en marche, rien d'autre","parler":"un habitant"}[state];s=S(W,H,f"HUD du village, {n}{' (telephone)' if ph else ''}")
    im=street("356238f5" if state!="repos" else "e972bcf6");h,w=im.shape[:2]
    if ph: c=int(w*390/844);im=im[(h-c)//2+(40 if state!="repos" else 60):][:c]
    s.img(im,0,0,W,H,"le village (capture Studio)",1,".jpg",90)
    z=106 if ph else 206;m=14 if ph else 34
    mini(s,W-z-m,m-(4 if ph else 6),z,(0,-3080),330 if not ph else 300,"Main street",-18,ph,(z*.70,z*.26))
    menub(s,W-z-m-(58 if ph else 84),m-(2 if ph else 2),50 if ph else 70,not ph)
    if state=="objectif": goal(s,24 if ph else 64,10 if ph else 34,ph=ph)
    if state!="parler": way(s,W*(.513 if state=="repos" else .665),H*(.30 if state=="repos" else .40),"142 m",.62 if ph else 1)
    if state=="parler": talk(s,W*.552,H*(.40 if not ph else .36),"THE WEAVER","Talk",None if ph else "E",.62 if ph else 1)
    if ph:
        for x,y,q,i in ((738,284,84,"strike"),(672,328,50,"jump"),(668,262,50,"dash"),(716,214,50,"guard"),(782,206,50,"chakra")): seal(s,x,y,q,i)
        s.img(tint(DISC,NIGHT),46,238,116,116,"manche",.42);s.img(tint(DISC,IVORY),78,266,54,54,"pouce",.92)
    else:
        for i,(ic,k,cd) in enumerate((("fire","1",0),("sub","2",0),("wind","3",4),("lightning","4",0))): seal(s,1290+i*72,806,62,ic,k,cd)
        s.trait(1292,786,276,12,"#7FB2F0",5,.15)
    return s.out(f"maq/hud-{state}{'-telephone' if ph else ''}.svg")
if __name__=="__main__":
    f=[village(a,b) for a in ("objectif","repos","parler") for b in (False,True)];shots(f)
    r=lambda n,w:(lambda a:cv2.resize(a,(w,int(a.shape[0]*w/a.shape[1])),interpolation=cv2.INTER_AREA))(cv2.imread(f"maq/{n}.png"))
    cv2.imwrite("h1.jpg",np.vstack([np.hstack([r("hud-objectif",1000),r("hud-parler",1000)]),np.hstack([r("hud-objectif-telephone",1000),r("hud-parler-telephone",1000)])]))
