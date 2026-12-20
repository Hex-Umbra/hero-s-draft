# Brief — Le Fossoyeur (fossoyeur, boss)

**État :** **design retenu par le propriétaire le 20/12/2026** (version C, « rien à changer ») ; sprite fini le même jour, 398 × 439, 24 couleurs, une carte par calque

## 1. Identité

- **L'idée**, choisie le 19/12 ([M40](../../../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md)) : un géant voûté qui enterre les cartes du héros.
- **En combat :** une carte marquée de la main part dans la fosse si elle n'est pas jouée (M41, [la page du combat](../../../../docs/presentations/2026-12-19_fossoyeur_combat/index.html)).
- **Famille :** `fossoyeur`, sans autre forme. Le nom du dossier est de l'agent.
- **Lieu :** le Cimetière, au sommet de l'acte 2. **Un seul sprite,** sans image d'animation.

## 2. Corps et pose

Humanoïde, massif, voûté, de face. La tête basse, devant le torse. Une main sur la pelle plantée en terre, l'autre qui tient la lanterne.

## 3. Équipement

Une longue pelle, une lanterne à flamme orange, deux chaînes croisées sur le torse, un cercueil et une croix de pierre sur le dos. À ses pieds, un tas de terre d'où dépassent trois cartes.

## 4. Tenue, couleurs, style

Un manteau brun boueux, déchiré en bas ; une écharpe grise ; un haut-de-forme cabossé. La peau grise, les yeux comme deux braises.

## Le prompt en cours

- **Prompt :** dark fantasy pixel art of a grim, menacing undead gravedigger giant, one single massive hunched hulking figure seen from the front, head hanging low in front of its chest, pale dead grey face with a long nose and two small ember orange glowing eyes under a crumpled battered black top hat, a ragged grey scarf, a huge worn mud-brown coat torn at the hem, two rusty iron chains crossed over its chest, a wooden coffin and a broken stone grave cross strapped on its humped back, one bony hand gripping a long worn shovel planted in a mound of fresh dirt with three old paper cards sticking out of it, the other hand holding a small iron lantern with a faint orange flame hanging on a chain, dull browns and cold greys, clean readable silhouette, highly detailed, sharp angular shapes, rich shading, dark outline, full body, nothing else in the image, isolated on a solid flat uniform medium grey background, no texture, muted colors, 16-bit, crisp pixels
- **Exclusions :** halloween, cute, scenery, landscape, textured background, vignette, gradient background, chibi, multiple figures. Z-Image les ignore : elles restent pour mémoire.
- **L'image de départ** est `fossoyeur_esquisse.png`, dessinée par le code (`creature_boss.py fossoyeur`), qui donne la pose. La repeinte la suit à la lettre, fautes d'anatomie comprises : les mains et les pieds se vérifient sur l'esquisse.
- **Recette :** Z-Image Turbo et elusarca à 0.8, débruitage 0.65, graine 418203. Depuis `art_src/tools/`, l'esquisse copiée en `.work/fossoyeur_base.png` :
  `python comfy_gen.py .work/fossoyeur "<prompt>" --creature --guide base --pose 0 --edges 0 --depth 0 --denoise 0.65 --size 1152x1280 --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --seed 418203 --nom fossoyeur --exclure "<exclusions>"`

## Le journal des tours

| Tour | Variantes | Ce qui change | Retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 (19/12) | une | L'esquisse par le code | l'esquisse | Silhouette validée par le propriétaire, avec celles des deux autres |
| 2 (20/12) | quatre : débruitage 0.5 et 0.65, graines 418203 et 95617 | La repeinte de l'esquisse | **C** : 418203 à 0.65 | Retenue telle quelle |

Les versions montrées sont sur [la page des trois boss](../../../../docs/presentations/2026-12-19_boss_cimetiere/index.html).

## Après la génération

- **Les cartes, chacune sur son calque,** pour que la fosse en montre de zéro à trois. `fossoyeur_sans_cartes.png` est la figure, où la terre, la pelle et le manteau sont prolongés derrière elles par le code ; `fossoyeur_carte_1_masque.png` à `_3_` les découpent. Les trois calques posés redonnent la figure retenue.
- **Le masque :** `python comfy_masque.py ../sprites/fossoyeur/boss/fossoyeur_figure.png ../sprites/fossoyeur/boss/fossoyeur_masque.png`.
- **La grille fine :** `python creature_boss_sprite.py fossoyeur`, qui écrit le `.aseprite`. Hauteur 423. Cinq calques : Ombre, Créature (la fosse vide), Carte 1, Carte 2, Carte 3. Le corps, et non la pelle, est au milieu du canevas.
- **La tête, pour la carte du monde :** `fossoyeur_tete.png`, découpée du sprite : `python export_jeu.py ../sprites/fossoyeur/boss/fossoyeur.aseprite ../sprites/fossoyeur/boss/fossoyeur_tete.png --calques Créature --taille 398x439 --tete 110,80,280,250 --eclaircir 1.4`. La vague 2 l'exporte en `head.png`.
- **Le contrôle :** dans l'[abbaye](../../../decors/graveyard/arene/graveyard_arene_abbaye_brief.md), à la taille du jeu, le 20/12.
