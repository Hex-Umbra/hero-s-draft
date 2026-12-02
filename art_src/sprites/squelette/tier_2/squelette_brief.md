# Brief — Squelette (squelette, tier 2)

**État :** **livré le 02/12/2026 sur les index** — le propriétaire a repris le Squelette depuis sa figure retenue (la v2 de la graine 758126, ternie), sans régénérer ; design et taille validés à l'étape 7, au centre de l'arc, entre le Zombie et le Voleur, sur la forêt, le donjon et le cimetière, **à `H7`** : `squelette.aseprite` à 183 × 316, la créature 175 × 300. Le sprite à 270 pixels du 29/11/2026 est aux archives, `archives/sprites/squelette/tier_2/2026-12-02_hauteur_270/`.

**État précédent, du 30/11 au 02/12/2026 :** **non livré depuis le 30/11/2026** (décision du propriétaire, à l'ouverture des sprites de la vague 4) : le sprite est antérieur aux index des tailles (`art_src/docs/tailles/`), et tous les ennemis y repassent. Sa reprise se tranche avec sa vague : la grille fine rejouée à une taille des index, ou une génération neuve. **Le 02/12/2026, le propriétaire choisit la reprise depuis la figure, sans régénérer** : étapes 6 et 7 rejouées à `H6` et à `H7`, montrées au propriétaire. La version d'avant, la variante v2 de la graine 758126, validée à 270 pixels le 29/11/2026, est en jeu depuis la vague 3 bis et reste en place jusque-là.

**État précédent, jusqu'au 30/11/2026 :** en cours — **brief validé par le propriétaire le 29/11/2026** ; figure retenue : la variante v2 de la graine 758126 (tour 2), sa rouille ternie par le code (terne 2). Étapes 4 à 6 faites. **Livré sur la grille fine ×1, design et taille validés par le propriétaire le 29/11/2026** (étape 7, au centre de l'arc, sur la forêt, le donjon et le cimetière), tel quel, à 270 pixels. Reste, si le propriétaire le veut : les calques (étape 8) et la retouche à la main (étape 9). Le Squelette est refait sur la nouvelle recette (B94 : Z-Image Turbo, LoRA elusarca à 0.8, grille fine ×1), prérequis de la mise en scène de la vague 3 (B100). L'ancien sprite, en 128 × 192 de l'ancienne chaîne (SDXL sous guide OpenPose, graine 853114), est aux archives avec ses fichiers, `archives/sprites/squelette/tier_2/2026-11-29_ancienne_chaine/` ; le jeu affiche encore son export, `assets/data/enemies/squelette/sprite.png`, jusqu'à la mise en scène.

## 1. Identité

- **Famille :** `squelette` : `art_src/sprites/squelette/tier_2/`.
- **Nom de la forme :** `squelette`.
- **Tier :** 2 (`enemy.json`, B52).
- **Lignée :** la Faucheuse (`squelette/tier_3/`) est la forme de tier 3 de la famille ; elle reste sur l'ancienne chaîne et sera redessinée avec son tier. **Aucun de ses traits ne s'impose au nouveau Squelette**, puisque rien de l'ancien n'est gardé : c'est lui qui fixera, cette fois, ce que la Faucheuse reprendra.
- **Biome :** forêt, le seul lieu du jeu (B74) ; le contrôle se fait sur les trois décors de combat (étape 7).
- **L'ancien Squelette :** **rien n'en est gardé** (décision du propriétaire du 29/11/2026). Ni son design (le pourpoint et le pantalon de cuir), ni son équipement (le bâton à lanières, l'écu rond clouté), ni ses couleurs (l'ivoire ombré de bleu ardoise) ne s'imposent : c'est une créature neuve.

**Résumé :** un squelette de tier 2, entièrement neuf, première forme de sa famille sur la nouvelle recette, dans la forêt.

## 2. Corps et pose

- **Humanoïde :** oui. Il sort d'abord en génération libre ; le guide OpenPose ne se trace que si la pose voulue ne sort pas.
- **Orientation :** de face, tourné vers le joueur.
- **Geste :** **prêt au combat** (le propriétaire, 29/11/2026) : en garde, un appui large, le buste un peu penché vers le joueur. Ce que tient chaque main se fixe au bloc 3, avec l'équipement.
- **Hauteur à l'écran :** **270 pixels de 1080p** (`--hauteur 270` à l'étape 6), à peu près celle du héros (268) ; elle se juge dans l'arc (étape 7).
- **Morphologie :** laissée au générateur : un squelette se décrit par son nom (workflow, bloc 2).

**Résumé :** un squelette humanoïde de face, en garde, prêt au combat, de la taille du héros.

## 3. Équipement

