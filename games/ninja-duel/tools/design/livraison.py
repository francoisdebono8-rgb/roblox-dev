# (DESIGN 26/12) What each mock-up is made of, taken out of it: every image it holds, once, as a file of its own with its
# transparency (maquettes/elements/), and for each screen the list of its layers: which file, which module of the game draws
# the same thing, which words in which face and size (maquettes/ressources.json, RESSOURCES.md).
#   python3 tools/design/livraison.py          writes them        --check   fails if something is missing
# Not taken out: the fighters' faces and the figures of the techniques. They look like characters that are not ours: these
# places wait for fighters of our own (docs/design/systeme/TRANSMISSION.md, « à refaire »).
import base64,collections,glob,hashlib,html,json,os,re,sys
R=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))));S=R+"/docs/design/systeme/";D=S+"maquettes/a-integrer/";E=S+"maquettes/elements/"
NOT=re.compile(r"^(THE [A-Z ]+|le pouvoir : .*|le combattant choisi.*|ce qu'il ne sait pas encore)$")
VIEW=re.compile(r"village|terrain|duel|premier duel")
GAME=[(r"^The (Loudmouth|Hard Worker|Avenger)$","le vrai visage du maître, tel qu'il est dans le jeu : rien à dessiner"),(r"coup de pinceau",'Ink.draw : "stroke", ou "sp_<entrée>"'),(r"galet|anneau|teinte|grain|prete",'Ink.draw : "disc"'),(r"trait",'Ink.draw : "stroke" ; un filet : Ink.shape "ligne"'),(r"cretes",'Ink.draw : "ridges"'),(r"village peint",'Ink.draw : "village" (MiniMap:paint)'),
 (r"portrait|moi_",'la vraie tête du joueur, avec Ink.picture("face_<nom>")'),(r"^lui|dans sa garde",'le vrai corps, encré : FightBody (page de combat), PageActor (village)'),(r"son rival|celle qu|celui qu|voyou|garde",'le vrai corps de ce personnage : FightBody, PageActor'),
 (r"[Pp]orte",'Ink.draw : "map" ; la marque : Ink.shape "porte"'),(r"pieces",'Ink.draw : "shop"'),(r"cloche",'Ink.draw : "settings"'),(r"chakra",'Ink.picture("FlareFlame"), à teinter'),(r"l'encre tourne|elle revient",'dessiné par FightHud (recharge)'),(r"impact",'éclat de contact : ANIMATEUR'),(r"^retour",'Ink.sign : "way"'),(r"a jouer|coupe",'Ink.sign : "trophy", "strike"'),(r"ce qu'elle ouvre",'le signe de la technique : FightHud.SIGNS'),
 (r"^(ken|riku|sumi|jun|yuki|mimi|goro|nao|nobu|hana|pogo|wataru)$",'la tête du vrai personnage du village'),(r"Jacket|Gi$|Collar|Turtleneck|Tunic|le dessin",'la tenue portée : InkPictures, ou PageActor'),(r"ombre",'un Frame nuit, opacité de la fiche')]
def game(n,view):
    if view: return "le jeu lui-même, derrière la page (flou : BlurEffect)"
    return next((g for r,g in GAME if re.search(r,n)),"")
