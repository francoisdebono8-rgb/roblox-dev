# Les ressources de chaque écran

Écrit par `python3 tools/design/livraison.py` : ne pas modifier à la main. Chaque image d'une maquette est un fichier à part dans [`maquettes/elements/`](maquettes/elements/), transparent quand c'est un PNG. Places exactes (ordinateur et téléphone) : `maquettes/ressources.json` et `maquettes/a-integrer/mesures.json`.

La colonne « Dans le jeu » passe d'abord : quand le jeu sait déjà le dessiner, le fichier n'est qu'une référence. Aucun téléversement n'est nécessaire.

## `achat-fait`

Sources : `maquettes/a-integrer/achat-fait.svg` (calques nommés, textes modifiables), `achat-fait-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| le village (capture Studio) | aucun | le jeu lui-même, derrière la page (flou : BlurEffect) |
| coup de pinceau | `elements/coup-de-pinceau-4a02.png` | Ink.draw : "stroke", ou "sp_<entrée>" |
| lui, dedans | `elements/lui-dedans-145e.png` | le vrai corps, encré : FightBody (page de combat), PageActor (village) |

Lettrage découpé (`Ink.word`) : IT IS YOURS.
Inter, corps et graisse : 27 700, 23 700, 20 600, 19 500, 17 700.

## `achat`

Sources : `maquettes/a-integrer/achat.svg` (calques nommés, textes modifiables), `achat-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| le village (capture Studio) | aucun | le jeu lui-même, derrière la page (flou : BlurEffect) |
| coup de pinceau | `elements/coup-de-pinceau-e01b.png` | Ink.draw : "stroke", ou "sp_<entrée>" |
| coup de pinceau | `elements/coup-de-pinceau-de30.png` | Ink.draw : "stroke", ou "sp_<entrée>" |
| le dessin | `elements/le-dessin-f5ed.png` | la tenue portée : InkPictures, ou PageActor |

Lettrage découpé (`Ink.word`) : SHORT HAORI.
Inter, corps et graisse : 30 700, 24 600, 23 700, 20 600, 19 500, 17 700.

## `affiche`

Sources : `maquettes/a-integrer/affiche.svg` (calques nommés, textes modifiables), `affiche-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| le village, flou | aucun | le jeu lui-même, derrière la page (flou : BlurEffect) |
| coup de pinceau | `elements/coup-de-pinceau-e01b.png` | Ink.draw : "stroke", ou "sp_<entrée>" |
| lui | `elements/lui-3e7f.png` | le vrai corps, encré : FightBody (page de combat), PageActor (village) |
| coup de pinceau | `elements/coup-de-pinceau-e3f0.png` | Ink.draw : "stroke", ou "sp_<entrée>" |
| son rival | `elements/son-rival-c4d0.png` | le vrai corps de ce personnage : FightBody, PageActor |
| galet | `elements/galet-e8fe.png` | Ink.draw : "disc" |

Lettrage découpé (`Ink.word`) : FORGESTUDIO, THE WANDERER.
Inter, corps et graisse : 22 600, 20 600.

## `annonces`

Sources : `maquettes/a-integrer/annonces.svg` (calques nommés, textes modifiables), `annonces-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| le village (capture Studio) | aucun | le jeu lui-même, derrière la page (flou : BlurEffect) |
| le village peint | `elements/le-village-peint-30d4.png` | Ink.draw : "village" (MiniMap:paint) |
| trait d'encre | `elements/trait-d-encre-06f5.png` | Ink.draw : "stroke" ; un filet : Ink.shape "ligne" |
| galet d'encre | `elements/galet-d-encre-41c0.png` | Ink.draw : "disc" |

Inter, corps et graisse : 24 700, 22.08 700, 16 600, 13 700.

## `boutique`

Sources : `maquettes/a-integrer/boutique.svg` (calques nommés, textes modifiables), `boutique-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| le village (capture Studio) | aucun | le jeu lui-même, derrière la page (flou : BlurEffect) |
| coup de pinceau | `elements/coup-de-pinceau-560b.png` | Ink.draw : "stroke", ou "sp_<entrée>" |
| les pieces | `elements/les-pieces-e28c.png` | Ink.draw : "shop" |

Lettrage découpé (`Ink.word`) : 1,000, 3,000, 8,000, SHOP.
Inter, corps et graisse : 27 700, 23 700, 21 700, 20 600, 18 500, 17 700.

## `chargement`

Sources : `maquettes/a-integrer/chargement.svg` (calques nommés, textes modifiables), `chargement-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| les cretes | `elements/les-cretes-c6c1.png` | Ink.draw : "ridges" |
| coup de pinceau | `elements/coup-de-pinceau-4a02.png` | Ink.draw : "stroke", ou "sp_<entrée>" |
| La Porte, peinte trait par trait | `elements/la-porte-peinte-trait-par-trait-25c9.png` | Ink.draw : "stroke" ; un filet : Ink.shape "ligne" |

Lettrage découpé (`Ink.word`) : NINJA DUEL.
Inter, corps et graisse : 23 600, 17 500.

