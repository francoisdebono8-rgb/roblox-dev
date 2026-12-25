# Ninja Duel's own drawing: the lettering « Lame », the stroke, the gate, the cut. All drawn here.
import numpy as np,json,math,random
from shapely.geometry import Polygon,MultiPolygon,Point,box
from shapely.ops import unary_union
from shapely import affinity
def cr(P,n=18):
    P=[np.array(p,float) for p in P]
    if len(P)==2: return np.linspace(P[0],P[1],n)
    Q=[2*P[0]-P[1]]+P+[2*P[-1]-P[-2]];o=[]
    for i in range(1,len(Q)-2):
        a,b,c,d=Q[i-1:i+3]
        for t in np.linspace(0,1,n,endpoint=False): o.append(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3))
    return np.array(o+[P[-1]])
W=3.25
def stroke(P,a=1.12,b=.70,w=W,cut=.42):
    """a brush that lands, leans and lifts: full at the head, thinner at the tail, both ends cut by the same blade"""
    p=cr(P);d=np.gradient(p,axis=0);d/=np.linalg.norm(d,axis=1)[:,None]+1e-9;n=np.c_[-d[:,1],d[:,0]];s=np.r_[0,np.cumsum(np.linalg.norm(np.diff(p,axis=0),axis=1))];s/=s[-1]
    # a flat brush held at 35 degrees: uprights are heavy, levels lighter
    ang=np.abs(d@np.array([math.cos(math.radians(8)),math.sin(math.radians(8))]));k=(a+(b-a)*s**1.35)*(1.05-.40*ang);h=(w/2*k)[:,None]
    L,R=p+n*h,p-n*h;q=cut*w
    L[0]-=d[0]*q*.5;R[0]+=d[0]*q*.35;L[-1]-=d[-1]*q*.35;R[-1]+=d[-1]*q*.6
    return Polygon(np.r_[L,R[::-1]]).buffer(.0001)
