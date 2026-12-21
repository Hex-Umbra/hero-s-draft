# Brief — Arbalétrier (arbaletrier, tier 2)

**État :** en cours, brief ouvert le 21/12/2026, les quatre blocs validés, brief complet validé le 21/12 ; étape 3, figure 729159 retenue, son arbalète dessinée par le code ; tour 3, repeinte entière montrée : image à choisir

## 1. Identité

- **L'idée**, décidée le 21/12 ([M53](../../../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md)) : il pose une marque sur le héros, puis tire. Deux Arbalétriers peuvent se trouver ensemble à l'élite.
- **Un garde de la prison, humain et vivant** (21/12) : la garnison du Geôlier, qui surveille les Forçats. Écartés : un gobelinoïde de la bande du Pillard, trop près du Gobelin et de l'Orc ; le squelette d'une sentinelle, plutôt du Cimetière.
- **Famille :** `arbaletrier`, sa propre famille, aucune autre forme.
- **Tier et lieu :** tier 2, au Donjon seul.
- **Les humanoïdes armés déjà là, dont il se distingue :** le Voleur des cryptes (tout en noir, un sabre), le Chevalier déchu (armure noire, espadon planté), l'Orc (vert, deux haches), le Kobold (rouge, une lance), le Forçat (torse nu, crâne rasé, pantalon gris-bleu, [à dessiner en parallèle](../../../../docs/chantiers/chantier_biomes/vague_3_donjon.md)).

## 2. Corps et pose

- **Humanoïde :** oui ; génération libre d'abord, le guide seulement si la pose ne sort pas.
- **De face,** un homme solide aux épaules larges, d'âge mûr, le visage dur, les jambes écartées et bien plantées : l'envers du Voleur, mince et prêt à bondir.
- **La prise : en travers** (21/12), l'arbalète chargée tenue des deux mains devant le ventre, le nez vers le bas, vue de profil. Choisie sur trois croquis ; écartées : épaulée, qui tire à côté du héros ; vers le joueur, où l'arme ne montre plus que son arc. Le tir et la marque sont au moteur.
- **La taille :** `H6` (270), celle du Voleur et du Forçat ; la hauteur décide, dans une boîte `H6 × L6`. Deux tiennent côte à côte à l'élite.

## 3. Équipement

Validé en entier le 21/12 :

- **L'arbalète :** lourde, une crosse de bois brun, un arc d'acier clair, une corde tendue, un seul carreau engagé.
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

- **Prompt :** dark fantasy pixel art of a grim, menacing human prison guard crossbowman, a sturdy broad-shouldered middle-aged man with a hard weathered face, standing with his legs planted wide apart, facing the viewer, front view, holding a large medieval crossbow low in front of his belly with both hands, the crossbow shaped like a letter T, a short curved bow of pale steel mounted crosswise at the front end of a straight wooden beam, a tight bowstring stretched between the two tips of the steel bow, one short wooden bolt lying on top of the beam, the front end with the steel bow pointing down toward the lower left of the image, both of his hands closed around the wooden beam, wearing a round iron kettle hat with a wide flat brim, his face visible under the brim, a worn dull mustard yellow quilted gambeson with straight vertical stitching down to mid-thigh, patched and dirty, a small iron keyhole badge on his chest, a brown leather belt, a short quiver at his hip holding a few bolts with dark red feathers, grey-brown trousers, worn brown leather boots, clean readable silhouette, moderate detail, simple shapes, simple shading, full body, nothing else in the image, isolated on a solid flat uniform medium grey background, no texture, muted colors, 16-bit, crisp pixels
- **Exclusions :** halloween, cute, chibi, cartoonish, highly detailed, intricate, scenery, landscape, ground details, parchment, paper texture, grunge, textured background, vignette, gradient background, stains, hood, plate armor, sword, multiple weapons. Z-Image les ignore : elles restent pour mémoire.
- **Recette :** Z-Image Turbo et elusarca à 0.8, en génération libre : `python comfy_gen.py arbaletrier "<prompt>" --libre --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --graines 6 --nom arbaletrier_t1 --exclure "<exclusions>"`
- **Le vocabulaire du tier 2,** celui de Z-Image. **Le fond est gris moyen,** pas ocre : le moutarde s'y confondrait.

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 (21/12) | six graines : 57682, 580431, 355793, 91558, 329432, 471888 | Le prompt du brief, en génération libre | — | L'homme sort sur six sur six : carrure, visage, chapel de fer, gambison, insigne. **L'arbalète sur aucune :** un fusil à corde (57682, 91558, 329432, 471888), un arc (580431), un mélange (355793) ; les mots de fusil (« stock », « trigger ») y poussent. Deux mains sur l'arme sur 57682 et 329432 seulement |
| 2 (21/12) | six graines : 102437, 208025, 729159, 319075, 471251, 863895 | L'arbalète décrite par sa forme (un T, un arc d'acier en travers à l'avant d'un fût de bois), sans « stock » ni « trigger » | **729159**, retenue par le propriétaire pour l'homme et ses mains | Plus de fusil, mais un arc tenu à l'horizontale sur cinq images sur six ; un vrai T sur 471251 seulement, vu de face, une main sur l'arc. **Les deux poings fermés sur le fût sortent sur cinq images sur six,** et l'insigne sur toutes |
| 3 (21/12) | trois graines : 411027, 729159, 863511, à `--denoise` 0,5 et 0,62 | La figure corrigée par le code, repeinte en entier : le dessin par le code se voyait. L'arbalète décrite de profil, la main de gauche paume dessous | — | **L'arme et la main prennent la matière du garde sur les six.** À 0,5, la forme et la prise tiennent ; à 0,62, des fils parasites (729159, 863511) et la prise du dessous perdue (411027) |

