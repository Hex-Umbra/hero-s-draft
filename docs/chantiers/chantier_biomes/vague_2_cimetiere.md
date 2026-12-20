# Vague 2 — `0.7.2` — le Cimetière

> Fiche de vague du [chantier des biomes](README.md). Les décisions M et les choix A sont ceux du [cadrage](../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), §3 et §4. Écrite le 18/12/2026 ; complétée le 19/12 par la répartition des créatures (M37 à M39) et, le 20/12, par ses trois boss (M40 à M44), leurs sprites compris.

**Poids** : à fixer au triage. Les boss décideront : un mécanisme de boss nouveau rend le lot lourd.

**Première vague de biome, elle sert de modèle aux trois suivantes** : ce qu'elle fixe une fois (la marche pour ajouter un biome, la forme de sa fiche complétée) ne se rediscute pas aux vagues 3 à 5.

## Ce qu'elle livre

- **Le Cimetière, à la deuxième place de la boucle** (M1) : son dossier sous `assets/data/locations/`, son nom, son décor de combat. Au-delà de la première boucle, il sort à n'importe quelle place (M4, M21).
- **Ses créatures** (M20) : les ennemis existants qui lui reviennent, et les nouveaux qui lui manquent.
- **Ses trois boss** (M5), au sommet de l'acte 2.
- **Le nouveau décor de la Forêt**, [les pins au matin](../../../art_src/decors/forest/arene/forest_arene_matin_brief.md), validé le 19/12 : le propriétaire veut qu'il entre en jeu avec le Cimetière. Il remplace `assets/data/locations/forest/combat.png`.
- **Les premiers vrais mélanges** : la part tirée dans tous les biomes (M18) et le repli sur un autre biome (M19) se voient pour la première fois.

## Prérequis — avant l'ouverture

1. **La vague 1 close.**
2. ✅ **La répartition des créatures**, décidée par le propriétaire le 19/12 (M37 à M39), [ci-dessous](#les-créatures-décidées-le-1912-o7).
3. ✅ **Le cadrage de chacun de ses trois boss** (M5), choisis le 19/12 (M40) — le Fossoyeur, le Sonneur de glas, le Roi exhumé : combat, phases, titre, valeurs de départ, calculées sur les formules de la vague 1. Règles décidées (M41 à M43) ; cycles, cas limites et valeurs acceptés le 20/12 (M44).
4. ✅ **Tous les sprites**, validés le 19 et le 20/12 : ceux des créatures nouvelles, ceux des trois boss et de leurs petits s'ils en ont, **les ombres** et **une tête par boss** pour la carte.
5. ✅ **Le décor de combat, refait** et retenu le 19/12 : le propriétaire l'a demandé le 19/12. L'[arène du 28/11](../../../art_src/decors/graveyard/arene/graveyard_arene_brief.md) ne va plus en jeu, et celle de `combat/` non plus. Le nouveau décor est une arène, comme celui de la Forêt (B116), selon [`workflow_decor.md`](../../../art_src/docs/workflow_decor.md) ; il se valide avec les créatures du lieu posées dessus, le Corbeau compris.

| Art du Cimetière | État |
|:---|:---|
| Décor | l'[abbaye en ruine](../../../art_src/decors/graveyard/arene/graveyard_arene_abbaye_brief.md), ✅ dessinée par le code et retenue (19/12), préférée à celle de Fable 5.2 et à une reprise au sol plus clair |
| Main rampante (tier 1) | ✅ sprite et ombre [retenus par le propriétaire](../../../art_src/sprites/main_rampante/tier_1/main_rampante_brief.md) (19/12) |
| Âme errante (tier 1) | ✅ sprite et ombre [retenus par le propriétaire](../../../art_src/sprites/ame_errante/tier_1/ame_errante_brief.md) (19/12) |
| Crâne mordeur (tier 1) | ✅ sprite et ombre [retenus par le propriétaire](../../../art_src/sprites/crane_mordeur/tier_1/crane_mordeur_brief.md) (19/12) |
| Fossoyeur, Sonneur de glas, Roi exhumé | [la page](../../presentations/2026-12-19_boss_cimetiere/index.html) ; sprites finis le 20/12, avec les ombres et les têtes : [Fossoyeur](../../../art_src/sprites/fossoyeur/boss/fossoyeur_brief.md) et [Sonneur de glas](../../../art_src/sprites/sonneur_glas/boss/sonneur_glas_brief.md) retenus, [Roi exhumé](../../../art_src/sprites/roi_exhume/boss/roi_exhume_brief.md) retenu aussi, avec ses pieds refaits et ses trois os ; combats cadrés : [celui du Fossoyeur](../../presentations/2026-12-19_fossoyeur_combat/index.html) est posé, M41 ; [celui du Sonneur](../../presentations/2026-12-19_sonneur_combat/index.html), aussi, M42 ; [celui du Roi](../../presentations/2026-12-19_roi_combat/index.html), aussi, M43) |

