import sys
from v4 import *
import v4
TIM=[("Appui",90),("Choix",170),("Rayon",230),("Caméra",420)]
def cell(x,y,w,n,t,d):
    h=w*9/16;return img(n,x,y,w,h,"","cover")+tx(x,y+h+14,t,17,700)+tx(x,y+h+38,d,14.5,450,GRA,f"white-space:normal;width:{w}px;line-height:1.4")
def board(i,ti,sub,C):
    o=tx(60,42,ti,40,800,css="font-family:Manrope;letter-spacing:-.04em;line-height:1.1")+tx(60,96,sub,16,450,GRA)
    cols=3 if len(C)>4 else 2;w=400 if cols==3 else 500;gx=w+34;gy=384 if cols==2 else 370
    for k,(n,t,d) in enumerate(C): o+=cell(60+(k%cols)*gx,148+(k//cols)*(gy),w,n,t,d)
    X=60+cols*gx+(6 if cols==3 else 30);o+=tx(X,146,"Durées",17,700)
    f=.33 if cols==3 else .85
    for k,(a,ms) in enumerate(TIM): y=184+k*58;o+=tx(X,y,a,14.5,500)+tx(X,y+24,f"{ms} ms",14.5,600)+at(X+64,y+28,f'<div style="width:{ms*f:.0f}px;height:10px;background:{INK};border-radius:2px"></div>')
    o+=tx(X,440,"Règles",17,700)+tx(X,470,"Chaque geste peut être coupé par le suivant : il repart de la position et de la vitesse où il est.<br><br>Tout ralentit seul, sans rebond.<br><br>Rien ne se charge à l’écran : la pièce et les vêtements sont déjà là.",14.5,450,GRA,f"white-space:normal;width:{1560-X:.0f}px;line-height:1.5")
    return scr(i,o)
def shrink(src,dst): a=cv2.imread(src);cv2.imwrite("w/"+dst,cv2.resize(a,(1000,563),interpolation=cv2.INTER_AREA),[1,88])
def variants():
    V=[D1(sel=4,him="h_gi_collar_7.png",w="Back to basics.",name="V1a"),D1(red=True,him="h_jacketred_sleeve_7.png",w="Even faster in red.",name="V1b"),D1(True,sel=3,him="h_pose_sky_3.png",w="To the top!",name="V1c"),D1(sel=0,him="h_tunic_rest_calm.png",w="",name="V1d"),
       D2(sel="turtle",w="Warm. Very warm.",name="V2a"),D2(red=True,him="h_jacketred_sleeve_7.png",w="Even faster in red.",name="V2b"),D2(sel="haori",w="Feels like wind.",name="V2c"),D2(him="h_jacket_joy_7.png",w="Mine now!",name="V2d")]
    open("v4.html","w").write(html("".join(V)));v4.shots()
    for k in ("V1a","V1b","V1c","V1d","V2a","V2b","V2c","V2d"): shrink(f"out/{k}.png",k+".jpg")
def boards():
    B=[board("D1 interactions","D1, les gestes","Le trait est le curseur : il remplace la ligne d’encre sous le vêtement choisi.",[("V1a.jpg","Choisir","Le trait glisse le long de la ligne. Le vêtement avance d’un pas, il ajuste son col."),("V1b.jpg","Changer la teinte","Il lève le bras et regarde sa manche."),("V1c.jpg","Essayer une pose","Les dessins se tiennent sur la même ligne, il la joue en entier."),("V1d.jpg","Revenir à sa tenue","Plus de prix : le bouton dit « Wear ». Pas de bulle, il ne parle pas à chaque fois.")]),
       board("D2 interactions","D2, les gestes","La couleur du vêtement devient celle de l’écran, le titre est tranché à chaque choix.",[("V2a.jpg","Choisir","Le panneau s’ouvre, la bande prend la couleur, la vignette dessinée claque puis se range."),("V2b.jpg","Changer la teinte","L’orange passe au cramoisi d’un seul coup de lame. Il regarde sa manche."),("V2c.jpg","Passer d’un vêtement à l’autre","Les deux moitiés du titre glissent en sens contraire et laissent passer le suivant."),("V2d.jpg","Acheter","Il lève le poing. Le trait rouge traverse l’écran puis revient.")]),
       board("D3 interactions","D3, les gestes","La boutique répond : le rideau, la tringle, le tissu. Le trait rouge porte le prix et suit la main.",[(f"g{i}.jpg",a,b) for i,(a,b) in enumerate([("Choisir","Le vêtement vient devant et tourne vers lui, les autres se serrent. Le trait s’étire."),("Il l’essaie","Le tissu passe sur lui d’un coup, puis il ajuste son col. Il parle parfois."),("Changer la teinte","On touche un rouleau de tissu. Il regarde sa manche."),("Changer de rayon","Le pan du rideau tombe, le courant d’air passe sur les autres. Pour les cheveux, la caméra s’approche."),("Essayer une pose","Les poses sont peintes sur des bandes de lin. Il la joue en entier."),("Acheter","Le trait traverse la boutique, puis revient plus léger. Il est content.")])])]
    open("v4.html","w").write(html("".join(B)));v4.shots()
def bare():
    v4.BARE=True;V=[D1(name="B1"),D2(name="B2"),D3(name="B3")];v4.BARE=False
    open("v4.html","w").write(html("".join(V)));v4.shots()
    for k in ("B1","B2","B3"): shrink(f"out/{k}.png",k+".jpg")
def test():
    o=tx(60,42,"Sans logo et sans personnage",40,800,css="font-family:Manrope;letter-spacing:-.04em;line-height:1.1")+tx(60,96,"Est-ce qu’on reconnaît encore Ninja Duel ? Ce qui reste dans chaque version.",16,450,GRA)
    for i,(k,t,d) in enumerate((("B1.jpg","D1","L’encre et le trait rouge sur le mur de l’atelier. C’est reconnaissable, mais discret : c’est la version qui repose le plus sur la pièce."),("B2.jpg","D2","La coupe : titre, panneaux et bandes tranchés par la même lame. Fort, mais plus proche d’autres jeux d’anime."),("B3.jpg","D3","Le rideau, la tringle, les rouleaux de tissu et le trait qui porte le prix. Aucun élément ne vient d’une bibliothèque : c’est la boutique elle-même."))):
        o+=cell(60+i*500,180,480,k,t,d)
    return scr("Test sans logo ni personnage",o).replace("class=\"screen\"","class=\"screen\" style=\"height:580px\"")
def language():
    H=lambda x,y,t:tx(x,y,t,17,700)
    o=tx(60,42,"Le langage de Ninja Duel, V4",40,800,css="font-family:Manrope;letter-spacing:-.04em;line-height:1.1")
    o+=H(60,118,"Lame, notre alphabet")+tx(60,142,"Titres et moments forts seulement. Manrope pour les noms, Inter pour le reste.",14.5,450,GRA)
    y=172
    for t in ("ABCDEFGHIJKLM","NOPQRSTUVWXYZ","0123456789!?"): o+=at(56,y,lame(t,46,INK,False)[0]);y+=62
    o+=H(60,392,"La coupe")+tx(60,416,"Un seul coup de lame, le bas glisse. Au choix, les moitiés se quittent et se retrouvent.",14.5,450,GRA)
    o+=at(56,446,lame("Track jacket",74,INK)[0])
    o+=H(60,580,"Le trait")+tx(60,604,"Un seul rouge à l’écran, toujours. Curseur, soulignement, bouton, achat.",14.5,450,GRA)
    o+=at(60,640,stroke_(180,18,3))+at(280,626,stroke_(260,60,6))+at(312,640,f'<div style="display:flex;gap:12px;align-items:center;font-size:17px;font-weight:700;color:#fff;height:32px"><span>Wear</span></div>')+at(60,712,stroke_(640,130,6))+at(210,740,lame("Yours",62,POR)[0])
    X=860;o+=H(X,118,"Icônes")+tx(X,142,"Une forme pleine, ses détails creusés, un coup de lame au même angle que les titres.",14.5,450,GRA)
    for i,k in enumerate(IC): o+=at(X+(i%9)*74,176+(i//9)*66,ic(k,44,INK))
    o+=H(X,392,"L’emblème, la Porte")+tx(X,416,"Encre, clair, sceau, bois. Teint sur le rideau quand la boutique est fermée.",14.5,450,GRA)
    for i,(c,b) in enumerate(((INK,None),(POR,INK),(POR,"#A8372B"),("#5A3420","#D9B48A"),(POR,"#2E427E"))): o+=at(X+i*104,448,mark(84,c,None,b))
    o+=H(X,580,"Surface")+tx(X,604,"Deux côtés qui s’écartent, le dessus en vague lente. Remplace le rectangle arrondi.",14.5,450,GRA)+at(X,636,gate(250,72,INK,.05,.05,8))+at(X+280,636,gate(120,120,"#fff",.06,.04,8))+at(X+430,646,gate(56,56,"#fff",.07,.05,6))
    o+=H(X,762,"Couleurs")
    for i,(n,c) in enumerate((("Porcelaine",POR),("Encre",INK),("Cinabre",RED),("Indigo","#2E427E"),("Bois","#6E4028"))): o+=dot(X+i*92,794,c,False,40)+tx(X-6+i*92,842,n,13,500,GRA,"width:80px")
    for i,(k,n,p) in enumerate(TOPS): o+=dot(X+480+i*38,798,FIELD[k],False,30)
    o+=tx(X+480,842,"Par vêtement",13,500,GRA)
    return scr("Langage V4",o).replace("class=\"screen\"","class=\"screen\" style=\"background:#ECEAE4\"")
def sheets():
    open("v4.html","w").write(html(language()+test()));v4.shots()
if __name__=="__main__":
    for k in sys.argv[1:]: globals()[k]()
