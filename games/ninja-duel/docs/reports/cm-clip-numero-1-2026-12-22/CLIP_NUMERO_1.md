# CM : clip « WATCH THE NUMBER. » (22/12/2026)

Statut : livre a Francois, pas publie. 14,8 s, 1080x1920, 30 i/s, 28,5 images differentes par seconde, -15 LUFS, crete -2 dBFS.

## Idee
Fiche produit : monde de duels ninja en 1v1, but = etre le meilleur. L'avatar monte de #99 a #1, un duel et un pouvoir du jeu par place (feu, terre, foudre, puis finale feu / vent / substitution / slam). Une fois #1, tout le monde fait la queue pour le defier.

## Fabrication
- Moteur du jeu dans Studio, effets reels du module client `Effects`, sons du jeu repris de l'enregistrement et completes par des sons synthetiques. Mise en scene image par image : ce n'est pas une partie jouee.
- `tools/capture/command-bar/NDCM_STAGE.luau` + `NDCM_STAGE_NUMBER.luau` : un seul module a l'execution (stage puis scene). Le moteur demande maintenant `NDCM_CastMesh`, `NDCM_NinjaMesh` et `NDCM_NumMesh`.
- Pieces Blender : `ninja_*.py` (bandeau, rubans, etoile...), `num_*.py` (chiffres 3D, car l'enregistreur ne prend pas les BillboardGui).
- Bannieres de l'arene : texte remplace pendant le tournage seulement, cote client. Dans le jeu elles portent encore les mots de l'examen de la serie (a decider avant publication).

## Enregistreur Studio
`video_capture` coupe des fichiers au hasard (7 a 40 images au lieu de 200), surtout la premiere prise apres un chargement. Regle : comparer `nb_frames` du fichier a `encoded_frame_count` du manifeste, faire une prise a blanc, laisser 4 s de repos, refaire si besoin.

## A ajouter au jeu si le clip marche (accord de Francois necessaire)
Voir la fin de `TEXTES.md`.
