# Brief — La Mage oubliée (héros, mage, boss final du Vide)

**État :** **livré le 29/12/2026, quatre sprites.** Brief ouvert le 29/12/2026 ; les quatre blocs validés par le propriétaire le même jour ; brief complet et prompt à genoux validés aussi ; **à genoux :** la 457090 retenue par le propriétaire le 29/12/2026, une seule main sur le bâton ; corrigée par le code, la figure corrigée validée par lui le même jour ; détourée et mise à 300 pixels ; **le design et la taille validés par le propriétaire dans le Vide, le 29/12/2026.** Livré. **Cambrée :** la 79795 libre retenue par le propriétaire le 29/12/2026 ; la figure corrigée, puis les 330 pixels dans le Vide, validés le 29/12/2026. **Le bâton et le chapeau tombés :** validés le 29/12/2026.

## 1. Identité

Déjà décidé, au [cadrage](../../../../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md) :

- **Qui elle est** (M112, M126, M167) : la Mage qui a gagné une run, laissée dans le Vide, tenue par les fils du Recommencement. Elle est le boss final des runs suivantes.
- **Deux sprites** (M130, M170) : à genoux, pendant qu'elle parle ; puis cambrée en l'air, les yeux blancs, arrachée du sol par les fils. Elle prend ensuite la forme divine du Premier Héros, déjà faite.
- **Le lieu** : le Vide seul, sur [son décor](../../../../decors/void/arene/void_arene_statues_brief.md), très clair.
- **Les fils ne sont pas dans le sprite** : le jeu les trace.
- **Sa tête sur la carte** (M168) vient de son portrait, pas de ce sprite.

Validé par le propriétaire le 29/12/2026 :

- **Dossier et noms :** `art_src/sprites/heros/mage/oublie/` ; fichiers `mage_oubliee_genou*`, puis `mage_oubliee_cambre*`.
- **La richesse :** celle du tier 5, comme le Paladin oublié et le Premier Héros.
- **Sa lignée :** la même femme que la [Mage](../mage_brief.md), vue de face. Gardés : le grand chapeau à bande d'argent, la cape à haut col, le corsage lacé, les brassards à runes, le bâton noueux. **Sans son grimoire.** L'usure et le sort de chaque pièce se fixent aux blocs 3 et 4.

## 2. Corps et pose

Mesures : la Mage debout fait 330 pixels, de la pointe du chapeau aux pieds (`combat.png`, `mage.aseprite`) ; son bâton, presque autant ; sans le chapeau, environ 305.

Validé par le propriétaire le 29/12/2026 :

- **Humanoïde :** oui, de face pour les deux sprites. À genoux, en génération libre d'abord, sans guide ; cambrée, sur une esquisse du code.
- **Morphologie :** celle de la Mage, élancée et athlétique, un peu amaigrie.

### À genoux

- **Pose :** les deux genoux au sol, dressée sur ses genoux ; la main droite accrochée au bâton planté à sa droite (à gauche de l'image), la gauche pendante (la 457090, choisie par le propriétaire le 29/12/2026 ; le brief voulait d'abord les deux mains sur le bâton, et le corps affaissé sur ses talons) ; la tête basse, le bas du visage visible sous le chapeau ; la cape étalée au sol.
- **Taille :** `H7`, 300 pixels bâton compris, environ 255 du chapeau au sol ; le chapeau y a la largeur de celui de la Mage debout (le propriétaire, le 29/12/2026, contre 285). Le brief disait 210, pour un corps affaissé.

### Cambrée

- **Pose :** celle du Paladin oublié : suspendue, la poitrine en avant, la tête renversée, les bras écartés et tirés en arrière, les mains vides et ouvertes, les jambes pendantes, les pointes vers le bas ; la cape flotte.
- **Le chapeau :** il tombe quand les fils l'arrachent du sol ; la tête nue, les cheveux qui volent, les yeux blancs visibles.
- **Taille :** environ 330 pixels, de la tête nue aux pointes de pied, à l'échelle de la Mage debout.
- **L'esquisse,** par [`creature_mage_oubliee_cambre.py`](../../../../tools/creature_mage_oubliee_cambre.py) : les jambes, le corsage, les ceintures, le pan de jupe et les brassards de la figure debout, aux couleurs du sprite à genoux ; la tête, les cheveux, les mains, la tunique, les bottes et la cape dessinés.

## 3. Équipement

Validé par le propriétaire le 29/12/2026 :

