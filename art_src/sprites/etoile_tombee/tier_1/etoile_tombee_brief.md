# Brief — Étoile tombée (etoile_tombee, tier 1)

**État :** **En jeu depuis la vague 5 des biomes (`0.7.5`).** ✅ **livrée le 24/12/2026**, graine 459207, à `H1` (122 × 120) ; design et taille retenus par le propriétaire

## 1. Identité

- **L'idée**, décidée le 24/12/2026 ([M93](../../../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md)) : une petite créature claire, dont la riposte peut rendre le héros Vulnérable. Pour mémoire, ce brief ne décrit que le sprite.
- **Famille :** `etoile_tombee`, la créature elle-même ; aucune autre forme. Créature nouvelle.
- **Tier et lieu :** tier 1, aux Abysses seules, sur [leur décor](../../../decors/abyss/arene/abyss_arene_autre_cote_brief.md) en noir et blanc.
- **Ce qu'elle est :** un astre mort, un éclat de roche pâle et fissuré, tombé dans la mer noire, une dernière lueur au cœur (le propriétaire, 24/12/2026). Écartée : une étoile de mer des tréfonds, conseillée par l'agent.
- **Deux écueils :** ramener l'idée d'espace, que le décor a quittée (M101) ; se confondre avec les stèles grises du décor, et plus tard avec la Stèle éveillée.

## 2. Corps et pose

Validé par le propriétaire le 24/12/2026 :

- **Non humanoïde :** une masse de roche anguleuse en étoile, cinq pointes épaisses (l'une devait être cassée net ; la figure retenue les a entières) ; de grandes fissures partent d'un cœur creusé. Ni yeux ni visage.
- **Orientation :** de face.
- **Geste :** échouée de biais, en appui sur deux pointes, comme elle est tombée.
- **D'un seul tenant :** aucun éclat détaché autour d'elle.
- **Taille :** `H1`, 120 pixels, aussi large que haute, choisie par le propriétaire dans l'arène, à côté de la Méduse ; le brief disait `H2`.

## 3. Équipement

Validé par le propriétaire le 24/12/2026 :

- **Ni arme, ni bouclier, ni accessoire :** la question ne s'applique pas à une roche.
- **Ce qui en tient lieu :** de courts cristaux tranchants, serrés au bord du cœur et dans la cassure de la pointe. Ils disent la riposte : on se coupe en la frappant.

## 4. Tenue, couleurs, style

Validé par le propriétaire le 24/12/2026 :

- **La roche :** ivoire, chaude et mate, aux ombres brun-violet. Les stèles du décor sont grises et froides.
- **Les cristaux :** rouge sombre, au tranchant plus clair.
- **Le cœur :** une braise rouge orangé qui s'éteint, au fond du creux seulement ; les fissures restent sombres.
- **À éviter :** le doré (la Stèle éveillée et la Roue d'yeux), le bleu et le rose (la Méduse), un halo, des flammes, une queue de comète, un visage, une étoile lisse de dessin animé.

## Le prompt en cours

- **Prompt :** dark fantasy pixel art of a dead fallen star, a heavy jagged boulder of pale ivory rock shaped like a rough five-pointed star, clean simple readable silhouette, low detail, sharp angular shapes, simple shading, seen straight from the front, the whole star tilted to one side and resting on the ground on its two lower points, its five thick blunt points uneven and chipped, the upper right point snapped off in a flat broken stump, deep dark cracks running from a hollow broken open in the middle of the rock, a few large short dark red crystals with sharp edges crowded around the rim of the hollow and growing out of the broken stump, a small dull orange-red ember deep inside the hollow, the only light, the rock itself cold and unlit, matte warm ivory stone with dusky brown-violet shadows, one single solid piece, nothing else in the image, isolated on a solid flat uniform grey background, no texture, 16-bit, crisp pixels
- **Exclusions :** halloween, cute, scenery, landscape, ground details, textured background, vignette, gradient background, stains, highly detailed, intricate, chibi, face, eyes, halo, comet tail, flames, gold. Z-Image les ignore.
- **Recette :** génération libre, Z-Image Turbo et elusarca à 0.8, fond gris ; six graines neuves au premier tour. Une toile carrée, 1280 × 1280, comme le Fondeur : l'étoile est aussi large que haute.

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 (24/12) | six graines neuves : 656643, 494282, 241453, 969129, 459207, 697338 | Le premier prompt | **459207**, retenue par le propriétaire | La roche ivoire, le creux, la braise et l'appui sur deux pointes sortent sur les six. **La pointe cassée ne sort sur aucune :** cinq pointes entières et régulières, une étoile trop propre. Les cristaux sont petits, au creux des bras. 697338 a des éclats détachés ; 969129 en a des violets |

## Après la génération

- **L'anatomie :** cinq pointes, toutes entières ; rien à corriger.
- **Le masque :** `python comfy_masque.py`, propre du premier coup. Il retire seul l'ombre peinte et le léger halo.
- **La grille fine :** `python creature_grille.py ../sprites/etoile_tombee/tier_1/etoile_tombee_figure.png ../sprites/etoile_tombee/tier_1/etoile_tombee_masque.png ../sprites/etoile_tombee/tier_1/etoile_tombee.aseprite --taille-h 1 --ombre-corps --appui 20`, 24 couleurs, 122 × 120 : les deux pointes d'appui ne sont pas à la même hauteur. Essayées aussi : à `H2`, 152 × 150 ; à `H3`, 183 × 180.
- **Le contrôle dans l'arc :** sur le décor des Abysses, avec la Méduse luisante, l'Élémentaire de foudre et le Paladin. L'écart de clarté avec le décor, à `H2`, est de 78 à 97 sur 255.
