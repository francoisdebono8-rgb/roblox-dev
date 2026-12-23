# Épisode 1 refait : « WATCH THE SMOKE. », combat 1 sur 3 (CM, 23/12)

## État
- **Monté et envoyé à François, son avis est attendu.** Rien n'est publié sans son clic.
- Il remplace « WATCH THE SCROLL. », refusé par François le 23/12 à 13 h 13 : « super enfantin… je préfère une suite de combats vraiment Naruto… des combats épiques et qu'il y en ait 3 ».
- Lecture retenue : trois épisodes, un grand combat chacun. Pas de gag, pas de bulle.

## Le combat (20,8 s)
1. Une trentaine de clones de l'avatar tombe du ciel sur un seul rival, dans une rue du village de François, au coucher du soleil.
2. Il les coupe un par un. Chacun part en fumée.
3. Il est seul. Une feuille lui tombe devant les yeux. La fumée se lève : « EVERY CLONE LEFT A BOMB. »
4. Le vrai était sur un toit. Un seul signe de main. La rue explose, il retombe devant les flammes et avance.
5. Le rival sort du feu. Choc en l'air, sabre contre kunai.
6. Boule de feu. Le rival la coupe en deux : l'avatar était juste derrière.
7. Deux autres rivaux apparaissent : « 1 DOWN. 2 TO GO. »

## Le lien avec le jeu
- Le lieu : l'avenue nord de `KonohaV2`, ses maisons, ses lanternes. Filmé dans Studio (place de travail, non enregistrée).
- L'avatar de François en tenue ninja, bandeau à l'emblème du village. Les rivaux ont le même corps Roblox.
- Le papier explosif est notre dessin (`tagart.py`, police Yuji Boku, licence SIL OFL), sur le principe demandé par François : papier crème, bord rouge, encre noire, 爆.
- C'est une scène mise en scène, pas une vraie partie.

## Textes prêts
- **YouTube, titre :** He popped every clone. That was the trap 💥 | Naruto-inspired Roblox game
- **YouTube, description :** A whole wave of clones falls on one ninja. He cuts them all down. Then he looks at the ground. Fight 1 of 3. Ninja Duel is a Naruto fan game, soon on Roblox. #naruto #roblox #robloxanime
- **TikTok :** every clone left a bomb 💥 (fight 1/3) #naruto #roblox #robloxanime #animefight #ninjaduel
- **Commentaire à épingler :** Who's next: the sand ninja or the tide ninja? 👇

## Mesures
1080 × 1920, 30 images/s, 623 images, aucune répétée ni noire, −13,9 LUFS, crête −1,9 dB. Le son est mesuré, pas écouté.

## Connu
- À la chute, le rival touche le bord droit de l'image. Le cadre corrigé est prêt (`film_v3_recentred.py`), pas refilmé : Studio a été fermé pendant le tournage.

## Fabrication
`tools/marketing/video/film_blender/ep1b_watch_the_smoke/` : `fight.py` (chorégraphie) → `film.py` (plans, vitesses) → `pack_b.py` et `data_b.py` (modèles et images-clés) → `scene_h.luau` avec `one.py` (scène) → `prep.luau` et prises ralenties dans Studio → `edit_h.py` (montage, mots, son) → `cover_h.py` (miniature).
