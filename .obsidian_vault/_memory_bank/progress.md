# 📊 État du Projet & Progrès

> [!IMPORTANT]
> Ce fichier décrit **ce qui est construit**, jamais ce qui reste à faire — voir `docs/ROADMAP.md`. Une ligne de fonctionnalité : son nom, ses porteurs dans le code, une phrase, les liens vers ses fiches ; le détail vit dans la fiche. Plafonds : `.claude/skills/memory-bank-sync/check.mjs`. Version longue d'avant le 2026-12-09, avec le détail de chaque ligne : [archive](../_archive/2026-12-09-progress-avant-remise-au-format.md).

## Métriques

**Vérifié le 2026-12-26**

| Métrique | Valeur | Commande |
|:---|:---|:---|
| Tests automatisés (jeu) | 3036 au vert | `flutter test` |
| Fichiers de test | 250 | `find test -name "*.dart" \| wc -l` |
| Analyse statique | 0 erreur (`No issues found!`) | `dart analyze` |
| Fichiers Dart (`lib/`) | 440 | `find lib -name "*.dart" \| wc -l` |
| Lignes de code (`lib/`) | 98 473 | `find lib -name "*.dart" -exec cat {} + \| wc -l` |
| Fichiers de données | 226 | `find assets/data -name '*.json' \| wc -l` |
| Ennemis livrés | 77, dont quinze boss, en cinq lieux | `ls assets/data/enemies/*/enemy.json \| wc -l` |
| Tests de la logique du site | 20 au vert | `cd site && node --test` |
| Assertions du harnais CI | 57 au vert | `bash .github/scripts/test_scripts.sh` |
| Fichiers suivis sous `site/` | 16 | `git ls-files site/ \| wc -l` |

> [!NOTE]
> **Métriques re-mesurées le 2026-12-26 à `b606041e`**, à la livraison de la vague 5 des biomes, code et données inchangés à sa fusion ; les tests du jeu, à `8a285473`, dernier commit de code.
> Une métrique n'a qu'une valeur, la dernière mesurée : ses valeurs intermédiaires ne s'écrivent pas ici.
> L'état de chaque livraison (fusion, tag, CI, validation) est au §4.

> [!NOTE]
> **La version ne vit pas ici.** La version de référence se lit dans `pubspec.yaml`
> (champ `version:`) et dans la 1ʳᵉ entrée de `assets/data/patch_notes.json` — les deux
> sont écrits ensemble par le skill `patch-notes-writer`, seul propriétaire du numéro.
> La recopier dans ce fichier lui donnerait un second domicile et la ferait diverger
> au prochain patch note.

## 1. Fonctionnalités opérationnelles

### 💾 Sauvegarde (Autosave)

| Fonctionnalité | Fichiers clés | Détails |
|:---|:---|:---|
| Autosave à checkpoint carte | `SaveService`, `checkpointProvider`, `autosaveOrchestratorProvider` | `shared_preferences`, slot unique, JSON versionné (`schemaVersion`), à l'ouverture de chaque acte et à chaque nœud résolu, jamais en cours de combat — [ADR-146](../_adr/ADR-146-le-lieu-nomme-et-la-partie-sauvee-des-l-ouverture-d-un-acte.md) |
| Réhydratation des contrôleurs | `RunController.hydrate()`, `DeckNotifier`, `InventoryController` | Remplacement intégral de l'état depuis les données chargées, navigation directe vers `MapScreen` |
| Reprise depuis l'accueil | `HomeScreen` | Bouton « Continuer » (si `SaveService.hasSave()`), relu à chaque retour à l'accueil, confirmation avant écrasement — [ADR-146](../_adr/ADR-146-le-lieu-nomme-et-la-partie-sauvee-des-l-ouverture-d-un-acte.md) |
| Dégradation gracieuse du contenu manquant | `MissingSaveItem`, `SaveLoadResult.missingItems` | Élément supprimé du catalogue depuis la sauvegarde : retiré silencieusement, signalé nommément au chargement — [ADR-094](../_adr/ADR-094-echelle-de-rarete-explicite-et-runes-non-cumulables.md), [ADR-109](../_adr/ADR-109-signatures-hors-du-deck.md) |
| Chaîne de migration de schéma | `SaveMigrator`, `saveMigrator` (`lib/services/save_migrations.dart`) | Amène un blob ancien à la version courante (2) au lieu de l'effacer ; clé `run_save`, repli en lecture sur l'ancienne `run_save_v1` — [ADR-095](../_adr/ADR-095-passage-unique-des-gains-scission-des-puissances-et.md) |
| Évolutions de signature sauvegardées | `RunState.toJson`, `SignatureInstance.restore` | Vague 5 : clé `signatureEvolutions`, toujours écrite, des références `id:niveau` par signature — [ADR-114](../_adr/ADR-114-les-evolutions-de-signature.md) |
| Sauvegarde corrompue = échec total | `SaveService.load()` | JSON illisible ou `schemaVersion` absente/invalide → échec propre, pas de récupération partielle |
| Sauvegarde d'un build plus récent | `SaveFromNewerBuildException`, `SaveLoadResult.savedByNewerBuild` | Jamais effacée : conservée pour le build qui sait la lire, message dédié à l'accueil — [ADR-095](../_adr/ADR-095-passage-unique-des-gains-scission-des-puissances-et.md) |
| Run debug sans persistance | `SaveService._isDebugRun`, `debugRunProvider` | `save` et `clear` inopérants pendant une run debug, mode rabaissé au chargement — [ADR-087](../_adr/ADR-087-run-debug-declaree-au-lancement-et-verrou-de-persis.md) |
| Fin de run | `autosaveOrchestratorProvider` (`lib/game/controllers/checkpoint_controller.dart`) | Sauvegarde effacée au moment de la mort du héros, avant tout clic sur `DeathOverlay` ; `SaveService.save` refuse un héros mort — *corrections de fin de vague 8*, ADR-119 — vérifié le 2026-11-19, `grep -rn 'SaveService.clear' lib/` |

Design complet — [ADR-069](../_adr/ADR-069-systeme-de-sauvegarde-de-run-checkpoint-carte-refr.md),
amendé par [ADR-095](../_adr/ADR-095-passage-unique-des-gains-scission-des-puissances-et.md).

### 🗺️ Carte du Monde (World Map)

| Fonctionnalité | Fichiers clés | Détails |
|:---|:---|:---|
| Graphe Acyclique Dirigé (DAG) | `MapGeneratorService`, `MapNode` | 10 étages, largeur 2-5 nœuds, chokepoint étage central dynamique, repos garanti étage `floors-2`, trois nœuds de boss à l'étage final |
| Distribution et quotas équilibrés | `MapGeneratorService._randomNodeType`, `._balanceQuotas` | Probabilités par type (60% combat, 15% event, 10% shop, 10% rest, 5% elite) puis rééquilibrage par quotas |
| Anti-répétition et chokepoints forcés | `MapGeneratorService._optimizeMapTypes` | Interdit 3 nœuds Élite/Repos consécutifs ; étage central Élite forcé ; étage `floors-2` Repos forcé |
| Level Up différé sur la carte | `RunController`, `MapScreen`, `GameScreen` | Gains de niveau → `pendingDrafts` — [ADR-115](../_adr/ADR-115-le-choix-libre-des-evolutions-et-les-rideaux-de-la-carte.md) |
| Choix du boss et de sa récompense | `MapContentPlacer.placeBosses`, `MapNode.bossId`, `MapNodeWidget`, `RewardController`, `BossCardDraftScreen` | Trois nœuds, un boss nommé et montré par sa tête sur chacun (*vague 10*), récompenses différenciées par position (clonage, or/xp triplés, relique) — [_rules/02-5-2](../_rules/02-5-2-les-boss.md), [ADR-140](../_adr/ADR-140-les-boss.md) |
| Rencontre d'Échange de Reliques | `MapGeneratorService`, `InventoryController`, `RelicExchangeScreen` | Nœud `relicExchange` (Acte 5+), offre déterministe par seeded random, échange 3 reliques R-1 → 1 rareté R |
| Nœud Puits d'échange | `MapContentPlacer`, `MapNodeWidget`, `ForgeFusionScreen` | Nœud `forgeFusion` — il garde le nom de la Forge de Fusion qu'il remplace —, **garanti tous les trois actes** sur un combat ou un événement des étages 3 à 7 ; une rune d'une carte contre une autre,… — [ADR-106](../_adr/ADR-106-fusion-egale-forge.md), [ADR-074](../_adr/ADR-074-introduction-de-la-forge-de-fusion-procedurale-et.md) |
| Boucle des biomes | `BiomeRules` (`lib/game/systems/biome_rules.dart`), `RunState.biomeOrder`/`.biome`, `MapProgressionManager.openAct`, `run_location_providers.dart` | Un biome par acte, cinq par boucle, l'ordre fixe puis tiré au hasard, gardé avec la run ; les cinq sont faits, chacun a son lieu — [ADR-144](../_adr/ADR-144-le-biome-donnee-de-la-run.md), [ADR-153](../_adr/ADR-153-chaque-biome-a-son-lieu.md), [_rules/02-1](../_rules/02-1-generation-procedurale-de-carte.md) |
| Nom et annonce du lieu | `MapScreen`, `PlaceAnnouncement`, `RunState.actAnnounced`, `RunController.announceAct` | *Biomes, vague 2* : la carte se titre par le lieu joué et l'acte, et l'annonce une fois par acte — [ADR-146](../_adr/ADR-146-le-lieu-nomme-et-la-partie-sauvee-des-l-ouverture-d-un-acte.md) |
| Navigation et rendu | `RunController.travelToNode()`, `MapScreen` | Validation d'accessibilité, caméra centrée, widgets dédiés par type, barre d'XP HUD |

