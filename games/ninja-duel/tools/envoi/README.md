# L'envoi en série (OUTILLEUR, 21/12/2026, DEC-062 / DEC-063)

La demande : « un dossier de FBX ou de `.rbxm` part d'un coup par l'assistant de Studio (`open_cloud_invoke`). Les numéros s'écrivent dans `LayeredWear` / `DistrictKit`, et la planche se lance seule. C'est ce qui permet de « passer au gros ». »

Le chemin suivi est celui que l'ANIMATEUR a pris à la main le 20/12 pour SetSeriesHero (FBX → import → Accessory → `.rbxm` → envoi → numéro). Les étapes de Studio sont maintenant écrites une fois pour toutes, et chaque envoi est gardé dans un registre.

| Fichier | Rôle |
|---|---|
| `envoi.py` | Le plan d'un lot, les appels d'envoi prêts pour `open_cloud_invoke`, le registre, l'écriture des numéros, les commandes de la planche |
| `envoi_studio.luau` | L'étape de Studio (Édition, `execute_luau`). `NDEnvoi.garment` fait l'Accessory d'un vêtement importé. `NDEnvoi.piece` lit le mesh et la texture d'une pièce du kit |
| `rbxm.py` | Lit un `.rbxm` sans Studio et contrôle une Accessory avant l'envoi : une seule Accessory, un Handle, un WrapLayer pour un vêtement superposé, une attache, le bon `AccessoryType` |
| `registre.json` | Chaque fichier envoyé, par son empreinte (sha256), avec son numéro d'asset. Un fichier déjà envoyé ne repart pas |
| `test_envoi.py` | Les tests, sans Studio ni envoi |
| `essais/` | L'Accessory faite par la chaîne le 21/12 (voir plus bas), et une petite extraction Studio, qui servent aux tests |
| `extraire_studio.luau` | (21/12) Sortir un modèle de Studio : la forme de chaque pièce (mesh lu par `EditableMesh`, ou forme d'une Part) rangée en JSON dans `ServerStorage.NDExtract.<nom>` |
| `vers_blender.py` | (21/12) Dans Blender : relit ce dossier (exporté en `.rbxm`) et bâtit le `.blend`, une pièce par objet, à sa place |
| `test_vers_blender.py` | Ses tests, sans Studio ni Blender |

**Un envoi crée un asset définitif sur le compte de François.** Open Cloud ne peut pas supprimer un Model ; seul le tableau de bord le peut. Le contrôle et le registre existent pour cette raison. Ne jamais renvoyer pour contourner une modération en attente.

## Ce qu'il faut avant un lot

- **Une Studio ouverte sur une place publiée de François**, avec les droits `asset:read` et `asset:write` de l'assistant. Une place non publiée n'en a pas. L'ANIMATEUR a pris l'« Expérience sans titre » 75687089803204, sans rien y enregistrer.
- **Le dossier du lot dans un dossier partagé avec l'assistant** (Assistant Settings, MCP Permissions, Local file access) : `~/Documents/NinjaDuel/LAB/envoi/<lot>/`. `LAB` y a été ajouté le 20/12.
- **Le créateur** : le compte de François, 10699076432. L'étape de Studio le redit (`StudioService:GetUserId()`).

## Les fichiers d'un lot

Le nom suffit. Un `envoi.json` dans le dossier peut aussi tout dire (`fichier`, `sorte`, `article`, `nom`, `type`, `ordre`, `slot`, `attache`, `solid`, `wall`, `breakable`).

| Sorte | Nom du fichier | Ce qui part |
|---|---|---|
| vêtement superposé | `<Article>__<Nom>__<Type>.fbx` (ou `.glb`), avec `<Nom>_InnerCage` et `<Nom>_OuterCage` dedans | Le FBX (la source). Puis l'Accessory faite dans Studio, en `.rbxm` (le final) |
| Accessory déjà faite (vêtement, ou pièce rigide : cheveux, bandeau, gourde) | `<Article>__<Nom>__<Type>.rbxm` | Le `.rbxm`, après contrôle |
| pièce du kit de quartier | `kit__<Nom>.fbx` (ou `.glb`) | Le FBX ; puis le mesh et la texture lus dans Studio |

`<Article>` est l'id de la Boutique (`TopTunicNavy`). `<Type>` est le type de Roblox (`Shirt`, `Pants`, `Jacket`, `LeftShoe`… ; pour une pièce rigide `Hat`, `Hair`, `Back`…).

## Un lot, pas à pas

Les fichiers sont sur le Mac. `plan`, `note`, `studio` et `lu` tournent sur le clone de l'OUTILLEUR (`~/Library/Caches/nd-outilleur`, `--registre` vers son `registre.json`). Ensuite `plan.json` et `registre.json` reviennent dans le dépôt : `ecrire`, puis commit.

1. `python3 tools/envoi/envoi.py plan <dossier>` donne, fichier par fichier, la suite : envoyer, Studio, fait, ou ce qu'il faut corriger. Un `.rbxm` est lu et contrôlé ici.
2. `python3 tools/envoi/envoi.py appels <dossier>` donne les appels prêts : `POST /assets/v1/assets`, le corps (`Model`, nom, créateur), le fichier, les droits.
   - Pour chacun : `open_cloud_invoke`, puis `GET /assets/v1/operations/<id>` jusqu'à `done`.
   - Puis `envoi.py note <dossier> <fichier> <assetId> --etape source|final`.
3. **Un vêtement** :
   - `insert_asset(<source>)` dans l'Édition de la Studio ;
   - `envoi.py studio <dossier> <fichier> <chemin inséré>` donne le Luau, à passer à `execute_luau` (Edit). L'Accessory est dans `ServerStorage.NDEnvoi.<Nom>` ;
   - `export_rbxm` vers `<dossier>/<Nom>_Accessory.rbxm` ;
   - `envoi.py lu <dossier> <fichier> '<réponse JSON>' --accessoire <le .rbxm>` : le `.rbxm` est contrôlé ;
   - retour à l'étape 2 pour le final.
4. **Une pièce du kit** : `insert_asset(<source>)`, `envoi.py studio …` (`NDEnvoi.piece`), puis `envoi.py lu <dossier> <fichier> '<réponse JSON>'`.
5. `python3 tools/envoi/envoi.py ecrire <dossier>` écrit les numéros. Un article n'entre dans `LayeredWear.Items` que complet (tous ses vêtements du lot envoyés). Une pièce entre dans `DistrictKit.Pieces`. Les commentaires au-dessus d'un article remplacé restent.
6. `python3 tools/envoi/envoi.py planche <dossier>` donne les appels de la planche : les articles du lot, puis les combinaisons prêtes (`tools/tenues/combinaisons.json`). Ensuite `tools/tenues/README.md`.
7. **À la fin** :
   - retirer `ServerStorage.NDEnvoi` et les modèles insérés de l'Édition ;
   - ne jamais enregistrer la place ;
   - commit de `registre.json` et des données.

## L'Accessory, comment elle est faite

Comme celles de l'ANIMATEUR :
- `Accessory <Nom>`, avec l'`AccessoryType` du type ;
- dedans, `MeshPart Handle`, avec le `WrapLayer` posé par l'import ;
- sous le Handle, l'attache du corps : `BodyFrontAttachment` pour un haut, `WaistFrontAttachment` pour un bas, `Left/RightFootAttachment` pour une chaussure.

Le Handle et l'attache sont placés là où le vêtement a été dessiné sur le corps-gabarit de Roblox. Le centre de la cage de référence (la cage du gabarit) est `REF`. Les positions des attaches du gabarit viennent de `Rig_and_Attachments_Template.fbx` et `Combined-Template.fbx` (`LAB/gen/cages`), repère de Blender passé en repère de Roblox.

**Vérifié dans Studio le 21/12, sans aucun envoi** (NATIVE_STUDIO, observé par Claude) :
- la veste et le pantalon SetSeriesHero du jeu (100166345117757, 103796225139057) ont été défaits en « modèle importé » (le MeshPart et son WrapLayer, posés n'importe où), puis refaits par `NDEnvoi.garment` ;
- résultat : même attache, à 0 près, même Handle, même type, même ordre, mêmes cages ;
- `export_rbxm` puis `rbxm.py` : `Accessory → Handle → WrapLayer + BodyFrontAttachment`, le contrôle passe (`essais/SeriesJacket_Test_Accessory.rbxm`).

## Limites

- **Pas encore lancée de bout en bout sur un vrai lot.** L'envoi lui-même (`open_cloud_invoke` puis le suivi de l'opération) est celui que l'ANIMATEUR a fait le 20/12. Le premier lot réel sera la première vague (DEC-063), quand François aura validé les silhouettes.
- **Si l'import ne pose pas de WrapLayer**, `NDEnvoi.garment` le fait avec les cages voisines (`<Nom>_InnerCage`, `<Nom>_OuterCage`). Ce cas n'a pas encore été vu.
- **Une pièce rigide part en `.rbxm` déjà fait.** Sa place sur le corps dépend de la pièce : l'attache se règle dans Blender ou dans Studio.
- **Les commandes ne tournent pas seules.** Une étape qui parle à Studio passe par un appel d'outil (Claude). Le script prépare tout et garde tout ; il n'envoie rien lui-même.

## Faire entrer un modèle du Creator Store (21/12, DEC-064 / DEC-065)

**Pourquoi le jeu ne peut pas le charger.** Roblox ne laisse charger un modèle par script (`InsertService:LoadAsset`, donc `Server/District.import`) que s'il appartient au propriétaire du jeu : créé par lui, ou pris sur le Creator Store. Pour les trois candidats du DEV, la réponse est « Requester does not have permission for Asset ». Studio, lui, les insère (`game:GetObjects`, comme la Boîte à outils), mais un script du jeu ne le peut pas.

**Pourquoi on ne peut pas encore les passer dans Blender.** La forme d'un mesh ne se lit (`AssetService:CreateEditableMeshAsync`) que si ce mesh appartient au compte ou lui a été partagé. Pour les 25 meshes de « Big jungle tree » : « no permission to load asset ». Les Parts simples, elles, passent.

**La chaîne, prête et vérifiée le 21/12** :
1. `extraire_studio.luau`, dans une Studio à soi (Édition), lance `NDExtract.fromAsset("<Nom>", <id>)`. La réponse donne les pièces, les meshes lus et les refusés.
2. `export_rbxm` (robloxstudio-mcp) de `ServerStorage.NDExtract` vers `~/Documents/NinjaDuel/LAB/imports/<lot>.rbxm`.
3. Dans Blender (`execute_blender_code_for_cli`) : `vers_blender.build(<rbxm>, ~/Documents/NinjaDuel/BLENDER/imports)`. Il bâtit un `.blend` par modèle et un rendu de contrôle. Un mesh refusé devient une boîte grise marquée `refusee`.
4. L'ANIMATEUR retravaille le `.blend` (DEC-065 : échelle, nettoyage, couleurs, ombres). Ensuite l'export FBX, puis l'envoi en série (`kit__<Nom>.fbx`) : le mesh envoyé est au compte, le jeu le charge.

Essai du 21/12 :
- la veste SetSeriesHero (au compte) arrive entière dans Blender, 1 210 sommets, à la bonne forme ;
- « Big jungle tree » : ses 160 Parts arrivent, ses 25 meshes sont refusés.
- Rendus : `docs/reports/quartiers/constats-2026-12-21/blender_*.jpg`.

**Essai du 26/12, après la prise des trois modèles sur le compte de François (son oui du 26/12, 0 h 08).**
- `InsertService:LoadAsset` les charge maintenant tous les trois : « Big jungle tree » (203 objets), « Low Poly Tree » (3) et « GenericRoots » (1). Le jeu peut donc les charger par script (`Server/District.import`).
- Leurs meshes restent illisibles : 25 sur 25, 2 sur 2 et 1 sur 1, avec « no permission to load asset ». Posséder le modèle ne donne pas ses meshes, qui restent à leurs auteurs.
- Pour les passer dans Blender, il reste l'export OBJ à la main ou la clé Open Cloud (ci-dessous). Sinon, on les met en jeu tels quels (oui de François du 21/12 pour les arbres), en cachant ou en déplaçant des pièces dans Studio.
- Les pièces de « Big jungle tree » : 3 troncs, dont 2 de 18 × 28 × 20, et 22 touffes de 4 à 15 studs. Les 160 Parts de branches, lianes et racines sont lues.

**Ce qui débloque les modèles des autres** (à décider par François) :
- les prendre sur le Creator Store avec son compte (gratuit) : fait le 26/12 pour les trois. `LoadAsset` les charge, mais leurs meshes restent illisibles ;
- sinon, accorder à l'Assistant le droit Open Cloud `legacy-asset:manage`, qui permet de télécharger le fichier d'un mesh (`/asset-delivery-api/v1/assetId/<id>`), depuis une place publiée ;
- ou exporter le modèle en OBJ depuis Studio (Fichier, Exporter la sélection), à la main.

