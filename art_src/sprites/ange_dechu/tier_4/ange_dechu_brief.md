# Brief — L'Ange déchu (ange_dechu, tier 4)

**État :** **En jeu depuis la vague 4 des biomes (`0.7.4`).** **livré le 22/12/2026, design et taille validés par le propriétaire** : le corps de 117024, les ailes de 662055 et un halo dessiné par le code, à `H9` : `ange_dechu.aseprite` à 343 × 376, la créature 335 × 360. Reste, si le propriétaire le veut : la retouche à la main (étape 9).

## 1. Identité

Proposé par l'agent, validé par le propriétaire le 22/12/2026 :

- **La créature** ([M74](../../../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md)) : l'Ange déchu pose une marque, gagne de l'Armure, puis frappe à travers celle du héros.
- **Famille :** `ange_dechu`, sa propre famille : `art_src/sprites/ange_dechu/tier_4/`, fichiers `ange_dechu_*`.
- **Tier :** 4, le vocabulaire du tier 4 sous Z-Image : très détaillé, « intricate details », les matières en mots.
- **Lignée :** aucune.
- **Lieu :** les Enfers seuls ; contrôlé dans l'[arène sous le soleil noir](../../../decors/hell/arene/hell_arene_soleil_noir_brief.md).
- **À distinguer au premier regard :** du Chevalier déchu (armure noire, épée plantée), de la Gargouille et de la Harpie (ailes), du Tourmenteur (torse nu, livide).
- **L'idée : l'ange aux ailes brûlées** (choisi par le propriétaire) : un grand guerrier céleste en armure d'or terni, les ailes blanches brûlées dans la chute, des plumes noircies et des os à nu, une longue lance. Écartés : l'ange de pierre, trop près de la Gargouille ; l'ange sans visage, trop près des âmes du fond.

**Résumé validé :** un guerrier céleste déchu, de tier 4, aux Enfers seuls ; armure d'or terni, ailes brûlées, une lance qui perce l'Armure.

## 2. Corps et pose

Proposé par l'agent, validé par le propriétaire le 22/12/2026 :

