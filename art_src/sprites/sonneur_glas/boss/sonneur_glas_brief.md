# Brief — Le Sonneur de glas (sonneur_glas, boss)

**État :** **design retenu par le propriétaire le 20/12/2026** (la pose « Le marteau ») ; sprite fini le même jour, 528 × 465, 24 couleurs

## 1. Identité

- **L'idée**, choisie le 19/12 ([M40](../../../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md)) : un moine mort et aveugle qui compte les cartes jouées.
- **En combat :** chaque carte jouée fait tinter la cloche ; au dernier coup, le glas s'abat aussitôt (M42, [la page du combat](../../../../docs/presentations/2026-12-19_sonneur_combat/index.html)).
- **Famille :** `sonneur_glas`, sans autre forme. Le nom du dossier est de l'agent.
- **Lieu :** le Cimetière, au sommet de l'acte 2. **Un seul sprite,** sans image d'animation.

## 2. Corps et pose

Humanoïde, grand, maigre, de face. Un bras lève le marteau, l'autre tient la cloche à bout de bras, par sa chaîne. Les doigts se ferment vraiment sur le manche et sur la poignée.

## 3. Équipement

Un lourd marteau de fer, une grande cloche de bronze fêlée, trois clochettes à la ceinture.

## 4. Tenue, couleurs, style

Une robe de bure brune et déchirée, une ceinture de corde, un bandeau qui couvre les deux yeux, la bouche ouverte. Le bronze porte du vert-de-gris.

## Le prompt en cours

- **Prompt :** dark fantasy pixel art of a grim, menacing dead blind monk bell ringer, one single tall gaunt hooded figure seen from the front, a pale corpse face, a ragged cloth bandage fully covering both eyes, its mouth hanging open in a silent scream, a long worn torn grey-brown monk robe with heavy folds and a frayed hem, a thick knotted rope belt, one fist raising a heavy iron sledgehammer with a wooden handle, the other fist holding up a huge cracked bronze church bell stained with green verdigris by a short iron chain, two small tarnished bells, dull browns, old bronze and cold greys, clean readable silhouette, highly detailed, sharp angular shapes, rich shading, dark outline, full body, nothing else in the image, isolated on a solid flat uniform medium grey background, no texture, muted colors, 16-bit, crisp pixels
- **Exclusions :** halloween, cute, scenery, landscape, textured background, vignette, gradient background, chibi, multiple figures. Z-Image les ignore : elles restent pour mémoire.
- **L'image de départ** est `sonneur_glas_esquisse.png`, dessinée par le code (`creature_boss.py sonneur`), qui donne la pose. La repeinte la suit à la lettre, fautes d'anatomie comprises : les mains et les pieds se vérifient sur l'esquisse.
- **Recette :** Z-Image Turbo et elusarca à 0.8, débruitage 0.65, graine 95617. Depuis `art_src/tools/`, l'esquisse copiée en `.work/sonneur_glas_base.png` :
  `python comfy_gen.py .work/sonneur_glas "<prompt>" --creature --guide base --pose 0 --edges 0 --depth 0 --denoise 0.65 --size 1536x1232 --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --seed 95617 --nom sonneur_glas --exclure "<exclusions>"`

## Le journal des tours

| Tour | Variantes | Ce qui change | Retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 (19/12) | une | L'esquisse par le code | l'esquisse | Silhouette validée par le propriétaire, avec celles des deux autres |
| 2 (20/12) | quatre : débruitage 0.5 et 0.65, graines 418203 et 95617 | La repeinte de l'esquisse, la cloche pendue à un joug | aucune | Le propriétaire : les mains ne tiennent pas la poutre |
| 3 (20/12) | quatre poses : le joug mieux tenu, les bras pendants, la perche, le marteau ; deux graines chacune | Des mains fermées, dessinées doigt par doigt | **le marteau** : 95617 à 0.65 | Choisi par le propriétaire |

Les versions montrées sont sur [la page des trois boss](../../../../docs/presentations/2026-12-19_boss_cimetiere/index.html).

## Après la génération

- **Une retouche :** une fêlure en angle droit, à gauche de la cloche, effacée avec les couleurs voisines. La fêlure en zigzag, au milieu, reste. `sonneur_glas_figure_brute.png` garde l'image d'avant.
- **Le masque :** `python comfy_masque.py ../sprites/sonneur_glas/boss/sonneur_glas_figure.png ../sprites/sonneur_glas/boss/sonneur_glas_masque.png`.
- **La grille fine :** `python creature_boss_sprite.py sonneur_glas`, qui écrit le `.aseprite`. Hauteur 449. Le corps du moine est au milieu du canevas ; une seconde ombre, plus légère, tombe sous la cloche qui pend.
- **La tête, pour la carte du monde :** `sonneur_glas_tete.png`, découpée du sprite : `python export_jeu.py ../sprites/sonneur_glas/boss/sonneur_glas.aseprite ../sprites/sonneur_glas/boss/sonneur_glas_tete.png --calques Créature --taille 528x465 --tete 186,4,352,170 --eclaircir 1.25`. La vague 2 l'exporte en `head.png`.
- **La cloche, pour le combat :** `python creature_sonneur_cloche.py ../../assets/data/enemies/sonneur_glas/sprite.png ../../assets/data/enemies/sonneur_glas` découpe le sprite exporté en `sprite_swing.png` (la cloche, que le jeu balance) et `sprite_still.png` (le corps). Un Sonneur retouché se réexporte avec sa tête **et** sa cloche.
- **Le contrôle :** dans l'[abbaye](../../../decors/graveyard/arene/graveyard_arene_abbaye_brief.md), à la taille du jeu, le 20/12.
