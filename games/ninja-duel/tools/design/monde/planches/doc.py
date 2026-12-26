import html,sys
e=html.escape
L="https://www.mlit.go.jp/tagengo-db/common/"
CSS="""@font-face{font-family:I;src:url(file:///usr/share/fonts/opentype/inter/Inter-Regular.otf);font-weight:400}
@font-face{font-family:I;src:url(file:///usr/share/fonts/opentype/inter/Inter-SemiBold.otf);font-weight:600}
@font-face{font-family:I;src:url(file:///usr/share/fonts/opentype/inter/Inter-Bold.otf);font-weight:700}
@page{size:1600px 900px;margin:0}*{box-sizing:border-box;margin:0}body{font-family:I;background:#141a30;color:#f0e6d0;-webkit-print-color-adjust:exact}
.p{width:1600px;height:900px;padding:34px 44px;position:relative;overflow:hidden;page-break-after:always;background:#141a30}
h1{font-size:40px;letter-spacing:-.6px;line-height:1.1}.s{font-size:20px;color:#b9c3e6;margin:6px 0 18px;line-height:1.35;max-width:1400px}
.i{position:relative;line-height:0;overflow:hidden;background:#0b0f1e}.i img{width:100%;height:100%;object-fit:cover}
.i u{position:absolute;left:0;bottom:0;text-decoration:none;font-size:17px;font-weight:700;line-height:1;padding:8px 14px;background:#141a30;color:#b9c3e6}.i u.a{background:#f0e6d0;color:#192932}
.i b{position:absolute;right:0;bottom:0;font-size:17px;line-height:1;padding:8px 14px;background:#e84a3b;color:#fff}
.r{display:flex;gap:26px}.c{flex:1;display:flex;flex-direction:column;gap:12px}
.f{width:556px;font-size:18px;line-height:1.4}.f h2{font-size:26px;line-height:1.25;margin-bottom:14px}.f p{margin:9px 0}.f p b{color:#edb95c;font-weight:700}
.w{display:flex;gap:8px;margin:0 0 12px}.w div{flex:1;font-size:13px;line-height:1.25;color:#cdd4ee}.w i{display:block;height:44px;margin-bottom:5px}
.k{font-size:15px;color:#9fb0e8;line-height:1.45;margin-top:12px}a{color:#9fc0ff}
.n{font-size:18px;line-height:1.4;color:#e4dcca}.n b{color:#fff}.pg{position:absolute;right:44px;bottom:14px;font-size:14px;color:#6f7cb0}
table{border-collapse:collapse;font-size:18px;width:100%}td,th{text-align:left;padding:9px 14px 9px 0;vertical-align:top;border-bottom:1px solid #2b3563}th{color:#b9c3e6;font-weight:600}"""
P=[]
def im(n,h,t=None,new=False,bad=None,w=None,pos=None): return f'<div class="i" style="height:{h}px;{f"width:{w}px;flex:none;" if w else ""}"><img src="i/{n}.jpg"{f" style=object-position:{pos}" if pos else ""}>{f"<u class={chr(97) if new else chr(98)}>{e(t)}</u>" if t else ""}{f"<b>{e(bad)}</b>" if bad else ""}</div>'
def page(t,s,b): P.append(f'<div class=p><h1>{e(t)}</h1><div class=s>{e(s)}</div>{b}<div class=pg>{len(P)+1}</div></div>')
def duo(v,h=356): return im("AV_"+v,h,"Aujourd'hui")+im("AP_"+v,h,"Proposition",True)
def fiche(ph,W,R,refs): return f'<div class=f><h2>{e(ph)}</h2><div class=w>'+"".join(f'<div><i style="background:{c}"></i>{e(n)}<br>{c}</div>' for c,n in W)+'</div>'+"".join(f"<p><b>{e(a)}\u00a0:</b> {e(b)}</p>" for a,b in R)+'<div class=k>Références : '+", ".join(f'<a href="{u}">{e(n)}</a>' for n,u in refs)+'</div></div>'
def quartier(t,s,v,*a): page(t,s,f'<div class=r><div class=c>{duo(v)}</div>{fiche(*a)}</div>')
def trois(t,s,V,h=300): page(t,s,'<div class=r>'+"".join(f'<div class=c>{duo(v,h)}<div class=n><b>{e(n)}.</b> {e(x)}</div></div>' for v,n,x in V)+'</div>')
# 1
P.append(f'<div class=p style="padding:0"><div style="position:absolute;inset:0 0 450px 0">{im("AV_F_depart",450,"Aujourd’hui",pos="50% 62%")}</div><div style="position:absolute;inset:450px 0 0 0">{im("AP_F_depart",450,None,True,pos="50% 62%")}</div><div style="position:absolute;left:0;top:362px;background:#141a30;padding:26px 60px 24px 44px"><h1 style="font-size:58px">Le monde de Ninja Duel</h1><div class=s style="margin:8px 0 0;font-size:22px">Direction artistique, 27 décembre. En haut le jeu, en bas la proposition.<br>Vraies captures du jeu, même lumière, dans une place d’essai. Rien n’est dans le jeu.</div></div></div>')
# 2
page("Deux lieux de duel sont cassés, à régler avant le décor","La carte a changé le 24 et le 25 décembre, les places de combat datent du 23. À faire par DEV, avant que tu joues.",
 f'<div class=r><div class=c>{im("d_HospitalRoof",330,"Le toit de l’hôpital, vu par le joueur",False)}{im("AV_hopital_toit",300,"La vraie terrasse, 25 mètres plus haut",True)}</div><div class=c>{im("d_Plaza",330,"Le grand carrefour, vu par le joueur",False)}<div class=n><p><b>Le toit de l’hôpital.</b> L’hôpital a été reconstruit, le combat se passe maintenant à l’intérieur, dans un vide blanc sous la toiture. Le maître qui devait y attendre est enfermé dans les murs, personne ne peut le rencontrer. La nouvelle terrasse a une zone libre d’environ 42 unités de large, entre le dôme et la tour de l’escalier : la même taille que l’ancienne place.</p><p style="margin-top:12px"><b>Le grand carrefour.</b> L’arbre du marché est planté exactement entre les deux combattants, avec son muret et huit échoppes autour. Soit le combat se décale sur les pavés au sud de l’arbre, soit l’arbre bouge. Je conseille de déplacer le combat : l’arbre donne un centre au village.</p></div></div></div>'.replace("25 mètres plus haut","un étage plus haut"))
