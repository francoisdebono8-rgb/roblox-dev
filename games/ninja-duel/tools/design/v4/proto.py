# the moving prototype of D3: one page, every picture inside, springs without rebound, everything can be interrupted
import cv2,glob,os,json,base64,sys
from v4 import *
IMG={}
def add(n,src,s=1.,q=82):
    if not os.path.exists(src): print("missing",src);return
    a=cv2.imread(src,-1)
    if s!=1: a=cv2.resize(a,None,fx=s,fy=s,interpolation=cv2.INTER_AREA)
    ok,b=cv2.imencode(".webp",a,[cv2.IMWRITE_WEBP_QUALITY,q]);IMG[n]="data:image/webp;base64,"+base64.b64encode(b).decode()
add("room","w/room.jpg",1,84);add("banner","w/banner.png");add("bannerside","w/banner_side.png")
for i in range(10): add(f"s{i}",f"w/strip_{i}.png");add(f"l{i}",f"w/linen_{i}.png")
for k,_,_ in TOPS:
    for a in range(6): add(f"hang_{k}_{a}",f"w/hang_{k}_{a}.png",1,80)
    for f in ("calm","shut"): add(f"{k}_rest_{f}",f"w/h_{k}_rest_{f}.png",1,80)
    for i in range(1,8): add(f"{k}_collar_{i}",f"w/h_{k}_collar_{i}.png",1,78)
add("hang_jacketred_0","w/hang_jacketred_0.png",1,80)
for f in ("calm","shut"): add(f"jacketred_rest_{f}",f"w/h_jacketred_rest_{f}.png",1,80)
for i in range(1,8): add(f"jacketred_sleeve_{i}",f"w/h_jacketred_sleeve_{i}.png",1,78);add(f"jacket_joy_{i}",f"w/h_jacket_joy_{i}.png",1,78)
for k,_,_ in POSES:
    add(f"ink_{k}",f"w/c_{k}_ink.png",.62)
    for i in (1,2,3): add(f"pose_{k}_{i}",f"w/h_pose_{k}_{i}.png",1,80)
def ttl(n):
    wd=n.split();a=" ".join(wd[:-1]) or wd[0];b=wd[-1] if len(wd)>1 else "";o=f'<div class="ln" style="left:872px;top:{604 if b else 680}px">{lame(a,108 if len(a)<9 else 84,POR)[0]}</div>'
    return o+(f'<div class="ln" style="left:918px;top:742px">{lame(b,108,POR)[0]}</div>' if b else "")
T={k:ttl(n) for k,n,_ in TOPS+POSES}
strips=""
for i,(x,y,w,h) in enumerate(STR):
    k,t=KIND[i];e=EXPR[i] if i<4 else None
    def lab(q,c): return f'<div class="lb" style="color:{c}">{ic(q[0],40,"currentColor")}<span>{q[1]}</span></div>' if q else ""
    strips+=f'<button class="st" aria-label="{t}" data-i="{i}" style="left:{x*Q:.1f}px;top:{y*Q:.1f}px;width:{w*Q:.1f}px;height:{h*Q:.1f}px"><i class="p s{i}"></i><i class="p on l{i}"></i><div class="o">{lab((k,t),"#DDE2F0")}</div><div class="o onl">{lab((k,t),INK)}</div><div class="e">{lab(e,"#DDE2F0")}</div><div class="e onl">{lab(e,INK)}</div></button>'
J=dict(tops=[dict(k=k,n=n,p=p) for k,n,p in TOPS],poses=[dict(k=k,n=n,p=p) for k,n,p in POSES],T=T,yours=lame("Yours",150,POR)[0],coin=coin(22,"#fff"))
big=path(trait(1000,100,6,.32),1)
H=open("proto.tpl.html").read()
H=H.replace("/*FONT*/",CSS.split("*{box")[0]).replace("/*IMGCSS*/","".join(f".{c}{{background-image:url({IMG[c]})}}" for c in ["room"]+[f"s{i}" for i in range(10)]+[f"l{i}" for i in range(10)] if c in IMG))
H=H.replace("<!--STRIPS-->",strips).replace("<!--RAIL-->",rail(976,1640,88)).replace("<!--BACK-->",gate(50,50,POR,.07,.05,6)+f'<b>{ic("chevron",26,INK)}</b>').replace("<!--COIN-->",coin(21,INK)).replace("<!--MARK-->",mark(40,"#D9B48A","#D9B48A")).replace("<!--STROKE-->",f'<svg id="ink" viewBox="0 0 1000 100" preserveAspectRatio="none"><path d="{big}" fill="{RED}"/></svg>')
H=H.replace("<!--ROLL1-->",roll(0,0,"#F0802C")).replace("<!--ROLL2-->",roll(0,0,"#C4303A"))
bub=porte(100,52,-.10,.03,9)
H=H.replace("/*DATA*/","const D="+json.dumps(J)+";const IM="+json.dumps({k:v for k,v in IMG.items() if k[0]!="s" and not (k[0]=="l" and k[1:].isdigit()) and k!="room"}))
open("proto.html","w").write(H);print(len(H)/1e6,"MB",len(IMG))
