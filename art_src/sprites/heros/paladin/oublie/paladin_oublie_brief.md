# Brief — Le Paladin oublié (héros, paladin, boss final du Vide)

**État :** **livré le 29/12/2026, trois sprites : à genoux, cambré, l'épée tombée.** les quatre blocs validés par le propriétaire le 28/12/2026 ; brief complet et prompt validés le même jour. **À genoux :** la 259774 retenue par le propriétaire le 28/12/2026, corrigée par le code, la figure corrigée validée le même jour ; détourée et mise à 240 pixels ; **le design et la taille validés par le propriétaire dans le Vide, le 28/12/2026, sans retouche.** Livré. **Cambré :** le brief ouvert le 28/12/2026 ; l'épée lâchée décidée par le propriétaire, la pose validée par lui le même jour ; l'esquisse validée aussi. Le tour 1 est généré ; le corps de la 168948 à 0.8 et la tête de la 983610 à 0.65, assemblés à sa demande, validés par lui le 28/12/2026, sans le bout de ceinture ni les fils de la cape. Détouré et mis à 275 pixels ; **le sprite refusé par le propriétaire le 29/12/2026 : le cambré est à revoir** : la pose, et surtout la taille, trop petite. Le même jour, il garde la pose de face, contre le trois quarts et le pantin tiré par un bras, et la taille passe à 330 pixels. La nouvelle esquisse validée par lui le même jour ; le tour 2 est généré ; à sa demande, le corps de la 773301 à 0.8 et la tête de la 168948 à 0.65 assemblés par [`creature_paladin_oublie_cambre_figure.py`](../../../../tools/creature_paladin_oublie_cambre_figure.py), la figure validée par lui le 29/12/2026, sans retouche. Détouré et mis à 330 pixels ; **le design et la taille validés par le propriétaire dans le Vide, le 29/12/2026.** Livré. **L'épée tombée :** tirée du sprite à genoux le 29/12/2026, sans génération, validée par le propriétaire le même jour. Le sprite refusé est aux [archives](../../../../archives/sprites/heros/paladin/oublie/2026-12-29_cambre_trop_petit/).

## 1. Identité

Déjà décidé, au [cadrage](../../../../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md) :

- **Qui il est** (M112, M126, M167) : le Paladin qui a gagné une run, laissé dans le Vide, tenu par les fils du Recommencement. Il est le boss final des runs suivantes.
- **Deux sprites** (M130, M170) : à genoux, pendant qu'il parle ; puis cambré en l'air, arraché du sol par les fils. Il prend ensuite la forme divine du Premier Héros, déjà faite.
- **Le lieu** : le Vide seul, sur [son décor](../../../../decors/void/arene/void_arene_statues_brief.md), très clair.
- **Les fils ne sont pas dans le sprite** : le jeu les trace, comme pour le Premier Héros.
- **Sa tête sur la carte** (M168) vient de son portrait, pas de ce sprite.

Validé par le propriétaire le 28/12/2026 :

- **Dossier et noms :** `art_src/sprites/heros/paladin/oublie/`, à côté de `dos/` ; fichiers `paladin_oublie_genou*`, puis `paladin_oublie_cambre*`.
- **La richesse :** celle du tier 5, comme le Premier Héros.
- **Sa lignée :** le même homme que le [Paladin](../paladin_brief.md), vu de face. Gardés : le grand heaume fermé, la cotte blanche à croix rouge, l'acier sans or, la cape blanche et l'épée. **Sans son écu**, retiré par le propriétaire. L'usure se fixe aux blocs 3 et 4.

## 2. Corps et pose

Validé par le propriétaire le 28/12/2026 :

- **Humanoïde :** oui, de face. En génération libre d'abord, sans guide.
- **Pose :** les deux genoux au sol, affaissé sur ses talons ; **les deux mains sur l'épée** plantée devant lui (le propriétaire ; l'agent proposait la main gauche pendante) ; la tête penchée, la fente du heaume tournée vers le joueur ; la cape étalée au sol.
- **Taille :** `H5`, 240 pixels, celle du Premier Héros assis ; debout, il en fait 330.
- **Morphologie :** la carrure du Paladin, solide sans être massive.

### Cambré

**L'épée :** il la lâche, elle tombe au sol (décision du propriétaire du 28/12/2026).

Validé par le propriétaire le 28/12/2026 :