# 3-4 forest
trois("La forêt, la première image du jeu","C’est la zone témoin : je l’ai transformée en entier dans la place d’essai, sans toucher à la lumière.",[
 ("F_retour","Quand on se retourne","L’écorce a du relief, les mousses et les lianes accrochent la lumière. Les parties presque noires passent de 47 % à 8 % de l’image."),
 ("F_sol","À hauteur du sol","Fougères, herbes, rochers arrondis, lanternes de pierre. Le chemin est usé au milieu et mangé par l’herbe."),
 ("F_haut","Depuis les branches","Les boules vertes deviennent de vrais feuillages, posés sur des branches. La clairière du bandit se voit d’en haut.")])
quartier("La forêt, la fiche","Le camp du bandit dit qu’il vit là avant même qu’il parle.","F_bandit","Un lieu ancien, qu’on traverse avec un peu de respect",
 [("#6E4A34","écorce"),("#3F8A3A","feuillage"),("#8FC75A","herbe claire"),("#C9A66B","terre"),("#8A8D90","pierre")],
 [("Architecture","aucune maison. Une corde sacrée tendue entre deux géants marque l’entrée, trois lanternes guident vers la porte"),
  ("Matières","écorce creusée, mousse sur le dessus des pierres, terre usée au centre du chemin"),
  ("Végétation","fougères au pied des géants, herbes hautes au bord, champignons rares, arbres plus petits autour"),
  ("Lumière","celle d’aujourd’hui. Les lanternes suffisent à donner des repères chauds"),
  ("Vie","feu du camp, papiers de la corde qui bougent, feuilles qui tombent"),
  ("À corriger dans mon essai","le chemin s’arrête un peu avant la porte, et la toile du camp est floue de près")],
 [("la corde sacrée",L+"001561499.pdf"),("les vieux cèdres de Yakushima",L+"001564443.pdf")])
# quarters
quartier("1. Le sud, la rue d’arrivée","Le premier pas dans le village doit donner envie de tout visiter.","sud","Une rue de petits commerces qui te souhaite la bienvenue",
 [("#C96A2E","tuile orange"),("#E8D9A8","enduit crème"),("#7A5238","bois brun"),("#BA3628","rouge des toiles"),("#2C5480","bleu des toiles")],
 [("Architecture","maisons basses en bois, auvents de toile rayée, enseigne en volume au-dessus de l’armurier et du tailleur"),
  ("Végétation","pots fleuris contre les murs, un seul grand arbre par croisement"),
  ("Lumière","lanternes orange déjà en place, à garder"),
  ("Vie","linge tendu entre les toits, charrette pleine, parasol et bancs, chat sur une toiture"),
  ("Garde-fou","tout est contre les murs : les ronds de duel de la rue restent libres")],
 [("les enseignes géantes d’Osaka","https://www.mlit.go.jp/tagengo-db/en/R4-00636.html")])
