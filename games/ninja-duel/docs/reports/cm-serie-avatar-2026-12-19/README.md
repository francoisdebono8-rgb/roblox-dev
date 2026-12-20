# CM — série « YOUR AVATAR CAN DO THIS » (3 clips, 19-20/12)

**La demande de François (19/12).**
- 13 h 24 : sur le pilote « WATCH THE WALL » qu'il a posté, les problèmes sont le hook, la boucle, le CTA, « et surtout intéresser les joueurs au fait qu'ils peuvent jouer ».
- 13 h 26 : « ne travaille plus sur ce clip ». Il veut une suite de 3 clips : un cet après-midi, deux demain.
- 13 h 30 : les clips peuvent être plus longs, pour qu'on comprenne tout ce qui est montré. Afficher les touches du clavier et de la manette.
- 13 h 35 : « commence ce que tu peux faire sans ordi, pour que ce soit direct bien fait ».

Skills suivis : ninja-clips-and-image, ninja-duel-shorts, ninja-player-relations.

## La recette (format « WATCH THE … », v2)

Elle reprend le pilote et les quatre leçons du 19/12. Elle répond aussi à la partie CM de la passe commune 5.

1. **Une mécanique du jeu au centre**, faite par l'avatar du joueur (son avatar Roblox, sa tenue), contre un personnage connu.
2. **Le hook** : un ordre court qui dit quoi regarder (« WATCH THE FLOOR », « FIND HIM »).
   - Il est posé dès l'image 0, en bas, sur l'endroit d'où viendra le coup.
   - La première image montre déjà l'adversaire et sa menace, avec sa réplique en bulle. Plus de plan d'avatar immobile.
3. **On voit qu'on peut jouer** : la vraie touche s'affiche au moment exact où l'avatar l'utilise.
   - Clavier, puis manette, avec le nom du coup dessous (`nd_kit.keys`).
   - Les signes des jutsu se lisent dans l'ordre : C + 1 › 2.
   - Les touches viennent du code (`Shared/Controls`, `Fighters`, `SealJutsu`, `ChakraMoves`), jamais de mémoire.
4. **Trois temps lisibles** : la menace, le coup du joueur avec ses touches, la conséquence. Entre 8 et 10 s, plus long si c'est nécessaire pour comprendre.
5. **La boucle** : la réplique de fin répond à celle du début (« I see everything. » → « Except the floor. »). Le clip coupe net après la réplique : pas d'arrêt sur image, pas de carton. En rebouclant, on retombe sur la première réplique.
6. **Le CTA** : « YOUR AVATAR CAN DO THIS » au-dessus de « NINJA DUEL · FREE ON ROBLOX ». Il est en haut, pendant les 1,6 dernières secondes, sur l'image qui bouge.
7. **Le tournage** : une prise continue, la caméra découpée en plans sur l'horloge de la scène.
   - `NDCM_SHOTS` : la caméra, une liste de plans en données. Types de plan : devant un personnage, de côté sur le duo, ou fixe. Un plan peut rester bloqué, et un mur ramène la caméra vers les personnages.
   - `NDCM_SERIES_TAKE` : la scène et ses plans.
   - Capture native, sans prendre l'écran.
8. **Le montage** : `series_edit.py` écrit le JSON de montage à partir de l'horloge de la scène (le hook, les touches, le CTA, et les passages à couper, comme la poussière). Ensuite `render.py`, à −14 LUFS.
9. **Avant de livrer** :
   - relire à vitesse normale, au ralenti, image par image, avec et sans son ;
   - répondre aux six questions ;
   - envoyer tout défaut du jeu au DEV ou à l'ANIMATEUR, avec l'instant.

## Les trois clips

Chaque scène, avec ses plans, se trouve dans `tools/capture/command-bar/NDCM_SERIES_TAKE.server.luau`. Les touches et le montage sont dans `tools/marketing/video/series_edit.py`.

| | Clip | Où | Avatar (kit) | Adversaire | Répliques (la boucle) | Touches |
|---|---|---|---|---|---|---|
| 1 (19/12) | **WATCH THE FLOOR** | salle de l'examen | Naruto (`Legion`) | Neji | « I see everything. » → « Except the floor. » | **3** (R1 + ○) : dix clones ; **C + 1 › 2** (L2 + R1 + □ › △) : un clone sort du sol et l'envoie en l'air |
| 2 (20/12) | **WATCH THE SAND** | rue du marché | Sasuke (`Lion`) | Gaara | (fin) « Wrong guy. » | **Q** (○) quand le sable l'attrape : une bûche reste à sa place ; puis le Chidori (2), sans touche à l'écran |
| 3 (20/12) | **WATCH HIS FEET** (au lieu de FIND HIM) | terrain d'entraînement | Kakashi (`Copycat`) | Sasuke | (fin) « Too slow. » | **C + 2 › 3** (L2 + R1 + △ › ○) : la main de terre tire Sasuke dans le sol jusqu'au cou |

