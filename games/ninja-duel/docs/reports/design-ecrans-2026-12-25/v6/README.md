# V6 : menu, interface du village, vestiaire corrigé (DESIGN, 26/12)

Demande de François (26/12, 2 h 28) : dernière passe DESIGN avant la phase commune. Enrichir la direction choisie, sans en chercher une autre ; donner vie au menu ; laisser voir le village ; préparer le combat ; et surtout que personne n'ait à refaire ce travail à partir d'une description.

- **Pour intégrer** : `docs/design/systeme/INDEX.md` (bibliothèque, modules, réglages, qui dépend de quoi).
- **Film** : `parcours_menu_vestiaire.mp4`, 30 s sans coupure dans Studio, du village au vestiaire et retour. Il est filmé juste avant deux derniers réglages : les images figées en mémoire et le visage sur « Settings ».
- Tout est derrière l'interrupteur `UI4`, éteint en production. Rien n'est publié, rien n'est téléversé.

## Ce qui est dans le jeu
**Menu** (variante B, « La coupe »). La rue et lui d'un côté, la nuit et le dessin de l'autre.
- Il répond à chaque entrée : garde, signes puis chakra dans les mains, manche, main sur les yeux, pièce lancée, doigt tendu. Son visage change avec.
- La caméra tourne autour de lui et revient d'où elle vient ; on peut fermer à mi-chemin.
- Un passant qui coupe le champ n'est pas dessiné, le temps qu'il passe.

**Village**. Au repos : la carte et La Porte. L'objectif reste cinq secondes, puis revient si on s'arrête. Le nom du lieu apparaît en y entrant. L'étiquette de parole remplace la boîte grise de Roblox. La carte est peinte depuis le vrai plan.

**Vestiaire**.
- Neuf expressions, et deux ou trois réactions différentes par rayon. Elles tiennent tant qu'il tient le geste ; sous un masque entier, on ne les dessine pas.
- Une lumière douce de face garde les plis du bleu marine.
- Les cheveux hauts ne montent plus sur les noms du rideau quand il s'approche.
- Le col haut n'a plus d'anneau de tissu à côté du coude.
- Le retour n'est plus sous les boutons de Roblox.

## Vérifié dans Studio (NATIVE_STUDIO, observé par Claude, pas l'avis de François)
| Quoi | Résultat |
|---|---|
| Ordinateur 1920 × 1080 et 1280 × 720 | vu |
| Téléphone, iPhone 14 simulé | village, menu et vestiaire vus ; le menu touché du doigt simulé |
| Tablette 4:3, 1024 × 768 | menu vu |
| Clavier, souris, boutons de manette simulés | menu et retour du vestiaire vus |
| Menu ouvert et fermé six fois en une seconde | caméra, corps et contrôles reviennent |
| Images par seconde (Mac de François, builds et autre Studio en marche) | village 40, menu ouvert 36, pendant l'ouverture 25, vestiaire 34 |
| Mémoire des images et maillages | des refus avant ; aucun après avoir figé nos 56 images |

## Limites
- **Étiquette de parole** : toujours au premier plan dans le jeu, mais les captures de Studio ne montrent pas ce qui est dans ce mode. Pour la photographier je l'ai passée derrière le décor : sur `studio-8`, il cache le bouton. Son vrai rendu reste à voir à l'œil.
- **Barre de Roblox** : elle n'apparaît pas non plus sur les captures. Sa place est lue au moteur et laissée libre, à confirmer à l'œil.
- Grande carte : le village est peint, mais son cadre et sa colonne sont encore l'ancienne page.
- Les mains sont celles du corps standard : les signes et la pièce se lisent, les doigts non.
- Pas vérifié : un vrai téléphone, une vraie manette, « réduire les mouvements » dans le menu, et tous les vêtements un par un en mouvement.
- Les vêtements restent en pièces rigides au coude et au genou ; la version en couches est chez l'ANIMATEUR.
- **Pas intégrés**, maquettes seulement : combat, choix du combattant, affiche, victoire, défaite, dojo, progression. Le personnage de « Choix du combattant » est un remplaçant.
- Figma : les 22 maquettes V6 n'y sont pas. La formule de François permet vingt écritures par mois, déjà utilisées. Elles sont en SVG à calques dans `docs/design/systeme/maquettes`, à glisser dans la page.
