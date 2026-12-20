# Brief — Les pins au matin (Forêt, combat)

**État :** validé par le propriétaire le 19/12/2026 ; en jeu depuis la vague 2 des biomes (20/12/2026). Idée choisie par le propriétaire le 19/12/2026 parmi quatre, plan puis décor validés le même jour

Le nouveau décor de combat de la Forêt, dessiné entièrement par le code ([méthode](../../../docs/workflow_decor.md)). Il remplace en jeu l'[arène des pins](forest_arene_brief.md) du 28/11, peinte par ComfyUI : c'est `assets/data/locations/forest/combat.png`. [La page du décor](../../../../docs/presentations/2026-12-19_decor_foret/index.html) montre les idées et le plan.

## 1. Identité

Une clairière dans une forêt de pins, le matin. C'est la forêt d'aujourd'hui, avec plus de profondeur et une vraie lumière : au premier regard, de grands pins roux et des flaques de soleil sur la mousse.

## 2. L'écran et son interface

- **Le soleil éclaire l'arc** : une grande flaque sous les ennemis, une autre autour du héros. Les créatures sombres et la Mage s'y détachent.
- **L'ombre cadre la scène** : les côtés et le premier plan restent sombres et calmes, là où l'interface se pose.
- **Rien ne se dresse dans la clairière** : le script refuse un objet sur la place des ennemis ou du héros.

## 3. Les plans et les objets

Du fond vers l'avant : le ciel ; trois rangs de troncs lointains ; le sol ; la lisière de buissons ; l'herbe ; six pins au fond ; leurs rameaux, en haut ; une pierre ; un tronc couché et moussu, à gauche ; deux pins de côté ; deux pierres ; deux gros pins au cadre ; sept fougères.

**La lumière** vient du fond à gauche, entre les troncs. Elle est calculée : l'ombre des pins et du tronc couché tombe vers le joueur, à droite.

## 4. Couleurs et style

Des verts profonds tirant vers le bleu à l'ombre, des verts dorés au soleil, l'écorce rousse, un fond pâle et doré derrière les arbres. À ne pas confondre avec l'abbaye du Cimetière : ici, le jour et des couleurs chaudes.

## La lisibilité

L'écart de clarté entre chaque créature et le décor autour d'elle, sur 255 (`decor_lisibilite.py`) :

| Décor | Araignée | Loup | Ogre | Gobelin | Golem | Harpie | Slime de givre |
|:---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| La Forêt, en jeu | 44 | 50 | 40 | 18 | 25 | 26 | 112 |
| La maquette de l'idée | 66 | 47 | 63 | 29 | 44 | 18 | 95 |
| Le plan | 87 | 81 | 73 | 42 | 35 | 38 | 84 |
| **Le décor** | 87 | 78 | 68 | 47 | 38 | 38 | 85 |

## Le journal des tours

| Tour | Ce qui change | Retenu | Pourquoi |
|:---|:---|:---|:---|
| 1 | Quatre idées en maquette, sous le même combat : le soleil couchant, la cascade, les pins au matin, le grand arbre | les pins au matin | Choix du propriétaire |
| 2 | Le plan : deux grandes flaques de soleil au lieu de taches éparses, de vrais rameaux, les pins de côté et du cadre mieux vus, un tronc couché | validé | La Harpie se perdait, et les taches chargeaient le sol |
| 3 | Le décor : 29 calques, 73 couleurs. Chaque objet porte son ombre dans son calque ; des aiguilles mortes au pied des pins, de l'herbe au pied des objets, des champignons sur le tronc couché, une troisième pierre | à corriger | Corrigé au passage : des brins éclairés dans l'ombre, un éclat de soleil isolé au premier plan |
| 4 | Retouches du propriétaire : le bord des ombres est net, sans pixels dispersés ; les arbres sont de vrais pins, avec des étages de branches garnies, jusqu'aux rangs lointains. 29 calques, 76 couleurs | **validé** | « Il y a trop de pixels qui se dispersent sur les côtés de l'ombre principale » ; « on va en faire des pins, donc rajouter plus de feuillage » |

## Les fichiers

| Fichier | Rôle |
|:---|:---|
| `forest_arene_matin_detail.aseprite` | Le décor, un calque par objet : le livrable |
| `forest_arene_matin.png` | Son rendu à plat, 640 × 360 |
| `forest_arene_matin_plan.png` | Le plan validé, 640 × 360 |

Depuis `art_src/tools/` : `python decor_foret_pins.py ../decors/forest/arene/forest_arene_matin.png --aseprite ../decors/forest/arene/forest_arene_matin_detail.aseprite`
