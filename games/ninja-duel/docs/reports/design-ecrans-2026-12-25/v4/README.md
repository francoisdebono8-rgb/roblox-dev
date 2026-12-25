# Vestiaire V4 : D1, D2, D3 (DESIGN, 25/12, 23 h)

Demande de François : partir du mélange (D), trois évolutions distinctes dans Figma, un prototype animé de la meilleure, et ce test : sans logo ni personnage, reconnaît-on encore Ninja Duel ? Rien n'est intégré dans `src/`. Pas de généralisation aux 31 écrans avant sa validation.

- **Figma** : fichier `jvF86M2S8er3cbXO6pP6Js`, pages « V4 : D1, D2, D3 » et « V4 : prototype de D3 » (7 états, 19 clics, Smart Animate). La page V3 (A, B, C, mélange) est gardée telle quelle.
- **Prototype complet** : `prototype_D3.html`, une seule page, sans connexion.
- **D1, minimalisme japonais** : le mur de l'atelier est la page. Une ligne d'encre, le trait rouge remplace la ligne sous le vêtement choisi.
- **D2, anime premium** : plan en biais, personnage en grand, vignette dessinée, titre tranché, poses en bandes de couleur, 5 % de trame.
- **D3, signature** : pas de panneau. Rideau de dix pans = rayons, vêtements sur la tringle, poses peintes sur des bandes de lin, rouleaux de tissu = teintes, le trait rouge porte le prix et sert de bouton. **C'est la proposition de DESIGN.**

## Langage (`langage.jpg`)
Le trait (un seul rouge à l'écran), la coupe (un coup de lame dans les titres et les icônes), la Porte (surface aux côtés qui s'écartent), « Lame » (alphabet à nous, A-Z 0-9), Manrope pour les noms, Inter pour le reste. Une couleur par vêtement.

## Durées, mesurées sur les ressorts du prototype (95 % du trajet)
Appui 91 ms, choix 171 ms, rayon 231 ms, caméra 421 ms. Aucun dépassement de la cible. Un nouveau clic repart de la position et de la vitesse en cours.

## Vrai, pas encore vrai
- L'atelier, le personnage et les vêtements sont des **rendus Blender**, pas des captures du jeu. La vue du village est une capture de la grande rue.
- Vignette = vêtement porté : les deux sortent du même maillage (`wear.py`, tissu simulé sur le corps en blocs du jeu, puis `fix_mesh.py`). Ces maillages ne sont **pas dans le jeu** et sont trop lourds tels quels (35 000 faces par manche) : à alléger.
- Poses : les clips de victoire du jeu, face à face. Le pouce de « Nice guy » est ajouté. Col, manche et joie sont de nouveaux gestes (`acts.py`).
- Dans le prototype, seuls Top et Victory ont une tringle garnie. Les autres rayons montrent le cadrage de la caméra. L'onglet Identity ne répond pas. Le personnage reprend la veste orange pour les poses.
- Téléphone : maquettes fixes à 844 × 390. Le prototype réduit la version ordinateur.

## Refaire
Dans l'ordre, dans un dossier de travail contenant aussi `tools/design/directions/` : `wear.py`, `fix_mesh.py`, `room.py`, `thumbs.py`, `frames.py`, `poses3.py`, `post.py`, puis `v4.py`, `boards.py`, `figproto.py`, `proto.py`. Les chemins `/tmp/dz` sont en dur.
