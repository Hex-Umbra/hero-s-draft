---
description: The difficulty engine (P-05 wave 7) — an encounter no longer reads the hero; its values live in a new flat document, assets/data/encounters.json, read by EncounterRulesData and encounterRulesProvider; the budget depends on the act and the node only (28, 61, 122, 176, 278 for acts 1-5, then 40 + 55 × (act − 1); ×1, ×1.5, ×2 for combat, elite, boss); composition in three steps — a count of places drawn between ⌈max/3⌉ and max = 1 + ⌊B_normal / 100⌋, a tier per place drawn on the tier life curve (fade-in from 80 to 120 % of a tier's opening budget, eight acts at full weight, then ×0.9 per act down to a 0.25 floor, read at the node's fractional equivalent act), then an enemy of that tier; the budget is shared by base price × tier weight (1 / 1.25 / 1.5), ×2.5 for the elite champion, drawn uniformly among the entrants and seated at the middle; m = share / base price scales HP and strike power; two effect families, read in EnemyInstance.effectiveEffect only — HP family × m, soft family + k (open tier steps) — from a table in encounters.json; the boss is one enemy on the whole budget, with at least one place; XP and gold per enemy are its share times a rate (1 XP and 0.26 gold per budget point), the xp and gold fields removed from enemy.json and refused on load; the XP table recomputed on the budget and extended past act 15; the run journal gains the peak, the max peak, the raw wear, the HP paid, the alert verdict and the classes block; replaces ADR-028 (the DDA), ADR-066, ADR-070, ADR-071, ADR-072; amends ADR-107, ADR-124, ADR-127 and ADR-129
---

# ADR-134 — Le Moteur de la Difficulté

### Statut

✅ Accepté — 2026-12-08 (P-05, le bestiaire ; décisions du propriétaire **B199 à B215** au
[cadrage](../../docs/possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md), §1.21, closes les 06
et 07/12, et **B216 à B221**, §1.22, tranchées le 08/12 sur maquettes ; avec B3/B28, B54, B57, B58,
B71, B175, B176, B178 acquises). **Vague 7 du [chantier du bestiaire](../../docs/chantiers/chantier_bestiaire/README.md),
la difficulté, livrée sur la branche `feat/v0.6.7-difficulte` le 2026-12-08 ; testée et validée par le propriétaire du 2026-12-08 au 2026-12-09 (29 sur 29 ; deux défauts hors cahier corrigés), fusionnée dans `main` le 2026-12-09 par la PR #77 (commit de fusion `0654c655`), taguée `v0.6.7` sur ce commit, CI de `main` et release vertes — close, constatée le 2026-12-09 dans la session de clôture.** Partie 1 de la vague ; méthode allégée
([ADR-133](ADR-133-la-methode-allegee-par-vagues.md)) : un seul
[fichier de lot](../../docs/chantiers/chantier_bestiaire/spec/vague_7_difficulte_lourd_spec.md), lourd (décisions
A1 à A38, §2.1 et §2.2 ; options écartées, §6) ;
[compte rendu](../../docs/superpowers/reports/2026-12-08-bestiaire-vague-7-compte-rendu.md) (§2.1 et
§2.2, S1 à S16) ; fiche de la [vague](../../docs/chantiers/chantier_bestiaire/vague_7_difficulte.md). Leurs motifs
ne se recopient pas ici. Livré avec [ADR-135](ADR-135-la-selection-du-champion-d-elite.md), sur la même
branche.

