# Système graphique de Ninja Duel — dossier de passation (V7, 26/12)

Pour DEV, ANIMATEUR et CM. Tout ce qui est cité ici est dans la branche commune `claude/ninja-duel-2026-10-14` :
rien à redessiner, rien à demander à DESIGN pour l'utiliser. Aperçu de tout : [`planche.jpg`](planche.jpg).

- **Interrupteur** : `Shared/Config.UI4` (éteint en production), ou l'attribut `NinjaUI4` du workspace dans Studio. `PageKit.enabled()` le lit. (26/12, 17 h) `build.py` pose cet attribut dans les places Debug et Capture : la place commune s'ouvre sur ces écrans, et F3 montre ceux d'avant (`Client/DevPages`). Dans Studio, l'attribut décide, allumé ou éteint, quel que soit `Config.UI4`.
- **Identifiants Roblox** : aucun. Les images sont dans le code (`Ink*`) et se décodent en mémoire ; seule la police de lecture a un identifiant, `rbxassetid://12187365364` (Inter, au catalogue de Roblox).
- **Présentation seulement** : aucun de ces modules ne parle au serveur. Ils reçoivent des tables et rappellent des actions existantes.

## 1. Dans le jeu, ou en maquette

**Règle.** Un écran « dans le jeu » : la référence est le jeu, pas sa maquette. Un écran « à intégrer » : la référence est son `.svg` et `mesures.json`. DEV reprend ces réalisations telles quelles. Un écart nécessaire se dit dans la boîte de DESIGN avant d'être fait, pas après.