S=stroke
def loop(P): return unary_union([S(P[:len(P)//2+1],1.1,.86),S(P[len(P)//2:],.86,1.02)])
V=lambda x,x1=None,y0=0,y1=14.1:[(x,y0),((x+(x1 if x1 is not None else x))/2-.08,7),(x1 if x1 is not None else x-.3,y1)]
G={
"A":[[(5.3,-.3),(4.0,5),(.5,14.3)],[(5.1,-.1),(6.7,5),(10,14.1)],[(1.8,9.7),(4.8,8.9),(8.8,9.5)]],
"B":[V(1.5,1.0),[(1.2,.7),(6,0),(8.2,2.9),(6.4,6),(1.6,6.8)],[(1.4,6.7),(7,6.3),(9.4,10),(7,13.6),(1,13.8)]],
"C":[[(9.2,2.4),(6,.1),(2.2,1.8),(.8,7),(2.2,12.4),(6,14),(9.6,11.7)]],
"D":[V(1.5,1.0),[(1.2,.7),(6.6,.4),(9.8,4.6),(9.3,9.8),(5.6,13.6),(1,13.8)]],
"E":[V(1.5,1.0),[(1.2,1),(4.6,.2),(8.8,.8)],[(1.4,7.1),(4.4,6.5),(7.6,6.9)],[(1,13.6),(4.6,12.9),(9.2,13.6)]],
"F":[V(1.5,1.0),[(1.2,1),(4.6,.2),(8.8,.8)],[(1.4,7.2),(4.4,6.6),(7.6,7)]],
"G":[[(9.2,2.4),(6,.1),(2.2,1.8),(.8,7),(2.2,12.4),(6,14),(9.3,12)],[(9.2,8),(9.3,10.6),(9.1,14)],[(5.8,8.2),(7.6,7.7),(10.2,8)]],
"H":[V(1.6,.6),[(8.7,-.1),(9,7),(9.7,14.1)],[(1.3,7.5),(4.8,6.5),(9.2,7.2)]],
"I":[V(1.6,1.2)],"J":[[(7,0),(7.2,6),(6.8,11.4),(4,14),(.6,11.8)]],
"K":[V(1.6,1.0),[(8.8,0),(5.4,4.4),(1.8,8)],[(3.9,6),(6.2,10),(10,14.3)]],
"L":[V(1.6,1.0,0,13.6),[(1,13.6),(4.6,12.9),(9,13.7)]],
"M":[[(1.9,0),(1.4,7),(.4,14.3)],[(1.8,.2),(3.8,5.4),(6,10)],[(10.2,.2),(8.3,5.4),(6,10)],[(10.1,0),(10.6,7),(11.6,14.2)]],
"N":[V(1.6,.7),[(1.6,.2),(4.9,6.6),(9.2,13.9)],[(9.4,0),(9.3,7),(9.2,14)]],
"O":"loop","P":[V(1.6,1.0),[(1.2,.7),(6.4,.1),(9.2,3.5),(7,7.5),(1.6,8.3)]],
"Q":"loopQ","R":[V(1.6,1.0),[(1.2,.7),(6.4,.1),(9.2,3.3),(7,7),(1.6,7.8)],[(4.4,7.6),(6.4,10.6),(10.1,14.4)]],
"S":[[(9,2.1),(5.4,.1),(1.9,1.8),(2.2,5.3),(5.4,7),(8.8,9),(8.9,12.3),(5,14.1),(.6,11.9)]],
"T":[[(-.1,1.3),(3.4,.2),(6.4,1),(10.1,.2)],[(5,.8),(4.9,7),(4.5,14.3)]],
"U":[[(1.5,0),(1.1,7),(1.9,12.2),(5.2,14),(8.4,12.2),(9.2,7),(9.2,0)]],
"V":[[(.3,0),(2.6,7),(5.1,14.1)],[(10,-.1),(7.7,7),(5.1,14.1)]],
"W":[[(.3,0),(1.7,7),(3.7,14.1)],[(6.6,3),(5.3,8),(3.7,14.1)],[(6.6,3),(7.9,8),(9.6,14.1)],[(13,-.1),(11.7,7),(9.6,14.1)]],
"X":[[(.7,0),(4.6,6.6),(9.8,14.3)],[(9.5,-.1),(5.2,6.8),(.2,14.3)]],
"Y":[[(.4,0),(2.6,3.8),(5.1,7.4)],[(9.9,-.1),(7.5,4),(5.1,7.4)],[(5.1,7),(5,10),(4.7,14.3)]],
"Z":[[(.5,1.1),(4.4,.3),(9.3,.9)],[(9.1,1),(5,7),(.7,13.3)],[(.5,13.6),(4.8,12.8),(9.8,13.6)]],
"0":"loop0","1":[[(.5,2.9),(3.7,.4)],[(3.8,0),(3.6,7),(3.4,14.2)]],
"2":[[(.8,3.2),(4,.1),(7.9,1.7),(7.3,6),(.8,13.2)],[(.6,13.6),(4.6,12.8),(9.1,13.6)]],
"3":[[(.8,1.7),(4.8,.1),(8,2.6),(6.7,5.8),(3.4,6.8)],[(3.6,6.6),(7.9,7.6),(8.6,11.2),(5,14),(.4,12)]],
"4":[[(6.7,-.1),(4,4.8),(.6,9.9)],[(.3,10.1),(4.6,9.3),(9.8,10)],[(7,4),(6.8,9),(6.5,14.3)]],
"5":[[(1.7,.9),(5,.2),(8.6,.8)],[(2,.7),(1.7,3.4),(1.3,6.5)],[(1.2,6.7),(5.4,5),(8.7,8.4),(7.2,12.9),(.4,12.8)]],
"6":[[(7.9,.2),(3.2,3.6),(1,9)],[(1,8.6),(2,13.3),(5.6,13.8),(8.5,10.4),(6.4,7),(1.6,8.6)]],
"7":[[(.4,1.1),(4.4,.3),(9.1,.9)],[(8.9,1),(5.4,7),(2.9,14.3)]],
"8":[[(7.6,1.6),(4.6,.1),(1.6,2.2),(2.6,5.4),(6.8,7.8),(8.4,11),(5,14),(1,11.6),(2.4,8),(6.6,5.4),(7.7,2)]],
"9":[[(8.3,5.6),(7.2,.8),(3.8,.3),(1,3.8),(3,7.2),(7.8,5.8)],[(8.3,5.2),(6.2,10.6),(1.6,14.2)]],
"!":[[(1.9,-.2),(1.7,5),(1.5,9.4)]],"?":[[(.6,2.8),(4,.1),(7.6,2),(6.6,5.4),(3.8,7.4),(3.6,9.4)]],"'":[[(1.4,-.2),(1.1,3.2)]],"-":[[(.4,7.6),(2.6,7),(5,7.5)]],".":[],",":[[(1.5,12.6),(1.0,15.4)]]}
RO=[(5.3,.1),(1.8,1.8),(.8,7),(2,12.4),(5.5,14),(8.9,12.2),(9.9,7),(8.7,1.8),(5.1,.1)]
def glyph(c):
    g=G[c]
    if g=="loop": s=loop(RO)
    elif g=="loopQ": s=unary_union([loop(RO),S([(5.8,9.6),(7.8,12),(10.8,15)])])
    elif g=="loop0": s=loop([(x*.86,y) for x,y in RO])
    else: s=unary_union([S(p,b=.34) if c in "!'" else S(p) for p in g]) if g else Polygon()
    if c in "!?.": s=unary_union([s,affinity.rotate(Point(1.5 if c!="?" else 3.6,12.9).buffer(1.25,4),-12)])
    return s.buffer(.06).buffer(-.06)
def path(s,f=1.,dx=0,dy=0,nd=2):
    P=[s] if isinstance(s,Polygon) else list(getattr(s,"geoms",[]));o=""
    r=lambda v:f"{round(v,nd):g}"
    for q in P:
        if q.is_empty: continue
        for ring in [q.exterior]+list(q.interiors):
            c=np.array(ring.simplify(.02).coords)[:-1]*f+[dx,dy];o+="M"+"L".join(f"{r(x)} {r(y)}" for x,y in c)+"Z"
    return o
F={}
for c in G:
    s=glyph(c);x0,_,x1,_=s.bounds;F[c]=(affinity.translate(s,-x0,0),x1-x0)
KERN={"LT":-1.6,"TA":-1.3,"AT":-1.3,"AV":-1.2,"VA":-1.2,"RA":-.3,"KA":-.4,"TO":-.8,"LY":-1.2,"AY":-1.0,"YA":-1.0,"RT":-.5,"FA":-1,"PA":-1,"CK":-.2,"TR":-.2}
def word(t,track=.55):
    x=0;L=[]
    for i,c in enumerate(t.upper()):
        if c==" ": x+=3.4;continue
        x+=KERN.get(t.upper()[i-1:i+1],0) if i else 0;s,w=F[c];L.append(affinity.translate(s,x,0));x+=w+track
    return unary_union(L),x-track
def blade(s,w,at=.56,slope=-.16,gap=.5,shift=1.15):
    """« La coupe »: one blow through the whole word, the lower part slides"""
    x0,x1=-6,w+6;y=lambda x:14*at+slope*(x-w/2)
    up=Polygon([(x0,-8),(x1,-8),(x1,y(x1)-gap/2),(x0,y(x0)-gap/2)]);lo=Polygon([(x0,y(x0)+gap/2),(x1,y(x1)+gap/2),(x1,24),(x0,24)])
    return s.intersection(up),affinity.translate(s.intersection(lo),shift,0)
def title(t,h=100,cut=True,at=.57,slope=None,gap=.5,shift=1.15,col="#17181C",cls=""):
    s,w=word(t);f=h/14;slope=slope if slope is not None else -3.4/max(w,16)
    H=17.6;y=1.7
    if cut: a,b=blade(s,w,at,slope,gap,shift);d=f'<path class="up" d="{path(a,f,f*.8,f*y)}"/><path class="lo" d="{path(b,f,f*.8,f*y)}"/>'
    else: d=f'<path d="{path(s,f,f*.8,f*y)}"/>'
    WW=(w+2.6)*f;return f'<svg class="lame {cls}" xmlns="http://www.w3.org/2000/svg" width="{WW:.0f}" height="{H*f:.0f}" viewBox="0 0 {WW:.1f} {H*f:.1f}" fill="{col}" style="display:block">{d}</svg>',WW,H*f
def trait(L=120,h=14,seed=1,dry=.32,nd=2):
    """« Le trait »: bristles, one ink. Lands heavy, runs dry."""
    q=random.Random(seed);n=15;P=[]
    for i in range(n):
        v=i/(n-1);edge=1-abs(2*v-1)**2.2;y=(v-.5)*h*.86;a=q.uniform(0,.035)+(1-edge)*.05;b=1-q.uniform(0,dry)*(.35+.65*q.random())-(1-edge)*.10;m=[]
        xs=np.linspace(a*L,b*L,26);t=(xs/L);c=y*(1.06-.30*t)+h*.10*np.sin(t*3.4+.4)-h*.12*t;th=h/n*(1.25-.35*t)*(np.clip((t-a)/.03,0,1)**.5)*(np.clip((b-t)/.10,0,1)**.6)
        up=np.c_[xs,c-th/2-.02];dn=np.c_[xs,c+th/2+.02];P.append(Polygon(np.r_[up,dn[::-1]]).buffer(.03))
    s=unary_union(P).buffer(h*.012).buffer(-h*.010);return affinity.translate(s,0,h/2)
def porte(w,h,lean=.05,wave=.02,r=14,tl=0,tr=0,n=48):
    """« La Porte » as a surface: both sides lean out to the foot, the top is the beam's slow wave, the foot is a straight cut"""
    k=h*lean;a=h*wave;P=[]
    for i in range(n+1): t=i/n;x=k+(w-2*k)*t;P.append((x,a*1.2-a*math.sin(t*math.tau*1.0+.5)-a*1.1*(2*t-1)**4))
    P+=[(w,h),(0,h)];s=Polygon(P);return s.buffer(-r).buffer(r) if r else s
MARK='<g fill="none" stroke="{c}" stroke-linecap="round" stroke-linejoin="round"><path d="M4.500 13C10.500 8.600 15.800 13.200 20 11.200s8.200-2.500 13.300 .4" stroke-width="3.600"/><path d="M13.300 13.400 10.200 33.500" stroke-width="3.600"/><path d="M26.700 13.400 29.800 33.500" stroke-width="3.600"/><path d="M20 12.500v4.500" stroke-width="1.700"/></g><path d="M17 18.300c.200-1.400 1-2 3-2s2.800.600 3 2c.300 1.700.300 3.300 0 5-.200 1.400-1 2-3 2s-2.800-.600-3-2c-.300-1.700-.300-3.300 0-5Z" fill="{l}"/>'
def mark(s,c="#17181C",l=None,bg=None):
    b="" if not bg else (f'<path d="{path(porte(40,40,.055,.022,3),1)}" fill="{bg}"/>')
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{s}" height="{s}" viewBox="0 0 40 40" style="display:block;flex:none">{b}{MARK.format(c=c,l=l or c) if not bg else "<g transform=translate(4.6,5.200)scale(.77)>".replace("translate(4.6,5.200)scale(.77)",chr(34)+"translate(4.6 5.2) scale(.77)"+chr(34))+MARK.format(c=c,l=l or c)+"</g>"}</svg>'
if __name__=="__main__":
    import subprocess
    o="";y=20
    for t in ("ABCDEFGHIJKLM","NOPQRSTUVWXYZ","0123456789 !?'-","TRACK JACKET","NICE GUY","SHORT HAORI","NINJA DUEL"):
        s,w,h=title(t,86,cut=len(t)<13 and " " in t and not t[0].isdigit());o+=f'<g transform="translate(20 {y})">{s}</g>';y+=h+4
    for i,(L,h) in enumerate(((120,12),(260,18),(620,30))): o+=f'<path transform="translate({900} {60+i*70})" d="{path(trait(L,h,i+2),1)}" fill="#E84B3C"/>'
    o+=f'<path transform="translate(900 300)" d="{path(porte(420,300,.05,.03,16),1)}" fill="#fff" stroke="#17181C"/>';o+=f'<g transform="translate(1360 300)">{mark(140)}</g><g transform="translate(1360 460)">{mark(120,"#F7F7F5",None,"#E84B3C")}</g>'
    open("lang.svg","w").write(f'<svg xmlns="http://www.w3.org/2000/svg" width="1600" height="{y+10:.0f}"><rect width="100%" height="100%" fill="#F1F0EC"/>{o}</svg>');subprocess.run(["inkscape","lang.svg","-o","lang.png"],capture_output=True)