## `choix-maitre-arrivee`

Sources : `maquettes/a-integrer/choix-maitre-arrivee.svg` (calques nommés, textes modifiables), `choix-maitre-arrivee-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| le village et les trois maitres (capture Studio) | aucun | le jeu lui-même, derrière la page (flou : BlurEffect) |
| trait d'encre | `elements/trait-d-encre-06f5.png` | Ink.draw : "stroke" ; un filet : Ink.shape "ligne" |

Inter, corps et graisse : 29 700, 20 700, 19 500.

## `choix-maitre-leaf`

Sources : `maquettes/a-integrer/choix-maitre-leaf.svg` (calques nommés, textes modifiables), `choix-maitre-leaf-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| le village et les trois maitres (capture Studio) | aucun | le jeu lui-même, derrière la page (flou : BlurEffect) |
| trait d'encre | `elements/trait-d-encre-06f5.png` | Ink.draw : "stroke" ; un filet : Ink.shape "ligne" |
| The Loudmouth | `elements/the-loudmouth-e292.png` | le vrai visage du maître, tel qu'il est dans le jeu : rien à dessiner |
| anneau | `elements/galet-e8fe.png` | Ink.draw : "disc" |
| The Hard Worker | `elements/the-hard-worker-181c.png` | le vrai visage du maître, tel qu'il est dans le jeu : rien à dessiner |
| The Avenger | `elements/the-avenger-4a19.png` | le vrai visage du maître, tel qu'il est dans le jeu : rien à dessiner |
| plus tard | `elements/plus-tard-ab22.png` | à poser comme image |

Inter, corps et graisse : 28 700, 27 700, 24 700, 22 500, 22 700, 18 700, 18 600, 17 700.

## `choix-maitre-lion`

Sources : `maquettes/a-integrer/choix-maitre-lion.svg` (calques nommés, textes modifiables), `choix-maitre-lion-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| le village et les trois maitres (capture Studio) | aucun | le jeu lui-même, derrière la page (flou : BlurEffect) |
| trait d'encre | `elements/trait-d-encre-06f5.png` | Ink.draw : "stroke" ; un filet : Ink.shape "ligne" |
| The Loudmouth | `elements/the-loudmouth-e292.png` | le vrai visage du maître, tel qu'il est dans le jeu : rien à dessiner |
| The Hard Worker | `elements/the-hard-worker-181c.png` | le vrai visage du maître, tel qu'il est dans le jeu : rien à dessiner |
| anneau | `elements/galet-e8fe.png` | Ink.draw : "disc" |
| The Avenger | `elements/the-avenger-4a19.png` | le vrai visage du maître, tel qu'il est dans le jeu : rien à dessiner |
| plus tard | `elements/plus-tard-ab22.png` | à poser comme image |

Inter, corps et graisse : 28 700, 27 700, 24 700, 22 500, 22 700, 18 700, 18 600, 17 700.

## `choix-maitre`

Sources : `maquettes/a-integrer/choix-maitre.svg` (calques nommés, textes modifiables), `choix-maitre-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| le village et les trois maitres (capture Studio) | aucun | le jeu lui-même, derrière la page (flou : BlurEffect) |
| trait d'encre | `elements/trait-d-encre-06f5.png` | Ink.draw : "stroke" ; un filet : Ink.shape "ligne" |
| anneau | `elements/galet-e8fe.png` | Ink.draw : "disc" |
| The Loudmouth | `elements/the-loudmouth-e292.png` | le vrai visage du maître, tel qu'il est dans le jeu : rien à dessiner |
| The Hard Worker | `elements/the-hard-worker-181c.png` | le vrai visage du maître, tel qu'il est dans le jeu : rien à dessiner |
| The Avenger | `elements/the-avenger-4a19.png` | le vrai visage du maître, tel qu'il est dans le jeu : rien à dessiner |
| plus tard | `elements/plus-tard-ab22.png` | à poser comme image |

Inter, corps et graisse : 28 700, 27 700, 24 700, 22 500, 22 700, 18 700, 18 600, 17 700.

## `choix`

Sources : `maquettes/a-integrer/choix.svg` (calques nommés, textes modifiables), `choix-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| le village (capture Studio) | aucun | le jeu lui-même, derrière la page (flou : BlurEffect) |
| le voyou, vu de pres | `elements/le-voyou-vu-de-pres-3524.png` | le vrai corps de ce personnage : FightBody, PageActor |
| trait d'encre | `elements/trait-d-encre-06f5.png` | Ink.draw : "stroke" ; un filet : Ink.shape "ligne" |

Inter, corps et graisse : 29 700, 28 700, 19 600, 18 700, 18 600.

## `classement`

Sources : `maquettes/a-integrer/classement.svg` (calques nommés, textes modifiables), `classement-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| les cretes | `elements/les-cretes-c6c1.png` | Ink.draw : "ridges" |
| coup de pinceau | `elements/coup-de-pinceau-4d55.png` | Ink.draw : "stroke", ou "sp_<entrée>" |
| galet | `elements/galet-86b4.png` | Ink.draw : "disc" |
| yuki | `elements/yuki-4d1d.png` | la tête du vrai personnage du village |
| sumi | `elements/sumi-b69e.png` | la tête du vrai personnage du village |
| riku | `elements/riku-8743.png` | la tête du vrai personnage du village |
| jun | `elements/jun-d0f3.png` | la tête du vrai personnage du village |
| mimi | `elements/mimi-cd7a.png` | la tête du vrai personnage du village |
| goro | `elements/goro-0a7e.png` | la tête du vrai personnage du village |
| nao | `elements/nao-edf4.png` | la tête du vrai personnage du village |
| moi_smug | `elements/moi-smug-097d.png` | la vraie tête du joueur, avec Ink.picture("face_<nom>") |