- **Humanoïde :** oui, de face, comme le [Premier Héros cambré](../../../premier_heros/boss/premier_heros_cambre.aseprite), dont il reprend la pose.
- **Pose :** suspendu en l'air, le buste en avant, la tête renversée vers le ciel, le menton du heaume et la fente encore visibles ; les bras écartés de chaque côté, un peu plus bas que les épaules et tirés en arrière, les mains vides et ouvertes ; les jambes pendantes, un peu écartées, les pointes de pied vers le bas ; la cape et la cotte tombent sous lui et flottent.
- **L'épée tombée :** un sprite à part, posé par le jeu : elle reste au sol quand il monte.
- **Taille :** 330 pixels, celle du Paladin debout, à l'échelle du Paladin à genoux (le propriétaire, le 29/12/2026). Les 275 pixels d'abord repris du Premier Héros cambré le rapetissaient : ses jambes étaient trop courtes.
- **L'esquisse,** par [`creature_paladin_oublie_cambre.py`](../../../../tools/creature_paladin_oublie_cambre.py) : les épaulières et les avant-bras du sprite à genoux, le reste dessiné ; le heaume vu par-dessous, la lumière blanche dans la fente. La première, validée le 28/12/2026, a donné le sprite refusé. La seconde, du 29/12/2026 : les jambes et la cotte rallongées, la poitrine en avant et le ventre dans l'ombre, la cape plus longue, les couleurs relevées sur le sprite à genoux ; validée par le propriétaire le même jour.

## 3. Équipement

Validé par le propriétaire le 28/12/2026 :

- **Arme :** la même épée longue, entière, ébréchée et ternie, enfoncée dans le sol : la garde arrive au ventre, sous la croix de la cotte, qui reste visible.
- **Heaume :** le même, fermé, cabossé, la fente noire. Cambré, une lumière blanche en sort : ce sont ses yeux blancs (M170).
- **Armure :** complète, rayée et cabossée, les deux épaulières en place.
- **La trace de l'écu :** une sangle de cuir rompue à l'avant-bras gauche.
- **Rien d'autre :** ni écu, ni fourreau, ni seconde arme, ni pièce des cinq lieux, qui est le signe du Premier Héros.

## 4. Tenue, couleurs, style

Validé par le propriétaire le 28/12/2026 :

- **La cotte :** la même, longue, déchirée en bas, d'un gris cendre au lieu du blanc.
- **La croix :** toujours là, d'un bordeaux passé ; la seule couleur du sprite.
- **La cape :** gris ardoise, plus sombre que la cotte, le bord en lambeaux, étalée au sol.
- **L'acier :** terni, gris sombre et froid, sans rouille (elle est au Premier Héros) et sans or.
- **Les clairs :** rares, sur les arêtes du heaume, des épaulières et de la lame, pour que la silhouette tienne sur le décor blanc.
- **À ne pas être :** un mort-vivant, un fantôme, ni un chevalier maléfique en armure noire (le Chevalier déchu) ; ni sang, ni aura, ni lumière.

## Le prompt en cours

Validé par le propriétaire le 28/12/2026, avec le brief. **À genoux**, en génération libre, depuis `art_src/tools/`, en 1152 × 1408 comme le Premier Héros assis :

`python comfy_gen.py .work/paladin_oublie_genou "<prompt>" --libre --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --size 1152x1408 --graines 6 --exclure "<exclusions>"`

> dark fantasy pixel art of a weary abandoned crusader knight in full tarnished steel plate armor, a sturdy broad-shouldered man, clean readable silhouette, highly detailed, intricate ornate details, rich shading, seen straight from the front, facing the viewer, kneeling on the ground on both knees, sitting back on his heels, his back bent and his shoulders sagging, both gauntleted hands gripping the hilt of a longsword planted upright in front of him, its blade sunk deep into the ground, the crossguard low at the height of his belly, his head bowed, a closed dented great helm with a narrow black visor slit turned toward the viewer, a long ash grey surcoat torn at the hem with a large faded dark crimson cross on the chest, clearly visible above his hands, a leather belt with a steel buckle, a long slate grey cape with ragged edges spread on the ground around him, a broken leather strap hanging from his left forearm, both steel pauldrons scratched and dented, dull chipped steel blade, scratched dented steel texture, frayed cloth, heavy cloth folds, full body, isolated on a solid flat uniform pale ochre background, no texture, cold dark steel greys with sparse pale highlights on the edges of the armor, 16-bit, crisp pixels

**Les exclusions,** pour mémoire (elles ne jouent pas sous Z-Image) :

> halloween, cute, chibi, cartoon, anime, mobile game, glossy, flat shading, simple shapes, scenery, landscape, ground details, textured background, vignette, gradient background, gold, rust, blood, aura, halo, glowing eyes, skeleton, ghost, black armor, shield, scabbard, multiple weapons, extra blades

