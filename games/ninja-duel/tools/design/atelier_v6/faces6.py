# His twelve faces, V6: bigger eyes with an iris and a lid, brows and mouths of one brush (thick, then lifted), a blush, teeth. 512 x 512, alpha.
import sys,math,numpy as np,cairosvg,cv2
sys.path.insert(0,"/tmp/dz/v5")
from lang import cr,path
from shapely.geometry import Polygon
K="#1A1922";IR="#3C58B4";IR2="#7FA0EE";RD="#7B1E26";TG="#EE6A5C"
def br(P,w,a=.25,b=.35,m=.5):
    """a brushed line: thin, full at `m`, thin"""
    p=cr(P,14);d=np.gradient(p,axis=0);d/=np.linalg.norm(d,axis=1)[:,None]+1e-9;n=np.c_[-d[:,1],d[:,0]];t=np.linspace(0,1,len(p))
    h=np.where(t<m,a+(1-a)*np.sin(np.clip(t/m,0,1)*math.pi/2),b+(1-b)*np.cos(np.clip((t-m)/(1-m),0,1)*math.pi/2))*w/2
    return Polygon(np.r_[p+n*h[:,None],(p-n*h[:,None])[::-1]]).buffer(w*.10)
ln=lambda P,w,c=K,**k:f'<path d="{path(br(P,w,**k),1)}" fill="{c}"/>'
def eye(cx,cy,s,lid=0.,low=0.,look=(0,0),big=1.,n=[0]):
    """s: side (-1 his right, seen left). lid: how far the upper lid comes down (0..1), low: the lower one"""
    n[0]+=1;i=n[0];rx,ry=33*big,45*big;top=cy-ry+2*ry*lid;bot=cy+ry-2*ry*low;lx,ly=look
    o=f'<clipPath id="e{i}"><path d="M{cx-60} {top+(6 if lid else -20)}Q{cx} {top-(6 if lid else 30)} {cx+60} {top+(6 if lid else -20)}L{cx+60} {bot-(0 if low else -20)}Q{cx} {bot-(10 if low else -40)} {cx-60} {bot-(0 if low else -20)}Z"/></clipPath>'
    o+=f'<g clip-path="url(#e{i})"><ellipse cx="{cx}" cy="{cy}" rx="{rx+6}" ry="{ry+3}" fill="#fff"/><ellipse cx="{cx+lx}" cy="{cy+ly}" rx="{rx-3}" ry="{ry}" fill="{K}"/><ellipse cx="{cx+lx}" cy="{cy+ly+ry*.34}" rx="{rx*.66}" ry="{ry*.50}" fill="{IR}"/><ellipse cx="{cx+lx}" cy="{cy+ly+ry*.56}" rx="{rx*.44}" ry="{ry*.25}" fill="{IR2}"/><ellipse cx="{cx+lx}" cy="{cy+ly+2}" rx="{rx*.36}" ry="{ry*.40}" fill="{K}"/>'
    o+=f'<ellipse cx="{cx+lx-10}" cy="{max(cy+ly-ry*.42,top+16)}" rx="{11*big}" ry="{12.5*big}" fill="#fff"/><circle cx="{cx+lx+12}" cy="{cy+ly+ry*.42}" r="{5.5*big}" fill="#fff" opacity=".9"/></g>'
    # the lid's line runs out to the temple
    u=top if lid else cy-ry+3
    P=[(cx-s*-1*-0-(rx+8),u+(10 if s>0 else 13)),(cx,u-(5 if lid else 7)),(cx+rx+8,u+(13 if s>0 else 10))]
    P=[(cx-(rx+8),u+13),(cx-2,u-5),(cx+rx+7,u+11)]
    if s<0: P=[(cx-(rx+15),u+14)]+P[1:]
    else: P=P[:2]+[(cx+rx+12,u+15)]
    o+=ln(P if s>0 else P[::-1],14.5,a=.35,b=.5,m=.62)
    if low: o+=ln([(cx-rx+2,bot),(cx,bot-7),(cx+rx-2,bot)],8)
    return o
shut=lambda cx,cy,s,up=False:ln([(cx-38,cy+(12 if up else -8)),(cx,cy+(-20 if up else 13)),(cx+38,cy+(12 if up else -8))],17)+ln([(cx+s*34,cy+(8 if up else -5)),(cx+s*50,cy+(12 if up else 4))],10)
tight=lambda cx,cy,s:ln([(cx+s*40,cy-24),(cx-s*30,cy),(cx+s*38,cy+22)],17,m=.5)
brow=lambda cx,s,yi,yo,w=19,arc=9,x=0:ln([(cx-s*34+x,yi),(cx+s*6+x,(yi+yo)/2-arc),(cx+s*52+x,yo)],w,a=.72,b=.22,m=.25)
blush=lambda y=300,a=.30:"".join(f'<ellipse cx="{x}" cy="{y}" rx="36" ry="17" fill="#E4604E" opacity="{a}"/>'+"".join(f'<path d="M{x-16+k*14} {y+7}l8 -14" stroke="#C9483C" stroke-width="4" stroke-linecap="round" opacity="{a+.25}"/>' for k in range(3)) for x in (140,372))
L,R,Y=188,324,246
def grin(x,y,w,h,tilt=0,teeth=True,tong=True,n=[0]):
    n[0]+=1;p=f"M{x-w} {y+tilt}Q{x} {y+14} {x+w} {y-tilt}Q{x+w*.92} {y+h} {x} {y+h}Q{x-w*.92} {y+h} {x-w} {y+tilt}Z"
    return f'<clipPath id="m{n[0]}"><path d="{p}"/></clipPath><path d="{p}" fill="{RD}"/><g clip-path="url(#m{n[0]})">'+(f'<path d="M{x-w} {y-20}L{x+w} {y-20}L{x+w} {y+h*.24}Q{x} {y+h*.24+15} {x-w} {y+h*.24}Z" fill="#fff"/>' if teeth else "")+(f'<ellipse cx="{x}" cy="{y+h*1.02}" rx="{w*.62}" ry="{h*.40}" fill="{TG}"/>' if tong else "")+f'</g><path d="{p}" fill="none" stroke="{K}" stroke-width="12" stroke-linejoin="round"/>'
