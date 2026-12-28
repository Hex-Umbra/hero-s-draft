---
description: The forest no longer stands in for missing biomes (biomes wave 5; M94, M108) — with the five locations made, loop.pending and loop.standIn leave encounters.json and BiomeLoop keeps only the order; BiomeRules.locationOf falls back to the first biome of the order for a run without a known biome; a biome in the order without a folder, or a location the order does not name, fails the load; a sixth biome has to arrive whole; amends ADR-144
---

# ADR-153 — Chaque Biome a son Lieu : la Fin du Repli sur la Forêt

### Statut

✅ Accepté — 2026-12-26 (P-12, les biomes ; **M94** du propriétaire au
[cadrage](../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), §3). Vague 5 du
[chantier des biomes](../../docs/chantiers/chantier_biomes/README.md) ; sa clôture est à
l'[historique des releases](../_memory_bank/progress.md#4-historique-des-releases-10-dernières).
**M108 a été prise en continu, et validée par le propriétaire le 2026-12-26**
([décisions](../../docs/chantiers/chantier_biomes/spec/vague_5_abysses_decisions_continu.md)).
[Fichier de lot](../../docs/chantiers/chantier_biomes/spec/vague_5_abysses_lourd_spec.md), V24.

**Amende [ADR-144](ADR-144-le-biome-donnee-de-la-run.md)** : ses points 2, 3, 5 et 7, pour ce qui touche au
biome en attente et à son remplaçant. Il ne change que de Statut.

**Amendé le 2026-12-28 par [ADR-154](ADR-154-la-forme-de-la-run-et-sa-fin.md)** (vague 6 du chantier des biomes) : le lieu de la finale est hors de l'ordre de la boucle.

### Contexte

Tant que des biomes manquaient, `loop.pending` les déclarait et `loop.standIn`, la Forêt, les jouait. La
Forêt devait donc garder au moins trois créatures par tier (M39). Les Abysses sont le cinquième et dernier
lieu de la boucle : plus rien n'attend.

### Décision

1. **`loop` ne porte plus que `order`.** `pending` et `standIn` sont des clés inconnues, refusées.
2. **Un biome de l'ordre a son dossier, un lieu est dans l'ordre** : l'un sans l'autre fait échouer le
   chargement.
3. **`BiomeRules.locationOf` rend le lieu du biome.** Une run sans biome, ou au biome inconnu, joue le
   premier de l'ordre : le seul repli qui reste, pour une sauvegarde sans ces clés et une run faite à la main.
4. **M39 tombe** : la Forêt rend le Démon enchaîné et l'Élémentaire de givre. Chaque lieu a au moins deux
   créatures par tier.

### Preuves dans le code

| Décision | Fichier |
|:---|:---|
| 1 | `lib/models/data/encounter_rules_data.dart` (`BiomeLoop`), `assets/data/encounters.json` |
| 2 | `lib/services/game_data_service.dart` (`biomeLoopFaults`, `enemyLocationFaults`) |
| 3 | `lib/game/systems/biome_rules.dart` (`locationOf`) |

Tests : `test/unit/biome_rules_test.dart`, `test/unit/location_catalog_test.dart`.

### Conséquences

- **Un sixième biome arrive entier**, décor, ennemis et boss dans le même commit : il n'y a plus d'état
  d'attente à déclarer.
- **Le Vide, à la vague 6, est hors de l'ordre** : la règle du point 2 refuserait son dossier, et devra
  l'admettre.
- La règle : [`_rules/02-1`](../_rules/02-1-generation-procedurale-de-carte.md).
