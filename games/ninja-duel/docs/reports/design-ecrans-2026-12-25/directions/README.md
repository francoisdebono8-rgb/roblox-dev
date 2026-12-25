# Vestiaire : trois directions graphiques (DESIGN, 25/12, 21 h 22)

Demande de François : « produire trois propositions graphiques réellement différentes avant de continuer l'intégration », puis « Use Figma for this ». Rien n'est intégré dans le jeu tant qu'il n'a pas choisi.

- **A, Apple × Anime** (`A_tenues`, `A_poses`) : verre clair, produits en tuiles, poses en illustrations animé.
- **B, Apple × Ninja** (`B_tenues`, `B_poses`) : page porcelaine, un seul vêtement en grand, encre, trait de pinceau cinabre.
- **C, Apple × Cartoon** (`C_tenues`, `C_poses`) : grandes cartes, icônes en couleur, bulle.
- **Mélange** (`Melange_*`) : ce que François décrit, A et B avec une touche de C. Verre de A, titres, icônes et pinceau de B, bulle de C.
- `telephone_ABC.jpg` : les trois au format 844 × 390.

## Ce qui est vrai, ce qui ne l'est pas encore
- Personnage : captures du jeu (son avatar, veste du catalogue). Fond : capture de la grande rue, floutée après coup. **Deux fentes de la veste ont été effacées sur l'image** (défaut du jeu, plus bas).
- Vêtements : nouveaux visuels Blender à tissu simulé (`tools/design/directions/cloth.py`), même coupe et mêmes couleurs que le catalogue. Le vêtement porté reste celui du jeu.
- Poses : les clips du jeu, dessinés dans Blender (`pose.py`, `ink.py`). Le pouce de « Nice guy » est ajouté à l'illustration.
- Visages : quatre expressions à nous (`img/calm|joy|focus|wink.svg`), essayées en jeu sur son avatar.
- Icônes : 17 dessins à nous, trois interprétations (`icons.py`). Lucide et Phosphor n'ont servi qu'à étudier la cohérence d'une famille.

## Contraintes vérifiées dans Studio
- Manrope absente du catalogue de polices de Roblox (92 familles listées), Inter présente (12187365364). Titres à dessiner depuis un atlas de lettres.
- Le flou de profondeur du moteur n'apparaît pas au niveau graphique 6 (Studio de François) : prévoir un fond flouté fourni en image.
- Une `ImageLabel` accepte une `EditableImage` (visages dessinés en jeu sans envoi) ; la `Decal` de la tête ne l'a pas affichée.

## Figma
Fichier `jvF86M2S8er3cbXO6pP6Js` : couleurs en variables, six styles de texte, 51 composants d'icônes. Les écrans n'y sont pas : l'hôte `mcp.figma.com` est refusé au conteneur. `web.py` produit la page à importer (`html_to_figma`, sélecteur `.screen`).

## Défauts du jeu trouvés en chemin
1. Aperçus : la tenue est habillée deux fois (deux dossiers `NinjaOutfitMesh` sur la copie de `PageActor.dress`). DESIGN, à corriger à l'intégration.
2. Aperçus : les membres skinnés restent rigides quand on place les pièces par leur `CFrame`. Avec des `Motor6D` et leur `Transform`, le bras plie sans cran. DESIGN, à corriger à l'intégration.
3. Veste orange : deux fentes sombres à la taille et la fermeture trouée sur l'avatar de François. ANIMATEUR.
