# « This guy just stole your money », refait en 3D (22/12, 0 h 24 à 1 h 20)
François, 0 h 24 : « applique toi bcp plus sur le deuxième ». Le collage en papier découpé est remplacé par une scène jouée dans Studio.

- **Principe** : un théâtre côté client. Deux acteurs (copie habillée de l'avatar, voleur original) jouent les clips Blender du jeu (`AuthoredMotion.sample`) avec des poses en plus. Tout dépend du temps `t` : même prise à chaque fois. Rien n'est changé dans le jeu.
- **Fichiers** : `tools/capture/command-bar/NDCM_HUNT_SCENE.client.luau` (la scène), `tools/blender/thief_model.py`, `thief_blender.py`, `thief_pack.py` (voleur, deux visages, gants, corde, sourcils de l'avatar), `voleur_3d_edit.py` (montage, affiche, son).
- **Lancer** : une prise `sceneFilm` pour avoir l'avatar habillé, `_G.AvatarMaster = clone`, `NDCM_HuntMeshB.load()`, `require` de la scène, `H.clean()`, puis `_G.HuntT0 = os.clock() + 1`. `_G.HuntFreeze = t` fige la scène à l'instant `t`.
- **Plans** : accroche, 5 secondes avant, le coup, « Thanks for the Ryō! », la pluie, l'affiche, la poursuite (2), le mur (2), le toit, l'atterrissage, la supplique, le coup de pied, les pièces, le voleur pendu.
- **Décor** : une ruelle ordinaire, un toit, un mur au soleil. Les lieux connus, les passants et un arbre sont masqués à l'écran pendant la prise.
- **À savoir** : la position d'une main se calcule depuis la pose (`handOf`), sinon l'objet tenu a une image de retard. Un écouteur `DescendantAdded` d'une ancienne version efface les acteurs de la suivante : tester le nom `HuntStage`.
- Vol de 60 Ryō sur 300 et prime de 30 : conformes à `Server/Thieves` (20 % et 50 %).
