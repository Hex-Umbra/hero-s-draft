# Brief — Le Diablotin (diablotin, tier 1)

**État :** **En jeu depuis la vague 4 des biomes (`0.7.4`).** **livré le 22/12/2026, design et taille validés par le propriétaire** : la graine 396750 du tour 1, la peau passée au gris cendre par le code (teinte B), à `H3` : `diablotin.aseprite` à 169 × 196, la créature 161 × 180. Reste, si le propriétaire le veut : la retouche à la main (étape 9).

## 1. Identité

Proposé par l'agent, validé par le propriétaire le 22/12/2026 :

- **La créature** ([M74](../../../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md)) : le Diablotin donne de la Puissance à un allié, et griffe quand il est seul.
- **Famille :** `diablotin`, sa propre famille : `art_src/sprites/diablotin/tier_1/`, fichiers `diablotin_*`.
- **Tier :** 1, le vocabulaire du tier 1 sous Z-Image.
- **Lignée :** aucune ; une créature nouvelle, sans parenté dessinée avec le Démon enchaîné.
- **Lieu :** les Enfers seuls ; contrôlé dans l'[arène sous le soleil noir](../../../decors/hell/arene/hell_arene_soleil_noir_brief.md).
- **À distinguer au premier regard :** du Kobold (reptile ailé à la lance), du Gobelin (vert, dague), de la Gargouille (pierre, cornes de bélier, grandes ailes) et du Démon enchaîné (grand, rouge sombre, cornes en croissant).
- **L'idée : le meneur cendré** (choisi par le propriétaire) : un petit démon maigre, gris cendre, tout en cornes et en griffes, accroupi, une main griffue tendue comme pour lancer les autres à l'attaque. Ni ailes, ni lance, ni peau rouge : c'est le Kobold. Écartés : le petit crieur, rond et à la gueule énorme ; le souffleur de braises, qui ferait croire qu'il pose du Feu.

**Résumé validé :** un petit démon neuf de tier 1, aux Enfers seuls, gris cendre, maigre, cornu et griffu, qui pousse les autres à l'attaque.

## 2. Corps et pose

Proposé par l'agent, validé par le propriétaire le 22/12/2026 :

