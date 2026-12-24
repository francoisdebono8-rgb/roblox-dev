# « I GOT ROBBED. » : le vrai jeu, sans animation à côté (CM, 24/12)

## État
- Filmé, monté et envoyé à François dans la nuit du 24/12. Son avis est attendu ; rien n'est publié sans son clic.
- Demande du 24/12 à 0 h 25 et 0 h 31 : sur les derniers clips « on reconnaît pas notre jeu », « on sait pas si on voit une animation, une pub pour un jeu ». Ne promouvoir aucun tournoi : donner envie du jeu.
- Fichiers sur le Mac : `MEDIA/SERIE_AVATAR/_A_PUBLIER_I_GOT_ROBBED/`.

## L'histoire (19,7 s), toute dans le jeu
1. L'avatar rentre par l'avenue. Un voleur tombe d'un toit, le frappe, « THANKS FOR THE RYŌ! », et repart.
2. Le jeu affiche « GET YOUR 250 RYŌ BACK, SLY TANUKI HIDES • THE LAKE ».
3. Il monte le mur, saute de toit en toit, court sur l'eau.
4. « YOU FOUND ME?! » puis la carte VS du jeu : « HE HAS YOUR RYŌ ».
5. Duel sur le lac : substitution, enchaînement, boule de feu, K.O.
6. L'écran du jeu : « YOUR RYŌ BACK, AND HIS BOUNTY: +375 RYŌ ».

Tout vient de `Server/Thieves.luau`, `Client/HubMove.luau` et du duel. L'interface du jeu reste à l'image : c'est elle qui dit « jeu ».

## Ce qui est provoqué pour le tournage
- Le vol est déclenché à la main (en jeu : au hasard, après 5 minutes de marche) et la cachette est fixée au lac.
- La course et les coups sont joués par script, avec les mêmes fonctions que les touches. L'IA du voleur est arrêtée pendant l'enchaînement et sa vie est baissée avant la boule de feu.
- « YOU FOUND ME?! » est affiché 1,2 s avant le duel (voir défaut 1). La caméra n'est pas celle du joueur. Tenue bleu canard mise à la main.
- Les personnages du village et les autres voleurs sont sortis du décor.

## Défauts pour le DEV
1. **Vu en filmant.** `Thieves.confront` (`Server/Thieves.luau:242`) : « YOU FOUND ME?! » et le rideau du duel partent ensemble, la phrase ne se lit jamais. Une seconde entre les deux suffirait.
2. **Vu en filmant, par l'outil `selection`.** Duel de chasse quitté avant la fin : `hunt.fighting` est resté vrai et l'objectif est revenu à « YOUR FIRST DUEL ». À vérifier avec le bouton BACK TO KONOHA.
3. **Lu dans le code, pas vu.** `Thieves.snatch` calcule le point de chute au départ du saut. Il ne vole que quelqu'un qui bouge : à la marche (19,6 studs/s), la victime est une vingtaine de studs plus loin quand le coup part.

## Fabrication
`tools/marketing/video/real_game/robbed/` : `hook.server.luau` et `hook.client.luau` (copie FILM seulement), `shots.client.luau`, `edit_r.py`, `cover_r.py`. Prises de `video_capture` (1104 × 1968, 30 i/s), aucune image répétée dans le montage. Son du jeu sans sa musique, musique et bruitages composés par code. −14,3 LUFS ; mesuré, pas écouté.

## Textes prêts
- **YouTube, titre :** I got robbed in my own Naruto game 😭 (Roblox)
- **YouTube, description :** A ninja stole my 250 ryō, so I ran up the wall, over the roofs and across the lake to get it back. All of it is in the game: Ninja Duel, a Naruto fan game, soon on Roblox. #naruto #roblox #shorts
- **TikTok :** he stole my 250 ryō. big mistake 😭 #naruto #narutogame #roblox #robloxanime #ninjaduel
- **Commentaire à épingler :** Would you chase him or let him go? 👀
