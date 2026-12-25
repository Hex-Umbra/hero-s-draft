---
description: The tier-1 mechanisms of the bestiary (P-05 wave 4) — an enemy takes a place, whole or half ("place" 1 or 0.5), that the encounter composition counts against the act cap and that one board rule, EncounterSystem.fitsOnBoard, counts against a board of five places and six enemies, read by the combat opening and the reserve, a strict queue; an effect costs +6 to an enemy's combat rating, once, before the whole rating is multiplied by its place; an intent carries one or two effects, a strike then a follow-up (a status or a charge on the hero, lifesteal on the HP the strike took, gold theft into the thief's loot), each castable row declaring its role and whether it is priced; an enemy carries traits, dodge and riposte, permanent data rolled per hit inside the hero's strike during the hero's turn — dodge as step 0 of the shared damage pipeline, riposte after a landed hit on a living bearer, resolved by the enemy-side interpreter — with a per-resolution strike ledger so that a dodged hit applies nothing the card applies afterwards and Mage Mark skips a fully-dodging enemy; a trait log on EntityStats outside the save; seven new enemies and the gold-stealing Goblin; completes ADR-124, ADR-125 and ADR-118, amends ADR-028 and ADR-071
---

# ADR-127 — Les Mécanismes du Tier 1

### Statut

✅ Accepté — 2026-12-01 (P-05, le bestiaire ; décisions du propriétaire **B129 à B137** au
[cadrage](../../docs/possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md), §1.12, tranchées le
30/11, et **B138 à B145**, §1.13, tranchées le 01/12 sur maquettes — « Tout recommandé » ; avec B2 à
B7, B17 à B21, B28, B30, B44, B48, B49, B52 à B58, B71 acquises). **Vague 4 du
[chantier du bestiaire](../../docs/chantiers/chantier_bestiaire/README.md), le tier 1, livrée sur la branche
`feat/v0.6.4-bestiaire-tier-1`, en attente du test, de la PR, de la fusion et du tag du
propriétaire.** Rien n'en est dans `main`.
[Spec](../../docs/superpowers/specs/2026-12-01-p05-bestiaire-tier-1-design.md) (arbitrages A1 à A22,
deux tours, un arrêt sur huit questions P levé le même jour ; §11 dit ce que le lot périme) ; plans
[partie 1](../../docs/superpowers/plans/2026-12-01-p05-bestiaire-tier-1-partie-1.md) (D1 à D15, deux
tours) et [partie 2](../../docs/superpowers/plans/2026-12-01-p05-bestiaire-tier-1-partie-2.md) (D1 à D9,
un tour) ; [compte rendu](../../docs/superpowers/reports/2026-12-01-bestiaire-vague-4-compte-rendu.md),
ouvert (§2 : les arbitrages, O1 à O7 de l'orchestrateur, S1 à S7). Partie 1 `21a862bf`..`f0be2792`
(plan `1c77b1b6`), partie 2 `4d07e4e3`..`bf95aa56` (plan `99e06130`), sur l'ouverture `1eabd370` ;
note de version `674be80e`. Leurs motifs ne se recopient pas ici.

**Complète [ADR-124](ADR-124-le-langage-des-intentions.md)** : ses « extensions prévues » — la table
`castable` étendue, une intention à deux effets, un contexte de résolution, l'inventaire dans
`EnemyCast`. **Complète [ADR-125](ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)** sur la
ligne des statuts au-dessus de la tête : les traits en tête, toujours montrés (B136, qui amende B103).
**Complète [ADR-118](ADR-118-la-tranche-3-carte-de-degats-marque-et-source-de-vie.md)** : *Marque du
Mage* ne se pose pas sur un ennemi qui a esquivé tous les coups de la carte (B143). **Amende
[ADR-028](ADR-028-equilibrage-hybride-de-la-difficulte-et-systeme-de.md)** sur son point 4 — la
réserve ne borne plus cinq ennemis mais cinq places et six ennemis — et sur le score de menace, qui
gagne le prix d'un effet et la place. **Amende
[ADR-071](ADR-071-plafonnement-du-nombre-d-ennemis-par-acte-resoluti.md)** : le plafond de l'acte
compte des places, ses trois fonctions gardant leur nom et leurs valeurs. Chacun de ces ADR ne change
que de Statut. La règle de la Foudre d'[ADR-117](ADR-117-les-charges-elementaires.md) s'applique telle
quelle à une Foudre posée par une riposte (O2) : ADR-117 n'est pas amendé.

**Testé et validé par le propriétaire le 2026-12-01** — 28 tests sur 28, au
[fichier de tests manuels](../../docs/superpowers/reports/2026-12-01-bestiaire-vague-4-tests-manuels.md).
Sa seconde partie, la sélection du héros ([ADR-128](ADR-128-l-ecran-de-selection-du-heros.md)), est
livrée sur la même branche le 2026-12-02 ; la PR, la fusion et le tag attendent la vague entière.

**Fusionné dans `main` le 2026-12-02 par la PR #66** (`e2ccab96`), avec la vague 4 entière, et
**tagué `v0.6.4`** sur ce commit ; CI de `main` verte sur `a8d1468c` et release verte — constaté le
2026-12-03 à la porte d'entrée de la vague 5 ([README du chantier](../../docs/chantiers/chantier_bestiaire/README.md),
§4). Clos.