- **Bâton :** le même, noueux, entier, le bois fendu et terni ; le cristal fêlé, **éteint**, sans flamme.
- **Chapeau :** le même, large bord et bande d'argent, le bord déchiré et affaissé. À genoux seulement.
- **Brassards :** les mêmes, les runes éteintes.
- **Ceintures :** gardées, le cuir usé ; une sangle vide pend à la hanche gauche, là où était le grimoire.
- **Au sol, quand elle est cambrée :** deux petits sprites à part, le bâton tombé et le chapeau tombé, posés par le jeu.
- **Rien d'autre :** ni grimoire, ni armure d'épaule, ni seconde arme, ni pièce des cinq lieux.

## 4. Tenue, couleurs, style

Validé par le propriétaire le 29/12/2026 :

- **La cape :** la même, à haut col et boucle d'argent, d'un violet passé qui tire vers le gris, le bord en lambeaux.
- **Le corsage :** le même cuir brun lacé, éraflé ; **le col fermé jusqu'au cou**, sans décolleté.
- **Le bas :** le pan de jupe violet sombre déchiré, le pantalon et les bottes de cuir noir, usés.
- **Le visage :** pâle, les joues creusées, les lèvres d'un violet éteint ; les yeux dans l'ombre du chapeau à genoux, blancs et sans pupille cambrée.
- **Les cheveux :** les mêmes, brun sombre à reflets violets, plus longs et défaits.
- **La seule couleur :** le violet passé de la cape ; l'argent terni, sans or.
- **À ne pas être :** une sorcière d'Halloween, une morte-vivante, un fantôme, ni sexualisée ; ni sang, ni aura, ni lumière.

## Le prompt en cours

Validé par le propriétaire le 29/12/2026, avec le brief. **À genoux**, en génération libre, depuis `art_src/tools/`, en 1024 × 1536, pour la hauteur du bâton :

`python comfy_gen.py .work/mage_oubliee_genou "<prompt>" --libre --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --size 1024x1536 --graines 6 --exclure "<exclusions>"`

> dark fantasy pixel art of a weary abandoned female battle mage, an athletic slender woman worn thin, clean readable silhouette, highly detailed, intricate ornate details, rich shading, seen straight from the front, facing the viewer, kneeling on the ground on both knees, sitting back on her heels, her shoulders sagging, her body leaning against a tall gnarled dark wooden staff planted upright on the ground at the left side of the image, both her hands clinging to the staff at the height of her face, the staff taller than she is, its old wood split and dull, topped with a cracked dull grey crystal, dark and lifeless, her head bowed under a large wide-brimmed dark hat with a torn sagging brim and an engraved tarnished silver band, her pale tired face with hollow cheeks and faded violet lips visible under the brim, her eyes hidden in the shadow of the hat, long loose dark brown hair falling over her shoulders, a long faded greyish purple cape with a high collar and a tarnished silver clasp, its ragged edges spread on the ground around her, a high-necked closed leather bodice laced up to her throat, scuffed dark brown leather, several worn leather belts with tarnished silver buckles, an empty leather strap hanging from her hip, dark leather bracers engraved with dull grey runes, a torn dark purple skirt panel over black leather trousers and tall worn black leather boots, worn leather texture, frayed cloth, heavy cloth folds, full body, isolated on a solid flat uniform pale ochre background, no texture, pale skin with soft brown shadows, 16-bit, crisp pixels

**Les exclusions,** pour mémoire (elles ne jouent pas sous Z-Image) :

> halloween, cute, chibi, cartoon, anime, mobile game, glossy, flat shading, simple shapes, scenery, landscape, ground details, textured background, vignette, gradient background, cleavage, revealing outfit, bare midriff, bare legs, gold, blood, aura, halo, flame, glowing crystal, glowing eyes, skeleton, ghost, book, shoulder armor, multiple weapons

- **Ni flamme, ni lueur, ni livre dans le prompt :** le mot suffirait à les faire venir.
- **Ni « witch », ni « sorceress »,** qui tirent vers Halloween ou dénudent.
- **Points les plus incertains :** les deux mains sur le bâton, et le visage visible sous le bord.

### Cambrée

Validé par le propriétaire le 29/12/2026. **Sur l'esquisse,** repeinte, depuis `art_src/tools/`, en 1472 × 1680 ; trois graines neuves, les mêmes à 0.65 et à 0.8. Sans `--libre`, qui ferait ignorer l'esquisse :

`python comfy_gen.py .work/mage_oubliee_cambre "<prompt>" --creature --guide base --pose 0 --edges 0 --depth 0 --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --size 1472x1680 --seed <graines> --denoise 0.65`, puis `--denoise 0.8`

