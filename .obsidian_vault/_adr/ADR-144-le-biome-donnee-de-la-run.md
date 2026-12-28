---
description: The biome as run data (P-12, biomes wave 1; M1, M2, M4, M21, M31; A1, A4, A9, A10; K1) — RunState and the save carry the order of the current loop and the act's biome as that order names it, missing biomes included; one function, BiomeRules.locationOf, turns a biome into the location that plays it, the forest standing in for biomes not made yet; opening an act writes order, biome, act and map at once, its bosses asked of the registry for that location, never of the providers; a location is a folder with a location.json (name_fr, name_en) and its PNGs, several are allowed; every ordinary enemy lists its locations; encounters.json "loop" holds order, pending and standIn, and every mismatch with the folders fails the load; the location providers move to the controllers layer; amends ADR-123 and ADR-140
---

# ADR-144 — Le Biome, Donnée de la Run

### Statut

✅ Accepté — 2026-12-19 (P-12, les biomes ; décisions du propriétaire **M1, M2, M4, M21 et M31** au
[cadrage](../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), §3 ; choix A1, A4, A9
et A10, §4 ; K1 du lot). **Vague 1 du
[chantier des biomes](../../docs/chantiers/chantier_biomes/README.md), dans `main` depuis le
2026-12-19, fusionnée et taguée `v0.7.1`** ; sa clôture est à l'[historique des releases](../_memory_bank/progress.md#4-historique-des-releases-10-dernières). Partie 1 de la vague ;
[fichier de lot](../../docs/chantiers/chantier_biomes/spec/vague_1_moteur_lourd_spec.md), lourd (K1, L1 à
L14 au §2 ; options écartées, §6). Livrée avec [ADR-143](ADR-143-la-difficulte-par-niveau.md). Leurs
motifs ne se recopient pas ici.

**Amende [ADR-123](ADR-123-le-cadre-de-tier-et-la-carte-d-ennemi-composee.md)** (son point 6 : le lieu
n'est plus unique, ni sans fichier de données) **et [ADR-140](ADR-140-les-boss.md)** (les boss d'une carte
sont ceux du lieu de l'acte qui s'ouvre, et non plus du seul lieu du jeu). L'un et l'autre ne changent que
de Statut.

**Complété le 2026-12-20 par [ADR-146](ADR-146-le-lieu-nomme-et-la-partie-sauvee-des-l-ouverture-d-un-acte.md)** (vague 2 du chantier des biomes) : le nom du lieu s'affiche et s'annonce sur la carte (point 8) ; le niveau, non.

**Amendé le 2026-12-26 par [ADR-153](ADR-153-chaque-biome-a-son-lieu.md)** (vague 5 du chantier des biomes) : plus de biome en attente ni de remplaçant (points 2, 3, 5 et 7). **Complété par [ADR-152](ADR-152-le-decor-anime-les-animations-reduites-et-l-allure-par-classe.md)** : `location.json` peut porter une animation.

**Amendé le 2026-12-28 par [ADR-154](ADR-154-la-forme-de-la-run-et-sa-fin.md)** (vague 6 du chantier des biomes) : la boucle finie, le joueur choisit entre la suivante et le Vide, un lieu hors de l'ordre.

### Contexte

Le décor et les boss se lisaient depuis « le seul lieu du jeu », que le chargeur imposait. Les biomes
demandent un lieu par acte, dans un ordre fixe puis tiré au hasard : il doit survivre à une reprise, et la
carte, les boss, le décor et la sauvegarde doivent lire la même source. Le risque : deux lieux pour un
même acte, invisible tant que seule la Forêt existe.

### Décision

1. **Un lieu est un dossier** (A1), `assets/data/locations/<id>/` : `location.json` (`name_fr`, `name_en`,
   toute autre clé que `id` refusée) et ses images. Plusieurs sont admis. Restent refusés : aucun lieu, un
   fichier inconnu, `combat.png` ou `location.json` absent, un lieu sans boss.

