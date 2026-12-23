# Brief — Le Marchand d'âmes (marchand_ames, boss)

**État :** **En jeu depuis la vague 4 des biomes (`0.7.4`).** ✅ **livré le 23/12/2026** : le design, la taille (464 × 266) et la tête de carte sont validés par le propriétaire dans l'arène des Enfers. **Sans parchemin suspendu :** il est au moteur.

## 1. Identité

- **Ce qui est décidé** ([M75, M78 à M80](../../../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md)) : le boss des Enfers qui propose des Contrats, un avantage contre une dette de PV à chaque tour ; un Contrat refusé, c'est lui qui le signe. Trois Contrats : force, mana, sang. Un seul corps, aucun second sous 50 %.
- **Les pièces** (propriétaire, 23/12) : le corps et son ombre ; une tête de carte. **Le parchemin suspendu de M80 n'est plus un sprite :** le moteur s'en charge.
- **Famille :** `marchand_ames`, sans autre forme. Le nom du dossier est de l'agent.
- **Lieu :** les Enfers, sous le [soleil noir](../../../decors/hell/arene/hell_arene_soleil_noir_brief.md).
- **Qui il est** (choix du propriétaire, 23/12) : **le notaire sans visage**, une haute robe, un masque lisse et souriant, plusieurs bras qui tiennent plume, sceau et rouleaux. Écartés : le colporteur voûté sous sa hotte de bocaux, le gros négociant à son comptoir.
- **Référence :** aucune ; le propriétaire jugera sur les premières générations.

## 2. Corps et pose

Réponses du propriétaire, le 23/12/2026 :
- **Quatre bras.** Écartés : six.
- **La pose, l'offre :** debout, de face, un peu penché vers le joueur ; une main du bas tend un contrat, l'autre la plume, « signez ici » (sur la figure retenue, le contrat est tenu contre lui, la plume posée dessus : accepté) ; les deux mains du haut se frottent l'une contre l'autre (bloc 3). Écartées : l'accueil d'un prêtre, le travail à un pupitre.
- **Très grand et étroit :** une colonne de tissu, sans pieds visibles, la robe étalée au sol. Écartée : la montagne d'étoffe.
- **La taille :** 464 pixels de haut, comme les deux autres boss.

## 3. Équipement

Réponses du propriétaire, le 23/12/2026 :
- **Les deux mains du haut, vides, se frottent l'une contre l'autre,** devant la poitrine : le marchand qui sait qu'il arnaque quelqu'un et qui savoure déjà ses gains ; cela va avec son sourire. Écartés : le sceau et la fiole d'âme, deux rouleaux.
- **Les deux mains du bas** tendent le contrat et la plume (bloc 2) ; confirmé au bloc 4.
- **Rien sur la robe,** une étoffe nue. Écartés : la ceinture de fioles, les sceaux et rubans.
- **Une capuche haute et pointue** autour du masque. Écartés : le chapeau à large bord, la tête nue.

## 4. Tenue, couleurs, style

Réponses du propriétaire, le 23/12/2026 :
- **La robe pourpre et or,** un velours de banquier. Écartés : le vert bouteille, le noir et or. À surveiller : le ciel rouge ; le pourpre se tient sombre, tiré vers le vin, et le liseré d'or cerne la silhouette.
- **Le masque de porcelaine blanche, fendue,** du noir derrière la fissure ; deux fentes pour les yeux, un sourire fin, beaucoup trop large.
- **Les mains longues, grises et osseuses,** aux doigts trop longs. Écartés : les gants blancs, ceux du Juge.
- **Ce qu'il ne doit pas être :** un clown, un moine, une faucheuse à crâne.

## Le prompt en cours