Lettrage découpé (`Ink.word`) : DUELS.
Inter, corps et graisse : 25 700, 24 700, 23 700, 21 700, 20 600, 19 700, 17 700, 17 600.

## `combat-impact`

Sources : `maquettes/a-integrer/combat-impact.svg` (calques nommés, textes modifiables), `combat-impact-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| le duel, objectif rapproche (capture Studio, sol assagi) | aucun | le jeu lui-même, derrière la page (flou : BlurEffect) |
| trait d'encre | `elements/trait-d-encre-06f5.png` | Ink.draw : "stroke" ; un filet : Ink.shape "ligne" |
| galet d'encre | `elements/galet-d-encre-4200.png` | Ink.draw : "disc" |
| portrait, rage | `elements/portrait-rage-d594.png` | Ink.draw : "stroke" ; un filet : Ink.shape "ligne" |
| trait d'encre | `elements/trait-d-encre-e3ff.png` | Ink.draw : "stroke" ; un filet : Ink.shape "ligne" |
| galet d'encre | `elements/galet-d-encre-3f28.png` | Ink.draw : "disc" |
| portrait, hurt | `elements/portrait-hurt-ea1f.png` | Ink.draw : "stroke" ; un filet : Ink.shape "ligne" |
| galet d'encre | `elements/galet-d-encre-41c0.png` | Ink.draw : "disc" |
| l'impact | `elements/l-impact-450a.png` | éclat de contact : ANIMATEUR |
| elle revient | `elements/elle-revient-71e3.png` | dessiné par FightHud (recharge) |
| prete | `elements/galet-d-encre-4200.png` | Ink.draw : "disc" |
| l'encre tourne | `elements/l-encre-tourne-8f31.png` | dessiné par FightHud (recharge) |
| galet | `elements/galet-d-encre-41c0.png` | Ink.draw : "disc" |
| trait | `elements/trait-d-encre-06f5.png` | Ink.draw : "stroke" ; un filet : Ink.shape "ligne" |

Lettrage découpé (`Ink.word`) : 7.
Inter, corps et graisse : 47.84 700, 44 800, 40 800, 24 800, 21.39 700, 19.76 700, 19 700, 17 700, 16.5 700.

## `combat`

Sources : `maquettes/a-integrer/combat.svg` (calques nommés, textes modifiables), `combat-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| le duel, objectif rapproche (capture Studio, sol assagi) | aucun | le jeu lui-même, derrière la page (flou : BlurEffect) |
| trait d'encre | `elements/trait-d-encre-06f5.png` | Ink.draw : "stroke" ; un filet : Ink.shape "ligne" |
| galet d'encre | `elements/galet-d-encre-4200.png` | Ink.draw : "disc" |
| portrait, focus | `elements/portrait-focus-bac5.png` | Ink.draw : "stroke" ; un filet : Ink.shape "ligne" |
| trait d'encre | `elements/trait-d-encre-e3ff.png` | Ink.draw : "stroke" ; un filet : Ink.shape "ligne" |
| galet d'encre | `elements/galet-d-encre-3f28.png` | Ink.draw : "disc" |
| portrait, smug | `elements/portrait-smug-95c7.png` | Ink.draw : "stroke" ; un filet : Ink.shape "ligne" |
| galet d'encre | `elements/galet-d-encre-41c0.png` | Ink.draw : "disc" |
| prete | `elements/galet-d-encre-4200.png` | Ink.draw : "disc" |
| elle revient | `elements/elle-revient-71e3.png` | dessiné par FightHud (recharge) |
| l'encre tourne | `elements/l-encre-tourne-eb16.png` | dessiné par FightHud (recharge) |
| galet | `elements/galet-e8fe.png` | Ink.draw : "disc" |
| trait | `elements/trait-9606.png` | Ink.draw : "stroke" ; un filet : Ink.shape "ligne" |

Inter, corps et graisse : 47.84 700, 40 800, 24 800, 21.39 700, 19.76 700, 19 700, 17 700, 16.5 700.

## `combattants`

