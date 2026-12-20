### 3.4. `EffectResolver` — Résolution d'Effets de Cartes

**Type** : Classe statique utilitaire (`lib/game/services/effect_resolver.dart`).

**Méthodes principales** :

#### `canPlayCard(CardInstance, RunState, String? selectedEnemyId) → bool`
- Vérifie : `canAfford(card, heroStats)` — depuis la vague 5, la règle unique des coûts combinés,
  `CostRules.canPay` (mana courant, PV strictement supérieurs au coût en PV, Armure) —, carte
  non-status, carte ciblée → `selectedEnemyId` requis ([`_rules/03-14`](../_rules/03-14-couts-combines-croissance-et-multi-coups.md)).

#### `resolveCard(CardInstance, RunController, DeckNotifier, CombatController, String?, EffectRegistry, {Random? random, Set<String>? dodgedEnemyIds}) → bool`
1. Paie la carte par `consumeResource({mana, hp, armor})`, une seule écriture d'état (vague 5).
2. Lit la carte **telle qu'elle se joue** : `card.effective`, l'`EffectiveCard` que calcule l'applicateur
   unique — rareté (G1, G2) et runes comprises ([`_patterns/10-00`](10-00-architecture-du-systeme-de-forge-et-de-fusion.md) §10.4).
3. Itère sur `addedEffects` (les effets que les runes ajoutent : pioche de `quick`, mana d'`eco`,
   statuts des runes élémentaires), **puis** sur `effects` (les effets propres, à leur valeur jouée),
   chaque valeur passée telle quelle en `scaledValue`. **Le résolveur n'a plus aucun code de rune** —
   ni `switch` par id, ni bloc élémentaire, ni multiplicateur en ligne, ni armure de rune à part —
   [ADR-105](../_adr/ADR-105-moteur-de-runes-data-driven.md), qui complète
   [ADR-061](../_adr/ADR-061-strategy-pattern-pour-la-resolution-des-effets-de.md).
4. Délègue l'exécution de chaque effet à la stratégie correspondante enregistrée dans l' **`EffectRegistry`** sous `lib/game/services/effects/` :
   - **Strategy Pattern (Extensibilité)** : Au lieu d'un switch/case monolithique, le système instancie des classes implémentant l'interface `EffectStrategy`.
   - **6 Stratégies Spécifiques** :
     - `DamageEffectStrategy` : Gère le calcul des dégâts physiques/magiques (via `DamagePipeline`), l'application aux cibles (mono ou multi-ennemis) et les statuts associés. **Depuis la vague 4 du bestiaire** (livrée sur la branche `feat/v0.6.4-bestiaire-tier-1`, en attente du test, de la PR, de la fusion et du tag du propriétaire — [ADR-127](../_adr/ADR-127-les-mecanismes-du-tier-1.md)), son `_strike` — le **seul** coup du héros sur un ennemi, cartes et signatures, cible unique ou groupe, multi-coups et éclaboussures — tire d'abord l'**esquive** du défenseur (`DamagePipeline.dodges(EnemyTraitRules.dodgeChance(enemy))`) : esquivé, une entrée `dodge` au `traitLog` de l'ennemi, rien d'autre, et `_strike` rend 0 et qu'il a été esquivé ; une cible esquivée ne ricoche pas (B145). Porté, après l'écriture du coup, la **riposte** : si le pipeline a rendu au moins 1 et que le porteur relu est vivant, un jet de `EnemyTraitRules.riposteOf(enemy)` ; réussi, une entrée `riposte` au `traitLog`, puis `EnemyEffectResolver.resolve(EnemyCast(enemy.id, …), [effectiveEffect(e)…])`, l'inventaire et le catalogue des charges lus par `runController.ref`. Les jets lisent le `Random` du registre de la résolution.
     - `HealEffectStrategy` : Gère les soins prodigués avec prise en compte des chances critiques.
     - `ArmorEffectStrategy` : Traite la génération d'armure d'un effet de carte (`GainSource.card`) — la Maîtrise, elle, n'agit que sur les gains d'un passif ([`_patterns/03-3`](03-3-traitsystem-passifs-de-heros.md)), jamais sur ceux d'une carte.
     - `GainManaEffectStrategy` : Gère les gains de mana (restauration ou surcapacité temporaire).
     - `DrawEffectStrategy` : Déclenche la pioche de cartes dans le deck.
     - `ApplyStatusEffectStrategy` : Gère l'application d'effets de statut (buffs/debuffs) sur soi ou sur la cible, par `EntityStats.addStatus` ; la Puissance d'une carte porte la source `card:<id>`, tout autre statut aucune ([ADR-104](../_adr/ADR-104-un-statut-par-source-et-ratio-de-conversion.md)). Les statuts des runes élémentaires passent par elle — elle lit la cible de la carte : une Attaque `target: self` portant une rune élémentaire poserait le statut sur le héros (aucune carte livrée ; ADR-105, Conséquences). **Depuis la vague 7** (fusionnée dans `main` le 2026-11-18 par la PR #55 — [ADR-117](../_adr/ADR-117-les-charges-elementaires.md)), elle **aiguille** : un statut qui est une charge du catalogue (`chargeCatalogProvider`) passe par `ChargeRules.pose` — sur l'ennemi visé, sur chaque ennemi, ou sur le héros, chaque porteur avec sa piste —, les autres par `addStatus`. `DamageEffectStrategy` note à chaque coup le bonus de Foudre du défenseur (`ChargeRules.noteHit`, `EntityStats.chargeHits`) avant de lui appliquer les dégâts.

