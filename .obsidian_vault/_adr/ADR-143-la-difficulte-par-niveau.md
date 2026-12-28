---
description: Difficulty by level (P-12, biomes wave 1; M10 to M19, M22, M25 to M30, M32 to M36) — partly replaces ADR-136 for the per-act coefficient, the tier opening acts, their fade and ageing, and the elite's three-act lead. Each act has a level from its place in a five-act loop (+1 per completed loop); a tier table, one line per loop, relative to that level, draws the wanted tier (elite one tier higher); an enemy's strength M = (level + drawn tier + act) / 3, never rounded, replaces m; enemies below the act's floor are promoted to it, each climbed tier multiplying HP and attack by their own factor (EnemyPromotion, inherited by summons, phase entrants and hatchlings); a boss has its own strength, (level + act) / 2, HP at the power 1.5; k is read at the act itself, on the natural tier; the tier mark shows the drawn tier; every value lives in encounters.json; amends ADR-134, ADR-135 and ADR-140
---

# ADR-143 — La Difficulté par Niveau

### Statut

✅ Accepté — 2026-12-19 (P-12, les biomes ; décisions du propriétaire **M10 à M19, M22, M25 à M30 et
M32 à M36** au [cadrage](../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), §3 ;
choix A2, A3, A7 et A8, §4). **Vague 1 du
[chantier des biomes](../../docs/chantiers/chantier_biomes/README.md), dans `main` depuis le
2026-12-19, fusionnée et taguée `v0.7.1`** ; sa clôture est à l'[historique des releases](../_memory_bank/progress.md#4-historique-des-releases-10-dernières). Partie 2 de la vague ;
[fichier de lot](../../docs/chantiers/chantier_biomes/spec/vague_1_moteur_lourd_spec.md), lourd (Q1 à Q9,
K2 à K5, L15 à L30 au §2 ; options écartées, §6) ;
[compte rendu](../../docs/superpowers/reports/2026-12-19-biomes-vague-1-compte-rendu.md). Livrée avec
[ADR-144](ADR-144-le-biome-donnee-de-la-run.md). Leurs motifs ne se recopient pas ici.

**Remplace en partie [ADR-136](ADR-136-la-difficulte-sans-budget.md)** : les blocs `coefficient` et
`tiers` (point 1), le m par acte (point 2), le m de l'acte dans celui d'un ennemi (point 3), l'acte de
tier, le fondu et le vieillissement (point 5), le m de l'ennemi seul (point 7) et le m de l'acte dans la
trace (point 9). Restent les places, la récompense et son partage, le nœud, l'ennemi seul qui prend toute
la récompense. **Amende [ADR-134](ADR-134-le-moteur-de-la-difficulte.md)** (k, lu à l'acte même ; les
cibles de l'acte 2 du journal, B221), **[ADR-140](ADR-140-les-boss.md)** (la force d'un boss et son
exposant de PV, B307) **et [ADR-135](ADR-135-la-selection-du-champion-d-elite.md)** (la vue d'escorte garde
la promotion). Tous quatre ne changent que de Statut.

**Amendé le 2026-12-28 par [ADR-154](ADR-154-la-forme-de-la-run-et-sa-fin.md)** (vague 6 du chantier des biomes) : le niveau se lit d'une étape, `ActStage`, et non plus de l'acte seul ; la finale a le sien.

### Contexte

La difficulté d'ADR-136 montait d'un pas régulier, l'acte seul en facteur, et un tier s'ouvrait tous les
cinq actes. Aux actes 1 à 5, un combat ordinaire ne montrait que les neuf créatures du tier 1, qui
s'effaçaient ensuite. Une run de cinq lieux par boucle demande l'inverse : que chaque acte ait sa dureté
par sa **place**, que chaque boucle soit plus dure que la précédente, et qu'aucune créature ne devienne
obsolète. Deux constats chiffrés à l'ouverture ont amendé la formule du cadrage : un plancher par boucle
faisait disparaître le tier 1 de quatre actes sur cinq, et l'arrondi de M effaçait la promotion.

### Décision

1. **Toutes les valeurs sont en donnée** (A2, M13). Dans `encounters.json` entrent `loop`, `levels`,
   `tierTable`, `elite`, `everywhere`, `strength`, `promotion` et `softSteps` ; `boss` gagne `level`,
   `act` et `divisor` ; `coefficient` et `tiers` sortent. **Les nombres cités ici sont ceux de départ**, que
   le propriétaire calibre sans toucher au code : la règle est la forme, pas le chiffre.

2. **Le niveau d'un acte** (M10) : celui de sa place dans la boucle, plus une hausse par boucle accomplie.

3. **La table des tiers** (M11, M14, M27, M28) : une ligne par boucle, des parts rangées par décalage au
   niveau ; au-delà de la dernière, elle se répète. La part sous le tier 1 revient au tier 1, **puis**
   l'élite monte d'un tier : celle de l'acte 1 est toujours du tier 2.

4. **Le plancher et la promotion** (M15 amendée par M25, M17, M32, M34). Le plancher est le tier le plus
   bas que *cet acte* veut en combat ; l'élite garde le même. Un ennemi dessous répond au tier du plancher,
   jamais au-dessus. Un tier voulu au-delà de l'échelle prend ceux du tier naturel le plus haut — sauf au
   plancher, où tous répondent.

