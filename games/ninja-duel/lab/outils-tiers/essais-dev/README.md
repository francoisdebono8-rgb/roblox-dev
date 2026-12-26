# Les outils tiers essayés par le DEV (26/12/2026)

Demande de François (26/12, 1 h 47) : « que chaque discussion me dise ce qu'elle en a tiré ». Chaque outil a tourné par **son propre code** (`lab/outils-tiers/`), sur les données du jeu : d'abord hors de Studio, puis dans Studio le 26/12 de 13 h 50 à 14 h 35, dans une place à moi, pendant de vrais duels (section « Dans Studio »). **Aucun de ces outils n'est entré dans le jeu** ; deux idées, si, écrites par nous.

| Outil | Verdict | Ce qu'on en garde |
|---|---|---|
| ShapecastHitbox | **gardé, comme contrôle hors du jeu** | Il dit si le poing ou le pied dessiné touche le corps dessiné, et à quelle image. |
| SpringShaker | non | rien |
| RbxCameraShaker | non | rien |
| BlinkBlox | non, l'idée oui | N'envoyer que ce qui change : **fait par nous**, `Shared/Wire` (NET-002). |
| ProfileStore | non, l'idée oui | Demander à l'ancien serveur de lâcher le profil : **fait par nous**, `Progression.askFor` (JOUEUR-004). |

## Dans Studio (26/12, 14 h ; version 9a140328, deux autres places en jeu sur le même Mac)

**ShapecastHitbox** : posé sur les vrais corps dessinés (il a fallu rendre leurs membres visibles aux rayons : seuls la tête, le torse et la racine le sont).
- Les quatre coups de LION touchent à une image près (40 ms, à 38 images par seconde) de l'impact dessiné.
- Sa hitbox à durée limitée s'arrête trop tôt : à 59 images par seconde, 0,40 s pour 0,50 demandées. Confirmé.
- **Il a montré trois vrais défauts, corrigés** : l'éclair du coup s'allumait au ventre, ou derrière le corps, alors que le poing touchait la tête ; la première paume de GENTLEFIST était jouée deux fois ; le deuxième coup de MIRAGE aussi, à cause de son aiguille.
- En cherchant pourquoi, un quatrième : un coup donné au bout d'une ruée s'entendait quand il était encore dessiné jusqu'à 5 studs trop court (`tools/syphodev/net_view.luau`, `tests/Arrive`).

**SpringShaker, RbxCameraShaker** : ajoutés par-dessus la caméra du jeu. Le premier (`Impact`) bouge de 0,8 stud pendant 0,7 à 1,1 s, dans une direction tirée au hasard ; deux secousses de suite montent à 1,65. Le second (`Bump`) bouge de 0,15 stud et tourne d'un degré pendant plus d'une seconde. À notre rythme, le coup suivant part avant la fin. Refusés.

**BlinkBlox** : sur les mêmes envois d'un vrai duel, 28 Ko/s contre 192 en tables entières. Mesuré ensuite sur le canal du jeu lui-même : 99 Ko/s avant, 21 à 43 Ko/s avec `Shared/Wire`, dont 14 à 31 sont la réplication de Roblox (0,4 à 0,9 Ko par envoi, contre 6 à 7). 359 envois sur 359 relus à l'identique, sur une ligne simulée à 150 ms avec 0,5 % de pertes aussi. À savoir : un champ déclaré `f32` au lieu de `f64` (l'heure du serveur) se trompait de 64 secondes sans un mot.

**ProfileStore** : sa fausse sauvegarde marche dans le moteur (première session en 2 ms, données gardées). Deux vrais serveurs ne se testent pas depuis Studio : ce qui les départage reste le calcul ci-dessous.

## ShapecastHitbox : 494 coups dessinés, 7 gestes à côté

- Il ne peut pas décider des coups : les membres ne sont posés que chez le client, le serveur ne connaît que les racines. Il sert donc à contrôler les dessins.
- Résultat : le dernier coup de pied de LION s'arrêtait à 0,9 stud de l'autre, son coup de pied sur les mains aussi ; le pas de côté de COPYCAT à 0,7 ; quatre coups de MIRAGE entre 0,3 et 0,7. Tous sont redessinés. `tests/GroundBlows` le vérifie désormais sans lui.
- SAND n'est pas concerné (c'est le sable qui frappe), ni les coups donnés par les doubles de LEGION.
- Vu en le lisant : un rayon ne voit pas un corps dans lequel il commence ; et au-dessus de 60 images par seconde, une hitbox à durée limitée s'arrête trop tôt (`activeTimer` baisse à chaque image, `lastClock` non).

