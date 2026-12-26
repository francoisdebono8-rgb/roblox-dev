# The mock-ups' bricks: SVG with live layers (text stays text, Lame and icons are paths, pictures are pictures), so Figma opens it as editable layers
import sys,base64,cv2,numpy as np,math
sys.path.insert(0,"/tmp/dz/v5");sys.path.insert(0,"/tmp/dz/v6")
from lang import *
from icons6 import D6
from ico import IC
NIGHT,INK,IVORY,LINEN,RED,INDIGO,PALE,SOFT="#141A30","#17181C","#F3EAD8","#EEE4CE","#E84B3C","#2E427E","#C9D3F0","#3A332D"
def b64(im,ext=".png",q=88):
    if isinstance(im,str): im=cv2.imread(im,-1)
    if im.dtype!=np.uint8: im=(im*255).clip(0,255).astype(np.uint8)
    if ext==".png":   # a palette of 128 is enough for ink: a quarter of the weight
        from PIL import Image;import io
        im=np.dstack([im]*3) if im.ndim==2 else im;im=im if im.shape[2]==4 else np.dstack([im,np.full(im.shape[:2],255,np.uint8)]);q_=Image.fromarray(im[...,[2,1,0,3]],"RGBA").quantize(128,method=Image.Quantize.FASTOCTREE,dither=Image.Dither.NONE);f=io.BytesIO();q_.save(f,"PNG",optimize=True);return "data:image/png;base64,"+base64.b64encode(f.getvalue()).decode()
    return f"data:image/{'png' if ext=='.png' else 'jpeg'};base64,"+base64.b64encode(cv2.imencode(ext,im,[] if ext==".png" else [1,q])[1]).decode()
def hx(c): return tuple(int(c[i:i+2],16) for i in (1,3,5))
def tint(mask,c):
    m=cv2.imread(mask,0) if isinstance(mask,str) else mask;r,g,b=hx(c);return np.dstack([np.full_like(m,b),np.full_like(m,g),np.full_like(m,r),m])
class S:
    def __init__(s,w,h,name): s.w,s.h,s.o,s.d,s.name=w,h,[],[],name
    def raw(s,x): s.o.append(x)
    def g(s,id_,x=0,y=0,a="",op=1): s.o.append(f'<g id="{id_}" transform="translate({x:.1f} {y:.1f}) {a}" opacity="{op}">')
    def e(s): s.o.append("</g>")
    def img(s,im,x,y,w,h,id_="image",op=1,ext=".png",q=88,a=""): s.o.append(f'<image id="{id_}" href="{b64(im,ext,q)}" x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" opacity="{op}" preserveAspectRatio="none" {a}/>')
    def rect(s,x,y,w,h,c,op=1,r=0,id_="rect"): s.o.append(f'<rect id="{id_}" x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" rx="{r}" fill="{c}" opacity="{op}"/>')
    def path(s,d,c,x=0,y=0,k=1,op=1,id_="trace",kx=None,rot=0,extra=""): s.o.append(f'<path id="{id_}" fill-rule="evenodd" d="{d}" fill="{c}" opacity="{op}" transform="translate({x:.1f} {y:.1f}) rotate({rot}) scale({kx or k:.4f} {k:.4f})" {extra}/>')
    def ic(s,k,x,y,size,c=INK,op=1): s.path(D6.get(k) or IC[k],c,x,y,size/24,op,f"icone {k}")
    def t(s,x,y,words,size,w=600,c=INK,anchor="start",op=1,extra=""):
        if s.w<1000: size=max(size,getattr(s,"least",13))   # (V8) nothing read is under 13 px on a phone
        s.o.append(f'<text x="{x:.1f}" y="{y:.1f}" font-family="Inter" font-size="{size}" font-weight="{w}" fill="{c}" text-anchor="{anchor}" opacity="{op}" {extra}>{words}</text>')
    def lame(s,x,y,words,cap,c=INK,cut=False,op=1,anchor="start",out=None,ow=6,shift=1.15,gap=.5,slope=None,rot=0):
        """y: the top of the capitals; gives the width"""
        sh,w=word(words);k=cap/14;W=w*k
        if anchor=="middle": x-=W/2
        if anchor=="end": x-=W
        if cut: a,b=blade(sh,w,.57,slope if slope is not None else -3.4/max(w,16),gap,shift);sh=unary_union([a,b])
        d=path(sh,1);s.o.append(f'<path id="Lame {words}" fill-rule="evenodd" d="{d}" fill="{c}" opacity="{op}" transform="translate({x:.1f} {y:.1f}) rotate({rot}) scale({k:.4f})"'+(f' stroke="{out}" stroke-width="{ow/k:.2f}" stroke-linejoin="round" paint-order="stroke"' if out else "")+"/>");return W
    def trait(s,x,y,w,h,c=RED,seed=1,dry=.32,rot=0): s.path(path(trait(300,56*h/h,seed,dry),1),c,x,y,h/56,1,"trait",w/300,rot)
    def line(s,x,y,w,h=9,c=RED,rot=0): s.path(path(trait(120,10,1,.32),1),c,x,y,h/10,1,"trait",w/120,rot)
    def mark(s,x,y,size,c=INK,op=1,l=None): s.o.append(f'<g id="La Porte" transform="translate({x:.1f} {y:.1f}) scale({size/40:.4f})" opacity="{op}">{MARK.format(c=c,l=l or c)}</g>')
    def pan(s,x,y,w,h,c=LINEN,id_="pan de lin",rot=0):
        q=np.random.RandomState(int(w)*7+int(h));top=[(i*w/12,q.uniform(-1.2,1.2)) for i in range(13)];R=[(w+q.uniform(-2,1.5),j*h/5) for j in range(1,5)];B=[(w-i*w/16,h+q.uniform(-3.2,3.2)+3*math.sin(i*.9)) for i in range(17)];Lf=[(q.uniform(-1.5,2),h-j*h/5) for j in range(1,5)]
        s.path("M"+"L".join(f"{a:.1f} {b:.1f}" for a,b in top+R+B+Lf)+"Z",c,x,y,1,1,id_,None,rot)
    def key(s,x,y,k,size=26,c=INK,bg=IVORY): s.rect(x,y,size*(1 if len(k)<2 else .42*len(k)+.6),size,bg,1,4,"touche");s.t(x+size*(1 if len(k)<2 else .42*len(k)+.6)/2,y+size*.72,k,round(size*.6),700,c,"middle")
    def out(s,p):
        t=f'<svg xmlns="http://www.w3.org/2000/svg" width="{s.w}" height="{s.h}" viewBox="0 0 {s.w} {s.h}"><title>{s.name}</title><defs><clipPath id="ecran"><rect width="{s.w}" height="{s.h}"/></clipPath>{"".join(s.d)}</defs><g id="{s.name}" clip-path="url(#ecran)">{"".join(s.o)}</g></svg>';open(p,"w").write(t);return p
def shots(files,scale=1):
    from playwright.sync_api import sync_playwright
    with sync_playwright() as p:
        b=p.chromium.launch();g=b.new_page(device_scale_factor=scale)
        for f in files:
            t=open(f).read();w,h=[int(v) for v in __import__("re").search(r'width="(\d+)" height="(\d+)"',t).groups()];g.set_viewport_size(dict(width=w,height=h));g.set_content(f'<body style="margin:0">{t}</body>');g.wait_for_timeout(150);g.screenshot(path=f[:-4]+".png")
        b.close()
