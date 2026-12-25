# Brief — Tentacule (tentacule, tier 2)

**État :** **En jeu depuis la vague 5 des biomes (`0.7.5`).** ✅ **livré le 25/12/2026**, graine 928519, à `H5` (135 × 240) ; design et taille retenus par le propriétaire

## 1. Identité

- **L'idée**, décidée le 24/12/2026 ([M93](../../../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md)) : il se soigne des PV qu'il prend au héros. Pour mémoire, ce brief ne décrit que le sprite.
- **Famille :** `tentacule`, la créature elle-même ; aucune autre forme. Créature nouvelle.
- **Tier et lieu :** tier 2, aux Abysses seules, sur [leur décor](../../../decors/abyss/arene/abyss_arene_autre_cote_brief.md) en noir et blanc, où les créatures sont seules en couleur (M101).
- **À ne pas confondre avec :** les tentacules gris du décor, plus sombres que lui ; l'[Œil errant](../../oeil_errant/tier_2/oeil_errant_brief.md), du même tier, à la chair prune et aux tentacules posés au sol.
- **Ce qu'il est :** un seul tentacule géant, sans gueule (le propriétaire, 25/12/2026). Écartés : une gueule de sangsue au bout, conseillée par l'agent ; un bouquet de tentacules plus fins.

## 2. Corps et pose

Validé par le propriétaire le 25/12/2026 :

- **Non humanoïde :** un seul tentacule, énorme à la base et effilé au bout, une rangée double de grosses ventouses sur sa face intérieure. Ni gueule, ni œil.
- **Orientation :** de trois quarts, les ventouses tournées vers le héros.
- **Geste :** dressé en S hors de l'eau, le bout recourbé vers l'avant, prêt à s'abattre et à s'enrouler. Ceux du décor sont enroulés sur eux-mêmes, au repos.
- **La base :** elle sort d'un anneau d'eau noire remuée, étroit, qui cache la coupe et fait partie du sprite.
- **Taille :** `H5`, 240 pixels, retenue dans l'arène par le propriétaire (25/12/2026) ; `H4` était proposée au brief. Plus haut que l'Œil errant et bien plus étroit.

## 3. Équipement

Validé par le propriétaire le 25/12/2026 :

- **Ni arme, ni bouclier, ni accessoire :** il frappe et serre avec son corps.
- **Ce qui en tient lieu :** un crochet de corne recourbé au centre de chaque grosse ventouse, comme chez certains calmars. Ils disent la morsure et le sang bu, sans gueule. Gros et peu nombreux, sur les ventouses du haut surtout.

## 4. Tenue, couleurs, style

Validé par le propriétaire le 25/12/2026 :

- **La peau :** vert-de-gris, froide et mate, marbrée de taches plus sombres ; nettement plus claire que les tentacules du décor.
- **La face intérieure et les ventouses :** rouge sang, gorgées, plus vives au centre.
- **Les crochets :** corne pâle.
- **L'eau à la base :** presque noire, à crêtes grises, comme la mer du décor.
- **À éviter :** le bleu vif, l'orange et le rose (la Méduse), l'ivoire en grande masse (l'Étoile tombée), le prune (l'Œil errant), le doré (la Stèle éveillée, la Roue d'yeux), du sang qui coule.

## Le prompt en cours

- **Prompt :** dark fantasy pixel art of a grim, menacing single giant sea monster tentacle, one lone tentacle and nothing else, no head and no body, rising vertically out of a small narrow ring of churning black water at its base, very thick and massive at the base and tapering to a thin pointed tip, its whole length bent in a tall S-shaped curve, the tip arched forward and curled like a striking snake about to slam down, three-quarter view with its inner side turned toward the viewer, a double row of large round swollen blood red suckers running along the inner side from base to tip, each large sucker with one curved pale horn hook in its center, cold matte verdigris green skin mottled with darker blotches, blood red inner side, clean readable silhouette, moderate detail, simple shapes, simple shading, the whole tentacle fully visible with empty space around it, nothing else in the image, isolated on a solid flat uniform grey background, no texture, 16-bit, crisp pixels
- **Exclusions :** chibi, cartoonish, highly detailed, intricate, cute, halloween, scenery, textured background, vignette, gradient background, octopus, several tentacles, mouth, eye, blood drips, gold. Z-Image les ignore.
- **Recette :** génération libre, Z-Image Turbo et elusarca à 0.8, fond gris ; six graines neuves au premier tour, en 1024 × 1536.

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 (25/12) | six graines neuves : 599053, 86595, 602273, 155575, 522176, 137428 | Le premier prompt | **599053**, retenue par le propriétaire, avec des crochets à ajouter | Le S dressé, le bout recourbé, les ventouses rouges et l'anneau d'eau sortent sur les six. **Les crochets de corne ne sortent sur aucune.** 599053 a une rangée de dents sous le bout ; 155575, un œil et un air d'oiseau ; 155575 et 522176, une seconde queue ; 137428, un morceau détaché ; 86595, des rochers à la base et un bout sans ventouses. 602273 est la plus propre |
| 2 (25/12) | 599053, ses crochets dessinés par le code, puis repeinte en img2img à 0.45 (131622, 851990, 928519) et à 0.6 (367522, 778966, 901216) | Dix-sept crochets de corne au centre des ventouses, celles du bas restant nues ; les petites dents du bout remplacées par trois ventouses à crochet ; la tache qui faisait un œil effacée ; le prompt dit « one long sharp curved pale horn claw growing out of the center of each sucker » | **928519**, retenue par le propriétaire | Les crochets et la pose tiennent sur les six. À 0.45, la peau garde ses veines rouges, et 928519 est la plus claire ; à 0.6, 778966 a une ligne de petits ronds rouges, 367522 des taches noires, 901216 une dernière ventouse abîmée |

## Après la génération

- **Les crochets :** dessinés par le code sur la 599053, au quart de la taille, puis repeints en img2img à 0.45. La 599053, l'esquisse et son script sont aux [archives](../../../archives/README.md).
- **Le détourage :** le masque BiRefNet, propre du premier coup ; l'anneau d'eau ramené à une ellipse nette, et le gris du fond resté entre ses vagues repeint en gris-bleu sombre.
- **Pas d'ombre :** l'anneau d'eau pose la créature.
- **L'anatomie :** un seul tentacule d'un seul tenant, dix-sept crochets ; rien à corriger.
- **La grille fine :** `python creature_grille.py ../sprites/tentacule/tier_2/tentacule_figure.png ../sprites/tentacule/tier_2/tentacule_masque.png ../sprites/tentacule/tier_2/tentacule.aseprite --taille-h 5 --sans-ombre`, 24 couleurs, 135 × 240. Essayées aussi : `H3`, 101 × 180, et `H4`, 118 × 210.
- **Le contrôle dans l'arc :** sur le décor des Abysses, avec l'Œil errant, l'Étoile tombée et le Paladin. L'écart de clarté avec le décor, à `H5`, est de 28, 28 et 24 sur 255, pour un seuil visé de 20.
