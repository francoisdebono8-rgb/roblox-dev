# The pictograms of the menu, the village and the duel: the family of V4 (solid shapes, details carved, one blow of the blade), on the same grid of 24
import sys;sys.path.insert(0,"/tmp/dz/v5")
from lang import *
from shapely.geometry import LineString
import math
L=lambda P,w=1.9,c=2:LineString(P).buffer(w/2,cap_style=c,join_style=2)
R_=lambda s,a,o=(12,12):affinity.rotate(s,a,origin=o)
T_=lambda s,x,y:affinity.translate(s,x,y)
U=unary_union
def arc(x,y,r,a,b,w=2.,n=28,c=2): return LineString([(x+r*math.cos(math.radians(t)),y+r*math.sin(math.radians(t))) for t in np.linspace(a,b,n)]).buffer(w/2,cap_style=c)
def curve(P,w=2.,c=2): return LineString(cr(P,10)).buffer(w/2,cap_style=c)
def cutit(s,at,k=-.21,g=.42,dx=.75):
    if not at: return s
    cx,cy=at;f=lambda x:cy+k*(x-cx);a=Polygon([(-9,-9),(33,-9),(33,f(33)-g),(-9,f(-9)-g)]);b=Polygon([(-9,f(-9)+g),(33,f(33)+g),(33,33),(-9,33)]);return U([s.intersection(a),affinity.translate(s.intersection(b),dx,0)])
def kun(s=1.):  # upright, its point at the top
    b=Polygon([(12,1.2),(15.1,9.6),(12,12.6),(8.9,9.6)]).difference(L([(12,5),(12,10.4)],.7));return U([b,L([(12,12),(12,18)],1.7),Point(12,20.4).buffer(2.5).difference(Point(12,20.4).buffer(1.05))])
