# CM : « A SAND NINJA BEAT ME. », version 4 (22/12/2026)

- Avis de François sur la v3 (17 h 34) : « Le combat est pas assez épique et le sable est tjrs brouillon ».
- Durée 20,6 s, 1080 x 1920, 619 images, 29,7 images différentes par seconde, -14,1 LUFS, crête -4,0 dBFS, ni noir ni image figée. Son mesuré, pas écouté. Avis attendu, rien n'est publié.

## Le sable (`tools/blender/sable_ratisse_model.py`)
- Sable ratissé comme un jardin sec : sillons nets, formes lisses, deux tons. Vague de 10 studs (agrandie 1,75 à 1,9 fois) avec des griffes sur la crête. Plus aucune boulette.
- Le ninja du Sable a sa signature : un râteau. Il ratisse le sol et la vague se lève.
- Verre : la texture est retirée (`TextureContent = Content.none`), matière Glass, puis remise pour le sable.

## Le combat (`NDCM_SCENE_SABLE_V4_FILM.luau`)
- Face-à-face, coup de râteau, vague, course dans la gueule de la vague, sortie par la crête, boule de feu en l'air, sable en fusion, verre, coup de poing, éclats, poing arrêté devant le visage, râteau qui retombe sur sa tête.
- Les trois exercices de l'entraînement servent : mur, feu, poing.
- Mis en scène : tout le round 2. Vrai moteur : la boule de feu de l'entraînement seulement.
- Ciel du soir : grand panneau SurfaceGui avec dégradé et soleil, à 720 studs.

## À savoir
- La teinture des tenues échoue après plusieurs chargements de scène dans la même partie (mémoire des EditableImage) : tenues noires. `_G.Vats` garde les images d'un chargement à l'autre ; sinon relancer Play.
- L'avatar habillé ne reste qu'environ 1,2 s : le cloner dès 0,5 s.
