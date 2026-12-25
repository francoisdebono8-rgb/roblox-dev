import base64,sys,re
from icons import svg,I
b64=lambda p:base64.b64encode(open(p,"rb").read()).decode()
CACHE={}
def im(n):
    if n not in CACHE: CACHE[n]=f"data:image/{'jpeg' if n.endswith('jpg') else 'png'};base64,"+b64("web/img/"+n)
    return CACHE[n]
def ic(n,st,s,c="#17181C",cut="#F7F7F5",acc=None): return svg(n,st,c,cut,acc).replace('width="24" height="24"',f'width="{s}" height="{s}" style="display:block;flex:none"',1)
USED={}
def img(n,css,cls="",alt=""):
    c="i_"+n.split(".")[0];USED[c]=n
    return f'<div class="im {c}" style="{css}"></div>'
TOPS=[("tunic","Genin tunic",None),("highcollar","High collar",None),("jacket","Track jacket",600),("haori","Short haori",600),("gi","Training gi",600),("turtle","Turtleneck",600)]
POSES=[("nice","Nice guy",900),("seal","Calm seal",900),("easy","Too easy",1200),("sky","To the sky",1200),("tired","Not even tired",1500),("hungry","Still hungry",1500)]
KINDS=["top","bottom","arms","feet","headband","mask","cape","back","hair","dye"]
EXPR=[("victory","Victory pose"),("emote","Emote"),("aura","Aura"),("chakra","Chakra")]
n_=lambda v:f"{v:,}"
RATIO={"tunic":(392,612),"highcollar":(687,697),"jacket":(660,612),"haori":(752,648),"gi":(713,613),"turtle":(642,646)}
FW=['inter','manrope']
FONT="".join(f"@font-face{{font-family:'{f}';font-weight:{w};src:url(data:font/woff2;base64,{b64(p)}) format('woff2')}}" for f,w,p in (("Inter","100 900","node_modules/@fontsource-variable/inter/files/inter-latin-wght-normal.woff2"),("Manrope","200 800","node_modules/@fontsource-variable/manrope/files/manrope-latin-wght-normal.woff2")))
CSS=FONT+"""
*{box-sizing:border-box;margin:0;padding:0}body{background:#DADCE0;font-family:Inter;color:#17181C;padding:60px;width:3400px}
.screen{position:relative;width:1600px;height:900px;overflow:hidden;background:#F7F7F5;margin-bottom:80px}
.ph{width:844px;height:390px}
.im{background-size:contain;background-repeat:no-repeat;background-position:center;position:absolute}
.abs{position:absolute}.row{display:flex;align-items:center}.col{display:flex;flex-direction:column}
.h{font-family:Manrope;font-weight:800;letter-spacing:-.03em;line-height:1.02}
.sb{font-weight:600}.md{font-weight:500}.g{color:#5C5F67}
/* A */
.glass{background:rgba(247,247,245,.74);backdrop-filter:blur(28px);border:1px solid rgba(255,255,255,.85);box-shadow:0 24px 60px rgba(25,43,70,.16)}
.A .tile{position:relative;background:rgba(255,255,255,.52);border-radius:24px;overflow:visible}
.A .tile.on{background:#fff;box-shadow:0 0 0 2.5px #E84B3C,0 16px 32px rgba(25,43,70,.16)}
/* C */
.C{color:#2B2140}.C .card{position:absolute;border-radius:30px}
"""
def coin(st,s,c="#17181C",cut="#F7F7F5"): return ic("ryo",st,s,c,cut)
def price(v,st,s,fs,c="#17181C",cut="#fff"):
    return f'<div class="row md" style="gap:5px;font-size:{fs}px;color:{c}">{coin(st,s,c,cut)}<span>{n_(v)}</span></div>'
def fit(n,h,w=None):
    a,b=RATIO[n];
    if w and a/b*h>w: h=w*b/a
    return a/b*h,h
# ------------------------------------------------------------------ A
def segA(sel,s=1):
    o=""
    for t in ("Outfit","Expression","Identity"):
        on=t==sel;o+=f'<div class="row sb" style="height:{44*s}px;padding:0 {20*s}px;border-radius:22px;font-size:{16*s}px;{"background:#17181C;color:#F7F7F5" if on else "color:#3E4149"}">{t}</div>'
    return f'<div class="row" style="height:{52*s}px;padding:4px;gap:2px;border-radius:26px;background:rgba(23,24,28,.06)">{o}</div>'
