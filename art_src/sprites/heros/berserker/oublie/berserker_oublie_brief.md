# Brief — Le Berserker oublié (héros, berserker, boss final du Vide)

**État :** **livré le 30/12/2026, deux sprites : à genoux et cambré,** à 240 et à 330 pixels, validés par le propriétaire dans le Vide, sans retouche. Leurs images viennent de Nano Banana, à la place de celles de Z-Image. **Il est soulevé par les fils, comme le Paladin et la Mage** (le propriétaire, le 30/12/2026). Les écarts entre les deux images sont gardés tels quels (le propriétaire, le 30/12/2026). Pas de sprite de hache tombée : il n'en veut pas.

**L'historique :** brief ouvert et validé le 29/12/2026. Z-Image, sept tours en deux jours : un seul sprite fini, à genoux (337606), jamais validé, aujourd'hui aux archives ; le modèle ratait trop les haches et les petits détails, et le propriétaire l'a arrêté le 30/12. Entre-temps il avait remplacé le cambré par un sprite debout, appuyé sur sa hache : abandonné le même jour.

## 1. Identité

Déjà décidé, au [cadrage](../../../../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md) :

- **Qui il est** (M112, M126, M167) : le Berserker qui a gagné une run, laissé dans le Vide, tenu par les fils du Recommencement. Il est le boss final des runs suivantes.
- **Deux sprites** (M130, M170) : à genoux, pendant qu'il parle ; puis cambré en l'air, les yeux blancs, arraché du sol par les fils. Il prend ensuite la forme divine du Premier Héros, déjà faite.
- **Le lieu** : le Vide seul, sur [son décor](../../../../decors/void/arene/void_arene_statues_brief.md), très clair.
- **Les fils ne sont pas dans le sprite** : le jeu les trace.
- **Sa tête sur la carte** (M168) vient de son portrait, pas de ce sprite.

Validé par le propriétaire le 29/12/2026 :

- **Dossier et noms :** `art_src/sprites/heros/berserker/oublie/` ; fichiers `berserker_oublie_genou*`, puis `berserker_oublie_cambre*`.
- **La richesse :** celle du tier 5, comme le Paladin oublié, la Mage oubliée et le Premier Héros.
- **Sa lignée :** le même homme que le [Berserker](../berserker_brief.md), vu de face (`portrait.png` ; `combat.png` est de dos). Gardés : le casque à cornes ouvert, la barbe rousse tressée, le torse nu balafré, le mantelet de fourrure grise, les brassards lacés, le pantalon rouge sombre et les bottes à fourrure. Le sort des deux haches se fixe au bloc 3, l'usure aux blocs 3 et 4.

## 2. Corps et pose

Mesures : le Berserker debout fait 330 pixels, du haut du fer de sa grande hache aux pieds, et autant à quelques pixels près de la pointe des cornes (`portrait.png`, `berserker.aseprite`).

Validé par le propriétaire le 29/12/2026 :

- **Humanoïde :** oui, de face pour les deux sprites. À genoux, en génération libre d'abord, sans guide ; cambré, sur une esquisse du code et en génération libre.
- **Morphologie :** la carrure du Berserker, massive et musculeuse, un peu creusée : les côtes et les tendons se devinent.

### À genoux

- **Pose :** les deux genoux au sol, comme le brief le voulait d'abord (l'image retenue le 30/12/2026 ; la 337606, avant elle, n'en avait qu'un) ; le buste lourd penché en avant ; le poing droit appuyé au sol (à gauche de l'image), la main gauche serrée sur le manche de la grande hache, le fer au sol (à droite de l'image), comme s'il essayait encore de se relever ; la tête basse, les yeux dans l'ombre du casque, la barbe sur la poitrine.
- **Taille :** `H5`, 240 pixels cornes comprises, celle du Paladin oublié ; à vérifier sur la largeur du casque, qui doit être celle du Berserker debout.

### Debout, à la place du cambré (abandonné le 30/12/2026)

