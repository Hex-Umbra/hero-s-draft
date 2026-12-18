# Vague 7 — `0.6.7` — la difficulté sans budget : fichier de lot 2

> Second lot de la [fiche de la vague 7](../vague_7_difficulte.md) ([README](../README.md) §6.3), après le [lot 1](vague_7_difficulte_lourd_spec.md), livré sur la même branche. **Poids : moyen — S2, S5, S7** (une règle neuve de mise à l'échelle ; données, modèle, contrôleur, journal et onglet de debug ; le schéma de `encounters.json`, que les vagues 8 et 9 reprendront). S4 absent : l'instance perd un champ sauvegardé, mais les sauvegardes sont jetables avant la `1.0`. Écrit le 08/12 sur `feat/v0.6.7-difficulte` (`d3355927`). Décisions acquises : le [cadrage](../../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) §1.24, **B229 à B233** (l. 393-397), et ce qu'elles gardent : B226 à B228 (l. 383-385), B225 (l. 382), B208 (l. 351), B210 (l. 353), B217, B218 (l. 367-368). Le moteur remplacé : [ADR-134](../../../../.obsidian_vault/_adr/ADR-134-le-moteur-de-la-difficulte.md), points 2, 3 et 8.
>
> **Hors du lot** : le calibrage des valeurs (B215) ; les boss écrits (vague 10) ; les fiches de règles, l'ADR et la note de version, qui suivent la livraison (§5, « Après le lot »).

**Toutes les valeurs chiffrées sont des valeurs de départ** (B229, B215) : elles vivent dans `assets/data/encounters.json`, jamais en constante Dart.

---

## 1. L'intention

Un ennemi ne tire plus sa force d'une part de budget : son m vient de l'acte, multiplié par le nœud et, pour le champion, par 2,5. Le nombre de places et l'entrée des tiers suivent l'acte. Le joueur voit des combats d'un seul ennemi disparaître dès l'acte 4, des ennemis plus doux en début de run (m 1,8 à l'acte 5), une menace qui accélère à chaque ouverture de tier, et une élite qui voit ses tiers trois actes en avance. L'XP et l'or d'un combat ne changent pas : ils viennent d'une table par acte, partagée au prorata du m.

## 2. Les décisions

T : tranchée par les huit filtres (orchestration §5 ; « le brainstorm » lu « le cadrage »). Aucune question P ni D. **Relu le 08/12 par le propriétaire** (§6.4) : C6, C9 et C12 confirmés, « ok pour les trois points ».

### 2.1. Le m, les places et les tiers

| # | Question | Cl. | Choix — raison | Filtre / B |
|:---:|:---|:---:|:---|:---|
| C1 | La courbe du m | T | m(1) = `start` ; m(a) = m(a − 1) + pente(a) ; pente(a) = `slope` × `slopeFactor`^n(a), n(a) le nombre d'actes d'ouverture ≤ a. Un acte sous 1 se lit comme l'acte 1. Au-delà du dernier acte d'ouverture, la pente reste la dernière. m n'est jamais arrondi | 1 (**B229**) |
| C2 | Les actes où la pente double | T | Ceux des tiers, `tiers.openingActs` (6, 11, 16, 21) : une seule liste — un tier recalibré déplace sa marche | 1 (**B229**), 5 |
| C3 | Le m d'un ennemi | T | m(acte) × multiplicateur du nœud (`nodeMultipliers`, 1 / 1,5 / 2) × `champion.weight` (2,5) s'il est le champion. Un `boss_` garde m = 1 et k = 0 (B233) ; un invoqué prend le m de son invocateur (inchangé, `combat_controller.dart:161-168`) | 1 (**B229**, **B233**) |
| C4 | Ce que m règle | T | Inchangé : PV = fichier × (1 + 0,7 × (m − 1)) (B228) ; Puissance de frappe et famille `attack` × m × ratio d'attaque (B226) ; famille amortie × m^0,5 (B227) ; famille PV × m ; famille douce + k. `EnemyInstance.effectiveEffect` (`enemy_instance.dart:128`) et `scaledEnemy` (`combat_controller.dart:203`) gardent leur règle | 1 (**B233**) |
| C5 | Les places | T | max(a) = 1 + ⌊(a − 1) / `maxEvery`⌋, min(a) = min(max(a), 1 + ⌊(a − 1) / `minEvery`⌋), `maxEvery` 2 et `minEvery` 3 ; tirage uniforme entre les deux ; l'élite comme le combat ; le boss seul ; la réserve et l'empreinte inchangées (`encounter_system.dart:372-463`) | 1 (**B230**) |
| C6 | L'acte de tier d'un nœud | T | acte + `tiers.nodeActOffsets` du nœud : **0** au combat, **3** à l'élite, **3** au boss. Le boss « suit la règle des tiers de l'élite » (B208, l. 351) ; il ne tire que des ennemis d'une place ou plus (B218, `boss.minPlace`, inchangé) | 1 (**B231**, **B208**) |
| C7 | Le fondu d'un tier | T | fondu = clamp((acte de tier − ouverture + `fadeActs`) / (2 × `fadeActs`), 0, 1), `fadeActs` = 1 : 0 à l'ouverture − 1, 0,5 à l'ouverture, 1 à l'ouverture + 1. Le tier 1, sans fondu | 1 (**B231**) |
| C8 | Le vieillissement | T | Inchangé dans sa forme : max(`floor`, `decay`^max(0, âge − `decayAfterActs`)), âge = acte de tier − acte d'ouverture (1 pour le tier 1), entier. La projection de B203 revient à l'acte 21 du combat : 9/16/26/33/16 | 1 (**B231**, **B216**) |
| C9 | k, les crans de tier ouvert | T | k = max(0, 1 + nombre d'actes d'ouverture ≤ acte de tier − tier de l'ennemi) × `openStep`, lu à l'**acte de tier du nœud** : les tiers ouverts d'un nœud sont ceux qu'il tire. Conséquence : le premier +1 d'un ennemi du tier 1 vient à l'acte 6 au combat, à l'acte 3 à l'élite et au boss (avant : 6, 5 et 4, par leur budget) | 1 (**B210**, **B231**, **B233**) |
| C10 | Le garde du chargement | T | `tierWeightFaults` (`game_data_service.dart:256`) devient la faute d'un ennemi dont le tier n'a pas d'acte d'ouverture (tier > nombre d'actes + 1) : il ne serait jamais tiré. Même place, même rôle qu'A9 du lot 1 | 7, 8 |

### 2.2. La récompense

| # | Question | Cl. | Choix — raison | Filtre / B |
|:---:|:---|:---:|:---|:---|
| C11 | La table | T | R(a) : `firstActs` (28, 61, 122, 176, 278), puis `base` + `perAct` × (a − 1), 40 et 55 — la courbe et les refus de l'ancien budget (`encounter_rules_data.dart:249-254`, `:375-402`), renommés | 1 (**B232**) |
| C12 | Le nœud de la récompense | T | Un bloc à lui, `reward.nodeMultipliers` (1 / 1,5 / 2), distinct de celui du m : B229 marque le ×2 du m du boss « à recalibrer », B232 garde le ×2 de la récompense ; un seul bloc les lierait | 4, 8 (**B229**, **B232**) |
| C13 | Le partage | T | XP d'un ennemi = arrondi(R(a) × nœud × `xpRate` × m / Σm), or de même au `goldRate` (1 et 0,26) ; Σm sur les tirés de la composition, plateau et réserve, sans les invoqués, qui ne rapportent rien (inchangé). Chacun s'arrondit seul : la somme peut s'écarter de un par ennemi, comme au lot 1 | 1 (**B232**, **B220**) |
| C14 | Le boss XP et le seuil d'XP | T | Le ×3 du boss « XP » reste (`reward_controller.dart:120-123`) ; la table d'XP (`xp_curve.json`) ne change pas, et se prolonge au-delà de l'acte 15 sur R au lieu du budget (`xp_curve_data.dart:24-30`) : mêmes nombres | 1 (**B232**, A23) |

### 2.3. Ce qui sort, ce qui se renomme, la trace

| # | Question | Cl. | Choix — raison | Filtre / B |
|:---:|:---|:---:|:---|:---|
| C15 | Ce qui sort du moteur | T | Le budget (`nodeBudget`, `Encounter.budget`, `EncounterRecord.budget`), le prix de base (`basePrice`, `_biggestHit`, bloc `price`), le partage (`share`, `EncounterShare.share`, `EnemyInstance.share`, `tiers.shareWeights`), l'acte équivalent (`equivalentAct`), `budgetPerPlace` et `minDivisor` | 1 (**B229**, **B233**) |
| C16 | Le prix d'un effet | T | `EnemyData.carriesEffect` (`enemy_data.dart:186`) et la colonne `priced` de `EnemyEffect.castable` (`enemy_intent.dart:198`) n'avaient qu'un lecteur, le prix de base : ils sortent (pas de code mort, `CLAUDE.md`). Le mécanisme 2 du catalogue des mécanismes, « Le prix d'un effet », se marque retiré par B229 | 1 (**B229**), 5 |
| C17 | L'ennemi seul | T | `EncounterSystem.alone` garde son rôle (le debug, `debug_actions.dart:269` ; le tutoriel, `tutorial_fixtures.dart:63`) : le m du nœud, sans champion, et toute la récompense du nœud. Le Gobelin seul de l'acte 1 rapporte toujours **28 XP** | 1 (A16, A24 du lot 1), 7 |
| C18 | La trace d'une rencontre | T | `Encounter` porte le m de l'acte (avant le nœud), la récompense du nœud et les places ; `EncounterRecord` et l'événement `encounter` écrivent `m` (de l'acte), `reward`, `places`, et par ennemi `m`, `k`, `champion`, `xp`, `gold` — plus `budget` ni `share` ; le logger de même (`combat_debug_logger.dart:41-59`) ; l'onglet du journal lit « m » au lieu de « budget » (`run_journal_controller.dart:53`, `:628` ; `debug_journal_tab.dart:229`) | 1 (**B233**), 5 |
| C19 | Les ratios gardés | T | `attackRatios`, `damping`, `hpBonus`, `champion` (dont `reveal`), `boss.minPlace`, `families` ne changent ni de clé ni de valeur ; la vue d'escorte divise toujours m par `champion.weight` (`champion_reveal.dart:212`) | 1 (**B233**) |

### 2.4. Le schéma de `encounters.json`

Les blocs sortis : `budget`, `price`, `revenue` ; dans `places`, `budgetPerPlace` et `minDivisor` ; dans `tiers`, `shareWeights` ; dans `tiers.weightCurve`, `blendFrom` et `blendSpan`. Les blocs neufs ou refaits :

```json
"coefficient": { "start": 1, "slope": 0.2, "slopeFactor": 2 },
"nodeMultipliers": { "normal": 1, "elite": 1.5, "boss": 2 },
"places": { "maxEvery": 2, "minEvery": 3 },
"tiers": {
  "openingActs": [6, 11, 16, 21],
  "nodeActOffsets": { "normal": 0, "elite": 3, "boss": 3 },
  "weightCurve": { "floor": 0.25, "fadeActs": 1, "decay": 0.9, "decayAfterActs": 8 },
  "openStep": 1
},
"reward": {
  "firstActs": [28, 61, 122, 176, 278],
  "base": 40,
  "perAct": 55,
  "nodeMultipliers": { "normal": 1, "elite": 1.5, "boss": 2 },
  "xpRate": 1,
  "goldRate": 0.26
}
```

Refusés au chargement, la clé nommée, comme aujourd'hui : une clé inconnue ou absente ; `start` et `slope` non strictement positifs ; `slopeFactor` sous 1 (la courbe reculerait) ; `maxEvery`, `minEvery`, `fadeActs` qui ne sont pas des entiers d'au moins 1 ; un décalage de nœud qui n'est pas un entier d'au moins 0 ; `xpRate` et `goldRate` non strictement positifs ; `firstActs` vide, non croissante ou au-dessus de la droite à l'acte suivant (les refus de l'ancien budget, déplacés). Les refus des blocs gardés restent.

### 2.5. Les valeurs attendues

Calculées hors du dépôt, sur les formules de C1, C5, C7 à C9 et C11 ; les tests les reprennent.

| Acte | m | élite | champion | boss | places | R | k tier 1 combat / élite | tiers du combat (%, t1 à t5) |
|:---:|---:|---:|---:|---:|:---:|---:|:---:|:---|
| 1 | 1,0 | 1,5 | 3,75 | 2,0 | 1 | 28 | 0 / 0 | 100 |
| 2 | 1,2 | 1,8 | 4,5 | 2,4 | 1 | 61 | 0 / 0 | 100 |
| 3 | 1,4 | 2,1 | 5,25 | 2,8 | 1-2 | 122 | 0 / 1 | 100 |
| 4 | 1,6 | 2,4 | 6,0 | 3,2 | 2 | 176 | 0 / 1 | 100 |
| 5 | **1,8** | 2,7 | 6,75 | 3,6 | 2-3 | 278 | 0 / 1 | 100 |
| 6 | **2,2** | 3,3 | 8,25 | 4,4 | 2-3 | 315 | 1 / 1 | 67/33 |
| 7 | 2,6 | 3,9 | 9,75 | 5,2 | 3-4 | 370 | 1 / 1 | 50/50 |
| 10 | 3,8 | 5,7 | 14,25 | 7,6 | 4-5 | 535 | 1 / 2 | 47/53 |
| 11 | **4,6** | 6,9 | 17,25 | 9,2 | 4-6 | 590 | 2 / 2 | 35/43/22 |
| 15 | 7,8 | 11,7 | 29,25 | 15,6 | 5-8 | 810 | 2 / 3 | 22/37/41 |
| 16 | 9,4 | 14,1 | 35,25 | 18,8 | 6-8 | 865 | 3 / 3 | 17/29/36/18 |
| 20 | 15,8 | 23,7 | 59,25 | 31,6 | 7-10 | 1 085 | 3 / 4 | 11/19/33/36 |
| 21 | 19,0 | 28,5 | 71,25 | 38,0 | 7-11 | 1 140 | 4 / 4 | **9/16/26/33/16** |
| 25 | **31,8** | 47,7 | 119,25 | 63,6 | 9-13 | 1 360 | 4 / 4 | 8/10/18/30/33 |
| 26 | 35,0 | — | — | — | 9-13 | 1 415 | 4 / 4 | — |

Places, acte par acte (min-max) : 1, 1, 1-2, 2, 2-3, 2-3, 3-4, 3-4, 3-5, 4-5, 4-6, 4-6, 5-7, 5-7, 5-8, 6-8, 6-9, 6-9, 7-10, 7-10, 7-11, 8-11, 8-12, 8-12, 9-13. L'élite de l'acte 3 lit les tiers de l'acte 6 : tier 2 à mi-poids (67/33).

Cas de récompense : un Gobelin seul, acte 1, combat : **28 XP, 7 or**. Deux ennemis au combat de l'acte 3 : **61 XP et 16 or** chacun. L'élite de l'acte 4, un champion (m 6,0) et un ennemi d'escorte (m 2,4), R = 264 : **189 et 75 XP, 49 et 20 or**. Le boss seul de l'acte 5 : **556 XP, 145 or**, ×3 au boss « XP ». Cas de stats : un Slime (18 PV) au combat de l'acte 4 : **26 PV** ; champion d'élite de l'acte 4 : **81 PV**.

Les m se calculent par sommes de doubles : un test les compare à `closeTo(…, 1e-9)`, jamais à l'égalité.

## 3. Ce qui ne doit pas changer

Ces tests gardent leur nom et leur règle. Ceux marqués † changent d'appel ou de fixture (un m posé au lieu d'une part, une composition au lieu de `share`), jamais d'attendu.

| Invariant | Test qui le garde (`test/unit/` sauf mention) |
|:---|:---|
| Le plateau, la réserve, l'empreinte | `test/encounter_system_test.dart` : « fitsOnBoard : cinq places et six ennemis », « boardEntrants : la file avance tant que sa tete tient, aucun ne passe devant », « empreinte : invocateur 2 places et 3 ennemis… », « fitsOnBoard : un invocateur dont les invoques reserves debordent… », « la somme des places ne depasse jamais maxEnemies » † |
| Le champion : entrant, uniforme, au milieu, l'ordre gardé | `test/encounter_system_test.dart` : « le champion est un entrant, assis a l indice ⌊n/2⌋ des entrants… », « le reste de l ordre et la reserve ne bougent pas… », « le champion est un entrant, et chacun peut l etre (B217) », « pas de champion hors de l elite » |
| Le boss seul, d'une place, un `boss_` écrit | `test/encounter_system_test.dart` : « le boss ne tire jamais un ennemi de moins d une place », « un boss_ garde ses stats ecrites » |
| Les familles d'effets (B226, B227) | `enemy_effect_family_test.dart` : ses douze tests, sur des instances à m et k posés |
| Le ratio de PV (B228), le ratio d'attaque (B226) | `test/encounter_system_test.dart` : « un ennemi boss_ garde ses PV ecrits », « un invoque prend le coefficient d attaque de son invocateur », « les PV prennent le fichier plus 0,7 du bonus de m… » † |
| La vue d'escorte, m / 2,5 | `champion_reveal_test.dart` : « PV, Puissance et pastilles a m / 2,5… » †, « l instance n est pas ecrite » †, « le 2,5 est lu de la donnee… » †, « les pastilles suivent les familles… » † |
| L'invocation | `summon_test.dart` : « l invoque prend le m de son invocateur » †, et les « invariant 1 » à « invariant 5 » et « invariant 7 » |
| Le tutoriel : 28 XP | `test/tutorial/tutorial_fixtures_test.dart:73` |
| La table d'XP | `xp_curve_data_test.dart` : « refuse une table absente ou vide », « refuse un palier nul ou negatif… », « refuse un palier non entier » ; `real_bundle_load_test.dart` : « la courbe d XP livree est celle de A27… » † |
| Le revenu hors du partage | `reward_controller_test.dart` : « handleVictory triples gold and xp for a doubleXp boss reward node », « un invoque ne rapporte rien », « le niveau du heros ne change plus le revenu » † |
| Le refus de `xp` et `gold` dans `enemy.json` | `enemy_revenue_fields_test.dart` |
| Le combat normal de l'acte 1 joue comme en `0.6.6` | `enemy_phase_characterization_test.dart` : ses traces « normal » sans diff (le filet y pose m = 1 lui-même) |
| Le chargement, l'éditeur | `real_bundle_load_test.dart` : « le registre se charge entierement depuis le vrai bundle » ; `content_editor/shipped_entities_round_trip_test.dart` |

## 4. Les risques

1. **La tâche à risque — un ennemi échappe à la nouvelle échelle.** L'ennemi du debug, un invoqué, un ennemi de la réserve ou un `boss_` garde un m de part ; un lecteur lit encore `share` ; le champion reçoit 2,5 deux fois, ou pas du tout. → **Tâche 2**, revue par tâche : chaque chemin qui pose un m (`compose`, `alone`, `summon`) testé sur une valeur de §2.5.
2. **Le partage de la récompense ment.** Un invoqué compté dans Σm, la réserve oubliée, le champion payé comme l'escorte : l'XP d'un combat ne vaut plus R × nœud. → **Tâche 2** : la somme des XP d'une composition vaut R × nœud, à un près par ennemi ; le cas de l'élite de l'acte 4.
3. **L'acte de tier de l'élite et du boss.** Un décalage appliqué au fondu mais pas à l'âge ni à k, ou au boss mais pas à l'élite. → **Tâche 2** : tier 2 à mi-poids à l'élite de l'acte 3 ; l'élite de l'acte 18 tire comme le combat de l'acte 21 (l'âge) ; k = 1 au tier 1 de l'élite et du boss de l'acte 3, 0 au combat.
4. **La menace des invocateurs** (aucun test ne la juge) : un invocateur ne paie plus ses invoqués, qui prennent son m. → **Aucune tâche** : le calibrage (B215) la lit sur la trace de la tâche 2. Le boss seul à m(a) × 2 (3,6 à l'acte 5) **n'est pas un risque** : ses ratios sont provisoires, les ennemis de tier boss de la `0.7.0` les remplaceront (le propriétaire, 08/12) ; on ne les calibre pas.
5. **Le filet cache un changement.** Les traces d'élite (acte 7) et de boss (acte 10) changent de valeurs ; un réenregistrement en bloc pourrait masquer un défaut de famille. → **Tâche 2** : le diff limité aux nombres que le m change (PV, coups, doses), les textes et l'ordre identiques.

## 5. Les tâches

Dans l'ordre ; chaque tâche finit sur `dart analyze` propre et `flutter test` vert : la tâche 1 ajoute le schéma neuf à côté de l'ancien, la tâche 2 retire l'ancien avec tous ses lecteurs. Revue par tâche pour la tâche 2 seulement (à risque) ; revue d'ensemble à la fin, sur le diff du lot.

### Tâche 1 — Les règles des rencontres

- **Fichiers** : `assets/data/encounters.json` ; `lib/models/data/encounter_rules_data.dart` ; `lib/models/data/xp_curve_data.dart` ; `lib/services/game_data_service.dart` ; sous `test/unit/`, `encounter_rules_data_test.dart`, `xp_curve_data_test.dart`, `xp_curve_fixtures.dart`, `shipped_data.dart`, `real_bundle_load_test.dart`, et les quatre tests qui construisent `XpCurveData` (`journal/run_journal_economy_test.dart:116`, `xp_scaling_test.dart:20` ; `test/tutorial/tutorial_prose_test.dart:110`, `test/widget/debug_drawer_test.dart:121`).
- **Comportement** : les blocs de §2.4 entrent **à côté des blocs sortis**, qui restent admis et lus jusqu'à la tâche 2. Le modèle porte la courbe du m (C1, C2) et la table R (C11), chacune lue par acte (R par `rewardAt`), les places (C5), les décalages de nœud (C6), la courbe des tiers (C7, C8), les deux blocs de multiplicateurs (C12), les taux ; `XpCurveData` reçoit `rewardAt` au lieu de `budgetAt` ; `tierWeightFaults` devient le garde de C10.
- **Tests** : « les regles livrees se lisent : m 1 a l acte 1, 1,8 a l acte 5, 2,2 a l acte 6, 4,6 a l acte 11, 31,8 a l acte 25 » ; « au-dela du dernier acte d ouverture, la pente reste la derniere : 35,0 a l acte 26 » ; « un acte d ouverture recalibre deplace la marche du m » ; « la table de recompense : 28 a l acte 1, 315 a l acte 6, 1 360 a l acte 25 » ; « chaque refus, nomme » (étendu aux clés de §2.4) ; « un ennemi d un tier sans acte d ouverture est refuse, l ennemi et le tier nommes » ; « la table d XP au-dela de l acte 15 suit la recompense » ; « les regles des rencontres se chargent, un acte d ouverture par tier livre » (`real_bundle_load_test.dart:241`, au lieu d'un poids).
- **Vérification** : `flutter test test/unit/encounter_rules_data_test.dart test/unit/xp_curve_data_test.dart test/unit/real_bundle_load_test.dart`.

### Tâche 2 — Le moteur sans budget, la trace et le filet (à risque, revue)

- **Fichiers** : ceux de la tâche 1 pour retirer l'ancien schéma ; `lib/game/systems/encounter_system.dart` ; `lib/models/enemy_instance.dart` ; `lib/game/controllers/combat_controller.dart` ; `lib/game/services/debug_actions.dart` ; `lib/tutorial/tutorial_fixtures.dart` ; `lib/models/data/enemy_data.dart`, `lib/models/enemy_intent.dart` (C16) ; la trace : `encounter_record.dart`, `combat_debug_logger.dart`, `run_journal_controller.dart`, `debug_journal_tab.dart` (C18) ; `test/encounter_system_test.dart` ; sous `test/unit/`, `reward_controller_test.dart`, `champion_reveal_test.dart`, `summon_test.dart`, `debug_actions_test.dart`, `pack_rules_test.dart`, `enemy_phase_data_test.dart`, `enemy_trait_test.dart`, `enemy_intent_test.dart`, `combat_debug_logger_test.dart`, `journal/run_journal_combat_test.dart`, `enemy_phase_characterization_test.dart`.
- **Comportement** : des fonctions pures, toutes sur les règles — le m d'un nœud (C3), les places d'un acte (C5), l'acte de tier d'un nœud (C6), le poids d'un tier à un acte de tier (C7, C8), k (C9), la récompense d'un nœud (C11, C12) ; `compose` tire les places, un tier et un ennemi par place à l'acte de tier, le champion comme aujourd'hui, pose sur chaque tiré son m, k, ses ratios et son XP et son or (C13) ; `alone` (C17). Sortent les blocs sortis de §2.4 (`PriceRules` avec `price`), les membres de C15 et C16 ; le refus de `xp` et `gold` (`enemy_data.dart:214`) ne parle plus de part. `Encounter` porte le m de l'acte, la récompense du nœud et les places ; la trace suit (C18), `LiveCombatView` porte le m de l'acte, l'onglet l'écrit « m 1.60 ». `EnemyInstance` perd `share` (champ, `copyWith`, JSON) ; `scaledEnemy` et `scaledShare` perdent leur paramètre. Le filet réenregistre une fois ses traces d'élite et de boss (risque 5), ses commentaires `:131-133` et `:326-330` réécrits.
- **Tests** (les groupes « Le budget et le nombre », « Les tiers », « Le partage » et « La place, le prix et le plateau » réécrits) : « le m d un noeud : 1,6 au combat, 2,4 a l elite, 3,2 au boss de l acte 4 ; 6,0 au champion » ; « les places tirees restent entre 1 + ⌊(a−1)/3⌋ et 1 + ⌊(a−1)/2⌋, acte par acte de 1 a 25 » ; « l elite tire ses places comme le combat de son acte » ; « un tier pese 0 a l ouverture − 1, la moitie a l ouverture, plein a l ouverture + 1 » ; « la projection a l acte 21 : 9/16/26/33/16 sur cinq tiers » ; « l elite et le boss lisent les tiers trois actes en avance : tier 2 a mi-poids a l acte 3 » ; « l elite de l acte 18 tire comme le combat de l acte 21 : 9/16/26/33/16 » ; « k : 0 au combat de l acte 5, 1 a l acte 6 ; 1 a l elite et au boss de l acte 3 » ; « un Slime au combat de l acte 4 a 26 PV ; champion d elite de l acte 4 a 81 PV » ; « l XP d une composition vaut la recompense du noeud, a un pres par ennemi, plateau et reserve compris » ; « l elite de l acte 4 : 189 et 75 XP, 49 et 20 or » ; « la recompense a son propre noeud : un m de boss a 3 laisse 556 XP au boss de l acte 5 » (C12) ; « un ennemi seul prend le m de son noeud et toute sa recompense : 28 XP pour le Gobelin de l acte 1 » ; « l ennemi du debug prend le m du noeud courant » (son attendu changé) ; dans `reward_controller_test.dart`, le groupe « le revenu suit le budget (A23 a A27) » devient « le revenu suit la table (B232) », mêmes nombres ; « logCombatInitialization ecrit le m de l acte, la recompense, les places, et le tier, m, k, XP et or de chaque ennemi » ; « la rencontre porte le m de l acte, les places, et m, k, XP et or de chaque ennemi » ; le filet, ses traces « normal » sans diff, le diff des autres borné aux nombres (risque 5). Sortent avec le prix de base : « le prix de base livre… », « un seuil suit la courbe… » (`encounter_rules_data_test.dart`), ceux du groupe « La place, le prix et le plateau » qui appellent `basePrice` ou `carriesEffect` (`encounter_system_test.dart:1000`), le Rat et le plateau gardés, « +6 une fois… » (`pack_rules_test.dart:252`), « une phase paie le prix d un effet… » (`enemy_phase_data_test.dart:336`), « carriesEffect : un trait suffit… » (`enemy_trait_test.dart:189`), « un ennemi qui perce porte un effet (B193)… » (`enemy_intent_test.dart:1628`), et les attentes sur `priced` (`enemy_intent_test.dart:1097`, `:1128`, `:1141`, `:1282`).
- **Vérification** : `flutter test test/encounter_system_test.dart test/unit/ test/tutorial/`.

### Tâche 3 — Le catalogue et le contrôle

- **Fichiers** : `docs/chantiers/chantier_bestiaire/catalogue_mecanismes.md`.
- **Comportement** : le mécanisme 2 du catalogue marqué retiré (C16).
- **Vérification** : `flutter test` (toute la suite), `dart analyze`, puis `grep -rnE "budgetAt|nodeBudget|basePrice\(|equivalentAct|[sS]hareWeights|carriesEffect|priced|xpPerBudget|goldPerBudget|budgetPerPlace" lib test` vide (la boutique garde son `basePrice`, sans parenthèse).

**Après le lot**, hors de ses tâches : la note `0.6.7` se complète par `patch-notes-writer` (étape 3.7) — son entrée « les cinq premiers actes gardent à peu près la menace d'aujourd'hui » et celle sur l'XP « chaque ennemi porte sa part » deviennent fausses ; `memory-bank-sync` remplace ADR-134 pour son moteur (B233) et corrige les fiches de règles 02-5 et 02-6 ; le compte rendu de la vague reçoit le lot 2.

## 6. Les options écartées

- **C1** : un m arrondi par acte — une marche fausse à l'acte 25 ; une table de m écrite acte par acte — 25 valeurs à recalibrer au lieu de trois.
- **C2** : une liste d'actes à elle pour la pente — deux sources pour les ouvertures, qui divergeraient au recalibrage.
- **C6** : le boss sans décalage — contredit B208 (« la règle des tiers de l'élite ») ; un décalage fractionnaire — B231 compte en actes.
- **C9** : k lu à l'acte seul — l'élite verrait un tier ouvert sans en voir les doses ; k gelé au tier tiré — contredit B210.
- **C10** : retirer le garde — un ennemi de tier 6 serait chargé et jamais tiré, sans faute.
- **C12** : un seul bloc de multiplicateurs — recalibrer le m du boss (B229) changerait sa récompense (B232).
- **C13** : Σm sur les seuls entrants — la réserve tuée ne rapporterait rien ; une répartition du reste d'arrondi — une règle de plus pour un écart d'un point.
- **C16** : garder `carriesEffect` et `priced` pour un usage futur — du code mort.
- **C17** : le debug à m 1 — un ennemi de debug ne ressemblerait à aucun ennemi du nœud.
- **C18** : garder `budget` dans la trace sous le nom de la récompense — il ne règle plus la menace ; un champ `nodeCoefficient` en plus — se déduit du type de nœud.
