# Système graphique de Ninja Duel — dossier de passation (V6, 26/12)

Pour DEV, ANIMATEUR et CM. Tout ce qui est cité ici est dans la branche commune `claude/ninja-duel-2026-10-14` :
rien à redessiner, rien à demander à DESIGN pour l'utiliser. Aperçu de tout : [`planche.jpg`](planche.jpg).

- **Interrupteur** : `Shared/Config.UI4` (éteint en production), ou l'attribut `NinjaUI4` du workspace dans Studio. `PageKit.enabled()` le lit. (26/12, 17 h) `build.py` pose cet attribut dans les places Debug et Capture : la place commune s'ouvre sur ces écrans, et F3 montre ceux d'avant (`Client/DevPages`). Dans Studio, l'attribut décide, allumé ou éteint, quel que soit `Config.UI4`.
- **Identifiants Roblox** : aucun. Les images sont dans le code (`Ink*`) et se décodent en mémoire ; seule la police de lecture a un identifiant, `rbxassetid://12187365364` (Inter, au catalogue de Roblox).
- **Présentation seulement** : aucun de ces modules ne parle au serveur. Ils reçoivent des tables et rappellent des actions existantes.

## 1. Ce qui est fini, partiel, manquant

| Élément | Maquette | Dans le jeu | Reste |
|---|---|---|---|
| Vestiaire | V4, V5 | **fini** (`Dressing`) | passer les hauts en couches (ANIMATEUR) |
| Menu principal | `menu-B*` (choisie), `menu-A*` | **fini** (`PageMenu`, `MenuScene`) | avis de François |
| Interface du village | `hud-objectif`, `hud-repos`, `hud-parler` | **fini** (`VillageHud`, `TalkTag`, `MiniMap:paint`, `InkStreet`) | avis de François |
| Combat, portraits | `combat`, `combat-impact`, `combat-telephone` | non : dessins et visages prêts | à intégrer ensemble |
| Choix du combattant | `combattants` | non | **le héros de la maquette est un remplaçant** : mettre les corps des huit kits |
| Affiche, victoire, défaite | `affiche`, `victoire`, `defaite` | non | à intégrer ensemble |
| Dojo, progression | `dojo`, `progression` | non | à intégrer ensemble ; le dessin du parchemin est coupé au cou, à refaire avec la tête |
| Boutique, tournoi, réglages, chargement | V5 (31 écrans, Figma) | non | maquettes V6 à faire |

## 2. Ouvrir les maquettes dans Figma

Fichier du système et des 31 écrans V5 : https://www.figma.com/design/EYm5uHoYGYhZsjR93hx7ow

Les 22 maquettes V6 **ne sont pas encore dans ce fichier** : la formule de François donne vingt écritures par mois à Claude, elles sont consommées.
Elles sont dans `maquettes/`, en SVG à calques nommés, textes encore en texte. Glisser un `.svg` dans la page Figma suffit ; chaque groupe redevient un calque modifiable. Le `.jpg` à côté est le rendu attendu.
Cadres : 1600 × 900 (ordinateur), 844 × 390 (téléphone). Police à avoir : Inter.

## 3. La bibliothèque