```
lune run tools/syphodev/fight_rows.luau Lion FIGHTS/Lion.string.json - 2.6 99
python3 lab/outils-tiers/essais-dev/touch_export.py DIR FIGHTS/*.json
lune run lab/outils-tiers/essais-dev/touch.luau DIR OUT.json
```

## SpringShaker et RbxCameraShaker : le même coup fort, trois caméras

`lune run lab/outils-tiers/essais-dev/cameras.luau`

| | l'adversaire glisse sur l'écran | il grossit |
|---|---|---|
| la nôtre (`Camera.BEATS.last`) | 0,3 % | jusqu'à 1,43 fois |
| SpringShaker, réglage `Impact` | 4,1 % en moyenne, 7,0 au plus, au hasard | 0,94 à 1,08 |
| RbxCameraShaker, réglage `Bump` | 0,8 % en moyenne, au hasard | 0,99 à 1,01 |

- La nôtre va vers lui, toujours dans le même sens ; les deux autres tirent leur direction au hasard, sans lien avec le coup.
- SpringShaker à 30 images par seconde : `Landmine`, `ExplosiveBullet` et `Vibration` ne sont plus stables, la caméra part à 10 studs (sa propre limite). Deux secousses qui se suivent : la boucle s'arrête avec la première, la seconde est coupée.

## BlinkBlox : ce qu'un duel envoie

`net_record.luau` joue vingt secondes d'un match et pèse chaque envoi ; `net_schema.py` écrit les fichiers `.blink` ; `net_blink.luau` fait tourner les modules que BlinkBlox a compilés ; `net_changes.luau` pèse la version maison.

| | octets par envoi | par joueur |
|---|---|---|
| aujourd'hui (estimation, avant compression) | 5 625 | 165 Ko/s |
| tout, en tampon compact (BlinkBlox) | 1 044 | 31 Ko/s |
| seulement ce qui change, en tables, sans outil | 776 | 23 Ko/s |
| seulement ce qui change, en tampon (`state` de BlinkBlox) | 284 | 8 Ko/s |
| **`Shared/Wire`, dans le jeu** : seulement ce qui change, et les temps qui courent ne sont plus redits | **153** | **4,5 Ko/s** |

- `Shared/Wire` est mesuré sur sept matchs entiers et les huit kits (`tests/Wire`, 3 822 envois) : le client y tient à chaque envoi exactement ce que le serveur a pris. Coût : 0,06 ms à l'envoi, 0,03 à la réception.
- 44 des 89 champs d'un combattant ne bougent jamais pendant ces vingt secondes ; 76 % des octets des deux combattants sont ceux de l'envoi d'avant.
- La relecture côté client est exacte : 600 envois sur 600.
- Pourquoi pas l'outil : un schéma de 89 champs à tenir à jour à la main à chaque champ ajouté, et 320 Ko de code généré. Un `state` d'environ 25 champs produit déjà un module que Luau refuse (plus de 200 variables locales).

## ProfileStore : les mêmes accidents pour nos sauvegardes et pour lui

`lune run lab/outils-tiers/essais-dev/saves.luau`

| | les nôtres, avant | ProfileStore | les nôtres, depuis JOUEUR-004 |
|---|---|---|---|
| le serveur tombe : profil retrouvé après | 87 s (92 au pire) | 46 s | **13 s** |
| le serveur tombe : jeu perdu | 22 s | 160 s | 22 s |
| l'ancien serveur croit encore qu'il est là | 86 s | 5 s | **2,3 s** |
| stockage coupé 3 minutes | rien de perdu | rien de perdu | rien de perdu |
| écriture passée mais réponse en erreur | comptée une fois | comptée une fois | comptée une fois |
| fiche qu'il ne reconnaît pas | refusée, intacte | **remplacée par une fiche vide** | refusée, intacte |
| appels au stockage, 12 joueurs | 22,8 par minute | 1,9 par minute | 22,8 par minute |

- Nos fiches ne sont pas à son format : branché tel quel, il aurait remis à zéro tous les profils existants.
- Ce qu'il faisait mieux : il demande à l'ancien serveur, par `MessagingService`, de lâcher le profil, puis le prend au bout de 40 s s'il ne répond pas. Le nôtre le fait maintenant, et n'attend que 12 s : nos écritures étaient déjà gardées par une révision, prendre le profil plus tôt ne risque que les 30 dernières secondes. Un serveur que le joueur a quitté ne peut pas le reprendre à celui où il est (`since`, sur le verrou).