- **Demande du propriétaire, le 30/12/2026, qui amendait M130 et M170 pour lui seul, puis abandonnée par lui le même jour :** il refuse de se faire lever. Les fils de l'entité se branchent sur lui pendant qu'il est à genoux ; il passe de genoux à debout, puis prend la forme divine. Le sprite cambré était alors abandonné, son esquisse et ses six images libres avec lui.
- **Pose** (validée par le propriétaire le 30/12/2026) : de face, les deux pieds à plat, les jambes écartées et fléchies, le buste un peu penché en avant, comme s'il tirait contre les fils ; la tête relevée vers le joueur, les dents serrées, les yeux blancs.
- **La grande hache :** il s'appuie dessus pour se relever, la main de droite sur le manche, le fer au sol, comme à genoux ; l'autre poing serré, le bras ouvert. **Aucune hache tombée à dessiner.**
- **Tenue :** celle du sprite à genoux, bandoulière, corne cassée et bottes comprises.
- **Taille :** à l'échelle de ses 330 pixels debout, un peu moins haut puisqu'il est courbé ; à régler sur la largeur du casque, 40 pixels.
- **Les fils** ne sont pas dans le sprite : le jeu les trace.

### Cambré

- **Pose :** celle du Paladin et de la Mage oubliés : suspendu, la poitrine en avant, la tête renversée, les bras écartés et tirés en arrière, les mains vides et ouvertes, les jambes pendantes, les pointes vers le bas.
- **Le casque :** il le garde ; ouvert, il laisse voir les yeux blancs. La barbe et les tresses volent.
- **Sans cape,** ce sont la fourrure du mantelet, le pan de cuir et les lanières qui flottent.
- **Taille :** 330 pixels, celle du Berserker debout.
- **L'esquisse,** jamais repeinte, par [`creature_berserker_oublie_cambre.py`](../../../../archives/sprites/heros/berserker/oublie/2026-12-30_genou_zimage/creature_berserker_oublie_cambre.py), aux archives : la fourrure, les brassards, la ceinture et le pan de cuir du sprite à genoux, le pantalon de la figure debout ; la tête, le torse, les bras, les mains et les bottes dessinés.

## 3. Équipement

**Une seule hache, la grande** (le propriétaire, le 29/12/2026 ; il avait d'abord voulu les deux au sol) : il la tient à genoux ; soulevé, ses mains sont vides (l'image retenue le 30/12/2026), et **sa hache tombée n'a pas de sprite** (le propriétaire, le même jour). Rien ne pend à sa ceinture.

Validé par le propriétaire le 29/12/2026 :

