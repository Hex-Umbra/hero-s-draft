# Brief — Cimetière, l'abbaye en ruine, arène de combat

**État :** **version dessinée par le code retenue par le propriétaire le 19/12/2026** (`art_src/tools/decor_abbaye.py`, tour 4), préférée à la même abbaye par Fable 5.2, puis à sa propre reprise au sol plus clair (tour 5) : il en préfère le contraste de lumière

Le décor de combat du Cimetière pour la vague 2 des biomes (`0.7.2`), en 640 × 360 (B74), en couleurs peintes (B80), d'abord par la [méthode des arènes](../../../docs/workflow_decor_comfyui.md#les-décors-darène-de-combat), puis entièrement par le code. Il prend la suite de l'[arène du 28/11](graveyard_arene_brief.md), que le propriétaire a demandé de repenser entièrement le 19/12. Il a **un calque par objet**, vingt-cinq en tout.

## 1. Identité

- **Le lieu et l'écran :** le cimetière (`graveyard`), le combat.
- **Ce qu'on comprend au premier regard :** les morts enterrés dans une abbaye sans toit, la nuit ; la lune, derrière la rosace, la dessine sur les dalles.
- **D'où vient le sujet :** quatre lieux proposés en maquette le 19/12, sur [la page du décor](../../../../docs/presentations/2026-12-19_decor_cimetiere/index.html) : la colline aux croix (recommandée), l'abbaye en ruine, la cité des morts, l'arbre aux lanternes. **Le propriétaire a choisi l'abbaye.**

## 2. L'écran et son interface

Le plan suit la caméra du gabarit de perspective (`decor_gabarit.py`) : l'horizon à y = 60 sur la grille, le point de fuite au centre, les pieds du héros en y = 313 (940 en 1080p, B109).

- **Le sol est libre et plat** dans toute la zone des pieds et à la place du héros. Le script refuse un objet du décor qui empiète dessus.
- **La rosace se projette sous l'ennemi du centre** : il se tient dans sa lumière. Au-delà de l'ombre du mur, le sol est éclairé jusqu'au joueur.
- **La rosace du mur passe presque entière sous la barre du haut.**

## 3. Les plans et les objets

Du plus lointain au plus proche : le ciel et la lune ; la façade, sa rosace, son portail et ses baies brisées, prises par le lierre ; un rang de stèles et de croix celtes au pied du mur ; quatre piliers rompus, deux de chaque côté ; aux coins du premier plan, une stèle, une croix celte et des pierres tombées. La lumière vient de la lune, derrière le mur.

## 4. Couleurs et style

Des bleus nuit, des gris ardoise, un sol vert-de-gris clair, l'ivoire de la lune, le vert éteint du lierre. Pas de brume. **Le sol est clair exprès** : il doit laisser lire le Corbeau, la Faucheuse et le Voleur, que le sol sombre de l'arène du 28/11 avalait.

**À ne pas retrouver :** le Donjon, qui est une salle fermée et noire ; ici le ciel est ouvert, l'herbe et le lierre reprennent la pierre, et les tombes sont partout.

L'écart de clarté, sur 255, entre le bord de chaque créature et le décor juste à côté, mesuré zone par zone :

| Décor | Corbeau | Voleur | Faucheuse | Squelette | Zombie | Rat |
|:---|:---:|:---:|:---:|:---:|:---:|:---:|
| Arène du 28/11 | 17 | 30 | 34 | 28 | 19 | 10 |
| La Forêt, en jeu | 36 | 43 | 36 | 22 | 25 | 33 |
| **L'abbaye retenue, au tour 4** | 91 | 49 | 47 | 28 | 51 | 90 |
| La même par Fable 5.2 | 115 | 77 | 73 | 36 | 80 | 116 |
| La reprise au sol clair, au tour 5 | 105 | 52 | 54 | 31 | 64 | 101 |

Les trois créatures nouvelles, sur l'abbaye retenue : Main rampante 50, Âme errante 43, Crâne mordeur 45 ; dans la Forêt, 48, 62 et 48. Mesuré par `decor_lisibilite.py`, sans leurs ombres.

## Le prompt en cours

