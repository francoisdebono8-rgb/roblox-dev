# Vestiaire V5 : la V4 dans Roblox Studio (DESIGN, 26/12)

Demande de François (25/12, 23 h 49) : la V4 devient la référence. Finir le vestiaire à partir de D3, l'intégrer tout de suite dans Studio, monter le système graphique dans Figma, préparer les 31 autres écrans sans les poser.

**Figma** : https://www.figma.com/design/EYm5uHoYGYhZsjR93hx7ow (fondations et composants, comparatif maquette et jeu, les 31 écrans et les deux premières maquettes). La V3 et la V4 restent dans leur fichier.
**Exports** : `docs/design/systeme/` (24 pictogrammes, 42 signes de Lame, le trait, La Porte, l'emblème, en SVG). **Sources** : `tools/design/v4`, `tools/design/atelier_v5`.

![Les tenues dans Studio](studio-1-tenues.jpg)

Vidéo sans coupure, à la souris, du menu au masque : `parcours_vestiaire.mp4` (16 s).

## Ce qui est dans le jeu (interrupteur `UI4`, éteint en production)
- La pièce en 3D, avec la lumière du rendu Blender reposée sur ses propres murs depuis l'œil du jeu (`InkRoom`, `MeshKit.from`).
- Le rideau (un pan par rayon), la tringle, les têtes de bois sur leur tablette, les rouleaux de tissu, les gestes au pinceau sur du lin, les titres au pinceau.
- Lame, les pictogrammes et le trait dans une image de 1024, sans rien téléverser (`Ink`, `InkData`).
- Six hauts en tissu simulé et sept bas recousus pour ces corps (`Cloth`, `ClothData1-10`), 4 000 à 11 000 triangles chacun.
- Les expressions et une phrase courte quand il essaie, le visage qui s'approche pour les cheveux, le masque et le bandeau.
- Téléphone, tablette 4:3, souris, clavier, boutons de la manette.

## Mesuré dans Studio (Mac de François, deux ou trois Studio ouverts)
| Quoi | Résultat |
|---|---|
| Première ouverture, préparée pendant le menu (`D.warm`) | 0,7 s |
| Première ouverture, rien de préparé | 10 s, machine chargée |
| Réouverture | 0,2 s |
| Images par seconde, village puis vestiaire | 36 puis 29 ; 31 puis 21 quand un autre Studio jouait |
| Changer de tenue, de rayon | 30, pire image 110 ms |
| « Wear it » jusqu'à la réponse du serveur | 475 ms |
| Neuf changements de rayon en une seconde | le dernier est affiché, rien ne reste accroché |

## Ce qui reste
- **Ouvrir dans les premières secondes de la partie prend jusqu'à 10 s** : la préparation part 8 s après le menu. Un message « The tailor is laying out your clothes… » s'affiche en attendant.
- **Les bras et les chevilles** de l'avatar de François : ses parties se recouvrent (jambe haute de 2,18 pour 1,217 dans `Ref`, pied de 1,03 pour 0,30). Nos vêtements suivent `Size / Ref`, donc s'étirent trop, et la peau dépasse au coude et à la cheville.
- Restent aux anciens modèles : bras, pieds, jupe croisée, sept hauts.
- Le prix sous une tête à longue tresse est caché par la tresse.
- Pas essayé : une vraie manette (les boutons ont été simulés), un vrai téléphone, l'achat au marché, les mouvements réduits.
- La lumière chaude arrive tout de suite quand on ouvre depuis la grande rue, et 3 à 6 s plus tard quand on ouvre de loin (le moteur recalcule ses lumières).
