# CM : clip « WATCH THE NUMBER », vrais duels (22/12/2026)

Statut : livre a Francois, pas publie. Remplace la version mise en scene du meme jour (`cm-clip-numero-1-2026-12-22`). 17,9 s, 28,2 images differentes par seconde, -14,9 LUFS, crete -2,6 dBFS.

Demande (03 h 06) : « utilise nos vrais techniques et combats ».

- Quatre duels de `DevSceneFilm` (`NDCM_LIVE_TAKES.server.luau`) : touches ecrites, combat reel. Evenements identiques d'une prise a l'autre.
- `NDCM_STAGE_LIVE.luau` : camera qui cadre les deux corps, adversaire dessine en joueur sur les articulations du vrai combattant, numeros 3D, foule. `NDCM_STAGE_QUEUE.luau` : la file de la fin, seul plan mis en scene.
- Lumiere : le jeu reecrit ClockTime et ExposureCompensation a chaque image. Les tenir par `GetPropertyChangedSignal`, pas dans un RenderStep.
- Sons : ceux du jeu, repris de l'enregistrement, plus des sons synthetiques.
- Defauts du jeu vus pendant le tournage : voir la fin de `TEXTES.md` (visage blanc et tenue des clones, bannieres de l'arene).
- Correction : le mur cassable existe deja dans le jeu (`HouseBreakFX`), il n'est donc pas a ajouter.
