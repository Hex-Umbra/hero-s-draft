# Vague 2 — `0.7.2` — le Cimetière

> Fiche de vague du [chantier des biomes](README.md). Les décisions M et les choix A sont ceux du [cadrage](../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), §3 et §4. Écrite le 18/12/2026 ; **à compléter quand la répartition des créatures et les trois boss seront cadrés**.

**Poids** : à fixer au triage. Les boss décideront : un mécanisme de boss nouveau rend le lot lourd.

**Première vague de biome, elle sert de modèle aux trois suivantes** : ce qu'elle fixe une fois (la marche pour ajouter un biome, la forme de sa fiche complétée) ne se rediscute pas aux vagues 3 à 5.

## Ce qu'elle livre

- **Le Cimetière, à la deuxième place de la boucle** (M1) : son dossier sous `assets/data/locations/`, son nom, son décor de combat. Au-delà de la première boucle, il sort à n'importe quelle place (M4, M21).
- **Ses créatures** (M20) : les ennemis existants qui lui reviennent, et les nouveaux qui lui manquent.
- **Ses trois boss** (M5), au sommet de l'acte 2.
- **Les premiers vrais mélanges** : la part tirée dans tous les biomes (M18) et le repli sur un autre biome (M19) se voient pour la première fois.

## Prérequis — avant l'ouverture