quartier("2. Le centre, le marché","On doit toujours savoir où il est, même de loin.","centre","Le cœur du village, bruyant et coloré",
 [("#3F8A3A","le grand arbre"),("#B9B2A6","pavés"),("#BA3628","rouge"),("#DEA448","ocre"),("#2C5480","bleu")],
 [("Architecture","le grand arbre, son muret, huit échoppes. Un panneau d’annonces à l’entrée sud"),
  ("Matières","pavés aux joints moins noirs, ils prennent trop de place aujourd’hui"),
  ("Végétation","l’arbre domine. Rien d’aussi haut autour"),
  ("Lumière","lanternes en guirlande vers le centre"),
  ("Vie","parasols et tables, caisses de fruits, tonneaux, marchands derrière leur étal"),
  ("Limite","ma proposition est encore légère ici : le vrai gain viendra du dos des échoppes, qui sont des boîtes en planches")],
 [("les repères d’un niveau","https://worldofleveldesign.com/categories/game_environments_design/silhouette-design-game-environments.php")])
trois("Les commerces se reconnaissent sans lire","Aujourd’hui, le ramen et les dangos tournent un mur de bois fermé vers la rue.",[
 ("ramen","Le ramen","Un comptoir ouvert, des tabourets, un bol géant et ses baguettes sur le toit, de la vapeur."),
 ("grill","Le grill","Une grande flamme ronde sur la façade, un auvent ocre, des caisses, de la fumée au toit."),
 ("fleuriste","La fleuriste","Un étal de pots en gradins, un auvent bleu, des fleurs qui montent sur le mur. Les dangos ont reçu une brochette géante, leur mur reste à ouvrir.")])
quartier("3. Le nord, l’hôpital et les grandes maisons","Les lieux sérieux du village.","hopital","Calme, propre, officiel",
 [("#ECE8E4","enduit blanc"),("#3FA7A0","tôle turquoise"),("#3A7A56","croix verte"),("#A8322A","rouge du conseil"),("#8A8D90","pierre")],
 [("L’hôpital","une vraie entrée blanche sur l’avenue, deux grands draps verts à croix, la même croix ronde au-dessus de la porte"),
  ("Architecture","rampe d’accès, auvent turquoise repris du toit"),
  ("Végétation","buis taillés de chaque côté, lierre sur le long mur nu"),
  ("Lumière","blanche et douce à la porte, jamais orange"),
  ("Vie","draps qui sèchent sur la terrasse (déjà posés par l’ANIMATEUR), jardin de plantes de soin à côté")],
 [("un ancien hôpital à galerie ronde, à Yamagata","https://www.gov-online.go.jp/hlj/en/february_2025/february_2025-02.html")])
trois("Le nord, l’académie, le conseil, la terrasse","Trois bâtiments forts : on ajoute ce qui dit à quoi ils servent, on ne les refait pas.",[
 ("academie","L’académie","Un portail d’école avec une feuille, la cloche dans sa tour, des cerfs-volants au-dessus de la cour. Cibles et mannequin contre le mur."),
 ("conseil","Le conseil","Déjà le plus reconnaissable. Quatre lanternes en allée remplissent la grande place vide et mènent à la porte."),
 ("hopital_toit","La terrasse","Je n’y pose qu’un petit jardin sur les bords : c’est le futur lieu de duel, il doit rester libre.")])
quartier("4. Le stade","Le lieu des tournois doit s’annoncer depuis le bout de la rue.","stade","Un jour de fête, tous les jours",
 [("#8C3B36","brique"),("#BA3628","rouge"),("#2C5480","bleu"),("#DEA448","ocre"),("#D9B25C","chaume")],
 [("Architecture","une grande porte rouge à toit de chaume, la tour du tambour à côté"),
  ("Signes","dix-huit bannières plantées sur le mur. Le stade ne fait que 22 unités de haut : ce sont elles qui le font voir de loin"),
  ("Végétation","presque rien, c’est une esplanade"),
  ("Lumière","deux lanternes à la porte, plus le soir d’un tournoi"),
  ("Vie","fanions au-dessus de l’allée, charrette et caisses des vendeurs, bannières qui battent"),
  ("Idée à garder","le tambour peut sonner quand un tournoi s’ouvre")],
 [("les bannières de sumo","https://japantimes.co.jp/sports/2018/11/13/sumo/sumo-101-nobori"),("la tour du tambour","https://www.japanistry.com/ryogoku-kokugikan")])
