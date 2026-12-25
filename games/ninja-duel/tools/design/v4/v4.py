# D1, D2, D3: the three evolutions of the validated mix. One generator, every image taken from the same renders.
import base64,os,sys,json
from lang import *
from ico import ic,IC
b64=lambda p:base64.b64encode(open(p,"rb").read()).decode()
RED,INK,POR,GRA="#E84B3C","#17181C","#F7F7F5","#54575F"
USED={}
def img(n,x,y,w,h,css="",fit="contain",pos="center"):
    c="i_"+n.split(".")[0].replace("-","_");USED[c]=n;return f'<div class="im {c}" style="left:{x:.0f}px;top:{y:.0f}px;width:{w:.0f}px;height:{h:.0f}px;background-size:{fit};background-position:{pos};{css}"></div>'
def at(x,y,h,css="",cls=""): return f'<div class="abs {cls}" style="left:{x:.0f}px;top:{y:.0f}px;{css}">{h}</div>'
def tx(x,y,t,fs=16,w=500,c=INK,css="",cls=""): return f'<div class="abs {cls}" style="left:{x:.0f}px;top:{y:.0f}px;font-size:{fs}px;font-weight:{w};color:{c};white-space:nowrap;{css}">{t}</div>'
def svg(w,h,d,css=""): return f'<svg xmlns="http://www.w3.org/2000/svg" width="{w:.0f}" height="{h:.0f}" viewBox="0 0 {w:.0f} {h:.0f}" style="display:block;{css}">{d}</svg>'
def stroke_(L,h,seed=3,c=RED,dry=.32): return svg(L,h,f'<path d="{path(trait(L,h,seed,dry),1)}" fill="{c}"/>')
def gate(w,h,fill=POR,lean=.05,wave=.03,r=10,op=1): return svg(w,h+4,f'<path transform="translate(0 2)" d="{path(porte(w,h,lean,wave,r),1)}" fill="{fill}" fill-opacity="{op}"/>')
def lame(t,h,c=INK,cut=True,slope=None,**k): return title(t,h,cut,col=c,slope=slope,**k)
n_=lambda v:f"{v:,}"
def coin(s,c=INK): return ic("ryo",s,c)
def price(v,fs=15,c=INK,w=600): return f'<div style="display:flex;align-items:center;gap:{fs*.36:.0f}px;font-size:{fs}px;font-weight:{w};color:{c};white-space:nowrap">{coin(round(fs*1.22),c)}<span>{v if isinstance(v,str) else n_(v)}</span></div>'
def say(t,x,y,fs=19,flip=False):
    if BARE: return ""
    w=len(t)*fs*.545+46;h=fs*2.75;s=porte(w,h,-.10,.03,9);tail=Polygon([(24,h-8),(50,h-6),(8,h+24)]) if not flip else Polygon([(w-24,h-8),(w-50,h-6),(w-8,h+24)])
    return at(x,y,svg(w,h+28,f'<path d="{path(unary_union([s,tail]),1)}" fill="{POR}"/>',"filter:drop-shadow(0 8px 14px rgba(25,43,70,.16))"))+tx(x,y,t,fs,600,css=f"width:{w:.0f}px;height:{h:.0f}px;line-height:{h:.0f}px;text-align:center")
TOPS=[("tunic","Genin tunic",None),("highcollar","High collar",None),("jacket","Track jacket",600),("haori","Short haori",600),("gi","Training gi",600),("turtle","Turtleneck",600)]
POSES=[("nice","Nice guy",900),("seal","Calm seal",900),("easy","Too easy",1200),("sky","To the sky",1200),("tired","Not even tired",1500),("hungry","Still hungry",1500)]
KIND=[("top","Top"),("bottom","Legs"),("arms","Arms"),("feet","Feet"),("headband","Band"),("mask","Mask"),("cape","Cape"),("back","Back"),("hair","Hair"),("dye","Dye")]
EXPR=[("victory","Victory"),("emote","Emote"),("aura","Aura"),("chakra","Chakra")]
FIELD={"tunic":"#5B6BB0","highcollar":"#3F4C93","jacket":"#F08A33","haori":"#8CCBD6","gi":"#D9C49A","turtle":"#8A63B8","nice":"#F08A33","seal":"#33507F","easy":"#D9A43A","sky":"#6FB4D8","tired":"#5E9A78","hungry":"#8A63B8"}
own=lambda k,p:"Worn" if k=="tunic" else "Yours"
import cv2
def ar(n): a=cv2.imread("w/"+n,-1);return a.shape[1]/a.shape[0]
def pale(c,k=.42): r=[int(c[i:i+2],16) for i in (1,3,5)];return "#%02X%02X%02X"%tuple(int(255+(q-255)*k) for q in r)
def garm(k,x,y,H,W=None,css="filter:drop-shadow(0 10px 10px rgba(35,25,15,.22))",n=None):
    n=n or f"face_{k}.png";r=ar(n);h=H;w=r*h
    if W and w>W: w=W;h=w/r
    return img(n,x-w/2,y-h,w,h,css)
