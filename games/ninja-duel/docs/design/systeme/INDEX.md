# Système graphique de Ninja Duel : la référence (V8, 26/12)

Pour DEV, ANIMATEUR, CM et OUTILLEUR. La direction artistique V7 est validée par François et ne bouge plus ; la V8 la termine. Tout ce qui est cité ici est dans la branche commune `claude/ninja-duel-2026-10-14` : rien à redessiner, rien à demander à DESIGN pour l'utiliser. Aperçu de tout : [`planche.jpg`](planche.jpg).

| Je cherche | C'est ici |
|---|---|
| Où en est un écran, sur quoi me régler, avec quoi le construire | [`ECRANS.md`](ECRANS.md), une fiche par écran |
| Contrôler un écran que je viens de poser | [`CONTROLE.md`](CONTROLE.md) |
| Qui fait quoi pendant la phase commune, ce qui est fini, provisoire, manquant | [`TRANSMISSION.md`](TRANSMISSION.md) |
| Les personnages des écrans : contour, lumière, poses, visages | [`PERSONNAGES.md`](PERSONNAGES.md) |
| Le monde : la direction de chaque quartier, les bâtiments, les 24 lieux de duel, le début du jeu | [`MONDE.md`](MONDE.md) |
| Ce qui ne va pas dans le jeu entier, par importance | [`ENVIRONNEMENT.md`](ENVIRONNEMENT.md) |
| Chaque image de chaque écran, à part | [`RESSOURCES.md`](RESSOURCES.md) |
| Les images, les signes, les couleurs, les temps | § 3 et § 4 |
| Ce qui est pour l'ANIMATEUR, le CM | § 5, § 6 |

- **Interrupteur** : `Shared/Config` (`UI4`, éteint en production), ou l'attribut `NinjaUI4` du workspace dans Studio. `PageKit.enabled()` le lit. `build.py` pose cet attribut dans les places Debug et Capture : la place commune s'ouvre sur ces écrans, et F3 montre ceux d'avant (`Client/DevPages`). Dans Studio, l'attribut décide. `UI4Fight` peut retenir le combat seul.
- **Identifiants Roblox** : aucun. Les images sont dans le code (`Ink*`) et se décodent en mémoire ; seule la police de lecture a un identifiant, `rbxassetid://12187365364` (Inter, au catalogue de Roblox).
- **Présentation seulement** : aucun de ces modules ne décide rien. Ils reçoivent des tables et rappellent des actions existantes.

## 1. L'état de chaque écran, et l'ordre

**Règle.** *En jeu* : la référence est le jeu. *À intégrer* : la référence est son `.svg` et `mesures.json`, repris tels quels. Un écart nécessaire se dit dans la boîte de DESIGN avant d'être fait.