trois("Les bains, le cimetière, l’entraînement","Trois lieux qu’on ne peut pas confondre une fois leur signe posé.",[
 ("bains","Les bains","Porche bleu aux trois vapeurs, lanternes, bûches pour le feu. Au-dessus du toit, une petite pièce vitrée rouge et de la vapeur. Deux arbres cachent la porte : en retirer un."),
 ("cimetiere","Le cimetière","Des stèles gravées, des fleurs, de l’encens, une allée de lanternes jusqu’à une flamme. Les érables rouges n’existent qu’ici."),
 ("entrainement","L’entraînement","Cibles, mannequins, bannières. Ma proposition reste discrète car les troncs sont déjà dans le cercle de combat : il faut d’abord les écarter.")])
quartier("5. Le lac","Le coin le plus beau du village, à ne pas surcharger.","lac","Le silence après la rue",
 [("#5FC4CC","eau"),("#3F8A3A","arbres"),("#F2B8CC","nénuphars"),("#7A5238","bois du ponton"),("#E98A3C","lanternes")],
 [("Architecture","un petit ponton de bois, rien d’autre au bord"),
  ("Végétation","nénuphars en deux groupes, près des rives"),
  ("Lumière","deux lanternes au bout du ponton, leur reflet dans l’eau"),
  ("Vie","une barque attachée qui bouge un peu, des ronds dans l’eau"),
  ("Garde-fou","le centre du lac reste vide, c’est un très bon lieu de duel"),
  ("À corriger","le chemin de pierre qui continue sous l’eau")],
 [("les repères et les vides","https://unity.com/en/blog/level-design-basics")])
quartier("6. L’est, la rive des artisans","Aujourd’hui une rive vide, sans raison d’y aller.","est","La rivière qui teint les tissus du village",
 [("#6B4A9C","violet"),("#E07A3A","orange"),("#2C5480","indigo"),("#EFE6D2","lin écru"),("#5FC4CC","eau")],
 [("Architecture","de hauts séchoirs en bois avec de longs tissus colorés"),
  ("Matières","bois clair, lin, eau"),
  ("Végétation","herbe au bord, pas d’arbre devant les tissus"),
  ("Lumière","le soleil à travers les tissus, sans rien régler"),
  ("Vie","tissus qui ondulent, paniers, barque des teinturiers. C’est d’ici que viennent les tenues du tailleur"),
  ("Garde-fou","la barque et les séchoirs sont à placer hors du cercle de duel de la rive : la barque est trop près dans mon essai")],
 [("le rinçage des soies en rivière","https://web-japan.org/atlas/crafts/cra12.html"),("les séchoirs","https://artsandculture.google.com/asset/QQFxOT2hVqC5PQ")])
quartier("7. L’ouest et les domaines","Sept familles. Aujourd’hui, six fois le même portique rouge, et un domaine sans porte.","dom_lune","Chaque famille a sa porte, son signe, sa plante, sa manie",
 [("#D6DEEC","blanc bleuté"),("#4668A0","bleu"),("#926040","bois roux"),("#C45C86","rose"),("#42405A","nuit")],
 [("Architecture","une porte à toit, avec des murs qui la tiennent. La tuile reprend celle du domaine"),
  ("Signes","la lune, la patte, la marmite, les bois, la fleur, la ruche, la flamme. Ils sont à nous, aucun ne copie un clan"),
  ("Végétation","un pin taillé et une plante propre à chacun"),
  ("Lumière","deux lanternes de papier, deux de pierre"),
  ("Vie","chiens et gamelles, grande marmite qui fume, ruches, étal de fleurs"),
  ("À l’intérieur","les cours sont vides : même méthode, plus tard")],
 [("le quartier des samouraïs de Kanazawa","https://visitkanazawa.jp/en/know-before-you-go/detail_310.html"),("ses portes","https://www.mlit.go.jp/tagengo-db/en/H30-00651.html")])
