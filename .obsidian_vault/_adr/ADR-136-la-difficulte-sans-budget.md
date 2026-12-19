---
description: Difficulty without a budget (P-05 wave 7, lot 2; B229 to B233) — partly replaces ADR-134 for its engine. An enemy's coefficient m now comes from the act (m(1) = 1, then + 0.2 per act, the slope doubling at each tier opening act 6, 11, 16, 21), times the node (1 / 1.5 / 2) and 2.5 for the elite champion; places follow the act (max 1 + ⌊(a − 1)/2⌋, min 1 + ⌊(a − 1)/3⌋); tiers, their fade-in, ageing and the open-tier steps k are read at the node's tier act (act + 0 / 3 / 3 for combat, elite, boss); XP and gold come from a per-act reward table (the old budget values, 28, 61, 122, 176, 278, then 40 + 55 × (act − 1)) times its own node multipliers, shared in proportion to m; the budget, base price, share, equivalent act and the price of an effect leave the engine; the trace writes m, reward and places; effect families, champion, board, reserve and journal are kept
---

# ADR-136 — La Difficulté sans Budget

### Statut

✅ Accepté — 2026-12-09 (P-05, le bestiaire ; décisions du propriétaire **B229 à B233** au
[cadrage](../../docs/possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md), §1.24, closes le
08/12, avec B208, B210, B217, B218, B225 et B226 à B228 acquises). **Lot 2 de la vague 7 du
[chantier du bestiaire](../../docs/chantiers/chantier_bestiaire/README.md), la difficulté, livré sur la branche
`feat/v0.6.7-difficulte` le 2026-12-09** (`2aa13aa4`, `615de457`, `526c8667` ; note de version
complétée au commit `7b9d2cfb`) ; **testé par le propriétaire le 2026-12-09, fusionné dans `main` le 2026-12-09 par la PR #77 (`0654c655`), tagué `v0.6.7` — close, constatée le 2026-12-09.** Méthode allégée ([ADR-133](ADR-133-la-methode-allegee-par-vagues.md)) : un
[fichier de lot](../../docs/chantiers/chantier_bestiaire/spec/vague_7_difficulte_lot_2_moyen_spec.md), moyen
(décisions C1 à C19, §2 ; valeurs attendues, §2.5 ; options écartées, §6), relu par le propriétaire le
08/12 (C6, C9 et C12 confirmés). Leurs motifs ne se recopient pas ici.

