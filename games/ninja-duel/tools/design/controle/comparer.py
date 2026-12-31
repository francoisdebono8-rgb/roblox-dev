#!/usr/bin/env python3
"""Le contrôle d'un écran intégré contre sa maquette (DESIGN 26/12, V8). La méthode : docs/design/systeme/CONTROLE.md

  Sans Studio, avec le vrai code du jeu (tools/ui/dessine.py) :
    python3 tools/design/controle/comparer.py combat combat@1600x900
    python3 tools/design/controle/comparer.py combat-telephone combat@844x390t
  Avec Studio (une capture et le relevé de tools/design/controle/releve.luau) :
    python3 tools/design/controle/comparer.py duels --image capture.png --releve releve.json

Il écrit /tmp/controle/<maquette>.jpg (la maquette, le jeu, les deux l'un sur l'autre, ce qui diffère) et
/tmp/controle/<maquette>.txt : chaque mot de la maquette, retrouvé ou non, à sa place, à sa taille et dans sa
couleur ; puis les mots du jeu dans une ancienne police ou trop petits. Il sort en 1 s'il reste un écart à traiter.
Un chiffre ou un nom qui change d'une partie à l'autre (retrouvé à sa place, avec d'autres mots) est dit, pas compté.
Besoin : pip install opencv-python numpy (et skia-python, fonttools, brotli pour la voie sans Studio)."""
import re,argparse,json,re,subprocess,sys
from pathlib import Path
import cv2,numpy as np
ROOT=Path(__file__).resolve().parents[3];MAQ=ROOT/"docs/design/systeme/maquettes/a-integrer";OUT=Path("/tmp/controle")
# ce qui est permis : la place (part de la hauteur de l'écran), la taille d'une lettre, la couleur (0 à 441), les mots les plus petits (px)
PLACE,TAILLE,COULEUR,PETIT=.022,.14,40,13
LIGNE=1.21 # un TextSize de Roblox est la hauteur de la ligne ; un corps d'Inter s'y multiplie par 1,21
def rgb(h):
    h=h.lstrip("#");h=h if len(h)==6 else "".join(c*2 for c in h);return np.array([int(h[i:i+2],16) for i in (0,2,4)],float)
norm=lambda t:re.sub(r"[^a-z0-9]+","",t.lower())
def du_jeu(scene):
    """le vrai code du jeu, dessiné : l'image et ses mots"""
    OUT.mkdir(exist_ok=True);png=OUT/"jeu.png";r=subprocess.run([sys.executable,"tools/ui/dessine.py",scene,"--sortie",str(png)],cwd=ROOT,capture_output=True,text=True)
    if r.returncode: sys.exit("tools/ui/dessine.py : "+(r.stderr or r.stdout)[-900:])
    name,_,taille=scene.partition("@");j=json.loads(Path(f"/tmp/nd-ui-{name}-{taille or '1292x860'}.json").read_text());o=[]
    def tourne(x,y,T_):
        for cx,cy,a in reversed(T_): c,s_=np.cos(np.radians(a)),np.sin(np.radians(a));x,y=cx+(x-cx)*c-(y-cy)*s_,cy+(x-cx)*s_+(y-cy)*c
        return x,y
    def walk(n,vu,T_=()):
        if n.get("rot"): T_=(*T_,(n["x"]+n["w"]/2,n["y"]+n["h"]/2,n["rot"]))
        vu=vu*(1-n.get("trou",0)) if isinstance(n.get("trou",0),(int,float)) else vu;t=n.get("text")
        if t and t["a"]>.05 and "".join(t["lines"]).strip():
            x,w=n["x"]+t["l"],n["w"]-t["l"]-t["r"];m=t["w"];x+={"Left":0,"Center":(w-m)/2,"Right":w-m}[t["ax"]]
            y,h=n["y"]+t["t"],n["h"]-t["t"]-t["b"];e=t["h"];y+={"Top":0,"Center":(h-e)/2,"Bottom":h-e}[t["ay"]]
            cx,cy=tourne(x+m/2,y+e/2,T_);x,y=cx-m/2,cy-e/2 # (penché avec ce qui le porte)
            o.append(dict(mots=" ".join(t["lines"]),x=x,y=y,l=m,h=e,corps=t["size"]/(LIGNE if t["font"].startswith("inter") else 1.),couleur=t["c"],police=t["font"]))
        for k in n.get("kids",[]): walk(k,vu,T_)
    for s in j["screens"]: walk(s,1)
    return cv2.imread(str(png)),o,(j["w"],j["h"])
