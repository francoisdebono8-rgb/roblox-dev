# Première vague (DEC-063, TENUE-002) : les fiches

ANIMATEUR, 21/12. Silhouettes : `vague1_silhouettes_2026-12-21.jpg` (générateur `tools/blender/silhouettes.py`, mannequin du gabarit Roblox). **À valider par François avant toute modélisation finale.**

Rendu visé pour la version finale (DEC-063) : aplats francs, ombre peinte en deux tons dans la texture, plis et coutures discrets (méthode de `tools/blender/layered_texture.py`, déjà vue sur SetSeriesHero v2). Aucun symbole de clan ni emblème de village.

Les références de l'anime sont citées par épisode et par scène, pas copiées dans le dépôt.

## Ce que montrent les extraits pour toutes les tenues (Sakugabooru, 21/12)

Visionnés dans le navigateur, image par image ; rien n'est téléchargé ni copié dans le dépôt.
- **Deux tons, pas trois** : une couleur franche et une seule ombre plus sombre, au bord net. Le reflet clair n'apparaît qu'aux plans soignés du film (col du gilet de Kakashi).
- **Les plis sont peu nombreux et placés où le corps plie** : coude, creux du genou, taille sous la ceinture, aisselle. Ailleurs le tissu est un aplat. L'ombre suit le pli : c'est la forme de l'ombre qui dit « tissu », pas une texture de trame.
- **Les bords se lisent par la couleur** : le col blanc de Naruto, les bords des manches de Sasuke, les jambières de Lee. Une silhouette tient par 3 ou 4 zones de couleur.
- Conséquence pour `layered_texture.py` : garder la trame très discrète (ou l'enlever sur ces tenues), peindre l'ombre en un seul ton net au lieu d'un dégradé, et concentrer les plis aux articulations.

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
- **Extraits Sakugabooru (visionnés, rien de copié)** : [164550](https://www.sakugabooru.com/post/show/164550) (ép. 133, corps à corps à 5,9-8,0 s : veste vue de face, de dos, en torsion) ; [164555](https://www.sakugabooru.com/post/show/164555) (ép. 133, 30-39 s : la veste qui suit les bras en vol) ; [139538](https://www.sakugabooru.com/post/show/139538) (film 1, 140 s de dos et 164 s en gros plan sur le col).
- **Pièces** : veste de survêtement orange au haut sombre, col montant blanc avec fermeture, pantalon orange, sandales bleues, holster de cuisse. Sans le motif du dos.
- **Couches** : haut, bas, pieds ; le holster est une pièce rigide.
- **Obtention** : boutique (Robux), en ensemble ; chaque pièce est ensuite mélangeable.
- **Couleurs modifiables** : orange, haut sombre, col.

## 3. Sasuke (inspiration iconique)
- **Références** : sa tenue de la première série (l'examen chûnin).
- **Extraits Sakugabooru** : [121591](https://www.sakugabooru.com/post/show/121591) (ép. 30, 22,0-24,0 s : col ouvert et short en course) ; [164550](https://www.sakugabooru.com/post/show/164550) (ép. 133, 6-8 s : manches et short dans un corps à corps) ; [164555](https://www.sakugabooru.com/post/show/164555) (ép. 133, 34-37 s : appui renversé, les vêtements à l'envers).
- **Pièces** : haut bleu sombre à manches courtes et grand col ouvert, short blanc, manchettes du coude au poignet, bandage de cuisse, sandales. Sans l'éventail du clan.
- **Couches** : haut, bas, pièce de bras (manchettes), pieds.
- **Obtention** : boutique (Robux), en ensemble.
- **Couleurs modifiables** : haut et manchettes, short.

## 4. Lee (inspiration iconique)
- **Références** : sa tenue de la première série (combat contre Gaara).
- **Extraits Sakugabooru** : [252598](https://www.sakugabooru.com/post/show/252598) (ép. 48, contre Gaara : 0-2 s course de face, 13,0-13,5 s gros plan, bandeau à la ceinture visible, 15-16,5 s bandages des mains) ; [252595](https://www.sakugabooru.com/post/show/252595) (ép. 48, même combat, étiqueté « fabric »).
- **Pièces** : combinaison verte d'un seul tenant, jambières orange roulées sous le genou, mains bandées, bandeau porté en ceinture, sandales bleues.
- **Couches** : sous-couche/haut et bas (la combinaison), jambes (jambières), pièce rigide (bandages des mains). Le bandeau, ici à la ceinture, est celui du joueur (pièce 6).
- **Obtention** : boutique (Robux), en ensemble.
- **Couleurs modifiables** : vert, jambières.

## 5. Gilet de chûnin (rang)
- **Références** : le gilet des chûnin et jônin de Konoha (Kakashi, Asuma, Iruka).
- **Extraits Sakugabooru** : [139538](https://www.sakugabooru.com/post/show/139538) (film 1, 149-152 s : Kakashi, col du gilet en gros plan, ombre et reflet) ; [252598](https://www.sakugabooru.com/post/show/252598) (ép. 48, 106-118 s : Gai en gilet, de face et de trois quarts).
- **Pièce** : gilet matelassé olive, col épais roulé, deux poches à rouleaux de chaque côté de la poitrine, fermeture devant. Montré sur un haut uni bleu nuit, pour qu'on le lise comme une couche.
- **Couche** : gilet (par-dessus n'importe quel haut ; la cape ira par-dessus).
- **Obtention** : par le rang (gagner l'examen chûnin).
- **Couleurs modifiables** : aucune (c'est un uniforme de rang), à confirmer.

## 6. Bandeau (4 emplacements)
- **Références** : le bandeau de Konoha selon les personnages : front (Naruto, Sasuke), cou (Hinata), bras (Shikamaru), ceinture (Lee).
- **Extraits Sakugabooru** : [252598](https://www.sakugabooru.com/post/show/252598) (ép. 48, 13,25 s : à la ceinture, Lee) ; [121591](https://www.sakugabooru.com/post/show/121591) (ép. 30, 12 s : au front, Neji, de face ; 0 s : au front, Sasuke).
- **Pièce** : bande de tissu, plaque d'acier bombée sans symbole (deux lignes gravées), nœud et deux pans derrière.
- **Emplacements** : front, cou, bras, ceinture, au choix du joueur (DEC-063). Pièce rigide (`Accessory` sans `WrapLayer`).
- **Obtention** : offert à la fin du premier duel (à confirmer avec le DEV).
- **Couleurs modifiables** : tissu (bleu nuit, noir, rouge…), plaque (acier, laiton).