> dark fantasy pixel art of a weary abandoned female battle mage struck by a terrible power, an athletic slender woman worn thin, clean readable silhouette, highly detailed, intricate ornate details, rich shading, seen straight from the front, facing the viewer, floating in the air, her back arched, her chest thrust forward, her head thrown far back with her chin pointing up and the underside of her jaw visible, her pale face seen from below, blank white eyes without pupils, faded violet lips parted, bareheaded, long dark brown hair streaming out loose in the wind on both sides of her head, both arms pulled back and spread wide to the sides, empty open bare hands with spread fingers, a high-necked black cloth tunic covering her throat and chest under a laced dark brown leather bodice, scuffed leather, two crossed worn leather belts with tarnished silver buckles, dark leather bracers engraved with dull grey runes, a round tarnished silver clasp at her collar, a long faded greyish purple cape with ragged torn edges blown open wide behind her, a torn dark purple skirt panel over black leather trousers, tall worn black leather boots, both feet dangling with the toes pointing down, worn leather texture, frayed cloth, heavy cloth folds, full body, isolated on a solid flat uniform pale ochre background, no texture, pale skin with soft brown shadows, 16-bit, crisp pixels

**Libre,** à la demande du propriétaire : sans l'esquisse, avec `--libre`, la tenue de la Mage debout décrite pièce par pièce, même taille, six graines :

> dark fantasy pixel art of a weary abandoned female battle mage struck by a terrible power, an athletic slender woman worn thin, clean readable silhouette, highly detailed, intricate ornate details, rich shading, seen straight from the front, facing the viewer, floating in the air, her back arched, her chest thrust forward, her head thrown far back with her chin pointing up and the underside of her jaw visible, her pale face seen from below, blank white eyes without pupils, faded violet lips parted, bareheaded, long dark brown hair streaming out loose in the wind on both sides of her head, both arms pulled back and spread wide to the sides like a crucified figure, empty open bare hands with spread fingers, a high-necked black cloth wrap covering her throat and chest, a dark purple cloth bodice over a laced dark brown leather corset with small rivets, two crossed worn leather belts with square tarnished silver buckles, padded black leather sleeves, dark purple leather bracers engraved with dull grey runes, a wide engraved tarnished silver clasp holding the cape, a tall stiff pointed cape collar open around her neck, a long faded greyish purple cape with ragged torn edges blown open wide behind her, a torn dark purple skirt panel hanging between her legs over wrapped black leather trousers, round black leather knee guards, tall worn black leather boots, both feet dangling with the toes pointing down, worn leather texture, frayed cloth, heavy cloth folds, full body, isolated on a solid flat uniform pale ochre background, no texture, pale skin with soft brown shadows, 16-bit, crisp pixels

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| À genoux, 1 (29/12) | six graines neuves : 553016, 151411, 457090, 489929, 640905, 434584 | l'étalonnage, le prompt du brief, en 1024 × 1536 | **457090**, le choix du propriétaire ; le col, à fermer | Six sur six de face, à genoux, le bâton à gauche de l'image et plus haut qu'elle, le cristal gris éteint, la bande d'argent, la cape au sol, sans livre ni flamme. **Partout :** elle se dresse sur ses genoux au lieu de s'asseoir sur ses talons ; une seule main sur le bâton, sauf sur 151411, qui y met deux mains mais en garde une troisième à la hanche ; un décolleté, malgré le col fermé ; le chapeau noir, à calotte basse. Les cuisses nues sur 151411, 640905 et 434584. Des gouttes ou des fils sous le bord du chapeau sur 553016, 457090, 489929 et 434584. 457090 : la plus proche de la Mage, le corsage lacé, le pantalon, la tête la plus basse. 640905 : la peau grise |
| Cambrée, 1, sur l'esquisse (29/12) | 24477, 567575, 649050, chacune à 0.65 et à 0.8 | l'esquisse de `creature_mage_oubliee_cambre.py`, repeinte en 1472 × 1680 | aucune | Six sur six la pose, la tête renversée même à 0.8, les yeux blancs, deux bras, deux jambes, les mains vides, la cape violette. **À 0.65,** la cape et les cheveux restent en aplats ; **à 0.8,** de vrais lambeaux et des cheveux. 567575 à 0.8 : la meilleure des six, le col haut, une petite ouverture à la gorge |
| Cambrée, 1, libre (29/12) | 653025, 452178, 79795, 441749, 333730, 471212 | sans esquisse, la tenue de la Mage debout en mots | **79795** | Six sur six la pose, la tête renversée, les cheveux au vent, une cape qui vole vraiment. **Partout :** la cape grise, le corsage violet, un décolleté, les jambes serrées. Les cuisses nues sur 441749, 452178, 471212 et 79795. Un seul pied visible sur 333730, 441749, 452178 et 79795. 653025 : les deux pieds, le pantalon entier, les genouillères, les yeux blancs, la cape déchirée ; une tache brune à la gorge. 333730 : la tenue couverte, la cape beige, sans lambeaux |