2. **La boucle est une donnée** : le bloc `loop` d'`encounters.json` porte `order` (les biomes, dans
   l'ordre de la première boucle, M1), `pending` (ceux qui ne sont pas faits) et `standIn` (le remplaçant,
   A9). **Un biome absent se déclare** : un id sans dossier ni ligne dans `pending`, un biome en attente
   qui a son dossier, un dossier que l'ordre ne nomme pas et un remplaçant sans dossier font échouer le
   chargement. Une faute de frappe ne se joue donc pas en Forêt sans bruit.

3. **La run garde l'ordre entier de la boucle et le biome de l'acte** (K1), dans `RunState` et la
   sauvegarde, tels que l'ordre les nomme, absents compris. La boucle et la place se calculent depuis
   l'acte (A4). Le remplacement se fait à la lecture.

4. **Les boucles suivantes** (M4, M21) : à l'ouverture de leur première place, une permutation équiprobable
   qui ne s'ouvre pas sur le dernier biome de la boucle d'avant.

5. **Une seule fonction de résolution**, `BiomeRules.locationOf` : un biome vers le lieu qui le joue. Les
   deux providers en dérivent, dans la couche des contrôleurs ; le registre ne connaît plus de lieu courant.

6. **Un acte s'ouvre en une écriture** : ordre, biome, acte et carte. Ses boss se demandent au registre
   pour le lieu résolu, jamais aux providers, qui décrivent encore l'acte quitté.

7. **Un ennemi ordinaire nomme ses biomes** (A10), `locations` dans `enemy.json` : une liste non vide,
   refusée sur un boss et sur un `summonedOnly`. Le registre refuse son absence, un id sans dossier et un
   biome en attente. Les 34 livrés nomment la Forêt.

8. **Rien ne s'affiche** du nom ni du niveau du lieu avant la vague 2 (M31).

### Preuves dans le code

| Décision | Fichier |
|:---|:---|
| 1 | `lib/models/data/location_data.dart` (`LocationData`, `LocationCatalog.fromAssetKeys`), `assets/data/locations/forest/location.json` |
| 2, 7 | `lib/services/game_data_service.dart` (`biomeLoopFaults`, `enemyLocationFaults`, `bossLocationFaults`), `lib/models/data/encounter_rules_data.dart` (`BiomeLoop`), `lib/models/data/enemy_data.dart` (`locations`) |
| 3, 6 | `lib/game/controllers/run_controller.dart` (`RunState.biomeOrder`, `.biome`, `biomeRandomProvider`), `lib/game/controllers/run/map_progression_manager.dart` (`openAct`) |
| 4, 5 | `lib/game/systems/biome_rules.dart` (`positionAt`, `orderOf`, `openAct`, `locationOf`), `lib/game/controllers/run_location_providers.dart` |

Tests : `test/unit/location_catalog_test.dart`, `test/unit/biome_rules_test.dart`,
`test/unit/run_biome_test.dart`, `test/unit/enemy_boss_data_test.dart`,
`test/unit/encounter_rules_data_test.dart`, `test/unit/boss_map_test.dart`.

### Conséquences

- **Rien ne change pour le joueur** : les cinq biomes se jouent en Forêt, avec ses trois boss. À graine
  égale, la partie 1 a rendu les rencontres de la `0.7.0`.
- **Une vague de biome** crée son dossier, ses boss, l'ajoute aux `locations` de ses ennemis et retire son
  id de `pending`, dans la même livraison : le chargement refuse tout état intermédiaire.
- **L'ordre d'une boucle se tire à l'ouverture de son premier acte** : recharger la partie avant le boss
  de l'acte 5 et le battre de nouveau peut tirer un autre ordre. Sans effet avant la vague 2.
- **Le Vide est hors de l'ordre** : la vague 6 devra déclarer son dossier à part, que la règle du point 2
  refuserait aujourd'hui.
- **Le décor n'est plus préchargé au démarrage** : le jeu Flame naît à chaque combat et charge celui du
  lieu qu'on lui donne.
- Sans registre, sans lieu ou sans règles de rencontre : ni ordre ni biome, et une carte sans boss nommé.
- L'architecture : [`_patterns/17-00`](../_patterns/17-00-chargeur-de-donnees-generique-et-motifs-de-che.md)
  §17.8, [`_patterns/02-1`](../_patterns/02-1-runcontroller-superviseur-global.md).