- **Arme :** **une épée rouillée, dans la main droite** (le propriétaire, 29/11/2026) ; de face, la main droite du personnage est à gauche de l'image. Tenue en garde, devant lui, comme le veut le geste du bloc 2. Une figure de face se retourne en miroir si l'épée sort dans l'autre main.
- **Bouclier :** **un bouclier rond, au bras gauche** ; sa taille se règle par le guide s'il en faut un, jamais par un adjectif.
- **Accessoires :** **pas de casque**. Le reste se fixe avec la tenue (bloc 4).
- **État et facture :** l'épée rouillée ; le bouclier est laissé au générateur, sans facture imposée.

**Résumé :** l'épée rouillée à la main droite, en garde, le bouclier rond au bras gauche, la tête nue.

## 4. Tenue, couleurs, style

- **Tenue :** **des haillons déchirés** (le propriétaire, 29/11/2026). Leur couleur, proposée par l'agent : un brun gris terne, écrit avec la tenue, jamais dans la phrase de palette. Mots à éviter : « tunic » (un moine) et « leather » (un soldat), relevés sur l'ancien Squelette ; « warrior » apporterait le costume du guerrier, une armure.
- **Couleurs :** **les os ivoire.** Les accents : la rouille de l'épée. Les orbites restent vides, sans lueur, faute d'autre demande.
- **À ne pas être :** **ni Halloween, ni chibi.** Sous Z-Image, le négatif ne joue pas : ces refus passent par « dark fantasy » et « grim, menacing » dans le prompt ; les exclusions restent écrites pour le journal et un repli sur SDXL.

**Résumé :** des os ivoire sous des haillons déchirés d'un brun gris terne, une épée rouillée pour seul accent, rien de festif ni de mignon.

## Le prompt en cours

**Validé avec le brief le 29/11/2026.** En génération libre, sous Z-Image Turbo et elusarca :

`python comfy_gen.py squelette_t1 "<prompt>" --libre --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --graines 6 --exclure "<exclusions>"`

**Le prompt :**

> dark fantasy pixel art of a grim, menacing (undead skeleton holding a rusty sword in its right hand:1.4), (round shield strapped to its left forearm:1.2), (clean readable silhouette:1.2), (moderate detail:1.2), simple shapes, simple shading, front view, facing the viewer, battle-ready guard stance, wide stance, leaning slightly forward toward the viewer, bare skull, torn tattered dull brown-grey rags, full body, isolated on a solid flat uniform medium grey background, no texture, old ivory bones with warm grey shading and deep umber brown shadows, 16-bit, crisp pixels

**Les exclusions :**

> halloween, cute, scenery, landscape, ground details, parchment, paper texture, grunge, textured background, vignette, gradient background, stains, chibi, cartoonish, highly detailed, intricate, armor, helmet, cape, cloak, robe, hood, tunic, multiple weapons, extra blades, glowing eyes

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 | 6 graines neuves : 489080, 548567, 758126, 204653, 167574, 538388 | Premier tour, le prompt du brief en génération libre (Z-Image, elusarca 0.8, 1024 × 1536) | **758126** | Retenue par le propriétaire (29/11/2026). Six squelettes de face, l'épée dans la main droite et le bouclier rond au bras gauche sur les six ; le fond gris tient. La rouille ne se lit presque pas (des taches sur la lame de 758126 seulement) ; les haillons sortent gris foncé, avec un col en cape ; 489080 et 167574 tiennent une arme si longue qu'elle se lit en lance ; 538388 a des ombres brun-rouge dans les côtes, comme de la chair ; une ombre peinte au sol sur les six |
| 2 | 3 prompts sur 758126 (`squelette_t2_v1` à `v3`) | La rouille seule, en trois tournures : « a rust-pitted sword with an orange-brown corroded blade » (v1), « a heavily rusted sword …, the blade covered in orange rust and flaking corrosion » (v2), « an old corroded iron sword …, patches of bright orange-brown rust along the blade » (v3) | **v2** | Retenue par le propriétaire (29/11/2026), la rouille à ternir, « plus vers le marron plutôt que orange ». La graine garde sa créature sur les trois : le crâne, les côtes, le pagne, le bouclier et la garde ne bougent pas. La rouille vient sur les trois, orange : v1 en piqûres noires et orange, la garde dorée comme du laiton ; v2 sur toute la lame et la garde, la plus rouillée ; v3 en grandes taches orange vif sur une lame grise au tranchant blanc, la garde rouillée, des genouillères sombres et un reflet bleu sur les tibias, comme sur v1. Sous Z-Image, les pondérations sont retirées du prompt par `comfy_gen.py` : la rouille n'est venue qu'en l'écrivant en phrase |
| 2 bis | v2 ternie par le code, sur une copie, à trois forces (`.work/comfy/squelette_t2_v2_terne1` à `3`) | Sans générer : dans la boîte de l'épée, la main exclue, chaque pixel orange (teinte de 0 à 35°, saturation au-dessus de 0.4) glisse vers un brun à 22°, sa saturation et sa clarté baissées (×0.62 et ×0.85, ×0.48 et ×0.74, ×0.36 et ×0.64), en fondu sur les tons à peine orange ; 9 182 pixels | **terne 2** | Retenue par le propriétaire (29/11/2026) : la v2 brute devient `squelette_figure_brute.png`, terne 2 `squelette_figure.png` ; la figure du tour 1 est aux archives, `archives/sprites/squelette/tier_2/2026-11-29_figure_tour_1/`. Terne 1 : une rouille brun saumon, encore nette ; terne 2 : un brun terne, qui se lit encore à la taille du sprite ; terne 3 : presque un gris brun, la rouille s'efface à la taille du sprite. Quelques points jaunes restent près de la pointe |

