# CM : cinq ninjutsu à nous, un par nature (22/12/2026)

- Demande de François (18 h 01), après le clip du Sable v4 : « toutes ces techniques-là n'existent pas », « fais des techniques qui soient belles, au moins qu'on pourra utiliser dans le jeu », inspirées de l'univers ninja sans copier.
- État : **aperçu mis en scène, avis attendu.** Rien n'est branché au moteur, rien n'est jouable. Modèles Blender à nous, vus dans la place du jeu avec sa lumière.
- Place dans le jeu : la nature choisie dans `Shared/NinjaTree` ne change aujourd'hui que le kunai et la lame. Chaque nature donnerait en plus une grande technique, pour tous les kits.

| Nature | Nom | Ce qui se passe | La réponse | Comportement à écrire (DEV) |
|---|---|---|---|---|
| Fire | Cinder Wheel | paume au sol, une roue de flammes traverse la rue et laisse des flammes | sauter par-dessus | projectile au sol, rayon 4 |
| Water | Twin Koi | deux ondes au sol, deux carpes d'eau sautent et se croisent sur la cible | passer entre les deux | deux projectiles en arc |
| Lightning | Third Drum | cercle de cinq tambours dans le dos, trois coups, trois éclairs ; le troisième vise l'adversaire | bouger avant le troisième coup | trois zones au sol, rythme 0,98 / 1,30 / 1,86 s |
| Earth | Sunken Bell | une ombre, une cloche de pierre enferme l'adversaire, un coup la fait sonner puis elle éclate | esquiver l'ombre ; substitution | zone retardée, prise, coup de suite |
| Wind | Red Gale | les feuilles de la rue montent en spirale et soulèvent l'adversaire, suite en l'air | s'accrocher à un mur | zone qui soulève, ouvre un enchaînement aérien |

- Les temps sont ceux de l'aperçu, pas un équilibrage.
- Sources : `tools/blender/ninjutsu_natures_model.py` (formes), `ninjutsu_natures_blender.py` (ombres), `tools/capture/command-bar/NDCM_SCENE_NATURES_APERCU.luau` (poses et mouvement de chaque effet, à reprendre).
- Défaut vu : la lumière de la roue peut rester allumée après la technique ; à éteindre en mettant aussi `Brightness` à 0.