- **Le bouclier ne se nomme pas dans le prompt :** le mot suffirait à le faire venir.
- **Pas de « grim, menacing » :** il ne menace pas. Pas de « paladin » non plus, qui tire vers l'or.
- **Un fond ocre pâle,** et non gris moyen : la tenue est grise.
- **Point le plus incertain :** la croix visible au-dessus des mains.

### Cambré

Repeinte de l'esquisse, depuis `art_src/tools/`, en 1472 × 1472 ; trois graines neuves, les mêmes à 0.65 et à 0.8 (tour validé par le propriétaire le 28/12/2026). Sans `--libre`, qui ferait ignorer l'esquisse :

`python comfy_gen.py .work/paladin_oublie_cambre "<prompt>" --creature --guide base --pose 0 --edges 0 --depth 0 --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --size 1472x1472 --seed <graines> --denoise 0.65`, puis `--denoise 0.8`

> dark fantasy pixel art of a weary abandoned crusader knight in full tarnished steel plate armor struck by a terrible power, a sturdy broad-shouldered man, clean readable silhouette, highly detailed, intricate ornate details, rich shading, seen straight from the front, facing the viewer, floating in the air, his back arched, his chest thrust forward, his head thrown far back with the chin of his helm pointing up and his armored throat exposed, a closed dented great helm seen from below, blank glowing white light in its narrow visor slit, both arms pulled back and spread wide to the sides, empty open gauntlets with spread fingers, a long ash grey surcoat torn at the hem with a large faded dark crimson cross on the chest, a leather belt with a steel buckle, a long slate grey cape with ragged edges blown open wide behind him, both feet dangling with the toes pointing down, round steel knee guards, steel greaves, pointed steel sabatons, both steel pauldrons scratched and dented, scratched dented steel texture, frayed cloth, heavy cloth folds, full body, isolated on a solid flat uniform pale ochre background, no texture, cold dark steel greys with sparse pale highlights on the edges of the armor, 16-bit, crisp pixels

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| À genoux, 1 (28/12) | six graines neuves : 563967, 551931, 473098, 259774, 646593, 713969 | l'étalonnage, le prompt du brief, en 1152 × 1408 | **259774**, le choix du propriétaire, pour sa cotte de tissu ; le pommeau et la seconde épée à corriger | Six sur six de face, tête basse, deux bras, les deux mains sur l'épée, la croix, la cape au sol, sans écu. **Partout :** la lame se voit jusqu'à la pointe au lieu de s'enfoncer ; elle est lisse ; une ceinture ou un fourreau pend à la hanche ; pas de sangle au bras. **Sauf sur 259774,** la croix est sur un plastron de métal, pas sur la cotte. 551931 : les deux genoux nets, la croix entière, une garde d'acier, sans fourreau ; la fente se lit mal. 646593 : les deux genoux nets, la fente noire, mais une garde dorée et un fourreau. 259774 : la plus belle cotte, mais le pommeau cache la croix et une seconde épée pend à la hanche. 473098 : les jambes se lisent mal, des chausses bleues. 563967 : un seul genou à terre. 713969 : semble debout, les mains en boule, la garde dorée |
| Cambré, 1 (28/12) | 983610, 168948, 773301, chacune à 0.65 et à 0.8 | l'esquisse de `creature_paladin_oublie_cambre.py`, repeinte en 1472 × 1472 | le corps de 168948 à 0.8, la tête de 983610 à 0.65, assemblés ; sprite refusé le 29/12, aux archives | Six sur six la pose, deux bras, deux jambes, les mains vides et ouvertes, la croix entière, ni épée ni écu. **À 0.65,** la tête reste renversée, mais la cape et ses lambeaux restent en aplats ; **à 0.8,** le tissu devient vrai, mais la tête se redresse sur les trois. 983610 : à 0.65, le meilleur heaume renversé, la lumière en haut ; à 0.8, la cotte prend l'aspect du métal, des traits blancs. 168948 : à 0.65, un masque sous le heaume ; à 0.8, la plus belle cotte et la plus belle cape, un bout de ceinture qui pend, la lumière presque éteinte. 773301 : à 0.65, un heaume vide, sans lumière ; à 0.8, une longue sangle, le ventre rond |
| Cambré, 2 (29/12) | 983610, 168948, 773301, chacune à 0.65 et à 0.8 | seule l'esquisse change : la seconde, à 330 pixels, repeinte en 1472 × 1680 (`.work/paladin_oublie_cambre330`) | **retenu :** le corps de 773301 à 0.8, la tête de 168948 à 0.65 | Six sur six la pose, les jambes longues, deux bras, deux jambes, les mains vides, la croix entière. **À 0.65,** la cape reste en aplats, le bas en dents de scie ; la tête renversée sur 983610 et 168948, redressée sur 773301. **À 0.8,** la tête droite sur les trois. 983610 : à 0.8, une longue sangle. 168948 : à 0.65, la meilleure tête renversée, la gorge ouverte ; à 0.8, une épée et son fourreau à la hanche. 773301 : à 0.8, le meilleur corps, la cape en vrais lambeaux, ni sangle ni épée |