BARE=False
def hero(n,x,y,s,css=""): return "" if BARE else img(n,x-280*s,y-738*s,560*s,840*s,css)
def back(x,y,s=52): return at(x,y,gate(s,s,POR,.07,.05,6))+at(x+s*.24,y+s*.27,ic("chevron",round(s*.52),INK))
shadow=lambda x,y,w,h,a=.34:f'<div class="abs" style="left:{x-w/2:.0f}px;top:{y-h/2:.0f}px;width:{w:.0f}px;height:{h:.0f}px;border-radius:50%;background:rgba(48,26,12,{a});filter:blur({h*.30:.0f}px)"></div>'
def scr(i,o,ph=False): return f'<div class="screen{" ph" if ph else ""}" id="{i}" data-name="{i}">{o}</div>'
# ------------------------------------------------------------------ D1: Japanese minimalism. The wall is the page.
def line(x0,x1,y,sel0,sel1,seed=4):
    """one thin line of ink across the wall; the part under what he chose is the red stroke"""
    o=""
    for a,b,q in ((x0,sel0,1),(sel1,x1,2)):
        if b-a>20: o+=at(a,y-3,stroke_(b-a,6,seed+q,INK,.12))
    return o+at(sel0-8,y-10,stroke_(sel1-sel0+26,20,seed,RED))
def nav1(x,y,sel,gap=30,fs=17):
    o="";
    for t in ("Outfit","Expression","Identity"): o+=f'<span style="font-size:{fs}px;font-weight:{700 if t==sel else 500};color:{INK if t==sel else GRA}">{t}</span>'
    return at(x,y,f'<div style="display:flex;gap:{gap}px">{o}</div>')
def D1(poses=False,sel=None,him=None,w=None,red=False,name=None,kind=0):
    o=img("wall.jpg",0,0,1600,900,"","cover")
    o+=shadow(330,868,470,54)+hero(him or ("h_pose_nice_3.png" if poses else "h_jacket_rest_calm.png"),326,872,1.1)
    o+=back(36,36)+nav1(724,58,"Expression" if poses else "Outfit",34,18)+at(1470,58,price(2400,18))
    K=EXPR if poses else KIND;x=722
    for i,(k,t) in enumerate(K):
        on=i==kind;o+=at(x,122,ic(k,30,INK if on else "#6E6A66"));
        if on or poses: o+=tx(x+40,127,t,16,700 if on else 500,INK if on else GRA);x+=40+len(t)*9+40
        else: x+=64
    X0,X1,Y=728,1566,372;L=POSES if poses else TOPS;sel=(0 if poses else 2) if sel is None else sel;cw=(X1-X0)/6;cx=lambda i:X0+cw*(i+.5)
    o+=line(X0,X1,Y,cx(sel)-84,cx(sel)+84)
    for i,(k,n,p) in enumerate(L):
        on=i==sel
        o+=(img(f"c_{k}.png",cx(i)-(98 if on else 74),Y-(188 if on else 146),196 if on else 148,196 if on else 148,"" if on else "opacity:.92") if poses else garm(k,cx(i),Y-(12 if on else 7),204 if on else 142,(168 if k=='tunic' else 188) if on else (112 if k=='tunic' else 128),n="face_jacketred.png" if red and k=="jacket" else None))
        if on: continue
        o+=at(cx(i)-60,Y+20,f'<div style="width:120px;display:flex;justify-content:center">{price(p,14,GRA,500) if p else f"<span style=font-size:14px;color:{GRA}>{own(k,p)}</span>"}</div>')
    k,n,p=L[sel];o+=tx(712,430,n,56,800,INK,"font-family:Manrope;letter-spacing:-.045em;line-height:1")
    if k=="jacket": o+=dot(1090,446,"#F0802C",not red)+dot(1132,446,"#C4303A",red)
    o+=at(1296,424,gate(264,64,INK,.05,.05,8))+at(1296,424,f'<div style="width:264px;height:68px;display:flex;align-items:center;justify-content:center;gap:12px;font-size:17px;font-weight:600;color:{POR}">'+(f'<span>To the market</span>{price(p,17,POR)}' if p else "<span>Wear</span>")+"</div>")
    o+=say(w or ("Easy win!" if poses else "Orange suits me!"),(520 if poses else 470),(150 if poses else 168)) if w!="" else ""
    o+="" if BARE else at(40,826,mark(40,"#5A3420","#5A3420"))
    return scr(name or "D1 "+("expressions" if poses else "garments"),o)
