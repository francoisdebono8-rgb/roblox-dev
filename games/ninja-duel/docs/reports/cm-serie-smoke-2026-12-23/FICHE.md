# Combat 1 sur 3 : « WATCH THE SMOKE. » (CM, 23/12)

## État
- **Version 2 montée et envoyée à François le 23/12 vers 16 h, son avis est attendu.** Rien n'est publié sans son clic.
- La version 1 lui a plu (« la vidéo est très cool, les animations cool »). Il demandait : un duel sabre-kunai lisible, un coup vers l'arrière qui ne semble plus se planter dans son propre ventre, un lien avec le jeu, plus d'univers Naruto, et une boule de feu crachée de loin (« je m'éloigne pour pas me prendre ma propre boule de feu »).
- « WATCH THE SCROLL. » reste refusé.

## Ce qui change (28,3 s)
1. **L'enjeu : le rang.** L'avatar est GENIN, le rival CHUNIN d'un autre village. « WINNER TAKES THE RANK », puis « NEW RANK CHUNIN ». Les deux suivants attendent : JONIN (sable) et ANBU (marée). « WHO'S NEXT? »
2. **Le coup vers l'arrière** : vu de profil, la lame passe sous le bras et traverse le clone qui l'attrapait.
3. **Le duel** : plan serré, kunai plus gros, lames bloquées, étincelles, deux parades, le cadre suit les deux ninjas.
4. **La bûche** : le rival transperce l'avatar, il ne reste qu'un tronc.
5. **La distance** : l'avatar retombe loin, charge son chakra (aura bleue, pierres qui se soulèvent), fait trois signes (巳 未 寅), crache le feu, puis saute en arrière.
6. **La fin** : le rival coupe la boule de feu en deux, son sabre passe au-dessus de l'avatar baissé, le poing de chakra le renverse.
7. **Les bandeaux** ont une plaque de métal : La Porte pour l'avatar, un emblème de montagne inventé pour le rival.

## Le lien avec le jeu
- Rangs de `src/Shared/Ranked.luau` (GENIN, CHUNIN, JONIN, ANBU). Dans le jeu, le rang ne bouge que dans les duels entre deux joueurs : le rival est donc montré comme un autre joueur, pas comme un bandit.
- Le chakra se charge avec Z, la bûche, les clones et la boule de feu existent dans le jeu.
- Lieu : l'avenue nord de `KonohaV2`. C'est une scène mise en scène, pas une vraie partie.

## Textes prêts
- **YouTube, titre :** Genin vs Chunin: watch the smoke 💥 | Naruto-inspired Roblox game
- **YouTube, description :** A genin challenges a chunin from another village. The winner takes the rank. Fight 1 of 3. Ninja Duel is a Naruto fan game, soon on Roblox. #naruto #roblox #robloxanime
- **TikTok :** genin vs chunin. watch the smoke 💥 (fight 1/3) #naruto #roblox #robloxanime #animefight #ninjaduel
- **Commentaire à épingler :** I'm Chunin now. Who's next: the Jonin or the Anbu? 👇

## Mesures
1080 × 1920, 30 images/s, 850 images, aucune figée ni noire, −13,7 LUFS, crête −1,1 dB. Le son est mesuré, pas écouté.

## Fabrication
`tools/marketing/video/film_blender/ep1c_watch_the_smoke_v2/` : `fight.py` → `film.py` → `pack_c.py`, `data_c.py` → `scene_k.luau` avec `one.py` → prises dans Studio (`ep1b/prep.luau` puis `prep_v2.luau`) → `edit_k.py takes.txt` → `cover_k.py`. La police des signes est Yuji Boku (SIL OFL, paquet @fontsource/yuji-boku). La version 1 reste dans `ep1b_watch_the_smoke/`.
