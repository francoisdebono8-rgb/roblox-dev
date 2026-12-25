# the icon family, V4: one solid shape each, its details carved out, and one blow of the blade at the titles' own angle
import sys;sys.path.insert(0,"/tmp/dz")
from icons import I,cl
from lang import *
from svgpathtools import parse_path
def samp(d,n=26):
    o=[]
    for sub in parse_path(cl(d).replace("a6 6 0 0 1-12 0","a6.02 6.02 0 0 1-12 0")).continuous_subpaths(): o.append(np.array([[p.real,p.imag] for seg in sub for p in [seg.point(t) for t in np.linspace(0,1,n if seg.length()>1.2 else 6)]]))
    return o
from shapely.geometry import LineString
CUT={"top":(12,17.4),"bottom":(12,8.6),"arms":(12,10.6),"feet":(12,13.2),"headband":None,"mask":(12,8.2),"cape":(12,12.6),"back":None,"hair":(12,12.4),"dye":(12,10.8),"victory":(12,13.2),"emote":None,"aura":(12,14.2),"chakra":None,"expression":None,"identity":(12,13.0),"ryo":None}
def icon(k,cut=True):
    m,d,*x=I[k];x=x[0] if x else [];P=[]
    for q in m: P+=[max((lambda g:list(getattr(g,"geoms",[g])))(__import__("shapely").make_valid(Polygon(a))),key=lambda z:z.area) for a in samp(q)]
    s=unary_union(P).buffer(.45,join_style=2,mitre_limit=2.2) if P else Polygon()
    if x: s=unary_union([s]+[LineString(a).buffer(.95,cap_style=2) for q in x for a in samp(q)])
    if m:
        for q in d: s=s.difference(unary_union([LineString(a).buffer(.62,cap_style=2) for a in samp(q)]))
    else: s=unary_union([stroke(a[:: max(1,len(a)//5)] if len(a)>8 else a,1.1,.75,3.0) if len(a)>2 else LineString(a).buffer(1.3) for q in d for a in samp(q)])
    c=CUT.get(k)
    if cut and c:
        cx,cy=c;f=lambda x_:cy-.21*(x_-cx);g=.42;a=Polygon([(-9,-9),(33,-9),(33,f(33)-g),(-9,f(-9)-g)]);b=Polygon([(-9,f(-9)+g),(33,f(33)+g),(33,33),(-9,33)]);s=unary_union([s.intersection(a),affinity.translate(s.intersection(b),.75,0)])
    return s
IC={k:path(icon(k),1,0,0,2) for k in I if k!="outfit"}
def ic(k,s,c="currentColor"): return f'<svg xmlns="http://www.w3.org/2000/svg" width="{s}" height="{s}" viewBox="0 0 24 24" fill="{c}" style="display:block;flex:none"><path fill-rule="evenodd" d="{IC[k]}"/></svg>'
if __name__=="__main__":
    import subprocess
    o="".join(f'<g transform="translate({20+i*78} 20) scale(2.6)"><path fill-rule="evenodd" d="{IC[k]}"/></g><g transform="translate({38+i*78} 100) scale(1.1)"><path fill-rule="evenodd" d="{IC[k]}"/></g>' for i,k in enumerate(IC))
    open("ic.svg","w").write(f'<svg xmlns="http://www.w3.org/2000/svg" width="{len(IC)*78+30}" height="140"><rect width="100%" height="100%" fill="#F1F0EC"/><g fill="#17181C">{o}</g></svg>');subprocess.run(["inkscape","ic.svg","-o","ic.png"],capture_output=True)
