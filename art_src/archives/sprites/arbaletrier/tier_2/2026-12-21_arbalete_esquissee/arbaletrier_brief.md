# Brief — Arbalétrier (arbaletrier, tier 2)

**État :** repris de zéro le 21/12/2026, à la demande du propriétaire : la manche trop longue, la tenue de l'arme anormale, rien à garder de l'image. La première version, son journal et son brief complet sont [aux archives](../../../archives/sprites/arbaletrier/tier_2/2026-12-21_arbalete_en_travers/arbaletrier_brief.md). La prise est rechoisie ; les blocs 1, 3 et 4 restent ceux du premier brief. Étape 7 : la graine 930417 de l'esquisse repeinte à 0,75 retenue par le propriétaire, son design et sa taille à valider.

## 1. Identité

- **L'idée**, décidée le 21/12 ([M53](../../../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md)) : il pose une marque sur le héros, puis tire. Deux Arbalétriers peuvent se trouver ensemble à l'élite.
- **Un garde de la prison, humain et vivant** (21/12) : la garnison du Geôlier, qui surveille les Forçats. Écartés : un gobelinoïde de la bande du Pillard, trop près du Gobelin et de l'Orc ; le squelette d'une sentinelle, plutôt du Cimetière.
- **Famille :** `arbaletrier`, sa propre famille, aucune autre forme.
- **Tier et lieu :** tier 2, au Donjon seul.
- **Les humanoïdes armés déjà là, dont il se distingue :** le Voleur des cryptes (tout en noir, un sabre), le Chevalier déchu (armure noire, espadon planté), l'Orc (vert, deux haches), le Kobold (rouge, une lance), le Forçat (torse nu, crâne rasé, pantalon gris-bleu, [à dessiner en parallèle](../../../../docs/chantiers/chantier_biomes/vague_3_donjon.md)).

## 2. Corps et pose

- **Humanoïde :** oui ; génération libre d'abord, le guide seulement si la pose ne sort pas.
- **De face,** un homme solide aux épaules larges, d'âge mûr, le visage dur, les jambes écartées et bien plantées : l'envers du Voleur, mince et prêt à bondir.
- **La prise : en diagonale, d'après un exemple du propriétaire** (21/12) : l'arbalète tenue devant le corps, la crosse haute sous le bras droit, la main droite sur la crosse ; le nez et l'arc d'acier en bas à droite de l'image, la main gauche sous le fût, paume dessous, près de l'arc. **Le modèle ne sait pas dessiner l'arbalète :** elle se donne par une esquisse peinte par le code, repeinte en entier par ComfyUI. Essayées et écartées : plantée au sol (un tour, l'arc de bois ou fin sur cinq images sur six, la vraie arbalète sur une seule) ; en travers du ventre (trois tours, la tenue anormale). Écartées sur croquis : sur l'épaule, le long de la jambe, épaulée, vers le joueur.
- **La taille :** `H6` (270), celle du Voleur et du Forçat ; la hauteur décide, dans une boîte `H6 × L6`. Deux tiennent côte à côte à l'élite.

## 3. Équipement

Validé en entier le 21/12 :

- **L'arbalète :** lourde, une crosse de bois brun, un arc d'acier clair, une corde tendue. Un carreau engagé, aux plumes rouge sombre.
- **Le carquois :** court, à la hanche, quelques carreaux aux plumes rouge sombre, qui annoncent la marque.
- **Le casque :** un chapel de fer, rond, à large bord ; le visage visible dessous. Ni capuche (le Voleur), ni heaume fermé (le Chevalier déchu).
- **L'insigne :** un trou de serrure en métal sur la poitrine, le signe de la prison, celui de la marque au fer du Forçat. Posé par le code s'il ne sort pas net.
- **Rien d'autre :** ni bouclier, ni épée, ni trousseau de clés, laissé au Geôlier.
- **L'état :** entretenu mais usé, rayé, sans ornement.

## 4. Tenue, couleurs, style

- **La tenue :** un gambison, la veste matelassée des gardes, aux coutures droites, jusqu'à mi-cuisse, sale et rapiécé ; une ceinture de cuir, des chausses gris-brun, des bottes de cuir usées. Pas de plaques, pour rester loin du Chevalier.
- **La couleur : moutarde terni** (21/12), une livrée de garnison que personne d'autre ne porte au Donjon, choisie sur trois teintes posées dans l'arène. Écartés : lin écru, trop près du Golem d'argile ; lie-de-vin, trop près du Kobold, et où les plumes du carquois se perdent.
- **À éviter :** le fantassin d'armée propre et brillant, le chasseur ou l'elfe des bois, la capuche.

## Le prompt en cours