fist=U([Polygon([(5,8.2),(17.4,6.6),(19.4,9),(19.2,15.4),(16.4,18),(6.2,17.6),(4,15)]).buffer(.6)]).difference(U([L([(7.2,8.6),(7.6,12.2)],.9),L([(10.6,8.2),(11,12)],.9),L([(14,7.8),(14.4,11.8)],.9),L([(5,12.9),(15.4,12.3),(16.2,14.6)],.9)]))
flame=Polygon(cr([(12,21.2),(6.6,19.2),(5.2,14.6),(7.4,10.2)],8).tolist()+cr([(7.4,10.2),(8.6,12.2),(9.8,12.8)],6).tolist()+cr([(9.8,12.8),(9.6,7.6),(13,2.4)],8).tolist()+cr([(13,2.4),(13.2,6.8),(15.2,9.8)],8).tolist()+cr([(15.2,9.8),(16.4,9),(16.8,7.4)],6).tolist()+cr([(16.8,7.4),(19.2,12.4),(17.8,18.6),(12,21.2)],8).tolist())
kn=affinity.scale(kun(),.94,.94,origin=(12,12));K1=T_(R_(kn,52),-3.2,3.6);K2=T_(R_(kn,-52),3.2,3.6)
S6={
"duels":U([K1.difference(K2.buffer(.7)),K2,L([(12,4.6),(12,1)],1.5),L([(8.2,5.4),(6.4,2.6)],1.5),L([(15.8,5.4),(17.6,2.6)],1.5)]),
"techniques":cutit(U([Polygon([(6,4.4),(18,4.4),(18,19),(6,19)]),L([(3,4.6),(21,4.6)],3.2),L([(3,19.4),(21,19.4)],3.2)]).difference(T_(affinity.scale(flame,.46,.46,origin=(12,12)),0,0)),None),
"dressing":cutit(U([Polygon([(8.4,3.4),(15.6,3.4),(22.2,7.4),(20,12.4),(17.4,11.2),(17.4,20.6),(6.6,20.6),(6.6,11.2),(4,12.4),(1.8,7.4)])]).difference(U([L([(9,3),(12,8.4),(15,3)],1.1),L([(6,14.6),(18,14.6)],1.1)])),None),
"map":U([curve([(1.8,6.2),(7,3.6),(13,5),(17,4.6),(22.4,6)],2.7),L([(7.4,6),(5.2,21.2)],2.7),L([(16.6,6),(18.8,21.2)],2.7),L([(6,10.6),(18,10.6)],1.5),Point(12,14.4).buffer(2.3)]),
"shop":cutit(Point(12,12).buffer(9.8,32).difference(U([Polygon([(9.4,9.4),(14.6,9.4),(14.6,14.6),(9.4,14.6)]),Point(12,12).buffer(7.6,32).difference(Point(12,12).buffer(6.9,32))])),None),
"settings":U([L([(3,6.4),(21,6.4)],1.9),L([(3,12),(21,12)],1.9),L([(3,17.6),(21,17.6)],1.9)]).difference(U([Point(15.6,6.4).buffer(3.4),Point(8.4,12).buffer(3.4),Point(14.2,17.6).buffer(3.4)])).union(U([Point(15.6,6.4).buffer(2.4),Point(8.4,12).buffer(2.4),Point(14.2,17.6).buffer(2.4)])),
"way":U([curve([(3.4,20.4),(8.6,16.6),(6.8,11.6),(12.4,8.6)],2.4),L([(12.2,8.8),(19.4,4.2)],2.4),Polygon([(13.6,2.4),(21.8,2.2),(18.6,9.8)])]).difference(U([L([(5.2,14.2),(10,14.8)],1.0),L([(8,7.8),(10.6,11.6)],1.0)])),
"talk":U([Polygon(cr([(3,5.4),(12,3.6),(21,5)],8).tolist()+cr([(21,5),(22,10.6),(20.6,15.6)],8).tolist()+[(11.4,16.4),(6.2,21),(7,16.4),(3.4,16)]+cr([(3.4,16),(2.2,10.8),(3,5.4)],8).tolist())]).difference(U([L([(7,8.4),(17.2,8)],1.2),L([(7,12),(13.6,11.8)],1.2)])),
"strike":cutit(U([fist,L([(20.6,4),(22.6,2)],1.6),L([(17.6,3.8),(18,1.2)],1.6),L([(21,7.4),(23.4,6.8)],1.6)]),None),
"heavy":U([T_(affinity.scale(fist,.86,.86,origin=(12,12)),0,-4),L([(3.2,20.6),(8.6,18.4)],1.9),L([(20.8,20.6),(15.4,18.4)],1.9),L([(12,22.6),(12,17.8)],1.9)]),
"dash":U([Polygon([(9,5),(20.4,12),(9,19),(12.2,12)]),L([(1.8,8.4),(8,8.4)],1.8),L([(3.6,12),(9.4,12)],1.8),L([(1.8,15.6),(8,15.6)],1.8)]),
"jump":U([Polygon([(12,2.4),(18.8,10.4),(14.2,9.6),(14.2,16.6),(9.8,16.6),(9.8,9.6),(5.2,10.4)]),curve([(4.4,20.8),(12,18.8),(19.6,20.8)],2.0)]),
"guard":cutit(U([R_(L([(12,2.6),(12,21.4)],5.6),34).difference(R_(L([(12,2),(12,22)],5.6),-34).buffer(.8)),R_(L([(12,2.6),(12,21.4)],5.6),-34)]).difference(U([R_(L([(9.4,7),(14.6,7)],.9),-34),R_(L([(9.4,17),(14.6,17)],.9),-34)])),None),
"sub":U([Polygon([(4.6,8),(16.4,6.6),(16.8,15),(5,16.4)]),affinity.scale(Point(17.4,10.8).buffer(4.3),.66,1,origin=(17.4,10.8)),L([(8,6),(6.4,2.6)],1.8),curve([(3.4,20.4),(8,18.8),(12.6,20.6),(17,18.8),(21,20.2)],1.7)]).difference(U([affinity.scale(Point(17.4,10.8).buffer(2.4),.6,1,origin=(17.4,10.8)).difference(affinity.scale(Point(17.4,10.8).buffer(1.2),.6,1,origin=(17.4,10.8))),L([(6,11),(12.6,10.3)],.9)])),
"run":U([Point(15.6,4.4).buffer(2.5),curve([(14,8.2),(11.4,12),(12.4,15)],3.3),curve([(13.6,8.6),(9.2,8.8),(7,12)],1.9),curve([(14,9),(16.8,12),(20.4,11)],1.9),curve([(12.4,14.4),(15.6,17),(14.6,21.6)],2.3),curve([(11.4,14.4),(9.4,18.2),(4.6,18.8)],2.3)]),
"lock":U([Point(12,12).buffer(8.6).difference(Point(12,12).buffer(6.6)),Point(12,12).buffer(2.2)]+[L([a,b],1.9) for a,b in (((12,.8),(12,6)),((12,18),(12,23.2)),((.8,12),(6,12)),((18,12),(23.2,12)))]),
"kunai":R_(kun(),38),
"padlock":U([Polygon([(4.4,10.6),(19.8,10.2),(19.4,21.4),(4.8,21.8)]).buffer(.5),arc(12,10.4,5,180,360,2.6)]).difference(U([Point(12,15).buffer(1.7),L([(12,15),(12,18.6)],1.5)])),
"here":Polygon([(12,1.6),(21,20.6),(12,16.4),(3,20.6)]).buffer(.5),
"close":U([stroke([(4.6,4.4),(12,12),(19.6,20)],1.1,.75,3.2),stroke([(19.4,4),(12,12),(4.2,19.8)],1.1,.75,3.2)]),
"players":U([Point(8.4,7).buffer(3.5),Polygon(cr([(1.8,20.4),(3.2,13.6),(8.4,11.8),(13.6,13.6),(15,20.4)],8).tolist()),Point(17,8.6).buffer(2.7),Polygon(cr([(16.6,20.4),(15.2,13.8),(17.4,12.6),(21.4,14.2),(22.6,20.4)],8).tolist())]),
"fire":flame,
"water":Polygon(cr([(12,1.8),(8,8.4),(5.2,14.2),(8,20.2),(12,21.6)],8).tolist()+cr([(12,21.6),(16,20.2),(18.8,14.2),(16,8.4),(12,1.8)],8).tolist()).difference(curve([(8.4,14.6),(9.6,17.6),(12.2,18.6)],1.1)),
"wind":U([curve([(2,8.4),(10,8.8),(16.6,8.2),(17.8,4.8),(14.6,3.8)],2.2),curve([(2,12.8),(12,13.2),(20.6,12.2),(22,8.8),(19.4,7.8)],2.2),curve([(4,17.2),(11,17.4),(15.8,17.8),(16.4,21),(13.2,21.6)],2.2)]),
"earth":Polygon([(1.6,20.4),(7.4,8.2),(11,12.8),(15.4,3.8),(22.4,20.4)]).difference(U([L([(15.2,7.4),(13.2,12),(15.6,15.4)],1.0),L([(7.2,12),(8.4,16)],1.0)])),
"lightning":Polygon([(14.6,1.4),(4.6,13.4),(10.6,13),(8.6,22.6),(19.6,9.4),(13.2,10)]),
"trophy":U([Polygon([(6,2.8),(18,2.8),(17,11),(13.4,14.6),(13.4,17.6),(17,20.8),(7,20.8),(10.6,17.6),(10.6,14.6),(7,11)]),arc(6,6.6,3.4,70,290,1.7),arc(18,6.6,3.4,-110,110,1.7)]).difference(L([(9.6,6),(10.2,10)],1.1)),
"pin":U([Polygon(cr([(12,22.4),(6.2,14.4),(4.6,8.6),(7.4,3.4),(12,1.8)],8).tolist()+cr([(12,1.8),(16.6,3.4),(19.4,8.6),(17.8,14.4),(12,22.4)],8).tolist())]).difference(Point(12,8.8).buffer(2.9)),
}
# (V8, asked by the DEV for the fight's buttons and techniques) seize, the tool, the awakening, an eye, a clone, sand
S6["grab"]=U([Polygon([(6.2,12.4),(17.6,11.4),(18.6,16),(15.6,20.8),(9.4,21.4),(6.6,18)]).buffer(.7),curve([(7.2,13),(5.4,8.2),(7.6,4.6)],2.5),curve([(10.6,12),(9.8,6.2),(12.2,2.4)],2.5),curve([(14,11.8),(14.6,6),(17.4,3)],2.5),curve([(17.2,12.6),(19,8.4),(21.8,6.6)],2.3),curve([(7.4,17.6),(3.6,15.6),(1.8,11.6)],2.5)])
S6["tool"]=U([Polygon(cr([(3.6,9.6),(3,17),(6.2,21.2),(17.8,21.2),(21,17),(20.4,9.6)],8).tolist()),Polygon(cr([(2.6,8.8),(5.2,3.8),(12,2.8),(18.8,3.8),(21.4,8.8)],8).tolist()+cr([(21.4,8.8),(16.6,12.2),(12,15.2),(7.4,12.2),(2.6,8.8)],8).tolist()).buffer(.1)]).difference(U([curve([(2.4,10.6),(7.4,13.8),(12,16.8),(16.6,13.8),(21.6,10.6)],1.15,2),Point(12,11.2).buffer(1.6)]))
S6["awaken"]=U([affinity.scale(flame,.72,.72,origin=(12,14.4))]+[L([(12+7.6*math.cos(math.radians(t)),12.6+7.6*math.sin(math.radians(t))),(12+11*math.cos(math.radians(t)),12.6+11*math.sin(math.radians(t)))],1.9) for t in (-152,-118,-62,-28,8,172)])
S6["eye"]=U([Polygon(cr([(1,12.6),(6,6.8),(12,5),(18,6.8),(23,12.6)],8).tolist()+cr([(23,12.6),(18,17.6),(12,19.2),(6,17.6),(1,12.6)],8).tolist()).difference(Point(12,12).buffer(5.4)),Point(12,12).buffer(3.5).difference(Point(13.3,10.6).buffer(1.05))])
_h=lambda x:U([Point(x,7).buffer(3.7),Polygon(cr([(x-6.6,21),(x-5.2,13.8),(x,11.9),(x+5.2,13.8),(x+6.6,21)],8).tolist())])
S6["clone"]=U([_h(8.2),_h(15.8).difference(_h(8.2).buffer(1.)).difference(_h(15.8).buffer(-1.45))])
S6["sand"]=U([Polygon(cr([(1.2,20.8),(6,17.4),(11,11.4),(14.6,7.4)],8).tolist()+cr([(14.6,7.4),(15.2,11.6),(18.6,16.8),(22.8,20.8)],8).tolist()).difference(curve([(14.2,9.8),(12.4,14),(14.4,17.4),(12.8,20.9)],1.15)),curve([(1.6,11.6),(5,9.8),(8.4,6.4),(12.2,3.6)],1.9),curve([(2.6,6.6),(5,5.2),(7.2,2.8)],1.7)]+[Point(x,y).buffer(r) for x,y,r in ((16.6,3.4,1.25),(19.6,7,1.25),(21.4,11.4,1.1))])
for k in ("techniques","shop","map","strike","water","pin","trophy"): S6[k]=cutit(S6[k],{"techniques":None,"shop":(12,16.4),"map":None,"strike":None,"water":None,"pin":None,"trophy":None}[k])
D6={k:path(v,1,0,0,2) for k,v in S6.items()}
def ic6(k,s,c="currentColor",x=""): return f'<svg xmlns="http://www.w3.org/2000/svg" width="{s}" height="{s}" viewBox="0 0 24 24" fill="{c}" style="display:block;flex:none;{x}"><path fill-rule="evenodd" d="{D6[k]}"/></svg>'
if __name__=="__main__":
    import cairosvg
    n=9;o=""
    for i,k in enumerate(D6): o+=f'<g transform="translate({20+i%n*120} {16+i//n*140}) scale(3.6)"><path fill-rule="evenodd" d="{D6[k]}"/></g><g transform="translate({96+i%n*120} {84+i//n*140}) scale(.9)"><path fill-rule="evenodd" d="{D6[k]}"/></g><text x="{20+i%n*120}" y="{122+i//n*140}" font-size="12">{k}</text>'
    cairosvg.svg2png(f'<svg xmlns="http://www.w3.org/2000/svg" width="{n*120+20}" height="{140*((len(D6)-1)//n+1)+10}"><rect width="100%" height="100%" fill="#EEE4CE"/><g fill="#17181C">{o}</g></svg>'.encode(),write_to="ic.png")