def dot(x,y,c,on=False,s=26):
    p=Polygon([(s/2+s/2*(1+.05*math.sin(a*3+len(c)))*math.cos(a),s/2+s/2*(1+.05*math.cos(a*2))*math.sin(a)) for a in np.linspace(0,math.tau,40,endpoint=False)])
    return at(x,y,svg(s,s,f'<path d="{path(p,.94,.8,.8)}" fill="{c}"/>'))+(at(x-6,y-6,svg(s+12,s+12,f'<path d="{path(p.buffer(5).difference(p.buffer(3)),1,6,6)}" fill="{INK}"/>')) if on else "")
# ------------------------------------------------------------------ D2: premium anime. Slant, big drawing, big title.
SL=-.21   # the slope of every slant of this screen: the blade's
def para(x,y,w,h,c,k=.21,extra=""): return at(x,y,svg(w+h*k,h,f'<path d="M{h*k:.1f} 0H{w+h*k:.1f}L{w:.1f} {h}H0Z" fill="{c}"/>{extra}'))
def screen_dots(w,h,c,k=.21,step=11,op=1,rev=False):
    """five per cent of manga: a screen of dots that dies away, only in the coloured field"""
    o=""
    for j in range(int(h/step*1.15)+1):
        for i in range(int(w/step)+2):
            x=i*step+(j%2)*step/2;y=j*step*.87;t=y/h;r=step*.52*max(0,(t if rev else 1-t)-.42)*1.35
            if r>.5 and 0<=x-r and x+r<=(701-.21*y if w==712 else w) and y+r<=h: o+=f"M{x-r:.1f} {y:.1f}a{r:.1f} {r:.1f} 0 1 0 {2*r:.1f} 0a{r:.1f} {r:.1f} 0 1 0 {-2*r:.1f} 0"
    return at(0,0,svg(w,h,f'<path d="{o}" fill="{c}" fill-opacity="{op}"/>'))
