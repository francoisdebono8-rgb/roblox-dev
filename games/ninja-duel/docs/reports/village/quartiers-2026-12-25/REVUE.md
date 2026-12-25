# Revue de la carte, quartier par quartier (25/12, ANIMATEUR)

François, 25/12 à 14 h 29 : « passe la map partie par partie, quartier par quartier, élément par élément, texture par texture, puis on passera PNJ, tenues, coiffures ».
Méthode : captures au sol, à hauteur d'œil, dans la place de test (ND-A64 à A67). Chaque défaut est noté, puis corrigé à la source (Blender, ses textures, `KonohaV2`) et revu.

## 1. Centre (place du marché, carrefour, 4 avenues) — fait
| Élément | Vu | Fait |
|---|---|---|
| Place ronde | un disque de sable nu au milieu des dalles | le grand arbre du carrefour sur sa jardinière en pierre, 4 bancs, 8 échoppes aux toits de ses couleurs (`konoha_v4.py` market) |
| Arbres | couronnes de 16 studs à côté de maisons de 34 : des arbustes | un arbre fait au moins 30 de large ou il part (`konoha_v4_tidy.py`) ; 194 arbres gardés |
| Fenêtres | carrés bleu vif collés aux murs | verre ardoise sombre (56, 66, 78) |
| Dalles | une pierre large comme les épaules | pierres deux fois plus petites (albédo et normale répétés 2 × 2) |
| Câbles | longue ligne noire sur l'avenue (leur ombre) | plus d'ombre pour les câbles |

## 2. Administratif (Hokage, hôpital, académie) — fait
| Élément | Vu | Fait |
|---|---|---|
| Sol de l'hôpital | trait d'encre noir le long de l'avenue | plus d'encre sur les pièces posées au sol |

## 3. Sud, 4. Clans — vus, à corriger
- **Maisons rondes** (partout) : les vitres sont des boîtes aussi profondes que larges, posées sur un mur courbe : on dirait des cubes bleus. Mon essai pour les aplatir automatiquement a cassé toutes les fenêtres (vitres derrière le cadre, ou réduites à des fentes) : retiré, modèles d'origine remis (`ids.json` → `models_vitres_aplaties_rejetees`). Il faut les refaire une par une dans son fichier Blender.
- **Rues de terre** : une teinte crème unie, comme du papier. Elles portent maintenant une texture de terre poussiéreuse (`uni_rue_terre_ALB`), à revoir de près.
- **Hyûga, Inuzuka, Nara** : de grands vides de sable entre les maisons et le rempart ; une cour sans rien. À meubler (clôtures, jardins, puits, bois de bambous) : prochaine passe.
- **Aburame** : un long mur bleu uni sans fenêtre. À reprendre.
- **Fenêtres des maisons en bois clair** : verre gris clair au lieu de sombre sur certaines (une autre matière de son fichier). À unifier.

## 5. Textures, 31 une par une — à faire après les quartiers