| Ordre | Moment du premier parcours | Écran | État | Contrôle |
|---|---|---|---|---|
| | Village | objectif, cartes, étiquettes | **en jeu** | vu dans Studio, ordinateur et téléphone |
| | Menu | menu principal | **en jeu** | vu dans Studio, ordinateur et téléphone |
| | Menu | vestiaire | **en jeu** | vu dans Studio, ordinateur et téléphone |
| 1 | Choix du combattant | `combattants` | **posé** (DEV, 27/12), avec les maîtres du jeu tels quels | conforme sans Studio, ordinateur et téléphone ; ce qu'on dit de l'autre joueur et le temps qui reste : à juger ; Studio à faire |
| 2 | VS | `affiche` | **posée** (DEV, 26/12) | vue dans Studio, ordinateur et téléphone ; nom corrigé le 27/12, à revoir en vrai duel |
| 3 | Combat | `combat`, `combat-impact` | **posé** (DEV, 26/12) | vu dans un vrai duel ; « K.O. » refait le 27/12, à revoir |
| 4 | Victoire, défaite | `victoire`, `defaite` | **posées** (DEV, 26/12) | vues dans Studio, ordinateur ; défaite aussi en téléphone simulé |
| 5 | Progression | `passage-de-rang`, `progression` | **posées** (DEV, 26/12) | vus dans Studio ; `progression` : tête entière depuis le 27/12, à revoir |
| 6 | Progression | `nouvelle`, `niveau` | **posées** (DEV, 26/12) | vues dans Studio, ordinateur et téléphone |
| 7 | Techniques | `dojo`, `dojo-apprise`, `dojo-style`, `dojo-arts` | **posées** (DEV, 27/12), avec les signes, sans les dessins ; les trois dernières sont **validées par François (27/12)** sur maquette | conformes sans Studio, ordinateur et téléphone ; ordre des touches et des lignes : à juger ; Studio à faire |
| 8 | Arrivée | `chargement`, `dialogue`, `premier-combat` | **posés** (DEV, 26/12) | `chargement`, `dialogue` vus dans Studio, ordinateur : conformes ; `premier-combat` conforme sans Studio |
| 8 | Arrivée | `creation` | **posée** (DEV, 27/12) | conforme sans Studio ; quatre onglets, tous acceptés par DESIGN (27/12) ; Studio à faire |
| 8 | Arrivée | `choix-maitre-arrivee`, `choix-maitre` | **posés** (DEV, 27/12) | conformes sans Studio, ordinateur et téléphone ; la suite après le oui (premier duel) n'était pas dessinée : à juger ; Studio à faire |
| 9 | Duels | `defi` | **posée** (DEV, 26/12) | vu dans Studio, ordinateur et téléphone ; tête entière depuis le 27/12, à revoir |
| 9 | Duels | `duels` | **posé** (DEV, 27/12) | conforme sans Studio, écarts dans la boîte ; Studio à faire |
| 9 | Duels | `joueurs`, `classement` | **posés** (DEV, 27/12) | conformes sans Studio, ordinateur et téléphone ; les quatre tableaux ajoutés : à juger ; la feuille du code d'un ami n'est pas dessinée ; Studio à faire |
| 10 | Tournoi | `tournoi` | **posée** (DEV, 27/12) | conforme sans Studio, ordinateur et téléphone ; ce que dit l'autre à la place du lieu, gagné et perdu : à juger ; Studio à faire |
| 10 | Tournoi | `inscription` | **posée** (DEV, 27/12) | conforme sans Studio, ordinateur et téléphone ; les trois murs, leurs colonnes et ce qui vient avec une pièce : à juger ; Studio à faire |
| 11 | Achats | `marche`, `achat`, `achat-fait` | **posés** (DEV, 27/12) | conformes sans Studio, ordinateur et téléphone ; le septième mot et les murs : à juger ; Studio à faire |
| 11 | Achats | `boutique` | **posée** (DEV, 27/12) | conforme sans Studio, ordinateur et téléphone ; les prix se lisent chez Roblox ; les quatre autres mots et le code : à juger ; Studio à faire |
| 12 | Partout | `annonces` | **posées** (DEV, 26/12) | une à la fois, sur la ligne de l'objectif ; Studio à faire |
| 12 | Partout | `confirmation`, `erreur`, `verrouille` | **prêtes** (DEV, 26/12) | une seule page, `PageAsk` ; sert pour quitter le tournoi, les autres pages la prendront ; `confirmation` vue dans Studio ; les trois conformes sans Studio, ordinateur et téléphone |
| 12 | Partout | `choix` | **posé** (DEV, 27/12) | conforme sans Studio, ordinateur et téléphone ; écarts dans la boîte ; Studio à faire |
| 12 | Partout | `reglages` | **posés** (DEV, 27/12) | conformes sans Studio, ordinateur et téléphone ; le lin où écrire une ligne n'était pas dessiné : à juger ; la cloche : à écouter dans Studio |
| 12 | Partout | `commandes` | **posées** (DEV, 27/12) | conformes sans Studio, clavier, manette et téléphone ; la cinquième ligne et les enchaînements au téléphone : à juger ; Studio à faire |

