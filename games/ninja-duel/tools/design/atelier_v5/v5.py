# The definitive dressing room: the picture of the room, and over it only what must be read. 60 % D3, 25 % D1, 15 % D2.
import sys;sys.path.insert(0,"/tmp/dz/v5");sys.path.insert(1,"/tmp/dz/v4")
import v4,os,cv2
from v4 import *
import math
RAD=math.radians
CV=((0,15.6,1.25),-1.0,27.1);CT=((-1.45,8.9,1.75),-1.0,27.1)
def proj(p,asp,at):
    x,y,z=[a-b for a,b in zip(p,at[0])];a=RAD(at[1]);d=-y;f=d*math.cos(a)+z*math.sin(a);u=z*math.cos(a)-d*math.sin(a);t=math.tan(RAD(at[2]/2));return .5-x/(2*f*t*asp),.5-u/(2*f*t)
TOP=[("tunic","Genin tunic",None),("highcollar","High collar",None),("jacket","Track jacket",600),("haori","Short haori",600),("gi","Training gi",600)]
PO5=[("nice","Nice guy",900),("seal","Calm seal",900),("easy","Too easy",1200),("sky","To the sky",1200),("tired","Not even tired",1500)]
KIN=[("set","Sets"),("top","Top"),("bottom","Legs"),("arms","Arms"),("feet","Feet"),("headband","Band"),("mask","Mask"),("cape","Cape"),("back","Back"),("hair","Hair"),("dye","Dye")]
from ink_shapes import EXTRA
IC.update(EXTRA)
def slots(sel,f0,f1,wsel,n=5):
    r=(f1-f0-wsel)/(n-1);x=f0;o=[]
    for i in range(n): w=wsel if i==sel else r;o.append(x+w/2);x+=w
    return o
def pans(W,H,L,items,kind,fs=12,ic_=30,lab=True,top=.32):
    f0,f1,fy,h=L;o="";n=11;w=(f1-f0)*W/n
    for i in range(n):
        if i>=len(items): continue
        k,t=items[i];on=i==kind;cx=f0*W+w*(i+.5);c=INK if on else "#E6EAF6";y=fy*H+h*top
        o+=at(cx-ic_/2,y,ic(k,ic_,c))+(tx(cx-w/2,y+ic_+7,t,fs,700 if on else 600,c,f"width:{w:.0f}px;text-align:center") if lab else "")
    return o
def tabs(x,y,sel,fs=17,gap=30,c=INK,g="#4B443D"): return at(x,y,f'<div style="display:flex;gap:{gap}px;font-size:{fs}px">'+"".join(f'<span style="font-weight:{700 if t==sel else 500};color:{c if t==sel else g}">{t}</span>' for t in ("Outfit","Expression","Identity"))+"</div>")
def act(cx,y,p,own,h=58,fs=17,w=None):
    w=w or (258 if p else 176);t=f'<span>{"Buy at the market" if False else "To the market"}</span>{price(p,fs,"#fff",700)}' if p else f"<span>{own}</span>"
    return at(cx-w/2,y,stroke_(w,h,6))+at(cx-w/2+28,y+2,f'<div style="height:{h-6}px;display:flex;align-items:center;gap:11px;font-size:{fs}px;font-weight:700;color:#fff">{t}</div>')
def D(name,bg,sel=2,poses=False,own=None,say_=None,kind=1,red=False,sub=None):
    W,H=1600,900;o=img(bg,0,0,W,H,"","cover")+pans(W,H,(.015,.462,.075,118),EXPR if poses else KIN,0 if poses else kind)
    L=PO5 if poses else TOP;k,n,p=L[sel];X=slots(sel,.522,.992,.245*(.86 if poses else 1))
    o+=tabs(1010,26,"Expression" if poses else "Outfit")+at(1492,25,price(2400,17))
    yb=.44*H if poses else .418*H
    for i,(q,m,c) in enumerate(L):
        if i==sel: continue
        o+=at(X[i]*W-60,yb-18+(14 if poses else 0),f'<div style="width:120px;display:flex;justify-content:center">{price(c,14,"#3A332D",600) if c else f"<span style=font-size:14px;font-weight:500;color:#3A332D>{own_(q)}</span>"}</div>')
    ya=(.505 if poses else .43)*H
    o+=act(min(max(X[sel]*W,832+129),1580-129),ya,p,own or "Wear")
    t,w,h=lame(n,50,INK);o+=at(832,(.60 if poses else .545)*H,t)
    o+=tx(842,((.60 if poses else .545)*H)+h+2,sub or ("You are trying it on" if p else "Yours"),16,500,"#3A332D")
    o+=back(20,24,46)
    if say_: o+=say(say_,560 if not poses else 566,232,18)
    return scr(name,o)
own_=lambda k:"Worn" if k=="tunic" else "Yours"
def T(name,bg,sel=2,poses=False,say_=None,own=None,kind=1):
    W,H=844,390;o=img(bg,0,0,W,H,"","cover");L=PO5 if poses else TOP;k,n,p=L[sel]
    it=EXPR if poses else KIN;f0,f1=.055,.945;w=(f1-f0)*W/11
    for i,(q,t) in enumerate(it): on=i==(0 if poses else kind);o+=at(f0*W+w*(i+.5)-14,(9 if not on else 11),ic(q,28,INK if on else "#E6EAF6"))
    X=slots(sel,.385,.975,.27*(.86 if poses else 1))
    t,ww,h=lame(n,34,INK);o+=at(332,262,t)+tx(339,262+h-2,"You are trying it on" if p else "Yours",13,500,"#3A332D")
    o+=act(706,300,p,own or "Wear",56,15,200 if p else 150)
    if not poses and k=="jacket": o+=dot(560,322,"#F0802C",True,26)+dot(604,322,"#C4303A",False,26)
    # the pages, in his thumb's corner, on the wood
    o+=at(47,338,f'<div style="display:flex;align-items:center;gap:18px;height:40px;padding:0 16px;border-radius:9px;background:rgba(23,24,28,.62);font-size:13px;color:{POR}">'+"".join(f'<span style="font-weight:{700 if (t=="Expression")==poses and t!="Identity" else 500};opacity:{1 if (t=="Expression")==poses and t!="Identity" else .8}">{t}</span>' for t in ("Outfit","Expression","Identity"))+"</div>")
    o+=at(738,70,price(2400,13))
    o+=back(3,66,40)
    if say_: o+=say(say_,236,74,14)
    return scr(name,o,1)
if __name__=="__main__":
    v4.OUT="out"
    for n in ("desk","nice","haori","red","joy","tel","telnice","telhaori"):
        p=f"r/{n}.png"
        if os.path.exists(p): cv2.imwrite(f"/tmp/dz/v4/w/v5_{n}.jpg",cv2.imread(p),[1,90])
    S=[D("V5 tenues","v5_desk.jpg",say_="Orange suits me!"),D("V5 expressions","v5_nice.jpg",0,True,say_="Easy win!"),T("V5 telephone","v5_tel.jpg"),T("V5 telephone expressions","v5_telnice.jpg",0,True,say_=None)]
    os.chdir("/tmp/dz/v4");open("v4.html","w").write(html("".join(S)));v4.shots()