- **Humanoïde :** oui, ailé, en génération libre d'abord.
- **Orientation :** de face, le regard vers le joueur.
- **Morphologie :** grand et bien bâti, les épaules larges, droit ; la noblesse d'un ancien gardien, pas la masse du Bourreau.
- **La pose :** debout, immobile, la lance verticale à son côté, la hampe au sol, la main libre basse, un doigt pointé vers le joueur : la marque.
- **Les ailes :** déployées, levées de chaque côté (choisi par le propriétaire ; l'agent conseillait des ailes tombantes), en lambeaux.
- **Taille :** `H8` (330 pixels) dans une boîte `H8 × L8` était prévue pour des ailes tombantes ; déployées, elles comptent dans la hauteur et la largeur : `H9`, choisie dans l'arène entre `H8` et `H10`.

**Résumé validé :** un humanoïde ailé de face, en génération libre d'abord ; grand, droit, noble ; la lance verticale, la main libre basse, un doigt vers le joueur ; les ailes brûlées déployées ; la taille se choisit dans l'arène.

## 3. Équipement

Proposé par l'agent, validé par le propriétaire le 22/12/2026 :

- **L'arme :** une longue lance à la pointe étroite et effilée, faite pour percer ; hampe sombre, fer pâle.
- **Bouclier :** aucun : l'Armure qu'il gagne se lit sur son harnois.
- **L'armure :** un plastron, des épaulières et des grèves d'or terni, finement gravés, fendus et noircis par la chute.
- **La tête :** le visage nu, beau et froid, et derrière lui un halo d'or brisé, un anneau de métal auquel il manque un morceau (choisi par le propriétaire ; au tour 1, il est devenu un soleil aux rayons cassés). Écarté : le heaume fermé, trop proche du Chevalier déchu.

**Résumé validé :** une longue lance à la pointe effilée ; pas de bouclier ; une armure d'or terni gravée, fendue et noircie ; le visage nu, un halo d'or brisé derrière la tête.

## 4. Tenue, couleurs, style

Proposé par l'agent, validé par le propriétaire le 22/12/2026 :

- **La tenue :** sous l'armure, une longue étoffe blanche salie, déchirée et roussie au bas, fendue sur les jambes ; pas de cape, les ailes en tiennent lieu.
- **L'or :** pâle et terni, presque laiton, noirci dans les gravures ; pas d'or vif.
- **La peau et les cheveux :** peau claire et grise, cheveux longs, blanc de cendre.
- **Les ailes :** toutes noires, de plumes charbonneuses, des plumes manquantes et des os à nu (choisi par le propriétaire ; l'agent conseillait un blanc brûlé vers les bouts). À surveiller dans l'arène : le haut des ailes devant les montagnes sombres.
- **L'accent :** quelques bords de plumes en braise sourde, dans la matière ; les yeux pâles, sans lueur.
- **À ne pas être :** un ange de vitrail, une Harpie, un démon à ailes de chauve-souris, un paladin. Mots à tenir hors du prompt : « demon », « glow », « holy », « fire », « skeletal ».
- **Le fond de génération :** gris moyen clair, pour des ailes noires.

**Résumé validé :** une armure d'or pâle et terni sur une longue étoffe blanche salie et roussie ; la peau claire, les cheveux longs blanc de cendre ; les ailes toutes noires, en lambeaux ; une braise très sourde au bord de quelques plumes.


## Le prompt en cours

Proposé par l'agent le 22/12/2026, validé par le propriétaire le même jour. **Tour 1, six graines neuves.**

- **Recette :** Z-Image Turbo et elusarca à 0.8, génération libre, en 1280 × 1408, pour des ailes déployées, depuis `art_src/tools/` : `python comfy_gen.py .work/ange_t1 "<prompt>" --libre --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --graines 6 --size 1280x1408`.
- **Vocabulaire :** celui du tier 4, « intricate details », les matières en mots, la braise dans la matière.
- **Prompt :** dark fantasy pixel art of a grim, menacing fallen angel, a tall noble broad-shouldered warrior, seen from the front, facing the viewer, standing upright and still, two huge ragged black feathered wings spread wide and raised on both sides of his body, their charred feathers torn and missing in places, bare wing bones showing at the tips, a few feather edges smouldering dull ember red, his beautiful cold bare face calm, with pale eyes and long ash-white hair, a large broken golden ring standing behind his head like a halo with a piece missing, one hand holding a single long spear upright at his side, its shaft resting on the ground, its pale steel point long, narrow and needle-sharp, his other arm lowered, its index finger pointing at the viewer, engraved breastplate, pauldrons and greaves of pale tarnished gold, cracked and blackened with soot, over a long torn dirty white cloth robe scorched at the hem and split over his legs, clean readable silhouette, highly detailed, intricate details, rich shading, full body, isolated on a solid flat uniform light medium grey background, no texture, pale greyish skin, tarnished brass-gold metal, soot-black feathers, dirty white cloth, 16-bit, crisp pixels
- **Exclusions :** aucune : Z-Image les ignore.

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 (22/12) | six graines neuves : 117024, 311603, 662055, 818624, 930662, 942253 | Le premier tour, le prompt du brief | **117024**, avec les ailes de **662055** et le halo à refaire (le propriétaire) | L'ange du brief sur les six : deux ailes noires entières, une seule lance droite, l'armure d'or pâle, les cheveux blancs, le halo en anneau de métal. **« raised » n'a levé les ailes que sur 930662 ;** ailleurs, elles s'arrondissent et retombent, ouvertes. Le doigt pointe vers le sol, pas vers le joueur. Le halo n'est brisé que sur 117024 et 662055, à peine sur 930662. Braises en taches vives sur les plumes ; rouges et larges sur 311603, comme des entailles. 311603 : des plumes au sol, le plastron marqué. 930662 : un œil bleu sur une épaulière, la peau rose, l'or vif. 942253 : le visage dans l'ombre, l'armure presque grise. Pas d'os à nu |

## Après la génération

- **Étape 4 :** les ailes de 662055 (`ange_dechu_ailes_donneuse.png`) passent sous le corps et la lance de 117024, remontées de 22 pixels pour naître aux épaules ; les plumes que cachaient le corps et la lance de 662055 viennent de l'aile d'en face, retournée ; ses éclats blancs sont effacés. Le tout par `tools/creature_ange_dechu_figure.py`, qui écrit aussi le masque. Le halo est redessiné par le code, trois formes proposées : `net` (un anneau brisé, son éclat détaché), `rayons` (un soleil aux rayons cassés), `eclate` (cinq morceaux). Un premier anneau, ouvert sur 50 degrés, se lisait comme des cornes à la taille du combat : l'ouverture est resserrée.
- **Étape 5 :** les masques BiRefNet des deux images (`_figure_brute_masque.png`, `_ailes_donneuse_masque.png`) ; celui de la figure sort du script : `python creature_ange_dechu_figure.py ../sprites/ange_dechu/tier_4/ange_dechu_figure_brute.png ../sprites/ange_dechu/tier_4/ange_dechu_figure_brute_masque.png ../sprites/ange_dechu/tier_4/ange_dechu_ailes_donneuse.png ../sprites/ange_dechu/tier_4/ange_dechu_ailes_donneuse_masque.png ../sprites/ange_dechu/tier_4/ange_dechu_figure.png ../sprites/ange_dechu/tier_4/ange_dechu_masque.png`.
- **Étape 6 :** `python creature_grille.py ../sprites/ange_dechu/tier_4/ange_dechu_figure.png ../sprites/ange_dechu/tier_4/ange_dechu_masque.png ../sprites/ange_dechu/tier_4/ange_dechu.aseprite --taille-h 9 --taille-l 10`.
- **Étape 7 :** dans l'arène des Enfers, avec le Fondeur, le Chien des enfers et le Tourmenteur ; écart de clarté de 46 sur le côté et de 39 au centre ; `H8`, `H9` et `H10` comparés, et les trois halos. **Design et taille validés par le propriétaire le 22/12/2026** : le soleil brisé (`rayons`), à `H9`. Les deux autres halos sont sortis du script.