**Amendé le 2026-12-08 par B225** ([cadrage](../../docs/possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md),
§1.23), au playtest de la branche : le Rat tient une place entière et ne vient plus en paire — à
demi-place, il payait moitié prix, donc sa part lui donnait deux fois la menace payée. Le point 2 de la
décision (« un Rat complète sa place d'un Rat ») ne vaut plus pour aucun ennemi livré ; le prix fois
la place reste la règle ; d'une place, le Rat entre au tirage du boss (point 5) jusqu'à la `0.7.0`.

**Amendé le 2026-12-08 par B226** (même §1.23), au second playtest : un Paladin mort à la seconde élite
de l'acte 4, usure d'élite ≈ 39 % pour un plafond de 30 %. **À l'élite, les dégâts d'un ennemi ne
prennent que 0,8 de son m** : un ratio d'attaque par nœud (`attackRatios`, 1 / 0,8 / 1), lu par une
famille neuve, `attack` (la `value` d'un `damage`), et par la Puissance de frappe. PV, Armure, statuts et
charges gardent m entier ; le budget, la part, l'XP et l'or ne bougent pas. Le 0,8 est une valeur de
départ, à juger au calibrage (B215).

**Amendé le 2026-12-08 par B227** (même §1.23), au troisième playtest : à l'élite de l'acte 4, l'Araignée
venimeuse championne (m ≈ 8,5) posait 9 Poison par morsure ; l'armure arrêtait 89 % de ses coups, son
Poison seul prenait 81 PV sur 90 (usure d'élite ≈ 80 % pour un plafond de 30 %). **Le Poison et le Feu
d'un ennemi suivent la racine de m** : une famille neuve, `damped`, vaut arrondi(valeur × m^exposant),
l'exposant lu dans `damping.exponent` (0,5) et porté par `EffectFamilyTable.dampingExponent`. PV, Armure,
Brise-armure, coups et familles douces ne bougent pas. Conséquence assumée : une pose de Feu ne franchit
seule le seuil de 3 qu'à m ≥ 6,25 ; ailleurs, le seuil se franchit en cumulant attaque et riposte.

**Amendé le 2026-12-08 par B228** (même §1.23), au quatrième playtest (actes 1 à 4) : combats jugés
longs, 8 combats sur 10 à un seul ennemi aux actes 3 et 4, qui reçoit tout le budget (Rat boss de l'acte
4 à 159 PV). **Les PV d'un ennemi ne prennent que 0,7 du bonus de m** : coefficient de PV
= 1 + ratio × (m − 1), le ratio lu dans `hpBonus.ratio` (0,7), porté par l'instance (`hpBonusRatio`,
sauvegardé) et par `EncounterShare`. Puissance de frappe, Armure, Brise-armure, statuts, budget, part, XP
et or ne bougent pas ; un ennemi `boss_` garde ses PV écrits. La règle des places, qui tire le nombre
d'ennemis uniformément entre ⌈max/3⌉ et max, reste ouverte.
**B228 remplacé le 2026-12-09 par B235** ([ADR-136](ADR-136-la-difficulte-sans-budget.md), Statut) :
`hpBonus.ratio` vaut 1, les PV suivent m entier.

⚠️ **Remplacé en partie le 2026-12-09 par [ADR-136](ADR-136-la-difficulte-sans-budget.md)** (lot 2 de
la vague, B229 à B233, livré sur la même branche, fusionné et tagué avec elle), pour son moteur : le budget (point 2) ; les trois temps (point 3) — les places suivent
l'acte, les tiers se lisent à l'acte de tier du nœud au lieu de l'acte équivalent, le partage cède au m
posé, m(acte) × nœud × 2,5 pour le champion ; le boss sur m × 2 (point 5) ; l'ennemi seul et le debug
(point 6) ; la définition de k, lue à l'acte de tier (point 7) ; le revenu, sur la table de récompense au
prorata du m (point 8) ; la table d'XP, prolongée sur cette table au lieu du budget, mêmes nombres
(point 9) ; la trace d'une rencontre (point 10, sa dernière phrase) ; le prix d'un effet et le prix de
base. **Restent valables** : les valeurs en donnée (point 1, au schéma d'ADR-136) ; les familles d'effets
(point 7, hors k) et leurs amendements B226 à B228 ; le champion (point 4) ; le plateau et la réserve ; le
refus de `xp` et `gold` ; le journal (point 10, hors sa dernière phrase).

**Remplace** [ADR-028](ADR-028-equilibrage-hybride-de-la-difficulte-et-systeme-de.md) pour la difficulté
dynamique (la réserve reste, telle qu'ADR-127 l'a amendée),
[ADR-066](ADR-066-revision-du-scaling-de-difficulte-et-du-spawn-des.md),
[ADR-070](ADR-070-scaling-de-difficulte-en-escalier-geometrique-debl.md),
[ADR-071](ADR-071-plafonnement-du-nombre-d-ennemis-par-acte-resoluti.md) et
[ADR-072](ADR-072-resserrement-de-la-cadence-du-scaling-de-difficult.md) — au cadrage, **B203 remplace
B60** (la cadence de déblocage des tiers). **Amende** [ADR-127](ADR-127-les-mecanismes-du-tier-1.md) et
[ADR-129](ADR-129-les-mecanismes-du-tier-2.md) — **B211 remplace B130** pour le revenu —,
[ADR-124](ADR-124-le-langage-des-intentions.md) (point 6, l'échelle d'un effet) et
[ADR-107](ADR-107-trouvaille-et-progression.md) (la table d'XP, le terme de deck de la difficulté).
Chacun ne change que de Statut.

**Amendé le 2026-12-17 par [ADR-140](ADR-140-les-boss.md)** (vague 10 du chantier du bestiaire, dans `main` depuis le 2026-12-17, fusionnée et taguée `v0.7.0`) : l'ennemi au préfixe `boss_`, à ses stats écrites, quitte le moteur ; un boss se dit par `boss: "<lieu>"` et suit sa propre courbe.

**Amendé le 2026-12-19 par [ADR-143](ADR-143-la-difficulte-par-niveau.md)** (vague 1 du chantier des biomes, livrée sur la branche `feat/v0.7.1-moteur-des-biomes`, en attente du test, de la PR, de la fusion et du tag du propriétaire) : k se lit à l'acte même, sur le tier naturel de l'ennemi, et non plus à l'acte de tier du nœud ; le journal n'assouplit plus ses cibles qu'à l'acte 1 (B221).

### Contexte

Le budget d'un combat lisait le héros — sa puissance mesurée contre une puissance attendue, son niveau,
la qualité de son deck — et les ennemis grandissaient en puissance, ×1,35 et ×1,25 tous les deux actes
plus un pourcentage par niveau. Mesuré au cadrage et sur trois runs du journal
([rapport](../../docs/possible_upgrades/06-12-2026_rapport_journal_de_run_trois_runs_Opus5.md)) : le
prix grandissait plus vite que le budget, si bien qu'à l'acte 21 le moins cher du tier 2 ne tenait plus
dans un combat normal et que les tiers 4 et 5 ne seraient presque jamais sortis ; l'acte 6 empilait
trois marches ; les actes 1 et 2 étaient gagnés au premier tour ; seuls les dégâts suivaient l'échelle.
Les tiers 4 et 5 se construiront sur ce moteur (B69). Tâche à risque : qu'un ennemi échappe au partage.

### Décision

1. **Les valeurs en donnée** (A1 ; B215). Un document plat neuf, `assets/data/encounters.json`, chargé par
   `loadDocument` comme `xp_curve.json`, lu par `EncounterRulesData`
   (`lib/models/data/encounter_rules_data.dart`) et `encounterRulesProvider` ; ses blocs : `budget`,
   `nodeMultipliers`, `places`, `champion` (dont `reveal`, [ADR-135](ADR-135-la-selection-du-champion-d-elite.md)),
   `boss`, `price`, `tiers`, `revenue`, `families`. **Toutes ses valeurs sont des valeurs de départ**,
   calibrées par le propriétaire en jeu, avec le journal. Refusés au chargement : une valeur de famille
   sous 1, une courbe de budget qui recule ou dépasse la droite, un tier d'ennemi sans poids de part
   (`tierWeightFaults`).

2. **Le budget ne lit que l'acte et le nœud** (A2, A3 ; B199, B201). Actes 1 à 5 : **28, 61, 122, 176,
   278** — la menace d'avant, gardée (B199) —, puis **40 + 55 × (acte − 1)** ; ×1, ×1,5, ×2 au combat, à
   l'élite, au boss (`EncounterSystem.nodeBudget`). **Sortent du moteur** (A4) : le rapport de puissance,
   le niveau du héros et celui d'un ennemi, les facteurs d'acte, les multiplicateurs de PV et de dégâts
   (élite ×1,5, boss ×3), les plafonds par nœud, `getUnlockedTier`, `bossEnemyId`. `CombatScale` garde
   l'acte, le boss et l'élite, perd le niveau ; la fiche ennemie perd sa ligne « Niv. N » (A37).

3. **Trois temps** (B200).
   - **Le nombre, en places** (A5 ; B202, B3/B28) : un entier uniforme entre ⌈max/3⌉ et
     max = 1 + ⌊B_normal / 100⌋ (`placeRange`) ; l'élite tire sur le budget normal de son acte ; un Rat
     complète sa place d'un Rat ; le surplus en réserve, par `boardEntrants`, inchangé.
   - **Le tier d'une place** (A6, A7 ; B203, B216) : tiré sur les poids de la **courbe de vie**, parmi
     les tiers qui ont un ennemi tenant dans les places restantes, puis un ennemi uniforme de ce tier.
     Poids = fondu × max(plancher, 0,9^max(0, âge − 8)) ; fondu = (b/S − 0,8)/0,4 borné à [0, 1], le
     tier 1 sans fondu ; l'âge compté depuis l'ouverture du tier (actes **6, 11, 16, 21**), lu à l'acte
     équivalent du nœud, fractionnaire (`equivalentAct`, `tierWeight`) ; plancher **0,25** (B216).
     Une composition vide n'a pas de repli (A38, S5) : le tier 1 pèse toujours.
   - **Le partage** (A10, A11 ; B204, B205) : le **prix de base**, calculé une fois sur le fichier
     (`basePrice`), vaut (PV/4 + 5 × plus gros coup × (1 + critique) + 6 si l'ennemi porte un effet) ×
     place, + `max` × prix de base de l'invoqué — les poids 4, 5 et 6 au bloc `price` (S7). Part =
     budget × poids / Σ poids, poids = prix de base × poids du tier (1 / 1,25 / 1,5) ; **m** = part /
     prix de base ; PV et Puissance de frappe = arrondi(fichier × m), au moins 1 (`scaledEnemy`,
     `scaledShare`). m, la part, k, la marque et le revenu sont posés sur l'instance.

4. **Le champion** (A12, A13 ; B206, B217). À l'élite, un ennemi tiré uniformément **parmi les entrants
   du plateau** reçoit le poids ×2,5 ; `EnemyInstance.isChampion` le marque. À la composition, il prend la
   place d'indice ⌊n/2⌋ des entrants (B11) — l'écran : [ADR-135](ADR-135-la-selection-du-champion-d-elite.md).

5. **Le boss** (A14, A15 ; B208, B218). Un seul ennemi, tout le budget ×2, ses tiers par la courbe au
   budget du boss, d'une place au moins (`boss.minPlace`) ; un ennemi `boss_` (`isCustomBoss`) garde
   m = 1, k = 0 et ses stats écrites (S6). Le drapeau `isBoss` garde son sens (S8).

6. **Les invoqués et le debug** (A16 ; B175, B178). Un invoqué prend le m, le k et la table de son
   invocateur et ne rapporte rien ; l'ennemi du debug prend la part d'un ennemi seul au budget du nœud
   courant (`EncounterSystem.alone`, S9).

7. **Les deux familles d'effets** (A17 à A22, A35, A36 ; B210, B219). Une table au bloc `families`,
   seule source, par type de `castable` (et `statusId`) et par champ :
   - **PV** (× m, au moins 1) : la valeur de `damage`, `armor`, `break_armor` (B219), du Poison et du
     Feu (A35) ;
   - **douce** (+ k) : la valeur du Gel, de la Foudre et de la Puissance ; la durée de la Faiblesse et de
     la Vulnérabilité ;
   - **telle qu'écrite** : le vol de vie, `steal_gold`, `summon`, la valeur de la Faiblesse et de la
     Vulnérabilité, la durée du Poison (A36), `hits`, `pierce`, les chances de trait.

   **k** = (le tier 1 plus les seuils atteints par le budget du nœud) − tier de l'ennemi, au moins 0, au
   pas `openStep` (A19). Un seul point d'application, `EnemyInstance.effectiveEffect` (A22), qui lit m et
   k sur l'instance ; la Puissance de frappe, déjà × m, n'est pas comptée deux fois. La riposte passe par
   la même table (A20 ; `status_readout.dart` aussi, S11) ; la Puissance de meute reste fixe (A21).

8. **Le revenu suit le budget** (A23 à A26 ; **B211, qui remplace B130**, B220). L'XP et l'or d'un ennemi
   = arrondi(part × taux), **1 XP et 0,26 or par point de budget** (bloc `revenue`), posés à la
   composition (`xpReward`, `goldReward`) et sommés par `RewardController.handleVictory` ; le
   multiplicateur de niveau sort ; le ×3 du boss « XP » reste. **`xp` et `gold` quittent les 23
   `enemy.json`**, le modèle, l'instance sérialisée et le gabarit de l'éditeur ; **le chargement les
   refuse**. Le tutoriel lit la règle (un Gobelin seul à l'acte 1 : 28 XP).

9. **La table d'XP sur le budget** (A27 ; B211). Le seuil de l'acte a = 115 × B(a) / 28, aux 5 près —
   **115, 250, 500, 725, 1140, 1295, 1520, 1745, 1970, 2195, 2425, 2650, 2875, 3100, 3325** — ; au-delà de
   l'acte 15, 3 325 × B(a) / B(15), au lieu de répéter la dernière valeur. `XpCurveData` exige le budget
   (`budgetAt`) ; mesuré au lot : 2,12 niveaux à chaque acte.

10. **Le journal juge le pic et l'usure brute** (A28 à A34 ; B209, B212 à B214, B221). Le **pic** : le
    plus gros total de dégâts bruts, avant l'Armure, subi sur une phase ennemie, sur les PV max —
    cibles 10-25 / 20-40 / 25-50 % au combat, à l'élite, au boss, jugé sur la moyenne des pics de l'acte,
    une cellule « pic max » sans cible (S13). L'**usure brute**, sans soins déduits, les ticks de Poison
    et de Feu ennemis compris (S12) ; les **PV payés** pour une carte à part, l'usure nette sans cible.
    Les tours d'élite et de boss en **alerte** (`alert`, orange, jamais « hors cible »). Un bloc
    **`classes`**, vide, la classe du run affichée. Les actes 1 et 2 ne jugent que le « trop dur ».
    `power_ratio` reste, sa formule aux règles du journal ; `priceToBudget` sort. La trace d'une
    rencontre (`EncounterRecord`, `CombatDebugLogger`) écrit le budget, les places, le tier, la part, m et
    k de chaque ennemi, le champion.

### Preuves dans le code

| Décision | Fichier |
|:---|:---|
| 1 | `assets/data/encounters.json`, `lib/models/data/encounter_rules_data.dart`, `lib/services/game_data_service.dart` (`loadDocument`, `tierWeightFaults`, `encounterRulesProvider`), `lib/models/data/game_data_registry.dart` |
| 2 à 6 | `lib/game/systems/encounter_system.dart` (`nodeBudget`, `placeRange`, `equivalentAct`, `tierWeight`, `openTierSteps`, `basePrice`, `share`, `alone`, `compose`, `isCustomBoss`), `lib/game/controllers/combat_controller.dart` (`initializeCombat`, `scaledEnemy`, `scaledShare`, `summon`), `lib/models/combat_state.dart` (`CombatScale`), `lib/game/services/debug_actions.dart` |
| 7 | `lib/models/enemy_instance.dart` (`coefficient`, `openTierSteps`, `share`, `families`, `effectiveEffect`, `_byFamily`), `lib/models/enemy_intent.dart` (`withScaledFields`), `lib/game/systems/status_readout.dart` |
| 8, 9 | `lib/game/controllers/reward_controller.dart`, `lib/models/data/enemy_data.dart` (le refus de `xp`, `gold`), `lib/models/data/xp_curve_data.dart`, `assets/data/xp_curve.json`, `lib/services/content_editor/entity_descriptor.dart`, `lib/tutorial/widgets/tutorial_xp_widget.dart` |
| 10 | `lib/models/journal/difficulty_targets.dart`, `lib/game/systems/journal/` (`act_report_rules.dart`, `combat_tally.dart`, `encounter_record.dart`), `lib/game/controllers/run_journal_controller.dart`, `lib/game/services/combat_debug_logger.dart`, `lib/ui/widgets/debug/tabs/debug_journal_tab.dart`, `tool/run_journal/difficulty_targets.json` et son [README](../../tool/run_journal/README.md) |

Tests : `test/unit/encounter_rules_data_test.dart` (le document, chaque refus) ;
`test/encounter_system_test.dart` (le budget, les places, la courbe, le prix de base, le partage, le
champion, le boss) ; `enemy_effect_family_test.dart` (chaque famille à m ≠ 1 et k ≠ 0) ;
`enemy_revenue_fields_test.dart` (le refus de `xp` et `gold`) ; `reward_controller_test.dart`,
`xp_curve_data_test.dart`, `xp_scaling_test.dart` (le revenu, la table) ; `journal/` (le pic, l'usure,
l'alerte, les classes). Le filet `enemy_phase_characterization_test.dart` : ses traces normales sans diff.
**2615 tests** à la fin de la partie 1 (2568 à l'ouverture), `dart analyze` propre ; **2661** à la
livraison de la vague — vérifié le 2026-12-08 sur la branche à `48a74855`.

### Conséquences

- **Le moteur est prêt pour les tiers 4 et 5** : leurs seuils (actes 16 et 21) sont en donnée, leurs
  poids de part non (A9) — un ennemi d'un tier sans poids est refusé au chargement.
- **Le joueur voit** un nombre d'ennemis qui varie, un bestiaire qui se renouvelle, les actes 1 à 5 à la
  menace d'avant, une fin de run adoucie et l'élite menée par son champion.
- **Pour le calibrage** (B215 ; compte rendu, §2.3) : un ennemi seul prend tout le budget — un Slime
  d'élite à l'acte 7 monte à 392 PV et frappe 87 ; le boss seul de l'acte 6 frappe au-dessus de 80 ; le
  ×3 du boss « XP » sur un budget ×2 ; un Feu × m qui franchit une tranche de 3. L'unité d'XP (A25) est
  une valeur de départ signalée au propriétaire.
- **Gardés tels quels** (S16) : `xp_curve.json` se lit sur un budget plat si `encounters.json` est
  illisible — inatteignable, le démarrage échoue avant ; le catalogue des mécanismes cite la table des
  familles par lien, sans colonne.
- **La simulation figée** ([`_patterns/20-00`](../_patterns/20-00-simulation-de-l-economie-de-deck.md))
  lisait `xp` et `gold` dans `enemy.json` : elle ne tourne plus sur ces données, comme ADR-108 l'admet.
