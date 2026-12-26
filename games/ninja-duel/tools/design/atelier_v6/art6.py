# The drawings of V6 -> Client/InkArt1..n (nothing uploaded): masks (one ink, tinted where used), pictures (a palette of 64 with their alpha), the pictograms' sheet
import sys,base64,glob,math;sys.path.insert(0,"/tmp/dz/v5");sys.path.insert(0,"/tmp/dz/v6")
from backports import zstd
import cv2,numpy as np
from icons6 import S6
from huds6 import disc
from wash import noise,sm
import cairocffi as cairo
OUT="/home/claude/roblox-dev/games/ninja-duel/src/Client/"
def enc(b): return base64.b64encode(zstd.compress(bytes(b),19)).decode()
E={}
def mask(n,m,w,h,lv=16):
    m=cv2.resize(m,(w,h),interpolation=cv2.INTER_AREA).astype(int);q=((m*(lv-1)+127)//255).astype(np.uint8);b=q.reshape(-1)
    if len(b)%2: b=np.append(b,0)
    E[n]=("m",w,h,enc((b[0::2]|(b[1::2]<<4)).astype(np.uint8).tobytes()))
def pic(n,im,w,h,k=64,blur=0):
    im=cv2.resize(im,(w,h),interpolation=cv2.INTER_AREA) if im.shape[:2]!=(h,w) else im
    if im.shape[2]==3: im=np.dstack([im,np.full((h,w),255,np.uint8)])
    if blur: im[...,:3]=cv2.medianBlur(im[...,:3],blur)
    f=im.reshape(-1,4).astype(np.float32);f[f[:,3]<6]=0;sp=f[np.random.RandomState(0).choice(len(f),min(len(f),50000),False)]
    _,_,c=cv2.kmeans(sp,k,None,(3,40,.4),1,cv2.KMEANS_PP_CENTERS);d=np.concatenate([((f[i:i+60000,None]-c[None])**2).sum(2).argmin(1) for i in range(0,len(f),60000)]).astype(np.uint8);c=c.round().clip(0,255).astype(np.uint8);c[c[:,3]<14]=0
    E[n]=("p",w,h,enc(c[:,[2,1,0,3]].tobytes()+d.tobytes()))
R=lambda n:cv2.imread(f"ink/{n}.png",0)
mask("stroke",R("stroke"),720,132);mask("disc",cv2.imread("ink/disc.png",0),200,200);mask("ridges",R("ridges"),800,320)
for n in ("duels","techniques","dressing","map","shop","settings"): mask("sp_"+n,R("sp_"+n),420,420,8);pic(n,cv2.imread(f"own/{n}_b.png",-1),560,560,32)
# the ring of the painted map, the screentone, a scrap of linen
px=256;y,x=np.mgrid[0:px,0:px].astype(np.float32);u,v=(x-px/2)/(px/2),(y-px/2)/(px/2);rr=np.hypot(u,v);a=np.arctan2(v,u);q=np.random.RandomState(1);w=sum(q.uniform(.4,1)*np.sin(a*k+q.uniform(0,6.3))/k for k in (2,3,5,9,14));e=.90+.035*w+.03*(noise(px,px,9,9,1)-.5)
mask("ring",(sm(-rr,-e-.05,-e)*(1-sm(-rr,-e+.055,-e+.085))*255).astype(np.uint8),256,256)
t=np.zeros((512,640),np.float32)
for j in range(36):
    for i in range(38):
        r=6.4*(1-j/34)*(.2+.8*i/37)
        if r>.8: cv2.circle(t,(int((i*17+(j%2)*8.5)*8),int(j*14.6*8)),int(r*8),1.,-1,cv2.LINE_AA,3)
mask("dots",(t*255).astype(np.uint8),640,512)
def linen(w,h,seed):
    q=np.random.RandomState(seed);top=[(4+i*(w-8)/12,4+q.uniform(-1.6,1.6)) for i in range(13)];R_=[(w-5+q.uniform(-2.5,2),j*h/5) for j in range(1,5)];B=[(w-5-i*(w-10)/18,h-8+q.uniform(-4,4)+4*math.sin(i*.9)) for i in range(19)];L=[(5+q.uniform(-2,3),h-j*h/5) for j in range(1,5)];m=np.zeros((h,w),np.float32);cv2.fillPoly(m,[np.array([(int(a*8),int(b*8)) for a,b in top+R_+B+L])],1.,cv2.LINE_AA,3);return (m*255).astype(np.uint8)
mask("linen",linen(640,132,3),640,132);mask("scrap",linen(150,190,5),150,190)
pic("village",cv2.imread("map.png"),1024,1024,64,3)
# the six names of the menu, cut by one blow, tilted, ringed with the night: an upper and a lower half that meet
from lang import *
def bake(name,words,cap):
    sh,wd=word(words);k=cap/14;a,b=blade(sh,wd,.57,-3.4/max(wd,16),.62,1.7);ow=22*cap/150/2
    f=lambda g:affinity.rotate(affinity.scale(g,k,k,origin=(0,0)),-4,origin=(0,0));G=[f(a),f(b)];x0,y0,x1,y1=unary_union(G).buffer(ow).bounds;W_,H_=int(x1-x0)+4,int(y1-y0)+4;W_+=W_%2;H_+=H_%2
    for i,g in enumerate(G):
        s_=cairo.ImageSurface(cairo.FORMAT_ARGB32,W_,H_);c_=cairo.Context(s_)
        def fill(q,rgb):
            c_.new_path()
            for p in getattr(q,"geoms",[q]):
                for ring in [p.exterior]+list(p.interiors):
                    for j,(u_,v_) in enumerate(ring.coords): (c_.line_to if j else c_.move_to)(u_-x0+2,v_-y0+2)
                    c_.close_path()
            c_.set_fill_rule(cairo.FILL_RULE_EVEN_ODD);c_.set_source_rgba(*rgb,1);c_.fill()
        fill(g.buffer(ow,join_style=1),(20/255,26/255,48/255));fill(g,(243/255,234/255,216/255));s_.flush()
        im=np.frombuffer(bytes(s_.get_data()),np.uint8).reshape(H_,W_,4).copy().astype(np.float32);al=np.maximum(im[...,3:]/255,1e-3);im[...,:3]=np.clip(im[...,:3]/al,0,255);im=im.astype(np.uint8);pic(f"w_{name}_{'ab'[i]}",im,W_,H_,16)
    WORDS[name]=(W_,H_,round(-x0+2,1),round(-y0+2,1),cap,round(wd*k,1))
WORDS={}
for n_,w_,c_ in (("duels","DUELS",150),("techniques","TECHNIQUES",112),("dressing","DRESSING ROOM",88),("map","MAP",150),("shop","SHOP",150),("settings","SETTINGS",120)): bake(n_,w_,c_)
# the pictograms
n=len(S6);C=96;W=10*C;H=((n-1)//10+1)*C;s=cairo.ImageSurface(cairo.FORMAT_A8,W,H);c=cairo.Context(s);c.set_antialias(cairo.ANTIALIAS_BEST);at={}
for i,(k,g) in enumerate(S6.items()):
    x0,y0=(i%10)*C,(i//10)*C;at[k]=(x0,y0);K=C/25.
    for p in (getattr(g,"geoms",[g])):
        if p.is_empty: continue
        c.new_path()
        for ring in [p.exterior]+list(p.interiors):
            for j,(a,b) in enumerate(ring.coords): (c.line_to if j else c.move_to)(x0+(a+.5)*K,y0+(b+.5)*K)
            c.close_path()
        c.set_fill_rule(cairo.FILL_RULE_EVEN_ODD);c.set_source_rgba(1,1,1,1);c.fill()
m=np.frombuffer(bytes(s.get_data()),np.uint8).reshape(H,s.get_stride())[:,:W];mask("signs",m,W,H)
for k,v in E.items(): print(k,v[1],v[2],len(v[3])//1000,"k")
# modules of at most 180 k
P=[[]];size=0
for k,v in E.items():
    d=v[3];parts=[d[i:i+170000] for i in range(0,len(d),170000)]
    for i,p in enumerate(parts):
        if size+len(p)>180000 and P[-1]: P.append([]);size=0
        P[-1].append((k,i,p));size+=len(p)
import os
for f in glob.glob(OUT+"InkArt[0-9]*.luau"): os.remove(f)
for i,p in enumerate(P):
    open(OUT+f"InkArt{i+1}.luau","w").write("-- Generated by tools/design/atelier_v6/art6.py (DESIGN 26/12). Do not edit: re-run the script.\n-- Pieces of the drawings (zstd, base64), read by Client/Ink.art through Client/InkArt.\nreturn {\n"+"".join(f'\t{{"{k}",{j+1},"{d}"}},\n' for k,j,d in p)+"}\n")
o="-- Generated by tools/design/atelier_v6/art6.py (DESIGN 26/12). Do not edit: re-run the script.\n-- The drawings of the menu and of the village's HUD, read by Client/Ink.art: {kind, width, height}. \"m\": one ink, tinted where\n-- it is used (two points a byte, 16 levels); \"p\": a picture (a palette of n colours with their alpha, then a byte a point).\nlocal A={at={\n"
for k,v in E.items(): o+=f'\t{k}={{"{v[0]}",{v[1]},{v[2]}'+(f",{16 if not k.startswith('sp_') else 8}" if v[0]=="m" else f",{16 if k[:2]=='w_' else 32 if k!='village' else 64}")+"},\n"
o+="},signs={cell=%d,"%C+",".join(f"{k}={{{a},{b}}}" for k,(a,b) in at.items())+"},\nwords={"+",".join("%s={%s}"%(k,",".join(str(q_) for q_ in v)) for k,v in WORDS.items())+"}, -- {width, height, where its first letter starts x y, a capital's height, its length} at 1600 x 900\nparts=%d}\n"%len(P)
o+="-- The drawing's data, its pieces joined.\nfunction A.data(name)\n\tlocal out={}\n\tfor i=1,A.parts do\n\t\tfor _,p in require(script.Parent[\"InkArt\"..i]) do if p[1]==name then out[p[2]]=p[3] end end\n\tend\n\treturn table.concat(out)\nend\nreturn A\n"
open(OUT+"InkArt.luau","w").write(o)
print(len(P),"modules",sum(len(v[3]) for v in E.values())//1000,"k")
