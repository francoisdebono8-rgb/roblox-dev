# L'atelier du tailleur — vestiaire, passe V2 (DESIGN 25/12)

Écran 12, dans le jeu, derrière `Config.UI4 = false`. Rien n'est publié. Vu dans Studio par Claude (NATIVE_STUDIO). **L'avis de François manque** (HUMAN_VISUAL_FEEL).

- `avant_apres.jpg` : à gauche le commit 40de5062, à droite cette passe.
- `parcours_vestiaire_sans_coupe.mp4` : 20 s, enchaînées par un script : ouverture, trois hauts en 0,6 s, deux coiffures, The Bow coupé par Wave, retour sans confirmer, tunique verte équipée, village.
- `telephone_cadrage_A.png` / `_B.png` : les deux cadrages, même tenue, même lumière, iPhone 14 **simulé**. A gardé : la reprise rouge se voit et rien ne passe derrière ses bras.

## Les défauts du brief

| Repère | Cause trouvée | Maintenant |
|---|---|---|
| 2,65 s, commandes sur le ciel | la caméra restait `Custom` | la terrasse, son corps et les six premiers choix sont faits hors champ ; le menu reste jusque-là et répond |
| 2,9 à 3,65 s, mannequins par morceaux | neuf corps créés un par un après la coupe | plus de corps : les vrais vêtements seuls, prêts avant la coupe |
| 10 à 14 s, « Wave » reste | l'essai n'était pas effacé en changeant d'onglet | le titre, le nom, l'action et la pose viennent du même état |
| 14 à 16 s, nom à gauche, action à droite | deux endroits | une étiquette : nom, état, prix, couleurs, action |
| 18,4 s, écran noir | fondu à l'encre | le rideau du tailleur, 0,28 s plus trois images. Il cache aussi un flash : le moteur éclaire sans ombre un lieu qu'il ne dessinait pas |
| 22 à 25 s, le même X | — | dojo, après validation du vestiaire |

## Mesures (même Mac, même fenêtre Studio)

| | Avant (40de5062) | Maintenant |
|---|---|---|
| Ouverture, menu lu 10 s avant | 0,18 à 0,22 s, puis figurines jusqu'à 0,36 à 0,64 s | 0,03 à 0,09 s de préparation, puis le rideau ; rien n'arrive après |
| Ouverture demandée 1 s après le menu | non mesuré | 1,3 à 1,6 s ; « The tailor is laying out your clothes… » après 0,45 s |
| Réouverture (dix de suite) | — | 30 à 51 ms, la première 100 ms |
| Temps d'image, ouverture seule | médiane 16,6 à 16,9 ms ; p95 20,9 à 29,6 ; pointe 36 à 89 | — |
| Temps d'image, tout le parcours | — | médiane 16,7 ; p95 17,0 à 18,6 ; pointe 22 à 45 |

Avec une autre partie ouverte dans un second Studio, un relevé est monté à p95 43 ms : comparer à charge égale. Les deux lignes de temps d'image ne couvrent pas le même parcours. Relevé par `RenderStepped`, pas par le MicroProfiler. Dix ouvertures : 26 735 puis 26 777 instances (les choix gardés), interface 5 777 puis 5 776.

## Les références

- **Village réel** : la terrasse est au-dessus de la grande rue. Derrière lui, l'arbre, les lanternes et les passants sont ceux du jeu.
- **Grand Cross, tenue** : décrite par un article, écran non ouvert. Décision : le personnage en grand, les choix et le bouton à côté.
- **Apple, Animate with springs** : décision, rien ne saute, chaque mouvement repart d'où il en est.

## Essais

Vus : souris, clavier (flèches, Entrée, Q, E), R1, mouvement réduit, fermeture pendant la préparation, format 16:9 et iPhone 14 simulés, passage au marché, équipement confirmé par le serveur.
**Pas vus** : manette réelle (B et la sélection au stick), téléphone réel, refus du serveur, son à l'oreille, nom très long, autres silhouettes d'avatar que la sienne.

## Défauts restants

1. Premier essai d'une tenue : le nom change tout de suite, le corps suit environ 0,3 s après (chaque pièce est taillée à son corps).
2. Wave passe devant son visage : c'est le clip, à voir avec l'ANIMATEUR.
3. Les bords de la ceinture et du bas de pantalon sont dentelés sur son avatar (`OutfitFit`).
4. À l'iPhone 14, chaque découpe de feutre fait environ 37 points de large : sous les 44 conseillés.
5. « To the market » ouvre encore l'ancien marché.
