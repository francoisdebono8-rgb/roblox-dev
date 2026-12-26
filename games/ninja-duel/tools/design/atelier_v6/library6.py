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
NM=dict(duels="kunai",techniques="rouleau",dressing="tunique",map="la-porte",shop="pieces",settings="cloche")
for k,n in NM.items():
    png(f"own/{k}_b.png",R+f"illustrations/{n}.png")
    m=cv2.imread(f"ink/sp_{k}.png",0);Image.fromarray(np.dstack([np.full_like(m,255)]*3+[m]),"RGBA").save(R+f"encres/coup-{n}.png",optimize=True)
for k,n in dict(stroke="trait-objectif",disc="galet",ridges="cretes",panel="lavis-menu-A").items():
    m=cv2.imread(f"ink/{k}.png",0);Image.fromarray(np.dstack([np.full_like(m,255)]*3+[m]),"RGBA").save(R+f"encres/{n}.png",optimize=True)
for f in glob.glob("faces/*.svg"): shutil.copy(f,R+"visages/")
for f in glob.glob("port/*.png"):
    if "_ink" not in f: png(f,R+"portraits/"+os.path.basename(f),720,200)
Image.open("map.png").save(R+"carte/village-peint.png",optimize=True)
# what each technique does, drawn (in the game: Ink.draw "tech_<name>")
os.makedirs(R+"illustrations/techniques",exist_ok=True)
for n in ("phoenix_flower","great_fireball","wire_trap","chidori","curse_mark"): png(f"pow/{n}.png",R+f"illustrations/techniques/{n}.png",640,200)
# the auras drawn on linen (in the game: Ink.picture("<the look's id>"), Client/InkAura), and the people of the V8 screens
for d in ("auras","personnages"): os.makedirs(R+"illustrations/"+d,exist_ok=True)
AUR=("AuraNone","AuraEmber","AuraStorm","AuraLegend","AuraSakura","AuraInk","AuraFireflies","AuraFrost","AuraThunder","AuraShadow")
for n in AUR: png(f"au/{n}.png",R+f"illustrations/auras/{n}.png",640,200)
for n in ("Ember","Storm","Legend","Sakura","Ink","Fireflies","Frost","Thunder","Shadow","Chakra"): png(f"au/fx_{n}.png",R+f"illustrations/auras/fond-{n}.png",640,200) # (without him: Client/InkFlare)
for f in glob.glob("cast/*.png"):
    if "_ink" not in f: png(f,R+"illustrations/personnages/"+os.path.basename(f),640,200)
# two folders, so that nobody takes one for the other: what is still to be put in the game, and what is in it (there, the game is the reference)
TODO=("combat","combat-impact","dojo","progression","passage-de-rang","combattants","affiche","victoire","defaite");DONE=("menu-A","menu-B","hud-")
for d in ("a-integrer","integrees"): os.makedirs(R+"maquettes/"+d,exist_ok=True)
files=[]
for f in sorted(glob.glob("maq/*.svg"))+sorted(glob.glob("maq8/*.svg")):
    n=os.path.basename(f)[:-4];d="integrees" if n.startswith(DONE) else "a-integrer";shutil.copy(f,R+f"maquettes/{d}/");cv2.imwrite(R+f"maquettes/{d}/{n}.jpg",cv2.imread(f[:-4]+".png"),[1,88])
    if d=="a-integrer": files.append(f)
# the measures of every layer of what is to be integrated, read in the browser that drew the picture: nothing to guess from an image
from playwright.sync_api import sync_playwright
JS="""()=>{const S=document.querySelector('svg'),o=[];S.querySelectorAll('g[id],path[id],image[id],rect[id],text').forEach(e=>{if(e.closest('defs')||e.parentNode===S)return;const b=e.getBoundingClientRect(),q=[];if(b.width<1||b.height<1)return;let p=e.parentNode;while(p&&p.parentNode!==S&&p!==S){if(p.id)q.unshift(p.id);p=p.parentNode}
let op=1,n=e;while(n&&n!==S){op*=parseFloat(n.getAttribute('opacity')||1);n=n.parentNode}
const m=e.getScreenCTM(),a=Math.round(Math.atan2(m.b,m.a)*1800/Math.PI)/10,r={calque:e.id||'texte',dans:q.join(' / ')||undefined,genre:e.tagName,x:+b.x.toFixed(1),y:+b.y.toFixed(1),l:+b.width.toFixed(1),h:+b.height.toFixed(1)};if(a)r.angle=a;if(op<1)r.opacite=+op.toFixed(2);if(e.tagName!=='g'&&e.tagName!=='image')r.couleur=e.getAttribute('fill');if(e.tagName==='text'){r.mots=e.textContent;r.corps=+e.getAttribute('font-size');r.graisse=+e.getAttribute('font-weight');r.cale={start:'gauche',middle:'milieu',end:'droite'}[e.getAttribute('text-anchor')]}o.push(r)});return o}"""
M={}
with sync_playwright() as p:
    b=p.chromium.launch();g=b.new_page()
    for f_ in files:
        n=os.path.basename(f_)[:-4];t=open(f_).read();w,h=[int(v) for v in __import__("re").search(r'width="(\d+)" height="(\d+)"',t).groups()];g.set_viewport_size(dict(width=w,height=h));g.set_content(f'<body style="margin:0">{t}</body>');M[n]=dict(cadre=[w,h],calques=g.evaluate(JS))
    b.close()