clench=lambda x,y,w,h,k=0:f'<path d="M{x-w} {y+k}Q{x} {y-h*.5} {x+w} {y-k}Q{x+w+3} {y+h*.6} {x+w*.8} {y+h}Q{x} {y+h*.72} {x-w*.8} {y+h}Q{x-w-3} {y+h*.6} {x-w} {y+k}Z" fill="#fff" stroke="{K}" stroke-width="12" stroke-linejoin="round"/>'+f'<path d="M{x-w*.86} {y+h*.50}Q{x} {y+h*.2} {x+w*.86} {y+h*.46}'+"".join(f'M{x+w*t:.0f} {y+2-h*.10*(1-t*t)*3:.0f}l0 {h*.86:.0f}' for t in (-.45,0,.45))+f'" stroke="{K}" stroke-width="6.500" fill="none"/>'
drop=lambda x,y,k=1.:f'<path transform="translate({x} {y}) scale({k})" d="M0 -30C8 -12 18 0 18 14A18 18 0 0 1 -18 14C-18 0 -8 -12 0 -30Z" fill="#9CD3F2" stroke="{K}" stroke-width="7"/>'
F={
"calm":eye(L,Y,-1)+eye(R,Y,1)+brow(L,-1,180,176)+brow(R,1,180,176)+ln([(214,338),(256,352),(304,330)],13)+ln([(298,322),(310,330)],9),
"joy":shut(L,Y,-1,True)+shut(R,Y,1,True)+brow(L,-1,170,172,arc=16)+brow(R,1,170,172,arc=16)+grin(256,322,60,72)+blush(296),
"focus":eye(L,Y+4,-1,.27,.06)+eye(R,Y+4,1,.27,.06)+brow(L,-1,226,180,24,2,x=6)+brow(R,1,226,180,24,2,x=-6)+ln([(220,348),(256,338),(294,350)],13),
"smug":eye(L,Y,-1,.36,0,(6,0))+eye(R,Y,1,.36,0,(6,0))+brow(L,-1,204,200,20,2)+brow(R,1,196,164,21,12)+ln([(204,336),(256,358),(316,318)],14,m=.6)+ln([(308,308),(324,320)],10)+blush(300,.22),
"wink":eye(L,Y,-1)+shut(R,Y+2,1,True)+brow(L,-1,176,168,arc=13)+brow(R,1,196,192)+grin(262,322,54,56,8)+blush(298),
"wow":eye(L,Y,-1,big=1.10)+eye(R,Y,1,big=1.10)+brow(L,-1,152,156,arc=16)+brow(R,1,152,156,arc=16)+f'<ellipse cx="256" cy="350" rx="24" ry="31" fill="{RD}" stroke="{K}" stroke-width="12"/><ellipse cx="256" cy="366" rx="13" ry="9" fill="{TG}"/>',
"shut":shut(L,Y+8,-1)+shut(R,Y+8,1)+brow(L,-1,190,186)+brow(R,1,190,186)+ln([(222,338),(256,350),(298,334)],12),
"look":eye(L,Y,-1,.10,0,(-9,9))+eye(R,Y,1,.10,0,(-9,9))+brow(L,-1,178,180)+brow(R,1,172,170)+ln([(222,340),(256,346),(288,338)],12),
"look_far":eye(L,Y,-1,.20,.10,(11,-3))+eye(R,Y,1,.20,.10,(11,-3))+brow(L,-1,190,184)+brow(R,1,184,170)+ln([(226,342),(256,346),(290,338)],12),
"hurt":tight(L,Y+4,-1)+eye(R,Y,1,.22,.16)+brow(L,-1,214,190,22,2,x=6)+brow(R,1,206,184,22,4,x=-4)+clench(254,330,50,40,4)+drop(398,196),
"tired":eye(L,Y+2,-1,.44,.04)+eye(R,Y+2,1,.44,.04)+brow(L,-1,186,204,18,6)+brow(R,1,186,204,18,6)+f'<path d="M222 340Q256 322 292 342Q286 374 256 374Q228 374 222 340Z" fill="{RD}" stroke="{K}" stroke-width="12" stroke-linejoin="round"/>'+drop(112,206,.9)+drop(404,176,.7),
"rage":eye(L,Y+4,-1,.30,.10)+eye(R,Y+4,1,.30,.10)+brow(L,-1,234,170,27,0,x=8)+brow(R,1,234,170,27,0,x=-8)+clench(256,326,62,52)+f'<path d="M244 196l-3 -26M268 196l3 -26" stroke="{K}" stroke-width="8" stroke-linecap="round"/>',
}
for k,v in F.items():
    s=f'<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512"><g transform="translate(256 268) scale(1.30) translate(-256 -268)">{v}</g></svg>';open(f"faces/{k}.svg","w").write(s);cairosvg.svg2png(s.encode(),write_to=f"faces/{k}.png",output_width=512)
o=[]
for k in F:
    a=cv2.resize(cv2.imread(f"faces/{k}.png",-1),(300,300),interpolation=cv2.INTER_AREA);q=a[...,3:]/255;o.append((a[...,:3]*q+np.array([160,204,240])*(1-q)).astype(np.uint8)[60:270])
cv2.imwrite("f.jpg",np.vstack([np.hstack(o[i:i+6]) for i in (0,6)]))
