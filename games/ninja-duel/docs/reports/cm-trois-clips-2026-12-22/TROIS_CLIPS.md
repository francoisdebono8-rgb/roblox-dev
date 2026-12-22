# Trois clips mis en scène (22/12)

Demande de François, 00:59 : « creer 3 de sorte ». Trois clips dans le style du clip du voleur. Personnages originaux, sans nom ni image tirés d'un manga.

| Clip | Durée | Idée | Mécanique du jeu montrée |
|---|---|---|---|
| FIND THE REAL ONE. | 17,3 s | trois avatars, le bandit frappe trois bûches | substitution (`Combat:substitute`) |
| DON'T BREAK HER WALL. | 18,1 s | un duel devant le mur fraîchement peint d'une vieille dame | murs qui cassent (`WorldReaction.breach`) |
| DON'T LOOK DOWN. | 17,9 s | course sur les toits, le voleur fête trop tôt | course des toits (`RooftopRace`) |

## Refaire une prise
1. Importer `NDCM_CAST.rbxm` (sorti de `tools/blender/cast_*.py`) dans ReplicatedStorage, lancer Play, habiller l'avatar et le garder dans `_G.AvatarMaster`.
2. `NDCM_STAGE.luau` suivi d'une scène `NDCM_STAGE_*.luau` forme un seul module. `_G.StageFreeze` fige un instant, `_G.StageT0 = os.clock() + 1` lance la scène.
3. Filmer en deux morceaux de moins de 11 s : `video_capture` s'est arrêté deux fois vers 13 s sans avertissement. La scène ne dépend que du temps, les morceaux se raccordent.
4. Monter avec `edkit.py` et `edit_a/b/c.py`.

## Contrôles
1080x1920, 30 i/s, aucune image noire ni figée, volume autour de -14 LUFS, pic sous -0,7 dBFS. Le son n'a pas été écouté, seulement mesuré.

Rien n'est changé dans le jeu : la vieille dame, le tonneau et les bûches à visage n'existent que pour ces clips.