François a validé la direction de la V8 le 26/12 au soir : plus de refonte générale. Sa priorité est la qualité des personnages ([`PERSONNAGES.md`](PERSONNAGES.md)).

**Une maquette n'est pas une promesse.** Trois choses ne rendront pas pareil dans Roblox :
- *le flou du terrain derrière une page* : un `BlurEffect` floute toute la vue, donc aussi un personnage posé dans le monde. Le mettre dans un `ViewportFrame`, ou se passer de flou ;
- *le contour d'encre et l'ombre en aplat des personnages* : dessinés dans Blender pour la maquette. Sur une page du jeu, le vrai corps est encré par `Client/InkBody` : le contour y est, l'ombre reste un dégradé doux, pas un aplat ;
- *le petit texte sur téléphone* : Roblox lisse moins bien. À juger sur un vrai téléphone.

## 2. Ouvrir une maquette, lire ses mesures

- `maquettes/a-integrer/mesures.json` : pour chaque écran, chaque calque avec sa place (`x`, `y` du coin haut gauche, `l`, `h`), son angle, sa couleur, son opacité ; pour un texte : ses mots, son corps, sa graisse, son calage. Mesuré dans le rendu, pas estimé. Diviser par le `cadre` donne une échelle.
- Le `.svg` a des calques nommés et des textes encore en texte : le glisser dans une page Figma suffit. Le `.jpg` à côté est le rendu attendu.
- `maquettes/integrees/` : gardées pour l'histoire, dépassées par le jeu.
- Fichier Figma du système et des 31 écrans V5 : https://www.figma.com/design/EYm5uHoYGYhZsjR93hx7ow. Les maquettes V6 à V8 n'y sont pas : le quota mensuel de la formule gratuite est consommé, en écriture comme en lecture. Chaque `.svg` se glisse dans une page Figma et y garde ses calques nommés et ses textes.

## 3. La bibliothèque