## Après la génération

- **La rouille (avant l'étape 4) :** ternie par le code sur la v2 brute, dans la boîte de l'épée (x de 40 à 330, y de 60 à 880 sur la figure de 1024 × 1536), la main exclue (x de 160 à 290, y de 632 à 735) : chaque pixel de teinte 0 à 35°, de saturation au-dessus de 0.4 et de clarté au-dessus de 0.2 glisse de 60 % vers 22°, sa saturation ×0.48 et sa clarté ×0.74, en fondu de 0.4 à 0.55 de saturation. 9 182 pixels. Le résultat est `squelette_figure.png`.
- **Les corrections d'anatomie (étape 4) :** aucune. Un crâne, deux bras, deux jambes et deux pieds, une épée, un bouclier ; les tibias ont leurs deux os.
- **Le masque (étape 5) :** `python comfy_masque.py ../sprites/squelette/tier_2/squelette_figure.png ../sprites/squelette/tier_2/squelette_masque.png`, BiRefNet ; propre, l'ombre peinte retirée, rien à effacer de la figure avant lui.
- **La grille fine (étape 6) :** `python creature_grille.py ../sprites/squelette/tier_2/squelette_figure.png ../sprites/squelette/tier_2/squelette_masque.png ../sprites/squelette/tier_2/squelette.aseprite --hauteur 270` : 166 × 286, la créature 158 × 270, 24 couleurs, 10 pixels en trait d'un pixel de large ; calques Ombre (posée par le code) et Créature.
- **Le contrôle dans l'arc (étape 7) :** `python creature_arc.py .work/squelette_arc 0=../sprites/slimes/tier_1/slime.aseprite 1=../sprites/gobelin/tier_1/gobelin.aseprite 2=../sprites/squelette/tier_2/squelette.aseprite 3=../sprites/kobold/tier_1/kobold.aseprite --heros .work/heros_paladin_lisse.png`, le Squelette au centre de l'arc. La silhouette se lit sur les trois décors ; sur le donjon et le cimetière, les haillons et le bouclier se fondent un peu dans le fond sombre, les os portent la forme. Ses 270 pixels comprennent l'épée levée : du crâne aux pieds, il fait environ 230 pixels, maigre et en garde basse, et paraît plus petit que le Gobelin, le Kobold et le héros. **Validé tel quel par le propriétaire (29/11/2026)**, sans agrandissement.
- **La reprise sur les index (02/12/2026) :** le propriétaire la fait **depuis la figure retenue, sans régénérer** (étapes 6 et 7 rejouées). En essai dans `.work/` : `python creature_grille.py ../sprites/squelette/tier_2/squelette_figure.png ../sprites/squelette/tier_2/squelette_masque.png .work/squelette_h6.aseprite --taille-h 6` : 166 × 286, la créature 158 × 270, 10 pixels en trait d'un pixel, la même qu'au 29/11 ; puis `--taille-h 7` (`.work/squelette_h7.aseprite`) : 183 × 316, la créature 175 × 300, 9 pixels en trait d'un pixel. Le contrôle, au centre de l'arc, avec les voisins du tier 2 : `python creature_arc.py .work/squelette_h<N>_arc 0=../sprites/golem/tier_2/golem.aseprite 1=../sprites/zombie/tier_2/zombie.aseprite 2=.work/squelette_h<N>.aseprite 3=../sprites/voleur/tier_2/voleur.aseprite 4=.work/harpie_h4.aseprite --heros .work/heros_paladin.png`.
- **La validation (étape 7), le 02/12/2026 :** le propriétaire valide le design et la taille **à `H7`** : `.work/squelette_h7.aseprite` est copié en `squelette.aseprite`. La commande : `python creature_grille.py ../sprites/squelette/tier_2/squelette_figure.png ../sprites/squelette/tier_2/squelette_masque.png ../sprites/squelette/tier_2/squelette.aseprite --taille-h 7`, la hauteur décide. Le jeu affiche encore l'ancien export, `assets/data/enemies/squelette/sprite.png`, jusqu'à la vague qui le remplace.