## Les créatures, décidées le 19/12 (O7)

Décisions [M37 à M39](../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md) ; les sprites côte à côte, les écrans de combat et les mesures sont sur [la page de la répartition](../../presentations/2026-12-19_cimetiere_repartition/index.html).

| Tier | Au Cimetière seul | Partagées avec la Forêt | Nouvelles (M38) | La Forêt seule |
|:---:|:---|:---|:---|:---|
| 1 | Corbeau charognard | Rat | Main rampante, Âme errante, Crâne mordeur | Araignée venimeuse, Gobelin, Kobold éclaireur, Slime, Slime de braise, Slime de givre, Slime d'orage |
| 2 | Squelette, Zombie enragé | Voleur des cryptes | — | Golem d'argile, Harpie, Loup des ombres, Rat alpha |
| 3 | Squelette faucheuse, Nécromancien novice | Gargouille animée | — | Chevalier déchu, Ogre bourrin, Orc Furieux, Sorcière des marais |
| 4 | Chevalier spectral, Docteur de la peste | — | — | Chaman orc, Élémentaires de feu, de foudre et de givre |
| 5 | Cavalier de la mort, Liche mineure | — | — | Bourreau, Démon enchaîné, Golem moine |

**Pourquoi trois créatures sont partagées** :

- **Le Rat** : le Rat alpha, qui reste en Forêt, l'appelle.
- **Le Voleur des cryptes** : l'élite de l'acte 1 est toujours de tier 2 (M28). Avec lui, la Forêt y a quatre adversaires ; sans lui, trois.
- **La Gargouille animée** : à l'acte 2, il n'y a qu'une place par combat, et le Nécromancien en demande deux. Sans elle, l'élite de tier 3 y serait toujours la Faucheuse.

### Les créatures nouvelles à dessiner

Trois sprites et leurs ombres, par `/workflow-creature`, une créature à la fois. Les valeurs se calculent au fichier de lot, sur les formules de la vague 1.

| Créature | L'idée | Son rôle en combat | Les effets, déjà en jeu |
|:---|:---|:---|:---|
| **Main rampante** | Une main coupée, pâle, qui avance sur ses doigts au ras du sol | Affaiblir : le héros frappe moins fort. La famille du Squelette, au tier 1 | un coup, puis la Faiblesse |
| **Âme errante** | Un petit spectre blême qui flotte | Passer l'Armure : se protéger ne suffit pas. Elle annonce le Chevalier spectral | un coup perçant (`pierce`) |
| **Crâne mordeur** | Un crâne qui claque des dents | Frapper deux fois par tour, de peu. Proche du Loup des ombres, en plus petit | un coup double (`hits`) |

**Le Corbeau se lit mal sur l'arène du 28/11**, sombre sur sombre : le propriétaire garde son sprite tel quel, et c'est le nouveau décor qui doit le laisser lire. Les créatures nouvelles se valident sur le nouveau décor (`creature_arc.py --decor`).

### Ce que donne cette répartition

Mesuré le 19/12 sur le vrai tirage du jeu, par un banc jetable : 20 000 combats et 4 000 élites par acte.

| Acte joué au Cimetière | Ennemis du lieu, au combat | Ennemis du lieu, à l'élite | Espèces du lieu possibles, combat / élite |
|:---|:---:|:---:|:---:|
| 2 | 100 % | 100 % | 8 / 5 |
| 6 à 10 (boucle 2) | 94 % | 94 % | de 11 à 15 / de 4 à 8 |

- **En boucle 2, 100 % est impossible** : 10 % du tirage se fait dans tous les biomes (M18).
- **À l'acte 2, aucune créature ne dépasse 15 % des combats.** Sans créature nouvelle, le Rat et le Corbeau en faisaient 38 % chacun. 23 % des ennemis de ces combats vivent aussi en Forêt.
- **La Forêt ne puise nulle part ailleurs en première boucle** : 100 % de ses ennemis sont à elle aux actes 1, 3, 4 et 5 ; 96 à 97 % en boucle 2.

## Le fichier de lot doit fixer