Sources : `maquettes/a-integrer/combattants.svg` (calques nommés, textes modifiables), `combattants-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| le village, flou | aucun | le jeu lui-même, derrière la page (flou : BlurEffect) |
| les cretes | `elements/les-cretes-c6c1.png` | Ink.draw : "ridges" |
| coup de pinceau, le sien | `elements/coup-de-pinceau-e01b.png` | Ink.draw : "stroke", ou "sp_<entrée>" |
| trait d'encre | `elements/trait-d-encre-06f5.png` | Ink.draw : "stroke" ; un filet : Ink.shape "ligne" |
| galet | `elements/retour-5732.png` | Ink.draw : "disc" |
| galet | `elements/galet-e8fe.png` | Ink.draw : "disc" |

Lettrage découpé (`Ink.word`) : THE AVENGER.
Inter, corps et graisse : 25 700, 24 700, 22 600, 18 500, 17 700, 17 600.
**Pas livré** (les maîtres du jeu restent tels quels) : THE AVENGER, THE COPYCAT, THE FATED GENIUS, THE HARD WORKER, THE LOUDMOUTH, THE PERFECT BROTHER, THE UNTOUCHABLE, THE YELLOW FLASH, le combattant choisi, dans sa garde, le pouvoir : Great Fireball, le pouvoir : Phoenix Flower.

## `commandes`

Sources : `maquettes/a-integrer/commandes.svg` (calques nommés, textes modifiables), `commandes-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| les cretes | `elements/les-cretes-c6c1.png` | Ink.draw : "ridges" |

Lettrage découpé (`Ink.word`) : CONTROLS.
Inter, corps et graisse : 27 700, 20 700, 20 600, 19 700, 19 600, 18 700, 17 700.

## `confirmation`

Sources : `maquettes/a-integrer/confirmation.svg` (calques nommés, textes modifiables), `confirmation-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| le terrain, flou | aucun | le jeu lui-même, derrière la page (flou : BlurEffect) |
| coup de pinceau | `elements/coup-de-pinceau-e01b.png` | Ink.draw : "stroke", ou "sp_<entrée>" |
| lui | `elements/lui-9edd.png` | le vrai corps, encré : FightBody (page de combat), PageActor (village) |

Lettrage découpé (`Ink.word`) : LEAVE THE DUEL?.
Inter, corps et graisse : 25 700, 23 700, 22 700, 20 500, 17 700.

## `creation`

Sources : `maquettes/a-integrer/creation.svg` (calques nommés, textes modifiables), `creation-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| le village (capture Studio) | aucun | le jeu lui-même, derrière la page (flou : BlurEffect) |
| les cretes | `elements/les-cretes-c6c1.png` | Ink.draw : "ridges" |
| coup de pinceau | `elements/coup-de-pinceau-da90.png` | Ink.draw : "stroke", ou "sp_<entrée>" |
| lui, a la porte | `elements/lui-a-la-porte-b081.png` | le vrai corps, encré : FightBody (page de combat), PageActor (village) |
| trait d'encre | `elements/trait-d-encre-06f5.png` | Ink.draw : "stroke" ; un filet : Ink.shape "ligne" |
| galet | `elements/galet-86b4.png` | Ink.draw : "disc" |
| moi_calm | `elements/moi-calm-106b.png` | la vraie tête du joueur, avec Ink.picture("face_<nom>") |
| anneau | `elements/galet-e8fe.png` | Ink.draw : "disc" |
| ken | `elements/ken-d0ce.png` | la tête du vrai personnage du village |
| nao | `elements/nao-109d.png` | la tête du vrai personnage du village |
| riku | `elements/riku-8743.png` | la tête du vrai personnage du village |
| sumi | `elements/sumi-b69e.png` | la tête du vrai personnage du village |
| goro | `elements/goro-74c6.png` | la tête du vrai personnage du village |

Lettrage découpé (`Ink.word`) : WHO ARE YOU?.
Inter, corps et graisse : 26 700, 25 700, 23 700, 21 700, 20 600, 19 500, 17 700.

## `defaite`

Sources : `maquettes/a-integrer/defaite.svg` (calques nommés, textes modifiables), `defaite-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| le terrain | aucun | le jeu lui-même, derrière la page (flou : BlurEffect) |
| coup de pinceau | `elements/coup-de-pinceau-bf61.png` | Ink.draw : "stroke", ou "sp_<entrée>" |
| lui | `elements/lui-92cf.png` | le vrai corps, encré : FightBody (page de combat), PageActor (village) |

Lettrage découpé (`Ink.word`) : DEFEATED.
Inter, corps et graisse : 26 700, 24 600, 23 700, 21 600.

## `defi`

Sources : `maquettes/a-integrer/defi.svg` (calques nommés, textes modifiables), `defi-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| le village (capture Studio) | aucun | le jeu lui-même, derrière la page (flou : BlurEffect) |
| le village peint | `elements/le-village-peint-30d4.png` | Ink.draw : "village" (MiniMap:paint) |
| trait d'encre | `elements/trait-d-encre-06f5.png` | Ink.draw : "stroke" ; un filet : Ink.shape "ligne" |
| galet d'encre | `elements/galet-d-encre-41c0.png` | Ink.draw : "disc" |
| galet | `elements/galet-86b4.png` | Ink.draw : "disc" |
| celle qui defie | `elements/celle-qui-defie-2900.png` | le vrai corps de ce personnage : FightBody, PageActor |