**Remplace en partie [ADR-134](ADR-134-le-moteur-de-la-difficulte.md)**, pour son moteur (B233) : le
budget (son point 2), les trois temps (point 3 — les places, les tiers lus à l'acte de tier du nœud au
lieu de l'acte équivalent, le partage remplacé par le m posé), le boss (point 5), l'ennemi seul (point
6), la définition de k (point 7), le revenu (point 8), le prolongement de la table d'XP (point 9), la
trace d'une rencontre (point 10, sa dernière phrase) et le prix d'un effet. Le reste d'ADR-134 vaut
toujours (point 10 de la décision ci-dessous). **Amende**
[ADR-107](ADR-107-trouvaille-et-progression.md) (la table d'XP se prolonge sur la récompense),
[ADR-127](ADR-127-les-mecanismes-du-tier-1.md), [ADR-129](ADR-129-les-mecanismes-du-tier-2.md),
[ADR-131](ADR-131-les-phases-d-un-ennemi.md) et [ADR-132](ADR-132-le-coup-percant-et-les-ennemis-du-tier-3.md)
(le prix d'un effet, +6, et le prix de base ne règlent plus rien). Chacun ne change que de Statut.

**Amendé le 2026-12-09 par B234 et B235** ([cadrage](../../docs/possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) §1.24), après le test du propriétaire
(actes 1 à 7) : **B234** (`7d73ace2`) porte les PV de base des neuf ennemis du tier 1 à +50 % dans
leur fichier (le Rat 8 → 12) et le poids du champion d'élite (`champion.weight`) de 2,5 à **2** ;
**B235** (`3e01c868`) met `hpBonus.ratio` à **1** : PV = fichier × m, B228 remplacé. Le point 2 de
la décision ci-dessous et sa formule des PV, 1 + 0,7 × (m − 1), se lisent avec ces valeurs.

**Complété le 2026-12-12 par [ADR-138](ADR-138-le-soutien-et-les-ennemis-du-tier-4.md)** (vague 8 du chantier du bestiaire, dans `main` depuis le 2026-12-13, fusionnée et taguée `v0.6.8`) : deux lignes de familles, le soin vers un allié en famille PV, la Puissance donnée à un allié en famille attaque. Le poids du champion (`champion.weight`) vaut **1,5** depuis le 2026-12-10 (`735518c5`, PR #81, hors des vagues).

**Complété le 2026-12-15 par [ADR-139](ADR-139-les-degats-differes-l-elan-et-la-marque.md)** (vague 9 du chantier du bestiaire, dans `main` depuis le 2026-12-16, fusionnée et taguée `v0.6.9`) : trois lignes de familles — la marque suit l'attaque, sa durée telle qu'écrite ; le soin de soi suit les PV ; l'élan reste tel qu'écrit.

**Amendé le 2026-12-17 par [ADR-140](ADR-140-les-boss.md)** (vague 10 du chantier du bestiaire, dans `main` depuis le 2026-12-17, fusionnée et taguée `v0.7.0`) : le boss — `nodeMultipliers.boss`, `attackRatios.boss`, `tiers.nodeActOffsets.boss` et `boss.minPlace` sont retirés ; un nœud de boss n'ouvre que sur un boss, au m de l'acte, PV × m² et coups × √m (B307). Sa récompense, × 2, reste.

**Remplacé en partie le 2026-12-19 par [ADR-143](ADR-143-la-difficulte-par-niveau.md)** (vague 1 du chantier des biomes, livrée sur la branche `feat/v0.7.1-moteur-des-biomes`, en attente du test, de la PR, de la fusion et du tag du propriétaire) : le m par acte et sa pente (point 2), l'acte de tier, l'ouverture, le fondu et le vieillissement des tiers, l'avance de trois actes de l'élite (point 5), les blocs `coefficient` et `tiers` (point 1). Le niveau de l'acte, le tier tiré et l'acte donnent la force d'un ennemi. **Restent valables** : les places, la récompense et son partage, les multiplicateurs de nœud, l'ennemi seul.

### Contexte

Quatre playtests du 08/12 sur la partie 1 de la vague ont amendé ADR-134 trois fois (B226 à B228) sans
toucher sa cause : le budget se partageait entre les ennemis tirés, si bien qu'un ennemi seul prenait
tout le budget du nœud (le Rat boss de l'acte 4 à 159 PV), et la règle des places, qui tirait le nombre
entre ⌈max/3⌉ et max, laissait 8 combats sur 10 à un seul ennemi aux actes 3 et 4. Le prix de base
ajoutait une seconde échelle, calculée sur le fichier, que personne ne voyait. Le propriétaire a tranché
au cadrage (§1.24) : **le m d'un ennemi vient de l'acte**, le nombre d'ennemis suit l'acte, l'XP et l'or
d'une table. Tâche à risque du lot : qu'un ennemi échappe à la nouvelle échelle (le debug, un invoqué,
la réserve, un `boss_`, le champion compté deux fois).

### Décision

1. **Le schéma de `encounters.json`** (lot, §2.4 ; C10, C15). Sortent les blocs `budget`, `price` et
   `revenue`, `places.budgetPerPlace` et `minDivisor`, `tiers.shareWeights`, `weightCurve.blendFrom` et
   `blendSpan`. Entrent `coefficient` (`start`, `slope`, `slopeFactor`), `places.maxEvery` et
   `minEvery`, `tiers.nodeActOffsets`, `weightCurve.fadeActs`, et le bloc `reward` (`firstActs`, `base`,
   `perAct`, ses propres `nodeMultipliers`, `xpRate`, `goldRate`). Le chargement nomme chaque refus
   (clé inconnue ou absente, `start` ou `slope` non positifs, `slopeFactor` sous 1, un entier attendu
   sous 1, une table `firstActs` vide, qui recule ou dépasse la droite). `tierWeightFaults` garde son nom
   et sa place, et refuse désormais **un ennemi dont le tier n'a pas d'acte d'ouverture** (tier > nombre
   d'actes d'ouverture + 1). **Toutes ces valeurs sont des valeurs de départ** (B215).

2. **Le m par acte** (C1, C2 ; **B229**). m(1) = `start` (1) ; m(a) = m(a − 1) + `slope` (0,2) ×
   `slopeFactor` (2)^n(a), n(a) le nombre d'actes d'ouverture des tiers (6, 11, 16, 21) atteints — une
   seule liste, celle des tiers : recalibrer un tier déplace la marche. Au-delà du dernier acte
   d'ouverture, la pente reste la dernière ; m n'est jamais arrondi (`EncounterRulesData.coefficientAt`).
   Soit 1,8 à l'acte 5, 2,2 à l'acte 6, 4,6 à l'acte 11, 31,8 à l'acte 25.

3. **Le m d'un ennemi** (C3, C4 ; **B229**, **B233**). m(acte) × le multiplicateur du nœud
   (`nodeMultipliers` : **1 / 1,5 / 2** au combat, à l'élite, au boss ; `EncounterSystem.nodeCoefficient`)
   × `champion.weight` (**2,5**) pour le champion d'élite. Un `boss_` garde m = 1 et k = 0. Ce que m règle
   ne change pas : PV × (1 + 0,7 × (m − 1)) (B228), Puissance de frappe et famille `attack` × m × ratio
   d'attaque (B226), famille amortie × m^0,5 (B227), famille PV × m, famille douce + k —
   `EnemyInstance.effectiveEffect` et `CombatController.scaledEnemy` gardent leur règle.

4. **Les places** (C5 ; **B230**). max(a) = 1 + ⌊(a − 1) / `maxEvery`⌋, min(a) = min(max(a),
   1 + ⌊(a − 1) / `minEvery`⌋), `maxEvery` 2 et `minEvery` 3 (`maxPlacesAt`, `minPlacesAt`,
   `EncounterSystem.placeRange`) ; tirage uniforme entre les deux ; **l'élite tire comme le combat** ; le
   boss reste seul. Actes 1 et 2 : un ennemi ; acte 3 : 1 ou 2 ; acte 4 : 2 ; acte 7 : 3 ou 4.
   La réserve, l'empreinte et le plateau ne changent pas.

5. **L'acte de tier d'un nœud** (C6 à C9 ; **B231**, B208, B210, B216). L'acte du nœud plus
   `tiers.nodeActOffsets` : **0** au combat, **3** à l'élite, **3** au boss, qui suit la règle des tiers
   de l'élite (`EncounterSystem.tierAct`). Le fondu, l'âge et k s'y lisent tous trois :
   - **le fondu** d'un tier = clamp((acte de tier − ouverture + `fadeActs`) / (2 × `fadeActs`), 0, 1),
     `fadeActs` 1 — 0 un acte avant l'ouverture, la moitié à l'ouverture, plein un acte après ; le tier 1
     sans fondu (`tierFadeAt`) ;
   - **le vieillissement**, inchangé dans sa forme : max(`floor`, `decay`^max(0, âge − `decayAfterActs`)),
     l'âge en actes entiers depuis l'ouverture (`tierWeightAt`) ; la projection de B203 revient à l'acte
     21 du combat, 9 / 16 / 26 / 33 / 16 % ; l'élite de l'acte 18 tire comme le combat de l'acte 21 ;
   - **k** = max(0, tiers ouverts à l'acte de tier − tier de l'ennemi) × `openStep` (`openStepsAt`,
     `EncounterSystem.openTierSteps`) : le premier +1 d'un ennemi du tier 1 vient à l'acte 6 au combat, à
     l'acte 3 à l'élite et au boss.
   La composition vide reste sans repli (A38) : le tier 1 pèse toujours.

6. **Le boss** (B208, B218). Un seul ennemi, d'au moins `boss.minPlace` place, tiré à l'acte de tier
   du boss, à m(a) × 2 ; un `boss_` garde ses stats écrites. Il ne prend plus « tout le budget ».

7. **L'ennemi seul** (C17). `EncounterSystem.alone` rend le m du nœud, sans champion, et **toute la
   récompense du nœud** : l'ennemi du debug (`DebugActions.spawnEnemy`, puis `scaledShare`) et le
   Gobelin du tutoriel (`TutorialFixtures.goblinXp`, toujours **28 XP**).

8. **La récompense** (C11 à C14 ; **B232**). R(a) : `firstActs` (**28, 61, 122, 176, 278**), puis
   `base` + `perAct` × (a − 1), **40 et 55** — la courbe de l'ancien budget, renommée
   (`RewardRules.at`, `EncounterRulesData.rewardAt`) —, × `reward.nodeMultipliers` (1 / 1,5 / 2), un bloc
   distinct de celui du m, pour que recalibrer le m du boss ne touche pas sa récompense
   (`EncounterSystem.nodeReward`). Partagée **au prorata du m** : XP d'un ennemi = arrondi(R × nœud ×
   `xpRate` (1) × m / Σm), or de même au `goldRate` (0,26) ; Σm sur tous les tirés, plateau et réserve,
   sans les invoqués, qui ne rapportent rien. Chacun s'arrondit seul. Le ×3 du boss « XP » reste. **La
   table d'XP ne change pas** (`xp_curve.json`) ; au-delà de l'acte 15 elle se prolonge sur R au lieu
   du budget (`XpCurveData.rewardAt`) — mêmes nombres.

9. **Ce qui sort, ce qui se renomme, la trace** (C15, C16, C18). Sortent `nodeBudget`,
   `Encounter.budget`, `EncounterRecord.budget`, `basePrice`, `_biggestHit`, `PriceRules`, `share`,
   `EncounterShare.share`, `EnemyInstance.share` (champ, `copyWith`, JSON), `tierShareWeights`,
   `equivalentAct`, `budgetPerPlace`, `minDivisor`, `EnemyData.carriesEffect` et la colonne `priced` de
   `EnemyEffect.castable`, qui n'avaient d'autre lecteur que le prix de base ; le mécanisme 2 du
   [catalogue des mécanismes](../../docs/chantiers/chantier_bestiaire/catalogue_mecanismes.md), « Le prix d'un
   effet », est marqué retiré. `EncounterShare` garde son nom (un tiré à son échelle : m, ratio
   d'attaque, ratio de PV, k, champion, XP, or). **`Encounter` porte le m de l'acte (avant le nœud), la
   récompense du nœud et les places** ; `EncounterRecord` et l'événement `encounter` du journal écrivent
   `m`, `reward`, `places` et, par ennemi, `id`, `tier`, `hp`, `damage`, `m`, `k`, `champion`, `xp`,
   `gold` ; `CombatDebugLogger` imprime « m · recompense · places », puis m, attaque, PV, k, XP et or de
   chaque ennemi ; l'onglet Journal du tiroir écrit « m 1.60 » au lieu du budget.

10. **Ce qui reste d'ADR-134** (C19 ; **B233**). Les valeurs en donnée (son point 1, au schéma du point
    1 ci-dessus) ; **les familles d'effets** (son point 7, hors la définition de k) et leurs amendements
    B226, B227 et B228 — `attackRatios`, `damping`, `hpBonus`, `families` ne changent ni de clé ni de
    valeur ; **le champion** (son point 4) — tiré parmi les entrants, assis au milieu, sa vue d'escorte
    à m / 2,5 ([ADR-135](ADR-135-la-selection-du-champion-d-elite.md)) ; un invoqué qui prend le m, le
    k et la table de son invocateur ; **le plateau et la réserve** ; le refus de `xp` et `gold` dans
    `enemy.json` ; **le journal** (son point 10, hors sa dernière phrase).

### Preuves dans le code

| Décision | Fichier |
|:---|:---|
| 1 | `assets/data/encounters.json`, `lib/models/data/encounter_rules_data.dart` (`CoefficientCurve`, `PlaceRules`, `NodeActOffsets`, `TierWeightCurve`, `RewardRules`), `lib/services/game_data_service.dart` (`tierWeightFaults`) |
| 2 à 5 | `lib/models/data/encounter_rules_data.dart` (`coefficientAt`, `maxPlacesAt`, `minPlacesAt`, `openTiersAt`, `tierFadeAt`, `tierWeightAt`, `openStepsAt`), `lib/game/systems/encounter_system.dart` (`nodeMultiplier`, `nodeCoefficient`, `placeRange`, `tierAct`, `tierWeight`, `openTierSteps`, `scale`, `compose`) |
| 6, 7 | `lib/game/systems/encounter_system.dart` (`compose`, `alone`, `isCustomBoss`), `lib/game/controllers/combat_controller.dart` (`initializeCombat`, `scaledEnemy`, `scaledShare`, `summon`), `lib/game/services/debug_actions.dart`, `lib/tutorial/tutorial_fixtures.dart` |
| 8 | `lib/game/systems/encounter_system.dart` (`nodeReward`, `scale`), `lib/game/controllers/reward_controller.dart`, `lib/models/data/xp_curve_data.dart`, `assets/data/xp_curve.json` |
| 9 | `lib/models/enemy_instance.dart`, `lib/models/data/enemy_data.dart`, `lib/models/enemy_intent.dart`, `lib/models/combat_state.dart`, `lib/game/systems/journal/encounter_record.dart`, `lib/game/services/combat_debug_logger.dart`, `lib/game/controllers/run_journal_controller.dart`, `lib/ui/widgets/debug/tabs/debug_journal_tab.dart` |

Tests : `test/unit/encounter_rules_data_test.dart` (la courbe du m, la table R, chaque refus) ;
`test/encounter_system_test.dart` (le m d'un nœud, les places acte par acte, l'acte de tier, le fondu,
la projection de l'acte 21, k, le partage de la récompense, l'ennemi seul) ;
`test/unit/reward_controller_test.dart` (« le revenu suit la table (B232) ») ;
`test/unit/xp_curve_data_test.dart` ; `test/unit/combat_debug_logger_test.dart` ;
`test/unit/journal/run_journal_combat_test.dart` ; `test/unit/champion_reveal_test.dart`,
`test/unit/summon_test.dart` et `test/tutorial/tutorial_fixtures_test.dart` (invariants gardés). Le
filet `test/unit/enemy_phase_characterization_test.dart` : ses traces normales sans diff, ses traces
d'élite et de boss réenregistrées une fois. Sortent avec le prix de base ses propres tests. **2663
tests**, `dart analyze` propre — vérifié le 2026-12-09 sur la branche à `7b9d2cfb`.

### Conséquences

- **Le joueur voit** des combats d'un seul ennemi disparaître dès l'acte 4, des ennemis plus doux en
  début de run (m 1,8 à l'acte 5), une menace qui accélère à chaque ouverture de tier et une élite qui
  voit ses tiers trois actes en avance. L'XP et l'or d'un combat ne changent pas.
- **Conséquence assumée** (B229) : la menace d'un combat devient le nombre d'ennemis × m, qui croît
  bien plus vite qu'avant en fin de run.
- **Pour le calibrage** (B215), lisible sur la trace : **les invocations ne coûtent plus rien à leur
  invocateur** — un invoqué prend son m, sans qu'aucun prix ne le paie ; **l'élite des actes 1 et 2 est
  un champion seul**, à m 3,75 puis 4,5. Le boss seul à m(a) × 2 (3,6 à l'acte 5) n'est **pas** un
  risque à calibrer : ses ratios sont provisoires, les ennemis de tier boss de la `0.7.0` les
  remplaceront (le propriétaire, 08/12).
- **Le filet** : le libellé d'attaque de quatre traces d'élite passe de « Dévastatrice » à « Lourde » —
  il se dérive du seul nombre (`IntentKind`, seuils 6, 12 et 20), que le m plus doux abaisse.
- **Le moteur est prêt pour les tiers 4 et 5** : leurs actes d'ouverture (16 et 21) sont en donnée, et
  un tier n'a plus d'autre poids que celui de ses ennemis ; un ennemi d'un tier sans acte d'ouverture est
  refusé au chargement.
- Une instance d'ennemi ne porte plus sa part : les sauvegardes n'ont pas à survivre avant la `1.0`
  (B233).
- **Gardé tel quel** (S16 d'ADR-134) : `xp_curve.json` se lit sur une récompense plate si
  `encounters.json` est illisible — inatteignable, le démarrage échoue avant.
- Les règles : [`_rules/02-6`](../_rules/02-6-equilibrage-hybride-budget-de-menace-et-reser.md) ; le
  moteur : [`_patterns/03-1`](../_patterns/03-1-encountersystem-generateur-de-combats-courbes.md).