1. **La répartition de M37**, en donnée : la liste de biomes de chaque ennemi déplacé ou partagé (A10).
2. **Les trois créatures nouvelles** (M38) : valeurs, intentions et textes, en français et en anglais.
3. **Les trois boss**, d'après leurs cadrages, et les mécanismes qu'ils demandent, s'ils n'existent pas.
4. **Ce que le joueur lit du changement de lieu** : rien d'autre que le décor, un nom sur la carte, ou une annonce au début de l'acte. Sur maquette ; la réponse vaut pour tous les biomes.
5. **Les écrans sans décor propre** (repos, boutique, événement) : ils gardent leur fond d'aujourd'hui, ou suivent le lieu.
6. **Les cas de test en jeu** : le nouveau décor de la Forêt dès l'acte 1, puis arriver à l'acte 2, puis en boucle 2, sans jouer dix actes.

## Pièges

- **Un lieu sans boss fait échouer le chargement.** Le dossier, le décor, les trois boss et les références doivent entrer ensemble : pas de commit intermédiaire où le Cimetière existe sans boss.
- **Un dossier neuf non déclaré disparaît du build sans bruit** : `dart run tool/sync_assets.dart` après chaque dossier de lieu ou d'ennemi.
- **La Forêt s'appauvrit.** Elle joue seule l'acte 1, tout en tier 1, et tient encore les places 3 à 5, qui demandent les tiers 1 à 4. M37 lui en laisse assez à chaque tier ; les vagues 3 et 4 doivent tenir M39, au moins trois par tier.
- **Les familles liées par l'invocation** : le Rat alpha appelle des Rats, le Nécromancien novice un Squelette. M37 garde chaque invocateur dans un lieu où vit son invoqué.
- **Le Squelette existe à deux tiers, l'Araignée et les Slimes ont un boss en Forêt** : déplacer une famille coupe parfois un lien avec un boss déjà en jeu.
- **La part tirée partout (M18) vaut 0 % en première boucle.** Pour la voir, il faut atteindre l'acte 6.

### Ce que l'essai d'un second biome a montré

À la fin de la vague 1, un Cimetière d'essai (trois espèces, un boss copié) a été ajouté dans une copie jetable, **sans toucher au code**. La marche qui en sort :

1. **Le dossier** `assets/data/locations/graveyard/`, avec `location.json` (`name_fr`, `name_en`) et `combat.png`.
2. **Retirer `graveyard` de `loop.pending`**, dans `assets/data/encounters.json` : le laisser quand le dossier existe est une faute de chargement.
3. **`locations`** dans l'`enemy.json` de chaque créature déplacée ou partagée ; `"boss": "graveyard"` pour les trois boss, qui n'écrivent pas `locations`.
4. `dart run tool/sync_assets.dart`.

- **Un lieu sans aucune créature ordinaire se charge sans rien dire** : M19 fait venir toutes les autres d'ailleurs. À compter à la main.
- **Trois espèces ne suffisent pas** : à l'acte 9, tombé sur le Cimetière d'essai, 45 % des ennemis de combat venaient du lieu, et aucun à l'élite. La répartition de M37 y répond : 94 % au combat comme à l'élite.
- **Les tests à relever**, qui comptent ou nomment les ennemis livrés : `real_bundle_load_test`, `audio_catalogue_test`, `enemy_phase_data_test`, `enemy_intent_test`, et `flame_image_prefix_test` dès les nouveaux sprites.

## À arbitrer

La répartition a sa réponse ; les trois boss ont la leur (M40 à M44). Le point 4 a la sienne le 20/12 (M45) : le nom dans le titre de la carte, et une annonce à l'ouverture de l'acte.

## Ne pas absorber

Aucune créature ni aucun boss d'un autre biome ; de la Forêt, son décor seulement ; aucune variante du Cimetière (M4 les remet à plus tard) ; aucun affixe (P-14) ; aucun nouveau réglage de la difficulté, hors de ce que le test du propriétaire demande sur les créatures de la vague.

## Tâches à risque

Les boss, selon leurs cadrages ; la bascule d'un acte à l'autre quand le lieu change vraiment, reprise de partie comprise.

## Pour `memory-bank-sync`

Un ADR si un boss apporte un mécanisme ; les fiches du bestiaire et des boss ; l'état du Cimetière au README du chantier, §5.

## Ce que le joueur voit

La Forêt a un nouveau décor, une pinède au matin. Battre le boss de la Forêt mène ailleurs : un cimetière de nuit, ses morts et ses charognards, et trois nouveaux adversaires au bout de la carte.