slug=lambda n:re.sub(r"-+","-",re.sub(r"[^a-z0-9]+","-",n.lower().translate(str.maketrans("éèêàâîôûç","eeeaaiouc")))).strip("-")[:34]
def run():
    M=json.load(open(D+"mesures.json"));seen={};files={};out=collections.OrderedDict();left=[]
    for f in sorted(glob.glob(D+"*.svg")):
        k=os.path.basename(f)[:-4];s=open(f,encoding="utf-8").read();L=[];hidden=[]
        for m in re.finditer(r'<image ([^>]*?)href="data:image/(png|jpeg);base64,([^"]+)"([^>]*)>',s):
            a=m[1]+m[4];n=html.unescape((re.search(r'id="([^"]*)"',a) or [0,"image"])[1]);view=bool(VIEW.search(n)) and m[2]=="jpeg"
            if NOT.match(n): hidden.append(n);continue
            b=base64.b64decode(m[3]);h=hashlib.md5(b).hexdigest()
            if view: L.append(dict(calque=n,fichier=None,jeu=game(n,True)));continue
            if h not in seen:
                name=f"{slug(n)}-{h[:4]}.{'png' if m[2]=='png' else 'jpg'}";seen[h]=name;files[name]=b
            q=lambda w:float((re.search(rf'\b{w}="([-\d.]+)"',a) or [0,0])[1])
            L.append(dict(calque=n,fichier="elements/"+seen[h],x=q("x"),y=q("y"),l=q("width"),h=q("height"),jeu=game(n,False)))
        words=[dict(mots=c["mots"],corps=c.get("corps"),graisse=c.get("graisse")) for c in M[k]["calques"] if c.get("mots")]
        out[k]=dict(cadre=M[k]["cadre"],images=L,textes=words,lame=sorted({c["calque"][5:] for c in M[k]["calques"] if c["calque"].startswith("Lame ")}));
        if hidden: out[k]["a_refaire"]=sorted(set(hidden));left.append(k)
    return out,files,left
if __name__=="__main__":
    out,files,left=run()
    if "--check" in sys.argv:
        bad=[n for n,b in files.items() if not os.path.exists(E+n) or open(E+n,"rb").read()!=b];old=[n for n in os.listdir(E) if n not in files]
        same=json.load(open(S+"maquettes/ressources.json"))==json.loads(json.dumps(out))
        print("elements",len(files),"missing",bad,"left over",old,"list up to date",same);sys.exit(bool(bad or old or not same))
    os.makedirs(E,exist_ok=True)
    for n in os.listdir(E):
        if n not in files: os.remove(E+n)
    for n,b in files.items(): open(E+n,"wb").write(b)
    json.dump(out,open(S+"maquettes/ressources.json","w"),ensure_ascii=False,indent=1)
    o=["# Les ressources de chaque écran","","Écrit par `python3 tools/design/livraison.py` : ne pas modifier à la main. Chaque image d'une maquette est un fichier à part dans [`maquettes/elements/`](maquettes/elements/), transparent quand c'est un PNG. Places exactes (ordinateur et téléphone) : `maquettes/ressources.json` et `maquettes/a-integrer/mesures.json`.","","La colonne « Dans le jeu » passe d'abord : quand le jeu sait déjà le dessiner, le fichier n'est qu'une référence. Aucun téléversement n'est nécessaire.",""]
    for k,v in out.items():
        if k.endswith("-telephone"): continue
        o+=[f"## `{k}`","",f"Sources : `maquettes/a-integrer/{k}.svg` (calques nommés, textes modifiables), `{k}-telephone.svg`, et leurs `.jpg`.",""]
        if v["images"]:
            o+=["| Calque | Fichier | Dans le jeu |","|---|---|---|"];done=set()
            for i in v["images"]:
                if (i["calque"],i["fichier"]) in done: continue
                done.add((i["calque"],i["fichier"]));o.append(f"| {i['calque']} | {'`'+i['fichier']+'`' if i['fichier'] else 'aucun'} | {i['jeu'] or 'à poser comme image'} |")
            o.append("")
        if v["lame"]: o.append("Lettrage découpé (`Ink.word`) : "+", ".join(v["lame"])+".")
        t=sorted({(w["corps"],w["graisse"]) for w in v["textes"] if w["corps"]},key=lambda p:-p[0]);o.append("Inter, corps et graisse : "+", ".join(f"{c:g} {g}" for c,g in t)+"." if t else "Aucun texte en Inter.")
        if v.get("a_refaire"): o.append("**Pas livré** (les maîtres du jeu restent tels quels) : "+", ".join(v["a_refaire"])+".")
        o.append("")
    open(S+"RESSOURCES.md","w").write("\n".join(o));print(len(files),"files",sum(map(len,files.values()))//1000,"k; to redo in",left)
