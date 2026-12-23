# Voir une page du jeu sans Studio (DEV, 23/12)

Le vrai code du client construit la page, un dessinateur la met en image. Quelques secondes par page, à n'importe quelle taille d'écran, Mac éteint ou occupé.

```sh
python3 tools/ui/dessine.py                       # la liste des scènes
python3 tools/ui/dessine.py arbre --sortie arbre.png
python3 tools/ui/dessine.py duel@749x388t --sortie duel-telephone.png   # t : au doigt
python3 tools/ui/dessine.py --planche planche.jpg arbre marche arbre@749x388t creation
python3 tools/ui/dessine.py --lire arbre marche arbre@749x388t            # le contrôle de lecture
```

`--lire` ne dessine rien : il dit, page par page, les mots trop petits (`petit`, la hauteur de ligne en px : moins de 10 au doigt, 12 au clavier), ceux qui se détachent mal de leur fond (`pâle`, le contraste : moins de 4,5), ceux que leur étiquette ne contient pas en hauteur (`coupé`, ce qui manque en px), ceux qui se chevauchent (`dessus`), ceux que les boutons de Roblox, en haut à gauche, recouvrent (`caché`), et au doigt les boutons de moins de 40 px (`doigt`). Le 23/12, les 38 scènes donnent zéro ligne aux deux tailles : une page changée doit y revenir.

Chaque dessin vérifie aussi les propriétés : « (Roblox refuserait) Frame.Text: no such property » veut dire que la page planterait dans le jeu (propriété absente de la classe, en lecture seule ou de mauvais type, d'après la liste de Roblox fournie par Lune).

- `gui.luau` : des objets qui se comportent comme ceux de Roblox (valeurs de départ, enfants, signaux, place à l'écran).
- `apercu.luau` : les scènes, avec des données de joueur inventées. Pour une nouvelle page, ajouter une ligne à `SCENES`.
- `dessine.py` : le dessin (skia), les polices prises une fois sur npm, les images d'`assets/ui`.

**Ce qu'on y voit** : les boutons de Roblox à leur place (`GuiService.TopbarInset`, ils passent devant toutes les pages), la composition, les textes trop petits, coupés ou sans contraste, ce qui se chevauche, et la peau d'encre (`Client/InkSkin`) appliquée comme en jeu.

**La taille des textes** suit Roblox (mesuré dans Studio le 23/12) : `UITextSizeConstraint` compte après `UIScale`, en px de l'écran. Un texte ajusté à sa boîte ne grandissait donc pas avec sa page sur un grand écran, et débordait sur un petit. `Client/TextFit` remet la plus grande taille au pas de la page ; la plus petite reste un plancher en px, à choisir assez basse pour que le mot tienne sur un téléphone (9 à 11).

**Ce qu'on n'y voit pas** : les corps (une silhouette grise à leur place), la rue, les animations, et la police exacte (Figtree remplace Builder Sans). Une page se regarde encore en jeu avant d'être dite finie.

Besoin : `pip install skia-python fonttools brotli`, `npm`, et `~/.ninja-duel-tools/lune`.