### 🧠 Contrôleurs (Riverpod)

| Fonctionnalité | Controller/Provider | Détails |
|:---|:---|:---|
| Modernisation Riverpod | Tous les providers | `Notifier`/`NotifierProvider` Riverpod 2.x, communication inter-contrôleurs via `ref.read`, immuabilité stricte de `CardInstance` — [_patterns/06-00](../_patterns/06-00-strategie-de-state-management.md) |
| Logique de Run (façade) | `RunController`/`runProvider` | Délègue à `PlayerStatsManager`, `MapProgressionManager`, `GoldManager` (`lib/game/controllers/run/`) ; persistance via `SaveService` et `lib/game/controllers/checkpoint_controller.dart`, `hydrate()` porté par `RunController` lui-même |
| Sélection du héros | `HeroSelectionNotifier`/`heroSelectionProvider`, `HeroSelection` (`lib/game/systems/hero_selection.dart`), `HeroSelectionScreen` | **un seul écran pour la classe, son passif et le deck de départ**, qui remplace `ClassSelectionScreen` et `StarterDeckDraftScreen` (B147) : le héros en pied, les statistiques en petites cartes, les… — [ADR-128](../_adr/ADR-128-l-ecran-de-selection-du-heros.md), [_patterns/05-1](../_patterns/05-1-ecrans-flutter.md), [_patterns/06-00](../_patterns/06-00-strategie-de-state-management.md) |
| Logique de Combat (façade) | `CombatController`/`combatProvider` | Délègue à `StatusEffectProcessor` et `TurnPhaseManager` (`lib/game/controllers/combat/`) |
| Services de rune payants | `GoldManager`, exposé par `RunController` | `sharpenRune` (un niveau, 50 or × niveau) et `exchangeRune` (le Puits, 50 or × niveau donné) — [ADR-106](../_adr/ADR-106-fusion-egale-forge.md), [ADR-107](../_adr/ADR-107-trouvaille-et-progression.md) |
| Règles de run | `RunState`, `PlayerStatsManager.applyRunRuleModifier` | `cardsPerTurn` (5). *Vague 3* : `maxHandSize` (stat de run, 10 au départ, lue par les six chemins de pioche), `extraCombatCards`, `eliteCardChanceBonus`, `extraBossRuneSharpens` (les trois reliques… — [_patterns/02-1](../_patterns/02-1-runcontroller-superviseur-global.md) |
| Progression XP | `RunController.gainXp()`, `PlayerStatsManager`, `xpCurveProvider` | Gains multiples, carry-over. *Vague 3* : le prix d'un niveau est une **table par acte** en donnée (`assets/data/xp_curve.json`, `XpCurveData`), le palier **dérivé de l'acte** à chaque lecture, jamais… — [_rules/06-00](../_rules/06-00-economie-de-jeu.md), [ADR-134](../_adr/ADR-134-le-moteur-de-la-difficulte.md), [ADR-136](../_adr/ADR-136-la-difficulte-sans-budget.md) |
| Échelonnement des ennemis | `EncounterSystem.scale`, `CombatController.scaledShare`, `EnemyInstance.hpCoefficientOf`/`.attackCoefficientOf` | Ni niveau d'ennemi ni lecture du héros : la force tirée du niveau, du tier et de l'acte × le nœud, sur les PV et la Puissance, et la hausse d'un promu — détail en §Combat |
| Piles de cartes | `DeckNotifier`/`deckProvider` | 5 piles logiques (Master, Draw, Hand, Discard, Exhaust), invariant de conservation asserté ; remélange à sec et arrêt net sur main pleine — [ADR-078](../_adr/ADR-078-assainissement-du-systeme-de-pioche-remelange-a-sec.md) |
| Économie, événements, boutique, récompenses | `InventoryController`, `EventController`, `ShopController`, `RewardController` | Or/reliques à charges, résolution d'événements, achat/clone/reroll boutique, tirage post-victoire — [_rules/03-9](../_rules/03-9-boutique.md), [_rules/06-00](../_rules/06-00-economie-de-jeu.md), [_rules/03-6](../_rules/03-6-systeme-d-evenements.md) |

### 🃏 Cartes et Deck

| Fonctionnalité | Implémentation | Détails |
|:---|:---|:---|
| Auto-Merge (3→1) | `DeckNotifier.mergeCards()`, `ForgeRuneRules`, `ForgeUpgradeDialog` | 3 copies même ID + rareté → 1 copie de la rareté suivante (`CardRarity.next`) — [ADR-106](../_adr/ADR-106-fusion-egale-forge.md) |
| Foil Unique Progressif | `PolychromaticBorder`, `UiCard` | Bordure polychromatique au survol, nombre de couleurs croissant avec les runes |
| Rareté Dynamique | `CardRarity.scaleValue`, `EffectiveCard` | Progression par rareté (common → legendary), ×1,2 à ×2,0 — [_rules/02-4](../_rules/02-4-progression-de-rarete-dynamique-et-fusion-int.md) |
| Catalogue de cartes | `assets/data/cards/`, `cards/<passif>/` | **58 cartes** — 9 neutres et 49 cartes de lot : six par passif de la tranche 1 (Rempart, Sang, Arcaniste), cinq par passif de la tranche 2 (Croisé, Vampire, Voile), 5, 5 et 6 pour la tranche 3… — [ADR-118](../_adr/ADR-118-la-tranche-3-carte-de-degats-marque-et-source-de-vie.md), [ADR-116](../_adr/ADR-116-canalisation-une-banque-de-mana.md), [ADR-117](../_adr/ADR-117-les-charges-elementaires.md), [_rules/02-3](../_rules/02-3-catalogue-de-cartes.md), [ADR-112](../_adr/ADR-112-forme-c-un-lot-de-cartes-par-passif.md), [ADR-109](../_adr/ADR-109-signatures-hors-du-deck.md) |
| Éligibilité d'une carte proposée | `CardData.isOfferable(activePassiveId)` | **Prédicat unique** (ADR-101) : boutique, trouvaille, draft de départ et pool du tutoriel — [ADR-109](../_adr/ADR-109-signatures-hors-du-deck.md), [ADR-112](../_adr/ADR-112-forme-c-un-lot-de-cartes-par-passif.md) |
| Effets et exhaust | `EffectResolver`, `CardEffect`, `CardInstance.exhaustsOnPlay` | damage/heal/armor/draw/gain_mana/apply_status |
| Coûts combinés, croissance, multi-coups | `CostRules.canPay`, `consumeResource`, `ScaleWith`, `EffectResolver.scaleTerm`, `DamageEffectStrategy` | Vague 5 (P-44 lot 1) : une carte de lot peut coûter des PV ou de l'Armure — [_rules/03-14](../_rules/03-14-couts-combines-croissance-et-multi-coups.md), [ADR-111](../_adr/ADR-111-profondeur-lot-1-couts-croissance-multi-coups-statuts-proportionnels.md) |
| Moteur de pioche | `DeckNotifier._drawInto`, `.drawCards`, `.startCombat`, `deckRandomProvider` | Remélange à sec (défausse → pioche uniquement si pioche vide), arrêt net à la main maximale |
| Signatures de classe | `SignatureData`, `SignatureInstance`, `CombatController.playSignature`, `CombatState.signaturesReadyOn`, `SignatureMedallion`, `SignatureDetail` | fusionnée le 2026-10-24. Deux par classe, hors du deck (`registry.signatures`, `RunState.signatures`, jamais sérialisées) ; jouables dès le premier tour de chaque combat depuis une barre à gauche du… — [_rules/02-2](../_rules/02-2-systeme-de-heros.md), [ADR-109](../_adr/ADR-109-signatures-hors-du-deck.md), [ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md) |
| Évolutions de signature | `SignatureEvolutionData`, `SignatureEvolutionRules`, `RunController.chooseSignatureEvolution`, `SignatureEvolutionScreen` | Vague 5 : tous les 5 niveaux du héros, chaque signature gagne une évolution de son pool (3 mineures, 4 majeures, 42 en tout), choisie parmi tout ce que le palier admet, sans tirage — [_rules/02-8](../_rules/02-8-evolutions-de-signature.md), [ADR-114](../_adr/ADR-114-les-evolutions-de-signature.md), [ADR-115](../_adr/ADR-115-le-choix-libre-des-evolutions-et-les-rideaux-de-la-carte.md) |
| Règle de tour joueur | `TurnPhaseManager.startPlayerCombat()`/`.startPlayerTurn()` | Moitié joueur du cycle, symétrique de `startEnemyTurn`/`endEnemyTurn` ; tour 1 et tour N+1 sur le même chemin ; nombre de cartes piochées piloté par `RunState.cardsPerTurn` (défaut 5) |
| Runes : fusion, affûtage, Puits | `DeckNotifier.addForgeUpgrade()`, `ForgeUpgradeDialog`, `SharpenRuneDialog`, `ForgeFusionScreen` | Onze runes sous `assets/data/forge_upgrades/` — [_rules/03-8](../_rules/03-8-systeme-de-forge-forge-de-fusion.md), [ADR-106](../_adr/ADR-106-fusion-egale-forge.md) |
| Moteur de runes en donnée | `CardDelta`, `EffectiveCard`, `ForgeRuneRules.isEligible`, `ForgeUpgradeData.boundLevel` | Une rune déclare son effet (`deltas`), son éligibilité (prédicat unique, exclusions symétriques) et son plafond (`maxLevel`, borné aux quatre endroits qui écrivent un niveau) — [ADR-105](../_adr/ADR-105-moteur-de-runes-data-driven.md), [ADR-106](../_adr/ADR-106-fusion-egale-forge.md), [ADR-107](../_adr/ADR-107-trouvaille-et-progression.md), [ADR-111](../_adr/ADR-111-profondeur-lot-1-couts-croissance-multi-coups-statuts-proportionnels.md), [ADR-117](../_adr/ADR-117-les-charges-elementaires.md), [ADR-116](../_adr/ADR-116-canalisation-une-banque-de-mana.md) |
| Draft (départ, montée de niveau) et suppression | `DraftScreen`, `HeroSelectionScreen` (`StarterDeckDraftScreen` avant la vague 4 bis), `StarterDraft`, `DeckNotifier.removeCardById()` | 3 choix à la montée de niveau, oubli au feu de camp — [ADR-112](../_adr/ADR-112-forme-c-un-lot-de-cartes-par-passif.md), [ADR-128](../_adr/ADR-128-l-ecran-de-selection-du-heros.md) |

### ⚔️ Combat

| Fonctionnalité | Implémentation | Détails |
|:---|:---|:---|
| Pipeline de dégâts et armure | `EffectResolver._calculateDamage()`, `EntityStats.takeDamage()`, `RunController.grant()` | Armure absorbe en priorité ; la Maîtrise (`EntityStats.mastery`) est appliquée au passif actif par `TraitSystem.dispatch` **avant** sa stratégie, `StatGains` n'a plus de règle spéciale —… — [_rules/03-2](../_rules/03-2-gestion-de-l-armure.md), [ADR-096](../_adr/ADR-096-passifs-partages-eligibilite-et-maitrise-hybride.md) |
| Fin de tour : synchronisation et double confirmation | `lib/ui/screens/game_screen.dart` | Phase synchronisée à l'entrée du tour joueur — [ADR-076](../_adr/ADR-076-synchronisation-synchrone-du-bouton-fin-de-tour.md), [ADR-065](../_adr/ADR-065-double-confirmation-de-fin-de-tour-avec-mana-resta.md) |
| Banque de mana de *Canalisation* | `ManaReserve` (`lib/game/systems/mana_reserve.dart`), `RunState.manaReserve`, `ManaReservePassive`, `ManaIndicator`, `ManaOrb`, `EndTurnSeal` | (D30) : le mana non dépensé passe en réserve à la fin du tour, jusqu'au Mana max + Maîtrise, et le tour suivant commence avec — [_rules/03-1](../_rules/03-1-gestion-du-mana.md), [ADR-116](../_adr/ADR-116-canalisation-une-banque-de-mana.md), [ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md) |
| Intentions ennemies et phase séquentielle | `EnemyIntent`, `EnemyEffect`, `EnemyEffect.castable`, `IntentKind`, `EnemyEffectResolver`, `CombatController.rollIntent()`/`.enemyActions()`, `EnemyActionCue`, `HerosDraftGame._playEnemyPhase()` | **le langage des intentions** : une intention est une liste d'effets aux clés des cartes, chaque effet portant sa cible (`hero`, `self`, `ally` depuis la vague 8) — [ADR-124](../_adr/ADR-124-le-langage-des-intentions.md), [ADR-127](../_adr/ADR-127-les-mecanismes-du-tier-1.md), [ADR-122](../_adr/ADR-122-un-combat-fini-ne-rouvre-aucun-tour.md) |
| Traits d'un ennemi : esquive et riposte | `EnemyTrait`, `EnemyTraitRules`, `DamagePipeline.dodges`, `DamageEffectStrategy._strike`, `StrikeLedger`, `EntityStats.traitLog`, `PassiveEvent.dodgedEnemyIds` | Un trait est une donnée permanente de l'ennemi, gardée gelé — [_rules/02-5-1](../_rules/02-5-1-mecanismes-des-ennemis.md), [_rules/03-3](../_rules/03-3-pipeline-de-degats-centralise.md), [ADR-127](../_adr/ADR-127-les-mecanismes-du-tier-1.md) |
| Mécanismes du tier 2 : coups multiples, Brise-armure, invocation, meute | `StrikeHeroStrategy`, `BreakArmorStrategy`, `SummonStrategy`, `CombatController.summon`, `EnemyData.summon` (`resolveSummons`), `EnemyInstance.summonerId`, `PackRules`, `EncounterSystem.footprint`, `CombatState.scale`/`.phaseActorIds`, `arcOrder` | **Plusieurs coups** (`hits` sur un coup, chacun résolu à part, sans plancher, « 3×2 ») — [_rules/02-5-1](../_rules/02-5-1-mecanismes-des-ennemis.md), [_rules/02-6](../_rules/02-6-equilibrage-hybride-budget-de-menace-et-reser.md), [ADR-129](../_adr/ADR-129-les-mecanismes-du-tier-2.md) |
| Choix d'intention | `EnemyIntent.weight`/`.when`/`.nameFr`, `IntentMode`, `IntentCondition`, `CombatController.rollIntent`, `intentRandomProvider`, `EnemySheetView` | Le cycle par défaut ; **le tirage pondéré** (`weight`, le dé `intentRandomProvider`) ; **la condition** (`when`, `can_summon`, `has_target` depuis la vague 8, l'état des ennemis au tirage) ; une intention annoncée ne change plus ;… — [ADR-130](../_adr/ADR-130-le-choix-d-intention.md), [ADR-132](../_adr/ADR-132-le-coup-percant-et-les-ennemis-du-tier-3.md) |
| Phases d'un ennemi | `EnemyPhaseData`, `EnemyData.phases`/`.allIntents`/`.intentsAt`, `EnemyInstance.phaseIndex`, `PhaseRules`, le setter de `state` de `CombatController`, `PhaseNotch`, `CombatEntity.wearSprite`, `EnemyCard` | Une clé `phases` à côté de la racine `intents` : un seuil `below` en % des PV max, une liste (tout mode), une icône, trois paires de textes, un sprite au besoin — [_rules/02-5-1](../_rules/02-5-1-mecanismes-des-ennemis.md), [ADR-131](../_adr/ADR-131-les-phases-d-un-ennemi.md) |
| Coup perçant | `EnemyEffect.pierce`, `IntentKind.piercingAttack`, `StrikeHeroStrategy`, `RunController.takeDamage(armorPiercePercent:)`, `PierceGlyph` | `pierce` (1 à 100 %) sur un `damage` vers le héros : la part ignorée de l'armure ne protège ni ne s'use, chaque coup d'un coup multiple perce, *Ferveur* ne reçoit que l'armure consommée — [_rules/03-2](../_rules/03-2-gestion-de-l-armure.md), [ADR-132](../_adr/ADR-132-le-coup-percant-et-les-ennemis-du-tier-3.md) |
| Interface des ennemis en combat | `EnemyIntentsPanel`, `IntentPips`, `EnemyHealthBar`, `ArmorVeil`, `StatusTabs`, `StatusReadout`, `EnemySheetPanel`, `EnemySheetView`, `InspectionVeil`, `HerosDraftGame.inspectEnemy` | Le panneau des intentions en trois colonnes (niveau, nom, pastilles), sans PV, une infobulle par rangée — [ADR-121](../_adr/ADR-121-l-interface-des-ennemis-en-combat.md), [_patterns/05-3](../_patterns/05-3-composants-flame.md), [_patterns/04-00](../_patterns/04-00-synchronisation-bidirectionnelle-flame-riverp.md), [ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md) |
| Marque de tier et carte d'ennemi | `TierMarkCatalog.shownFor`, `EnemyCard`, `TargetOutline` | La marque du tier sur la barre de PV, montée des tiers qu'un promu a gravis ; ni cadre ni fenêtre depuis la mise en scène — [ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md), [ADR-143](../_adr/ADR-143-la-difficulte-par-niveau.md) |
| Mise en scène du plateau | `SpriteMetrics`, `EntityZone`, `placeOnArc`, `BoardUnit`, `SilhouetteFx`, `EnemyCrest`, `HeroCrest`, `StatusDrawer`, `HerosDraftGame.inspect`, `CombatHud`, `SignatureMedallion`, `HandFrame` | **le bestiaire entre en scène** : les ennemis nus sur le décor, sans fond ni cadre (B101), la marque du tier sur leur barre — [ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md), [_patterns/05-3](../_patterns/05-3-composants-flame.md) |
| Soutien d'un ennemi | `TargetSelector`, `SupportRules` (`lib/game/systems/support_rules.dart`), `EnemyInstance.intentTargetId`, `HealStrategy`, `IntentKind.heal`, `IntentPips.supportMarks`, `BarMedallionPainter` | *Bestiaire, vague 8*, dans `main` depuis le 2026-12-13 : un effet vise un allié par un sélecteur en donnée (`most_wounded`, `strongest`), la cible choisie à l'annonce et redésignée à chaque écriture de l'état, soin et Puissance donnée, trois effets par intention, le médaillon et le « +N » — [ADR-138](../_adr/ADR-138-le-soutien-et-les-ennemis-du-tier-4.md), [_rules/02-5-1](../_rules/02-5-1-mecanismes-des-ennemis.md) |
| Dégâts différés : l'élan et la marque | `EnemyInstance.effectiveIntent`, `AnnounceStrategy`, `EnemyData` (`_checkWindUps`), `MarkRules`, `StatusFamily.deadline`, `TurnPhaseManager.strikeNextMark`, `CombatController.isCombatOver`, `HeroCrest.setCountdown`, `DebugActions.poseMark` | *Bestiaire, vague 9*, dans `main` depuis le 2026-12-16 : un coup annoncé deux tours avant, une marque qui frappe à date fixe, le soin de soi (`HealStrategy`), et un combat fini qui n'écrit plus — [ADR-139](../_adr/ADR-139-les-degats-differes-l-elan-et-la-marque.md), [_rules/02-5-1](../_rules/02-5-1-mecanismes-des-ennemis.md) |
| Boss | `EnemyData.boss`/`.hatching`, `BossCurve`, `EnemyValues`, `PhaseRules`, `CancelRules`, `DevourStrategy`, `CombatController.hatched`, `BossCard`, `BossCrest`, `BossBarLayout`, `placeAroundBoss` | *Bestiaire, vague 10* : une réserve de boss par lieu, une courbe de force à eux (amendée par [ADR-143](../_adr/ADR-143-la-difficulte-par-niveau.md)), des phases qui agissent quand elles commencent, l'éclosion, le Festin, le coup annulé, la barre en haut de l'écran — [ADR-140](../_adr/ADR-140-les-boss.md), [_rules/02-5-2](../_rules/02-5-2-les-boss.md) |
| L'enterrement, le glas et la chute | `PitRules`, `GravePit`, `TollBell`, `CollapseRules`, `FallenEnemy`, `GravePitBoard`, `TollCounter`, `BoneCard`, `VictoryHold` | *Biomes, vague 2* : les boss du Cimetière volent des cartes, frappent pendant le tour du joueur, tombent en pièces et se relèvent ; tout est donnée — [ADR-145](../_adr/ADR-145-les-mecanismes-de-boss-portes-par-la-donnee.md), [_rules/02-5-3](../_rules/02-5-3-les-mecanismes-des-boss-du-cimetiere.md), [_patterns/05-14](../_patterns/05-14-la-fosse-la-cloche-et-la-chute.md) |
| Le miroir, le vol, la Séduction et la traversée | `MirrorRules`, `TheftRules`, `SeductionRules`, `CrossingRules`, `GestureTable`, `EnemyInstance.announcing`, `MechanismBoard` | *Biomes, vague 5*, dans `main` depuis le 2026-12-26 : les boss des Abysses se servent des cartes et du mana du héros, en trois paliers (`share`) ; tout est donnée — [ADR-151](../_adr/ADR-151-les-cartes-du-heros-retournees-les-boss-des-abysses-en-donnee.md), [_rules/02-5-6](../_rules/02-5-6-les-mecanismes-des-boss-des-abysses.md), [_patterns/05-17](../_patterns/05-17-les-tableaux-des-mecanismes-et-le-decor-anime.md) |
| Fin du tour du héros en une fonction | `TurnPhaseManager.endPlayerTurn` | *Même vague* : l'obole, les passifs, les reliques, la défausse, dans cet ordre, hors de l'écran — [ADR-151](../_adr/ADR-151-les-cartes-du-heros-retournees-les-boss-des-abysses-en-donnee.md) |
| Allure d'un ennemi par classe | `EnemyLook`, `EnemyData.lookFor`, `byHeroClass` | *Même vague* : le Reflet a la silhouette du héros, ses images exigées pour chaque classe — [ADR-152](../_adr/ADR-152-le-decor-anime-les-animations-reduites-et-l-allure-par-classe.md) |
| Coup refusé sur une cible partie | `CombatController.canPlay` | *Même vague* : une carte ou une signature vers un ennemi qui n'est plus au combat n'est ni jouée, ni payée — [_patterns/02-2](../_patterns/02-2-combatcontroller-pilote-de-combat.md) |
| L'abri, le sac et la porte | `EnemyInstance.isSheltered`, `SackRules`, `PhaseRules.settle` (`cutsIntent`), `RiposteTrait` (`perPhase`) | *Biomes, vague 3* : les boss du Donjon s'abritent, volent l'or et le lancent, brûlent qui les frappe ; tout est donnée — [ADR-147](../_adr/ADR-147-l-abri-le-sac-et-la-porte-les-boss-du-donjon-en-donnee.md), [_rules/02-5-4](../_rules/02-5-4-les-mecanismes-des-boss-du-donjon.md) |
| Feu et Poison du héros à la fin du tour ennemi | `CombatController.closeEnemyPhase`, `RunController.strikeOwnStatuses`, `CombatState.phaseClosing` | *Même vague* : l'Armure restante les absorbe avant de retomber — [ADR-148](../_adr/ADR-148-la-fin-du-tour-ennemi.md) |
| Regard et pièces d'un ennemi | `enemy_gaze.dart`, `SpriteFacing`, `SpriteMetrics.mirrored`, `PieceRules`, `PieceStack`, `SackFlight` | *Même vague* : les ennemis des côtés regardent le héros ; la cage, le sac et le puits se dessinent à part — [_patterns/05-15](../_patterns/05-15-le-regard-et-les-pieces-d-un-ennemi.md) |
| Les têtes, la loi et les Contrats | `PartsRules`, `FaultRules`, `ContractRules`, `CombatState.divided`, `PartedBody`, `FaultScaleBoard`, `ContractBoard` | *Biomes, vague 4*, dans `main` depuis le 2026-12-23 : un boss fait de parties, une loi dont chaque faute pèse, un avantage signé contre une dette ; tout est donnée — [ADR-149](../_adr/ADR-149-les-tetes-la-loi-et-les-contrats-les-boss-des-enfers-en-donnee.md), [_rules/02-5-5](../_rules/02-5-5-les-mecanismes-des-boss-des-enfers.md), [_patterns/05-16](../_patterns/05-16-le-corps-la-balance-et-les-contrats.md) |
| Aide à tous les autres | `EnemyEffect` (cible `allies`), `skipUnless: has_others` | *Même vague* : une intention aide tous les autres ennemis à la fois ; annoncée et sans personne, elle est remplacée — [ADR-150](../_adr/ADR-150-aider-tous-les-autres.md) |
| Statuts et nettoyage des morts | `EntityStats.addStatus()`/`.tickStatuses()`, `CombatController._cleanDeadEnemies()` | Stacking, tick de durée, auto-sélection du prochain ennemi, trigger `onEnemyKilled` — [_rules/04-00](../_rules/04-00-alterations-d-etat-statuts.md), [ADR-104](../_adr/ADR-104-un-statut-par-source-et-ratio-de-conversion.md), [ADR-129](../_adr/ADR-129-les-mecanismes-du-tier-2.md) |
| La difficulté par niveau, les places, la récompense et la réserve | `EncounterSystem` (`scale`, `compose`, `alone`, `placeRange`, `nodeReward`), `EncounterRulesData`, `encounterRulesProvider` | La force d'un ennemi vient du niveau de l'acte, du tier tiré et de l'acte, jamais du héros ; toutes les valeurs dans `assets/data/encounters.json` — [ADR-143](../_adr/ADR-143-la-difficulte-par-niveau.md), [ADR-136](../_adr/ADR-136-la-difficulte-sans-budget.md), [_rules/02-6](../_rules/02-6-equilibrage-hybride-budget-de-menace-et-reser.md) |
| Les tiers par boucle et la promotion | `TierRules` (`lib/game/systems/tier_rules.dart`), `EnemyPromotion`, `tierLadderFaults` | Des parts de tiers relatives au niveau, une ligne par boucle, l'élite un tier plus haut ; un ennemi sous le plancher de l'acte revient promu, et ses invoqués avec lui — [ADR-143](../_adr/ADR-143-la-difficulte-par-niveau.md), [_rules/02-6](../_rules/02-6-equilibrage-hybride-budget-de-menace-et-reser.md) |
| Familles d'effets d'un ennemi | `EffectFamilyTable`, `EnemyInstance.effectiveEffect` | chaque champ d'un effet suit sa famille, une table en donnée (`families`) — [_rules/03-3](../_rules/03-3-pipeline-de-degats-centralise.md) |
| Sélection du champion d'élite | `EncounterSystem.compose`, `ChampionReveal` (`lib/game/systems/champion_reveal.dart`), `ChampionRevealEffect`, `ChampionAura`, `championRevealGuardProvider`, `canPlayerAct` | partie 2 : le champion (poids ×1,5 depuis le 2026-12-10, tiré parmi les entrants) **assis au milieu des entrants dans l'état** (B11) — [ADR-135](../_adr/ADR-135-la-selection-du-champion-d-elite.md), [_patterns/04-00](../_patterns/04-00-synchronisation-bidirectionnelle-flame-riverp.md) |
| Décomposition des écrans de combat/carte | `lib/ui/screens/map_screen.dart` (418 lignes), `lib/ui/screens/game_screen.dart` (524 lignes) — **vérifié le 2026-08-06** | Chantiers de refactoring Phase 2 achevés (god classes historiquement à 2471/1667 lignes) — [ADR-078](../_adr/ADR-078-assainissement-du-systeme-de-pioche-remelange-a-sec.md) |

