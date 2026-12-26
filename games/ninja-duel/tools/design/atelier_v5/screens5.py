# First mock-ups of family A (main menu, village HUD), desktop and phone: self-contained HTML for Figma. Backgrounds: Studio captures.
import sys;sys.argv=sys.argv[:1];sys.path.insert(0,"/tmp/dz/v5")
from ink_shapes import *
import base64
B=lambda p:"data:image/jpeg;base64,"+base64.b64encode(open("/tmp/dz/lib/m/"+p,"rb").read()).decode()
def lame(t,h,cut=False,col="#17181C"): s,w,_=title(t,h,cut=cut,col=col);return s,w
def svg(d,w,h,c,x="",vb=None): return f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="{vb or f"0 0 {w} {h}"}" preserveAspectRatio="none" fill="{c}" style="display:block;{x}"><path fill-rule="evenodd" d="{d}"/></svg>'
LINE=path(trait(120,10,1,.32),1);BTN=path(trait(300,56,2,.32),1)
def line(w,h=8): return svg(LINE,w,h,"#E84B3C",vb="0 0 120 10")
def button(t,w,h,fs): return f'<div style="position:relative;width:{w}px;height:{h}px">{svg(BTN,w,h,"#E84B3C","position:absolute;left:0;top:0",vb="0 0 300 56")}<div style="position:absolute;left:0;top:0;width:{w*.9:.0f}px;height:{h}px;display:flex;align-items:center;justify-content:center;color:#F7F7F5;font-weight:700;font-size:{fs}px">{t}</div></div>'
def I_(k,s,c="#17181C"): d=EXTRA.get(k) or path(icon(k),1,0,0,2);return svg(d,s,s,c,vb="0 0 24 24")
at=lambda x,y,c,r=False,b=False:f'<div style="position:absolute;{"right" if r else "left"}:{x}px;{"bottom" if b else "top"}:{y}px">{c}</div>'
tx=lambda s,z,w=600,c="#17181C",x="":f'<div style="font-size:{z}px;font-weight:{w};color:{c};line-height:1.35;white-space:nowrap;{x}">{s}</div>'
def pan(w,h,c): return svg(f"M0 0L{w} 0L{w} {h-6}C{w*.8:.0f} {h} {w*.62:.0f} {h-10} {w*.42:.0f} {h-4}C{w*.26:.0f} {h} {w*.12:.0f} {h-8} 0 {h-3}Z",w,h,c)
def menu(ph):
    W,H=(844,390) if ph else (1600,900);k=.46 if ph else 1
    x0=486 if ph else 980;o=f'<img src="{B("menu_t.jpg" if ph else "menu.jpg")}" style="position:absolute;left:0;top:0;width:{W}px;height:{H}px">'
    o+=f'<div style="position:absolute;right:0;top:0;width:{W*.56:.0f}px;height:{H}px;background:linear-gradient(90deg,rgba(247,247,245,0),rgba(247,247,245,.90) 34%,rgba(247,247,245,.96))"></div>'
    y=34 if ph else 120
    for i,n in enumerate(("DUELS","TECHNIQUES","DRESSING ROOM","MAP","SHOP")):
        c=(40 if ph else 92) if i==0 else (23 if ph else 50);s,w=lame(n,c,i==0);o+=at(x0,y,s)
        if i==0:
            o+=at(x0+4,y+c*1.30,line(w*.96,6 if ph else 11));o+=at(x0+4,y+c*1.30+(11 if ph else 24),tx("Challenge a master or a player",13 if ph else 20,500,"#3A332D"));y+=c*1.30+(40 if ph else 78)
        else: y+=(35 if ph else 82)
    if ph: o+=at(56,18,mark(38))
    else: o+=at(56,48,mark(64))
    o+=at(x0+4,H-(104 if ph else 206),tx("Next: choose your inspiration",14 if ph else 22,700))
    o+=at(x0-2,H-(78 if ph else 162),button("Show me the way",190 if ph else 320,46 if ph else 74,15 if ph else 21))
    o+=at(106 if ph else 200,(16 if ph else 48),tx("Settings",14 if ph else 21,600),True)
    o+=at(24 if ph else 56,16 if ph else 48,f'<div style="display:flex;gap:{6 if ph else 9}px;align-items:center">{I_("ryo",16 if ph else 24)}{tx("1,240",14 if ph else 21,700)}</div>',True)
    return f'<div class="screen" style="position:relative;width:{W}px;height:{H}px;overflow:hidden;font-family:Inter,sans-serif">{o}</div>'