Inter, corps et graisse : 26 700, 21 700, 20 700, 18 500, 16 700, 16 600, 13 700.

## `dialogue`

Sources : `maquettes/a-integrer/dialogue.svg` (calques nommés, textes modifiables), `dialogue-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| le village (capture Studio) | aucun | le jeu lui-même, derrière la page (flou : BlurEffect) |
| le garde, vu de pres | `elements/le-garde-vu-de-pres-1320.png` | le vrai corps de ce personnage : FightBody, PageActor |
| trait d'encre | `elements/trait-d-encre-06f5.png` | Ink.draw : "stroke" ; un filet : Ink.shape "ligne" |

Inter, corps et graisse : 28 700, 24 700, 23 500, 19 700, 18 600.

## `dojo-apprise`

Sources : `maquettes/a-integrer/dojo-apprise.svg` (calques nommés, textes modifiables), `dojo-apprise-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| les cretes | `elements/les-cretes-c6c1.png` | Ink.draw : "ridges" |
| galet | `elements/galet-b2ca.png` | Ink.draw : "disc" |
| coup de pinceau | `elements/coup-de-pinceau-c53d.png` | Ink.draw : "stroke", ou "sp_<entrée>" |
| celle qu'il regarde | `elements/celle-qu-il-regarde-7de3.png` | le vrai corps de ce personnage : FightBody, PageActor |

Lettrage découpé (`Ink.word`) : RASENGAN, TECHNIQUES.
Inter, corps et graisse : 25 700, 22 700, 20 700, 20 600, 19 700, 18 700, 17.5 600, 17 700, 16 700, 16 500.

## `dojo-arts`

Sources : `maquettes/a-integrer/dojo-arts.svg` (calques nommés, textes modifiables), `dojo-arts-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| les cretes | `elements/les-cretes-c6c1.png` | Ink.draw : "ridges" |
| galet | `elements/galet-75e7.png` | Ink.draw : "disc" |
| anneau | `elements/galet-e8fe.png` | Ink.draw : "disc" |
| galet | `elements/galet-d214.png` | Ink.draw : "disc" |
| celui qu'il regarde | `elements/celle-qu-il-regarde-7de3.png` | le vrai corps de ce personnage : FightBody, PageActor |
| coup de pinceau | `elements/coup-de-pinceau-c53d.png` | Ink.draw : "stroke", ou "sp_<entrée>" |

Lettrage découpé (`Ink.word`) : CLOUD STEP, NINJA ARTS.
Inter, corps et graisse : 22 700, 20 700, 20 600, 19 700, 17 700, 17 600, 16 700.

## `dojo-style`

Sources : `maquettes/a-integrer/dojo-style.svg` (calques nommés, textes modifiables), `dojo-style-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| les cretes | `elements/les-cretes-c6c1.png` | Ink.draw : "ridges" |
| galet | `elements/galet-b2ca.png` | Ink.draw : "disc" |
| celle qu'il regarde | `elements/celle-qu-il-regarde-7de3.png` | le vrai corps de ce personnage : FightBody, PageActor |

Lettrage découpé (`Ink.word`) : TECHNIQUES, THE STYLE.
Inter, corps et graisse : 22 700, 20 700, 20 600, 19 700, 18 700, 17 700, 17 600, 16 700, 16 600, 16 500, 15.5 600.

## `dojo`

Sources : `maquettes/a-integrer/dojo.svg` (calques nommés, textes modifiables), `dojo-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| les cretes | `elements/les-cretes-5342.png` | Ink.draw : "ridges" |
| le coup de pinceau | `elements/coup-de-pinceau-c53d.png` | Ink.draw : "stroke", ou "sp_<entrée>" |

Lettrage découpé (`Ink.word`) : TECHNIQUES, WIRE TRAP.
Inter, corps et graisse : 25 700, 22 700, 20 700, 20 600, 19 600, 18.5 700, 18.4 700, 17 700, 17 600, 16 500, 14.5 500.
**Pas livré** (les maîtres du jeu restent tels quels) : le pouvoir : Chidori, le pouvoir : Curse Mark, le pouvoir : Great Fireball, le pouvoir : Phoenix Flower, le pouvoir : Wire Trap.

## `duels`

Sources : `maquettes/a-integrer/duels.svg` (calques nommés, textes modifiables), `duels-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| les cretes | `elements/les-cretes-c6c1.png` | Ink.draw : "ridges" |
| coup de pinceau | `elements/coup-de-pinceau-e01b.png` | Ink.draw : "stroke", ou "sp_<entrée>" |
| galet | `elements/galet-86b4.png` | Ink.draw : "disc" |
| riku | `elements/riku-9091.png` | la tête du vrai personnage du village |
| sumi | `elements/sumi-d129.png` | la tête du vrai personnage du village |
| galet | `elements/galet-d-encre-4200.png` | Ink.draw : "disc" |
| moi_smug | `elements/moi-smug-f813.png` | la vraie tête du joueur, avec Ink.picture("face_<nom>") |
| jun | `elements/jun-f43f.png` | la tête du vrai personnage du village |
| yuki | `elements/yuki-beb8.png` | la tête du vrai personnage du village |
| son rival | `elements/son-rival-567d.png` | le vrai corps de ce personnage : FightBody, PageActor |
| trait d'encre | `elements/trait-d-encre-06f5.png` | Ink.draw : "stroke" ; un filet : Ink.shape "ligne" |