| Écran | État | Où | Reste |
|---|---|---|---|
| Menu principal (B) | **dans le jeu**, vu dans Studio | `PageMenu`, `MenuScene`, `MenuPoses` | l'avis de François, un vrai téléphone, une vraie manette |
| Vestiaire | **dans le jeu**, vu dans Studio | `Dressing`, `PageActor`, `OutfitDress` | les vêtements en couches de l'ANIMATEUR |
| Village : objectif, carte ronde, grande carte, étiquettes | **dans le jeu**, vu dans Studio | `VillageHud`, `MiniMap` (`inkBig` pour la grande), `TalkTag`, `InkStreet` | l'étiquette de parole à voir à l'œil (les captures de Studio ne la montrent pas) |
| Combat : l'écran | **posé dans le jeu** (DEV, 26/12), dessiné avec le vrai code, pas encore vu dans Studio | `FightHud`, `FightTouch` (téléphone) ; `tests/FightHud` le compare à `mesures.json` | trois signes à dessiner (boîte de réception, 26/12), l'éclat du coup |
| Combat : caméra et sol | à intégrer | `combat*`, `combat-impact*` | § 4, points 1 et 2 |
| Techniques (dojo) | à intégrer | `dojo*` ; les cinq dessins du Vengeur sont déjà dans le code (`Ink.draw`, clés `tech_…`) | les dessins des sept autres combattants |
| Progression | **posée dans le jeu** (DEV, 26/12), dessinée avec le vrai code, pas encore vue dans Studio | `RankPath` (les duels s'ouvrent dessus), `RankPlate` ; `tests/RankPath` la compare à `mesures.json` | « Other duels » : la page d'avant (classement, les huit, joueurs, tournoi) à redessiner |
| Passage de rang | **posé dans le jeu** (DEV, 26/12), dessiné avec le vrai code, pas encore vu dans Studio | `RankUp`, `RankPlate` ; `tests/RankUp` le compare à `mesures.json` | le son de métal à choisir dans Studio |
| Choix du combattant | à intégrer | `combattants*` | la pose de chacun des huit |
| Victoire, défaite | **posé dans le jeu** (DEV, 26/12), dessiné avec le vrai code, pas encore vu dans Studio | `FightEnd` ; `tests/FightEnd` le compare à `mesures.json` | le vrai corps, le flou et le gris à voir dans Studio |
| Affiche | **posée dans le jeu** (DEV, 26/12), dessinée avec le vrai code, pas encore vue dans Studio | `FightPoster` (l'affiche quand on l'a défié ; ses mots seuls avant un autre duel ; les manches, BEGIN) ; `tests/FightPoster` | les deux vrais corps à voir dans Studio ; affiche ou poses d'entrée pour tous les duels : à DESIGN de dire |
| Boutique, tournoi, réglages, chargement | V5 seulement (Figma) | | à redessiner dans ce langage |

Chaque écran à intégrer existe en ordinateur (1600 × 900) et en téléphone (844 × 390, suffixe `-telephone`).

**Une maquette n'est pas une promesse.** Trois choses ne rendront pas pareil dans Roblox :
- *le flou du terrain derrière une page* : un `BlurEffect` floute toute la vue, donc aussi un personnage posé dans le monde. Le mettre dans un `ViewportFrame`, ou se passer de flou ;
- *le contour d'encre et l'ombre en aplat des personnages* : dessinés dans Blender pour la maquette. Dans le jeu, c'est le vrai corps du joueur, éclairé par la scène, comme dans le menu ;
- *le texte très gras de 11 à 12 px sur téléphone* : Roblox lisse moins bien. À juger sur un vrai téléphone.

## 2. Ouvrir une maquette, lire ses mesures

- `maquettes/a-integrer/mesures.json` : pour chaque écran, chaque calque avec sa place (`x`, `y` du coin haut gauche, `l`, `h`), son angle, sa couleur, son opacité ; pour un texte : ses mots, son corps, sa graisse, son calage. Mesuré dans le rendu, pas estimé. Diviser par le `cadre` donne une échelle.
- Le `.svg` a des calques nommés et des textes encore en texte : le glisser dans une page Figma suffit. Le `.jpg` à côté est le rendu attendu.
- `maquettes/integrees/` : gardées pour l'histoire, dépassées par le jeu.
- Fichier Figma du système et des 31 écrans V5 : https://www.figma.com/design/EYm5uHoYGYhZsjR93hx7ow. Les maquettes V6 et V7 n'y sont pas (quota d'écriture mensuel de la formule de François consommé).

## 3. La bibliothèque

| Dossier | Contenu | Dans le jeu |
|---|---|---|
| `icones/` | pictogrammes SVG, grille de 24 | `Ink.icon` (vestiaire) et `Ink.sign` (menu, village, combat) |
| `lame/` | l'alphabet des titres, 26 lettres, 10 chiffres, 6 signes | `Ink.word` |
| `marques/` | l'emblème, La Porte, le trait | `Ink.shape` : `mark`, `porte`, `trait`, `ligne` |
| `encres/` | coups de pinceau et lavis | `Ink.draw` |
| `illustrations/` | kunai, rouleau, tunique, La Porte, pièces, cloche | `Ink.draw` : `duels`, `techniques`, `dressing`, `map`, `shop`, `settings` |
| `illustrations/techniques/` | ce que fait chaque technique du Vengeur | `Ink.draw` : `tech_phoenix_flower`, `tech_great_fireball`, `tech_wire_trap`, `tech_chidori`, `tech_curse_mark` (`InkTech`, ouvert seulement par la page qui les montre) |
| `visages/` | 12 expressions SVG | `Ink.picture("face_<nom>")`, ou `actor:face(<nom>)` |
| `portraits/` | le joueur et un rival, 18 bustes PNG | non, exprès : dans le jeu, le portrait est la vraie tête du joueur avec un de nos visages (§ 4) |
| `carte/` | le village peint, 1024 | `Ink.draw(…, "village")`, posé par `MiniMap:paint` |
| `jetons.json` | couleurs, polices, temps, cadres, taille minimum | `Ink.C`, `Ink.FONT`, `PageKit.spring` |

`lock` est la visée du combat, `padlock` le cadenas de ce qui n'est pas débloqué.
Clés de `Ink.sign` : duels techniques dressing map shop settings way talk strike heavy dash jump guard sub run lock padlock kunai here close players fire water wind earth lightning trophy pin.
Clés de `Ink.icon` : arms aura back bottom cape chakra check chevron dye emote expression feet frame hair hairColor headband identity mask next ryo set title top turn victory.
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
### Les quatre chantiers du combat et de la progression
1. **Caméra** (`Camera.luau`, réglage au sol aujourd'hui : distance 12,5, hauteur 3,6, champ 64). La maquette a été cadrée dans Studio à **9 à 10 studs, hauteur 3,3 à 3,5, champ 48 à 50**. C'est un point de départ : à régler en jouant, avec un recul quand les deux s'éloignent.
2. **Sol.** Les pavés prennent trop de place : ramener le contraste de leurs joints à 40 % environ, sans toucher à la teinte. C'est ce qui est peint sur la maquette de combat.
3. **HUD.** Portrait : la tête du vrai personnage dans un `ViewportFrame`, avec `Ink.picture("face_<nom>")` posé devant. *calm* au repos, *focus* en garde, *hurt* au coup reçu (0,35 s), *tired* sous 25 % de vie, *smug* quand l'ultime est prêt, *rage* pendant qu'il part. Une recharge se vide sur le galet lui-même, avec les secondes au milieu. L'ultime dit pourquoi il ne part pas, avec les mots qui existent déjà (`UI.ultimateScroll`).
4. **Passage de rang**, 2,4 s, passable d'un appui dès la première image : 0 la vieille plaque se fend (0,18) ; 0,25 la nouvelle est frappée (arrêt sur image 0,10, un son de métal) ; 0,45 le nom se coupe ; 0,75 il lève le poing (`Win`) ; 1,1 les gains tombent un par un (0,12 d'écart).

### Les temps, partout les mêmes
Appui 90 ms, choix 180, changement de rayon 220, coup de pinceau 280, page 340 à l'ouverture et 240 à la fermeture. Tout passe par `K.spring` : pas de rebond, et un geste nouveau reprend le mouvement là où il en est. Aucune entrée n'attend la fin d'une animation.
Sons (`PageKit.SOUND`, tous au catalogue de Roblox, chargés et mesurés dans Studio) : pinceau, papier, tissu, nœud, bois, ouverture, fermeture.

### Six pièges déjà réglés
- **Mémoire** : une image vivante (`EditableImage`) prend sur la réserve qui sert à construire les maillages du village. `Ink` fige chaque image et libère l'original ; faire pareil pour toute image nouvelle (`frozen` dans `Ink.luau`).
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
- **À dessiner avec toi** : les techniques des sept autres combattants. `tools/design/atelier_v6/powers6.py` est le modèle : une pose, un effet, la même encre.

## 6. Pour le CM
- Fonds et vignettes : `illustrations/`, `encres/`, `portraits/`, `carte/` (PNG transparents) ; titres : les noms déjà coupés sont dans `maquettes/`, l'alphabet dans `lame/`.
- Couleurs : `jetons.json`. Nuit `#141A30`, ivoire `#F3EAD8`, bleu du pinceau `#4A66B8`, un seul rouge `#E84B3C`.
- Tout est à nous (DEC-064) : ni feuille, ni spirale, ni kanji. Ne pas en rajouter autour.
- Pour filmer : le menu ouvert sur « Techniques » (chakra dans les mains) et sur « Shop » (la pièce lancée) sont les deux plans qui bougent le plus.

## 7. Refaire ou modifier
Générateurs : `tools/design/atelier_v6/` (menu, village, combat, visages, techniques : `powers6.py` puis `tech6.py` ; écrans à intégrer : `screens7.py`) et `atelier_v5/` (vestiaire, alphabet). Ne jamais corriger un fichier `InkArt*`, `InkPictures`, `InkData`, `MenuPoses` à la main : relancer son script.
Captures, vidéo, essais et limites : `docs/reports/design-ecrans-2026-12-25/v7/README.md`.
Référence Git : commit `54a50877` de la branche commune `claude/ninja-duel-2026-10-14` (code `3ebfee93`).