| Dossier | Contenu | Dans le jeu |
|---|---|---|
| `icones/` | pictogrammes SVG, grille de 24 | `Ink.icon` (vestiaire) et `Ink.sign` (menu, village, combat) |
| `lame/` | l'alphabet des titres, 26 lettres, 10 chiffres, 6 signes | `Ink.word` |
| `marques/` | l'emblème, La Porte, le trait | `Ink.shape` : `mark`, `porte`, `trait`, `ligne` |
| `encres/` | coups de pinceau et lavis | `Ink.draw` |
| `illustrations/` | kunai, rouleau, tunique, La Porte, pièces | `Ink.draw` : `duels`, `techniques`, `dressing`, `map`, `shop` |
| `visages/` | 12 expressions SVG | `Ink.picture("face_<nom>")`, ou `actor:face(<nom>)` |
| `portraits/` | le joueur et un rival, 18 bustes PNG (pour les barres de combat et l'affiche) | pas encore |
| `carte/` | le village peint, 1024 | `Ink.draw(…, "village")`, posé par `MiniMap:paint` |
| `jetons.json` | couleurs, polices, temps, cadres, taille minimum | `Ink.C`, `Ink.FONT`, `PageKit.spring` |

Clés de `Ink.sign` : duels techniques dressing map shop settings way talk strike heavy dash jump guard sub run lock kunai close players fire water wind earth lightning trophy pin.
Clés de `Ink.icon` : arms aura back bottom cape chakra check chevron dye emote expression feet frame hair hairColor headband identity mask next ryo set title top turn victory.
Dessins de `Ink.draw` : stroke disc ring dots linen scrap ridges sp_duels sp_techniques sp_dressing sp_map sp_shop, teintés par la couleur donnée ; duels techniques dressing map shop village et `w_<entrée>_a|_b`, en couleurs (blanc).

### Trois règles
1. **Un seul rouge par écran** (`Ink.C.red`) : l'action, ou le curseur. Jamais un décor ni une erreur.
2. Sur le village : ivoire sur nuit. Dans une page : encre sur lin.
3. Pas de carte ni de cadre posé sur le jeu : un trait, un galet, une bande de lin, ou rien.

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
**Pour le HUD de combat** : partir de `combat.svg`. Portraits : `portraits/moi_*` et `rival_*` (calm au repos, focus au-dessus de la moitié de vie contestée, hurt au coup reçu, tired sous 25 %, rage et smug à la barre pleine). Pictogrammes prêts dans `Ink.sign`. Les temps de recharge se vident sur le signe lui-même, jamais dans un chiffre seul.

### Quatre pièges déjà réglés
- **Mémoire** : une image vivante (`EditableImage`) prend sur la réserve qui sert à construire les maillages du village. `Ink` fige chaque image et libère l'original ; faire pareil pour toute image nouvelle (`frozen` dans `Ink.luau`).
- **Boutons de Roblox** : `PageKit.bar()` dit où ils finissent, en haut à gauche. Ne rien mettre dessous ; aucune capture de Studio ne les montre.
- **Taille de l'écran** : suivre `AbsoluteSize` de la page, pas `ViewportSize` de la caméra, qui change une image trop tôt.
- **Panneaux de la rue** : `TalkTag.speaks(objet)` dit si l'étiquette parle déjà de lui ; le panneau s'efface (`HubClient:refreshMarkers`, prévenu par `TalkTag.changed`).

### Touches
Menu : N ou bas de la croix ouvre ; flèches, stick, croix choisissent ; Entrée, A ou un clic ouvrent ; N, B ou marcher ferment.

## 5. Pour l'ANIMATEUR
- `Client/MenuPoses` : huit poses d'attente (garde, regard au loin, pièce, sceau, doigt tendu), écrites par `tools/design/atelier_v6/poses6.py`. Tu peux les reprendre : garder les noms.
- `tools/design/atelier_v6/reach6.py` donne les angles d'un bras pour que la main arrive où l'on veut, sur le corps standard (articulations relevées dans Studio).
- `MenuScene.S.ACTS` : quelle pose, quel geste (`Emote.HandSeals`), quel visage, quel angle pour chaque entrée. Remplacer une pose par un clip se fait là, sans toucher au reste.
- Le visage dessiné est une plaque posée devant la tête (`PageActor:face`) : une image en mémoire ne s'affiche pas dans un `Decal`. Même chose à prévoir si tu veux ces visages en combat.
- `Client/Cloth` remplace six hauts et sept bas par des versions cousues pour le corps en blocs, dans les pages et dans la rue (`UI4` allumé seulement). **À remplacer par tes vêtements en couches** ; ce jour-là, `Cloth` et `ClothData1-10` partent.
- `OutfitDress.template` refait une tenue si son modèle a changé pendant qu'elle se construisait (la vieille tunique revenait dans le menu).

## 6. Pour le CM
- Fonds et vignettes : `illustrations/`, `encres/`, `portraits/`, `carte/` (PNG transparents) ; titres : les noms déjà coupés sont dans `maquettes/`, l'alphabet dans `lame/`.
- Couleurs : `jetons.json`. Nuit `#141A30`, ivoire `#F3EAD8`, bleu du pinceau `#4A66B8`, un seul rouge `#E84B3C`.
- Tout est à nous (DEC-064) : ni feuille, ni spirale, ni kanji. Ne pas en rajouter autour.
- Pour filmer : le menu ouvert sur « Techniques » (chakra dans les mains) et sur « Shop » (la pièce lancée) sont les deux plans qui bougent le plus.

## 7. Refaire ou modifier
Générateurs : `tools/design/atelier_v6/` (menu, village, combat, visages) et `atelier_v5/` (vestiaire, alphabet). Ne jamais corriger un fichier `InkArt*`, `InkPictures`, `InkData`, `MenuPoses` à la main : relancer son script.
Captures, vidéo, essais et limites : `docs/reports/design-ecrans-2026-12-25/v6/README.md`.