## Après la génération

- **L'anatomie :** deux bras, deux mains : la droite, paume dessous, quatre doigts et un pouce ; la gauche, un poing de quatre doigts, le pouce caché derrière ; une seule arme. Les corrections, toutes par le code, depuis la figure brute :
  `python creature_arbaletrier_arme.py arme ../sprites/arbaletrier/tier_2/arbaletrier_figure_brute.png ../sprites/arbaletrier/tier_2/arbaletrier_figure.png`
  - **l'arbalète** remplace l'arc : les branches et la corde de l'arc effacées, le morceau de fût entre les poings gardé ; l'étrier, l'arc d'acier en travers, la corde bandée, la noix, le carreau aux plumes rouges et la crosse dessinés sur la grille de 4 pixels de la figure, derrière les poings. Elle est à l'horizontale, et non le nez vers le bas : les poings imposent l'angle ;
  - **l'insigne,** sorti en clé, redessiné en écusson de fer au trou de serrure ;
  - **le bas du carquois** raccourci : il se lisait comme un fourreau d'épée ;
  - **la prise,** demandée par le propriétaire au premier contrôle : la main droite de l'homme, côté arc, porte le fût par-dessous, l'autre reste posée dessus. Un premier essai retournait le poing peint : il se lisait encore comme un poing. La main est donc dessinée case par case, paume ouverte : quatre doigts aux ongles visibles, arrêtés à mi-hauteur du bois, le pouce par-dessus, et la manche qui descend derrière le fût ;
  - les taches de sang retirées des poings.
- **Le masque :** `python comfy_masque.py ../sprites/arbaletrier/tier_2/arbaletrier_figure.png ../sprites/arbaletrier/tier_2/arbaletrier_masque.png`, puis `python creature_arbaletrier_arme.py masque ../sprites/arbaletrier/tier_2/arbaletrier_figure.png ../sprites/arbaletrier/tier_2/arbaletrier_masque.png`, qui vide l'étrier.
- **La grille fine :** `python creature_grille.py ../sprites/arbaletrier/tier_2/arbaletrier_figure.png ../sprites/arbaletrier/tier_2/arbaletrier_masque.png ../sprites/arbaletrier/tier_2/arbaletrier.aseprite --taille-h 6 --taille-l 6`, puis `python creature_arbaletrier_arme.py centrer ../sprites/arbaletrier/tier_2/arbaletrier.aseprite` : l'arme déportait l'homme à droite, le canevas passe de 211 à 240 de large, centré sur les pieds. La créature fait 203 × 270, en 24 couleurs.
- **Le contrôle dans l'arc, le 21/12 :** l'arène du Donjon, deux Arbalétriers ensemble, puis un seul entre le Voleur et le Chevalier déchu, avec l'Orc, le Coffre mimique et le Paladin.
- **La repeinte entière, tour 3 :** `arbaletrier_figure.png` copiée en `.work/arbaletrier_base.png`, puis `python comfy_gen.py .work/arbaletrier "<prompt>" --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --guide base --pose 0 --edges 0 --depth 0 --denoise 0.5 --seed 411027,729159,863511 --nom arbaletrier_t3_d05`. Le prompt :

  > dark fantasy pixel art of a grim, menacing human prison guard crossbowman, a sturdy broad-shouldered middle-aged man with a hard weathered face, standing with his legs planted wide apart, facing the viewer, front view, holding a heavy medieval crossbow horizontally across his belly, the crossbow seen from the side, a long straight brown wooden stock, a curved pale steel bow mounted crosswise at the left end, a taut bowstring drawn back from both tips of the steel bow to the nut, one short bolt with dark red feathers, a small iron stirrup at the tip, his hand on the left supports the wooden stock from below with an open palm, fingertips in front of the wood and thumb resting on top, his hand on the right grips the stock from above, wearing a round iron kettle hat with a wide flat brim, his face visible under the brim, a worn dull mustard yellow quilted gambeson, patched and dirty, a small iron shield badge with a black keyhole on his chest, a brown leather belt with a steel buckle, a short quiver at his hip holding a few bolts with dark red feathers, grey sleeves, grey-brown trousers, worn brown leather boots, clean readable silhouette, moderate detail, simple shapes, simple shading, full body, nothing else in the image, isolated on a solid flat uniform medium grey background, no texture, muted colors, 16-bit, crisp pixels
