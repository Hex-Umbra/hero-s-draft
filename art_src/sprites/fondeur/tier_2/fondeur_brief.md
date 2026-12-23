# Brief — Le Fondeur (fondeur, tier 2)

**État :** **En jeu depuis la vague 4 des biomes (`0.7.4`).** **livré le 22/12/2026, design et taille validés par le propriétaire** : la graine 642630 du tour 1, la peau en gris cendre par le code, à `H5` : `fondeur.aseprite` à 216 × 256, la créature 208 × 240. Reste, si le propriétaire le veut : la retouche à la main (étape 9).

## 1. Identité

Proposé par l'agent, validé par le propriétaire le 22/12/2026 :

- **La créature** ([M74](../../../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md)) : le Fondeur fait fondre l'Armure du héros, puis frappe.
- **Famille :** `fondeur`, sa propre famille : `art_src/sprites/fondeur/tier_2/`, fichiers `fondeur_*`.
- **Tier :** 2, le vocabulaire du tier 2 sous Z-Image.
- **Lignée :** aucune.
- **Lieu :** les Enfers seuls ; contrôlé dans l'[arène sous le soleil noir](../../../decors/hell/arene/hell_arene_soleil_noir_brief.md).
- **À distinguer au premier regard :** du Bourreau (cagoule, hache), du Golem (corps de pierre), de l'Élémentaire de feu (corps de flammes), du Tourmenteur à venir (fouet).
- **L'idée : l'ouvrier masqué** (choisi par le propriétaire) : un fondeur des Enfers, trapu, sous un masque de fer (d'abord à fente étroite, grimaçant depuis le bloc 3) et un lourd tablier, une longue louche de coulée pleine de métal en fusion. Écartés : le corps de fer qui fond, trop près des Golems ; le forgeron aux tenailles, deux outils tenus.

**Résumé validé :** un fondeur infernal de tier 2, aux Enfers seuls, masqué de fer, qui verse le métal en fusion sur l'Armure, puis cogne avec sa louche.

## 2. Corps et pose

Proposé par l'agent, validé par le propriétaire le 22/12/2026 :

- **Humanoïde :** oui, en génération libre d'abord.
- **Orientation :** de face, regard vers le joueur.
- **Morphologie :** trapu et large, les épaules rondes, les avant-bras épais, le cou absent, les jambes courtes ; une carrure de travailleur, ni géant ni athlète.
- **La pose :** debout, pieds écartés, un peu penché sous le poids.
- **Le geste :** la louche tenue à deux mains en travers du corps, le godet plein en bas, sur le côté (choisi par le propriétaire). Écartée : la louche levée, qui prend sur la hauteur du corps.
- **Taille :** `H5` (240 pixels) dans une boîte `H5 × L7`.

**Résumé validé :** un humanoïde de face, en génération libre d'abord ; trapu et large, un peu penché, pieds écartés ; la louche à deux mains en travers du corps, le godet en bas ; `H5 × L7`.

## 3. Équipement

Proposé par l'agent, validé par le propriétaire le 22/12/2026 :

- **L'arme :** une longue louche de coulée, manche de fer, godet de fer épais et noirci, plein de métal en fusion orange, quelques gouttes figées sur le bord.
- **Bouclier :** aucun.
- **Le masque :** de fer coulé, en visage de démon grimaçant (choisi par le propriétaire ; l'agent conseillait une plaque à une fente) : de gros traits simples, deux trous pour les yeux, une large bouche figée aux dents carrées. Pas de cornes : elles sont au Diablotin.
- **Accessoire :** des restes d'armures fondues, à la ceinture : un gantelet et un morceau de plastron à demi coulés. Ils disent ce qu'il fait fondre.

**Résumé validé :** une longue louche de coulée en fer, pleine de métal en fusion ; pas de bouclier ; un masque de fer coulé en visage de démon grimaçant, aux gros traits ; des restes d'armures fondues à la ceinture, abandonnés s'ils ne sortent pas.

## 4. Tenue, couleurs, style

Proposé par l'agent, validé par le propriétaire le 22/12/2026 :

- **La tenue :** un lourd tablier de cuir brûlé, du torse aux genoux, de gros gants de fondeur montant aux coudes, des bottes ; les épaules et le haut des bras nus.
- **La peau :** gris cendre, tachée de suie, plus claire que le tablier (choisi par le propriétaire). Écarté : le rouge brique, fondu dans le sol et le ciel.
- **Le fer :** le masque gris clair usé, la pièce la plus claire ; la louche plus sombre.
- **L'accent :** l'orange du métal en fusion, dans le godet seulement, et un reflet chaud sur le bas du tablier ; les yeux du masque restent noirs.
- **À ne pas être :** un bourreau (pas de cagoule, pas de sang), un nain forgeron (pas de barbe, pas de marteau), un démon cornu, un chevalier. Mots à tenir hors du prompt : « demon » seul, « blacksmith », « hammer », « fire », « flames ».
- **Le fond de génération :** gris moyen.

**Résumé validé :** un lourd tablier de cuir brûlé, de gros gants jusqu'aux coudes, des bottes, les épaules nues ; la peau gris cendre tachée de suie ; le masque de fer clair, la louche sombre ; l'orange du métal en fusion pour seule lumière.


## Le prompt en cours

Proposé par l'agent le 22/12/2026, validé par le propriétaire le même jour. **Tour 1, six graines neuves.**

- **Recette :** Z-Image Turbo et elusarca à 0.8, génération libre, en 1280 × 1280, depuis `art_src/tools/` : `python comfy_gen.py .work/fondeur_t1 "<prompt>" --libre --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --graines 6 --size 1280x1280`. La toile carrée, pour un corps trapu qu'une toile en hauteur étirerait.
- **Vocabulaire :** celui du tier 2. La chaleur se dit par le métal liquide dans le godet, jamais par le feu.
- **Prompt :** dark fantasy pixel art of a grim, menacing foundry worker, a short stocky broad man with round heavy shoulders, thick forearms, no visible neck and short legs, seen from the front, facing the viewer, standing with his feet wide apart, leaning slightly forward under the weight he carries, his face entirely covered by a cast iron mask shaped as a grimacing face with two empty black eye holes and a wide frozen grin of square iron teeth, his bald head bare above the mask, holding one long iron casting ladle with both gloved hands diagonally across his body, the ladle's thick heavy iron bowl hanging low at his side, filled to the brim with bright orange molten metal, a heavy scorched leather apron from his chest to his knees, thick leather gloves up to his elbows, heavy boots, bare shoulders and upper arms, a half-melted iron gauntlet hanging from his belt, clean readable silhouette, moderate detail, simple shapes, simple shading, full body, isolated on a solid flat uniform medium grey background, no texture, ash-grey skin stained with soot, worn pale grey iron mask, dark iron ladle, dark brown burnt leather, orange molten metal as the only bright color, 16-bit, crisp pixels
- **Exclusions :** aucune : Z-Image les ignore.
- **Taille à la grille :** `--taille-h 5 --taille-l 7` (240 × 300).

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 (22/12) | six graines neuves : 141782, 532, 562287, 642630, 787013, 905376 | Le premier tour, le prompt du brief | **642630** (le propriétaire) | La pose, le tablier, les gants et le masque sortent sur les six ; « grimacing face » donne un masque au rictus de dents, proche du crâne sur 141782. **La louche est juste sur trois :** 642630, 141782 et 787013 (un second godet, vide, en haut du manche sur 787013). Le godet flotte, détaché, sur 532 et 562287 ; deux godets sur 905376. Peau gris cendre sur 141782 et 642630, gris bleuté sur 905376, rose ou beige ailleurs. Le gantelet fondu n'est reconnaissable que sur 532 |

## Après la génération

- **Étape 4 :** anatomie juste, une seule louche, deux mains dessus. Par le code (`tools/creature_fondeur_figure.py`) : les perles semées par le générateur effacées, la peau gris mauve en gris cendre tachée de suie (`--clair 1.4`), un reflet chaud du métal sur la cuisse, la botte et le tablier (`--reflet 0.3` ; à 0.55, la cuisse prenait une couleur chair). Le gantelet fondu n'est pas sorti, on s'en passe ; les jambes sont nues sous le tablier.
- **Étape 5 :** masque BiRefNet propre du premier coup.
- **Étape 6 :** l'ombre posée par défaut, sous les deux bottes : `python creature_grille.py ../sprites/fondeur/tier_2/fondeur_figure.png ../sprites/fondeur/tier_2/fondeur_masque.png ../sprites/fondeur/tier_2/fondeur.aseprite --taille-h 5 --taille-l 7`.
- **Étape 7 :** dans l'arène des Enfers, avec le Diablotin, le Chien des enfers et le Bourreau, au centre et sur le côté ; écart de clarté de 28 et 29. **Design et taille validés par le propriétaire le 22/12/2026**, à `H5` (l'agent conseillait `H6`, 270 pixels : le manche compte dans la hauteur, l'homme en fait environ 220).