**Revus le 19/12 au soir avec les stats, puis joués dans Studio (11 prises, 19 h 30-20 h 30)** (§ « Le commercial ») : sur tous nos Shorts, la plupart des spectateurs partent à 0:02. Les clips 2 et 3 s'ouvrent donc sur une action déjà en cours, et le coup qui paie arrive avant 2 s.
- **À 10 s** (François, 19 h 29 : « on va rallonger les 2 clips à 10 secondes », appuyer sur le moment où l'avatar est capturé, un coup final). Fichiers : `MEDIA/SERIE_AVATAR/NinjaDuel_clip2_WATCH_THE_SAND_v3.mp4` et `NinjaDuel_clip3_WATCH_HIS_FEET_v4.mp4`, avec la miniature 9:16 et la couverture TikTok 3:4 de chacun.
- **Clip 2** (prise `SAND_9`, 10 s) :
  - 0 s : Gaara lance le sable, de face ;
  - 0,45 à 1,4 s : l'avatar est pris, le sable monte jusqu'au cou, l'objectif se resserre (capture appuyée) ;
  - 1,4 s : touche Q, le cercueil de sable se referme sur une bûche, qui tombe ;
  - 2,6 s : par-dessus l'épaule de Gaara, la bûche devant, l'avatar forme le Chidori, puis « Wrong guy. » ;
  - 4,1 s : le Chidori brise le bouclier de sable (22 de dégâts, au-dessus de son seuil de 17 : Gaara reste sonné 0,5 s, sans charge) ;
  - 5,2 s : le coup de pied tournoyant porte, K.O. ;
  - 6,2 s : Gaara vole vers l'objectif, l'avatar reste debout dans la rue jusqu'à la fin.
- **Clip 3** (prise `FIND_9`, 10 s, éclaircie au montage : gamma 1,3, le terrain est trop sombre) :
  - 0 s : Sasuke, de face ;
  - 0,3 s : la boule de feu frappe la place vide ;
  - 0,9 s : de côté, la touche C + 2 › 3 ;
  - 1,6 s : la main de terre tire Sasuke dans le sol jusqu'au cou, avec le chien de Kakashi ;
  - 2,6 s : le dernier coup de la technique le sort de terre, K.O. ;
  - 3,2 s : il vole vers l'objectif, comme Gaara dans le clip 2 ;
  - 4,6 s : « Too slow. » au-dessus de lui ; lente avancée sur l'avatar.
- Avant ces versions, les brouillons de 5 s (`SAND_4`, `FIND_6`) finissaient sans coup : le Chidori seul ne passe jamais le sable (`SAND_1`, `SAND_2`), et un K.O. avant la main de terre projette Sasuke trop tôt (`FIND_2`).
- Dans les deux clips :
  - l'accroche dure 0,6 s ;
  - une seule touche, qui part avant la bulle ;
  - typographie v3, et la tenue du clip 1 ;
  - la fin dit la vérité : **SOON ON ROBLOX / NINJA DUEL / FOLLOW FOR PART 3** (clip 2) ou **FOLLOW FOR MORE** (clip 3). François (19/12, 18 h 45) ne publie pas le jeu pour l'instant ; la page Roblox est celle du 04/11.
- **Plan vertical :** un plan à deux d'un écart de 10 studs coupe les deux corps aux bords (`SAND_1`, `FIND_1`). D'où un corps par plan, ou un plan de côté quand ils sont à 4 studs.
- **Ce qui reste à reprendre dans le jeu** (INBOX-CM-SERIE-J2, preuves `clip2_preuves_sable_SAND1_SAND4.jpg`, `clip3_preuves_terre_FIND6.jpg`) :
  - le sable sans masse, et son nuage plat qui couvre le cadre 0,4 s ;
  - la plongée sous terre qui se lit comme un éclair ;
  - le terrain d'entraînement très sombre.

**Ce qui vient de scènes déjà vérifiées par le DEV :**
- le clip 1 reprend `NejiGround` (la foule, le Kaiten, le clone du sol, le K.O.), décalé de 0,5 s pour la réplique ;
- le clip 3 reprend `Bells` (la boule de feu dans le vide, la sortie derrière, la main), décalé de 0,3 s.

**À essayer d'abord dans Studio (clip 2) :**
- **La bûche :** le jeu affiche « BOUND • Q TO ESCAPE », et l'enterrement n'a pas lieu si on s'échange à temps (`Techniques.bindInSand`). Je n'ai pas encore vu à quoi ça ressemble.
- **Le Chidori :** il faut vérifier qu'il traverse la défense de sable de Gaara.
- Si l'un des deux ne rend pas bien, je remplace le clip et je le dis à François.


**Retour de François (19/12, 19 h 49) sur les versions de 10 s :**
- WATCH THE SAND : la substitution est mieux, mais la fin où l'avatar ne fait rien est trop longue, et « PART 3 » n'a pas de sens.
  - Version 4 (7,6 s) : le clip finit pendant que Gaara vole et retombe, et la carte de fin dit FOLLOW FOR MORE.
- WATCH HIS FEET : tout est à revoir. La boule de feu, le contexte, la fin et le final ne se comprenaient pas.
  - Version 5 (9,1 s, prise `FIND_10`) : la place (le terrain d'entraînement est trop sombre). Un plan haut met les deux combattants dans le cadre vertical.
  - Sasuke dit « Too slow. » et lance la boule de feu, qui descend le cadre vers l'avatar. L'avatar disparaît, le feu frappe la place vide, et l'avatar est déjà derrière Sasuke.
  - De côté, la main de terre enterre Sasuke, puis l'éjecte K.O. Un plan large le montre retomber, et l'avatar lui répond « Too slow. ».
  - Encore à faire : le plan haut plus serré (on voit l'avatar de dos et petit) et le dernier plan moins serré. La prise `FIND_11` a été perdue quand le Mac s'est mis en veille.

**Clip 3 remplacé : LOOK UP (François, 20 h 04 : « change complet de move d'attaque et de scénographie », kunai, corbeaux et poids déjà faits).**
- L'idée : l'avatar (`Lion` + `ChidoriFocus`, `WallChidori`) monte la façade d'un bâtiment, y charge le Chidori, et plonge sur Lee qui le cherche au sol.
- **Le décor** (François, 20 h 18 : « prends un décor fait pour l'action ») : la façade du grand bâtiment de l'enceinte Hyūga (`GentleFist`, `HyugaWestHall.Walls`, x −240,5, haut 15,6). Dans `BackAlley` et `Courtyard`, l'auvent du rez-de-chaussée des maisons (`machiya.Solid2`, y 8,5 à 9,8, 4 studs de saillie) arrête la tête à 7 studs et le corps retombe (`UP_1`, `UP_3`).
- **Pourquoi l'avatar ne courait pas** (`UP_2`, `UP_4`) : c'était notre outil de tenue, pas le jeu. Des pièces soudées au corps après `AvatarBody.rig` rendent la propriété réseau au joueur (mesuré : nil → VNM08080), et le `Motor` du serveur ne fait plus avancer le corps. `NDCM_SERIES_TAKE` remet les pièces dans `NinjaFighters` et la racine au serveur.
- **La caméra** : l'ancre des plans se prend à la scène 0,05 (à 0, elle se prenait sur les corps de la prise d'avant, 10 studs à côté) ; le corps du hub garé dans la place est ignoré par `clear()`.
- **Ce qui marche à l'image** (`UP_6`, NATIVE_STUDIO) : la course, la montée, le Chidori formé sur le mur (0,32 s), « Up here. », le plongeon vu de derrière Lee (`WallDive`), l'impact et le K.O. (dégât à 2,36, non forcé).
- **Retour de François (20 h 23, puis 20 h 40)** :
  - les bras nus se lisent comme des boules séparées (R15 : trois blocs rigides par bras). Pour le clip : tunique noire à manches et protège-avant-bras. Vraie correction demandée à l'ANIMATEUR ;
  - attendre les ajouts de l'ANIMATEUR, et un vrai découpage : on doit voir le problème du départ, la montée sur le bâtiment, la charge du Chidori, le plongeon sur Lee, tout lisible, sans trou dans l'action, avec des changements de plans.
- **Le découpage prévu (≈ 9,5 s, chaque changement de plan sur le même instant de l'action)** :

| Plan | Temps | Ce qu'on voit | Caméra |
|---|---|---|---|
| P1 Le problème | 0–1,5 s | Lee trop rapide : son Dynamic Entry cueille l'avatar, qui glisse vers la façade. « Too slow! » | large, 3/4 face de l'avatar ; hook LOOK UP |
| P2 L'idée | 1,5–2,3 s | l'avatar se relève, voit la façade, part en courant | face à l'avatar (raccord sur le recul) |
| P3 La montée | 2,3–3,6 s | il court et monte la façade, entier, du sol jusqu'en haut, sans coupe | profil le long du mur |
| P4 La charge | 3,6–4,6 s | le Chidori se forme sur le mur, il regarde Lee : « Up here. » | contre-plongée au pied du mur |
| P5 LOOK UP | 4,6–5,4 s | Lee cherche au sol, l'avatar plonge droit sur la caméra | bas, derrière Lee |
| P6 L'impact | 5,4–6,6 s | flash du Chidori, Lee projeté, K.O. | latéral |
| P7 La fin | 6,6–9,5 s | l'avatar debout, Lee K.O. au fond : « Always look up. » | face à l'avatar |

- **Clip 2 aussi** (François, 20 h 43 puis 20 h 45) : WATCH THE SAND v4 était prêt à publier, mais il a été tourné bras nus. Il sera retourné après la correction des bras par l'ANIMATEUR, et publié ensuite (pas ce soir).
- **Les planches de tournage (François, 20 h 47 : « fais les planches parfaites pour que tu n'aies plus qu'à tourner rapidement » ; publication du clip 2 ce soir, après la correction des bras)** :
  - `PLANCHE_WATCH_THE_SAND.jpg` : la reprise du clip 2, même scène que `SAND_9`, une prise ;
  - `PLANCHE_LOOK_UP.jpg` : LOOK UP v2 en sept plans (P3 à P7 vus dans `UP_6`, P1-P2 à régler à la première prise) ;
  - la scène LOOK UP v2 est dans `NDCM_SERIES_TAKE` (`CLIP = "up"`) : les positions se calculent depuis la façade Hyūga à chaque prise ;
  - **montage en une commande** : `tools/marketing/video/series_retake.py CLIP PRISE.mp4 SORTIE`. Il trouve la scène 0 en calant les coupes de la liste de plans sur la prise, puis fait le montage, le rendu, le QC, la planche, la miniature 9:16 et la couverture 3:4. Vérifié sur `SAND_9` : il refait la v4 (7,57 s) en 35 s.
- **Les combats repensés (François, 20 h 58 et 21 h 00 : « tu ne prends pas ce temps libre pour vraiment améliorer les scènes, le visuel et le rendu », « pas que dans la musicalité, mais aussi dans la vision globale des plans, des échanges, des combats »)** :
  - `PLANCHE_WATCH_THE_SAND_v2.jpg` (`CLIP = "sand2"`) : le problème dans un vrai échange (trois coups arrêtés par le sable : une charge du bouclier par coup), la réponse de Gaara, la bûche, le Chidori qui traverse le sable, le coup de pied ;
  - `PLANCHE_LOOK_UP_v3.jpg` (`CLIP = "up"`) : l'avatar attaque, Lee pare, la série de Lee touche (« Too slow! »), le Dynamic Entry l'envoie vers la façade, puis la montée, la charge, le plongeon ;
  - la grammaire : celui qui agit est filmé de face, par-dessus l'épaule de l'autre ; serré sur les coups, large sur les projections ;
  - le rendu (`render.py` `look`, `fx` ; `series_edit` `fx`, `sfx`) : agrandissement Lanczos et netteté, contraste et couleur, vignette ; zoom, secousse et flash sur les coups ; une nappe sonore originale (`series_sound.py`, taiko, impacts, crépitement du Chidori) sous le son du jeu, à −14 LUFS. WATCH THE SAND v5 en est le premier rendu.
  - Pas encore tourné : l'ANIMATEUR est en Play sur ND-A29 (un seul Studio en Play).
- **Contre le départ à 0:02 (François, 21 h 50 : « comment on fait pour que les 2 prochains clips n'aient pas ce même cas au bout de 2 secondes ? » ; 21 h 51 : « intègre au plan »)** :
  - l'image la plus forte d'abord : WATCH THE SAND s'ouvre sur le poing écrasé sur le sable en gros plan (le clip commence au premier `SandShield`) ; LOOK UP sur 0,4 s de l'image de la fin (sur la façade, le Chidori formé, `cold_open` calé sur `TechniqueResolved`), puis l'histoire ;
  - un texte qui pose un problème au lieu d'un ordre : « His sand stops everything », « Lee was too fast » ;
  - du mouvement (zoom qui avance) et un impact sonore dès l'image 0 ; la fin de LOOK UP reboucle sur son ouverture ;
  - le test : 2 h après chaque sortie, comparer dans TikTok Studio la part encore là à 0:02 (le pilote et le clip 1 : la plupart partent à 0:02).
- À tourner après les ajouts de l'ANIMATEUR et le village ×1,5 (DEC-060) : les façades seront plus hautes, les positions sont à remesurer. Le plongeon depuis le mur ne demande pas de hauteur minimale ; depuis une position debout sur le mur, il faut être plus de 9 studs au-dessus de Lee.

## Le tournage rapide (19/12, 21 h 10 : « on met en place pour que ça soit rapide »)

1. **La place** : `PLACES/NinjaDuel.rbxlx` posée au dernier commit (ligne BUILD au Play). Un `.lock` resté après une fermeture bloque la pose : le déplacer dans `_maintenance/place-commune/` (fait le 19/12 à 21 h 12).
2. **Une fois par Play** :
   - simulateur `hd_1080` 540 × 960 `FitToWindow` ;
   - client : `NDCM_SETUP` (F4 + chiffres de dégâts coupés), puis `NDCM_SHOTS` ;
   - serveur : `NDCM_SERIES_TAKE` une fois (il garde les scènes dans `_G.NDCM_TAKE`).
3. **Chaque prise** : `video_capture` start ; serveur `return _G.NDCM_TAKE("sand2", 1)` ; attendre la fin ; `video_capture` stop ; `sceneFilmResult`.
4. **Le clip** : `series_retake.py sand2 PRISE.mp4 SORTIE` (scène 0, montage, rendu, QC, planche, miniature, couverture).
5. Le DEV a répondu le même soir : le corps reste au serveur quand on y soude une pièce, une course sur le mur contourne l'auvent d'une maison et monte dessus (`40485f3d`), un `walk`/`run` est porté par le moteur (`031d312a`). Le village est ×1,5 (`HubMap.Scale` 1,95) : les plans `anchor` sont à revoir à la première prise.

## Le tournage (dès que le Mac est relié)

1. **La place.** Un seul Studio, avec `PLACES/NinjaDuel.rbxlx` reconstruite au dernier commit. On vérifie la ligne BUILD, puis Play.
2. **L'image.** Simulateur `hd_1080` en 540 × 960, **mode `FitToWindow` seulement**. F4 : `preset false`, `prepare`, `show false`. Les chiffres de dégâts sont coupés (`_G.NDDmgConn`).
   - **La vue de Studio (François, 19/12, 15 h 57) :** l'image doit toujours être entière, au plus grand possible, en jeu comme en tournage. Studio en plein écran, le ruban et la barre de commande repliés. En jeu : simulateur coupé (`stopSimulation`). En tournage : `hd_1080` 540 × 960 en `FitToWindow`, centré, sur toute la hauteur. La capture fait alors 720 × 1280 à 30 images/s, sur le MacBook de François.
   - **Jamais `ScaleToPhysicalSize` ni `pixelDensity`.** Le 19/12, ces réglages ont laissé Studio bloqué dans un zoom de ×1,5, même simulateur coupé : `ViewportSize` valait 2196 × 1233 pour une fenêtre de 1464 points de large, et seul le coin haut gauche du jeu restait visible. Pour le voir : un ScreenGui à quatre bords colorés, comparé à la fenêtre. Pour en sortir : fermer et rouvrir la place (`close_place`, `open_place`).
   - Un second Studio en Play, ou OBS qui capture la fenêtre, fait tomber la capture native sous 28 images/s. Studio doit aussi rester l'appli active.
3. **La caméra.** Lancer `NDCM_SHOTS` côté client.
4. **Chaque prise :**
   - `video_capture` start ;
   - `NDCM_SERIES_TAKE` avec CLIP et TAKE ;
   - attendre environ 10 s ;
   - remettre `NDRec` à nil ;
   - `video_capture` stop ;
   - lire `sceneFilmResult` (aucun blocage, le K.O. au bon moment).
5. **La relecture.** Repérer les coupes (la scène 0 tombe sur la première coupe après le flash) et faire les planches. Vérifier :
   - l'acteur n'est jamais filmé de dos ;
   - les bulles sont entières ;
   - aucune caméra n'est ramenée par un mur (`_G.NDShotLog`) ;
   - la poussière est à couper avec `--cut`.
6. **Le montage.** `series_edit.py CLIP prise.mp4 SCENE0 [--cut A B]`, puis `render.py` et `video_qc`. Ensuite la miniature : une image de la prise au moment du coup, avec le hook.

## Textes de publication (anglais)

À recaler sur les images une fois tournées : la description doit dire exactement ce qu'on voit.

**1. WATCH THE FLOOR** (livré le 19/12 à 17 h 40 : `MEDIA/SERIE_AVATAR/NinjaDuel_clip1_WATCH_THE_FLOOR_v11.mp4`, 9 s, prise FLOOR_20, build `f583161c`, planche `clip1_planche_v7.jpg`)
- Ce que François a dit de la démo (16 h 59) : au début on ne voyait pas nos personnages, les bras de l'avatar étaient bizarres à la fin, il fallait retravailler le cadrage des bulles ; le Kaiten et la scène en l'air étaient bien.
- Appliqué :
  - on ouvre sur l'avatar, de face et de haut, qui fait le multiclonage (touche 3) ;
  - Neji de face, de haut, dit sa réplique pendant que les clones lui foncent dessus ; sa bulle part avant le dôme du Kaiten ;
  - plan bas et fixe sur sa garde, puis le clone qui sort du sol ;
  - plan fixe au ras du sol pendant le vol ;
  - la réplique de l'avatar filmée du sol, derrière Neji K.O., avec une lente avancée ; l'appel à jouer prend la place de la bulle quand elle disparaît.
- (17 h 26, François : « trop de touches, choisir une seule ; travaille les typos ») v10 :
  - une seule touche, celle du clone qui sort du sol (C + 1 › 2, au clavier), en haut, dans le ciel, pour ne pas cacher le coup ;
  - typographie v3 (`nd_kit.hook3`, `keys3`, `cta3` ; `"typo": "v3"` dans le montage) : une seule famille de police, lettres crème cernées d'encre, le mot qui compte dans la couleur du chakra ; (17 h 33, François) le titre et « NINJA DUEL » gardent la coupe de la lame (`blade_inked`) ;
  - « FREE ON ROBLOX » dans une pastille, comme un bouton ;
  - miniature et couverture refaites avec la même typo.
- La tenue : l'avatar porte le haut sans manches (`outfit` du clip). Les manches de la tunique navy de base cachaient ses bras (`tunique_navy_bras_prise9_7s5.png`). L'ANIMATEUR a corrigé l'attache des tenues le même jour (`3307475c`) : à revoir sur la prochaine place.
- Les plans qui partent de l'orientation en direct ratent les fins de rotation. Les plans fixes (`anchor`) sur la ligne de départ tiennent.
- Titre : `He sees everything… 👀 #roblox #naruto`
- Description : `Neji's Byakugan sees everything around him. My avatar makes a crowd of shadow clones (key 3), his Rotation throws them all away… but one more clone comes out of the floor under him (hand signs C + 1 → 2) and kicks him into the air. 🎮 Your own Roblox avatar can do all of this in Ninja Duel, free on Roblox (search "Ninja Duel"). Part 2 tomorrow. Which jutsu should my avatar try next? 👇 Discord: discord.gg/mJ6Gyax7W · TikTok: @ninja.duel.game #roblox #naruto #anime #ninjaduel #robloxanime #shorts`
- Tags : `roblox, naruto, ninja duel, roblox naruto, naruto roblox game, roblox anime, anime fighting game, neji, byakugan, shadow clone, rotation, hand signs`
- TikTok : `He sees everything… except the floor 👀 Your Roblox avatar can do this in Ninja Duel, free on Roblox #roblox #naruto #robloxanime #anime #ninjaduel #fyp`
- Commentaire épinglé : `Which jutsu should my avatar try next? 👇`

**2. WATCH THE SAND** (textes refaits le 19/12 au soir : les noms dans le titre pour la recherche, et plus de « free on Roblox » tant que le jeu n'y est pas)
- Titre : `Gaara's Sand Coffin vs YOUR Roblox avatar 🏜️ (Naruto Roblox game)`
- Description : `Gaara's Sand Coffin grabs my avatar… one press of Q (substitution) and a log takes my place. Then the Chidori breaks his sand shield and a spinning kick finishes him. ⚡ Real gameplay from Ninja Duel, my Naruto-style game on Roblox, still in development: your own Roblox avatar learns the prodigies' jutsu. Follow for the release. Discord: discord.gg/mJ6Gyax7W · TikTok: @ninja.duel.game #roblox #naruto #gaara #anime #robloxanime #ninjaduel #shorts`
- Tags : `roblox, naruto, naruto roblox game, roblox naruto, ninja duel, gaara, sand coffin, substitution jutsu, chidori, sasuke, roblox anime, anime fighting game`
- TikTok : `Gaara's sand caught… a log 🪵 My Roblox avatar in Ninja Duel, my Naruto game, soon on Roblox. Follow for more #roblox #naruto #gaara #robloxanime #ninjaduel #fyp`
- Commentaire épinglé : `Be honest: would you have pressed Q in time? 👇`
- Miniature / couverture : la bûche dans le sable, Gaara derrière ; « IT WAS A LOG ».

**3 (abandonné). WATCH HIS FEET** — remplacé par LOOK UP (19/12, 20 h 04)
- Titre : `Sasuke's Fireball vs YOUR Roblox avatar 🔥 (Naruto Roblox game)`
- Description : `Sasuke says I'm too slow and throws a Great Fireball… my avatar (Kakashi's kit) vanishes, comes out behind him, and an earth hand pulls him into the ground up to his neck (hand signs C + 2 → 3), then throws him out, knocked out. Too slow. Real gameplay from Ninja Duel, my Naruto-style game on Roblox, still in development: your own Roblox avatar learns the prodigies' jutsu. Follow for the release. Discord: discord.gg/mJ6Gyax7W · TikTok: @ninja.duel.game #roblox #naruto #sasuke #kakashi #anime #robloxanime #ninjaduel #shorts`
- Tags : `roblox, naruto, naruto roblox game, roblox naruto, ninja duel, sasuke, kakashi, bell test, headhunter jutsu, earth style, great fireball, roblox anime, anime fighting game`
- TikTok : `Sasuke never saw it coming 🔥 My Roblox avatar in Ninja Duel, my Naruto game, soon on Roblox. Follow for more #roblox #naruto #sasuke #kakashi #robloxanime #ninjaduel #fyp`
- Commentaire épinglé : `Which jutsu should your avatar learn next? Reply with one name 👇`
- Miniature / couverture : Sasuke enterré jusqu'au cou, l'avatar debout à côté ; « TOO SLOW ».

**3. LOOK UP** (remplace WATCH HIS FEET ; livré le 20/12 à 17 h 10 : `MEDIA/SERIE_AVATAR/_A_PUBLIER_LOOK_UP/`, v8, 11,3 s, prise `UP_44` sur la place `eba02756` (capture `ad987685`), planche `LOOK_UP_v8_planche.jpg`)
- Pourquoi v8 et pas v7 (prise `UP_39`, avant `ad987685`) : la v7 ralentit à 16 studs dans la montée, ce que François appelle « latence » (16 h 09). La v8 monte d'une traite.
- La prise `UP_44` bascule le corps à l'entrée du mur (de 3,33 à 3,75 s de la scène, de 4 à 11 studs : la tête en bas à 3,35 s, redressé à 3,55 s ; `entree_mur_UP44_bascule.jpg`). Le montage la coupe (`--cut 3.3 3.85`). François (17 h 07, HUMAN_VISUAL_FEEL) : « la bascule est faite exprès et plutôt bonne », « c'est parfait comme ça ». Rien à demander au DEV ni à l'ANIMATEUR.
- Les deux changements faits en direct sont reportés dans `NDCM_SERIES_TAKE` (`up`). Il n'y a plus qu'un coup de l'avatar, paré : le second (0,35 s) touchait Lee, son coup lourd devenait le lanceur `LeafRising` et la montée partait en l'air (`UP_40`, `UP_42`). La course dure 3,4 s au lieu de 3,72 s : depuis `ad987685`, la montée ne ralentit plus et 3,72 s le faisait courir sur le toit (`UP_43`).
- Les prises de 30 i/s variables sont d'abord passées en 30 i/s fixes (`ffmpeg -vf fps=30 -af aresample=async=1:first_pts=0 -c:a aac`, en gardant le son) : sans ça, le rendu se décale d'environ 1 s.
- Couverture 3:4 : le hook est bas (y 1150), et la découpe prise en haut coupait « FAST ». `series_retake.py` fait maintenant descendre la fenêtre jusqu'à ce que le hook entier tienne au-dessus du bas.
- Titre (sur le modèle de celui que François a mis pour SAND, « Gaara's sand stops EVERYTHING… almost ⚡ (Naruto Roblox game) ») : `Rock Lee was too FAST… so I took the roof ⚡ (Naruto Roblox game)`
- Description : `Rock Lee parries my avatar's punch, hits back three times and kicks him down: "Too slow!" So my avatar sprints at the exam hall, runs up its wall (CTRL + W) all the way to the roof, lights up the Chidori, "Up here.", and dives onto Lee (2, then click). Always look up. ⚡ Real gameplay from Ninja Duel, my Naruto-style game on Roblox, still in development: your own Roblox avatar learns the prodigies' jutsu. Follow for the release. Discord: discord.gg/mJ6Gyax7W · TikTok: @ninja.duel.game #roblox #naruto #rocklee #chidori #anime #robloxanime #ninjaduel #shorts`
- Tags : `roblox, naruto, naruto roblox game, roblox naruto, ninja duel, rock lee, chidori, wall run, sasuke, chunin exam, roblox anime, anime fighting game`
- TikTok : `Lee was too fast… so I took the roof ⚡ My Roblox avatar in Ninja Duel, my Naruto game, soon on Roblox. Follow for more #roblox #naruto #rocklee #chidori #robloxanime #ninjaduel #fyp`
- Commentaire épinglé : `Who should my avatar fight next? One name 👇` (une réponse d'un mot, à comparer avec le oui/non de SAND).
- Miniature et couverture v2 (François, 17 h 13 : « miniature soignée et compréhensible, pas forcément avec des images de la vidéo ») : `LOOK_UP_miniature_9x16_v2.jpg`, `LOOK_UP_couverture_3x4_v2.jpg`, faites par `tools/marketing/video/series_thumb.py` (données dans `thumbs/look_up_*.json`).
  - Une page de manga en deux cases coupées en biais. En haut, l'avatar sur le toit, vu d'en bas, le Chidori allumé, sous la bulle du jeu « Up here. ». En bas, Lee en garde, qui regarde devant lui. Entre les deux, LOOK UP en typo de lame.
  - Les images ne viennent pas de la vidéo. Ce sont des prises faites pour la miniature, sur la même scène (`up` sans le plongeon : il garde le Chidori sur le toit), avec le simulateur coupé (1744 × 1152) et des objectifs fixes qui suivent la tête (« U3 » : 2,5 studs à côté, 2,5 sous lui, 8 devant, focale 36 ; « LC » : Lee vu du pied du mur, à 8 studs, focale 45).
  - Piège de la prise 2 : en marquant NDStale les corps de la prise d'avant, la scène les a réutilisés et la tenue n'a pas été posée (l'avatar était nu, prise jetée). Sans marquage, la tenue se pose à chaque fois.
- **Publié par François le 20/12 à 18 h 24** sur YouTube (youtube.com/shorts/yke2TLFggj4, avec la miniature v2) et sur TikTok (« Tout le monde », avec la couverture v2). Une première mise en ligne vers 18 h 05 était **muette** : la copie à 30 i/s fixes de la prise avait été faite avec `-an`, qui retire le son du jeu, et `render.py` a alors aussi laissé tomber la nappe, sans le dire. Le QC l'avait signalé (`audio_present: false`), et je ne l'avais pas vu. François a supprimé les deux posts muets et republié la version avec le son (−15 LUFS). `render.py` refuse maintenant une sortie muette (sauf `"silent_ok": true`). La copie à 30 i/s fixes se fait avec `-af aresample=async=1:first_pts=0 -c:a aac`.
- Vu dans TikTok Studio à 18 h 25 : WATCH THE SAND est en « Moi uniquement » (798 vues). À confirmer avec François.
- SAND sur YouTube, 16 h 23 après sa sortie (YouTube Studio, 17 h 10) : 461 vues, 4e sur 10 au classement par vues, 837 % de la vidéo regardée en moyenne (elle tourne en boucle), 1 j'aime, 0 commentaire.

**Horaires proposés (dimanche 20/12, heure de Paris) :** clip 2 vers 13 h, clip 3 vers 18 h 30, à la même heure sur YouTube et TikTok. Le pilote, posté à 13 h 26, est le meilleur TikTok du compte (742 vues). C'est un seul point de mesure : c'est un essai, pas une règle.

**Musique :** une musique phonk de la bibliothèque de l'appli, entre 15 et 20 % du volume. Son temps fort doit tomber sur la touche du coup principal.

**Avant de publier :** les Shorts promettent que tout cela se joue. La version en ligne du jeu doit donc contenir ces coups, publiée avec l'accord de François. **Pas vérifié avant le pilote et le clip 1** (19/12) : la page Roblox est restée à la version du 04/11. Les clips 2 et 3 disent donc SOON ON ROBLOX.

## Le commercial (19/12, 19 h 30) : ce que disent les chiffres

Demande de François (18 h 24) : « travaille le côté commercial de tout ça en ayant en tête les stats ». Relevés dans YouTube Studio, TikTok Studio et le Creator Dashboard de Roblox.

**1. La fin du parcours est cassée : le jeu n'a aucun joueur.**
- Page Roblox `77738369296521`, « Ninja Duel: Prodigy Tournament [BETA] » : **0 visite, 0 favori, 0 joueur actif** depuis le 03/11. Dernière mise à jour : 04/11. Public : 16 ans et plus.
- Sa description annonce encore « Coming next: fight as YOUR OWN Roblox avatar ». Nos Shorts disent « Your avatar can do this, free on Roblox ». Celui qui cherche le jeu ne trouve pas ce qu'on lui a montré.
- Décision de François (18 h 45) : pas de publication pour l'instant. Les clips 2 et 3 finissent donc sur SOON ON ROBLOX et demandent de s'abonner. Aujourd'hui, l'abonnement est la seule conversion possible : 0 abonné gagné sur les quelque 1 900 vues du pilote et du clip 1 (YouTube et TikTok).

**2. YouTube : ce qui retient (« ont continué de regarder », depuis la publication)**

| Short | Retenus | Vues | Part de la recherche |
|---|---|---|---|
| Naruto vs Minato — WHO WINS? Father vs Son | **41,7 %** | 1 328 | 3 % |
| I turned YOUR Roblox avatar into a ninja (devlog #2) | 33,2 % | 458 | — |
| Same attack. 8 answers. | 33,1 % | 1 239 | — |
| Naruto in Ninja Duel — he never fights alone (Roblox) | 29,5 % | 286 | **36 %** |
| Itachi Was Losing… Itachi vs Kakashi | 28,1 % | 777 | 20 % |
| Sasuke vs Kakashi — watch Kakashi's eye (Roblox) | 27,4 % | 282 | 25 % |
| Noob Sasuke vs Pro Sasuke | 26,5 % | 441 | — |
| WHO WINS? Rock Lee vs Gaara | 25,4 % | 1 341 | 4 % |
| The Kunai Was Bait | 24,7 % | 1 112 | 7 % |
| **Clip 1 « He sees everything… »** (19/12) | 20,8 % | 479 | ~2 % |
| Neji vs Naruto — Find the REAL Naruto | 16,9 % | 429 | 2 % |
| **Pilote « He said I was in his way… »** (19/12) | **12,3 %** | 431 | 3 % |

- Ce qui retient le mieux : un duel de personnages connus avec un enjeu que tout le monde comprend (« Father vs Son », « easy win, right? »), et une phrase qui parle au spectateur (« YOUR Roblox avatar »).
- Les titres qui nomment les personnages et « Roblox » tirent 20 à 36 % de leurs vues de la recherche, et en gagnent encore des semaines après. Ceux d'aujourd'hui (« He said I was in his way… », « He sees everything… ») n'en tirent que 2 à 3 %.
- Presque aucun commentaire sur 23 Shorts.

**3. TikTok**
- Le pilote : 742 vues, le meilleur post du compte (le précédent record : 501). Visionnage moyen 3,8 s, 7,9 % jusqu'au bout. Le clip 1 : 2,7 s, 3,6 %. Sur les deux, la plupart partent à 0:02.
- Le public du pilote : 74 % en France, environ 90 % francophone (Belgique, Antilles, Réunion, Suisse) ; 18-34 ans pour 83 % ; 83 % d'hommes. François (18 h 45) garde tout en anglais.

**4. Ce qui change pour les clips 2 et 3** (scènes, montage et textes ci-dessus)
- Le coup qui paie arrive avant 2 s, sur une action déjà en cours à l'image 0.
- Les titres nomment le personnage et son pouvoir, avec « YOUR Roblox avatar » et « Naruto Roblox game ».
- La fin et les textes ne promettent plus un jeu jouable sur Roblox : SOON ON ROBLOX, FOLLOW.
- Les questions épinglées appellent une réponse d'un mot : oui/non (clip 2), un nom de jutsu (clip 3). C'est un petit test entre les deux.
- À juger après 24 à 48 h, sur la part de spectateurs retenus, pas sur les vues de la première heure.

**5. À corriger sur ce qui est déjà en ligne** (en attente de l'accord de François, ce sont des contenus publics) : les descriptions YouTube du pilote et du clip 1 disent « free on Roblox ». Texte de remplacement :
`🎮 Real gameplay from Ninja Duel, my Naruto-style game on Roblox, still in development: your own Roblox avatar learns these jutsu. Follow for the release.`
Sur TikTok, la légende ne se modifie pas : un commentaire épinglé dit la même chose.

## Le test du départ à 0:02 : WATCH THE SAND v11 (TikTok Studio, relevé le 20/12 à 2 h 50, 2 h après la publication)

Publié par François le 20/12 à 0 h 48 (8,2 s, la tenue SetSeriesHero, le coup sur le sable à l'image 0).

| | WATCH THE SAND v11 (2 h) | Clip 1 « He sees everything » (≈ 9 h) |
|---|---|---|
| Vues | 338 | 737 |
| Encore là à 0:02 | **54 %** | 48 % |
| Visionnage moyen | 3,6 s, soit 44 % de 8,2 s | 4,6 s, soit 51 % de 9 s |
| Vu en entier | 8,3 % | 9,9 % |
| Pour toi | 98,3 % | 94,6 % |
| Nouveaux abonnés | 0 | 0 |

Ce qu'on peut en dire, avec prudence : les deux échantillons sont petits et n'ont pas le même âge (2 h contre 9 h). L'ouverture sur le coup déjà en cours garde 6 points de plus à 0:02. Ensuite, la courbe redescend plus vite que celle du clip 1 : la capture et la substitution (de 1 à 3 s) sont le passage où l'on perd du monde. À revoir dans 24-48 h avant de conclure. LOOK UP v2 (sortie le 20/12) teste la même ouverture, cette fois avec une scène froide sur le Chidori au mur.

## LOOK UP à environ 1 h 15 (20/12, 19 h 40, publié à 18 h 24 avec le son)

| | TikTok | YouTube |
|---|---|---|
| Vues | 269 | 309 (103 dans la première heure) |
| Encore là à 1 s / 2 s / 3 s | 72 % / **36 %** / 22 % | — |
| Ont continué de regarder | — | **12,1 %** (87,9 % ont balayé) |
| Visionnage moyen | 2,98 s sur 11,3 s | — |
| Vu en entier | 5,2 % | — |
| Source | Pour toi 99,6 % | flux Shorts 95 %, recherche 4 % |
| Abonnés | 0 | 0 |

- Le repost n'a pas été enterré : YouTube l'a bien poussé dans le flux Shorts.
- L'ouverture retient moins que celle de SAND : 36 % encore là à 2 s, contre 54 %. Sur YouTube, 12,1 % ont continué, comme le pilote (12,3 %), le plus bas de la chaîne.
- Lecture, avec prudence (un seul échantillon, 1 h 15) : l'image 0, l'avatar seul sur le toit sous « Up here. » avec « LEE WAS TOO FAST », ne montre pas de duel ni d'adversaire connu. SAND ouvrait sur un coup en cours, avec Gaara à l'image. Pour COPY THAT, l'image 0 montre Kakashi.

## Les stats du pilote « WATCH THE WALL » (YouTube Studio, 47 min après la publication, captures de François à 14 h 17)

| | Pilote | Repères de la chaîne |
|---|---|---|
| Vues | **452**, « 6,5 fois plus que vos autres Shorts » | |
| Sources | flux Shorts 437, recherche 9, autres 5, chaîne 1 | |
| Ont continué de regarder | **11,6 %** (88,4 % ont balayé) | 13 à 25 % ; 41 % pour Naruto vs Minato, qui s'ouvrait sur une vague de clones |
| Durée moyenne | 0:10 pour 8,3 s, donc revu en boucle | « à peu près comme d'habitude » |
| Abonnés | 0 | |
| Appareils (durée) | TV 48 %, mobile 38 %, tablette 12 % | |

**Lecture :**
- YouTube a donné au pilote un lot de test plus gros que d'habitude.
- Mais c'est la pire entrée de la chaîne. La première image (l'avatar immobile devant des portes sombres) n'arrête pas le défilement. Le constat de François sur le hook est confirmé.
- Ceux qui restent revoient la vidéo : la boucle marche.

**Appliqué au clip 1 :** il s'ouvre sur son image la plus forte, les dix clones qui apparaissent autour de Neji. L'image 0 ne porte que le hook. La réplique de Neji vient pendant qu'il est encerclé.