### 🏆 Passifs et Traits de Héros

| Fonctionnalité | Implémentation | Détails |
|:---|:---|:---|
| Passifs data-driven | `assets/data/passives/` → `TraitSystem` | **9 passifs, 3 par classe**, liés à leurs héros par leur propre champ `classes` (absent = toutes), lus par le point d'accès unique `availablePassivesFor()`… — [ADR-096](../_adr/ADR-096-passifs-partages-eligibilite-et-maitrise-hybride.md), [ADR-097](../_adr/ADR-097-puissance-unique-orientee-par-la-classe.md), [ADR-099](../_adr/ADR-099-choix-du-passif-et-conditionnement-des-recompenses.md), [_rules/02-2](../_rules/02-2-systeme-de-heros.md), [ADR-112](../_adr/ADR-112-forme-c-un-lot-de-cartes-par-passif.md), [ADR-116](../_adr/ADR-116-canalisation-une-banque-de-mana.md), [ADR-118](../_adr/ADR-118-la-tranche-3-carte-de-degats-marque-et-source-de-vie.md), [ADR-128](../_adr/ADR-128-l-ecran-de-selection-du-heros.md) |
| Répartiteur de passifs | `TraitSystem.dispatch()`, `PassiveStrategies.byEffectType` | Vérifie le `trigger` déclaré, applique la Maîtrise au passif (`PassiveData.withMastery`, sur `value`, `duration` ou `threshold`), puis délègue à la stratégie de l'`effectType` — [ADR-061](../_adr/ADR-061-strategy-pattern-pour-la-resolution-des-effets-de.md), [_patterns/03-3](../_patterns/03-3-traitsystem-passifs-de-heros.md) |
| Règle de stat de classe et `ratio` | `StatRule`, `StatGains._convert`, `StatRuleLabel.describe` | La conversion d'Armure du Berserker vit dans son `class.json`. `ratio` borné à ]0, 1] (défaut 1), arrondi supérieur par gain (`convertedAmount`) — [_rules/02-2](../_rules/02-2-systeme-de-heros.md), [ADR-104](../_adr/ADR-104-un-statut-par-source-et-ratio-de-conversion.md) |
| Reliques à triggers | `RunController.applyRelics(trigger)` | 9 types de triggers (startOfRun → onEnemyKilled). *Vague 3* : 28 reliques (25 avant) — le *Registre des primes*, la *Sacoche du glaneur*, la *Meule*, trois règles de run symétriques ([`_rules/03-5`](../_rules/03-5-systeme-de-reliques.md)) |
| Reliques à charges | `RunController.applyRelicEffect()` | Croc Kunaï, Shuriken, Plume de Scribe, Encensoir — compteurs visuels via `StatusEffect` |