- **Humanoïde :** oui, en génération libre d'abord, sans guide.
- **Orientation :** de face, à hauteur d'yeux.
- **Morphologie :** maigre, la tête grande pour le corps, de longs bras fins, des mains trop grandes aux longues griffes ; un visage pointu et sans nez saillant (c'est le Gobelin), un rictus de petites dents ; des oreilles courtes ; une queue fine.
- **Les cornes :** deux, longues et droites, rejetées en arrière ; sur la figure retenue, elles montent, un peu courbées.
- **La pose :** accroupi bas, les genoux écartés, la tête en avant.
- **Le geste :** un bras levé et tendu de côté, la main ouverte, griffes écartées, vers ses alliés ; l'autre main posée au sol, griffes plantées.
- **Taille :** `H3` (180 pixels), cornes comprises, dans une boîte `H3 × L4`.

**Résumé validé :** de face, sans guide ; un petit corps maigre accroupi bas, la grande tête en avant, deux longues cornes droites rejetées en arrière, un bras tendu de côté la main ouverte, l'autre main plantée au sol ; `H3`. Écarté : la posture debout, plus banale.

## 3. Équipement

Proposé par l'agent, validé par le propriétaire le 22/12/2026 :

- **Arme :** aucune ; ses griffes en tiennent lieu, longues et noires, sur les deux mains.
- **Bouclier, casque :** aucun.
- **Accessoire :** un seul, un anneau de fer noir passé dans une corne. **Il est sorti à l'oreille, et y reste** (validé avec la figure, le 22/12).

**Résumé validé :** aucune arme, de longues griffes noires aux deux mains, un anneau de fer noir dans une corne ; rien d'autre. Écarté : les griffes seules.

## 4. Tenue, couleurs, style

Proposé par l'agent, validé par le propriétaire le 22/12/2026 :

- **La tenue :** un court pagne de toile noircie, effiloché ; pieds nus.
- **La peau :** gris cendre clair et chaud, mate, ombres brun-gris ; ni bleutée ni lilas, comme les âmes du décor. Plus sombre aux mains et aux pieds, comme trempés dans la suie.
- **Les cornes et les griffes :** noir charbon.
- **L'accent :** les yeux, jaune pâle, le seul point vif ; ni flamme ni braise, il ne pose pas de Feu.
- **À ne pas être :** mignon, un gobelin gris, une gargouille de pierre, un lutin de fête.
- **Le fond de génération :** ocre pâle, pour ne pas confondre une peau grise avec un fond gris.

**Résumé validé :** une peau gris cendre clair et chaud, les mains et les pieds couleur de suie, les cornes et les griffes noir charbon, un court pagne de toile noircie, des yeux jaune pâle pour seul accent. Écartée : la cendre sombre, trop proche du sol du décor.


## Le prompt en cours

Proposé par l'agent le 22/12/2026, validé par le propriétaire le même jour. **Tour 1, six graines neuves.**

- **Recette :** Z-Image Turbo et elusarca à 0.8, génération libre, depuis `art_src/tools/` : `python comfy_gen.py .work/diablotin_t1 "<prompt>" --libre --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --graines 6`.
- **Vocabulaire :** celui du tier 1, avec « sharp angular shapes » à la place de « chunky simple shapes », qui arrondirait un corps maigre (l'Araignée). « imp » plutôt que « demon », qui impose des cornes en croissant (le Démon enchaîné).
- **Prompt :** dark fantasy pixel art of a grim, menacing small ash-grey imp, a skinny bony little creature with a big head, a pointed face with a flat nose, a wicked grin of small sharp teeth, short pointed ears and two long straight black horns swept back from its forehead, a black iron ring hanging from one horn, seen from the front at the viewer's eye level, facing the viewer, crouching low to the ground with its knees spread wide and its head thrust forward, its left arm lifted and stretched out sideways away from its body, its open left hand held out at chest height with the long clawed fingers spread, its right hand planted on the ground in front of it, long thin arms, oversized hands with long black claws, a thin tail, wearing only a short frayed loincloth of blackened cloth, bare feet, simple readable silhouette, low detail, sharp angular shapes, flat colors, simple shading, full body, isolated on a solid flat uniform pale ochre background, no texture, matte pale warm ash-grey skin with brown-grey shading, soot-black hands and feet, small pale yellow eyes, 16-bit, crisp pixels
- **Exclusions :** aucune : Z-Image les ignore. Ce qu'on refuse n'est nommé nulle part.
- **Taille à la grille :** `--taille-h 3 --taille-l 4` (180 × 210).

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 (22/12) | six graines neuves : 347996, 246863, 40741, 585648, 396750, 759819 | Le premier tour, le prompt du brief | **396750** (le propriétaire ; l'agent conseillait 585648) | Six petits démons maigres, accroupis, de face, sans ailes, la main levée et ouverte sur les six ; l'autre main au sol sur cinq (cachée sur 40741). **Les cornes montent au lieu de partir en arrière**, droites sur 40741 et 759819, en lyre ailleurs. **L'anneau n'est jamais dans la corne :** à l'oreille, ou pendu devant la poitrine. La queue sur 246863 et 396750 seulement. La peau la plus claire sur 585648 et 347996 ; brune sur 40741, sombre sur 246863 et 759819. 347996 n'a que quatre doigts à la main levée ; 585648 et 759819 en ont cinq |

## Après la génération

- **Étape 4 :** anatomie juste, cinq doigts à la main levée. Deux écarts au brief : la peau brune, l'anneau à l'oreille. La peau passe au gris cendre et les yeux au jaune pâle par le code (`tools/creature_diablotin_figure.py`, `--force`), en trois forces montrées dans l'arène : A 0.4, B 0.8, C 1.2. **Le propriétaire garde B** : `python creature_diablotin_figure.py ../sprites/diablotin/tier_1/diablotin_figure_brute.png ../sprites/diablotin/tier_1/diablotin_masque.png ../sprites/diablotin/tier_1/diablotin_figure.png --force 0.8`.
- **Étape 5 :** masque BiRefNet propre du premier coup, l'ombre peinte retirée.
- **Étape 6 :** l'ombre ordinaire se posait sous la seule main plantée, plus basse que les pieds ; `--ombre-corps --appui 24` la met sous les trois appuis (`--appui 20` à `H3`). La commande : `python creature_grille.py ../sprites/diablotin/tier_1/diablotin_figure.png ../sprites/diablotin/tier_1/diablotin_masque.png ../sprites/diablotin/tier_1/diablotin.aseprite --taille-h 3 --taille-l 5 --ombre-corps --appui 20`.
- **Étape 7 :** dans l'arène des Enfers, entre le Slime de braise, l'Ogre et le Gobelin, puis au centre devant les âmes : `python creature_arc.py .work/diablotin_arc 2=../sprites/diablotin/tier_1/diablotin.aseprite … --decor ../decors/hell/arene/hell_arene_soleil_noir.png --heros .work/heros_paladin.png`. **Design et taille validés par le propriétaire le 22/12/2026**, à `H3` (l'agent conseillait `H4`, 210 pixels). Lisibilité (`decor_lisibilite.py`) : écart de clarté de 22 à la place 1 et de 25 au centre, dans le bas de la fourchette des six partagées (25 à 62).