**Complété le 2026-12-04 par [ADR-129](ADR-129-les-mecanismes-du-tier-2.md)** (fusionné dans `main` le
2026-12-04 par la PR #67, tagué `v0.6.5`) : un trait
sans chance (`pack`) ; l'empreinte d'un invocateur et un seul chef de meute sur le plateau ; le prix des
invoqués ajouté à celui de l'invocateur ; plusieurs coups sur un seul `damage`.

**Amendé le 2026-12-08 par [ADR-134](ADR-134-le-moteur-de-la-difficulte.md)** (vague 7 du chantier du bestiaire, fusionnée dans `main` le 2026-12-09 et taguée `v0.6.7`) : **B211 remplace B130** — l'XP et l'or d'un ennemi suivent sa part du budget, `xp` et `gold` quittent les fichiers d'ennemis et le chargement les refuse ; le prix d'un effet (+6, une fois, × la place) reste, dans le prix de base. Le plafond de l'acte en places cède au nombre tiré.

**Amendé le 2026-12-09 par [ADR-136](ADR-136-la-difficulte-sans-budget.md)** (lot 2 de la vague 7, fusionné dans `main` le 2026-12-09 et tagué `v0.6.7`) : le prix de base et le prix d'un effet (+6, B58) sortent du moteur avec le budget (B229) — `EnemyData.carriesEffect` et la colonne `priced` de `EnemyEffect.castable` sont retirés ; l'XP et l'or d'un ennemi viennent de la table de récompense, au prorata de son m (B232). La place compte toujours au plateau et au tirage.

**Complété le 2026-12-12 par [ADR-138](ADR-138-le-soutien-et-les-ennemis-du-tier-4.md)** (vague 8 du chantier du bestiaire, dans `main` depuis le 2026-12-13, fusionnée et taguée `v0.6.8`) : une intention porte trois effets au plus — le deuxième et le troisième, deux altérations à durée sur le héros, distinctes.

**Complété le 2026-12-20 par [ADR-145](ADR-145-les-mecanismes-de-boss-portes-par-la-donnee.md)** (vague 2 du chantier des biomes) : deux traits neufs, `unearth` (le déterrement) et `toll` (le glas, qui frappe pendant le tour du joueur).

**Complété le 2026-12-22 par [ADR-147](ADR-147-l-abri-le-sac-et-la-porte-les-boss-du-donjon-en-donnee.md)** (vague 3 du chantier des biomes) : le trait `sack`, qui rend l'or volé au héros (B57 tient sans lui), et la dose de la riposte par phase, `perPhase`.

**Complété le 2026-12-23 par [ADR-149](ADR-149-les-tetes-la-loi-et-les-contrats-les-boss-des-enfers-en-donnee.md)** (vague 4 du chantier des biomes) : le trait `contracts`, un avantage tendu au héros contre une dette.

**Complété le 2026-12-26 par [ADR-151](ADR-151-les-cartes-du-heros-retournees-les-boss-des-abysses-en-donnee.md)** (vague 5 du chantier des biomes) : quatre traits neufs, `mirror`, `theft`, `seduction` et `crossing`.

### Contexte

Le tier 1 du catalogue demande des mécanismes que le langage des intentions avait prévus sans les
construire : un ennemi qui pose un statut ou une charge en frappant, qui se soigne sur les PV pris, qui
vole de l'or, qui esquive, qui riposte quand on le frappe, et des rats qui viennent par deux. Le moteur
de la vague 3 bornait une intention à un effet et le plateau à cinq ennemis ; le prix d'un ennemi
ignorait ce qu'il porte. La riposte se joue **dans le tour du héros**, au milieu de sa carte : elle
touche le chemin des cartes, que la vague 3 avait laissé sans diff.

### Décision

1. **La place.** `"place"`, `1` ou `0.5`, 1 par défaut, toute autre valeur refusée au chargement
   (`EnemyData.place`). Seul le Rat écrit une demie.

2. **La composition compte des places** (amende ADR-071). `generateEnemiesForLevel` borne la somme des
   places tirées à `maxEnemies` : un candidat doit tenir dans le budget restant et dans les places
   restantes. À l'acte 1, un Rat tiré ne laisse tirer qu'un autre Rat.

3. **Le prix d'un ennemi** : `(tier × 15 + PV / 4 + dégâts × 2 × (1 + crit)) + 6·[porte un effet]`,
   le tout `× place` (`EncounterSystem.effectPrice` = 6, fixe, qui ne suit pas l'acte). « Porter un
   effet » se lit une fois, `EnemyData.carriesEffect` : un trait, ou un effet admis par une ligne
   `priced` de la table ; la Puissance de l'Orc et l'Armure ne paient rien. Le Rat coûte 11,65 à
   l'acte 1, niveau 1 ; le Gobelin gagne 6. L'XP et l'or du tier 1 suivent B130 : l'XP au prix arrondi
   aux 5 du dessous, l'or à 5 + XP / 5 (le Rat : 10 et 7).

4. **Le plateau : cinq places, six ennemis au plus, une seule règle** (amende ADR-028).
   `EncounterSystem.fitsOnBoard` (`boardPlaces` = 5, `boardEnemies` = 6) et `boardEntrants`, lus par
   l'ouverture du combat et par la réserve : la file avance tant que sa tête tient, **aucun ne passe
   devant**. Le `5` écrit deux fois dans le contrôleur disparaît. Pour des ennemis d'une place, la
   règle rend celle d'avant (rejeu des 68 427 états atteignables : mêmes entrants). Le menu de debug
   garde son plafond de six ennemis, hors des places, lu sur `boardEnemies`.

5. **Une intention à deux effets : un coup, puis un complément.** `EnemyIntent.maxEffects` = 2 ; chaque
   ligne de `EnemyEffect.castable` dit son rôle, `CastableRole.lead` ou `follow`, et si elle a un prix
   (`priced`). Le chargement refuse un complément en tête, seul, ou après autre chose qu'un `damage` →
   `hero`, et deux `damage` (plusieurs coups : vague 5). Quatre lignes neuves, toutes `follow` et
   `priced` : `apply_status` → `hero` d'un statut (`poison`, `duration` exigée) ou d'une charge
   (`freeze`, `burn`, `shock`, `duration` refusée) ; `lifesteal` → `self` (un pourcentage, 1 à 100) ;
   `steal_gold` → `hero` (un or ≥ 1). Les compléments ont leur genre, `IntentFollow` (`afflict`,
   `drain`, `steal`), à côté d'`IntentKind` ; le nom d'une intention reste celui de son coup.

6. **Un contexte de résolution côté ennemi.** `EnemyEffectResolver.resolve` crée un `EnemyStrike` neuf
   par lancer : la frappe y écrit les PV que le héros a réellement perdus, Armure passée. `EnemyCast`
   reçoit l'inventaire. Trois stratégies de plus ou complétées : la branche `hero` d'`ApplyStatusStrategy`
   (une charge par `ChargeRules.pose`, un statut par `createStatus` puis `addStatus`), `DrainStrategy`
   (soigne de `(valeur × PV perdus + 50) ~/ 100`, la demie vers le haut, B140, borné aux PV max, rien
   sans PV perdus) et `StealGoldStrategy` (`InventoryController.loseGold`, qui retire au plus l'or du
   héros et rend ce qu'il a retiré ; l'or volé s'ajoute à `EnemyInstance.loot` et **est perdu**, B57).
   Les doses, le pourcentage et l'or sont tels qu'écrits : `effectiveEffect` ne touche que les `damage`.

7. **Les traits d'un ennemi.** Une liste `traits`, `EnemyTrait` scellé (`DodgeTrait`, `RiposteTrait`,
   `TraitKind`), permanente, portée dès l'entrée en combat — ni statut, ni durée. Leurs règles sont
   `EnemyTraitRules` (`dodgeChance`, `riposteOf`, `rolls`) ; `TraitSystem`, le répartiteur des passifs
   du héros, garde son nom. Refusés au chargement : un type inconnu, une chance hors de 1 à 100, deux
   traits du même type, `effects` sur une esquive, une riposte sans effet ou de plus d'un effet, un
   effet de riposte hors des lignes `apply_status` → `hero`. **Un porteur gelé garde ses traits** (B144).

8. **L'esquive est l'étape 0 du calcul partagé.** `DamagePipeline.dodges(chance)`, appelé dans
   `DamageEffectStrategy._strike` avant `calculate`, qui ne change pas : un jet par coup (chaque coup
   d'un multi-coups, chaque cible d'une carte de groupe, chaque éclaboussure). Esquivé, le coup n'existe
   pas : ni dégâts, ni `noteHit`, ni critique, ni riposte, ni vol de vie de *Vampirique* ; un coup
   esquivé sur la cible ne ricoche pas, une éclaboussure sur un esquiveur a son propre jet (B145). Le
   Poison et le Feu déjà posés ne s'esquivent pas. La frappe ennemie n'appelle pas `dodges` : le héros
   n'a pas de trait.

9. **Le registre des coups d'une résolution** (B138). `EffectResolver._resolveEffects` crée et rend un
   `StrikeLedger` par résolution — l'écho en est une seconde, registre et jets neufs — que reçoit
   `EffectStrategy.resolve` : `ApplyStatusEffectStrategy` ne pose rien sur un ennemi que le dernier effet
   de dégâts qui le précède a entièrement manqué ; ce qui précède tout coup, rune comprise, se pose.
   `resolveCard` garde son `bool` et verse dans un collecteur facultatif, `dodgedEnemyIds`, les ennemis
   qu'aucune résolution n'a touchés ; le contrôleur le passe à `PassiveEvent`, et `MageMarkPassive` ne
   marque pas un tel ennemi ni ne consomme son compteur (B143).

10. **La riposte se résout dans le coup du héros, juste après lui.** Dans `_strike`, si les dégâts du
    pipeline valent au moins 1, absorbés ou non (B133), si le porteur est encore vivant, relu après
    l'écriture (B135), et s'il a une riposte : un jet par coup (B132) ; réussi, ses effets passent par
    `EnemyEffectResolver.resolve`, le porteur pour lanceur, avant l'effet suivant de la carte, l'écho,
    les passifs, les reliques et le nettoyage des morts. Elle s'ajoute à ce que le slime pose en
    attaquant (B134). Dans ce lot, une riposte porte **un seul effet, un statut ou une charge sur le
    héros** ; une contre-attaque en dégâts est refusée jusqu'à son premier ennemi (A12). Un héros gelé
    par riposte voit sa rupture en attente, active à son tour suivant (B137).

11. **Le journal des traits.** `EntityStats.traitLog`, une `List<TraitKind>`, une entrée par esquive ou
    par riposte, gardé par `copyWith`, vidé par `clearCombatEffects`, **hors de `toJson`** — la règle
    de `chargeHits`. Flame le lit par différence (`triggerHitReactions`) : « Esquive ! », « Riposte ! »
    en vert des bonus ; `EnemyCard.updateStats` lit la hausse du `loot` et fait flotter « −N or »
    au-dessus du héros, l'or réellement retiré, rien pour un vol de 0. Le soin du Corbeau n'a pas de
    texte (B140). Aucun champ neuf sur `CombatState` ni `RunState`.

12. **Ce que le joueur lit.** Une pastille par effet : un complément prend l'icône et la couleur de
    `status:<id>` d'`effect_icons.json` (gardées en Dart dans `IntentPips`, un test les compare à la
    table), le vol de vie `favorite_rounded` vert, le larcin `paid_rounded` or ; sa valeur est nue (la
    dose, « 50 % » par `intentPercent`, l'or), la tête garde « +N ». Une phrase par intention, celle du
    coup prolongée par une clé par complément, en français et en anglais. **Les traits en tête de la
    ligne des statuts**, toujours montrés, parmi les trois icônes (`statusIcons(traits:)`, B136) ;
    `StatusReadout.ofTraits` et `ofLoot`, deux tons neufs (`ReadoutTone.trait`, `loot`) ; le butin 💰
    parmi les bonus ; une section « TRAITS » de la fiche, avant les bonus (B142, S3).

13. **Les outils.** L'onglet Ennemi de l'éditeur lit la table étendue et les traits (`traits[].type`,
    `traits[].effects[]`) ; l'onglet Combat du debug force la chance d'un trait d'une instance, 0 %,
    normale ou 100 % (`DebugActions.setTraitChance`, une copie de la donnée par
    `EnemyData.withTraits`).

14. **Les données.** Onze ennemis : sept neufs au tier 1 — `rat`, `slime_givre`, `slime_braise`,
    `slime_orage`, `araignee_venimeuse`, `corbeau_charognard`, `kobold_eclaireur`, 5 % de critique
    (B129) — et le Gobelin, qui ne change que d'intention : il vole 5 or par coup. Neuf sprites
    exportés (les sept, le Slime et le Gobelin redessinés). Le contrôle des sprites livrés admet, pour
    les ennemis seuls, une ombre vide (le Corbeau) et une créature jusqu'à 11 pixels sous son sol
    (l'Araignée) ; celui des héros garde sa règle stricte.

### Preuves dans le code

| Décision | Fichier |
|:---|:---|
| 1, 7 | `lib/models/data/enemy_data.dart` (`place`, `traits`, `carriesEffect`, `withTraits`), `lib/models/enemy_trait.dart` |
| 2, 3, 4 | `lib/game/systems/encounter_system.dart` (`effectPrice`, `boardPlaces`, `boardEnemies`, `fitsOnBoard`, `boardEntrants`), `lib/game/controllers/combat_controller.dart` |
| 5 | `lib/models/enemy_intent.dart` (`maxEffects`, `CastableRole`, `priced`, `needsDuration`, `IntentFollow`) |
| 6 | `lib/game/services/enemy_effects/enemy_effect_resolver.dart` (`EnemyStrike`, `EnemyCast.inventory`), `enemy_effect_strategies.dart`, `lib/game/controllers/inventory_controller.dart` (`loseGold`), `lib/models/enemy_instance.dart` (`loot`), `lib/game/controllers/combat/turn_phase_manager.dart` |
| 7, 8, 10 | `lib/game/systems/enemy_trait_rules.dart`, `lib/game/services/damage_pipeline.dart` (`dodges`), `lib/game/services/effects/strategies.dart` (`_strike`) |
| 9 | `lib/game/services/effects/effect_strategy.dart` (`StrikeLedger`), `lib/game/services/effect_resolver.dart`, `lib/game/systems/passives/passive_strategy.dart`, `passive_strategies.dart` |
| 11 | `lib/models/entity_stats.dart` (`traitLog`), `lib/game/components/entities/combat_entity.dart`, `enemy_card.dart` |
| 12 | `lib/game/systems/intent_texts.dart`, `status_readout.dart`, `ornament_layout.dart`, `lib/ui/widgets/hud/enemy_sheet_view.dart`, `enemy_sheet_panel.dart`, `lib/l10n/app_fr.arb`, `app_en.arb` |
| 13 | `lib/services/content_editor/entity_descriptor.dart`, `lib/game/services/debug_actions.dart`, `lib/ui/widgets/debug/tabs/debug_combat_tab.dart` |
| 14 | `assets/data/enemies/<id>/`, `test/unit/referential_integrity_test.dart` (`_spriteFaults`) |

Tests : `test/unit/enemy_trait_test.dart`, `enemy_trait_rules_test.dart` et `trait_log_test.dart`
(nouveaux) ; `test/encounter_system_test.dart` (le prix, les places, la règle de B130 sur les données
livrées) ; `test/unit/combat_controller_test.dart` (l'ouverture et la réserve) ;
`enemy_effect_resolver_test.dart`, `enemy_intent_test.dart` (les refus, les parcours de la table
étendus aux ripostes), les lecteurs. **2284 tests** (2165 à l'ouverture, 2279 après la partie 1),
`dart analyze` propre — vérifié le 2026-12-01 sur la branche à `90dbe053`.

### Conséquences

- **Le chemin des cartes a un diff, borné** : `_strike`, l'éclaboussure, `ApplyStatusEffectStrategy`,
  le paramètre `ledger` de `EffectStrategy.resolve`, le registre de `_resolveEffects`, le collecteur de
  `resolveCard`, `_afterCardPlayed`, `PassiveEvent`, `MageMarkPassive` ; aucune assertion du chemin du
  héros n'a changé.
- **Une ligne neuve de `castable` exige** son genre (`IntentKind` pour une tête, `IntentFollow` pour un
  complément), ses lecteurs et sa stratégie : les trois tests de parcours la lisent.
- **Laissés au catalogue ou aux vagues suivantes** : plusieurs coups, Faiblesse et Vulnérable posés par
  un ennemi (vague 5) ; une contre-attaque en dégâts ; le « +1 » de B56 ; la fuite du voleur ; le prix
  d'un effet, le budget et l'échelle des doses se réexaminent à la difficulté (B64, vague 7) — jusque-là,
  l'état transitoire du README du chantier, §3.
- **Lectures tenues** : la Foudre qu'une riposte charge se remet à 0 à la fermeture du tour du joueur,
  avant que personne ne frappe le héros (O2, ADR-117 tel quel) ; le Corbeau à ses PV max ne se soigne
  de rien.
- **Laissés pour plus tard** (revue d'ensemble de la partie 1, compte rendu §4) : le message de refus
  de `place` sans guillemets ; un trait forcé par le debug ne refait pas l'aller-retour JSON ;
  `morePill` ancré sur une troisième icône injoignable ; la composition « statuts + butin, traits à
  part » écrite deux fois ; le repli `Random()` de `StrikeLedger` sans lecteur ; `registry.enemies.first`
  est devenu l'Araignée dans douze lectures de test (D8, à épingler à la prochaine vague d'ennemis).
- **Aux tests manuels** : l'ombre du Slime neuf peu visible, le Corbeau peu contrasté sur le donjon et
  le cimetière (S7) ; les deux éclairs du Slime d'orage, que seule la couleur sépare dès 6 dégâts (M5).
- **Méthode** : aux Tasks 2 à 5, 7 et 8 de la partie 1, le code a précédé les tests sans rouge observé ;
  les revues ont vérifié que les tests discriminent.
- `docs/ROADMAP.md` ne change pas : P-05 se ferme à la clôture du chantier (arbitrage O4). Le
  catalogue des ennemis est tenu par l'orchestrateur.