def D2(poses=False,sel='jacket',him=None,w=None,red=False,name=None):
    f="#C4303A" if red else FIELD["nice" if poses else sel];nm_={k:(n,p) for k,n,p in TOPS}[sel];wd=nm_[0].split()
    if not poses:
        o=para(-200,0,1090,900,f)+img("win_room.png",0,0,960,900,"","100% 100%")
        o+=shadow(400,880,560,60,.30)
        o+=para(716,0,34,900,f)
        o+=hero(him or f"h_{sel}_collar_7.png",424,1130,1.62)
        # the cut-in: his face, drawn, at the moment he chooses
        if not BARE and sel=="jacket" and not red: o+=img("cut_face.png",0,596,470,304,"","100% 100%")
        HT=min(136,int(136*650/max(lame(q,136)[1] for q in wd)));t1,w1,h1=lame(wd[0],HT,INK,slope=SL*.55);t2,w2,h2=lame(wd[-1] if len(wd)>1 else "",HT,INK,slope=SL*.55) if len(wd)>1 else ("",0,0)
        o+=at(912,74 if len(wd)>1 else 170,t1)+at(868,226,t2)
        o+=at(840,418,stroke_(540,78,6))+at(880,428,f'<div style="height:58px;display:flex;align-items:center;gap:16px;font-size:21px;font-weight:700;color:#fff">{"<span>To the market</span>"+price(nm_[1],21,"#fff",700) if nm_[1] else "<span>Wear</span>"}</div>')
        if sel=="jacket": o+=dot(1446,442,"#F0802C",not red,30)+dot(1500,442,"#C4303A",red,30)
        x=760;y=560;H=236
        for i,(k,n,p) in enumerate(TOPS):
            on=k==sel;w_=214 if on else 104;c=pale(f) if on else "#E7E6E3"
            o+=para(x,y-(18 if on else 0),w_,H+(18 if on else 0),c)
            mid=x+w_/2+H*.105
            o+=garm(k,mid,y+(182 if on else 166),236 if on else 132,240 if on else 122,n="face_jacketred.png" if red and k=="jacket" else None)
            o+=at(x+16,y+H-34,f'<div style="font-size:14px;font-weight:600;color:{INK if on else GRA};white-space:nowrap">{n if on else (price(p,14,GRA) if p else own(k,p))}</div>')
            x+=w_+8
        o+=para(700,822,900,78,INK).replace('L900','L950')
        o+=f'<div class="abs" style="left:900px;top:822px;width:700px;height:78px;background:{INK}"></div>'
        for i,(k,t) in enumerate(KIND): o+=at(770+i*(66)+(58 if i else 0),846,ic(k,30,POR if i==0 else "#8E919A"))
        o+=tx(808,851,"Top",16,700,POR)
        nv=("Outfit","Expression","Identity")
        o+=at(1172,30,f'<div style="display:flex;gap:28px;font-size:17px">'+"".join(f'<span style="font-weight:{700 if t=="Outfit" else 500};color:{INK if t=="Outfit" else GRA}">{t}</span>' for t in nv)+"</div>")+at(1488,29,price(2400,17))
        o+=say(w or "Orange suits me!",560,120,20) if w!="" else ""
    else:
        o=f'<div class="abs" style="left:0;top:0;width:1600px;height:900px;background:{INK}"></div>'
        X=[(-250,900)];x=712;W=[None,152,152,152,152,152]
        o+=para(-250,0,762,900,f)
        dots=screen_dots(712,430,"#C9621A",op=.55);o+=f'<div class="abs" style="left:0;top:0">{dots}</div>'
        o+=img("d2_nice.png",0,0,712,900,"","100% 100%")
        for i,(k,n,p) in enumerate(POSES[1:]):
            o+=para(x-188,0,172,900,FIELD[k]);o+=img(f"bar_{k}.png",x-188,0,172+189,900,"","100% 100%")
            o+=at(x-176+6,846,f'<div style="font-size:15px;font-weight:600;color:{POR};white-space:nowrap">{price(p,15,POR)}</div>');x+=182
        t,w,h=lame("Nice guy",138,POR,slope=SL*.42);o+=at(44,640,t)
        o+=at(56,810,stroke_(440,66,6))+at(92,813,f'<div style="height:58px;display:flex;align-items:center;gap:16px;font-size:20px;font-weight:700;color:#fff"><span>To the market</span>{price(900,20,"#fff",700)}</div>')
        D_="#5A2B0C"
        for i,(k,t) in enumerate(EXPR): o+=at(42,128+i*54,f'<div style="display:flex;align-items:center;gap:10px;font-size:16px;font-weight:{700 if i==0 else 500};color:{INK if i==0 else D_}">{ic(k,30,INK if i==0 else D_)}<span>{t}</span></div>')
        o+=at(116,50,'<div style="display:flex;gap:28px;font-size:17px">'+"".join(f'<span style="font-weight:{700 if t=="Expression" else 500};color:{INK if t=="Expression" else D_}">{t}</span>' for t in ("Outfit","Expression","Identity"))+"</div>")
        o+=say("Easy win!",596,236,22)
        o+=at(1490,848,price(2400,17,POR))
    return scr(name or "D2 "+("expressions" if poses else "garments"),o+back(36,36))
# ------------------------------------------------------------------ D3: Ninja Duel. No panel: the shop is the interface.
STR=json.load(open("strips.json")) if os.path.exists("strips.json") else []
Q=1600/1920
def curtain(items,sel=0,s=Q,dx=0,dy=0,fs=13,ics=40,drop=22,only=None):
    o=""
    for i,(x,y,w,h) in enumerate(STR):
        k=items[i] if i<len(items) else None;on=i==sel;X,Y,Wd,H=dx+x*s,dy+y*s,w*s,h*s;H2=H+(drop if on else 0)
        o+=img(f"{'linen' if on else 'strip'}_{i}.png",X,Y,Wd,H2,"transform-origin:50% 0","100% 100%")
        if k: c=INK if on else "#DDE2F0";o+=at(X+Wd/2-ics/2,Y+H*.27+(drop*.35 if on else 0),ic(k[0],ics,c))+(tx(X,Y+H*.27+ics+8+(drop*.35 if on else 0),k[1],fs,700 if on else 600,c,f"width:{Wd:.0f}px;text-align:center") if fs else "")
    return o