- **Recette :** Z-Image Turbo et elusarca à 0.8, génération libre, toile en hauteur : `python comfy_gen.py .work/marchand_t1 "<prompt>" --libre --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --size 1024x1536 --graines 6`.
- **Prompt :** dark fantasy pixel art of a sinister soul merchant of hell, a very tall, narrow, faceless notary standing upright, seen exactly from the front at the viewer's eye level, leaning slightly toward the viewer, a tall sharply pointed hood, his face is a smooth white porcelain mask with two thin slit eyes and a thin, far too wide, knowing smile, one dark crack running down the mask with blackness behind it, four long thin arms in wide sleeves, the two upper hands are empty and rub together greedily in front of his chest, the two lower arms reach forward to the viewer, one lower hand holds out a parchment contract and the other lower hand holds out a black quill pen, long bony grey hands with fingers that are too long, a plain heavy floor-length robe of deep wine-purple velvet with a thin gold trim along the hood, the sleeves and the hem, the robe falls straight like a column and pools on the ground, hiding the feet, no ornaments, crisp chunky pixels, strong dark outline, hard cel shading, light from the upper left, full body, centered, plain flat grey background
- **Exclusions :** aucune : Z-Image les ignore. Hors du prompt : « clown », « monk », « reaper », « skull ».
- **Taille à la grille :** 464 pixels de haut, la largeur suit.

## Le journal des tours

| Tour | Graines | Ce qui change | Retenue | Ce qu'on y voit |
|:---|:---|:---|:---|:---|
| 1 (23/12) | six graines neuves, 1024 × 1536 : 121608, 284800, 390098, 639975, 785306, 9115 | Le premier tour, le prompt du brief | **390098, retenue par le propriétaire** | **La colonne pourpre et or, le masque et le contrat sortent sur les six ; le contrat est tenu contre lui, jamais tendu.** Quatre mains sur 121608 et 390098, trois sur 639975 et 785306, deux sur 284800 et 9115. Les bras d'une même manche sortent ensemble. La capuche pointue ne sort que sur 639975 et 9115. 121608 : les doigts qui s'entremêlent, le sourire le plus large, l'œil éclaté, aucun pied. 390098 : les doigts joints en pointe, le plus large, deux chaussures |
| 2 (23/12) | 390098 retouchée, repeinte à 0.45 : 885026, 942440 | La capuche dressée en pointe et les chaussures couvertes, par le code | 885026, les deux zones seules ; validée par le propriétaire | La capuche se fond bien dans la robe sur 885026 |
| 3 (23/12) | **l'image du propriétaire,** faite avec le même prompt dans un autre modèle ; ses repeintes à 0.45 : 206633, 850865 | Une base neuve | aucune : écartée par le propriétaire, on garde 390098 | **Tout le brief y est :** la capuche pointue, le contrat tendu, quatre bras dans quatre manches, aucun pied. Une seconde rangée de doigts derrière la plume. Les repeintes brouillent le sourire ; 850865 ajoute du sang |
| 4 (23/12) | la figure validée redessinée : 450966, 629109, 83915 à 0.55 ; 445043, 465795, 64331 à 0.7 | À la demande du propriétaire, des variantes de la figure livrée ; le prompt ne change pas | aucune : le propriétaire garde la version livrée, celle du tour 2 | Quatre mains, le masque et le contrat sur les six. À 0.55, la pose et la capuche tiennent. À 0.7, les mains du haut changent de geste et la capuche s'arrondit |

## Après la génération

- **La figure :** `marchand_ames_figure_brute.png` est la graine 390098. `python creature_marchand_figure.py retouche` dresse la capuche en pointe et couvre les chaussures ; `fondre` reprend de `marchand_ames_retouche_brute.png` (la graine 885026) ces deux zones seules.
- **Le masque :** `python comfy_masque.py` sur `marchand_ames_figure.png`.
- **La grille fine :** `python creature_grille.py ../sprites/marchand_ames/boss/marchand_ames_figure.png ../sprites/marchand_ames/boss/marchand_ames_masque.png ../sprites/marchand_ames/boss/marchand_ames.aseprite --hauteur 464 --ombre-pied`. Un canevas de 274 × 480, 24 couleurs, les calques `Ombre` et `Créature`.
- **La tête, pour la carte du monde :** `python export_jeu.py ../sprites/marchand_ames/boss/marchand_ames.aseprite ../sprites/marchand_ames/boss/marchand_ames_tete.png --calques Créature --taille 274x480 --tete 86,24,188,126`. C'est `head.png` dans le jeu.
- **Le contrôle :** sous le [soleil noir](../../../decors/hell/arene/hell_arene_soleil_noir_brief.md), entre le Chien des enfers et l'Ange déchu, le 23/12.