def du_studio(image,releve):
    j=json.loads(Path(releve).read_text());o=[dict(t,corps=t["corps"]/(LIGNE if "12187365364" in t["police"] else 1.),police="inter" if "12187365364" in t["police"] else t["police"]) for t in j["mots"]]
    return cv2.imread(image),o,(j["w"],j["h"])
def ancre(t,cale,W):
    """un point qui ne dépend pas de la longueur du mot, et de quel bord il est tenu"""
    x=t["x"]+{"gauche":0,"milieu":t["l"]/2,"droite":t["l"]}[cale];return x,t["y"]+t["h"]/2
def main():
    a=argparse.ArgumentParser();a.add_argument("maquette");a.add_argument("scene",nargs="?");a.add_argument("--image");a.add_argument("--releve");a=a.parse_args()
    M=json.loads((MAQ/"mesures.json").read_text()).get(a.maquette)
    if not M: sys.exit("maquette inconnue : "+a.maquette)
    im,T,(W,H)=du_jeu(a.scene) if a.scene else du_studio(a.image,a.releve);w0,h0=M["cadre"];k=H/h0
    def attendu(t):
        x,y=ancre(t,t.get("cale","gauche"),w0) # tenu par le bord le plus proche, ou par le milieu
        return (W-(w0-x)*k if x>w0*.62 else x*k if x<w0*.38 else W/2+(x-w0/2)*k),y*k
    libre=list(range(len(T)));L=[];mots=[c for c in M["calques"] if c["genre"]=="text" and c.get("mots")]
    def ecart(c,i):
        x,y=attendu(c);u,v=ancre(T[i],c.get("cale","gauche"),W);return float(np.hypot(u-x,v-y))/H
    # les mêmes mots d'abord, puis d'autres mots à la même place (un nom, un chiffre)
    paire={}
    for egal in (True,False):
        q=sorted((ecart(c,i),n,i) for n,c in enumerate(mots) if n not in paire for i in libre if (norm(T[i]["mots"])==norm(c["mots"]))==egal)
        for d,n,i in q:
            if n in paire or i not in libre or (not egal and d>PLACE*1.4): continue
            paire[n]=(i,d,egal);libre.remove(i)
    faute=0;marque=[]
    J=json.loads((Path(__file__).parent/"accords.json").read_text());accord={norm(k):v for m_ in (a.maquette.replace("-telephone",""),a.maquette) for k,v in J.get(m_,{}).items()}
    for n,c in enumerate(mots):
        x,y=attendu(c)
        if n not in paire and norm(c['mots']) in accord: L.append(f"accordé   « {c['mots']} » absent : {accord[norm(c['mots'])]}");continue
        if n not in paire: L.append(f"ABSENT    « {c['mots']} » attendu vers {x:.0f},{y:.0f}");faute+=1;marque.append((x,y,(60,76,232)));continue
        i,d,egal=paire[n];t=T[i];s=[]
        if d>PLACE: u,v=ancre(t,c.get("cale","gauche"),W);s.append(f"place : {u-x:+.0f},{v-y:+.0f} px")
        r=t["corps"]/(c["corps"]*k)
        if abs(r-1)>TAILLE and not t["corps"]<=PETIT*1.05: s.append(f"taille : {t['corps']:.0f} px au lieu de {c['corps']*k:.0f}")
        g=float(np.linalg.norm(np.array(t["couleur"],float)-rgb(c["couleur"]))) if re.fullmatch("#([0-9a-fA-F]{3}){1,2}",c.get("couleur") or "") else 0
        if g>COULEUR: s.append("couleur : #%02X%02X%02X au lieu de %s"%(*[int(v) for v in t["couleur"]],c["couleur"]))
        # (31/12) tout ce qui est en haut se range après les boutons de Roblox : d'un bloc, vers la droite ou d'une ligne vers le bas. La lettre de la touche : « Enter »
        if s and len(s)==1 and s[0].startswith("place") and c.get('y',y)<.2*H and re.search(r"\+(9\d|1[01]\d|207),-?\+?-?[0-7] px",s[0]): L.append(f"accordé   « {c['mots']} » "+s[0]+" : après les boutons de Roblox");continue
        if s and c['mots']=="A" and len(s)==1 and s[0].startswith("taille"): L.append("accordé   « A » : la touche porte son nom, plus petite");continue
        if s and norm(c['mots']) in accord: L.append(f"accordé   « {c['mots']} » "+" ; ".join(s)+" : "+accord[norm(c['mots'])])
        elif s: faute+=1;marque.append((x,y,(40,160,240)));L.append(f"ÉCART     « {c['mots']} » "+" ; ".join(s))
        elif not egal: L.append(f"autre mot « {c['mots']} » est « {t['mots']} », à sa place")
    for i,t in enumerate(T):
        s=[]
        if t["police"] not in ("inter","interhalf","interbody"): s.append("ancienne police ("+t["police"]+")")
        if t["corps"]*(LIGNE if t["police"].startswith("inter") else 1)<PETIT-.5: s.append(f"trop petit ({t['corps']:.1f} px)")
        if s: faute+=1;L.append(f"À REVOIR  « {t['mots'][:50]} » "+", ".join(s)+f", en {t['x']:.0f},{t['y']:.0f}");marque.append((t["x"]+t["l"]/2,t["y"]+t["h"]/2,(200,60,200)))
    sur=[T[i]["mots"][:40] for i in libre]
    # les images : la maquette amenée à la hauteur du jeu, ses deux côtés tenus aux bords
    m=cv2.imread(str(MAQ/f"{a.maquette}.jpg"));m=cv2.resize(m,(int(round(m.shape[1]*H/m.shape[0])),H),interpolation=cv2.INTER_AREA);im=cv2.resize(im,(W,H),interpolation=cv2.INTER_AREA)
    if m.shape[1]!=W: c=W//2;m=np.hstack([m[:,:c],m[:,-(W-c):]]) if m.shape[1]>=W else cv2.copyMakeBorder(m,0,0,(W-m.shape[1])//2,W-m.shape[1]-(W-m.shape[1])//2,cv2.BORDER_REPLICATE)
    d=cv2.GaussianBlur(cv2.absdiff(m,im),(0,0),3).max(2);v=(im*.35+150).astype(np.uint8);v[d>38]=(v[d>38]*.35+np.array([60,76,232])*.65).astype(np.uint8);mi=cv2.addWeighted(m,.5,im,.5,0)
    for x,y,c in marque: cv2.circle(mi,(int(x),int(y)),int(H*.022),c,max(2,H//300),cv2.LINE_AA)
    def titre(i,t): o=cv2.copyMakeBorder(i,34,0,0,0,cv2.BORDER_CONSTANT,value=(48,26,20));cv2.putText(o,t,(12,24),cv2.FONT_HERSHEY_SIMPLEX,.7,(216,234,243),2,cv2.LINE_AA);return o
    OUT.mkdir(exist_ok=True);cv2.imwrite(str(OUT/f"{a.maquette}.jpg"),np.vstack([np.hstack([titre(m,"la maquette"),titre(im,"le jeu")]),np.hstack([titre(mi,"l'un sur l'autre, les ecarts cercles"),titre(v,"ce qui differe (le decor compte aussi)")])]),[1,86])
    n=len(mots);bon=n-sum(l.startswith(("ABSENT","ÉCART")) for l in L);tete=f"{a.maquette} ({W} x {H}) : {bon} mots sur {n} conformes, {faute} point(s) à traiter"
    txt="\n".join([tete,*sorted(L,key=lambda l:"AÉÀa".index(l[0])),*(["en plus dans le jeu : "+" | ".join(sur)] if sur else [])])+"\n";(OUT/f"{a.maquette}.txt").write_text(txt);print(txt);sys.exit(1 if faute else 0)
if __name__=="__main__": main()