> dark fantasy pixel art of a ruined roofless abbey used as a graveyard, on a clear moonlit night, an empty scene with no people, no creatures, no skeletons and no animals. At the back stands the broken stone facade of the abbey, with a large round rose window high in the middle, a pointed gothic doorway below it and crumbling gothic arches on both sides, dark ivy climbing the walls. A bright pale full moon shines right behind the rose window. The moonlight falls through the rose window and draws its round pattern on the ground in the middle. The floor is wide, flat and open, made of large pale worn flagstones with grass and moss growing between them, brightly lit by the moon. Broken stone columns stand on the far left and right, old tombstones and celtic crosses stand along the walls and in the near corners. Open deep blue night sky with thin clouds, without fog or mist. Cold palette of deep navy blue, slate blue and pale verdigris green, with old ivory moonlight, 16-bit, crisp pixels, highly detailed

**Les réglages prévus :** Z-Image Turbo, le LoRA `elusarca-pixel-art.safetensors` à 0.8, un débruitage de 0.8, 1280 × 720, le plan comme image de départ, sans carte de profondeur ni de contours, quatre graines. Le plan porte déjà ses dalles et son herbe : il se passe de `decor_plan_theme.py`.

## Le journal des tours

| Tour | Ce qui change | Retenu | Pourquoi |
|:---|:---|:---|:---|
| 1 | Le plan, à 0.8 ; graines 116910, 500697, 326401, 494482 | aucun | De belles images, mais le mur descend : son pied passe de y = 268 sur le plan à environ 355, et l'ennemi du centre (pieds en y = 353) se retrouve collé à la façade |
| 2 | Les mêmes graines à 0.7 | 116910, à reprendre | Seule 326401 remet le mur à sa place, mais la rosace au sol y devient un disque uni. 116910 est la plus belle, avec son mur encore trop bas |
| 3 | L'image 116910 du tour 2, sa façade remontée par le code (pied de y = 366 à 296, le sol étiré jusqu'à elle), comme image de départ ; graines 116910 et 727272, à 0.5 et 0.6 | aucun | Le mur est à sa place, et l'ennemi du centre se tient dans la lumière de la rosace |
| 4 | Aucune génération : `python decor_abbaye.py <decor.png> --aseprite <decor.aseprite>`, 640 × 360, 25 calques, 53 couleurs | **retenu** | La composition d'origine est gardée, la lumière est calculée, chaque objet a son calque |
| Comparaison | La même abbaye, depuis le même plan, par Fable 5.2 (effort élevé), sans voir celle du tour 4 | non | Le propriétaire garde celle d'Opus 5.5, plus riche en matière, et en fait reprendre deux points : la rosace au sol et la clarté des dalles |
| 5 | Le même script : la rosace au sol a un moyeu, un anneau et huit rayons fins, des bords nets, aucune herbe dedans ; au clair de lune, les dalles sont plus claires et plus égales, et les fissures plus pâles. Seuls les calques Sol et Herbes changent | non | Les six créatures du jeu se détachent mieux, mais le sol clair affaiblit le contraste entre la lune et l'ombre. **Le propriétaire revient au tour 4** pour ce contraste |

## Les fichiers

| Fichier | Rôle |
|:---|:---|
| `graveyard_arene_abbaye_detail.aseprite`, `graveyard_arene_abbaye.png` | Le décor retenu, et son rendu à plat : `python decor_abbaye.py ../decors/graveyard/arene/graveyard_arene_abbaye.png --aseprite ../decors/graveyard/arene/graveyard_arene_abbaye_detail.aseprite` |
| [`archives/…/2026-12-19_sol_clair/`](../../../archives/decors/graveyard/arene/2026-12-19_sol_clair/), [`…/2026-12-19_essai_fable_5_2/`](../../../archives/decors/graveyard/arene/2026-12-19_essai_fable_5_2/) | Le tour 5 et l'abbaye de Fable 5.2, chacun avec son script |
| `graveyard_arene_abbaye_plan.png` | Le plan, 1280 × 720, l'image de départ de la génération : `python decor_graveyard_abbaye.py ../decors/graveyard/arene/graveyard_arene_abbaye_plan.png` |
