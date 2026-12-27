# Les planches avant / après du banc. python3 planche.py  -> docs/reports/tenues-corps-unique-2026-12-27/
import sys;from banc import *;import cv2
from PIL import Image,ImageDraw,ImageFont
M=json.load(open(D+"models.json"));P=json.load(open(D+"poses.json"));Q={n:json.load(open(D+f"cloth_{n}.json")) for n in("std","rig")};R0={"std":STD,"rig":REFM}
OUT=os.path.join(HERE,"../../../docs/reports/tenues-corps-unique-2026-12-27/");os.makedirs(OUT,exist_ok=True)
X={"Pants":{"Cloth":(48,52,74),"Wrap":(230,226,214)},"Tunic":{"Cloth":(44,56,98),"Trim":(232,224,200),"Belt":(200,60,50)},"HighCollar":{"Cloth":(56,84,160),"Collar":(56,84,160),"Belt":(40,40,48)},"ArmWraps":{"Wrap":(232,228,216)},"ArmGuards":{"Guard":(60,70,110),"Metal":(200,204,210)},"Sandals":{"Sandal":(40,48,78)}}
def item(m,n=None):
    c=dict(M["new"].get(m) or {});c.update(X.get(m,{}));return [(dict(p,item=m),R0[n] if n else REFM,c.get(p["slot"],(150,150,150))) for p in (M["models"][m] if not n else [p for p in Q[n] if p["model"]==m])]
f=lambda s:ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",s)
S,A=440,2
def cell(w,B,c,k,az,mark):
    W=pose(P[c][k] if c else None);bad=None
    if mark: b,_,_=skin(w,B,W,az,10,S*A);bad=b
    z,O,_,Nn,TT=view(w,W,az,10,S*A,6.4);return cv2.resize(shade(O,Nn,TT,w,bad),(S,S),interpolation=cv2.INTER_AREA)
def board(name,title,rows,views,mark):
    im=Image.new("RGB",(130+len(views)*(2*S+24),110+len(rows)*(S+10)),(250,248,242));d=ImageDraw.Draw(im);d.text((20,14),title,font=f(30),fill=(20,20,30))
    for j,(lab,*_) in enumerate(views):
        x=130+j*(2*S+24);d.text((x+10,58),lab,font=f(20),fill=(60,60,70));d.text((x+10,84),"avant",font=f(18),fill=(170,40,40));d.text((x+S+10,84),"après",font=f(18),fill=(30,110,60))
    for i,(lab,top,L) in enumerate(rows):
        d.text((8,110+i*(S+10)+S//2),lab,font=f(17),fill=(20,20,30))
        for q,n in enumerate(("std","rig")):
            w=Wear(item(top,n)+sum([item(m) for m in L],[]));B=np.array(sorted(bare(w))) if mark else None
            for j,(_,c,k,az) in enumerate(views): im.paste(Image.fromarray(cell(w,B,c,k,az,mark)),(130+j*(2*S+24)+q*S,110+i*(S+10)))
    im.save(OUT+name+".jpg",quality=88);print(name,im.size)
V=[("Debout","",0,-30),("Garde, de dos","Lion.Guard",3,-125),("Coup fort, de dos","Lion.Heavy",4,-120),("Course","Lion.Run.F",2,150)]
board("1-six-hauts","Les six hauts sur le corps unique. En rose : la peau qui ne devrait pas se voir.",[("Tunique","Tunic",[]),("Col haut","HighCollar",[]),("Veste","TrackJacket",[]),("Haori","Haori",[]),("Gi","Gi",[]),("Col roulé","Turtleneck",[])],V,True)
V=[("Debout","",0,-30),("Garde","Lion.Guard",3,-60),("Coup fort, de dos","Lion.Heavy",4,-120),("Coup de genou","Lion.KneeStrike",4,-50)]
board("2-combinaisons","Avec le reste de la garde-robe : bas, bras, pieds, dos.",[("Tunique","Tunic",["Pants","ArmWraps","Sandals"]),("Col haut","HighCollar",["WrapSkirt","ArmGuards","OpenBoots","BackScroll"]),("Veste","TrackJacket",["CargoPants","Fingerless","Boots","BackPouch"]),("Haori","Haori",["WrapPants","ArmWarmers","WrappedFeet","BackSword"]),("Gi","Gi",["Hakama","Bracers","Geta","Scarf"]),("Col roulé","Turtleneck",["CargoPants","Gauntlets","Boots","CapeShort"])],V,False)