page("Les six autres portes","À gauche aujourd’hui, à droite la proposition.",'<div style="display:grid;grid-template-columns:1fr 1fr;gap:16px 26px">'+"".join(f'<div><div class=r style="gap:4px">{im("AV_dom_"+v,166,None,w=371)}{im("AP_dom_"+v,166,None,w=371)}</div><div class=n style="margin-top:5px;font-size:17px"><b>{n} :</b> {x}</div></div>' for v,n,x in (("patte","La patte","bois roux et chaume, trois chiens devant"),("marmite","La marmite","rouge, une marmite plus haute que toi"),("bois","Les bois","tout en bois et tuile verte, comme une forêt gardée"),("fleur","La fleur","blanc et rose, un étal le long du mur"),("ruche","La ruche","bois presque noir et or. L’arbre devant la porte est à déplacer"),("vague","La flamme","bleu nuit. Il n’y avait aucune porte, seulement un trou dans le mur")))+'</div>')
T=(("hopital","L’hôpital"),("stade","Le stade"),("academie","L’académie"),("conseil","Le conseil"),("bains","Les bains"),("cimetiere","Le cimetière"),("dom_marmite","Un domaine"),("ramen","Le ramen"),("entrainement","L’entraînement"))
page("Le test : que reconnais-tu sans étiquette ?","Regarde chaque image deux secondes. Les réponses sont en bas. Si tu hésites, le signe n’est pas encore assez fort.",'<div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:12px">'+"".join(f'<div>{im("AP_"+v,222,str(i+1),True)}</div>' for i,(v,_) in enumerate(T))+'</div><div class=k style="transform:rotate(180deg);text-align:left;margin-top:8px">'+"  ".join(f"{i+1} {n}." for i,(_,n) in enumerate(T))+'</div>')
# 24 places
D=[("Avenue","La grande rue","bon","Un poteau passe parfois devant",0),("SouthCrossing","Carrefour sud","bon","Clair, bien fermé",0),("Bridge","Le pont","bon","Le pont rouge donne le lieu",0),("Dumplings","Les raviolis","bon","Belle profondeur",0),("NorthAvenue","Avenue nord","à surveiller","Long mur sur un côté",1),("Hospital","Devant l’hôpital","bon","Mieux avec la nouvelle entrée",0),("Council","Le conseil","bon","Fond rouge très fort",0),("AcademyYard","Cour de l’académie","bon","La cloche donnera le lieu",0),("WestCrossing","Carrefour ouest","fade","Rien ne dit où on est",1),("BackStreet","La ruelle","à corriger","Des bambous devant la caméra",2),("PondGarden","Le jardin d’eau","très bon","Aucun obstacle",0),("SouthYard","Cour sud","fade","Sable nu, mur nu",1),
 ("WestRoad","Route de l’ouest","bon","Dégagé",0),("EastBank","La rive est","bon","L’eau guide le regard",0),("EastCrossing","Carrefour est","fade","Sable nu",1),("EastMeadow","Pré de l’est","fade","La muraille remplit l’image",1),("Legion","Devant le ramen","très bon","Presque aucun obstacle",0),("Leaf","L’entraînement","à corriger","Des troncs dans le cercle",2),("Lake","Le lac","très bon","Le plus lisible des 24",0),("GentleFist","Le domaine clos","à corriger","Un arbre au milieu, caméra gênée une fois sur trois",2),("Copycat","La berge","bon","Le pont au fond",0),("Sand","La cour du stade","très bon","Rien ne gêne la caméra",0),("Plaza","Grand carrefour","cassé","L’arbre entre les deux",3),("HospitalRoof","Toit de l’hôpital","cassé","À l’intérieur du bâtiment",3)]