def A(poses=False):
    o=img("plate_A.jpg","inset:0;background-size:cover")
    h="joy" if poses else "calm"
    o+=f'<div class="abs" style="left:150px;top:812px;width:620px;height:120px;border-radius:50%;background:rgba(25,43,70,.22);filter:blur(28px)"></div>'
    o+=img(f"hero_{h}.png","left:86px;top:52px;width:690px;height:900px;background-position:center top" if not poses else "left:60px;top:52px;width:740px;height:900px;background-position:center top")
    o+=f'<div class="abs row glass" style="left:36px;top:36px;height:56px;padding:0 22px 0 14px;gap:8px;border-radius:28px">{ic("chevron","A",24)}<span class="sb" style="font-size:16px">Village</span></div>'
    g=""
    L=POSES if poses else TOPS;sel="nice" if poses else "jacket"
    TINT=["#DDE9F6","#E4E1F3","#F7E6D3","#DDF0EA","#F6E0DE","#E6E8EC"]
    for i,(k,nm,p) in enumerate(L):
        on=k==sel;x=(i%3)*215;y=(i//3)*232
        if poses:
            pic=f'<div class="abs" style="left:8px;top:8px;width:184px;height:158px;border-radius:18px;overflow:hidden;background:{TINT[i]}">{img(f"pose_{k}_a.png","left:0px;top:-6px;width:184px;height:184px" if k!="sky" else "left:-14px;top:-26px;width:212px;height:212px")}</div>'
        else:
            hh=168 if on else 138;w,hh=fit(k,hh,180 if on else 158);pic=img(f"{k}.png",f"left:{100-w/2:.0f}px;top:{(150-hh)/2+10-(12 if on else 0):.0f}px;width:{w:.0f}px;height:{hh:.0f}px;filter:drop-shadow(0 10px 12px rgba(25,43,70,.20))")
        tag=price(p,"A",16,14) if p else '<span class="md g" style="font-size:14px">Yours</span>'
        chk=f'<div class="abs row" style="right:12px;top:12px;width:26px;height:26px;border-radius:13px;background:#17181C;justify-content:center">{ic("check","A",16,"#F7F7F5")}</div>' if k=="tunic" else ""
        g+=f'<div class="tile {"on" if on else ""} abs" style="position:absolute;left:{x}px;top:{y}px;width:200px;height:216px">{pic}{chk}<div class="abs row" style="left:14px;right:14px;bottom:14px;justify-content:space-between"><span class="sb" style="font-size:14px">{nm}</span>{tag}</div></div>'
    if poses: kinds="".join(f'<div class="row sb" style="height:48px;padding:0 16px 0 12px;gap:8px;border-radius:24px;font-size:15px;{"background:#fff;box-shadow:0 6px 16px rgba(25,43,70,.12)" if i==0 else "color:#3E4149"}">{ic(k,"A",24)}<span>{t}</span></div>' for i,(k,t) in enumerate(EXPR))
    else: kinds=f'<div class="row sb" style="height:48px;padding:0 16px 0 12px;gap:8px;border-radius:24px;font-size:15px;background:#fff;box-shadow:0 6px 16px rgba(25,43,70,.12)">{ic("top","A",24)}<span>Top</span></div>'+"".join(f'<div class="row" style="width:52px;height:48px;justify-content:center">{ic(k,"A",26,"#3E4149")}</div>' for k in KINDS[1:])
    nm,st,pr=("Nice guy","Just trying",900) if poses else ("Track jacket","Just trying",600)
    sw="" if poses else '<div class="row" style="gap:10px"><div style="width:30px;height:30px;border-radius:15px;background:#EE7C24;box-shadow:0 0 0 3px #F7F7F5,0 0 0 5px #17181C"></div><div style="width:30px;height:30px;border-radius:15px;background:#C8323A"></div></div>'
    o+=f'''<div class="abs glass" style="left:868px;top:36px;width:696px;height:828px;border-radius:40px">
<div class="abs row" style="left:32px;top:28px;right:32px;justify-content:space-between">{segA("Expression" if poses else "Outfit")}<div class="row md" style="gap:7px;font-size:16px">{coin("A",22)}<span>2,400</span></div></div>
<div class="abs row" style="left:28px;top:98px;gap:3px">{kinds}</div>
<div class="abs" style="left:33px;top:166px;width:630px;height:448px">{g}</div>
<div class="abs row" style="left:36px;right:32px;top:650px;justify-content:space-between;align-items:flex-start"><div class="col" style="gap:9px"><span class="h" style="font-size:42px">{nm}</span><span class="g" style="font-size:17px">{st}</span></div>{sw}</div>
<div class="abs row sb" style="left:32px;right:32px;bottom:30px;height:62px;border-radius:31px;background:#E84B3C;color:#fff;justify-content:center;gap:12px;font-size:18px"><span>Get it at the market</span><div class="row" style="gap:6px;opacity:.95">{coin("A",20,"#fff","#E84B3C")}<span>{n_(pr)}</span></div></div></div>'''
    return f'<div class="screen A" id="A{2 if poses else 1}">{o}</div>'
# ------------------------------------------------------------------ B
BRUSH='<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 120 14" preserveAspectRatio="none" style="display:block"><path d="M2 8.200C18 4.600 42 2.600 66 2.500c20-.100 38 .900 52 2.300-6 1.500-9 2-12 2.700 3 .200 5 .600 7 1.300-18 .700-34 1.200-52 2.200C40 12 20 12.600 5 11.900 7 10.900 8 10.400 9.500 9.800 6.500 9.500 4 9 2 8.200Z" fill="#E84B3C"/></svg>'
PORTE='<svg xmlns="http://www.w3.org/2000/svg" width="{s}" height="{s}" viewBox="0 0 40 40" style="display:block"><rect width="40" height="40" rx="9" fill="#E84B3C"/><path d="M7 14.500C13 10.300 18 14.800 22 12.800s7.500-2.400 11 .300" stroke="#F7F7F5" stroke-width="3.400" stroke-linecap="round" fill="none"/><path d="M14.200 14.800 11.600 31" stroke="#F7F7F5" stroke-width="3.400" stroke-linecap="round"/><path d="M25.800 14.800 28.400 31" stroke="#F7F7F5" stroke-width="3.400" stroke-linecap="round"/><path d="M20 14v4.200" stroke="#F7F7F5" stroke-width="1.800"/><rect x="17.200" y="18" width="5.600" height="6.800" rx="2.400" fill="#F7F7F5"/></svg>'
def Bs(poses=False):
    o=img("plate_B.jpg","left:0;top:0;width:800px;height:900px;background-size:cover;background-position:25% center")
    o+='<div class="abs" style="left:640px;top:0;width:960px;height:900px;background:#F7F7F5"></div>'
    o+=img("hero_focus.png" if not poses else "hero_calm.png","left:-6px;top:78px;width:690px;height:930px;background-position:center top")
    o+=f'<div class="abs row" style="left:36px;top:36px;width:56px;height:56px;border-radius:14px;background:#F7F7F5;justify-content:center">{ic("chevron","B",26)}</div>'
    nav="".join(f'<span class="{"sb" if t==("Expression" if poses else "Outfit") else ""}" style="font-size:17px;{"" if t==("Expression" if poses else "Outfit") else "color:#686B73"}">{t}</span>' for t in ("Outfit","Expression","Identity"))
    o+=f'<div class="abs row" style="left:760px;top:52px;gap:34px">{nav}</div><div class="abs row md" style="right:56px;top:50px;gap:8px;font-size:17px">{coin("B",22)}<span>2,400</span></div>'
    L=POSES if poses else TOPS;sel="nice" if poses else "jacket"
    nm,pr=("Nice guy",900) if poses else ("Track jacket",600)
    if poses: o+=img("pose_nice_b.png","left:800px;top:172px;width:560px;height:496px;background-size:560px 560px;background-position:center top")
    else:
        o+='<div class="abs" style="left:880px;top:616px;width:400px;height:34px;border-radius:50%;background:rgba(23,24,28,.16);filter:blur(12px)"></div>'
        w,hh=fit("jacket",410);o+=img("jacket.png",f"left:{1090-w/2:.0f}px;top:222px;width:{w:.0f}px;height:{hh:.0f}px")
    o+=f'<div class="abs col" style="left:760px;top:120px;gap:12px"><span class="h" style="font-size:76px;letter-spacing:-.045em">{nm}</span></div>'
    if not poses: o+='<div class="abs col" style="left:764px;top:232px;gap:14px"><div style="width:26px;height:26px;border-radius:7px;background:#EE7C24;box-shadow:0 0 0 3px #F7F7F5,0 0 0 5px #17181C"></div><div style="width:26px;height:26px;border-radius:7px;background:#C8323A"></div></div>'
    ks=[(k,"") for k in KINDS] if not poses else [(k,t) for k,t in EXPR]
    step=50 if not poses else 76
    for i,(k,t) in enumerate(ks):
        y=130+i*step;on=i==0
        o+=f'<div class="abs row" style="right:56px;top:{y}px;height:44px;gap:14px;justify-content:flex-end">'+(f'<span class="sb" style="font-size:15px">{"Top" if not poses else t}</span>' if on else (f'<span style="font-size:15px;color:#686B73">{t}</span>' if t else ""))+ic(k,"B",30 if on else 27,"#17181C" if on else "#8A8D95")+'</div>'
    for i,(k,n,p) in enumerate(L):
        x=752+i*98;on=k==sel
        if poses: o+=f'<div class="abs" style="left:{x}px;top:700px;width:88px;height:88px;border-radius:12px;overflow:hidden;background:#ECECEA">{img(f"pose_{k}_b.png","left:-4px;top:0;width:96px;height:96px" if k!="sky" else "left:-14px;top:-16px;width:116px;height:116px")}</div>'
        else:
            w,hh=fit(k,84,86);o+=img(f"{k}.png",f"left:{x+44-w/2:.0f}px;top:{744-hh/2:.0f}px;width:{w:.0f}px;height:{hh:.0f}px")
        if on: o+=f'<div class="abs" style="left:{x-2}px;top:796px">{BRUSH.format(w=92,h=13)}</div>'
        o+=f'<div class="abs md" style="left:{x-5}px;top:816px;width:98px;text-align:center;font-size:14px;color:{"#17181C" if on else "#686B73"}">{n_(p) if p else ("Worn" if k=="tunic" else "Yours")}</div>'
    o+=f'<div class="abs row sb" style="right:56px;top:736px;height:64px;padding:0 26px;gap:12px;border-radius:14px;background:#17181C;color:#F7F7F5;font-size:17px"><span>To the market</span></div>'
    o+=f'<div class="abs row md" style="right:56px;top:686px;width:172px;justify-content:center;gap:7px;font-size:19px">{coin("B",22)}<span>{n_(pr)}</span></div>'
    o+=f'<div class="abs" style="left:36px;bottom:36px">{PORTE.format(s=52)}</div>'
    return f'<div class="screen B" id="B{2 if poses else 1}">{o}</div>'
# ------------------------------------------------------------------ C
CB=["#BFD6FF","#C9C6FF","#FFD9A8","#BDEBF2","#FFE7B3","#EBC8F2"]
def Cs(poses=False):
    P="#2B2140";o=img("plate_C.jpg","inset:0;background-size:cover")
    o+=img(("hero_joy.png" if not poses else "hero_joy.png"),"left:420px;top:44px;width:700px;height:840px;background-position:center top")
    o+=f'<div class="abs row" style="left:36px;top:36px;width:64px;height:64px;border-radius:22px;background:#fff;box-shadow:0 5px 0 #D9CFE8;justify-content:center">{ic("chevron","C",30,P)}</div>'
    fam="";FI={"Outfit":"outfit","Expression":"expression","Identity":"identity"};sel_=("Expression" if poses else "Outfit")
    for t in FI: on=t==sel_;fam+=f'<div class="row h" style="height:56px;padding:0 {22 if on else 12}px 0 12px;gap:9px;border-radius:22px;font-size:19px;letter-spacing:-.01em;{"background:#fff;box-shadow:0 5px 0 #D9CFE8" if on else ""}">{ic(FI[t],"C",36,P)}{f"<span>{t}</span>" if on else ""}</div>'
    o+=f'<div class="abs row" style="left:118px;top:36px;height:64px;gap:4px">{fam}</div>'
    o+=f'<div class="abs row h" style="right:36px;top:36px;height:60px;padding:0 22px 0 14px;gap:9px;border-radius:24px;background:#fff;box-shadow:0 5px 0 #D9CFE8;font-size:22px;letter-spacing:-.01em">{ic("ryo","C",32,P)}<span>2,400</span></div>'
    ks=KINDS if not poses else [k for k,_ in EXPR]
    for i,k in enumerate(ks):
        c,r=i%2,i//2;on=i==0;x=36+c*88;y=128+r*88
        o+=f'<div class="abs row" style="left:{x}px;top:{y}px;width:76px;height:76px;border-radius:26px;justify-content:center;background:{"#fff" if on else "rgba(255,255,255,.62)"};{"box-shadow:0 0 0 4px #E84B3C" if on else ""}">{ic(k,"C",44,P)}</div>'
    nm,pr=("Nice guy",900) if poses else ("Track jacket",600)
    say="Easy win!" if poses else "Orange suits me!"
    o+=f'<div class="abs" style="left:948px;top:104px"><div class="row h" style="height:62px;padding:0 26px;border-radius:30px;background:#fff;border:3px solid {P};font-size:22px;letter-spacing:-.015em">{say}</div><svg xmlns="http://www.w3.org/2000/svg" width="40" height="34" viewBox="0 0 40 34" style="position:absolute;left:22px;top:57px"><path d="M4 2.500C5 14 2 24-1 31 12 27 23 16 27 2.500" fill="#fff" stroke="{P}" stroke-width="3" stroke-linejoin="round"/></svg></div>'
    sw="" if poses else f'<div class="row" style="gap:12px"><div style="width:40px;height:40px;border-radius:15px;background:#EE7C24;border:4px solid #fff;box-shadow:0 0 0 3px {P}"></div><div style="width:40px;height:40px;border-radius:15px;background:#C8323A;border:4px solid #fff"></div></div>'
    o+=f'''<div class="abs" style="left:1196px;top:256px;width:368px;height:{286 if not poses else 236}px;border-radius:36px;background:#fff;box-shadow:0 6px 0 #D9CFE8,0 22px 44px rgba(43,33,64,.20)">
<div class="abs col" style="left:28px;top:28px;gap:9px"><span class="h" style="font-size:40px">{nm}</span><span class="md" style="font-size:17px;color:#6A5F80">Just trying it on</span></div><div class="abs" style="left:28px;top:122px">{sw}</div>
<div class="abs row h" style="left:24px;right:24px;bottom:30px;height:68px;border-radius:24px;background:#E84B3C;box-shadow:0 6px 0 #B5311F;color:#fff;justify-content:center;gap:10px;font-size:21px;letter-spacing:-.015em"><span>To the market</span>{ic("ryo","C",30,P)}<span>{pr}</span></div></div>'''
    L=POSES if poses else TOPS;sel="nice" if poses else "jacket"
    for i,(k,n,p) in enumerate(L):
        on=k==sel;w0=228;x=52+i*254;y=640 if not on else 612;h0=226 if not on else 254
        o+=f'<div class="card" style="left:{x}px;top:{y}px;width:{w0}px;height:{h0+60}px;background:{CB[i]};box-shadow:0 14px 28px rgba(43,33,64,.18){",0 0 0 6px #fff" if on else ""}"></div>'
        if poses:
            s=226 if on else 200;s=s*1.12 if k=="sky" else s
            o+=f'<div class="abs" style="left:{x}px;top:{y-40}px;width:{w0}px;height:{h0-20}px;overflow:hidden">{img(f"pose_{k}_c.png",f"left:{w0/2-s/2:.0f}px;top:{h0-20-s+4:.0f}px;width:{s:.0f}px;height:{s:.0f}px")}</div>'
        else:
            w,hh=fit(k,206 if on else 170,226 if on else 190);o+=img(f"{k}.png",f"left:{x+w0/2-w/2:.0f}px;top:{y+h0/2-hh/2-34:.0f}px;width:{w:.0f}px;height:{hh:.0f}px;filter:drop-shadow(0 10px 8px rgba(43,33,64,.22))")
        lab=f'{ic("ryo","C",22,P)}<span>{n_(p)}</span>' if p else (f'{ic("check","C",18,P)}<span>Worn</span>' if k=="tunic" else "<span>Yours</span>")
        o+=f'<div class="abs row h" style="left:{x+14}px;top:{836}px;width:{w0-28}px;height:42px;justify-content:center;gap:6px;border-radius:21px;background:#fff;font-size:17px;letter-spacing:-.01em">{lab}</div>'
    return f'<div class="screen C" id="C{2 if poses else 1}">{o}</div>'
# ------------------------------------------------------------------ D: A's glass and light, B's type, ink and brush, C's voice
def Dm(poses=False):
    o=img("plate_A.jpg","inset:0;background-size:cover")
    o+='<div class="abs" style="left:150px;top:812px;width:620px;height:120px;border-radius:50%;background:rgba(25,43,70,.22);filter:blur(28px)"></div>'
    o+=img("hero_joy.png" if poses else "hero_calm.png",("left:60px" if poses else "left:86px")+f";top:64px;width:{740 if poses else 690}px;height:900px;background-position:center top")
    o+=f'<div class="abs row glass" style="left:36px;top:36px;width:56px;height:56px;border-radius:28px;justify-content:center">{ic("chevron","B",26)}</div>'
    say="Easy win!" if poses else "Orange suits me!"
    o+=f'<div class="abs" style="left:{604 if poses else 566}px;top:{118 if poses else 104}px"><div class="row sb" style="height:52px;padding:0 22px;border-radius:26px;background:#fff;font-size:18px;box-shadow:0 12px 28px rgba(25,43,70,.14)">{say}</div><svg xmlns="http://www.w3.org/2000/svg" width="30" height="24" viewBox="0 0 30 24" style="position:absolute;left:16px;top:49px"><path d="M4 0C4.500 9 2 17 0 22 9 19 17 11 20 0Z" fill="#fff"/></svg></div>'
    sel="nice" if poses else "jacket";L=POSES if poses else TOPS;nm,pr=("Nice guy",900) if poses else ("Track jacket",600)
    nav="".join(f'<span class="{"sb" if t==("Expression" if poses else "Outfit") else ""}" style="font-size:17px;{"" if t==("Expression" if poses else "Outfit") else "color:#5C5F67"}">{t}</span>' for t in ("Outfit","Expression","Identity"))
    if poses: kinds="".join(f'<div class="row {"sb" if i==0 else ""}" style="height:48px;gap:9px;font-size:15px;{"" if i==0 else "color:#5C5F67"}">{ic(k,"B",26,"#17181C" if i==0 else "#5C5F67")}<span>{t}</span></div>' for i,(k,t) in enumerate(EXPR))
    else: kinds=f'<div class="row sb" style="height:48px;gap:9px;font-size:15px;margin-right:6px">{ic("top","B",28)}<span>Top</span></div>'+"".join(f'<div class="row" style="width:44px;height:48px;justify-content:center">{ic(k,"B",26,"#6E717A")}</div>' for k in KINDS[1:])
    TINT=["#DDE9F6","#E4E1F3","#F7E6D3","#DDF0EA","#F6E0DE","#E6E8EC"];g=""
    for i,(k,n,p) in enumerate(L):
        on=k==sel;x=(i%3)*215;y=(i//3)*222
        if poses: pic=f'<div class="abs" style="left:0;top:0;width:200px;height:164px;border-radius:22px;overflow:hidden;background:{TINT[i]}">{img(f"pose_{k}_a.png","left:4px;top:-4px;width:192px;height:192px" if k!="sky" else "left:-12px;top:-26px;width:224px;height:224px")}</div>'
        else:
            hh=166 if on else 138;w,hh=fit(k,hh,190 if on else 162);pic=f'<div class="abs" style="left:0;top:0;width:200px;height:164px;border-radius:22px;background:{"#fff" if on else "rgba(255,255,255,.55)"};{"box-shadow:0 14px 30px rgba(25,43,70,.16)" if on else ""}"></div>'+img(f"{k}.png",f"left:{100-w/2:.0f}px;top:{82-hh/2-(10 if on else 0):.0f}px;width:{w:.0f}px;height:{hh:.0f}px;filter:drop-shadow(0 10px 12px rgba(25,43,70,.20))")
        tag=price(p,"B",16,14,"#17181C","#F7F7F5") if p else f'<span class="md g" style="font-size:14px">{"Worn" if k=="tunic" else "Yours"}</span>'
        g+=f'<div class="abs" style="left:{x}px;top:{y}px;width:200px;height:206px">{pic}<div class="abs row" style="left:6px;right:6px;top:176px;justify-content:space-between"><span class="{"sb" if on else "md"}" style="font-size:14px">{n}</span>{tag}</div>'+(f'<div class="abs" style="left:3px;top:197px">{BRUSH.format(w=96,h=11)}</div>' if on else "")+'</div>'
    sw="" if poses else '<div class="row" style="gap:12px"><div style="width:30px;height:30px;border-radius:15px;background:#EE7C24;box-shadow:0 0 0 3px #F7F7F5,0 0 0 5px #17181C"></div><div style="width:30px;height:30px;border-radius:15px;background:#C8323A"></div></div>'
    o+=f'''<div class="abs glass" style="left:868px;top:36px;width:696px;height:828px;border-radius:40px">
<div class="abs row" style="left:33px;top:36px;right:33px;justify-content:space-between"><div class="row" style="gap:30px">{nav}</div><div class="row md" style="gap:8px;font-size:17px">{coin("B",22)}<span>2,400</span></div></div>
<div class="abs row" style="left:33px;right:33px;top:84px;justify-content:{"flex-start;gap:30px" if poses else "space-between"}">{kinds}</div>
<div class="abs" style="left:33px;top:152px;width:630px;height:430px">{g}</div>
<div class="abs col" style="left:33px;top:640px;gap:10px"><span class="h" style="font-size:60px;letter-spacing:-.045em">{nm}</span><span class="g" style="font-size:17px">Just trying</span></div><div class="abs" style="right:35px;top:662px">{sw}</div>
<div class="abs row sb" style="right:33px;bottom:32px;height:62px;padding:0 28px;border-radius:31px;background:#17181C;color:#F7F7F5;justify-content:center;gap:12px;font-size:17px"><span>To the market</span><div class="row" style="gap:6px">{coin("B",20,"#F7F7F5","#17181C")}<span>{n_(pr)}</span></div></div></div>'''
    o+=f'<div class="abs" style="left:36px;bottom:36px">{PORTE.format(s=52)}</div>'
    return f'<div class="screen A" id="D{2 if poses else 1}">{o}</div>'
# ------------------------------------------------------------------ phone (844 x 390 points, safe margins 47)
def phA():
    o=img("plate_A.jpg","inset:0;background-size:cover")+img("hero_calm.png","left:62px;top:20px;width:290px;height:386px;background-position:center top")
    o+=f'<div class="abs row glass" style="left:47px;top:14px;width:44px;height:44px;border-radius:22px;justify-content:center">{ic("chevron","A",20)}</div>'
    k="".join(f'<div class="row" style="width:44px;height:44px;border-radius:22px;justify-content:center;{"background:#fff" if i==0 else ""}">{ic(q,"A",22)}</div>' for i,q in enumerate(KINDS[:8]))
    g=""
    for i,(q,n,p) in enumerate(TOPS):
        on=q=="jacket";w,h=fit(q,92 if on else 78,96);x=(i%3)*126;y=(i//3)*110
        g+=f'<div class="tile {"on" if on else ""} abs" style="position:absolute;left:{x}px;top:{y}px;width:118px;height:102px;border-radius:18px">{img(f"{q}.png",f"left:{59-w/2:.0f}px;top:{42-h/2:.0f}px;width:{w:.0f}px;height:{h:.0f}px")}<div class="abs md" style="left:0;right:0;bottom:5px;text-align:center;font-size:12px">{p if p else ("Worn" if q=="tunic" else "Yours")}</div></div>'
    o+=f'''<div class="abs glass" style="left:389px;top:12px;width:408px;height:366px;border-radius:28px"><div class="abs row" style="left:14px;top:10px;gap:4px">{k}</div><div class="abs" style="left:20px;top:64px">{g}</div>
<div class="abs col" style="left:22px;bottom:16px;gap:2px"><span class="h" style="font-size:22px">Track jacket</span><span class="g" style="font-size:12px">Just trying</span></div><div class="abs row sb" style="right:14px;bottom:12px;height:48px;padding:0 18px;gap:8px;border-radius:24px;background:#E84B3C;color:#fff;font-size:14px"><span>To the market</span>{coin("A",16,"#fff","#E84B3C")}<span>600</span></div></div>'''
    return f'<div class="screen ph A" id="A3">{o}</div>'
def phB():
    o=img("plate_B.jpg","left:0;top:0;width:400px;height:390px;background-size:cover;background-position:25% center")+'<div class="abs" style="left:322px;top:0;width:522px;height:390px;background:#F7F7F5"></div>'+img("hero_focus.png","left:30px;top:26px;width:306px;height:410px;background-position:center top")
    o+=f'<div class="abs row" style="left:47px;top:14px;width:44px;height:44px;border-radius:11px;background:#F7F7F5;justify-content:center">{ic("chevron","B",20)}</div>'
    w,h=fit("jacket",196);o+=img("jacket.png",f"left:{530-w/2:.0f}px;top:66px;width:{w:.0f}px;height:{h:.0f}px")+'<div class="abs h" style="left:366px;top:18px;font-size:38px;letter-spacing:-.045em">Track jacket</div>'
    for i,q in enumerate(KINDS[:5]): o+=f'<div class="abs row" style="right:47px;top:{12+i*45}px;width:44px;height:44px;justify-content:center">{ic(q,"B",24 if i==0 else 21,"#17181C" if i==0 else "#8A8D95")}</div>'
    for i,(q,n,p) in enumerate(TOPS):
        x=360+i*50;w,h=fit(q,44,46);o+=img(f"{q}.png",f"left:{x+22-w/2:.0f}px;top:{318-h/2:.0f}px;width:{w:.0f}px;height:{h:.0f}px")
        if q=="jacket": o+=f'<div class="abs" style="left:{x-1}px;top:347px">{BRUSH.format(w=46,h=8)}</div>'
    o+=f'<div class="abs row sb" style="right:47px;top:306px;height:50px;padding:0 14px;gap:7px;border-radius:11px;background:#17181C;color:#F7F7F5;font-size:14px"><span>Market</span>{coin("B",16,"#F7F7F5","#17181C")}<span>600</span></div>'
    return f'<div class="screen ph B" id="B3">{o}</div>'
def phC():
    P="#2B2140";o=img("plate_C.jpg","inset:0;background-size:cover")+img("hero_joy.png","left:196px;top:12px;width:320px;height:384px;background-position:center top")
    o+=f'<div class="abs row" style="left:47px;top:14px;width:46px;height:46px;border-radius:16px;background:#fff;box-shadow:0 4px 0 #D9CFE8;justify-content:center">{ic("chevron","C",22,P)}</div>'
    for i,q in enumerate(KINDS[:6]): o+=f'<div class="abs row" style="left:{47+(i%3)*54}px;top:{74+(i//3)*54}px;width:48px;height:48px;border-radius:17px;justify-content:center;background:{"#fff" if i==0 else "rgba(255,255,255,.62)"};{"box-shadow:0 0 0 3px #E84B3C" if i==0 else ""}">{ic(q,"C",28,P)}</div>'
    o+=f'<div class="abs" style="left:556px;top:52px;width:241px;height:140px;border-radius:26px;background:#fff;box-shadow:0 5px 0 #D9CFE8"><div class="abs h" style="left:20px;top:18px;font-size:27px">Track jacket</div><div class="abs row h" style="left:14px;right:14px;bottom:16px;height:52px;border-radius:18px;background:#E84B3C;box-shadow:0 5px 0 #B5311F;color:#fff;justify-content:center;gap:7px;font-size:16px;letter-spacing:-.01em"><span>To the market</span>{ic("ryo","C",22,P)}<span>600</span></div></div>'
    for i,(q,n,p) in enumerate(TOPS):
        on=q=="jacket";x=47+i*127;y=254 if not on else 240;w,h=fit(q,98 if on else 82,106)
        o+=f'<div class="card" style="left:{x}px;top:{y}px;width:115px;height:170px;border-radius:22px;background:{CB[i]};{"box-shadow:0 0 0 4px #fff" if on else ""}"></div>'+img(f"{q}.png",f"left:{x+57-w/2:.0f}px;top:{y+52-h/2-8:.0f}px;width:{w:.0f}px;height:{h:.0f}px")
        o+=f'<div class="abs row h" style="left:{x+12}px;top:349px;width:91px;height:28px;justify-content:center;gap:4px;border-radius:14px;background:#fff;font-size:13px;letter-spacing:0">{(ic("ryo","C",16,P)+f"<span>{p}</span>") if p else ("Worn" if q=="tunic" else "Yours")}</div>'
    return f'<div class="screen ph C" id="C3">{o}</div>'
def Z():
    PAL=[("Porcelaine","#F7F7F5","Surfaces"),("Encre","#17181C","Texte, action"),("Graphite","#686B73","Texte second"),("Perle","#E9E9ED","Séparations"),("Cinabre","#E84B3C","Signature"),("Nuit","#192B46","Ombres, identité")]
    o="".join(f'<div class="abs col" style="left:{56+i*124}px;top:64px;width:112px;gap:6px"><div style="width:112px;height:112px;border-radius:24px;background:{h};border:1px solid rgba(23,24,28,.10)"></div><span class="sb" style="font-size:14px;margin-top:4px">{n}</span><span style="font-size:13px;color:#5C5F67">{h}</span><span style="font-size:13px;color:#5C5F67">{u}</span></div>' for i,(n,h,u) in enumerate(PAL))
    o+='<div class="abs h" style="left:868px;top:58px;font-size:84px;letter-spacing:-.045em">Track jacket</div>'
    o+='<div class="abs" style="left:872px;top:158px;font-size:15px;color:#5C5F67">Manrope ExtraBold pour les titres. Absente de Roblox : on la dessine.</div>'
    o+='<div class="abs row" style="left:872px;top:204px;gap:34px"><span class="sb" style="font-size:20px">Outfit</span><span style="font-size:20px">Just trying</span><span class="md" style="font-size:20px">2,400</span></div><div class="abs" style="left:872px;top:240px;font-size:15px;color:#5C5F67">Inter SemiBold, Regular et Medium. Déjà dans Roblox.</div>'
    N=["top","bottom","arms","feet","headband","mask","cape","back","hair","dye","victory","emote","aura","chakra","expression","identity","ryo"]
    for r,(st,bg,c,t) in enumerate((("A","#EDF1F5","#17181C","A, au trait"),("B","#EFEFEC","#17181C","B et le mélange, à l'encre"),("C","#FFEBD3","#2B2140","C, en couleur"))):
        y=330+r*180
        o+=f'<div class="abs" style="left:56px;top:{y}px;width:1488px;height:156px;border-radius:32px;background:{bg}"></div><span class="abs sb" style="left:84px;top:{y+20}px;font-size:15px">{t}</span>'
        o+="".join(f'<div class="abs" style="left:{84+i*85}px;top:{y+66}px">{ic(n,st,56,c,bg)}</div>' for i,n in enumerate(N))
    return f'<div class="screen Z" id="Z1">{o}</div>'
HTML=lambda body:f'<!DOCTYPE html><html><head><meta charset="utf-8"><style>{CSS}'+"".join(f".{c}{{background-image:url({im(n)})}}" for c,n in USED.items())+f'</style></head><body>{body}</body></html>'
if __name__=="__main__":
    S=[A(),A(True),Bs(),Bs(True),Cs(),Cs(True),Dm(),Dm(True),phA(),phB(),phC(),Z()]
    h=HTML("".join(S));h=re.sub(r"(?<=[\s,LlQqCcAaMmHhVv-]|\d)(\d*\.\d+?)0+(?=[\s,A-Za-z\"-])",r"\1",h) if False else h
    open("web/all.html","w").write(h);print(len(h)//1024,"KB")
    from playwright.sync_api import sync_playwright
    with sync_playwright() as p:
        b=p.chromium.launch(executable_path="/usr/bin/google-chrome",args=["--no-sandbox"]);pg=b.new_page(viewport={"width":1800,"height":1000});pg.goto("file:///tmp/dz/web/all.html");pg.wait_for_timeout(600)
        for q in (sys.argv[1].split(",") if len(sys.argv)>1 else ["A1","A2","B1","B2","C1","C2","D1","D2","A3","B3","C3","Z1"]): pg.locator("#"+q).screenshot(path=f"web/{q}.png")
        b.close()
