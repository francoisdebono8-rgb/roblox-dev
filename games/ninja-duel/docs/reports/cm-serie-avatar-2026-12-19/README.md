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
| 2 (20/12) | **WATCH THE SAND** | rue du marché | Sasuke (`Lion`) | Gaara | « You can't run. » → « Didn't need to. » | **Q** (○) quand le sable l'attrape : une bûche reste à sa place ; **2** (R1 + △) : le Chidori |
| 3 (20/12) | **FIND HIM** | terrain d'entraînement | Kakashi (`Copycat`) | Sasuke | « Too slow. » → « Too slow. » | **Z + Q** (L2 + ○) : sous terre, puis derrière lui ; **C + 2 › 3** (L2 + R1 + △ › ○) : une main de terre lui tient les pieds |

**Ce qui vient de scènes déjà vérifiées par le DEV :**
- le clip 1 reprend `NejiGround` (la foule, le Kaiten, le clone du sol, le K.O.), décalé de 0,5 s pour la réplique ;
- le clip 3 reprend `Bells` (la boule de feu dans le vide, la sortie derrière, la main), décalé de 0,7 s.

**À essayer d'abord dans Studio (clip 2) :**
- **La bûche :** le jeu affiche « BOUND • Q TO ESCAPE », et l'enterrement n'a pas lieu si on s'échange à temps (`Techniques.bindInSand`). Je n'ai pas encore vu à quoi ça ressemble.
- **Le Chidori :** il faut vérifier qu'il traverse la défense de sable de Gaara.
- Si l'un des deux ne rend pas bien, je remplace le clip et je le dis à François.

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

**2. WATCH THE SAND**
- Titre : `Gaara's sand caught… a log 🪵 #roblox #naruto`
- Description : `Gaara's Sand Coffin grabs my avatar… one press of Q and a log takes my place in the sand. Then the Chidori (key 2). 🎮 Your own Roblox avatar can do this in Ninja Duel, free on Roblox (search "Ninja Duel"). Part 3 tomorrow. Which jutsu next? 👇 Discord: discord.gg/mJ6Gyax7W · TikTok: @ninja.duel.game #roblox #naruto #gaara #anime #ninjaduel #shorts`
- Tags : `roblox, naruto, ninja duel, roblox naruto, gaara, sand coffin, substitution jutsu, chidori, roblox anime, anime fighting game`
- TikTok : `It was a log 🪵 Your Roblox avatar can do this in Ninja Duel, free on Roblox #roblox #naruto #gaara #robloxanime #ninjaduel #fyp`
- Commentaire épinglé : `Which jutsu should my avatar try next? 👇`

**3. FIND HIM**
- Titre : `Too slow. 🔥 #roblox #naruto`
- Description : `Sasuke's Great Fireball hits an empty spot: my avatar went under the ground (Z + Q with Kakashi's kit), came out behind him, and an earth hand grabbed his feet (C + 2 → 3). 🎮 Your own Roblox avatar can do this in Ninja Duel, free on Roblox (search "Ninja Duel"). Which jutsu next? 👇 Discord: discord.gg/mJ6Gyax7W · TikTok: @ninja.duel.game #roblox #naruto #sasuke #kakashi #ninjaduel #shorts`
- Tags : `roblox, naruto, ninja duel, roblox naruto, sasuke, kakashi, doton, headhunter, fireball, roblox anime, anime fighting game`
- TikTok : `Find him 👀 Your Roblox avatar can do this in Ninja Duel, free on Roblox #roblox #naruto #sasuke #kakashi #robloxanime #ninjaduel #fyp`
- Commentaire épinglé : `Which jutsu should my avatar try next? 👇`

**Musique :** une musique phonk de la bibliothèque de l'appli, entre 15 et 20 % du volume. Son temps fort doit tomber sur la touche du coup principal.

**Avant de publier :** les Shorts promettent que tout cela se joue. La version en ligne du jeu doit donc contenir ces coups, publiée avec l'accord de François.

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
