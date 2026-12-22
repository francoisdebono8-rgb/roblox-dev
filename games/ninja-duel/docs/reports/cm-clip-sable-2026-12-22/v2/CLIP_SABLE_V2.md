# CM : « A SAND NINJA BEAT ME. », version 2 (22/12/2026)

- Avis de François sur la v1 (16 h 18) : « Les costumes ne vont pas totalement. Le problème des boucliers de sable est mal fait. Sinon, ça va, c'est un peu drôle. »
- Gardé : l'histoire et les gags. Refait : les trois tenues, le bouclier, la vague, le tas de sable, la poussière. Tous les plans sont retournés.
- Durée 18,7 s, 1080 x 1920, 561 images, 29,9 images différentes par seconde, -14,4 LUFS, pic -1,7 dB, ni noir ni image figée. Avis attendu, rien n'est publié.

## Ce qui a changé
- **Tenues** (`tools/blender/clans_model.py`) : habit sombre dessous, vraies pièces de tissu par-dessus. DUNE : mante rayée, manteau ocre, lunettes. TIDE (remplace la Brume) : cape de paille, masque corail, flotteur de verre. STORM : plastron laqué, une grosse épaulière, deux tiges de cuivre. Signes à nous, cousus sur le tissu ; plus de plaque de métal sur les bandeaux.
- **Sable** (`tools/blender/sandstone.py`) : volumes pleins (distance signée + bruit, puis maillage), matière Sand, couches peintes. Un rempart à créneaux avec le signe du clan, le même percé, une vague qui s'enroule, un tas, des mottes ; poussière et grains en ParticleEmitter ralentis avec le film (`S.grit` dans `mk.py`).
- **Vrais duels** : le moteur décide toujours du blocage, de sa hauteur et de sa durée ; le clip dessine le rempart à la place du modèle SandShield et recule le rival dessiné derrière lui (`NDCM_SCENE_SABLE_V2_DUEL.luau`).

## Pour le jeu
- Le bouclier de sable actuel (SandShield, agrandi à 1,55) se lit comme des rubans qui partent vers le ciel. Le rempart du clip peut le remplacer : à proposer à l'ANIMATEUR si François valide.

## À savoir pour la prochaine fois
- Deux modules de duel chargés dans la même partie écoutent tous les deux LiveCfg : vider `cams` de l'ancien avant d'utiliser le nouveau.
- `koHold` doit être entre 3 et 10 s. Rues : Legion = grande rue, BackAlley = ruelle (côté -1), Leaf = terrain d'entraînement (côté -1).
- Un autre Studio en Play fait perdre des images aux vrais duels : regarder `list_roblox_studios` avant de filmer.
- Si `start_stop_play` reste sur « hasn't finished yet », `solo_playtest` (robloxstudio-mcp) démarre la partie.