def rail(x0,x1,y,h=16): 
    return at(x0,y,svg(x1-x0,h+8,f'<path d="M0 1.500C{(x1-x0)*.3:.0f} -1 {(x1-x0)*.7:.0f} 3 {x1-x0} 1V{h}H0Z" fill="#6E4028"/><path d="M0 {h*.62:.1f}H{x1-x0}V{h}H0Z" fill="#55301C"/><path d="M0 1.500C{(x1-x0)*.3:.0f} -1 {(x1-x0)*.7:.0f} 3 {x1-x0} 1V4H0Z" fill="#8E5A3B"/>',"filter:drop-shadow(0 9px 7px rgba(40,22,10,.32))"))
def hang(k,cx,y,s,a=0,tint=""): return img(f"hang_{k}{tint}_{a}.png",cx-s/2,y-s*.142,s,s,"filter:drop-shadow(-12px 14px 12px rgba(45,28,14,.26))")
# where each garment hangs when one is chosen: it comes forward and turns to him, the others close up and show their side
def rack(sel,x0,x1,wsel=290,n=6):
    r=(x1-x0-wsel)/(n-1);x=x0;o=[]
    for i in range(n):
        w=wsel if i==sel else r;o.append(x+w/2);x+=w
    return o
def D3(poses=False,sel=None,him=None,w=None,red=False,name=None,kind=0,buy=None,purse=2400,slash=False):
    o=img("room.jpg",0,0,1600,900,"","cover")
    o+=curtain(EXPR if poses else KIND,kind)
    o+=shadow(424,874,430,46)+hero(him or ("h_pose_nice_3.png" if poses else "h_jacket_rest_calm.png"),424,878,1.0)
    nv=("Outfit","Expression","Identity");s="Expression" if poses else "Outfit"
    o+=at(1022,36,'<div style="display:flex;gap:30px;font-size:17px">'+"".join(f'<span style="font-weight:{700 if t==s else 500};color:{INK if t==s else "#5C534B"}">{t}</span>' for t in nv)+"</div>")+at(1486,35,price(purse,17))
    o+=rail(976,1600,88)
    sel=(0 if poses else 2) if sel is None else sel;L=POSES if poses else TOPS;k,n,p=L[sel]
    if not poses:
        X=rack(sel,1012,1590,300)
        for i in list(range(sel))+list(range(5,sel,-1))+[sel]:
            on=i==sel;o+=hang(L[i][0],X[i],88,440 if on else 318,0 if on else 4,"red" if red and on else "")
        cx=X[sel];ty=354 if k in ("jacket","turtle","tunic") else 372
    else:
        X=rack(sel,1006,1596,232)
        for i in [j for j in range(5,-1,-1) if j!=sel]+[sel]:
            on=i==sel;w_=206 if on else 68;h=318 if on else 282;o+=img("banner.png" if on else "banner_side.png",X[i]-w_/2,92,w_,h,"filter:drop-shadow(-10px 12px 10px rgba(45,28,14,.26))","100% 100%")
            iw=226 if on else 62;o+=img(f"c_{L[i][0]}_ink.png",X[i]-iw/2,128 if on else 158,iw,238 if on else 156,"","100% 100%" if not on else "contain")
        cx=X[sel];ty=414
    lab=buy or ("To the market" if p else "Wear");sw=300 if p and not buy else 190;cx=min(max(cx,1000+sw/2-14),1590-sw/2)
    if slash: o+=at(-120,300,stroke_(1880,300,6))+at(470,350,lame("Yours",150,POR)[0])
    else: o+=at(cx-sw/2,ty,stroke_(sw,66,6))+at(cx-sw/2+32,ty+4,f'<div style="height:56px;display:flex;align-items:center;gap:13px;font-size:18px;font-weight:700;color:#fff"><span>{lab}</span>{price(p,18,"#fff",700) if p and not buy else ""}</div>')
    wd=n.split();a=" ".join(wd[:-1]) or wd[0];b=wd[-1] if len(wd)>1 else ""
    LH=108 if len(a)<9 else 84;t1,w1,h1=lame(a,LH,POR);sh="filter:drop-shadow(0 3px 10px rgba(30,14,6,.40))"
    o+=at(872,604 if b else 680,t1,sh)
    if b: t2,w2,h2=lame(b,108,POR);o+=at(918,742,t2,sh)
    if k=="jacket": o+=roll(1458,786,"#F0802C",not red)+roll(1528,786,"#C4303A",red)
    o+=say(w or ("Easy win!" if poses else "Orange suits me!"),(610 if poses else 560),(280 if poses else 262)) if w!="" else ""
    return scr(name or "D3 "+("expressions" if poses else "garments"),o+back(20,30,50)+("" if BARE else at(24,640,mark(40,"#D9B48A","#D9B48A"))))
