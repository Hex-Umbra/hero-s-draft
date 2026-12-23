# Brief — Le Tourmenteur (tourmenteur, tier 3)

**État :** **En jeu depuis la vague 4 des biomes (`0.7.4`).** **livré le 22/12/2026, design et taille validés par le propriétaire** : la graine 60738 du tour 1, son bras levé refait, à `H8` : `tourmenteur.aseprite` à 232 × 346, la créature 183 × 330. Reste, si le propriétaire le veut : la retouche à la main (étape 9).

## 1. Identité

Proposé par l'agent, validé par le propriétaire le 22/12/2026 :

- **La créature** ([M74](../../../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md)) : le Tourmenteur donne trois coups de fouet, puis un coup qui rend Vulnérable.
- **Famille :** `tourmenteur`, sa propre famille : `art_src/sprites/tourmenteur/tier_3/`, fichiers `tourmenteur_*`.
- **Tier :** 3, le vocabulaire du tier 3 sous Z-Image : très détaillé, les matières en mots.
- **Lignée :** aucune.
- **Lieu :** les Enfers seuls ; contrôlé dans l'[arène sous le soleil noir](../../../decors/hell/arene/hell_arene_soleil_noir_brief.md).
- **À distinguer au premier regard :** du Gardien du gouffre (un fouet aussi), du Bourreau (large, cagoule, hache), du Fondeur (trapu, masque grimaçant), du Diablotin (cornes, gris cendre).
- **L'idée : le supplicié voilé** (choisi par le propriétaire) : un ancien damné devenu bourreau, long et maigre, la peau pâle, les yeux cachés sous un bandeau, un fouet à plusieurs lanières cloutées. Écartés : le démon dompteur, qui répète les cornes du Diablotin ; la tourmenteuse.

**Résumé validé :** un supplicié devenu bourreau, de tier 3, aux Enfers seuls ; haut, étroit, aveugle sous son bandeau, armé d'un fouet à lanières.

## 2. Corps et pose

Proposé par l'agent, validé par le propriétaire le 22/12/2026 :

- **Humanoïde :** oui, en génération libre d'abord.
- **Orientation :** de face, le visage bandé tourné droit vers le joueur.
- **Morphologie :** très grand et étroit, les membres trop longs, les côtes visibles, la musculature sèche et cordée, le cou long, la tête un peu penchée de côté, comme s'il écoutait ; le crâne nu.
- **La pose :** debout, droit, les pieds rapprochés.
- **Le geste :** le bras du fouet le long du corps, un peu écarté, les lanières pendant jusqu'au sol (choisi par le propriétaire ; écarté : le fouet levé) ; l'autre main ouverte, levée à hauteur de la taille, les doigts tendus vers le joueur.
- **Taille :** `H8` (330 pixels) dans une boîte `H8 × L6`.

**Résumé validé :** un humanoïde de face, en génération libre d'abord ; très grand, étroit, décharné, la tête penchée ; le fouet bas, les lanières au sol, l'autre main ouverte vers le joueur ; `H8 × L6`.

## 3. Équipement

Proposé par l'agent, validé par le propriétaire le 22/12/2026 :

- **L'arme :** un fouet à lanières, manche court gainé de cuir, cinq ou six lanières de cuir noir garnies de clous et de crochets de fer.
- **Bouclier :** aucun.
- **Le voile :** un large bandeau de fer boulonné autour des yeux, sans ouverture (choisi par le propriétaire). Écartées : les bandelettes de tissu, trop momie.
- **Accessoire :** des crochets et de courts bouts de chaîne plantés dans ses épaules, restes de son propre supplice, sans sang frais.

**Résumé validé :** un fouet à lanières cloutées ; pas de bouclier ; un bandeau de fer boulonné sur les yeux, la bouche visible ; des crochets et de courts bouts de chaîne dans les épaules.

## 4. Tenue, couleurs, style

Proposé par l'agent, validé par le propriétaire le 22/12/2026 :

- **La tenue :** torse nu ; une longue jupe de cuir noir en lanières, de la taille aux chevilles, ouverte devant sur les jambes maigres ; une large ceinture à boucles de fer ; des brassards de cuir ; pieds nus.
- **La peau :** livide, un blanc verdâtre de cadavre, couturée de cicatrices anciennes (choisi par le propriétaire). Écarté : le cuivre tanné, fondu dans le sol.
- **Le fer :** bandeau, crochets et chaînes en fer sombre, piqué de rouille.
- **L'accent :** le rouge sombre des cicatrices et de la rouille, sobre ; aucune lumière.
- **À ne pas être :** un squelette, une momie, un zombie, un cénobite de film, un démon cornu. Mots à tenir hors du prompt : « demon », « skeletal », « undead », « blood », « glow ».
- **Le fond de génération :** gris moyen.