## Après la génération

**À genoux,** fichiers `mage_oubliee_genou*` :

- **L'anatomie (étape 4) :** juste. Une tête, deux bras, deux mains, deux jambes, un bâton.
- **Les corrections,** par [`creature_mage_oubliee_genou.py`](../../../../tools/creature_mage_oubliee_genou.py), depuis `mage_oubliee_genou_figure_brute.png` : le décolleté couvert d'une tunique noire, la suite du col ; les fils sous le chapeau et la boucle d'oreille retirés ; le sarcelle des brassards en gris ; le violet passé rendu à la cape, au chapeau et au pan de jupe, dont `mage_oubliee_genou_teinte.png` garde les masques (SAM3, mots `cape`, `hat`, `skirt`).
- **Absents de la figure :** la sangle vide du grimoire, les lambeaux au bord de la cape et du chapeau.
- **Le masque (étape 5) :** `comfy_masque.py mage_oubliee_genou_figure.png mage_oubliee_genou_masque.png`.
- **La grille (étape 6) :** `creature_grille.py mage_oubliee_genou_figure.png mage_oubliee_genou_masque.png mage_oubliee_genou.aseprite --hauteur 300 --couleurs 32 --ombre-corps --appui 14` : 228 × 300, 32 couleurs. Sans `--appui 14`, l'ombre se centre sur le seul genou et se coupe au bord.
- **Le contrôle (étape 7) :** `creature_arc.py` avec `--decor`, le décor du Vide ; puis entre la Mage debout et le Paladin oublié. **Validé par le propriétaire le 29/12/2026.**

### Cambrée

- **L'anatomie :** deux bras, cinq doigts à chaque main, deux jambes serrées ; le pied arrière est caché derrière l'autre.
- **Les corrections,** par [`creature_mage_oubliee_cambre_figure.py`](../../../../tools/creature_mage_oubliee_cambre_figure.py), depuis `mage_oubliee_cambre_figure_brute.png` et les masques SAM3 de `mage_oubliee_cambre_teinte.png` (la cape, la jupe, les cheveux) : la tunique noire sur le décolleté, le cuir noir sur les cuisses nues, le trait au coin de la bouche retiré ; la cape et la jupe en violet passé, le corsage en brun, les cheveux en brun, les galons du col en argent terni, les brassards et leurs runes en gris.
- **Pour la petite taille :** le visage assombri et les orbites creusées, sans quoi le blanc des yeux se perd dans les joues ; les cheveux de moins de 5 pixels retirés du masque (`mage_oubliee_cambre_masque.png`, tiré de `mage_oubliee_cambre_masque_brut.png`), sans quoi la grille les casse en points.
- **La grille (étape 6) :** `creature_grille.py mage_oubliee_cambre_figure.png mage_oubliee_cambre_masque.png mage_oubliee_cambre.aseprite --hauteur 330 --couleurs 32 --sans-ombre` : la créature 305 × 330, 32 couleurs.
- **Le contrôle (étape 7) :** à 50 pixels du sol dans le Vide, 59 pixels libres sous la barre du haut. **Validé par le propriétaire le 29/12/2026.**

### Le bâton et le chapeau tombés

- **Les figures,** par [`creature_mage_oubliee_objets.py`](../../../../tools/creature_mage_oubliee_objets.py), depuis la figure à genoux, son masque et sa teinte : le bâton découpé, la hampe cachée par la main reprise plus bas, puis couché, le cristal vers la droite ; le chapeau posé sur son bord.
- **La grille :** `creature_grille.py mage_oubliee_<objet>_figure.png mage_oubliee_<objet>_masque.png mage_oubliee_<objet>.aseprite --largeur <276 pour le bâton, 108 pour le chapeau> --palette mage_oubliee_genou.aseprite --ombre-pied`, l'échelle et les couleurs du sprite à genoux ; puis `creature_mage_oubliee_objets.py ombre <objet>`, qui remplace l'ombre par un filet.
- **Le contrôle :** au sol dans le Vide, sous la Mage cambrée. **Validé par le propriétaire le 29/12/2026.**