def roll(x,y,c,on=False,s=52):
    # the end of a roll of cloth: that is how a tailor shows a colour
    g="".join(f'<circle cx="{s/2}" cy="{s/2}" r="{s*q}" fill="none" stroke="#17181C" stroke-opacity=".16" stroke-width="1.400"/>' for q in (.20,.27,.34,.41))
    return at(x-6,y-6,svg(s+12,s+12,f'<g transform="translate(6 6)">'+(f'<circle cx="{s/2}" cy="{s/2}" r="{s/2+4}" fill="none" stroke="{POR}" stroke-width="3"/>' if on else "")+f'<circle cx="{s/2}" cy="{s/2}" r="{s/2-1}" fill="{c}"/>{g}<circle cx="{s/2}" cy="{s/2}" r="{s*.12}" fill="#C99A62"/></g>'))
# ------------------------------------------------------------------ phone, 844 x 390 points, safe margins 47
def P1():
    o=img("wall.jpg",0,0,844,475,"","100% 100%")
    o+=hero("h_jacket_rest_calm.png",190,470,.66)+back(47,14,44)+nav1(372,20,"Outfit",20,14)+at(728,20,price(2400,14))
    for i,(k,t) in enumerate(KIND): o+=at(366+i*43.5,56,f'<div style="width:44px;height:44px;display:flex;align-items:center;justify-content:center">{ic(k,24,INK if i==0 else "#6E6A66")}</div>')
    X0,X1,Y=360,800,192;cw=(X1-X0)/6;cx=lambda i:X0+cw*(i+.5);o+=line(X0,X1,Y,cx(2)-40,cx(2)+40)
    for i,(k,n,p) in enumerate(TOPS):
        on=i==2;o+=garm(k,cx(i),Y-(9 if on else 5),88 if on else 68,94 if on else 66)
        if not on: o+=at(cx(i)-36,Y+12,f'<div style="width:72px;display:flex;justify-content:center">{price(p,12,GRA,500) if p else f"<span style=font-size:12px;color:{GRA}>{own(k,p)}</span>"}</div>')
    o+=tx(364,236,"Track jacket",27,800,INK,"font-family:Manrope;letter-spacing:-.04em;line-height:1")
    o+=dot(546,238,"#F0802C",True,22)+dot(586,238,"#C4303A",False,22)
    o+=at(622,224,gate(176,52,INK,.05,.05,7))+at(622,224,f'<div style="width:176px;height:56px;display:flex;align-items:center;justify-content:center;gap:9px;font-size:14px;font-weight:600;color:{POR}"><span>To the market</span>{price(600,14,POR)}</div>')
    return scr("D1 phone",o,1)
def P2():
    f=FIELD["jacket"];o=f'<div class="abs" style="left:0;top:0;width:844px;height:390px;background:{POR}"></div>'+img("win_room.png",0,0,416,390,"","100% 100%")+para(310,0,15,390,f)
    o+=hero("h_jacket_collar_7.png",206,556,.76)+back(47,14,44)
    t,w,h=lame("Track jacket",43,INK,slope=SL*.4);o+=at(424,46,t)+at(728,16,price(2400,14))+nav1(434,17,"Outfit",20,14)
    o+=at(412,112,stroke_(250,48,6))+at(434,116,f'<div style="height:38px;display:flex;align-items:center;gap:9px;font-size:15px;font-weight:700;color:#fff"><span>To the market</span>{price(600,15,"#fff",700)}</div>')+dot(686,124,"#F0802C",True,24)+dot(730,124,"#C4303A",False,24)
    x=372;H=132
    for i,(k,n,p) in enumerate(TOPS):
        on=k=="jacket";w=116 if on else 56;o+=para(x,186-(10 if on else 0),w,H+(10 if on else 0),pale(f) if on else "#E7E6E3")+garm(k,x+w/2+14,186+(98 if on else 88),112 if on else 62,122 if on else 72)
        if not on: o+=at(x+6,186+H-22,f'<div style="font-size:12px;font-weight:600;color:{GRA}">{price(p,12,GRA) if p else own(k,p)}</div>')
        x+=w+5
    o+=f'<div class="abs" style="left:352px;top:328px;width:492px;height:62px;background:{INK}"></div>'
    for i,(k,t) in enumerate(KIND): o+=at(366+i*43.4,334,f'<div style="width:43px;height:44px;display:flex;align-items:center;justify-content:center">{ic(k,24,POR if i==0 else "#8E919A")}</div>')
    return scr("D2 phone",o,1)