| Dossier | Contenu | Dans le jeu |
|---|---|---|
| `icones/` | pictogrammes SVG, grille de 24 | `Ink.icon` (vestiaire) et `Ink.sign` (menu, village, combat) |
| `lame/` | l'alphabet des titres, 26 lettres, 10 chiffres, 6 signes | `Ink.word` |
| `marques/` | l'emblème, La Porte, le trait | `Ink.shape` : `mark`, `porte`, `trait`, `ligne` |
| `encres/` | coups de pinceau et lavis | `Ink.draw` |
| `illustrations/` | kunai, rouleau, tunique, La Porte, pièces, cloche | `Ink.draw` : `duels`, `techniques`, `dressing`, `map`, `shop`, `settings` |
| `illustrations/techniques/` | **à refaire** (figure trop proche d'un personnage connu) | `Ink.draw` : `tech_phoenix_flower`, `tech_great_fireball`, `tech_wire_trap`, `tech_chidori`, `tech_curse_mark` (`InkTech`, ouvert seulement par la page qui les montre) |
| `illustrations/auras/` | les dix auras avec lui (`Aura…`), et sans lui (`fond-…`), le chakra en blanc à teinter | `Ink.picture("Aura…")` (`InkAura`), `Ink.picture("Flare…")` (`InkFlare`) |
| `illustrations/personnages/` | villageois, rivaux, tenues, en pied et en buste | non : dans le jeu, de vrais corps (`PageActor`) |
| `visages/` | 12 expressions SVG | `Ink.picture("face_<nom>")`, ou `actor:face(<nom>)` |
| `portraits/` | le joueur et un rival, 18 bustes PNG | non, exprès : dans le jeu, le portrait est la vraie tête du joueur avec un de nos visages (§ 4) |
| `carte/` | le village peint, 1024 | `Ink.draw(…, "village")`, posé par `MiniMap:paint` |
| `jetons.json` | couleurs, polices, temps, cadres, taille minimum | `Ink.C`, `Ink.FONT`, `PageKit.spring` |

`lock` est la visée du combat, `padlock` le cadenas de ce qui n'est pas débloqué.
Clés de `Ink.sign` : duels techniques dressing map shop settings way talk strike heavy dash jump guard sub run lock padlock kunai here close players fire water wind earth lightning trophy pin grab tool awaken eye clone sand.
Clés de `Ink.icon` : arms aura back bottom cape chakra check chevron dye emote expression feet frame hair hairColor headband identity mask next ryo set title top turn victory.
(V8) `grab` saisir, `tool` l'outil, `awaken` l'éveil, `eye` une technique de regard, `clone` un double, `sand` le sable : demandés par le DEV pour le combat.
Dessins de `Ink.draw` : stroke disc ring dots linen scrap ridges sp_duels sp_techniques sp_dressing sp_map sp_shop sp_settings, teintés par la couleur donnée ; duels techniques dressing map shop settings village et `w_<entrée>_a|_b`, en couleurs (blanc).

### Quatre règles
1. **Un seul rouge par écran** (`Ink.C.red`) : l'action, ou le curseur. Jamais un décor ni une erreur.
2. Sur le village : ivoire sur nuit. Dans une page : encre sur lin.
3. **La police découpée et le coup de pinceau rouge sont réservés aux grands moments** : le nom de la page, la victoire, un rang. Tout ce qui se lit (entrées, prix, états, noms des techniques, aides) est en Inter.
4. Pas de carte ni de cadre posé sur le jeu : un trait, un galet, une bande de lin, ou rien.

## 4. Pour le DEV : s'en servir

Le lettrage, un pictogramme, un trait :
```lua
local I=require(script.Parent.Ink)
local titre=I.word(parent,32,I.C.ivory,{Position=UDim2.fromOffset(40,24)}) ; titre.set("DUELS") -- titre.width : sa largeur
I.sign(parent,"fire",28,I.C.ivory)                                   -- un pictogramme, 28 px
I.draw(parent,"stroke",I.C.night,{Size=UDim2.fromOffset(420,86)})    -- un coup de pinceau, il apparaît quand il est prêt
I.text(parent,"Try on what you own",16,"half",I.C.haze)
```
`I.word(…).set(texte,false)` écrit sans la coupe. `Ink.art` et `Ink.picture` attendent la première fois : les appeler dans un `task.spawn`, ou préparer avec `Preload.GROUPS` (`InkArt`, `AtelierData`, `ClothData` y sont).

Un mouvement qui se reprend à tout moment :
```lua
local s={x=0,v=0}
RunService.RenderStepped:Connect(function(dt) local bouge=K.spring(s,ouvert and 1 or 0,.34,dt) ; page.Position=UDim2.fromScale(s.x-1,0) end)
```
`K.spring` ne dépasse jamais son but et saute à la fin quand « réduire les mouvements » est coché.

Le personnage d'une page :
```lua
local a=Actor.new(dossier,CFrame.new(sol)) ; a.stance=true ; a.ground=true ; a.breath=true
a:dress(ids,teinte) ; a:face("focus") ; a:play({"Emote.HandSeals"}) ; a:pose({{"Guard",.2},{"GuardLow",.7}})
-- chaque image : a:step()          fin : a:gone()
```

| Module | Appelé par | Reçoit | Rappelle |
|---|---|---|---|
| `PageMenu` | `InkHud:setOpen`, `InkHud:fill` | `show(on)`, `fill(d)` (nom, rang, Ryō, objectif, lieu) | `actions.duels`, `tree`, `dressing`, `map`, `shop`, `settings`, `way` (sinon `map`), `ranks`, `toggle` |
| `MenuScene` | `PageMenu` | `show(on,clé)`, `act(clé)` | rien ; `holding` : la caméra est à elle (`HubClient` la lui laisse) |
| `VillageHud` | `InkHud` | `place`, `fill`, `say`, `entered`, `show` | `actions.toggle` |
| `TalkTag` | `HubClient` | `start()`, `stop()` | l'invite elle-même (`ProximityPrompt`) |
| `MiniMap:paint` | `HubClient` | rien | rien |
| `Dressing` | `HubClient` | inchangé (V5) | inchangé |

**Pour remplacer un ancien écran** : garder ses données et ses actions, ne construire que quand `PageKit.enabled()`. Exemples dans l'ordre de simplicité : `VillageHud`, `PageMenu`, `Dressing`.
### Ce qui reste du combat et de la progression
1. **Caméra** (`Camera.luau`, réglage au sol aujourd'hui : distance 12,5, hauteur 3,6, champ 64). La maquette a été cadrée dans Studio à **9 à 10 studs, hauteur 3,3 à 3,5, champ 48 à 50**. C'est un point de départ : à régler en jouant, avec un recul quand les deux s'éloignent.
2. **Sol.** Les pavés prennent trop de place : ramener le contraste de leurs joints à 40 % environ, sans toucher à la teinte. C'est ce qui est peint sur la maquette de combat.
3. **HUD.** Portrait : la tête du vrai personnage dans un `ViewportFrame`, avec `Ink.picture("face_<nom>")` posé devant. *calm* au repos, *focus* en garde, *hurt* au coup reçu (0,35 s), *tired* sous 25 % de vie, *smug* quand l'ultime est prêt, *rage* pendant qu'il part. Une recharge se vide sur le galet lui-même, avec les secondes au milieu. L'ultime dit pourquoi il ne part pas, avec les mots qui existent déjà (`UI.ultimateScroll`).
4. **Passage de rang**, 2,4 s, passable d'un appui dès la première image : 0 la vieille plaque se fend (0,18) ; 0,25 la nouvelle est frappée (arrêt sur image 0,10, un son de métal) ; 0,45 le nom se coupe ; 0,75 il lève le poing (`Win`) ; 1,1 les gains tombent un par un (0,12 d'écart).

### Les temps, partout les mêmes
Appui 90 ms, choix 180, changement de rayon 220, coup de pinceau 280, page 340 à l'ouverture et 240 à la fermeture. Tout passe par `K.spring` : pas de rebond, et un geste nouveau reprend le mouvement là où il en est. Aucune entrée n'attend la fin d'une animation.
Sons (`PageKit.SOUND`, tous au catalogue de Roblox, chargés et mesurés dans Studio) : pinceau, papier, tissu, nœud, bois, ouverture, fermeture.

### Les pièges déjà réglés
- **Mémoire** : une image vivante (`EditableImage`) prend sur la réserve qui sert à construire les maillages du village. `Ink` fige chaque image et libère l'original ; faire pareil pour toute image nouvelle (`frozen` dans `Ink.luau`).
- **Un `TextSize` de Roblox est la hauteur de la ligne** : un corps d'Inter lu dans `mesures.json` s'y multiplie par 1,21 (relevé du DEV).
- **Boutons de Roblox** : `PageKit.bar()` dit où ils finissent, en haut à gauche. Ne rien mettre dessous ; aucune capture de Studio ne les montre.
- **Taille de l'écran** : suivre `AbsoluteSize` de la page, pas `ViewportSize` de la caméra, qui change une image trop tôt.
- **Panneaux de la rue** : `TalkTag.speaks(objet)` dit si l'étiquette parle déjà de lui ; le panneau s'efface (`HubClient:refreshMarkers`, prévenu par `TalkTag.changed`).
- **`InkSkin` retourne les couleurs** des anciennes pages : toute encre sombre devient crème, y compris sur une image. Une page neuve à lui cacher : son nom dans `S:skipped`, ou l'attribut `OwnColors` sur chaque élément.
- **Vêtements en couches sur un corps neuf** : le moteur les ajuste quelques images après l'avoir vu ; d'ici là il est nu. `PageActor` garde l'ancien corps par-dessus 0,22 s (`A.FRESH`), et le menu garde le vrai corps du joueur le même temps. Faire pareil pour tout corps qu'on montre d'un coup (affiche, victoire).

### Touches
Menu : N ou bas de la croix ouvre ; flèches, stick, croix choisissent ; Entrée, A ou un clic ouvrent ; N, B ou marcher ferment.

## 5. Pour l'ANIMATEUR
- `Client/MenuPoses` : les poses d'attente du menu, celles du vestiaire (`Down`, `Heel`, `Fist`, `Over`, `SideA/B`) et des grands moments (`Win`, `Kneel`), écrites par `tools/design/atelier_v6/poses6.py`. Tu peux les reprendre : garder les noms.
- `tools/design/atelier_v6/reach6.py` donne les angles d'un bras pour que la main arrive où l'on veut, sur le corps standard (articulations relevées dans Studio).
- `MenuScene.S.ACTS` : quelle pose, quel geste (`Emote.HandSeals`), quel visage, quel angle pour chaque entrée. Remplacer une pose par un clip se fait là, sans toucher au reste.
- Le visage dessiné est une plaque posée devant la tête (`PageActor:face`) : une image en mémoire ne s'affiche pas dans un `Decal`. Même chose à prévoir si tu veux ces visages en combat.
- `Client/Cloth` remplace six hauts et sept bas par des versions cousues pour le corps en blocs, dans les pages et dans la rue (`UI4` allumé seulement). **À remplacer par tes vêtements en couches** ; ce jour-là, `Cloth` et `ClothData1-10` partent.
- `OutfitDress.template` refait une tenue si son modèle a changé pendant qu'elle se construisait (la vieille tunique revenait dans le menu).

- **Défauts vus de près sur les vêtements en couches** (menu et vestiaire) : la tunique montre des pointes au col, à l'ourlet et aux emmanchures ; le pantalon sombre traverse les sandales et les bottes ; mes hauts cousus s'ouvrent à l'aisselle dans les poses de combat.

- **(V8) Les vraies auras sont presque invisibles en plein jour** : flammes de 0,4 à 0,6 stud, à moitié transparentes, qui éclairent au lieu de colorer (`MeritAuraFX`, `ShopAuraFX`). Au vestiaire, le dessin derrière lui les montre ; dans la rue, le joueur qui a payé 6 000 Ryō ne voit presque rien. À rapprocher des dix dessins : `illustrations/auras/`. Essai fait sans les images du jeu (un fichier local ne les reçoit pas) : à confirmer dans la place commune.
- **Poses qui s'ajoutent** (V8) : `Gather`, `Power`, `PowerOn`, `Palm`, `PalmOn`, `Cross`, `CrossOn`.

## 6. Pour le CM
- Fonds et vignettes : `illustrations/`, `encres/`, `portraits/`, `carte/` (PNG transparents) ; titres : les noms déjà coupés sont dans `maquettes/`, l'alphabet dans `lame/`.
- Couleurs : `jetons.json`. Nuit `#141A30`, ivoire `#F3EAD8`, bleu du pinceau `#4A66B8`, un seul rouge `#E84B3C`.
- Tout est à nous (DEC-064) : ni feuille, ni spirale, ni kanji. Ne pas en rajouter autour.
- Pour filmer : le menu ouvert sur « Techniques » (chakra dans les mains) et sur « Shop » (la pièce lancée) sont les deux plans qui bougent le plus.

## 7. Refaire ou modifier
Générateurs : `tools/design/atelier_v6/` (menu, village, combat, visages, techniques : `powers6.py` puis `tech6.py` ; écrans à intégrer : `screens7.py`, `screens8.py` ; auras : `auras6.py`) et `atelier_v5/` (vestiaire, alphabet). Ne jamais corriger un fichier `InkArt*`, `InkPictures`, `InkData`, `MenuPoses` à la main : relancer son script.
Tout refaire depuis le dépôt seul : `sh tools/design/preparer.sh tout` (essayé le 26/12 sur un établi vide, jusqu'au bout ; le paquet `InkArt` en ressort identique).
Captures, films, essais et limites : `docs/reports/design-ecrans-2026-12-25/v8/README.md`.
Référence Git : le commit `INBOX-DESIGN-V8` de la branche commune `claude/ninja-duel-2026-10-14`.
