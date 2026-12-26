# Les outils tiers essayés par le DEV (26/12/2026)

Demande de François (26/12, 1 h 47) : « que chaque discussion me dise ce qu'elle en a tiré ». Chaque outil a tourné par **son propre code** (`lab/outils-tiers/`), sur les données du jeu, hors de Studio. L'essai dans Studio reste à faire : le 26/12 dans la nuit, deux autres discussions y jouaient. **Aucun de ces outils n'est entré dans le jeu** ; deux idées, si, écrites par nous.

| Outil | Verdict | Ce qu'on en garde |
|---|---|---|
| ShapecastHitbox | **gardé, comme contrôle hors du jeu** | Il dit si le poing ou le pied dessiné touche le corps dessiné, et à quelle image. |
| SpringShaker | non | rien |
| RbxCameraShaker | non | rien |
| BlinkBlox | non, l'idée oui | N'envoyer que ce qui change : **fait par nous**, `Shared/Wire` (NET-002). |
| ProfileStore | non, l'idée oui | Demander à l'ancien serveur de lâcher le profil : **fait par nous**, `Progression.askFor` (JOUEUR-004). |

## ShapecastHitbox : 494 coups dessinés, 7 gestes à côté

- Il ne peut pas décider des coups : les membres ne sont posés que chez le client, le serveur ne connaît que les racines. Il sert donc à contrôler les dessins.
- Résultat : le dernier coup de pied de LION s'arrêtait à 0,9 stud de l'autre, son coup de pied sur les mains aussi ; le pas de côté de COPYCAT à 0,7 ; quatre coups de MIRAGE entre 0,3 et 0,7. Tous sont redessinés. `tests/GroundBlows` le vérifie désormais sans lui.
- SAND n'est pas concerné (c'est le sable qui frappe), ni les coups donnés par les doubles de LEGION.
- Vu en le lisant : un rayon ne voit pas un corps dans lequel il commence ; et au-dessus de 60 images par seconde, une hitbox à durée limitée s'arrête trop tôt (`activeTimer` baisse à chaque image, `lastClock` non). À confirmer dans Studio.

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
