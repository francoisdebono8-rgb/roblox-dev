# The library the other branches take from: docs/design/systeme (run last)
import sys,glob,os,shutil,json;sys.path.insert(0,"/tmp/dz/v5");sys.path.insert(0,"/tmp/dz/v6")
import cv2,numpy as np
from PIL import Image
from icons6 import D6
R="/home/claude/roblox-dev/games/ninja-duel/docs/design/systeme/"
for d in ("icones","illustrations","encres","visages","portraits","carte","maquettes"): os.makedirs(R+d,exist_ok=True)
for k,d in D6.items(): open(R+f"icones/{k}.svg","w").write(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="24" height="24" fill="#17181C"><path fill-rule="evenodd" d="{d}"/></svg>')
def png(src,dst,size=None,n=160):
    im=Image.open(src).convert("RGBA")
    if size: im.thumbnail((size,size),Image.LANCZOS)
    im.quantize(n,method=Image.Quantize.FASTOCTREE,dither=Image.Dither.NONE).save(dst,optimize=True)
NM=dict(duels="kunai",techniques="rouleau",dressing="tunique",map="la-porte",shop="pieces")
for k,n in NM.items():
    png(f"own/{k}_b.png",R+f"illustrations/{n}.png")
    m=cv2.imread(f"ink/sp_{k}.png",0);Image.fromarray(np.dstack([np.full_like(m,255)]*3+[m]),"RGBA").save(R+f"encres/coup-{n}.png",optimize=True)
for k,n in dict(stroke="trait-objectif",disc="galet",ridges="cretes",panel="lavis-menu-A").items():
    m=cv2.imread(f"ink/{k}.png",0);Image.fromarray(np.dstack([np.full_like(m,255)]*3+[m]),"RGBA").save(R+f"encres/{n}.png",optimize=True)
for f in glob.glob("faces/*.svg"): shutil.copy(f,R+"visages/")
for f in glob.glob("port/*.png"):
    if "_ink" not in f: png(f,R+"portraits/"+os.path.basename(f),720,200)
Image.open("map.png").save(R+"carte/village-peint.png",optimize=True)
for f in glob.glob("maq/*.svg"): shutil.copy(f,R+"maquettes/");cv2.imwrite(R+"maquettes/"+os.path.basename(f)[:-4]+".jpg",cv2.imread(f[:-4]+".png"),[1,86])
json.dump({"_":"Valeurs communes de l'interface (V4 a V6). Lues par Client/Ink (I.C, I.FONT) et Client/PageKit (K.spring).",
"couleurs":{"nuit":"#141A30","encre":"#17181C","encre douce":"#3A332D","ivoire":"#F3EAD8","lin":"#EEE4CE","porcelaine":"#F7F7F5","cinabre":"#E84B3C","indigo":"#2E427E","bleu du pinceau":"#4A66B8","lointain":"#6F8BD2","brume":"#C9D3F0","bois":"#6E4028"},
"regles":{"cinabre":"l'action ou le curseur, un seul par ecran, jamais un decor ni une erreur","nuit":"le fond de ce qui se lit sur le village","ivoire":"les mots et les signes sur la nuit"},
"polices":{"titres":"Lame (dessinee ici, docs/design/systeme/lame, Client/InkData)","lecture":"Inter, rbxassetid://12187365364","minimum":{"ordinateur":13,"telephone":11}},
"ressorts_ms":{"appui":90,"choix":170,"dessin du pinceau":260,"menu ouvre":340,"menu ferme":200,"camera vers lui":620,"camera retour":400,"objectif vient":340,"objectif part":240,"bulle vient":200,"bulle part":140},
"durees_s":{"nouvel objectif":5.2,"immobile avant de le revoir":7,"nom du lieu":4.2},
"cadres":{"ordinateur":[1600,900],"telephone":[844,390]},"cible_tactile_px":44},open(R+"jetons.json","w"),ensure_ascii=False,indent=1)
# one plate that shows it all
def tile(im,w,h,bg):
    im=im if im.shape[2]==4 else np.dstack([im,np.full(im.shape[:2],255,np.uint8)]);k=min(w/im.shape[1],h/im.shape[0])*.88;im=cv2.resize(im,None,fx=k,fy=k,interpolation=cv2.INTER_AREA);o=np.full((h,w,3),bg,np.uint8);y,x=(h-im.shape[0])//2,(w-im.shape[1])//2;a=im[...,3:]/255.;o[y:y+im.shape[0],x:x+im.shape[1]]=(im[...,:3]*a+o[y:y+im.shape[0],x:x+im.shape[1]]*(1-a)).astype(np.uint8);return o
import cairosvg
def svg(f,z): return cv2.imdecode(np.frombuffer(cairosvg.svg2png(url=f,output_width=z,output_height=z),np.uint8),-1)
L=(206,228,238);N=(48,26,20);rows=[]
ic=[tile(svg(f,120),100,100,L) for f in sorted(glob.glob(R+"icones/*.svg"))]
while len(ic)%20: ic.append(np.full((100,100,3),L,np.uint8))
rows+=[np.hstack(ic[i:i+20]) for i in range(0,len(ic),20)]
rows.append(np.hstack([tile(cv2.imread(R+f"illustrations/{n}.png",-1),400,360,L) for n in NM.values()]))
rows.append(np.hstack([tile(svg(f,400),2000//12 if i<11 else 2000-11*(2000//12),170,(160,204,240)) for i,f in enumerate(sorted(glob.glob("faces/*.svg")))]))
pt=[f for f in sorted(glob.glob(R+"portraits/*.png")) if not any(q in f for q in ("garde","victoire","genou"))]
rows.append(np.hstack([tile(cv2.imread(f,-1),2000//len(pt) if i<len(pt)-1 else 2000-(len(pt)-1)*(2000//len(pt)),180,N) for i,f in enumerate(pt)]))
rows.append(np.hstack([tile(cv2.imread(R+f"encres/{n}.png",-1),500,220,(126,66,46)) for n in ("trait-objectif","galet","cretes","coup-kunai")]))
cv2.imwrite(R+"planche.jpg",np.vstack(rows),[1,88])
# lighter: the game's captures under the mock-ups at 1600, quality 82
import re,base64
for f in glob.glob(R+"maquettes/*.svg"):
    s=open(f).read()
    def small(m):
        if len(m[1])<250000: return m[0]
        a=cv2.imdecode(np.frombuffer(base64.b64decode(m[1]),np.uint8),1);w=min(1600,a.shape[1])
        if w<a.shape[1]: a=cv2.resize(a,(w,round(a.shape[0]*w/a.shape[1])),interpolation=cv2.INTER_AREA)
        e=base64.b64encode(cv2.imencode(".jpg",a,[1,82])[1].tobytes()).decode();return "data:image/jpeg;base64,"+e if len(e)<len(m[1]) else m[0]
    open(f,"w").write(re.sub(r'data:image/jpeg;base64,([^"]*)',small,s))