Lettrage découpé (`Ink.word`) : DUELS, SUMI.
Inter, corps et graisse : 26 700, 24 700, 23 700, 21 700, 20 700, 20 600, 18 500, 17 700, 16 600.

## `erreur`

Sources : `maquettes/a-integrer/erreur.svg` (calques nommés, textes modifiables), `erreur-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| le village (capture Studio) | aucun | le jeu lui-même, derrière la page (flou : BlurEffect) |
| coup de pinceau | `elements/coup-de-pinceau-4d55.png` | Ink.draw : "stroke", ou "sp_<entrée>" |
| la cloche, muette | `elements/la-cloche-muette-08a4.png` | Ink.draw : "settings" |

Lettrage découpé (`Ink.word`) : NO ANSWER.
Inter, corps et graisse : 25 700, 23 700, 22 700, 20 500, 17 700.

## `inscription`

Sources : `maquettes/a-integrer/inscription.svg` (calques nommés, textes modifiables), `inscription-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| les cretes | `elements/les-cretes-c6c1.png` | Ink.draw : "ridges" |
| coup de pinceau | `elements/coup-de-pinceau-bcc1.png` | Ink.draw : "stroke", ou "sp_<entrée>" |
| lui, pret | `elements/lui-pret-2be5.png` | le vrai corps, encré : FightBody (page de combat), PageActor (village) |

Lettrage découpé (`Ink.word`) : TOURNAMENT.
Inter, corps et graisse : 27 700, 23 700, 22 700, 21 700, 20 600, 19 700, 19 600, 18.5 500, 17 700, 16.5 600.

## `joueurs`

Sources : `maquettes/a-integrer/joueurs.svg` (calques nommés, textes modifiables), `joueurs-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| les cretes | `elements/les-cretes-c6c1.png` | Ink.draw : "ridges" |
| coup de pinceau | `elements/coup-de-pinceau-4a02.png` | Ink.draw : "stroke", ou "sp_<entrée>" |
| celui qu'il vise | `elements/celui-qu-il-vise-ec2e.png` | le vrai corps de ce personnage : FightBody, PageActor |
| anneau | `elements/galet-e8fe.png` | Ink.draw : "disc" |
| galet | `elements/galet-86b4.png` | Ink.draw : "disc" |
| mimi | `elements/mimi-353f.png` | la tête du vrai personnage du village |
| pogo | `elements/pogo-795d.png` | la tête du vrai personnage du village |
| hana | `elements/hana-8078.png` | la tête du vrai personnage du village |
| galet | `elements/galet-0169.png` | Ink.draw : "disc" |
| goro | `elements/goro-a974.png` | la tête du vrai personnage du village |
| nao | `elements/nao-b0b3.png` | la tête du vrai personnage du village |
| nobu | `elements/nobu-f445.png` | la tête du vrai personnage du village |
| celle qu'il vise | `elements/celle-qu-il-vise-20f1.png` | le vrai corps de ce personnage : FightBody, PageActor |
| coupe | `elements/retour-5732.png` | Ink.sign : "trophy", "strike" |

Lettrage découpé (`Ink.word`) : DUELS, MIMI LUNE.
Inter, corps et graisse : 23 700, 21 700, 20 600, 19 600, 18 500, 17 700, 17 500.

## `marche`

Sources : `maquettes/a-integrer/marche.svg` (calques nommés, textes modifiables), `marche-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| le village (capture Studio) | aucun | le jeu lui-même, derrière la page (flou : BlurEffect) |
| l'ombre du mur | `elements/l-ombre-du-mur-10d8.png` | un Frame nuit, opacité de la fiche |
| coup de pinceau | `elements/coup-de-pinceau-de30.png` | Ink.draw : "stroke", ou "sp_<entrée>" |
| le dessin | `elements/le-dessin-a1d7.png` | la tenue portée : InkPictures, ou PageActor |
| coup de pinceau | `elements/coup-de-pinceau-042c.png` | Ink.draw : "stroke", ou "sp_<entrée>" |
| Track Jacket | `elements/track-jacket-9c5b.png` | la tenue portée : InkPictures, ou PageActor |
| coup de pinceau | `elements/coup-de-pinceau-77f8.png` | Ink.draw : "stroke", ou "sp_<entrée>" |
| Training Gi | `elements/training-gi-334b.png` | la tenue portée : InkPictures, ou PageActor |
| coup de pinceau | `elements/coup-de-pinceau-225b.png` | Ink.draw : "stroke", ou "sp_<entrée>" |
| High Collar | `elements/high-collar-5c4a.png` | la tenue portée : InkPictures, ou PageActor |
| coup de pinceau | `elements/coup-de-pinceau-b003.png` | Ink.draw : "stroke", ou "sp_<entrée>" |
| Teal Turtleneck | `elements/teal-turtleneck-9668.png` | la tenue portée : InkPictures, ou PageActor |
| coup de pinceau | `elements/coup-de-pinceau-50f6.png` | Ink.draw : "stroke", ou "sp_<entrée>" |
| Navy Tunic | `elements/navy-tunic-4bd3.png` | la tenue portée : InkPictures, ou PageActor |
| coup de pinceau | `elements/coup-de-pinceau-b1ee.png` | Ink.draw : "stroke", ou "sp_<entrée>" |
| Plum Turtleneck | `elements/plum-turtleneck-0634.png` | la tenue portée : InkPictures, ou PageActor |
| teinte | `elements/galet-e8fe.png` | Ink.draw : "disc" |
| teinte | `elements/galet-d-encre-41c0.png` | Ink.draw : "disc" |