C=("#2f8f5b","#b9812a","#d2603a","#c02a2a")
def lieux(a,b,t,s): page(t,s,'<div style="display:grid;grid-template-columns:repeat(4,1fr);gap:16px 18px">'+"".join(f'<div>{im("d_"+k,156)}<div class=n style="font-size:16px;margin-top:6px"><b>{e(n)}</b> <span style="background:{C[q]};color:#fff;padding:1px 8px;font-size:14px;font-weight:700">{e(v)}</span><br>{e(x)}</div></div>' for k,n,v,x,q in D[a:b])+'</div>')
lieux(0,12,"Les 24 lieux de duel, vus par le joueur (1 sur 2)","Pour chaque lieu : la caméra du combat, 240 positions testées, et les murs dans 32 directions. Aucun trou dans un sol.")
lieux(12,24,"Les 24 lieux de duel, vus par le joueur (2 sur 2)","Deux cassés, trois à corriger, cinq à habiller ou à surveiller, quatorze bons. Je n’ai pas fait un vrai combat dans chacun : c’est une mesure de la caméra, pas un essai manette en main.")
# first five minutes
S=(("AP_F_depart","0:00  La forêt","Il voit la corde sacrée, le chemin, la porte au loin. Une seule consigne : suis le chemin."),("AP_F_bandit","0:40  Le bandit","Le camp se voit avant l’homme. Premier combat, une chose à apprendre à la fois."),("AP_F_porte","2:00  La porte","La forêt s’ouvre, la porte rouge remplit l’image. Petit silence, puis la musique du village."),("dlg","2:20  On lui parle","Le nouveau dialogue posé par DEV, vu en jeu ce soir : conforme à la maquette."),("m_creation","2:45  Il crée son ninja","L’écran encore ancien en jeu. Maquette prête, à poser en premier."),("m_choix-maitre-arrivee","4:00  Il choisit son modèle","Les trois l’attendent dans la rue. Il marche vers celui qu’il aime."))
page("Les cinq premières minutes, une seule histoire","Les durées sont ma cible, pas une mesure. Chaque étape montre la suivante au loin.",'<div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:20px 22px">'+"".join(f'<div>{im(i,270)}<div class=n style="margin-top:8px"><b>{e(t)}.</b> {e(x)}</div></div>' for i,t,x in S)+'</div>')
page("La maquette qui manquait : le choix du modèle","Les maîtres sont ceux du jeu, je n’ai rien redessiné. Leurs mots sont ceux du jeu.",f'<div class=r><div class=c style="flex:1.55">{im("m_choix-maitre",512)}<div class=r style="gap:12px">{im("m_choix-maitre-leaf",202,w=359)}{im("m_choix-maitre-lion",202,w=359)}</div></div><div class=c>{im("m_choix-maitre-telephone",268)}<div class=n><p><b>Comment ça marche.</b> Il s’approche, la caméra vient à côté de celui qu’il regarde. Il se présente sur le même lin que tous les dialogues.</p><p style="margin-top:10px"><b>Une seule action rouge.</b> « He’s my inspiration ». Essayer et revenir plus tard restent à côté, plus calmes.</p><p style="margin-top:10px"><b>Les cinq autres.</b> Des cadenas dans la rangée du haut : il sait qu’il y en aura d’autres, sans texte.</p><p style="margin-top:10px"><b>Au téléphone</b> (l’image ci-dessus). Deux flèches pour passer de l’un à l’autre.</p></div></div></div>')
page("L’ordre que je propose, et ce que j’attends de toi","Un seul Studio à la fois. Rien ne part en ligne sans ton accord.",'<div class=r><div class=c style="flex:1.5"><table><tr><th>Ordre<th>Quoi<th>Qui<th>Pourquoi là</tr>'+"".join("<tr>"+"".join(f"<td>{e(c)}" for c in r)+"</tr>" for r in (("1","Replacer les deux lieux de duel cassés","DEV","On ne peut pas jouer dedans"),("2","L’entrée de la forêt, en vrai dans le jeu","ANIMATEUR","Première image, essai déjà fait"),("3","Mesurer la fluidité avant et après, seul sur le Mac","OUTILLEUR","Ma mesure n’est pas fiable, trois Studio étaient ouverts"),("4","Création du ninja, puis choix du modèle","DEV","Les deux derniers écrans anciens du début"),("5","Hôpital, stade, bains, cimetière","ANIMATEUR","Un signe et une entrée chacun"),("6","Les sept portes des domaines","ANIMATEUR","Un seul modèle, sept habits"),("7","Commerces, puis la rive de l’est","ANIMATEUR","La vie de rue"),("8","Dégager les trois lieux de duel gênés","ANIMATEUR","Bambous, troncs, arbre du domaine")))+'</table></div><div class=c><div class=n style="font-size:20px"><p><b>1. La forêt.</b> Est-ce la bonne direction ? Si oui, l’ANIMATEUR la pose avec mes modèles et mes positions, et on compare une dernière fois.</p><p style="margin-top:18px"><b>2. Les signes.</b> Lune, patte, marmite, bois, fleur, ruche, flamme : dis-moi ceux que tu n’aimes pas.</p><p style="margin-top:18px"><b>3. Le grand carrefour.</b> On déplace le combat ou l’arbre ? Je conseille le combat.</p><p style="margin-top:18px"><b>4. Le choix du modèle.</b> Je peux le transmettre à DEV ?</p></div></div></div>')
open("doc.html","w").write(f"<meta charset=utf-8><style>{CSS}</style>"+"".join(P));print(len(P))