1. **La vague 1 close.**
2. **La répartition des créatures décidée** par le propriétaire (O7) : la liste du Cimetière, et ce que la Forêt garde.
3. **Le cadrage de chacun de ses trois boss** (M5) : combat, phases, titre, valeurs de départ, calculées sur les formules de la vague 1.
4. **Tous les sprites** : ceux des créatures nouvelles, ceux des trois boss et de leurs petits s'ils en ont, **les ombres** et **une tête par boss** pour la carte.
5. **Le décor de combat** : ✅ [l'arène du cimetière](../../../art_src/decors/graveyard/arene/graveyard_arene_brief.md), validée le 28/11. C'est cette version qui va en jeu, pas celle de `combat/` : la Forêt du jeu est elle aussi une arène (B116). Elle reste à exporter dans `assets/`.

| Art du Cimetière | État |
|:---|:---|
| Décor | ✅ validé, à exporter |
| Créatures nouvelles | liste à écrire au cadrage (prérequis 2) |
| Boss 1, 2 et 3 | à cadrer |

## Les questions que la vague tranche

**O7, pour le Cimetière.** Elle se traite **avant** l'ouverture, en session de cadrage. Pour l'aider :

- **Les tiers dont ce biome a besoin.** À sa place de la première boucle (niveau 2), les combats tirent 75 % de tier 1 et 25 % de tier 2, et l'élite les tiers 2 et 3. Dans les boucles suivantes, il peut tomber à n'importe quelle place et demander tous les tiers. Aucun n'est obligatoire (M19), mais un tier manquant fait venir des créatures d'ailleurs.
- **Une piste de l'agent, non décidée**, d'après les noms :

| Tier | Ennemis existants qui iraient au Cimetière |
|:---:|:---|
| 1 | Corbeau charognard, Rat |
| 2 | Squelette, Zombie enragé, Voleur des cryptes |
| 3 | Squelette faucheuse, Nécromancien novice |
| 4 | Chevalier spectral, Docteur de la peste |
| 5 | Cavalier de la mort, Liche mineure |

**Ce que la piste montre** : le Cimetière est déjà fourni aux tiers 2 à 5, et pauvre au tier 1, celui qu'il tire trois fois sur quatre à l'acte 2. C'est là qu'une ou deux créatures nouvelles compteraient le plus.

## Le fichier de lot doit fixer

1. **La répartition**, en donnée : la liste de biomes de chaque ennemi déplacé ou partagé (A10).
2. **Les créatures nouvelles** : valeurs, intentions et textes, en français et en anglais.
3. **Les trois boss**, d'après leurs cadrages, et les mécanismes qu'ils demandent, s'ils n'existent pas.
4. **Ce que le joueur lit du changement de lieu** : rien d'autre que le décor, un nom sur la carte, ou une annonce au début de l'acte. Sur maquette ; la réponse vaut pour tous les biomes.
5. **Les écrans sans décor propre** (repos, boutique, événement) : ils gardent leur fond d'aujourd'hui, ou suivent le lieu.
6. **Les cas de test en jeu** : arriver à l'acte 2, puis en boucle 2, sans jouer dix actes.

## Pièges

- **Un lieu sans boss fait échouer le chargement.** Le dossier, le décor, les trois boss et les références doivent entrer ensemble : pas de commit intermédiaire où le Cimetière existe sans boss.
- **Un dossier neuf non déclaré disparaît du build sans bruit** : `dart run tool/sync_assets.dart` après chaque dossier de lieu ou d'ennemi.
- **La Forêt s'appauvrit.** Elle joue seule l'acte 1, tout en tier 1, et tient encore les places 3 à 5, qui demandent les tiers 1 à 4. Lui retirer trop tôt ses créatures des tiers 2 à 4 remplirait ses actes de créatures du Cimetière, par le repli de M19.
- **Les familles liées par l'invocation** : le Rat alpha appelle des Rats, le Nécromancien novice un Squelette. Séparer un invocateur et son invoqué entre deux biomes reste possible, puisqu'un invoqué n'est pas tiré, mais se verrait.
- **Le Squelette existe en deux rangs, l'Araignée et les Slimes ont un boss en Forêt** : déplacer une famille coupe parfois un lien avec un boss déjà en jeu.
- **La part tirée partout (M18) vaut 0 % en première boucle.** Pour la voir, il faut atteindre l'acte 6.

### Ce que l'essai d'un second biome a montré

À la fin de la vague 1, un Cimetière d'essai (trois espèces, un boss copié) a été ajouté dans une copie jetable, **sans toucher au code**. La marche qui en sort :

1. **Le dossier** `assets/data/locations/graveyard/`, avec `location.json` (`name_fr`, `name_en`) et `combat.png`.
2. **Retirer `graveyard` de `loop.pending`**, dans `assets/data/encounters.json` : le laisser quand le dossier existe est une faute de chargement.
3. **`locations`** dans l'`enemy.json` de chaque créature déplacée ou partagée ; `"boss": "graveyard"` pour les trois boss, qui n'écrivent pas `locations`.
4. `dart run tool/sync_assets.dart`.

- **Un lieu sans aucune créature ordinaire se charge sans rien dire** : M19 fait venir toutes les autres d'ailleurs. À compter à la main.
- **Trois espèces ne suffisent pas** : à l'acte 9, tombé sur le Cimetière d'essai, 45 % des ennemis de combat venaient du lieu, et aucun à l'élite. C'est l'argument à donner à la répartition (O7).
- **Les tests à relever**, qui comptent ou nomment les ennemis livrés : `real_bundle_load_test`, `audio_catalogue_test`, `enemy_phase_data_test`, `enemy_intent_test`, et `flame_image_prefix_test` dès les nouveaux sprites.

## À arbitrer

La répartition et les trois boss ont leur réponse avant l'ouverture. Reste le point 4 ci-dessus, visible, à poser sur maquette.

## Ne pas absorber

Aucune créature ni aucun boss d'un autre biome ; aucune variante du Cimetière (M4 les remet à plus tard) ; aucun affixe (P-14) ; aucun nouveau réglage de la difficulté, hors de ce que le test du propriétaire demande sur les créatures de la vague.

## Tâches à risque

Les boss, selon leurs cadrages ; la bascule d'un acte à l'autre quand le lieu change vraiment, reprise de partie comprise.

## Pour `memory-bank-sync`

Un ADR si un boss apporte un mécanisme ; les fiches du bestiaire et des boss ; l'état du Cimetière au README du chantier, §5.

## Ce que le joueur voit

Battre le boss de la Forêt mène ailleurs : un cimetière de nuit, ses morts et ses charognards, et trois nouveaux adversaires au bout de la carte.