## Après la génération

**À genoux,** fichiers `paladin_oublie_genou*` :

- **L'anatomie (étape 4) :** juste. Une tête, deux bras, deux mains, deux genoux.
- **Les corrections,** par [`creature_paladin_oublie_genou.py`](../../../../tools/creature_paladin_oublie_genou.py), depuis `paladin_oublie_genou_figure_brute.png` : le pommeau et le haut de la poignée retirés, la croix et la cotte refaites en miroir de leur moitié droite ; la seconde épée et son cordon retirés de la hanche ; la fente du heaume noircie ; l'or de la garde en acier ; la lame coupée au sol ; l'ombre peinte effacée.
- **Le masque (étape 5) :** `comfy_masque.py paladin_oublie_genou_figure.png paladin_oublie_genou_masque.png`.
- **La grille (étape 6) :** `creature_grille.py paladin_oublie_genou_figure.png paladin_oublie_genou_masque.png paladin_oublie_genou.aseprite --taille-h 5 --couleurs 32 --ombre-corps` : 246 × 240, 31 couleurs.
- **Le contrôle (étape 7) :** `creature_arc.py` avec `--decor`, le décor du Vide (`assets/data/locations/void/combat.png`) agrandi trois fois ; seul au centre, puis à côté de `premier_heros_assis.aseprite`. **Validé tel quel par le propriétaire le 28/12/2026.** Quatre retouches proposées, et écartées : les genouillères assombries, la fente épaissie, l'ombre du Premier Héros, la lame entaillée.

**Cambré,** fichiers `paladin_oublie_cambre*` :

- **L'anatomie (étape 4) :** juste. Une tête, deux bras, deux mains vides, deux jambes.
- **L'assemblage,** par [`creature_paladin_oublie_cambre_figure.py`](../../../../tools/creature_paladin_oublie_cambre_figure.py), depuis `paladin_oublie_cambre_figure_brute.png` (le corps) et `paladin_oublie_cambre_figure_brute_tete.png` (la tête) : la tête et le devant du col posés, la gorge en noir, les yeux en blanc pur, l'acier moins bleu, les miettes sous la cape effacées. **Validé sans autre retouche par le propriétaire le 29/12/2026 :** la cotte beige et le petit trait blanc restent.
- **Le masque (étape 5) :** `comfy_masque.py paladin_oublie_cambre_figure.png paladin_oublie_cambre_masque.png`.
- **La grille (étape 6) :** `creature_grille.py paladin_oublie_cambre_figure.png paladin_oublie_cambre_masque.png paladin_oublie_cambre.aseprite --hauteur 330 --couleurs 32 --sans-ombre` : 290 × 330, 31 couleurs.
- **Le contrôle (étape 7) :** une maquette en l'air dans le Vide, puis à côté du Paladin à genoux. **Validé par le propriétaire le 29/12/2026.**

**L'épée tombée,** fichiers `paladin_oublie_epee*` :

- **La figure,** par [`creature_paladin_oublie_epee.py`](../../../../tools/creature_paladin_oublie_epee.py), depuis `paladin_oublie_genou_figure_brute.png`, qui garde la pointe et le pommeau : la lame, la garde et le pommeau découpés, la poignée cachée par les mains dessinée ; puis l'épée tournée et écrasée pour être à plat, la pointe vers la droite. Le script écrit aussi son masque.
- **La grille :** `creature_grille.py paladin_oublie_epee_figure.png paladin_oublie_epee_masque.png paladin_oublie_epee.aseprite --largeur 170 --palette paladin_oublie_genou.aseprite --ombre-pied` : 170 × 29, l'échelle et les couleurs du Paladin à genoux.
- **L'ombre :** `creature_paladin_oublie_epee.py ombre`, à la suite : l'ombre de la grille faisait flotter la lame ; un filet de deux pixels la remplace.
- **Le contrôle :** au sol dans le Vide, sous le Paladin cambré. **Validé par le propriétaire le 29/12/2026.**