Lettrage découpé (`Ink.word`) : HAORI, MARKET, SHORT.
Inter, corps et graisse : 32 700, 23 700, 21 700, 20 600, 19 600, 18 700, 17.5 500, 17.28 700, 17 700, 16.92 600.

## `niveau`

Sources : `maquettes/a-integrer/niveau.svg` (calques nommés, textes modifiables), `niveau-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| le village (capture Studio) | aucun | le jeu lui-même, derrière la page (flou : BlurEffect) |
| son chakra | `elements/son-chakra-6286.png` | Ink.picture("FlareFlame"), à teinter |
| lui, son chakra monte | `elements/lui-son-chakra-monte-a4ca.png` | le vrai corps, encré : FightBody (page de combat), PageActor (village) |

Lettrage découpé (`Ink.word`) : LEVEL 7.
Inter, corps et graisse : 25 700, 23 700, 20 600, 17 700.

## `nouvelle`

Sources : `maquettes/a-integrer/nouvelle.svg` (calques nommés, textes modifiables), `nouvelle-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| le village (capture Studio) | aucun | le jeu lui-même, derrière la page (flou : BlurEffect) |
| le village peint | `elements/le-village-peint-30d4.png` | Ink.draw : "village" (MiniMap:paint) |
| trait d'encre | `elements/trait-d-encre-06f5.png` | Ink.draw : "stroke" ; un filet : Ink.shape "ligne" |
| galet d'encre | `elements/galet-d-encre-41c0.png` | Ink.draw : "disc" |
| ce qu'elle ouvre | `elements/ce-qu-elle-ouvre-5294.png` | le signe de la technique : FightHud.SIGNS |

Inter, corps et graisse : 29 700, 23 700, 21 700, 19 700, 18 500, 16 600, 13 700.

## `passage-de-rang`

Sources : `maquettes/a-integrer/passage-de-rang.svg` (calques nommés, textes modifiables), `passage-de-rang-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| coup de pinceau | `elements/coup-de-pinceau-e01b.png` | Ink.draw : "stroke", ou "sp_<entrée>" |
| lui | `elements/lui-1341.png` | le vrai corps, encré : FightBody (page de combat), PageActor (village) |

Lettrage découpé (`Ink.word`) : JONIN.
Inter, corps et graisse : 22 700, 20 700.

## `premier-combat`

Sources : `maquettes/a-integrer/premier-combat.svg` (calques nommés, textes modifiables), `premier-combat-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| le premier duel (capture Studio) | aucun | le jeu lui-même, derrière la page (flou : BlurEffect) |
| trait d'encre | `elements/trait-d-encre-06f5.png` | Ink.draw : "stroke" ; un filet : Ink.shape "ligne" |
| galet d'encre | `elements/galet-d-encre-4200.png` | Ink.draw : "disc" |
| portrait, focus | `elements/portrait-focus-bac5.png` | Ink.draw : "stroke" ; un filet : Ink.shape "ligne" |
| trait d'encre | `elements/trait-d-encre-e3ff.png` | Ink.draw : "stroke" ; un filet : Ink.shape "ligne" |
| galet d'encre | `elements/galet-d-encre-3f28.png` | Ink.draw : "disc" |
| portrait, smug | `elements/portrait-smug-95c7.png` | Ink.draw : "stroke" ; un filet : Ink.shape "ligne" |

Inter, corps et graisse : 34 700, 28 700, 24 800, 19 700, 19 500, 17 700.

## `progression`

