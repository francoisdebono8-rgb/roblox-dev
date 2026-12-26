# Le village vu par DESIGN : observations avant toute retouche (26/12, 23 h)

Demande de François du 26/12, 22 h 39 : un regard sur les couleurs, la lumière, les matériaux et les contrastes, partagé avec les responsables **avant** toute modification. **Rien n'a été changé.** Chaque point est une proposition à celui dont c'est le périmètre.

Limite : deux captures de Studio, dans la même rue (Main street, vers le marché), à l'heure du village. La forêt, les quatre lieux de duel et le dojo ne sont pas regardés. Couleurs relevées sur une capture compressée, à quelques unités près.

## Ce qui marche, à garder
La fin d'après-midi chaude, les toits de couleurs différentes, les lanternes et l'arbre rouge au bout de la rue. L'encre de nuit des écrans (`#141A30`) tranche sur ces tons chauds : l'interface se lit sans cadre.

## Ce que je propose, dans l'ordre

| | Observation | Mesure | Proposition | À qui |
|---|---|---|---|---|
| 1 | **Le personnage se perd dans la rue.** Sa peau, les pavés, le sable et les murs sont presque le même beige | contraste bras / pavés 1,1 ; bras / mur 1,8. Sa tunique, elle, ressort : 6,2 | un contour d'encre fin sur **le joueur seul** au village, comme en duel (`WorldLook` sait le faire). Un essai, à regarder avec lui en mouvement | DEV |
| 2 | **Les murs jaunes au soleil sont ce qu'il y a de plus clair à l'écran**, plus que lui et plus que l'interface | `#FFEEA0` : le rouge est au maximum, le relief du mur disparaît (écart de gris 3) | baisser d'abord l'exposition du village (`Look.VILLAGE`, 0,22), par petits pas ; toucher à la texture seulement si ça ne suffit pas | DEV pour la lumière, OUTILLEUR pour la texture |
| 3 | **Les joints des pavés attirent l'œil** au premier plan, sous ses pieds | vu sur les deux captures, pas chiffré | les ramener vers 40 % de leur contraste, sans changer la teinte. Déjà demandé pour le combat | OUTILLEUR |
| 4 | **Trois dessins à la fois** : personnages lisses, murs peints, bois très contrasté des palissades | à l'œil | adoucir le bois des palissades avant de détailler autre chose | OUTILLEUR |
| 5 | **Les dialogues du début gardent l'ancien style** (cadre arrondi, bouton vert d'eau, autre police) au milieu des nouveaux écrans | à l'œil | poser la maquette `dialogue` | DEV |

## Comment on en décide
1. Un seul réglage à la fois, dans cet ordre, avec une capture avant et après au même endroit.
2. Le responsable fait l'essai pendant son tour dans Studio ; DESIGN regarde les captures et répond le jour même.
3. Un changement que tout le monde verrait (la lumière générale) passe par François.
4. Avant de conclure, la même mesure dans la forêt et sur les quatre lieux de duel.