#### Le registre des coups d'une résolution, `StrikeLedger`

Vague 4, sur sa branche ([ADR-127](../_adr/ADR-127-les-mecanismes-du-tier-1.md), B138, B143) :
`_resolveEffects` crée un `StrikeLedger` (`lib/game/services/effects/effect_strategy.dart`) par
résolution — l'écho en est une seconde, registre et jets neufs —, le passe à chaque stratégie par le
paramètre `ledger` d'`EffectStrategy.resolve` (les stratégies autres que les dégâts et les statuts
l'ignorent) et le **rend**. Chaque effet de dégâts y note, par ennemi visé, si un coup au moins l'a
touché (`noteDamageEffect`). `ApplyStatusEffectStrategy`, sur une cible ennemie, ne pose rien sur un
ennemi que le dernier effet de dégâts qui le précède a entièrement manqué (`missedByLastDamage`) ; ce
qui précède tout coup — rune comprise — se pose. `resolveCard` garde son `bool`, et verse dans
`dodgedEnemyIds`, s'il est donné, les ennemis visés qu'aucune de ses résolutions n'a touchés
(`struck` moins `landed`) : le contrôleur seul le passe, jusqu'à `PassiveEvent`
([`_patterns/03-3`](03-3-traitsystem-passifs-de-heros.md)). Le registre porte aussi le `Random` des
jets des traits, celui de l'écho.

#### À côté : l'interprète côté ennemi, `EnemyEffectResolver`