- **Prompt :** dark fantasy pixel art of a grim, menacing human prison guard crossbowman, a sturdy broad-shouldered middle-aged man with a hard weathered face, standing with his legs planted wide apart, facing the viewer, front view, a heavy medieval crossbow standing upright on the ground in front of him between his feet, shaped like an upside-down letter T, a short curved bow of pale steel lying crosswise just above the floor, a straight brown wooden beam rising vertically from the middle of the steel bow up to his waist, a taut bowstring between the two tips of the steel bow, both of his hands resting one on top of the other on the upper end of the wooden beam, wearing a round iron kettle hat with a wide flat brim, his face visible under the brim, a worn dull mustard yellow quilted gambeson with straight vertical stitching down to mid-thigh, patched and dirty, a small iron keyhole badge on his chest, a brown leather belt, a short quiver at his hip holding a few bolts with dark red feathers, grey-brown trousers, worn brown leather boots, clean readable silhouette, moderate detail, simple shapes, simple shading, full body, nothing else in the image, isolated on a solid flat uniform medium grey background, no texture, muted colors, 16-bit, crisp pixels
- **Ce qui vient du premier brief :** l'arbalète décrite par sa forme, sans « stock » ni « trigger », qui y faisaient sortir un fusil ; la phrase de l'orientation juste après le sujet. Le T est ici renversé, l'arc en bas.
- **Recette :** Z-Image Turbo et elusarca à 0.8, en génération libre : `python comfy_gen.py arbaletrier "<prompt>" --libre --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --graines 6 --nom arbaletrier_b2_t1`
- **Le vocabulaire du tier 2,** celui de Z-Image. **Le fond est gris moyen,** pas ocre : le moutarde s'y confondrait.

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 (21/12) | six graines : 399431, 538129, 628382, 766078, 829560, 981630 | Le prompt du deuxième brief, en génération libre : l'arbalète plantée, en T renversé | — | **L'arme plantée sort sur quatre images sur six,** les deux mains posées sur le bout du fût (399431, 766078, 829560, 981630) ; 538129 tient une seconde arbalète en travers, 628382 a l'arc à la ceinture et les mains le long du corps. La vraie arbalète, arc d'acier et étrier, sur 399431 seule ; ailleurs un arc de bois ou un arc fin. Le moutarde terni sur cinq ; 399431 tire au kaki. L'insigne ne sort net sur aucune |

- **L'esquisse de la prise :** `.work/arba_esquisse.py` (versée dans `art_src/tools/` sous le nom `creature_arbaletrier_esquisse.py`) peint le garde en aplats, à la taille de la figure (1024 × 1536), d'après l'exemple du propriétaire.
| 2 (21/12) | l'esquisse repeinte, trois graines : 214653, 587201, 930417, à `--denoise` 0,5 et 0,6 | L'esquisse de la prise d'après l'exemple, en img2img (`--guide base`) | — | **La prise tient sur les six :** la crosse sous le bras droit, le fût dans la main gauche, l'arc d'acier, l'étrier, la corde. Mais l'image reste l'esquisse, en aplats lisses de dessin vectoriel : pas de pixel art, pas de matière, le corps en boîte. L'insigne au trou de serrure sort net sur les six |
| 3 (21/12) | les mêmes graines, à `--denoise` 0,7 et 0,75 | La force seule | **930417 à 0,75**, retenue par le propriétaire | **La matière vient :** le pixel art, le quadrillage du gambison, des visages, des mains. La prise tient sur cinq images sur six, mais l'arme se défait à mesure : à 0,75, un fusil à deux canons (214653), un arc à la main (587201) ; à 0,7, un arc sans arbalète sur 587201. **Les meilleures :** 930417 à 0,75, la prise exacte de l'exemple, la main gauche sous le fût ; 214653 et 930417 à 0,7, l'arbalète la plus complète |
- **La repeinte :** l'esquisse copiée en `.work/arbaletrier_e_base.png`, puis `python comfy_gen.py .work/arbaletrier_e "<prompt>" --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --guide base --pose 0 --edges 0 --depth 0 --denoise 0.75 --seed 930417 --nom arbaletrier_e2_d075`, le prompt de `.work/arbaletrier_prompt_e1.txt`, recopié dans les métadonnées de l'image (`comfy_meta.py lire`).
- **L'anatomie :** deux bras, deux mains ; la droite sur la crosse, quatre doigts visibles, la gauche sous le fût près de l'arc ; une seule arme. Aucune correction : un fil de corde d'un pixel traverse la poitrine, à peine visible à la taille du jeu.
- **Le masque :** `python comfy_masque.py ../sprites/arbaletrier/tier_2/arbaletrier_figure.png ../sprites/arbaletrier/tier_2/arbaletrier_masque.png`, net, l'ombre peinte laissée dehors.
- **La grille fine :** `python creature_grille.py ../sprites/arbaletrier/tier_2/arbaletrier_figure.png ../sprites/arbaletrier/tier_2/arbaletrier_masque.png ../sprites/arbaletrier/tier_2/arbaletrier.aseprite --taille-h 6 --taille-l 6` : 167 × 286, la créature 159 × 270, en 24 couleurs.
- **Le contrôle dans l'arc, le 21/12 :** l'arène du Donjon, deux Arbalétriers ensemble, puis un seul entre le Voleur et le Chevalier déchu, avec l'Orc, le Coffre mimique et le Paladin.
