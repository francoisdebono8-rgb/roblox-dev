"""the words of the end, as solid letters: NINJA DUEL's blade cut (upper half shifted), an ink slab behind. -> words.npz
units: a block is 1 wide; y up from its foot. every line: front of the letters (two halves), the line of the cut, the ink"""
import numpy as np,mapbox_earcut as ec,shapely
from shapely.geometry import Polygon,box
from shapely.affinity import translate,scale
from shapely.ops import unary_union
from fontTools.ttLib import TTFont
from fontTools.pens.recordingPen import DecomposingRecordingPen
F=TTFont('/root/.fonts/BigShouldersDisplay-Black.ttf');G=F.getGlyphSet();CM=F.getBestCmap();UP=F['head'].unitsPerEm
def glyph(ch):
    p=DecomposingRecordingPen(G);G[CM[ord(ch)]].draw(p);R=[];c=[]
    for op,a in p.value:
        if op=='moveTo':c=[a[0]]
        elif op=='lineTo':c.append(a[0])
        elif op=='qCurveTo':
            P=[c[-1]]+list(a);q=[]
            for i in range(1,len(P)-1):e=P[-1] if i==len(P)-2 else ((P[i][0]+P[i+1][0])/2,(P[i][1]+P[i+1][1])/2);q.append((P[i],e))
            for m,e in q:s=c[-1];c+=[((1-u)**2*s[0]+2*u*(1-u)*m[0]+u*u*e[0],(1-u)**2*s[1]+2*u*(1-u)*m[1]+u*u*e[1]) for u in np.linspace(0,1,7)[1:]]
        elif op=='curveTo':s=c[-1];m,n,e=a;c+=[tuple((1-u)**3*s[k]+3*u*(1-u)**2*m[k]+3*u*u*(1-u)*n[k]+u**3*e[k] for k in(0,1)) for u in np.linspace(0,1,9)[1:]]
        elif op in('closePath','endPath') and len(c)>2:R.append(c)
    g=Polygon()
    for c in R:g=g.symmetric_difference(Polygon(c).buffer(0))
    return g,G[CM[ord(ch)]].width
def text(s,track=18):
    x=0;L=[]
    for ch in s:
        g,w=glyph(ch) if ch!=' ' else (None,UP*.24)
        if g is not None:L.append(translate(g,x,0))
        x+=w+track
    g=unary_union(L);a,b,c,d=g.bounds;return translate(g,-a,-b)
def tri(g):
    V,T=[],[];o=0
    for p in (g.geoms if hasattr(g,'geoms') else [g]):
        if p.geom_type!='Polygon' or p.area<1e-7:continue
        p=shapely.simplify(p,2e-4);R=[np.array(p.exterior.coords)[:-1]]+[np.array(i.coords)[:-1] for i in p.interiors];v=np.concatenate(R).astype(np.float64);t=ec.triangulate_float64(v,np.cumsum([len(r) for r in R]).astype(np.uint32)).reshape(-1,3);V.append(v);T.append(t+o);o+=len(v)
    return np.concatenate(V),np.concatenate(T)
def rim(g):                                                                             # the edges, to give the slab its thickness
    E=[]
    for p in (g.geoms if hasattr(g,'geoms') else [g]):
        p=shapely.simplify(p,2e-4)
        for r in [p.exterior,*p.interiors]:c=np.array(r.coords);E.append(np.stack([c[:-1],c[1:]],1))
    return np.concatenate(E)
O={};META=[]
def block(name,lines,gap=.035):
    """lines: (text, colour, colour of the cut, share of the width, tallest)"""
    y=0;out=[]
    for t,c,sl,w,hm in lines[::-1]:
        g=text(t);k=w/g.bounds[2];k=min(k,hm/g.bounds[3]);g=scale(g,k,k,origin=(0,0));W,H=g.bounds[2],g.bounds[3];g=translate(g,-W/2,y);cy=y+H*.48;sh=H*.042
        lo=g.intersection(box(-9,-9,9,cy));hi=translate(g.intersection(box(-9,cy,9,99)),sh,0);cut=unary_union([lo.buffer(H*.012),hi.buffer(H*.012)]).intersection(box(-9,cy-H*.020,9,cy+H*.020));ink=unary_union([lo,hi]).buffer(.0145,join_style='mitre',mitre_limit=1.6)
        i=len(META);META.append((name,t,c,sl,float(y),float(H),float(W)))
        for q,s in((lo,'lo'),(hi,'hi'),(cut,'cut'),(ink,'ink')):v,f=tri(q);O['%d_%s_v'%(i,s)],O['%d_%s_f'%(i,s)]=v.astype(np.float32),f.astype(np.int32)
        O['%d_rim'%i]=rim(ink).astype(np.float32);y+=H+gap
    print(name,'height for a width of 1: %.3f'%(y-gap))
CR,GO,RD=(255,246,226),(255,200,72),(255,96,68)
block('shadow',[('ONLY THE REAL ONE',CR,GO,1.,.16),('HAS A SHADOW.',GO,CR,1.,.24)])
block('wanted',[('ROBLOX  •  TIKTOK  •  YOUTUBE',CR,GO,1.,.062),('BETA TESTERS',CR,GO,1.,.19),('+ CREATORS',GO,CR,1.,.24),('WANTED',RD,CR,.86,.26)],.034)
block('comment',[('NINJA DUEL  •  SOON ON ROBLOX',CR,GO,1.,.062),('COMMENT',CR,GO,1.,.27),('"ME"',RD,CR,.70,.36)],.045)
import json;O['meta']=np.array(json.dumps(META));np.savez_compressed('words.npz',**O)