> [!NOTE]
> **Deux lanceurs, un langage, deux registres** (vague 3 du bestiaire, fusionnée dans `main` le
> 2026-11-30 par la PR #64 — [ADR-124](../_adr/ADR-124-le-langage-des-intentions.md), qui complète
> [ADR-061](../_adr/ADR-061-strategy-pattern-pour-la-resolution-des-effets-de.md)). Une intention
> ennemie s'écrit avec les clés des effets de cartes (`CardEffect`), chaque effet enveloppé dans un
> `EnemyEffect` qui porte sa cible (`hero`, `self`). **Elle ne passe pas par `EffectResolver`**, dont
> les six stratégies lisent la run, la cible de la carte, ses runes, la Puissance orientée, l'écho et
> le vol de vie : `EnemyEffectResolver.resolve(EnemyCast, effects)`
> (`lib/game/services/enemy_effects/enemy_effect_resolver.dart`) les résout dans l'ordre, le lanceur
> relu à chaque effet, rien s'il a quitté le plateau. Son registre, `enemyEffectStrategies`
> (`enemy_effect_strategies.dart`), est une table constante :
>
> | Type | Stratégie | Couches appelées |
> |:---|:---|:---|
> | `damage` → héros | `StrikeHeroStrategy` | `DamagePipeline.calculate`, `ChargeRules.noteHit`, `RunController.takeDamage` — depuis la vague 5, une fois par coup de `hits`, tant que le héros vit ; depuis la vague 6, sur sa branche, avec `armorPiercePercent` = `pierce` ([ADR-132](../_adr/ADR-132-le-coup-percant-et-les-ennemis-du-tier-3.md)) |
> | `armor` → soi | `GainArmorStrategy` | `StatGains.apply` (`GainSource.enemyIntent`, sans règle de classe), `CombatController.updateEnemy` |
> | `apply_status` (`might`) → soi | `ApplyStatusStrategy` | `EffectResolver.createStatus` (source `StatusSource.enemy(id de la donnée)`), `EntityStats.addStatus` |
> | `apply_status` → héros *(vague 4)* | `ApplyStatusStrategy`, branche `hero` | une charge : `ChargeRules.pose(…, ChargeBearer.hero)` dans `run.updateHeroStats` ; un statut (`poison`) : `createStatus` sans source, `RunController.addStatus` |
> | `lifesteal` → soi *(vague 4)* | `DrainStrategy` | `(valeur × strike.hpLost + 50) ~/ 100`, borné aux PV max, `CombatController.updateEnemy` |
> | `steal_gold` → héros *(vague 4)* | `StealGoldStrategy` | `InventoryController.loseGold`, puis le `loot` du lanceur |
> | `break_armor` → héros *(vague 5)* | `BreakArmorStrategy` | `RunController.updateHeroStats` : l'armure moins `min(N, armure)`, rien d'autre |
> | `heal` → allié *(vague 8)*, → soi *(vague 9)* | `HealStrategy` | la cible lue sur l'effet : `intentTargetId` du lanceur, ou lui-même ; PV + valeur, bornés aux PV max, rien sans cible ni à 0 PV, `CombatController.updateEnemy` ([ADR-138](../_adr/ADR-138-le-soutien-et-les-ennemis-du-tier-4.md), [ADR-139](../_adr/ADR-139-les-degats-differes-l-elan-et-la-marque.md)) |
> | `apply_status` (`might`) → allié *(vague 8)* | `ApplyStatusStrategy`, branche `ally` | `addStatus` sur la cible, source = le lanceur |
> | `summon` → soi *(vague 5)* | `SummonStrategy` | `CombatController.summon(casterId)`, une fois par invoqué de `value` — le seul écrivain d'un invoqué ([ADR-129](../_adr/ADR-129-les-mecanismes-du-tier-2.md)) |
> | `apply_status` (`mark`) → héros *(vague 9)* | `ApplyStatusStrategy`, branche `hero` | `DamagePipeline.weakened` sur la valeur effective, puis `createStatus` et `RunController.addStatus` : le montant est figé ([ADR-139](../_adr/ADR-139-les-degats-differes-l-elan-et-la-marque.md)) |
> | `wind_up` → soi *(vague 9)*, `countdown` → soi *(vague 10)* | `AnnounceStrategy` | aucune : l'élan et le compte à rebours ne font qu'annoncer |
> | `devour` → allié *(vague 10)* | `DevourStrategy` | `CombatController.devour` : les PV courants de la proie, retirée sans mort ([ADR-140](../_adr/ADR-140-les-boss.md)) |
> | `bury` → héros, après un coup *(vague 2 des biomes)* | `BuryStrategy` | `CombatController.buryMarkedCard(casterId)` : la carte marquée part dans la fosse ([ADR-145](../_adr/ADR-145-les-mecanismes-de-boss-portes-par-la-donnee.md)) |
>
> Les types admis sont ceux de `EnemyEffect.castable`, la table de ce qu'un ennemi porte ; un test
> vérifie que chaque ligne a sa stratégie et chaque stratégie sa ligne. Le chemin des cartes n'avait
> aucun diff à la vague 3. La valeur reçue est déjà effective (`EnemyInstance.effectiveEffect`,
> [`_rules/03-3`](../_rules/03-3-pipeline-de-degats-centralise.md)).
>
> **Vague 4** ([ADR-127](../_adr/ADR-127-les-mecanismes-du-tier-1.md)) : une
> intention porte deux effets au plus, un coup puis un complément ; chaque ligne de la table dit son
> rôle (`CastableRole.lead` / `follow`) et son prix (`priced`). `resolve` crée un **contexte de
> résolution**, `EnemyStrike`, neuf à chaque lancer et passé à chaque stratégie
> (`resolve(cast, effect, strike)`) : `StrikeHeroStrategy` y écrit les PV que le héros a réellement
> perdus, lus avant et après `takeDamage`, que lit le vol de vie. `EnemyCast` reçoit
> l'**inventaire** (`TurnPhaseManager.resolveEnemyIntent`, et la riposte par `runController.ref`). La
> riposte passe par le même `resolve`, le porteur pour lanceur, pendant le tour du héros. Une ligne
> neuve exige son genre (`IntentKind` pour une tête, `IntentFollow` pour un complément), ses lecteurs
> et sa stratégie : trois tests de parcours la lisent. **Vague 8** : trois effets au plus (`EnemyIntent.maxEffects`), le deuxième et le troisième deux altérations à durée sur le héros ; `resolve` les enchaîne sans code neuf.

