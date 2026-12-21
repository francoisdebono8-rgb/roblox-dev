# Première vague (DEC-063, TENUE-002) : les fiches

ANIMATEUR, 21/12. Silhouettes : `vague1_silhouettes_2026-12-21.jpg` (générateur `tools/blender/silhouettes.py`, mannequin du gabarit Roblox). **À valider par François avant toute modélisation finale.**

Rendu visé pour la version finale (DEC-063) : aplats francs, ombre peinte en deux tons dans la texture, plis et coutures discrets (méthode de `tools/blender/layered_texture.py`, déjà vue sur SetSeriesHero v2). Aucun symbole de clan ni emblème de village.

Les références de l'anime sont citées par épisode et par scène, pas copiées dans le dépôt.

## 1. Base originale du nouveau venu (pièces originales, esprit Konoha)
- **Références** : les genin de l'académie et les passants de Konoha (Naruto, saison 1, premiers épisodes à l'académie) ; les tuniques croisées des ninjas de rang inférieur ; les bandages au tibia des genin.
- **Intention** : une tenue simple et propre de débutant, qui se lit de loin et se combine (le gilet, la cape iront dessus).
- **Pièces et couches** :
  - haut : tunique croisée à manches courtes (couche « haut ») ;
  - ceinture-obi nouée sur le côté : elle fait partie du haut ;
  - bas : pantalon ample, serré au tibia par des bandages (couches « bas » et « jambes ») ;
  - sandales ninja ouvertes, orteils visibles (couche « pieds »).
- **Obtention** : offerte au départ.
- **Couleurs modifiables** : tunique (bleu nuit), bords (crème), obi (rouille), pantalon (anthracite), bandages (blanc cassé), sandales (bleu nuit).

## 2. Naruto (inspiration iconique)
- **Références** : sa tenue de la première série (l'examen chûnin, la mission au pays des Vagues) ; de face, de profil, de dos.
- **Pièces** : veste de survêtement orange au haut sombre, col montant blanc avec fermeture, pantalon orange, sandales bleues, holster de cuisse. Sans le motif du dos.
- **Couches** : haut, bas, pieds ; le holster est une pièce rigide.
- **Obtention** : boutique (Robux), en ensemble ; chaque pièce est ensuite mélangeable.
- **Couleurs modifiables** : orange, haut sombre, col.

## 3. Sasuke (inspiration iconique)
- **Références** : sa tenue de la première série (l'examen chûnin).
- **Pièces** : haut bleu sombre à manches courtes et grand col ouvert, short blanc, manchettes du coude au poignet, bandage de cuisse, sandales. Sans l'éventail du clan.
- **Couches** : haut, bas, pièce de bras (manchettes), pieds.
- **Obtention** : boutique (Robux), en ensemble.
- **Couleurs modifiables** : haut et manchettes, short.

## 4. Lee (inspiration iconique)
- **Références** : sa tenue de la première série (combat contre Gaara).
- **Pièces** : combinaison verte d'un seul tenant, jambières orange roulées sous le genou, mains bandées, bandeau porté en ceinture, sandales bleues.
- **Couches** : sous-couche/haut et bas (la combinaison), jambes (jambières), pièce rigide (bandages des mains). Le bandeau, ici à la ceinture, est celui du joueur (pièce 6).
- **Obtention** : boutique (Robux), en ensemble.
- **Couleurs modifiables** : vert, jambières.

## 5. Gilet de chûnin (rang)
- **Références** : le gilet des chûnin et jônin de Konoha (Kakashi, Asuma, Iruka).
- **Pièce** : gilet matelassé olive, col épais roulé, deux poches à rouleaux de chaque côté de la poitrine, fermeture devant. Montré sur un haut uni bleu nuit, pour qu'on le lise comme une couche.
- **Couche** : gilet (par-dessus n'importe quel haut ; la cape ira par-dessus).
- **Obtention** : par le rang (gagner l'examen chûnin).
- **Couleurs modifiables** : aucune (c'est un uniforme de rang), à confirmer.

## 6. Bandeau (4 emplacements)
- **Références** : le bandeau de Konoha selon les personnages : front (Naruto, Sasuke), cou (Hinata), bras (Shikamaru), ceinture (Lee).
- **Pièce** : bande de tissu, plaque d'acier bombée sans symbole (deux lignes gravées), nœud et deux pans derrière.
- **Emplacements** : front, cou, bras, ceinture, au choix du joueur (DEC-063). Pièce rigide (`Accessory` sans `WrapLayer`).
- **Obtention** : offert à la fin du premier duel (à confirmer avec le DEV).
- **Couleurs modifiables** : tissu (bleu nuit, noir, rouge…), plaque (acier, laiton).