- **Grande hache :** la même, barbue, à long manche, entière ; le fer ébréché et terni, le manche fendu. À genoux, dans la main gauche, le fer au sol.
- **Casque :** le même, ouvert, à deux cornes ; cabossé, une corne cassée à mi-hauteur (à droite de l'image), sur les deux sprites.
- **Mantelet et brassards :** les mêmes ; la fourrure pelée par endroits, un lacet défait.
- **Ceinture :** la grosse boucle, une sacoche et les perles gardées ; ni gourde, ni couteau.
- **Rien d'autre :** ni bouclier, ni cape, ni armure, ni pièce des cinq lieux.

## 4. Tenue, couleurs, style

Validé par le propriétaire le 29/12/2026 :

- **La peau :** le hâle passé, pâle et grisâtre ; les cicatrices du Berserker, refermées.
- **La barbe et les cheveux :** le roux terni, tirant sur la rouille ; plus longs, les tresses à moitié défaites. **La seule couleur du sprite.**
- **Le mantelet :** gris cendre, sali.
- **Le pantalon :** la laine rouge sang, délavée en brun sombre à peine rouge, trouée aux genoux.
- **Le cuir :** brun froid, craquelé ; le pan de devant déchiré en bas.
- **Le fer :** gris sombre et terni ; sans or, sans rouille.
- **Les yeux :** dans l'ombre du casque à genoux ; blancs, sans pupille, debout.
- **À ne pas être :** un nain, un mort-vivant, un barbare de cartoon ; ni sang, ni aura, ni lumière.

## Les prompts de Z-Image, pour mémoire

Les deux images retenues viennent de Nano Banana ; leurs prompts ne sont pas notés ici.

Validé par le propriétaire le 29/12/2026, avec le brief. **À genoux**, en génération libre, depuis `art_src/tools/`, en 1152 × 1408 comme le Paladin oublié :

`python comfy_gen.py .work/berserker_oublie_genou "<prompt>" --libre --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --size 1152x1408 --graines 6 --exclure "<exclusions>"`

> dark fantasy pixel art of a weary abandoned berserker warrior, a tall massive muscular man with broad shoulders and thick arms, worn down and hollow-cheeked, clean readable silhouette, highly detailed, intricate details, rich shading, seen straight from the front, facing the viewer, kneeling on the ground on both knees, sitting back on his heels, his heavy torso slumped forward, at the left side of the image his clenched fist pressed against the ground holding up his weight, at the right side of the image his other hand gripping the long wooden handle of a large bearded axe whose chipped dull iron head rests on the ground, a smaller plain hand axe lying flat on the ground beside his fist, his head bowed low, a dented open iron helmet with two curved horns, one horn snapped off halfway in a jagged stump, his tired human face visible under the helmet, his eyes hidden in shadow, a long faded rust red beard with half undone braids falling on his chest, long loose faded rust red hair, bare-chested, pale greyish skin with old healed scars, a ragged ash grey fur mantle over his shoulders, laced cracked dark leather bracers trimmed with fur, a wide leather belt with a large round tarnished iron buckle, a small leather pouch and hanging bead pendants, a dark brown leather apron panel torn at the hem, washed out dark reddish brown wool trousers torn at the knees, worn leather boots trimmed with grey fur, scarred skin texture, coarse fur texture, cracked leather texture, full body, isolated on a solid flat uniform medium grey background, no texture, pale skin with deep cold brown shadows, 16-bit, crisp pixels

**Les exclusions,** pour mémoire (elles ne jouent pas sous Z-Image) :

> halloween, cute, chibi, cartoon, anime, mobile game, glossy, flat shading, simple shapes, scenery, landscape, ground details, textured background, vignette, gradient background, dwarf, short stocky body, gold, rust, blood, aura, halo, glowing eyes, skeleton, zombie, shield, cape, shirt, armor, extra arms, extra blades

- **Un fond gris moyen,** celui du Berserker debout : la peau pâle serait trop proche de l'ocre.
- **Ni « barbarian », ni « dwarf », ni « stocky » dans le prompt,** comme pour le Berserker debout.
- **Points les plus incertains :** le poing au sol, la petite hache posée, la corne cassée ; les deux derniers se corrigent par le code.

### Debout

Validé par le propriétaire le 30/12/2026. En génération libre, six graines neuves, depuis `art_src/tools/`, en 1344 × 1536 :

`python comfy_gen.py .work/berserker_oublie_debout "<prompt>" --creature --libre --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --size 1344x1536 --graines 6`

> dark fantasy pixel art of a weary abandoned berserker warrior forcing himself back onto his feet by sheer will, a tall massive muscular man with broad shoulders and thick arms, worn down, his ribs showing, clean readable silhouette, highly detailed, intricate details, rich shading, seen straight from the front, facing the viewer, standing on the ground on both feet, his legs spread wide apart with bent knees, both boots planted flat on the ground, his heavy torso leaning slightly forward, every muscle straining as if pulling against a great weight, at the right side of the image his hand gripping the top of the long wooden handle of a large bearded axe standing upright like a staff, its chipped dull iron head resting on the ground beside his boot, leaning his weight on it, at the left side of the image his other arm held away from his body with a tightly clenched empty fist, his head raised, defiant, staring at the viewer, blank white eyes without pupils, clenched bared teeth, a dented open iron helmet with two curved horns, one horn snapped off halfway in a jagged stump, his human face visible under the helmet, a long faded rust red beard with half undone braids, long loose faded rust red hair, bare-chested, pale greyish skin with old healed scars, a dark leather strap with an iron buckle across his chest, a ragged ash grey fur mantle over his shoulders, dark leather bracers trimmed with grey fur, a wide dark leather belt with a large round tarnished iron buckle, a brown leather apron panel torn at the hem, washed out dark reddish brown wool trousers torn at the knees, heavy closed worn leather boots trimmed with grey fur, scarred skin texture, coarse fur texture, cracked leather texture, full body, isolated on a solid flat uniform medium grey background, no texture, pale skin with deep cold brown shadows, 16-bit, crisp pixels

**Tour 2** (demande du propriétaire, le 30/12/2026 : « réessaye avec les corrections ») : courbé, à mi-chemin entre genoux et debout ; la hache en béquille, le manche à hauteur de hanche, pour n'avoir qu'un fer ; l'autre main sur le genou. Mêmes réglages :

> dark fantasy pixel art of a weary abandoned berserker warrior refusing to be lifted, forcing himself up by sheer will, a tall massive muscular man with broad shoulders and thick arms, worn down, his ribs showing, clean readable silhouette, highly detailed, intricate details, rich shading, seen straight from the front, facing the viewer, caught halfway between kneeling and standing, struggling up from a deep crouch, his knees deeply bent, his back hunched and bowed, his heavy torso bent far forward over his thighs, his shoulders hanging low, crushed under an enormous invisible weight and pushing back against it, both boots planted flat on the ground, at the right side of the image his straight arm pushing down with all his weight on the end of a short thick wooden axe handle used as a crutch, the handle only as tall as his hip, the bare wooden end of the handle under his palm, a single large bearded axe head of chipped dull iron at the bottom, lying on the ground beside his boot, at the left side of the image his other hand pressing down on his bent knee to push himself up, his head thrust forward and low between his shoulders, his chin raised, glaring up at the viewer in furious refusal, blank white eyes without pupils, roaring through clenched bared teeth, swollen veins and tendons on his neck and arms, a dented open iron helmet with two curved horns, one horn snapped off halfway in a jagged stump, his human face visible under the helmet, a long faded rust red beard with half undone braids, long loose faded rust red hair, bare-chested, ashen pale greyish skin with old healed scars, a dark leather strap with an iron buckle across his chest, a ragged ash grey fur mantle over his shoulders, dark leather bracers trimmed with grey fur, a wide dark leather belt with a large round tarnished iron buckle, a brown leather apron panel torn at the hem, washed out dark reddish brown wool trousers torn at the knees, heavy closed worn leather boots trimmed with grey fur, scarred skin texture, coarse fur texture, cracked leather texture, full body, isolated on a solid flat uniform medium grey background, no texture, pale skin with deep cold brown shadows, 16-bit, crisp pixels

### Le dernier essai, prompts courts

Demande du propriétaire, le 30/12/2026 : trop de détails gênent le modèle. Mêmes réglages, six graines neuves chacun ; en 1152 × 1408 à genoux, en 1600 × 1536 levé.

> dark fantasy pixel art, a massive weary viking warrior kneeling on one knee, seen from the front, head bowed, one fist on the ground, the other hand leaning on a large axe, its single iron head resting on the ground, bare-chested, pale skin, long rust red beard, open iron helmet with two horns, grey fur on his shoulders, leather bracers, wide leather belt, dark brown trousers, leather boots, full body, plain medium grey background, crisp pixels

> dark fantasy pixel art, a massive viking warrior floating in the air, seen from the front, body upright, both arms stretched out wide to the sides, empty open hands, legs hanging down, blank white eyes, bare-chested, pale skin, long rust red beard, open iron helmet with two horns, grey fur on his shoulders, leather bracers, wide leather belt, dark brown trousers, leather boots, full body, plain medium grey background, crisp pixels

### Cambré

Validé par le propriétaire le 29/12/2026, **en génération libre seulement, six images** ; l'esquisse n'a servi à aucune génération. Depuis `art_src/tools/` :

`python comfy_gen.py .work/berserker_oublie_cambre "<prompt>" --creature --libre --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --size 1600x1680 --graines 6`

> dark fantasy pixel art of a weary abandoned berserker warrior struck by a terrible power, a tall massive muscular man with broad shoulders and thick arms, worn down, his ribs showing, clean readable silhouette, highly detailed, intricate details, rich shading, seen straight from the front, facing the viewer, floating in the air, his back arched, his bare chest thrust forward, his head thrown far back with his bearded chin pointing up and his throat exposed, his face seen from below, blank white eyes without pupils, his mouth open, a dented open iron helmet with two curved horns, one horn snapped off halfway in a jagged stump, a long faded rust red beard with half undone braids, long loose faded rust red hair streaming out on both sides of his head, both arms pulled back and spread wide to the sides like a crucified figure, empty open bare hands with spread fingers, bare-chested, pale greyish skin with old healed scars, a dark leather strap with an iron buckle across his chest, a ragged ash grey fur mantle on his shoulders, dark leather bracers trimmed with grey fur, a wide dark leather belt with a large round tarnished iron buckle, a brown leather apron panel torn at the hem hanging between his legs, dark brown wool trousers tucked into brown leather boots trimmed with grey fur, both long legs hanging down, both feet dangling with the toes pointing down, scarred skin texture, coarse fur texture, cracked leather texture, full body, isolated on a solid flat uniform medium grey background, no texture, pale skin with deep cold brown shadows, 16-bit, crisp pixels

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| À genoux, 1 (29/12) | six graines neuves : 966832, 511954, 337606, 711164, 879469, 940770 | l'étalonnage, le prompt du brief, en 1152 × 1408 | **337606**, le choix du propriétaire ; la petite hache, à refaire | Six sur six de face, un colosse, deux bras, la barbe rousse, le mantelet gris, la main de droite sur la grande hache debout, la petite hache au sol à gauche. **Partout :** les deux cornes entières ; le buste droit ; une bandoulière non demandée, sauf sur 879469 ; des points blancs sur le fer. **Le poing** ne touche le sol que sur 337606 et 940770. 711164 : la plus pâle, les deux haches justes, la sacoche et les perles, le plus abattu ; le poing pend un peu au-dessus du sol, un galon doré au pan. 337606 : un seul genou à terre, le poing sur la petite hache. 940770 : le poing au sol, mais énorme, une cape, la petite hache en couteau. 879469 : la tête la plus basse, la plus belle petite hache, mais un fer à chaque bout de la grande. 966832 : un fer à chaque bout aussi, la petite hache sans fer, un couteau. 511954 : le poing à la hanche, un couteau, des galons dorés, le fer de la petite hache détaché |
| Cambré, 1, libre (29/12) | six graines neuves : 354889, 863635, 814266, 307802, 915820, 386281 | sans esquisse, le prompt du brief, en 1600 × 1680 | aucune : le cambré abandonné par le propriétaire le 30/12/2026 | Six sur six suspendu de face, les bras écartés, les mains vides, deux bras et deux jambes, les yeux blancs. **Partout :** les pieds nus, la barbe et les cheveux trop vifs, les deux cornes entières ou presque. Une arme à la ceinture sur 814266 et 386281 ; une cape d'un côté sur 307802 et 915820 |
| Debout, 1, libre (30/12) | six graines neuves : 102582, 240034, 961078, 511770, 475997, 31234 | le prompt « Debout », en 1344 × 1536 | aucune : « aucune ne va » (le propriétaire, le 30/12/2026) | Six sur six debout de face, les jambes écartées, le poing serré à gauche, la hache tenue droite à droite, les bottes fermées. **Partout :** un fer à chaque bout de la hache, les deux cornes entières, une ombre peinte, des points blancs ; il pose plus qu'il ne lutte. Un couteau ou des outils à la ceinture, sauf sur 31234. 102582 : les yeux dans l'ombre, la peau la plus juste. 240034 : des pupilles. 961078 : un manche dans le dos. 511770 : les dents serrées, les yeux blancs, le casque et les tresses les plus proches. 475997 : un masque de fer, des genouillères, la peau grise. 31234 : les genoux les plus fléchis, le casque sans couvre-joues, la barbe orange |
| Debout, 2, libre (30/12) | six graines neuves : 502316, 509240, 606058, 694794, 685635, 252699 | le prompt du tour 2 : la pose, la hache en béquille | aucune : le Berserker arrêté par le propriétaire le 30/12/2026 | Six sur six courbé, une main sur le genou, l'autre pesant sur la hache, un seul fer, au sol. **Partout :** deux cornes entières, une ombre peinte, le manche plus court qu'à genoux. La fourrure sur une seule épaule sur 509240, 606058 et 694794. 502316 : le plus droit. 606058 : la peau et la barbe les plus proches du sprite à genoux. 685635 : la fourrure des deux côtés, les tresses, une bandoulière en croix. 252699 : des pupilles, un couteau |
| Dernier essai, à genoux (30/12) | six graines neuves : 454750, 413440, 141377, 842048, 128385, 170747 | prompt court, en 1152 × 1408 | aucune : « aucune, on arrête » (le propriétaire, le 30/12/2026) | Six sur six un genou à terre, un seul fer au bon bout, beaucoup plus propres. **Partout :** aucun poing au sol, il est sur le genou ; la peau chaude, la barbe orange. **413440 :** de face, la hache droite sous le poing, à gauche. 454750 et 842048 : tournés de trois quarts. 141377 : le visage caché par le casque. 128385 : trois manches. Une cape sur 454750, 141377, 128385 et 170747 |
| Dernier essai, levé (30/12) | six graines neuves : 157072, 991801, 874535, 354059, 925403, 499770 | prompt court, en 1600 × 1536 | aucune : « aucune, on arrête » (le propriétaire, le 30/12/2026) | Six sur six suspendu droit, de face, les bras étendus, les mains vides et entières, les yeux blancs, des bottes fermées. **Partout :** la tête plus petite et le corps plus mince qu'à genoux, la peau chaude. Une arme ou un outil à la ceinture, sauf sur 874535, dont les yeux sont ronds |
| Nano Banana (30/12) | trois à genoux, deux cambrés, faits hors de la chaîne | un autre modèle, dans Antigravity | **genou v3** et **cambré v2** | Rangées par le propriétaire. Un seul fer à la hache, les mains entières, la corne cassée sur les deux |

## Après la génération

Fichiers `berserker_oublie_genou*` et `berserker_oublie_cambre*`, tous deux tirés de Nano Banana, en 864 × 1152 :

- **L'image d'origine :** `_figure_brute.jpg` ; `_figure.png` en est la copie sans retouche.
- **Le masque :** par le code, l'aplat du fond effacé depuis les bords et dans les creux ; pas de BiRefNet.
- **La grille :** à genoux, 204 × 240, 34 couleurs, avec son ombre ; cambré, 296 × 330, 32 couleurs, sans ombre.
- **L'anatomie (étape 4) :** juste sur les deux. Une tête, deux bras, deux mains, deux jambes, une seule hache.
- **À genoux, l'écart au brief :** un ornement cuivré sur le casque.
- **Cambré, les écarts avec le sprite à genoux,** gardés tels quels par le propriétaire le 30/12/2026 : la tête plus petite et le corps plus mince ; le casque en masque à lunettes ; la corne cassée en dents de couronne ; une bandoulière ; le pantalon brun, et non rouge sombre ; les brassards cloutés.
- **Le contrôle dans le Vide (étape 7) :** les deux sprites validés par le propriétaire le 30/12/2026. À genoux, une petite tache gris clair reste entre le bras et la ceinture, à gauche de l'image ; soulevé, montré à 50 pixels du sol, une hauteur à régler en jeu.

### L'ancien sprite à genoux, de Z-Image

Aux [archives](../../../../archives/sprites/heros/berserker/oublie/2026-12-30_genou_zimage/) depuis le 30/12/2026, avec ses deux scripts.

- **L'anatomie (étape 4) :** juste. Une tête, deux bras, deux mains, un genou à terre et un pied à plat.
- **Les corrections,** par [`creature_berserker_oublie_genou.py`](../../../../archives/sprites/heros/berserker/oublie/2026-12-30_genou_zimage/creature_berserker_oublie_genou.py), depuis `berserker_oublie_genou_figure_brute.png` et les masques SAM3 de `berserker_oublie_genou_teinte.png` (`beard` et `hair`, `skin`, `trousers`) : la fausse petite hache retirée, la paume et le pouce finis ; la corne de droite cassée ; les éclats de métal, les points blancs et un cheveu raide retirés ; le roux en rouille passée, la peau pâlie, le pantalon en brun ; le fond sombre entre les bras et le corps vidé.
- **La petite hache :** refaite à part d'après la 879469, puis abandonnée par le propriétaire le 29/12/2026 ; l'essai est aux [archives](../../../../archives/sprites/heros/berserker/oublie/2026-12-29_petite_hache/).
- **Le masque (étape 5) :** `comfy_masque.py berserker_oublie_genou_figure.png berserker_oublie_genou_masque.png`.
- **La grille (étape 6) :** `creature_grille.py berserker_oublie_genou_figure.png berserker_oublie_genou_masque.png berserker_oublie_genou.aseprite --taille-h 5 --couleurs 32 --ombre-corps --appui 14` : 210 × 240, 31 couleurs.