Sources : `maquettes/a-integrer/progression.svg` (calques nommés, textes modifiables), `progression-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| les cretes | `elements/les-cretes-53a1.png` | Ink.draw : "ridges" |
| coup de pinceau | `elements/coup-de-pinceau-4a02.png` | Ink.draw : "stroke", ou "sp_<entrée>" |
| la Porte, en haut du chemin | `elements/la-porte-en-haut-du-chemin-bd39.png` | Ink.draw : "map" ; la marque : Ink.shape "porte" |
| lui, sur le chemin | `elements/lui-sur-le-chemin-f129.png` | le vrai corps, encré : FightBody (page de combat), PageActor (village) |

Lettrage découpé (`Ink.word`) : CHUNIN.
Inter, corps et graisse : 30 700, 22 700, 20 600, 19 700, 19 600, 19 500, 17 700.

## `reglages`

Sources : `maquettes/a-integrer/reglages.svg` (calques nommés, textes modifiables), `reglages-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| le village (capture Studio) | aucun | le jeu lui-même, derrière la page (flou : BlurEffect) |
| les cretes | `elements/les-cretes-c6c1.png` | Ink.draw : "ridges" |
| coup de pinceau | `elements/coup-de-pinceau-4d55.png` | Ink.draw : "stroke", ou "sp_<entrée>" |
| la cloche | `elements/la-cloche-5b35.png` | Ink.draw : "settings" |
| lui, il ecoute | `elements/lui-il-ecoute-d6ae.png` | le vrai corps, encré : FightBody (page de combat), PageActor (village) |
| le grain | `elements/galet-e8fe.png` | Ink.draw : "disc" |
| galet | `elements/retour-5732.png` | Ink.draw : "disc" |
| galet | `elements/galet-e8fe.png` | Ink.draw : "disc" |

Lettrage découpé (`Ink.word`) : SETTINGS.
Inter, corps et graisse : 23 700, 22 700, 21 700, 20 600, 18 700, 17 700, 17 500.

## `tournoi`

Sources : `maquettes/a-integrer/tournoi.svg` (calques nommés, textes modifiables), `tournoi-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| les cretes | `elements/les-cretes-c6c1.png` | Ink.draw : "ridges" |
| coup de pinceau | `elements/coup-de-pinceau-47bb.png` | Ink.draw : "stroke", ou "sp_<entrée>" |
| la Porte, au bout du chemin | `elements/la-porte-au-bout-du-chemin-c8a2.png` | Ink.draw : "map" ; la marque : Ink.shape "porte" |
| galet | `elements/galet-0169.png` | Ink.draw : "disc" |
| ken | `elements/ken-94a8.png` | la tête du vrai personnage du village |
| anneau | `elements/galet-e8fe.png` | Ink.draw : "disc" |
| galet | `elements/galet-86b4.png` | Ink.draw : "disc" |
| moi_focus | `elements/moi-focus-08c9.png` | la vraie tête du joueur, avec Ink.picture("face_<nom>") |
| hana | `elements/hana-feba.png` | la tête du vrai personnage du village |
| sumi | `elements/sumi-b217.png` | la tête du vrai personnage du village |
| goro | `elements/goro-f081.png` | la tête du vrai personnage du village |
| jun | `elements/jun-8b3b.png` | la tête du vrai personnage du village |
| mimi | `elements/mimi-134c.png` | la tête du vrai personnage du village |
| wataru | `elements/wataru-a423.png` | la tête du vrai personnage du village |
| moi_focus | `elements/moi-focus-0206.png` | la vraie tête du joueur, avec Ink.picture("face_<nom>") |
| sumi | `elements/sumi-6e61.png` | la tête du vrai personnage du village |
| jun | `elements/jun-aea7.png` | la tête du vrai personnage du village |
| mimi | `elements/mimi-5c8f.png` | la tête du vrai personnage du village |
| a jouer | `elements/retour-5732.png` | Ink.sign : "trophy", "strike" |

Lettrage découpé (`Ink.word`) : TOURNAMENT.
Inter, corps et graisse : 26 700, 23 700, 20 600, 19 700, 19 600, 18 500, 17 700.

## `verrouille`

Sources : `maquettes/a-integrer/verrouille.svg` (calques nommés, textes modifiables), `verrouille-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| le village (capture Studio) | aucun | le jeu lui-même, derrière la page (flou : BlurEffect) |
| coup de pinceau | `elements/coup-de-pinceau-bcc1.png` | Ink.draw : "stroke", ou "sp_<entrée>" |
| galet | `elements/galet-e8fe.png` | Ink.draw : "disc" |

Lettrage découpé (`Ink.word`) : NOT YET.
Inter, corps et graisse : 25 700, 23 700, 22 700, 20 500, 20 700, 17 700.
**Pas livré** (les maîtres du jeu restent tels quels) : ce qu'il ne sait pas encore.

## `victoire`

Sources : `maquettes/a-integrer/victoire.svg` (calques nommés, textes modifiables), `victoire-telephone.svg`, et leurs `.jpg`.

| Calque | Fichier | Dans le jeu |
|---|---|---|
| le terrain | aucun | le jeu lui-même, derrière la page (flou : BlurEffect) |
| coup de pinceau | `elements/coup-de-pinceau-09c9.png` | Ink.draw : "stroke", ou "sp_<entrée>" |
| lui | `elements/lui-37ce.png` | le vrai corps, encré : FightBody (page de combat), PageActor (village) |

Lettrage découpé (`Ink.word`) : VICTORY.
Inter, corps et graisse : 26 700, 24 600, 23 700, 21 600.
