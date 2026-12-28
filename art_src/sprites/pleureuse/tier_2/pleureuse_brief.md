# Brief — La Pleureuse (pleureuse, tier 2)

**État :** **En jeu depuis la vague 6 des biomes (`0.7.6`).** sprite livré, design, teinte et taille validés par le propriétaire le 26/12/2026 ; sans calques séparés (étape 8 en option)

**Le style commun des cinq créatures du Vide** (l'encre, le regard en trou blanc, la flaque) est validé : il est écrit dans le [brief de la Ronce](../../ronce/tier_1/ronce_brief.md). Elle se génère au prompt seul, sans esquisse de départ.

## 1. Identité

Validé par le propriétaire le 26/12/2026 :

- **L'idée** ([M120](../../../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md)) : l'ombre de l'abbaye du Cimetière, décollée du sol. Ses pleurs affaiblissent. Pour mémoire, ce brief ne décrit que le sprite.
- **Famille :** `pleureuse`, la créature elle-même ; créature nouvelle, sans autre forme.
- **Tier et lieu :** tier 2, dans le Vide seul, sur [son décor](../../../decors/void/arene/void_arene_statues_brief.md).
- **À ne pas confondre avec :** l'Âme errante, un petit spectre blême qui flotte ; la Tentatrice, l'autre figure de femme.
- **Le signe de sa statue :** une rangée d'ogives au bas de la robe, comme des fenêtres d'abbaye. Le voile reste rond et lâche, jamais pointu, comme la capuche de l'[Âme errante](../../ame_errante/tier_1/ame_errante_brief.md). Écarté : une ouverture de voile en ogive.

## 2. Corps et pose

Validé par le propriétaire le 26/12/2026, sur trois esquisses posées dans l'arène ([page](../../../../docs/presentations/2026-12-26_creatures_vide/index.html)) :

- **Humanoïde,** une femme voilée, de face, la tête baissée ; deux yeux tombants, des larmes blanches.
- **La pose : à genoux,** effondrée, la robe étalée au sol, les deux mains en coupe sous ses larmes. Écartées : debout, mains en coupe ; debout, bras ballants.
- **La taille :** `H4`, 210 pixels, pour environ 270 de large, annoncée avec la pose et non contestée.

## 3. Équipement

Validé par le propriétaire le 26/12/2026 :

- **Ni arme, ni bouclier :** ses larmes en tiennent lieu.
- **Ce qu'elle tient :** ses larmes, qui s'amassent en flaque blanche dans ses mains en coupe et débordent sur la robe. Écarté : un chapelet.

## 4. Tenue, couleurs, style

Validé par le propriétaire le 26/12/2026 :

- **La tenue :** un long voile de deuil, rond et lâche, d'un seul tenant avec la robe ; des manches larges aux bords déchirés ; la rangée d'ogives au bas de la robe, étalée au sol.
- **Le visage :** noyé dans le noir du voile ; seuls s'y voient les deux yeux tombants et les larmes. Ni bouche, ni nez marqués.
- **Les mains :** maigres, aux longs doigts, sans chair ni os à nu.
- **Les couleurs :** un noir à peine bleu dans la masse ; les bleus de l'ombre de l'abbaye, `243c69` à `5180ae`, sur les seules arêtes éclairées, en haut à gauche. Le blanc du Vide (251, 250, 246) pour les yeux et les larmes, sans lueur. Aucune autre couleur. La teinte se reprend par le code (`creature_vide.py teinte pleureuse`).
- **Le pied :** la flaque déchirée, comme la Ronce.
- **À éviter :** la cagoule pointue, la Faucheuse, le spectre blanc de drap, la nonne ou la sainte de vitrail, la séduction, le mignon, la fumée, un halo.

## Le prompt en cours

Validé par le propriétaire le 26/12/2026.

> dark fantasy pixel art of a grim, menacing living shadow of a weeping mourner woman, kneeling collapsed on the ground, clean readable silhouette, moderate detail, simple shapes, simple shading, seen straight from the front, symmetrical, head bowed, a long loose mourning veil softly rounded over the top of her head and flowing into a wide robe spread out on the ground around her, wide sleeves with ragged torn edges, her face lost in pure black darkness under the veil with only two drooping blank white eyes and thin white streams of tears running down, two gaunt hands with long thin fingers cupped together in front of her chest holding a pool of white tears that spills down in white drops, a row of gothic pointed arches embroidered along the hem of the robe, her whole body almost pure black, deep navy blue light only along the upper left edges, no other color, full body, isolated on a solid flat uniform pale ochre background, no texture, 16-bit, crisp pixels

- **Exclusions,** pour mémoire (elles ne jouent pas sous Z-Image) : pointed hood, scythe, skull, halloween, cute, nun, stained glass, smoke, glow, halo, weapon.
- **La recette :** génération libre, Z-Image et elusarca à 0.8, sur une toile de 1280 × 1024 : elle est plus large que haute.
- **Tour 1 :** l'étalonnage, six images à graines neuves.

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 | 374183, 423171, 430092, 478988, 495114, 570681 | Étalonnage, prompt ci-dessus | **374183**, choisie par le propriétaire | Les six ont la pose, le voile rond et les larmes dans les mains. Ogives sur l'ourlet : 374183 et 423171 ; en socle : 495114 et 570681 ; absentes : 430092 et 478988. Un visage se devine sur 423171 et 570681. 374183 : mains couleur chair, que la teinte corrige |

## Après la génération

- **L'anatomie :** deux mains, bien attachées, sous les larmes ; rien à corriger.
- **La couleur, validée :** `creature_vide.py teinte pleureuse … --force 0.72`. Les grands plis de la figure sont plus clairs que ceux de la Ronce : sans `--force`, le corps sortait bleu et non encre. La teinte ramène aussi au bleu les mains, peintes couleur chair. `pleureuse_figure_brute.png` garde l'original.
- **Le masque :** BiRefNet, puis l'ombre peinte sous l'ourlet retirée.
- **La grille :** `creature_grille.py … --taille-h 4 --ombre-flaque --appui 34` : 277 × 210, 24 couleurs, canevas de 316 × 226. `--appui 34` fait de la flaque un ovale à plat sous toute la robe, dont les pans se posent plus haut que le milieu.
- **Le contrôle dans l'arène du Vide,** places 0 à 4 : écart de clarté de 219, 185, 199, 221 et 223 sur 255 ; le plus faible devant l'ombre bleue de l'abbaye.
- **Les écarts au brief, connus du propriétaire quand il a choisi l'image :** des bords ourlés plutôt que déchirés, des yeux droits plutôt que tombants.