#### `DamagePipeline.calculate`
Le calcul des dégâts physiques, magiques et des intentions d'attaques ennemies est entièrement délégué à la méthode statique unifiée `DamagePipeline.calculate(initialDamage:, attackerStats:, defenderStats:, charges:)` dans `lib/game/services/damage_pipeline.dart` — le catalogue des charges est requis depuis la vague 7. 

Le calcul s'exécute selon les étapes logiques strictes suivantes :
1. **Faiblesse (Attaquant)** : Dégâts réduits de 25 % par point, 2 points au plus (`ProportionalStatus.weakness`, vague 5), puis arrondis — `DamagePipeline.weakened`, que la pose d'une marque lit aussi (vague 9).
1 bis. **Héros gelé (Attaquant)** : la rupture `weakenDealt` active de l'attaquant ôte encore son pourcentage, 50 % (`ChargeRules.weakenPercent`, vague 7), au même arrondi.
2. **Coup Critique** : Jet probabiliste basé sur `effectiveCritChance` de l'attaquant, plus le `critChanceBonus` de la carte — 0 par défaut, rempli par la rune *Précis* via `DamageEffectStrategy` ; les ennemis et le tutoriel passent 0 ([ADR-106](../_adr/ADR-106-fusion-egale-forge.md)). En cas de succès, dégâts multipliés par `critMultiplier` de l'attaquant et assignation à `true` de `lastActionWasCrit` sur l'attaquant pour guider le rendu des tremblements, flashs et particules de la couche Flame.
3. **Foudre (Défenseur)** : le bonus de la charge `amplifyHits` du défenseur, `ChargeRules.hitBonus` — +1 par point sous le seuil, +2 une fois chargé (vague 7 ; l'Électrocution ajoutait sa valeur brute).
4. **Vulnérabilité (Défenseur)** : Dégâts augmentés de 25 % par point, 4 points au plus (`ProportionalStatus.vulnerable`, vague 5), puis arrondis — le bonus de Foudre compris. `ProportionalStatus` ne porte plus que `vulnerable` et `weakness` : le Gel en est sorti à la vague 7.

Il retourne un tuple `(int finalDamage, bool isCrit)`.

**Statuts que fabrique `EffectResolver.createStatus`** — `poison`, `might`, `weakness`, `vulnerable`, `might_regen`, `mana_regen` (la *Source de Mana*, vague 6, [ADR-116](../_adr/ADR-116-canalisation-une-banque-de-mana.md)), `armor_regen`, `hp_regen` (la *Source de Vie*, buff, vague 8 sur sa branche, [ADR-118](../_adr/ADR-118-la-tranche-3-carte-de-degats-marque-et-source-de-vie.md)) et `mark` (la marque, vague 9 du bestiaire, sur sa branche) — re-lu le 2026-12-16 : `burn`, `freeze` et `shock` n'y sont plus depuis la vague 7, ce sont des charges, posées par `ChargeRules.pose`. Seule la branche `might` retient le paramètre facultatif `sourceId` (ADR-104). `strength` et `strength_regen`, que cette ligne citait, sont devenus `might` et `might_regen` avec [ADR-097](../_adr/ADR-097-puissance-unique-orientee-par-la-classe.md) ; `crit_chance` n'est pas fabriqué ici. **Le `name` que pose la fabrique est français** et ne sert plus à l'affichage de la croissance : depuis la vague 8, `CardRuleTexts._statusName` lit le nom de la charge, sinon la clé ARB `statusName` à sélection sur l'id — un test garde l'accord du nom français de la clé et de celui de la fabrique, pas celui des noms anglais (S4 du compte rendu de la vague 8).

**Depuis le lot 1 de P-44** (vague 5, fusionnée dans `main` le 2026-11-09 —
[ADR-111](../_adr/ADR-111-profondeur-lot-1-couts-croissance-multi-coups-statuts-proportionnels.md)) :
chaque effet reçoit son terme de croissance, `EffectResolver.scaleTerm` (`floor(ratio × source)`,
lu au moment de l'effet), et le premier `apply_status` de `mightRatio` non nul de la résolution
le bonus de statut, × son ratio (`CardEffect.mightShare`, `EffectResolver.statusBonusIndex`,
B236) ;
`DamageEffectStrategy` boucle sur `hits` et sur les cibles vivantes, Puissance par coup
`mightShare(bonus)` = `floor(bonus × mightRatio)`, éclaboussure à chaque coup, vol de vie une fois ; après les effets,
`resolveCard` tire l'écho sur un `Random` facultatif, injectable pour les tests, puis rembourse
*Transfusion*. Ordre complet : [`_rules/03-14`](../_rules/03-14-couts-combines-croissance-et-multi-coups.md) §3.14.5.