### 🈳 Internationalisation (i18n)

| Fonctionnalité | Implémentation | Détails |
|:---|:---|:---|
| UI localisée | `AppLocalizations` (ARB) | **Exceptions vérifiées le 2026-09-14** : libellés `JOUER`, `TUTORIEL`, `DICTIONNAIRE`, `PATCH NOTES` de `HomeScreen`, et outils de debug en français par choix (`_patterns/18-00` §18.5) — [_patterns/18-00](../_patterns/18-00-menu-de-debug-run-declaree-et-tiroir-ancre.md) |
| Modèles bilingues | `nameEn`/`nameFr` | **Plus aucun champ de texte visible monolingue** depuis la suppression de `SkillData` — [ADR-084](../_adr/ADR-084-suppression-de-la-chaine-de-competences-heroiques.md) |
| Statuts localisés | `StatusEffectsPanel`, `CardRuleTexts._statusName` | Traduction dynamique depuis identifiants techniques ; *Vague 8* : la ligne de croissance `targetStatus` nomme le statut par la clé ARB à sélection `statusName`, le nom de la charge s'il en est une |
| Langues supportées | `app_en.arb`, `app_fr.arb` | Français + Anglais |

### 🎨 Rendu, Design System et Jus Visuel

| Fonctionnalité | Implémentation | Détails |
|:---|:---|:---|
| Modularité Flame et cartes | `lib/game/systems/` (StateSync, CardAnimation, CombatVisual, Layout), `lib/game/components/widgets/` (`CardRenderer`, `CardInteractionHandler`) | `HerosDraftGame` et `CardComponent` en façades déléguant à des sous-systèmes |
| Système de design centralisé | `AppColors`, `AppSpacing`, `AppTheme` (`lib/ui/theme/`) | Thème dark/light complet, extensions `.color` sur les enums de rareté |
| Composants UI communs | `ScreenScaffold`, `PageHeader`, `GoldIndicator`, `UiCard` (`lib/ui/widgets/ui_card/`) | Arrière-plans/SafeArea/PopScope centralisés, factories `fromInstance`/`fromData` |
| Décomposition des god classes UI | `UiCard`, `CardComponent`, `MapScreen`, `GameScreen` | Refactoring Phases 2-3 achevé — historique dans `.obsidian_vault/_archive/2026-08-03-progress-historique.md` |
| Jus visuel de dégâts et impacts | `CardComponent`, `EnemyCard` | Secousses, rebond élastique, flashes de sprite, particules radiales |
| Système de mort et de stats synchronisé (Z-Sync) | `isPendingDeath`, `resolvePendingDeaths()`, `landCard()` | Diffère morts et stats jusqu'à l'impact de la carte animée ; plusieurs cartes peuvent voler à la fois — [ADR-013](../_adr/ADR-013-systeme-de-mort-et-de-stats-synchronise-z-sync.md) |
| Décor de lieu | `LocationCatalog`, `decorFitFor`, `LocationBackdrop`, `currentLocationProvider`, `DecorAnimationSprite` | Un décor de combat par lieu, les cinq, en 640 × 360, qui couvre l'écran centré et rogné, jamais lissé, celui du lieu de l'acte ; celui des Abysses est animé, sauf animations réduites — [ADR-152](../_adr/ADR-152-le-decor-anime-les-animations-reduites-et-l-allure-par-classe.md), [ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md), [ADR-144](../_adr/ADR-144-le-biome-donnee-de-la-run.md) |
| Texte flottant et HUD | `FloatingText`, `CombatHealthBar`, `CombatHud`, `ManaIndicator` | Textes néon thématiques, jauge HP dual-bar du héros — [ADR-121](../_adr/ADR-121-l-interface-des-ennemis-en-combat.md), [ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md) |
| Carrousel de reliques et Draft Reels | `RelicRewardCarouselOverlay`, `DraftCardReel` | Machine à sous PageView, célébration légendaire, masquage anti-spoil |
| Optimisations de rendu | `FloatingText`, `EffectIcon`, `CardComponent` | Suppression des `saveLayer` redondants, caching des layouts de texte |
| Tooltips et clarté de ciblage | `UiCard`, `CardComponent` | Doublement d'icônes pour cibles multiples, tooltips localisés focus-only |
| Barre de signatures et table d'icônes d'effet | `SignatureDetail`, `EffectIconTable`, `effect_style.dart` | Vague 5 : la colonne posée par un `RenderBox` qui connaît sa transformation, la liste de l'appui long dans un calque `OverlayPortal` — [_patterns/05-12](../_patterns/05-12-barre-de-signatures-bande-et-calque.md), [_patterns/05-13](../_patterns/05-13-table-d-icones-d-effet.md), [ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md) |
| Animations des charges élémentaires | `FrostShell`, `FrostVignette`, `FireBurst`, `Fireball`, `ChargeHalo` (`lib/game/components/visual_effects/`), `CombatVisualSystem.playFireWave` | Vague 7 : la gangue de l'ennemi gelé, qui se brise à son tour, et celle, pâle, du héros gelé, avec un givre aux coins — [_patterns/05-8](../_patterns/05-8-rendu-vectoriel-direct-sur-canvas-auras-senso.md), [ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md) |
| Médaillons de coût et multi-coups | `CardCostMedallion`, `CardTextRenderer` | Vague 5 : un médaillon PV (goutte rouge) et un médaillon Armure (écu d'acier) à côté du mana, rouges en combat quand la ressource manque ; `valeur×coups` ; la valeur jouée d'une croissance en combat |
| Layout de main et caméra carte | `LayoutSystem.layoutHand`, `HandFrame`, `MapScreen` | Arc circulaire adaptatif, caméra recentrée à chaque transition *Depuis la vague 3 bis* (ADR-125) : la main au repos (×0,8, B128) et la main remontée, des poses pures (`restingHandPoses`,… — [ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md), [ADR-126](../_adr/ADR-126-les-retouches-des-tests-de-la-mise-en-scene.md) |
| HUD de combat responsive | `GameScreen`, `CombatHud`, `HudLayout` | Redimensionnement automatique avec clamps anti-clipping *Depuis la vague 3 bis* ([ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)) : chaque élément à sa place de maquette × `u`, l'unité du HUD (`HudLayout.of`). |

### ✨ Charges Élémentaires et Statuts Proportionnels

| Statut | Implémentation | Effet Mécanique | Résolution |
|:---|:---|:---|:---|
| Feu (`burn`) — Vague 7, la Brûlure avant | `ChargeRules`, `TurnPhaseManager.startEnemyTurn`/`.resolveNextFireWave`, `FireWaveReport` | Charge à surcharge libre, seuil 3 : chaque tranche fait 4 par point au porteur et explose |
| Gel (`freeze`) — Vague 7 | `ChargeRules`, `EnemyInstance.skipsAction`, `DamagePipeline` (étape 1 bis) | Charge plafonnée, seuils 3 / 6 (boss) / 5 (héros), +1 à chaque gel, déclin −1 : l'ennemi gelé ne fait rien ; le héros gelé inflige 50 % de moins à son tour suivant. Hors du barème proportionnel depuis la vague 7 | À l'atteinte du seuil |
| Foudre (`shock`) — Vague 7, l'Électrocution avant | `ChargeRules.hitBonus`, `DamagePipeline` (étape 3), `EntityStats.chargeHits` | Charge à surcharge libre, seuil 3 : +1 par point à chaque coup reçu, +2 une fois chargé, jusqu'à la fin de la phase ; déclin −1 sous le seuil | À chaque coup, après le critique, avant Vulnérable |
| Vulnérabilité (`vulnerable`) | `DamagePipeline`, `ProportionalStatus.vulnerable` | +25 % de dégâts reçus par point, 4 points au plus (+50 % tout ou rien avant la vague 5) — [_rules/04-00](../_rules/04-00-alterations-d-etat-statuts.md) |

Les charges : un fichier chacune sous `assets/data/charges/`, une piste par porteur hors sauvegarde, quatre sortes de rupture en Dart, un cadre symétrique qu'aucun ennemi n'emploie encore — [`_rules/04-00`](../_rules/04-00-alterations-d-etat-statuts.md) §4.5, [ADR-117](../_adr/ADR-117-les-charges-elementaires.md). L'écran : [`_patterns/05-8`](../_patterns/05-8-rendu-vectoriel-direct-sur-canvas-auras-senso.md) §4.

### 🎓 Tutoriel Autonome

| Fonctionnalité | Implémentation | Détails |
|:---|:---|:---|
| Moteur local, zéro provider d'état | `TutorialEngine`, `TutorialMockState` | `ChangeNotifier` gérant la progression ; tranche persistante (classe, deck) + tranche scratch réinitialisée par étape — [ADR-081](../_adr/ADR-081-amendement-autonomie-tutoriel-zero-provider-etat.md) |
| 15 étapes interactives, choix de classe **et de son passif** en amont | `TutorialScreen`, `lib/tutorial/widgets/` | Guidage pas-à-pas depuis le choix de classe jusqu'aux reliques — [ADR-128](../_adr/ADR-128-l-ecran-de-selection-du-heros.md), [_rules/08-00](../_rules/08-00-systeme-de-tutoriel-autonome.md), [ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md) |
| Fixtures résolues contre le registre de données | `tutorial_loader.dart`, `TutorialFixtures` | `gameDataLoaderProvider` lu en un point unique ; cartes/ennemis/reliques affichés sont ceux du jeu (`CardInstance`, `EnemyInstance`), plus de valeurs recopiées à la main |
| Le tutoriel enseigne la classe choisie | `TutorialArmorWidget`, `TutorialPlayCardWidget`, `TutorialEngine.gainArmorForDemo` | Le gain d'Armure de démonstration passe par `StatGains.apply` et les `statRules` de la classe, jamais par une écriture directe |
| Ciblage double phase et info-bulles | `TutorialPlayCardWidget`, `TutorialCardsWidget` | Ciblage en deux temps, icônes vectorielles canvas et tooltips localisés |
| Responsivité | `LayoutBuilder`, `FittedBox`, `Wrap` | Ajustements multi-résolutions (mobile, web, desktop) |

### 🚀 Chaîne de Release et Site Vitrine

| Fonctionnalité | Fichiers clés | Détails |
|:---|:---|:---|
| Intégration continue | `.github/workflows/ci.yml` | `dart analyze`, `flutter test`, tests JS du site et harnais des scripts sur chaque push et PR |
| Release déclenchée par tag | `.github/workflows/release.yml` | Neuf jobs sur tag `v*.*.*` : builds web et Windows, déploiements, smoke test, pré-release GitHub, annonce Discord |
| Garde-fou de version | `.github/scripts/verify_version.sh` | Compare le tag à `pubspec.yaml`, `assets/data/patch_notes.json` et `site/_site/versions.json` **avant tout build** — [ADR-079](../_adr/ADR-079-chaine-de-release-declenchee-par-tag-et-garde-fou.md) |
| Site vitrine piloté par la donnée | `site/`, `site/_site/versions.json` | Trois pages sans étape de build ni dépendance npm ; jointure version → patch note **déclarée** par le champ `notes`, jamais dérivée de l'`id` — [ADR-080](../_adr/ADR-080-site-vitrine-pilote-par-la-donnee-et-jointure-decl.md) |
| Déploiement du site | `.github/workflows/site.yml` | rsync vers la racine confinée du VPS ; lançable seul pour une modification de contenu, sans release |

Structure détaillée — [fiche §15](../_patterns/15-00-chaine-de-release-et-site-vitrine.md).

### 🔊 Système Audio

| Fonctionnalité | Fichiers clés | Détails |
|:---|:---|:---|
| Directeur central | `AudioDirector.onMoment()`, `MusicConductor.onScene()` (`lib/services/audio/`) | Point d'entrée unique ; le code de jeu déclare un moment ou une scène, jamais un fichier |
| Mapping par données | `assets/data/audio.json`, `AudioData`/`SoundData`/`MomentSounds` | Chaîne de repli à 4 niveaux (son propre → type d'animation → défaut → silence) ; champ `sfx` optionnel sur `CardData`/`EnemyData`/`RelicData` |
| 22 moments de jeu | `GameMoment` | Branchés dans 13 fichiers ; `triggerHitReactions()` couvre à lui seul les 5 moments d'impact, héros et ennemis. Catalogue : [`_rules/09-1`](../_rules/09-1-catalogue-des-moments.md) |
| Lecture sans allocation | `SfxPool` / `AudioPool` (`flame_audio_backend.dart`) | Un réservoir de lecteurs pré-armés par fichier, monté au préchargement ; `playOnce` ne fait plus que réserver et relancer |
| Deux préchargements distincts | `AudioBackend.preload` / `.preloadMusic` | Réservoir pour les bruitages, octets seuls pour la musique — les deux chemins n'ont plus rien de commun |
| Rendu des coups sur la frappe | `CardAnimator.playAnimation(onImpact:)`, `HeroCard._pendingStats` | Nombres flottants et bruitages tombent quand la carte atteint sa cible, plus à la fin de l'animation |
| Backend silencieux par défaut | `SilentAudioBackend` (défaut), `FlameAudioBackend` (`main.dart` seul à le surcharger) | Les 295 tests antérieurs au chantier n'ont subi aucune modification |
| Musique par scène | `MusicConductor`, `MusicScene` (menu/map/combat/boss) | `onScene` idempotent, déverrouillage autoplay web au premier geste pointeur ; garde de disponibilité à cache négatif — une piste absente est silencieuse, pas bruyante |
| Réglages persistés | `AudioSettingsNotifier`, `SettingsService` | Clé `shared_preferences` dédiée, indépendante de `SaveService` ; écran `SettingsScreen` + coupure au HUD de combat |
| Bruitages complets, musique absente | `assets/audio/sfx/`, `assets/audio/music/` | 31 bruitages WAV, aucune musique MP3 (vérifié le 2026-12-10, `find assets -name "*.wav"`) ; état courant : `docs/ROADMAP.md` (P-46) |

Design complet — [ADR-082](../_adr/ADR-082-directeur-audio-central-et-mapping-par-donnees.md),
remplace [ADR-012](../_adr/ADR-012-absence-de-systeme-audio.md). Latence, disponibilité et
synchronisation — [ADR-083](../_adr/ADR-083-latence-et-synchronisation-du-chemin-de-lecture.md).
Chaîne de repli — [`_rules/09-00`](../_rules/09-00-systeme-audio.md), catalogue des moments —
[`_rules/09-1`](../_rules/09-1-catalogue-des-moments.md). Architecture —
[`_patterns/16-00`](../_patterns/16-00-architecture-du-systeme-audio.md).

### 🗂️ Architecture des Données (un fichier par entité)

| Fonctionnalité | Implémentation | Détails |
|:---|:---|:---|
| Une entité, un fichier | `assets/data/` | **221 entités**, lieux compris, re-comptées le 2026-12-26 (`find assets/data/<catégorie> -name '*.json'`) |
| Marques de tier et lieux | `TierMarkCatalog` (`tier_marks/`), `LocationCatalog` (`locations/<id>/`, `location.json` et ses images), `GameDataLoader.assetsMatching`/`fault` | Un tier d'ennemi sans marque, un lieu sans boss, un biome sans lieu ou l'inverse, une planche de décor mal découpée : refusés au chargement — [_patterns/17-00](../_patterns/17-00-chargeur-de-donnees-generique-et-motifs-de-che.md), [ADR-144](../_adr/ADR-144-le-biome-donnee-de-la-run.md) |
| Documents plats chargés | `GameDataLoader.loadDocument`, `XpCurveData`, `EffectIconTable` | La courbe d'XP passe par le chargeur — [_patterns/17-00](../_patterns/17-00-chargeur-de-donnees-generique-et-motifs-de-che.md) |
| Dossiers auto-suffisants | `classes/<id>/`, `enemies/<id>/` | JSON + image dans le même dossier ; ajouter un ennemi = créer un dossier. *Branche de la vague 4* : une classe range ses signatures sous `skills/`, plus ses cartes sous `cards/` |
| Chargeur générique par motifs de chemin | `GameDataLoader`, `EntitySource` (`lib/services/game_data_loader.dart`) | Le répertoire injecte l'appartenance ; les fautes s'accumulent et lèvent une fois ; `bundle` en paramètre comme seam de test |
| Section `assets:` générée depuis le disque | `tool/sync_assets.dart` | `--check` sort 1 sur dérive ; refuse de deviner sur un pubspec ambigu |
| Identité visuelle de classe en donnée | `HeroData.classCard`/`themeColor`/`iconPath`, `ClassAvatar` | Carte `classes/<id>/<id>.png`, couleur `#RRGGBB`, icône optionnelle — [ADR-090](../_adr/ADR-090-identite-visuelle-de-classe-portee-par-la-donnee.md), [ADR-128](../_adr/ADR-128-l-ecran-de-selection-du-heros.md), [_rules/02-2](../_rules/02-2-systeme-de-heros.md) |
| Récompenses de niveau en donnée | `assets/data/level_up_rewards/`, `LevelUpRewardData` | Neuf fiches — cinq tirables, quatre mythiques, séparées par `pool`, *Sagesse* et *Transcendance* comprises depuis la vague 3 (ADR-107) ; table `values` explicite par palier, **aucun multiplicateur en…** — [ADR-098](../_adr/ADR-098-recompenses-de-niveau-en-donnee-et-gabarits-a-tr.md) |
| Gardes permanentes de la structure | `real_bundle_load`, `referential_integrity`, `entity_id_convention`, `flame_image_prefix`, `sync_assets` (`test/unit/`) | Ligne de pubspec oubliée, dossier incomplet, id hors convention, collision de clés du cache d'images |

Règle de partage catalogue / configuration — [ADR-085](../_adr/ADR-085-regle-de-partage-catalogue-configuration.md).
Autorité du répertoire — [ADR-086](../_adr/ADR-086-autorite-du-repertoire-avec-expiration-de-la-toler.md).
Structure — [`_rules/07-00`](../_rules/07-00-architecture-des-donnees.md), mécanique —
[`_patterns/17-00`](../_patterns/17-00-chargeur-de-donnees-generique-et-motifs-de-che.md).
**Coût de démarrage relevé le 2026-09-05** : 72 lectures de bundle en **53 ms** en profile,
contre un seuil d'alerte de 200 ms. ⚠️ Mesure ponctuelle du chantier : **aucun test ni banc du
dépôt ne la reproduit ni ne garde ce seuil** — une régression de démarrage passerait au vert.

### 🛠️ Outils de Développement (build de debug seulement)

| Fonctionnalité | Fichiers clés | Détails |
|:---|:---|:---|
| Run debug déclarée au lancement | `debugRunProvider`, `HomeScreen._startDebugRun` | Bouton « RUN DEBUG » ; la run ne persiste rien et `DebugActions` refuse d'agir hors d'elle — [ADR-087](../_adr/ADR-087-run-debug-declaree-au-lancement-et-verrou-de-persis.md) |
| Tiroir de debug | `DebugDrawer`, `lib/ui/widgets/debug/tabs/` | Ancré au bord gauche : Héros/Run/Deck/Reliques sur la carte, Combat seul en combat — [ADR-088](../_adr/ADR-088-tiroir-de-debug-ancre-et-sortie-de-combat-par-sa-pr.md), [ADR-100](../_adr/ADR-100-console-de-contenu-vocabulaire-du-moteur-et-ident.md), [_patterns/18-00](../_patterns/18-00-menu-de-debug-run-declaree-et-tiroir-ancre.md) |
| Journal de run | `RunJournalController` (`runJournalProvider`), `ActReportRules`, `DifficultyTargets`, `DebugJournalTab` | **Fusionné dans `main` le 2026-12-07 par la PR #76** (`932081df`), hors des vagues : huit types d'événements par run dans un `.jsonl` ; **en release aussi depuis la PR #81** (`ebc938fd`) — interrupteur et export en zip dans les Paramètres, les 100 plus récents gardés ; *biomes, vague 1* : le biome, la boucle, le niveau et le tier voulu de chaque ennemi — [_patterns/18-1](../_patterns/18-1-journal-de-run.md) |
| Éditeur de contenu | `ContentEditorScreen`, `lib/services/content_editor/` | Créer ou modifier une entité des **11 catégories** — [ADR-109](../_adr/ADR-109-signatures-hors-du-deck.md), [ADR-112](../_adr/ADR-112-forme-c-un-lot-de-cartes-par-passif.md), [ADR-117](../_adr/ADR-117-les-charges-elementaires.md), [ADR-089](../_adr/ADR-089-editeur-de-contenu-seam-disque-et-validation-totale.md), [ADR-092](../_adr/ADR-092-formulaire-infere-du-document-et-ressources-liees.md), [ADR-093](../_adr/ADR-093-habillage-editeur-jetons-nommes-et-contrat-de-choix.md) |
| L'éditeur au niveau de P-41 | `entity_descriptor.dart`, `class_recipe.dart`, `entity_validator.dart` | `statRules` borné au vocabulaire **lu sur `StatRule`** (`"mode": "convrt"` refusé) — [ADR-100](../_adr/ADR-100-console-de-contenu-vocabulaire-du-moteur-et-ident.md) |
| Accès | `HomeScreen` | Colonne de debug à droite du menu joueur, sous `kDebugMode` — [ADR-091](../_adr/ADR-091-menu-d-accueil-quitter-par-plateforme-et-retrait-du.md) |

Architecture — [`_patterns/18-00`](../_patterns/18-00-menu-de-debug-run-declaree-et-tiroir-ancre.md), [`_patterns/18-1`](../_patterns/18-1-journal-de-run.md),
[`_patterns/19-00`](../_patterns/19-00-editeur-de-contenu-seam-disque-validation-ecriture.md) et [`_patterns/19-5`](../_patterns/19-5-editeur-de-contenu-interface.md).

**Hors build** — `tool/simulations/d26_economy_sim.dart`, entré dans `main` le 2026-10-01 : la
simulation de l'économie de deck, qui a mesuré les valeurs retenues par le brainstorm v3, avec sa
dernière sortie complète à côté d'elle, `d26_reference_output.md`. **Figée depuis ADR-108
(2026-10-13)** : aucune vague ne la relance ni ne la réaligne ; elle reste `dart analyze` propre —
[`_patterns/20-00`](../_patterns/20-00-simulation-de-l-economie-de-deck.md). Elle ne tourne plus depuis la vague 4 et ne lit
pas les cartes de lot de la vague 5 — accepté.

## 2. Dette métier assumée

### ⚠️ Sérialisation Partielle des Modèles

**Re-vérifié fichier par fichier le 2026-08-04** — `grep -c "operator ==" <fichier>` et
`grep -n "fromJson\|toJson" <fichier>` sur chacun des 13 modèles. Les colonnes
`CardInstance` et `ShopState` étaient fausses avant cette date (leurs `fromJson`/`toJson`
existent depuis le commit `3b2365c` du 2026-06-24). Seul `EventState` est réellement
dépourvu de sérialisation.

**2026-09-05** — le tableau ne compte plus que **12 modèles** : `SkillState` a été supprimé
avec son système ([ADR-084](../_adr/ADR-084-suppression-de-la-chaine-de-competences-heroiques.md)).
Les 12 lignes restantes n'ont pas été re-vérifiées à cette date.

**2026-12-10** — `CombatState` et `EnemyInstance` re-vérifiés (`grep -n "fromJson\|toJson"`) : leur
sérialisation, qu'aucun code n'appelait, est retirée ([ADR-137](../_adr/ADR-137-ce-qu-un-test-garde.md)) ;
un combat n'est jamais sauvegardé.

| Modèle | `fromJson` | `toJson` | `copyWith` | `==`/`hashCode` |
|:---|:---:|:---:|:---:|:---:|
| `CombatState` | ❌ | ❌ | ✅ | ❌ |
| `EnemyInstance` | ❌ | ❌ | ✅ | ❌ |
| `EnemyIntent` | ✅ | ✅ | — | ❌ |
| `EntityStats` | ✅ | ✅ | ✅ | ❌ |
| `StatusEffect` | ✅ | ✅ | ✅ | ❌ |
| `MapNode` | ✅ | ✅ | — | ❌ |
| `RunState` | ✅ (`fromJsonWithReport`) | ✅ | ✅ | ❌ |
| `DeckState` | ✅ (`fromJsonWithReport`) | ✅ | ✅ | ❌ |
| `CardInstance` | ✅ | ✅ | ✅ | ❌ |
| `EventState` | ❌ | ❌ | ✅ | ❌ |
| `InventoryState` | ✅ (`fromJsonWithReport`) | ✅ | ✅ | ❌ |
| `ShopState` | ✅ | ✅ | ✅ | ❌ |

## 3. Références documentaires

Les documents de `docs/` — rapports d'analyse, plans archivés, leçons, specs — sont indexés par
sujet dans [`docs/INDEX.md`](../../docs/INDEX.md).

## 4. Historique des releases (10 dernières)

> [!IMPORTANT]
> **Seul endroit des faits de clôture** d'une livraison : PR, commit de fusion, tag, validation du propriétaire, état de la CI. `activeContext.md`, `docs/ROADMAP.md` et les ADR renvoient ici, ils ne les recopient pas. Ce que la version apporte au joueur est dans sa note (`assets/data/patch_notes.json`), le pourquoi dans ses ADR.

| Version | Date | Titre | Clôture | Liens |
|:---|:---|:---|:---|:---|
| **0.7.5** | 2026-12-26 | De l'Autre Côté, les Abysses | PR #126, fusion `943656b4` (2026-12-26), tag `v0.7.5` ; CI verte sur la PR (run `51920799931`) et sur la fusion (run `51921374189`) ; release verte du premier coup (run `51921664165`) ; 20 tests manuels validés en bloc ; M103 à M109, prises en continu, validées en bloc | Biomes, vague 5 ; [ADR-151](../_adr/ADR-151-les-cartes-du-heros-retournees-les-boss-des-abysses-en-donnee.md), [ADR-152](../_adr/ADR-152-le-decor-anime-les-animations-reduites-et-l-allure-par-classe.md), [ADR-153](../_adr/ADR-153-chaque-biome-a-son-lieu.md) |
| **0.7.4** | 2026-12-23 | Aux Portes du Soleil Noir | PR #120, fusion `34f6a6d2` (2026-12-23), tag `v0.7.4` ; CI verte sur la PR (run `51434421341`), annulée sur la fusion par le push suivant, `a799efcf`, où elle est verte (run `51437935964`) ; release verte du premier coup (run `51438083143`) ; 49 tests manuels validés en bloc ; M84 à M90 validées en bloc | Biomes, vague 4 ; [ADR-149](../_adr/ADR-149-les-tetes-la-loi-et-les-contrats-les-boss-des-enfers-en-donnee.md), [ADR-150](../_adr/ADR-150-aider-tous-les-autres.md) |
| **0.7.3** | 2026-12-22 | Les Portes du Donjon | PR #113, fusion `7c6cf292` (2026-12-22), tag `v0.7.3`, CI et release vertes ; M64 à M72 validées en bloc | Biomes, vague 3 ; [ADR-147](../_adr/ADR-147-l-abri-le-sac-et-la-porte-les-boss-du-donjon-en-donnee.md), [ADR-148](../_adr/ADR-148-la-fin-du-tour-ennemi.md) |
| **0.7.2** | 2026-12-20 | Le Glas Sonne au Cimetière | PR #101, fusion `6abfc375` (2026-12-20), tag `v0.7.2` ; release verte (run `50689884189`) ; CI de `main` rouge à la fusion sur un test instable, corrigé (`c3f20c8f`), verte depuis (run `50910318166`) ; cahier de tests non rempli | Biomes, vague 2 ; [ADR-145](../_adr/ADR-145-les-mecanismes-de-boss-portes-par-la-donnee.md), [ADR-146](../_adr/ADR-146-le-lieu-nomme-et-la-partie-sauvee-des-l-ouverture-d-un-acte.md) |
| **0.7.1** | 2026-12-19 | La Forêt Montre les Crocs | PR #98, fusion `ac6e7b34` (2026-12-19), tag `v0.7.1` ; CI de `main` verte (run `50500918792`), release verte du premier coup (run `50505120177`) ; validée 14 sur 14 | Biomes, vague 1 ; [ADR-143](../_adr/ADR-143-la-difficulte-par-niveau.md), [ADR-144](../_adr/ADR-144-le-biome-donnee-de-la-run.md) |
| **0.7.0** | 2026-12-17 | Les Rois de la Forêt | PR #91, fusion `4173f929` (2026-12-17), tag `v0.7.0` ; CI de `main` verte (run `50105122292`), release verte du premier coup (run `50112125929`) ; validée 19 sur 19. **Clôt le chantier du bestiaire** (dix vagues, depuis `0.6.1`) | Bestiaire, vague 10 ; [ADR-140](../_adr/ADR-140-les-boss.md), [ADR-141](../_adr/ADR-141-ce-que-le-chantier-du-bestiaire-legue-a-la-methode.md) |
| **0.6.9** | 2026-12-15 | Les Lourds Sortent de l'Ombre | PR #87, fusion `0d2c3d3d` (2026-12-16), tag `v0.6.9`, CI et release vertes ; cahier des 17 tests manuels non rempli | Bestiaire, vague 9 ; [ADR-139](../_adr/ADR-139-les-degats-differes-l-elan-et-la-marque.md) |
| **0.6.8** | 2026-12-12 | Le Carnet des Testeurs | Première partie dans `main` (PR #81, `ebc938fd` : le journal chez les testeurs, la riposte des slimes par rang, Flutter 3.50 ; PR #82, `fe977a3c` : les sprites du tier 4). Vague 8 : PR #83, fusion `65374015` (2026-12-13), tag `v0.6.8`, CI verte ; validée 18 sur 18. Release : le build Windows du tag a échoué (l'image `windows-2025-vs2026` n'a plus `unzip`), réparé par la PR #84 (`46245e28`), release relancée à la main, neuf jobs verts | Bestiaire, vague 8 ; [ADR-138](../_adr/ADR-138-le-soutien-et-les-ennemis-du-tier-4.md) |
| **0.6.7** | 2026-12-08 | La Difficulté Réinventée | PR #77, fusion `0654c655`, tag `v0.6.7`, CI et release vertes (2026-12-09) ; validée 29 sur 29 | Bestiaire, vague 7 ; [ADR-134](../_adr/ADR-134-le-moteur-de-la-difficulte.md), [ADR-135](../_adr/ADR-135-la-selection-du-champion-d-elite.md), [ADR-136](../_adr/ADR-136-la-difficulte-sans-budget.md) |
| **0.6.6** | 2026-12-05 | La Rage et l'Éveil | PR #73, fusion `1ccc4791`, tag `v0.6.6`, CI et release vertes ; validée 11 sur 11 | Bestiaire, vague 6 ; [ADR-131](../_adr/ADR-131-les-phases-d-un-ennemi.md), [ADR-132](../_adr/ADR-132-le-coup-percant-et-les-ennemis-du-tier-3.md), [ADR-133](../_adr/ADR-133-la-methode-allegee-par-vagues.md) |

Les versions longues de ces lignes, avec le récit de chaque livraison, sont à [l'archive du 2026-12-09](../_archive/2026-12-09-progress-avant-remise-au-format.md). Les releases plus anciennes sortent de ce tableau par rotation, verbatim, vers `../_archive/AAAA-MM-JJ-progress-releases.md` (une par rotation depuis le 2026-09-05). Le schéma `v3.x` est gelé, à l'archive du 2026-09-20 ; toute ligne est clée sur la version de `assets/data/patch_notes.json`.
