# Brief — Méduse luisante (meduse_luisante, tier 1)

**État :** **En jeu depuis la vague 5 des biomes (`0.7.5`).** ✅ **livrée le 24/12/2026**, graine 657586, à `H3` (73 × 180) ; design et taille retenus par le propriétaire

## 1. Identité

- **L'idée**, décidée le 24/12/2026 ([M93](../../../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md)) : une méduse claire qui flotte au-dessus de la mer noire des Abysses.
- **Famille :** `meduse_luisante`, la créature elle-même ; aucune autre forme. Créature nouvelle.
- **Tier et lieu :** tier 1, aux Abysses seules. Elle se contrôle sur [leur décor](../../../decors/abyss/arene/abyss_arene_autre_cote_brief.md), en noir et blanc (M101).
- **En combat :** elle soigne l'ennemi le plus blessé ; seule, elle pique (M93). Pour mémoire, ce brief ne décrit que le sprite.

## 2. Corps et pose

**La référence du propriétaire** (24/12/2026), décrite en mots et non versée au dépôt : une méduse vue de face sur un fond noir ; une grande ombrelle en dôme, lisse et brillante ; dessous, trois ou quatre bras épais à volants, qui s'enroulent et descendent très bas ; quelques filaments très fins au bord de l'ombrelle.

- **Non humanoïde,** sans yeux ni visage.
- **Orientation :** de face, à hauteur d'yeux.
- **Geste :** elle flotte ; ses bras pendent, s'enroulent un peu et dérivent du même côté.
- **Ce qu'on change de la référence,** choix de l'agent : des bras plus courts, environ deux fois l'ombrelle, pour qu'elle reste grande à la taille du jeu ; peu de filaments, que la grille perdrait.
- **Taille :** `H3`, 180 pixels, bras compris (73 de large), choisie par le propriétaire sur trois tailles posées dans l'arène ; l'agent conseillait `H5`.

## 3. Équipement

Aucun. Les bras à volants en tiennent lieu.

## 4. Tenue, couleurs, style

- **Couleurs, celles de la référence :** l'ombrelle bleu cobalt au sommet, rose magenta au corps, orange au cœur ; les bras corail près de l'ombrelle, puis violets, puis bleus.
- **Le bout des bras reste clair,** bleu pervenche : l'indigo sombre de la référence se perdrait sur la mer noire. Choix de l'agent.
- **Opaque :** la brillance passe par un reflet net, jamais par la transparence.
- **À éviter :** un halo autour d'elle ; les étoiles et les points de lumière de la référence (M101). Si elle doit luire ou pulser, c'est au moteur.

## Le prompt en cours

- **Prompt :** dark fantasy pixel art of a single giant deep-sea jellyfish floating upright, a large smooth rounded dome bell with four long thick ruffled ribbon arms hanging from its center, clean simple readable silhouette, low detail, simple shapes, simple shading, seen straight from the front at the viewer's eye level, the bell at the top and the frilly arms hanging below it, twisting loosely around each other and drifting to the left, tapering to pointed tips, the arms about twice as long as the bell is tall, a few thin thread tentacles hanging from the scalloped rim of the bell, solid opaque glossy jelly, the bell cobalt blue along its top edge, vivid magenta pink on its body and warm orange at its heart just above the rim, one crisp pale highlight on the bell, the frilly arms coral pink near the bell turning violet and then bright periwinkle blue at their tips, no face, no eyes, full body, nothing else in the image, isolated on a solid flat uniform grey background, no texture, 16-bit, crisp pixels
- **Exclusions :** celles de base du workflow, que Z-Image ignore.
- **Recette :** génération libre, Z-Image Turbo et elusarca à 0.8, 1024 × 1536, fond gris.

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 (24/12) | six graines neuves : 239996, 490552, 657586, 768248, 50505, 921953 | Le premier prompt | **657586**, retenue par le propriétaire | La pose, l'ombrelle et les couleurs de la référence sortent sur les six, sans visage ni étoiles. **Les volants des bras ne sortent sur aucune** : des rubans lisses, en aplats. 490552 a des traits blancs parasites, 657586 des bras décousus, 768248 un léger halo |

## Après la génération

- **L'anatomie :** bras et filaments d'un seul tenant, rien à corriger. Trois parasites retirés de la figure et du masque par le code, au ton du fond : un filament perlé rose à droite, dans (634, 466)-(655, 556), un point blanc, dans (570, 810)-(584, 829), une miette orange, dans (460, 764)-(479, 781).
- **Le masque :** BiRefNet sur la figure brute, propre du premier coup, puis les trois mêmes retraits.
- **La grille fine :** `python creature_grille.py ../sprites/meduse_luisante/tier_1/meduse_luisante_figure.png ../sprites/meduse_luisante/tier_1/meduse_luisante_masque.png .work/meduse_h3.aseprite --taille-h 3 --sans-ombre`, 24 couleurs, 73 × 180. Essayées aussi : `H4`, 86 × 210, et `H5`, 98 × 240.
- **L'ombre, refaite après la grille :** détachée, la créature flotte 20 pixels au-dessus, comme l'Âme errante ; une ellipse de 9 pixels de haut, large de 60 % de la créature, couleur (14, 8, 26), écrite par `ecrire()` de `creature_code.py`. Canevas de 83 × 218, la créature posée en (5, 5) ; l'ombre va de (19, 201) à (63, 209). La couleur la plus sombre de la palette, un violet vif, faisait une flaque.
- **Le contrôle dans l'arc :** sur le décor des Abysses, avec la Liche mineure, l'Élémentaire de foudre et le Paladin. L'écart de clarté avec le décor, à `H4`, est de 55 à 70 sur 255.
- **Laissé tel quel :** les aplats, plus simples que la matière de ses voisines, et les bras sans volants. Une repeinte a été proposée ; le propriétaire a retenu la figure telle quelle.
