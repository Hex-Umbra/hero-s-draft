# Brief — Le Roi exhumé (roi_exhume, boss)

**État :** **design retenu par le propriétaire le 20/12/2026** (version C), puis ses pieds, refaits à sa demande, et ses trois os, validés le même jour ; sprite fini, 360 × 477, 24 couleurs

## 1. Identité

- **L'idée**, choisie le 19/12 ([M40](../../../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md)) : un roi mort qu'il faut tuer deux fois.
- **En combat :** à 0 PV, il tombe en trois os : le crâne, l'épée, les côtes. Chaque os brisé lui manque s'il se relève (M43, [la page du combat](../../../../docs/presentations/2026-12-19_roi_combat/index.html)).
- **Famille :** `roi_exhume`, sans autre forme. Le nom du dossier est de l'agent.
- **Lieu :** le Cimetière, au sommet de l'acte 2. **Un seul sprite,** sans image d'animation.

## 2. Corps et pose

Un grand squelette, debout, de face, les deux mains posées sur le pommeau de l'épée plantée devant lui. Des pieds de squelette : la cheville, le talon, cinq orteils articulés.

## 3. Équipement

Une longue épée rouillée et ébréchée, sa garde et son pommeau en os.

## 4. Tenue, couleurs, style

Un suaire gris déchiré, porté en cape ; une haute couronne d'or rouillé ; une bande de tissu pourpre à la taille. Deux points cyan au fond des orbites, la même lueur dans les côtes.

## Le prompt en cours

- **Prompt :** dark fantasy pixel art of a grim, menacing exhumed skeleton king, one single tall skeleton standing seen from the front, a cracked yellowed skull with two small pale cyan glowing points in its hollow eye sockets, a tall tarnished rusty gold crown with broken points, a torn grey burial shroud worn as a heavy cape over its shoulders and falling to the ground, a bare bony rib cage with a faint cold cyan glow inside, both skeletal hands resting on the pommel of a long chipped rusty broken sword planted point down in front of it, a strip of faded purple cloth at its waist, bare bony legs and feet, old yellowed bone and cold greys, clean readable silhouette, highly detailed, sharp angular shapes, rich shading, dark outline, full body, nothing else in the image, isolated on a solid flat uniform medium grey background, no texture, muted colors, 16-bit, crisp pixels
- **Exclusions :** halloween, cute, scenery, landscape, textured background, vignette, gradient background, chibi, multiple figures. Z-Image les ignore : elles restent pour mémoire.
- **L'image de départ** est `roi_exhume_esquisse.png`, dessinée par le code (`creature_boss.py roi`), qui donne la pose. La repeinte la suit à la lettre, fautes d'anatomie comprises : les mains et les pieds se vérifient sur l'esquisse.
- **Recette :** Z-Image Turbo et elusarca à 0.8, débruitage 0.65, graine 418203. Depuis `art_src/tools/`, l'esquisse copiée en `.work/roi_exhume_base.png` :
  `python comfy_gen.py .work/roi_exhume "<prompt>" --creature --guide base --pose 0 --edges 0 --depth 0 --denoise 0.65 --size 1024x1376 --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --seed 418203 --nom roi_exhume --exclure "<exclusions>"`

## Le journal des tours

| Tour | Variantes | Ce qui change | Retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 (19/12) | une | L'esquisse par le code | l'esquisse | Silhouette validée par le propriétaire, avec celles des deux autres |
| 2 (20/12) | quatre : débruitage 0.5 et 0.65, graines 418203 et 95617 | La repeinte de l'esquisse | **C** : 418203 à 0.65, sauf les pieds | Le propriétaire : les pieds n'en sont pas, l'esquisse n'en avait pas |
| 3 (20/12) | quatre : débruitage 0.45 et 0.6, mêmes graines | Des pieds dessinés os par os dans l'esquisse | les pieds de 95617 à 0.6 | Greffés sur C ; le reste de C n'a pas changé |

Les versions montrées sont sur [la page des trois boss](../../../../docs/presentations/2026-12-19_boss_cimetiere/index.html).

## Après la génération

- **La greffe :** `roi_exhume_figure.png` est la version C (`_figure_brute.png`) avec les pieds du tour 3, et le bas du suaire refait derrière eux.
- **Les trois os :** `roi_exhume_os_figure.png`. Le crâne est celui de la figure ; les côtes et l'épée, prises du même dessin en volume, ont été repeintes (débruitage 0.5, graine 418203, et 0.62, graine 418203).
- **Le masque :** `python comfy_masque.py ../sprites/roi_exhume/boss/roi_exhume_figure.png ../sprites/roi_exhume/boss/roi_exhume_masque.png`.
- **La grille fine :** `python creature_boss_sprite.py roi_exhume`, qui écrit le `.aseprite`. Hauteur 461. Il écrit aussi `roi_exhume_os.aseprite`, un os par calque (Crâne, Côtes, Épée), à l'échelle et sur la palette du Roi, son ombre juste dessous (Ombre Crâne, Ombre Côtes, Ombre Épée).
- **La tête, pour la carte du monde :** `roi_exhume_tete.png`, découpée du sprite : `python export_jeu.py ../sprites/roi_exhume/boss/roi_exhume.aseprite ../sprites/roi_exhume/boss/roi_exhume_tete.png --calques Créature --taille 360x477 --tete 90,2,262,174`. La vague 2 l'exporte en `head.png`.
- **Le contrôle :** dans l'[abbaye](../../../decors/graveyard/arene/graveyard_arene_abbaye_brief.md), à la taille du jeu, le 20/12.
