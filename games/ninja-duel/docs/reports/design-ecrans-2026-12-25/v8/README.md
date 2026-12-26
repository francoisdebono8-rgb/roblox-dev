# Vérification de la V8 dans Studio (DESIGN, 26/12, 18 h à 18 h 31)

Place de test à part, fenêtre à part (accord de François), rien de publié, `UI4` éteint en production.

| Preuve | Ce qu'elle montre |
|---|---|
| `1-aura-avant.jpg`, `2-aura-apres.jpg` | une aura essayée : invisible devant la rue, puis dessinée derrière lui sur la toile de nuit |
| `3-les-neuf-auras.jpg`, `4-chakras.jpg` | chaque aura et sept couleurs de chakra, une par une |
| `5-menu-deux-reponses.jpg` | chaque entrée du menu a deux réponses, l'une puis l'autre |
| `6-` à `8-telephone-*.jpg` | iPhone 14 simulé : vestiaire, menu, village |
| `9-controle-combat.jpg`, `10-controle-victoire-affiche.jpg` | la maquette contre le vrai code, sur les écrans posés par le DEV |
| `vestiaire-auras-chakras-ordinateur.mp4`, `vestiaire-telephone.mp4` | les mêmes écrans en mouvement |

**Trouvé et corrigé pendant la vérification**
1. Les auras et les chakras essayés ne se voyaient pas en plein jour : toile derrière lui, et le dessin de l'effet dessus.
2. Avec « NO AURA », il restait dans la pose de la précédente (le catalogue ne marque pas cette entrée `none`).
3. Le mot du quatrième rayon passait derrière ses cheveux : aucun rayon ne pend plus derrière sa tête quand il y a la place.
4. Au téléphone, les dix rayons passaient sous la bourse.
5. L'objectif du menu était coupé au milieu d'un nom.
Le point 5 a été corrigé après la fermeture de Studio : essai TECHNICAL seulement. Les quatre autres sont revus dans Studio.

**Essais** : TECHNICAL, `tests/Pages` (35), la suite et les quatre constructions. NATIVE_STUDIO, ce dossier, console sans erreur. HUMAN_VISUAL_FEEL et LIVE_ROBLOX : ouverts.

**Pas vérifié** : un vrai téléphone, une vraie manette, les sons à l'oreille, la force des vraies auras avec les images du jeu (un fichier local ne les reçoit pas), `releve.luau` dans Studio.