def hud(ph):
    W,H=(844,390) if ph else (1600,900);o=f'<img src="{B("hud_t.jpg" if ph else "hud.jpg")}" style="position:absolute;left:0;top:0;width:{W}px;height:{H}px">'
    # the lookout's strip of linen, hung from the top: where he is, what he has to do
    w,h=(196,74) if ph else (300,128);x=300 if ph else 640
    X=(W-w)/2;o+=at(X,0,f'<div style="position:relative;width:{w}px;height:{h}px"><div style="position:absolute;left:0;top:0">{pan(w,h,"#EEE4CE")}</div><div style="position:absolute;left:0;top:{12 if ph else 24}px;width:{w}px;text-align:center">{tx("Find the Hard Worker",14 if ph else 21,700)}{tx("Training ground, 42 m",12 if ph else 16,500,"#3A332D")}</div></div>')
    # the way: one red stroke over the place
    o+=at(W*.545,H*.36,f'<div style="transform:rotate(-7deg)">{line(54 if ph else 92,7 if ph else 12)}</div>')
    # the map: linen too, hung on the right
    m,mh=(96,104) if ph else (190,206);roads=f'<svg xmlns="http://www.w3.org/2000/svg" width="{m}" height="{mh}" viewBox="0 0 190 240" style="display:block"><g fill="none" stroke="#3A332D" stroke-linecap="round" opacity=".55"><path d="M95 190C92 150 98 110 95 70C93 48 96 30 95 14" stroke-width="13"/><path d="M95 112C70 108 44 116 14 110M95 84C124 80 150 88 178 80" stroke-width="8"/></g><path d="M118 34L136 28 140 44 122 50Z" fill="#E84B3C"/><path d="M95 120l9 20-9-5-9 5z" fill="#17181C"/></svg>'
    o+=at(20 if ph else 44,0,f'<div style="position:relative;width:{m}px;height:{mh}px"><div style="position:absolute;left:0;top:0">{pan(m,mh,"#EEE4CE")}</div><div style="position:absolute;left:0;top:0">{roads}</div></div>',True)
    o+=at(20 if ph else 44,(74 if ph else 164),tx("Main street",11 if ph else 16,600,"#17181C",f"text-align:center;width:{m}px"),True)
    # (his ryō and his level are shown when they change, and in the menu: nothing at rest)
    # the menu: a width of the curtain
    a,b=(56,62) if ph else (86,120);xr=126 if ph else 262
    o+=at(xr,0,f'<div style="position:relative;width:{a}px;height:{b}px"><div style="position:absolute;left:0;top:0">{pan(a,b,"#2E427E")}</div><div style="position:absolute;left:{(a-(24 if ph else 30))/2}px;top:{20 if ph else 40}px">{I_("top",24 if ph else 30,"#E6EAF6")}</div>'+("" if ph else f'<div style="position:absolute;left:0;top:76px;width:{a}px;text-align:center">{tx("Menu",13,600,"#E6EAF6")}</div>')+'</div>',True)
    # someone to talk to
    o+=at(W*.655,H*.355,f'<div style="position:relative;width:{84 if ph else 128}px;height:{40 if ph else 60}px">{svg("M4 4C90 0 180 6 256 2L259 56C200 60 120 56 58 60L26 82 32 60C20 60 10 61 1 60Z",84 if ph else 128,40 if ph else 60,"#F7F7F5",vb="0 0 260 84")}<div style="position:absolute;left:0;top:{3 if ph else 6}px;width:{84 if ph else 128}px;text-align:center">{tx("Talk",14 if ph else 20,600)}</div></div>')
    if ph:
        for (x,y,s,n) in ((26,26,66,"Jump"),(104,20,54,"Run")): o+=at(x,y,f'<div style="width:{s}px;height:{s}px;border-radius:50%;background:rgba(23,24,28,.42);display:flex;align-items:center;justify-content:center">{tx(n,13,600,"#F7F7F5")}</div>',True,True)
    return f'<div class="screen" style="position:relative;width:{W}px;height:{H}px;overflow:hidden;font-family:Inter,sans-serif">{o}</div>'
open("/tmp/dz/lib/a.html","w").write('<!DOCTYPE html><html><head><meta charset="utf-8"><style>*{box-sizing:border-box;margin:0}body{background:#ddd;padding:40px;display:flex;flex-wrap:wrap;gap:40px;width:3400px}</style></head><body>'+menu(0)+menu(1)+hud(0)+hud(1)+"</body></html>")