5. **Le tirage d'une place** (M18, M19, M36, K5) : le tier voulu, la provenance (le lieu, ou tous les
   biomes de l'ordre, à une part qui monte par boucle), l'ennemi, uniforme. Le lieu sans candidat qui
   tienne cède aux autres biomes : le tier tiré est toujours respecté.

6. **La force M** (M22 amendée par M26) = (niveau + tier voulu + acte) / 3, chaque terme à son poids,
   **jamais arrondie**. Elle prend la place de m, × le nœud et × le champion, inchangés (A8). Deux ennemis
   d'un même combat n'ont donc plus la même force.

7. **La hausse de la promotion** (M16, M26) : par tier gravi, un facteur sur les PV et la famille `hp`, un
   autre sur la frappe et la famille `attack`. Le Poison, le Feu et les familles douces ne la prennent pas,
   ni le partage de la récompense. **Un seul objet la porte**, `EnemyPromotion`, sur l'instance ; un
   invoqué, un entrant de phase et un éclos prennent celle d'où ils viennent (M35).

8. **k** (K2, K3) : les crans de `softSteps` atteints à l'acte même, élite comprise, moins ceux du tier
   **naturel** de l'ennemi. L'élite perd son avance de trois actes.

9. **Un boss** (M29) a sa force, (niveau + acte) / 2, sans tier, nœud ni promotion ; PV et Armure à la
   puissance 1,5 (2 dans ADR-140), coups à la racine.

10. **La marque** (M33, M35) est celle du tier naturel plus les tiers gravis, la plus haute au-delà.

11. **Le chargement** (K4) : les tiers se suivent sans trou depuis le tier 1, et chacun a au moins un
    ennemi dont l'empreinte tient en une place (`tierLadderFaults`, à la place de `tierWeightFaults`).

12. **Le journal de run** (M30) : `encounter` perd le `m` de l'acte et gagne `biome`, `location`, `loop`,
    `loopPlace` et `actLevel` ; chaque ennemi gagne `drawnTier`. Les cibles restent par acte, et seul
    l'acte 1 est assoupli.

### Preuves dans le code

| Décision | Fichier |
|:---|:---|
| 1 | `assets/data/encounters.json`, `lib/models/data/encounter_rules_data.dart` (`LevelRules`, `StrengthRules`, `PromotionRules`, `EverywhereShare`, `SoftSteps`, `BossCurve`) |
| 2 à 5 | `lib/game/systems/tier_rules.dart` (`levelAt`, `tierSharesAt`, `floorAt`, `effectiveTier`, `answering`, `everywhereShareAt`, `drawOne`) |
| 6, 8, 9 | `lib/game/systems/encounter_system.dart` (`scale`, `alone`, `compose`) |
| 7 | `lib/models/enemy_instance.dart` (`EnemyPromotion`, `hpCoefficientOf`, `attackCoefficientOf`), `lib/game/controllers/combat_controller.dart`, `lib/game/systems/champion_reveal.dart` |
| 10 | `lib/models/data/tier_mark_data.dart` (`shownFor`), `lib/game/systems/state_sync_system.dart` |
| 11 | `lib/services/game_data_service.dart` (`tierLadderFaults`) |
| 12 | `lib/game/systems/journal/encounter_record.dart`, `lib/game/controllers/run_journal_controller.dart`, `tool/run_journal/` |

Tests : `test/unit/tier_rules_test.dart`, `test/encounter_system_test.dart`,
`test/unit/boss_curve_test.dart`, `test/unit/encounter_rules_data_test.dart`,
`test/unit/enemy_effect_family_test.dart`, `test/unit/tier_marks_test.dart`,
`test/unit/journal/run_journal_combat_test.dart`. Hors du dépôt, un banc écrit depuis le cadrage seul a
comparé 500 000 rencontres à la loi recalculée : aucun écart (compte rendu, §1).

### Conséquences

- **Le début durcit beaucoup**, l'acte 4 surtout, calculé : PV × 2,5 et coups × 3,6
  en moyenne par ennemi contre la `0.7.0`. C'est le premier réglage à juger.
- **La fin n'est pas plus douce partout.** En moyenne, les ennemis ordinaires des actes 16 et 20 sont
  **plus durs** qu'en `0.7.0` ; aux actes 21 et 25, leurs PV et leurs coups sont plus bas. Les PV d'un boss, plus hauts
  jusqu'à l'acte 10, sont plus bas dès le 11 ; ses coups le sont dès le 18.
- **La difficulté redescend à chaque début de boucle**, et un boss garde la même force à l'acte 5 et à
  l'acte 6 : le niveau recule d'un cran quand l'acte avance d'un. C'est voulu.
- **Le tier pèse deux fois** : par les valeurs du fichier et par son terme dans M.
- **Dès l'acte 14, l'élite ne tire plus que les cinq créatures du tier 5** (sauf à l'acte 16), et une part
  des combats aussi.
- **Trois règles ne se voient pas avec un seul lieu** — la part tirée partout, le repli sur un autre
  biome, l'ordre au hasard : seuls des tests les gardent jusqu'à la vague 2.
- **Les affixes** de promotion (M16) attendent P-14 : la hausse pure des statistiques tient lieu de tout.
- **Un combat ne lit toujours pas le héros**, et le nombre de places, la récompense, l'Autel, le Puits, la
  boutique et l'XP lisent l'acte seul.
- Les règles : [`_rules/02-6`](../_rules/02-6-equilibrage-hybride-budget-de-menace-et-reser.md) ; le
  moteur : [`_patterns/03-1`](../_patterns/03-1-encountersystem-generateur-de-combats-courbes.md).
