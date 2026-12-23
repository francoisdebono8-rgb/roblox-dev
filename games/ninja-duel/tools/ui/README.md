# Voir une page du jeu sans Studio (DEV, 23/12)

Le vrai code du client construit la page, un dessinateur la met en image. Quelques secondes par page, à n'importe quelle taille d'écran, Mac éteint ou occupé.

```sh
python3 tools/ui/dessine.py                       # la liste des scènes
python3 tools/ui/dessine.py arbre --sortie arbre.png
python3 tools/ui/dessine.py duel@749x388t --sortie duel-telephone.png   # t : au doigt
python3 tools/ui/dessine.py --planche planche.jpg arbre marche arbre@749x388t creation
```

- `gui.luau` : des objets qui se comportent comme ceux de Roblox (valeurs de départ, enfants, signaux, place à l'écran).
- `apercu.luau` : les scènes, avec des données de joueur inventées. Pour une nouvelle page, ajouter une ligne à `SCENES`.
- `dessine.py` : le dessin (skia), les polices prises une fois sur npm, les images d'`assets/ui`.

**Ce qu'on y voit** : la composition, les textes trop petits, coupés ou sans contraste, ce qui se chevauche, et la peau d'encre (`Client/InkSkin`) appliquée comme en jeu.

**Ce qu'on n'y voit pas** : les corps (une silhouette grise à leur place), la rue, les animations, et la police exacte (Figtree remplace Builder Sans). Une page se regarde encore en jeu avant d'être dite finie.

Besoin : `pip install skia-python fonttools brotli`, `npm`, et `~/.ninja-duel-tools/lune`.
