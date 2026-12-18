# q-native-2 — une prise verticale native avec son manifeste (OUTILLEUR, 18/12 soir)

Prise de test, pas un tournage. Place : copie de la place FILM de la branche `work/outilleur-capture-native-1218` (`b1d85e5a`), dans `LAB/robots/NinjaDuel-capture-native.rbxlx`. Studio au second plan, simulateur `hd_1080` à 540 × 960. Ce sont les observations de Claude, pas l'avis de François.

**La scène.** `sceneFilm` dans les Back Alleys, take 902 : l'avatar (Leaf) contre Naruto (Legion), sans intro. Les temps de la scène :
- 0,8 s : CloneRasengan ;
- 1,6 s : AfterImage ;
- 3,0 s, 3,4 s et 3,8 s : trois coups légers ;
- 5,0 s : DynamicEntry, K.O. à 5,28 s.

**Les fichiers :**
- `manifest.json`, `pts.json` : la capture vidéo de Studio. La vidéo fait 1104 × 1952, 20,1 s, 605 images ; elle reste sur le Mac.
- `clock.json` : `Report:Invoke("clock")` de F4. Les horloges sont complètes ; 14 des 788 images sont gardées.
- `scene.json` : `sceneFilmResult`.
- `replay_deux_angles_ruelle.jpg` : le même combat rejoué par NDReplay, filmé des deux bouts de la ruelle. En haut, depuis l'est ; en bas, depuis l'ouest. Les colonnes sont aux temps 4,0, 5,0, 5,3 et 6,0 s de la scène. Les boutons tactiles du jeu (NinjaTouch) sont encore dans l'image : F4 les coupe maintenant à chaque image (voir plus bas).

`python3 tools/capture/native_take.py tools/capture/mesures/2026-12-18_q-native-2 --f4 clock.json --scene scene.json --out /tmp/nd.json` donne :
- REC de F4 à 6,406 s de la vidéo, STOP à 19,726 s ;
- le t = 0 de la scène à 7,525 s ;
- le DynamicEntry à 12,539 s, le K.O. à 12,805 s.

## L'alignement, mesuré (TECHNICAL / NATIVE_STUDIO)

Studio date la vidéo à l'heure murale (`creation_timestamp_ms`), puis chaque image par `pts`. Pour le vérifier, un panneau 3D blanc a été posé devant la caméra pendant 3 images, à une heure notée par le client. Trois essais :

| Essai | Prévu (heure murale) | Vu dans la vidéo |
|---|---|---|
| 1 | 8,684 s | images de 8,673 à 8,706 s |
| 2 | 10,053 s | images de 10,035 à 10,068 s |
| 3 (SurfaceGui) | 7,403 s | image à 7,41 s |

L'écart est de moins d'une image (33 ms). Le flash de `sceneFilm` (`Lighting`, côté serveur) arrive environ 0,1 s après son heure : c'est le temps qu'il met à atteindre le client.

## Ce que la capture vidéo de Studio montre

- **Visibles** : les pièces 3D, les SurfaceGui, les boutons tactiles du jeu (ScreenGui `NinjaTouch`).
- **Absents** :
  - une BillboardGui blanche de 3000 px devant la caméra, gardée 1 s (deux essais) ;
  - un ScreenGui blanc gardé 3 images (un essai).

Pour le pilote (P3, la bulle du jeu), une bulle en BillboardGui n'apparaîtra donc pas dans la capture native. Une bulle en SurfaceGui, sur une pièce tournée vers la caméra, apparaît.