**Résumé validé :** torse nu, une longue jupe de lanières de cuir noir, une large ceinture, des brassards, pieds nus ; la peau d'un blanc verdâtre livide, couturée ; le fer sombre piqué de rouille ; aucune lumière.


## Le prompt en cours

Proposé par l'agent le 22/12/2026, validé par le propriétaire le même jour. **Tour 1, six graines neuves.**

- **Recette :** Z-Image Turbo et elusarca à 0.8, génération libre, en 1024 × 1536 (la toile en hauteur étire, ce qu'on veut ici), depuis `art_src/tools/` : `python comfy_gen.py .work/tourmenteur_t1 "<prompt>" --libre --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --graines 6`.
- **Vocabulaire :** celui du tier 3, les matières en mots.
- **Prompt :** dark fantasy pixel art of a grim, menacing blind torturer, a very tall, narrow, gaunt man with overlong thin limbs, dry corded muscles, visible ribs, a long neck and a bald head slightly tilted to one side as if listening, seen from the front, facing the viewer, standing upright with his bare feet close together, his eyes completely covered by a wide solid iron band bolted around his head, his thin cruel mouth visible below it, one arm hanging low at his side and holding the short leather-wrapped handle of a scourge, its six long black leather lashes tipped with iron barbs and hooks hanging straight down to the ground, his other hand open at waist height with long fingers reaching toward the viewer, small iron hooks with short pieces of broken chain set in his shoulders, bare scarred chest, a long skirt of black leather strips from his waist to his ankles, open at the front over his thin legs, a wide belt with iron buckles, leather bracers, clean readable silhouette, highly detailed, rich shading, full body, isolated on a solid flat uniform medium grey background, no texture, livid pale greenish-white skin with old dark red scars, dark pitted rusty iron, worn cracked black leather, 16-bit, crisp pixels
- **Exclusions :** aucune : Z-Image les ignore.
- **Taille à la grille :** `--taille-h 8 --taille-l 6` (330 × 270).

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 (22/12) | six graines neuves : 334750, 376126, 390541, 475420, 60738, 963453 | Le premier tour, le prompt du brief | **60738** (le propriétaire ; l'agent conseillait 376126, pour sa main) | Le corps haut et maigre, le bandeau riveté, la jupe et le fouet à lanières sortent sur les six : **« scourge » et ses « lashes » donnent le fouet que « whip » ne donnait pas.** Trois à six lanières, tenues par la main, posées au sol sauf sur 963453. La tête reste droite. Les crochets deviennent des tiges plantées droit dans les épaules. La peau n'est livide que sur 60738, mais sa main levée est ratée (doigts confondus, bracelet détaché) ; jaune pâle sur 334750, beige ailleurs. Main ouverte juste, cinq doigts, sur 376126. 390541 : la main levée à hauteur du visage. 963453 : une étoffe en travers du torse, un fouet emmêlé |

## Après la génération

- **Étape 4 :** la main levée de 60738 est ratée. Son bras, sous l'épaule, et le flanc qu'elle cachait viennent de 376126, image du même tour dont la main est juste, la peau remise dans les tons de la figure (`tools/creature_tourmenteur_figure.py greffe`) ; la greffe repeinte en img2img à 0.45, graine 460661, pour fondre l'épaule et le flanc (`tourmenteur_bras_repeint.png`) ; de cette repeinte, seul le bras est gardé (`assemble`), le reste de la figure ne bouge pas. Le fouet éclairci, essayé, se perdait sur le sol : il reste noir.
- **Étape 5 :** masque BiRefNet propre.
- **Étape 6 :** `creature_tourmenteur_figure.py sprite` : la grille fine, l'ombre sous les pieds et sous les pointes du fouet, le canevas élargi pour que son milieu tombe entre les pieds : `python creature_tourmenteur_figure.py sprite ../sprites/tourmenteur/tier_3/tourmenteur_figure.png ../sprites/tourmenteur/tier_3/tourmenteur_masque.png ../sprites/tourmenteur/tier_3/tourmenteur.aseprite 8 7`.
- **Étape 7 :** dans l'arène des Enfers, avec le Fondeur, le Chien des enfers et le Chevalier déchu, au centre devant les âmes et sur le côté ; écart de clarté de 32 et 33. **Design et taille validés par le propriétaire le 22/12/2026**, à `H8`, le geste changé compris : la main s'ouvre à hauteur d'épaule, et non plus à la taille.