def P3():
    s=844/1920;o=img("room.jpg",0,-30,844,475,"","100% 100%")
    o+=curtain(KIND,0,s*1.02,18,-22,0,26,10)+hero("h_jacket_rest_calm.png",252,500,.62)
    o+=rail(516,844,44,9);X=rack(2,532,806,150)
    for i in (0,1,5,4,3,2): o+=hang(TOPS[i][0],X[i],44,206 if i==2 else 150,0 if i==2 else 4)
    o+=at(X[2]-92,178,stroke_(206,46,6))+at(X[2]-74,180,f'<div style="height:40px;display:flex;align-items:center;gap:8px;font-size:14px;font-weight:700;color:#fff"><span>To the market</span>{price(600,14,"#fff",700)}</div>')
    t,w,h=lame("Track jacket",31,POR);o+=at(414,324,t,"filter:drop-shadow(0 2px 7px rgba(30,14,6,.45))")+roll(714,318,"#F0802C",True,40)+roll(764,318,"#C4303A",False,40)+at(740,12,price(2400,14))+nav1(532,13,"Outfit",15,13)
    return scr("D3 phone",o+back(47,330,44),1)
CSS="@font-face{font-family:Inter;font-weight:100 900;src:url(data:font/woff2;base64,%s) format('woff2')}@font-face{font-family:Manrope;font-weight:200 800;src:url(data:font/woff2;base64,%s) format('woff2')}"%tuple(b64(f"/tmp/dz/node_modules/@fontsource-variable/{f}/files/{f}-latin-wght-normal.woff2") for f in ("inter","manrope"))+"*{box-sizing:border-box;margin:0;padding:0}body{background:#DADCE0;font-family:Inter;padding:60px;width:3400px}.screen{position:relative;width:1600px;height:900px;overflow:hidden;background:#F7F7F5;margin-bottom:80px}.ph{width:844px;height:390px}.im{background-repeat:no-repeat;position:absolute}.abs{position:absolute}"
def html(body):
    im="".join(f".{c}{{background-image:url(data:image/{'jpeg' if n.endswith('jpg') else 'png'};base64,{b64('w/'+n)})}}" for c,n in USED.items() if os.path.exists("w/"+n));miss=[n for n in USED.values() if not os.path.exists("w/"+n)]
    if miss: print("missing",miss)
    return f'<!doctype html><html><head><meta charset="utf-8"><style>{CSS}{im}</style></head><body>{body}</body></html>'
def shots(sel=None,scale=1):
    from playwright.sync_api import sync_playwright
    with sync_playwright() as p:
        b=p.chromium.launch(executable_path="/usr/bin/google-chrome",args=["--no-sandbox"]);g=b.new_page(viewport={"width":3400,"height":1200},device_scale_factor=scale);g.goto("file:///tmp/dz/v4/v4.html");g.wait_for_timeout(700)
        for e in g.query_selector_all(".screen"):
            i=e.get_attribute("id")
            if not sel or any(i.startswith(q) for q in sel): e.screenshot(path=f"out/{i.replace(' ','_')}.png")
        b.close()
ALL=[lambda:D1(),lambda:D1(True),lambda:P1(),lambda:D2(),lambda:D2(True),lambda:P2(),lambda:D3(),lambda:D3(True),lambda:P3()]
if __name__=="__main__":
    os.makedirs("out",exist_ok=True);sel=sys.argv[1:]
    N=["D1 garments","D1 expressions","D1 phone","D2 garments","D2 expressions","D2 phone","D3 garments","D3 expressions","D3 phone"]
    open("v4.html","w").write(html("".join(f() for f,n in zip(ALL,N) if not sel or any(n.startswith(q) for q in sel))));shots()