with open(R+"maquettes/a-integrer/mesures.json","w") as f: f.write("{\n"+",\n".join(f'"{n}":{{"cadre":{json.dumps(v["cadre"])},"calques":[\n'+",\n".join(json.dumps(c,ensure_ascii=False) for c in v["calques"])+"\n]}" for n,v in M.items())+"\n}\n")
print("measures",{n:len(v["calques"]) for n,v in M.items()})
json.dump({"_":"Valeurs communes de l'interface (V4 a V8). Lues par Client/Ink (I.C, I.FONT) et Client/PageKit (K.spring).",
"couleurs":{"nuit":"#141A30","encre":"#17181C","encre douce":"#3A332D","ivoire":"#F3EAD8","lin":"#EEE4CE","porcelaine":"#F7F7F5","cinabre":"#E84B3C","indigo":"#2E427E","bleu du pinceau":"#4A66B8","lointain":"#6F8BD2","brume":"#C9D3F0","bois":"#6E4028"},
"regles":{"cinabre":"l'action ou le curseur, un seul par ecran, jamais un decor ni une erreur","nuit":"le fond de ce qui se lit sur le village","ivoire":"les mots et les signes sur la nuit"},
"polices":{"titres":"Lame (dessinee ici, docs/design/systeme/lame, Client/InkData)","lecture":"Inter, rbxassetid://12187365364","minimum":{"ordinateur":13,"telephone":13},"pictogramme minimum":20},
"ressorts_ms":{"appui":90,"choix":180,"dessin du pinceau":280,"menu ouvre":340,"menu ferme":240,"vestiaire arrive":360,"rayon change":220,"camera vers lui":620,"camera retour":400,"objectif vient":340,"objectif part":240,"bulle vient":200,"bulle part":140},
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
rows.append(np.hstack([tile(cv2.imread(R+f"illustrations/{n}.png",-1),2000//6 if i<5 else 2000-5*(2000//6),320,L) for i,n in enumerate(NM.values())]));rows.append(np.hstack([tile(cv2.imread(f,-1),400,360,L) for f in sorted(glob.glob(R+"illustrations/techniques/*.png"))]))
rows+=[np.hstack([tile(cv2.imread(R+f"illustrations/auras/{n}.png",-1),200,300,L) for n in AUR])]
rows.append(np.hstack([tile(svg(f,400),2000//12 if i<11 else 2000-11*(2000//12),170,(160,204,240)) for i,f in enumerate(sorted(glob.glob("faces/*.svg")))]))
pt=[f for f in sorted(glob.glob(R+"portraits/*.png")) if not any(q in f for q in ("garde","victoire","genou"))]
rows.append(np.hstack([tile(cv2.imread(f,-1),2000//len(pt) if i<len(pt)-1 else 2000-(len(pt)-1)*(2000//len(pt)),180,N) for i,f in enumerate(pt)]))
rows.append(np.hstack([tile(cv2.imread(R+f"encres/{n}.png",-1),500,220,(126,66,46)) for n in ("trait-objectif","galet","cretes","coup-kunai")]))
cv2.imwrite(R+"planche.jpg",np.vstack(rows),[1,88])
# lighter: the game's captures under the mock-ups at 1600, quality 82
import re,base64
for f in glob.glob(R+"maquettes/*/*.svg"):
    s=open(f).read()
    def small(m):
        if len(m[1])<250000: return m[0]
        a=cv2.imdecode(np.frombuffer(base64.b64decode(m[1]),np.uint8),1);w=min(1600,a.shape[1])
        if w<a.shape[1]: a=cv2.resize(a,(w,round(a.shape[0]*w/a.shape[1])),interpolation=cv2.INTER_AREA)
        e=base64.b64encode(cv2.imencode(".jpg",a,[1,82])[1].tobytes()).decode();return "data:image/jpeg;base64,"+e if len(e)<len(m[1]) else m[0]
    open(f,"w").write(re.sub(r'data:image/jpeg;base64,([^"]*)',small,s))
