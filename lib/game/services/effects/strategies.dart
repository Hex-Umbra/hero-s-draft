import 'dart:math';
import '../../../models/card_instance.dart';
import '../../../models/data/charge_data.dart';
import '../../../models/data/card_data.dart';
import '../../../models/effective_card.dart';
import '../../../models/enemy_instance.dart';
import '../../../models/enemy_trait.dart';
import '../../../models/entity_stats.dart';
import '../../../models/status_effect.dart';
import '../../controllers/run_controller.dart';
import '../../controllers/deck_controller.dart';
import '../../controllers/combat_controller.dart';
import '../../controllers/inventory_controller.dart';
import '../../systems/charge_rules.dart';
import '../../systems/enemy_trait_rules.dart';
import '../../systems/stat_gains.dart';
import '../../systems/power_rules.dart';
import '../damage_pipeline.dart';
import '../effect_resolver.dart';
import '../enemy_effects/enemy_effect_resolver.dart';
import '../../../services/audio/audio_providers.dart';
import '../../../services/game_data_service.dart';
import '../../../services/audio/game_moment.dart';
import 'effect_strategy.dart';

class DamageEffectStrategy implements EffectStrategy {
  @override
  void resolve({
    required CardInstance card,
    required CardEffect effect,
    required int scaledValue,
    required RunController runController,
    required DeckNotifier deckController,
    required CombatController combatController,
    required String? selectedEnemyId,
    required StrikeLedger ledger,
  }) {
    int dealt = 0;
    // Les runes de la carte : critique, perforation, éclaboussure.
    final effective = card.effective;
    final charges = runController.ref.read(chargeCatalogProvider);
    // Par ennemi visé : un coup au moins a-t-il porté (B138, B143).
    final landedOn = <String, bool>{};

    for (var hit = 0; hit < effect.hits; hit++) {
      // Les ennemis sont relus à chaque coup : un mort ne reçoit plus rien.
      final living = ledger
          .reachable(combatController.currentState.enemies)
          .where((e) => e.stats.currentPv > 0);
      final targets = switch (card.data.target) {
        CardTarget.singleEnemy =>
          living.where((e) => e.id == selectedEnemyId).toList(),
        CardTarget.allEnemies => living.toList(),
        _ => <EnemyInstance>[],
      };
      // Une cible unique morte ou absente : les coups restants sont perdus.
      if (targets.isEmpty) break;

      for (final enemy in targets) {
        final heroStats = runController.currentState.heroStats;
        // La part de Puissance du coup, arrondie vers le bas (A13).
        final might =
            effect.mightShare(heroStats.damageBonusFor(card.data.type));
        final initialDamage = scaledValue + might;
        final struck = _strike(
          runController,
          combatController,
          effective,
          enemy,
          heroStats,
          initialDamage,
          charges,
          ledger,
        );
        dealt += struck.dealt;
        landedOn[enemy.id] = (landedOn[enemy.id] ?? false) || struck.landed;
        // Ricochant : la cible frappée, les autres ennemis vivants prennent
        // leur part du coup (spec §4.6, A17). Un coup esquivé ne ricoche pas
        // (B145) ; chaque éclaboussure a son propre jet.
        if (card.data.target == CardTarget.singleEnemy &&
            effective.splashPercent > 0 &&
            struck.landed) {
          final base = max(
            1,
            (effective.splashPercent * initialDamage + 50) ~/ 100,
          );
          final others = ledger
              .reachable(combatController.currentState.enemies)
              .where((e) => e.id != enemy.id && e.stats.currentPv > 0)
              .toList();
          for (final other in others) {
            final splash = _strike(
              runController,
              combatController,
              effective,
              other,
              heroStats,
              base,
              charges,
              ledger,
            );
            dealt += splash.dealt;
            landedOn[other.id] =
                (landedOn[other.id] ?? false) || splash.landed;
          }
        }
      }
    }

    ledger.noteDamageEffect(landedOn);
    _payLifesteal(runController, dealt);
    _payRuneLifesteal(runController, effective, dealt);
  }

  /// Un coup de [initialDamage] sur [enemy] (spec P-05 vague 4, §5.4, §5.5) :
  /// d'abord le jet d'esquive — esquivé, seul le journal des traits de
  /// l'ennemi change ; sinon le pipeline contre **ses** statuts, puis
  /// l'Armure, perforation de la carte comprise ; puis la riposte d'un porteur
  /// encore vivant. Un ennemi à l'abri ne perd rien et ne riposte pas, mais le
  /// coup a porté (biomes, vague 3, M64). Rend les dégâts de pipeline — ceux
  /// que le vol de vie compte, 0 pour un coup esquivé ou arrêté — et si le coup
  /// a porté.
  ({int dealt, bool landed}) _strike(
    RunController runController,
    CombatController combatController,
    EffectiveCard effective,
    EnemyInstance enemy,
    EntityStats heroStats,
    int initialDamage,
    ChargeCatalog charges,
    StrikeLedger ledger,
  ) {
    if (DamagePipeline.dodges(
      EnemyTraitRules.dodgeChance(enemy),
      random: ledger.random,
    )) {
      combatController.updateEnemyStats(
        enemy.id,
        enemy.stats.copyWith(
          traitLog: [...enemy.stats.traitLog, TraitKind.dodge],
        ),
      );
      return (dealt: 0, landed: false);
    }
    final (finalDmg, isCrit) = DamagePipeline.calculate(
      initialDamage: initialDamage,
      attackerStats: heroStats,
      defenderStats: enemy.stats,
      charges: charges,
      critChanceBonus: effective.critChanceBonus,
    );
    if (enemy.isSheltered) {
      combatController.updateEnemyStats(
        enemy.id,
        enemy.stats.takeDamage(finalDmg, sheltered: true),
      );
      return (dealt: 0, landed: true);
    }
    combatController.updateEnemyStats(
      enemy.id,
      ChargeRules.noteHit(enemy.stats, charges).takeDamage(
        finalDmg,
        isCrit: isCrit,
        armorPiercePercent: effective.armorPiercePercent,
        armorPierceFloor: effective.armorPierceLevel,
      ),
    );
    // Tout coup de dégâts, absorbé ou non, déclenche la riposte (B133).
    if (finalDmg >= 1) {
      _riposte(
        runController,
        combatController,
        enemy.id,
        enemy.phaseIndex,
        charges,
        ledger,
      );
    }
    return (dealt: finalDmg, landed: true);
  }

  /// La riposte du porteur [enemyId], juste après le coup qu'il a reçu
  /// (B132 à B135, B144) : le porteur est relu après l'écriture du coup — un
  /// mort, encore sur le plateau jusqu'au nettoyage, ne riposte pas ; gelé, il
  /// riposte. Sa dose est celle de [phase], où le porteur était avant le coup
  /// (biomes, vague 3, M67). Ses effets se résolvent par l'interprète côté ennemi, le porteur
  /// pour lanceur (spec P-05 vague 4, A12).
  void _riposte(
    RunController runController,
    CombatController combatController,
    String enemyId,
    int phase,
    ChargeCatalog charges,
    StrikeLedger ledger,
  ) {
    final carrier = combatController.currentState.enemies
        .where((e) => e.id == enemyId)
        .firstOrNull;
    if (carrier == null || carrier.stats.currentPv <= 0) return;
    final riposte = EnemyTraitRules.riposteOf(carrier);
    if (riposte == null ||
        !EnemyTraitRules.rolls(
          riposte.chanceAt(carrier.rank),
          random: ledger.random,
        )) {
      return;
    }
    combatController.updateEnemyStats(
      enemyId,
      carrier.stats.copyWith(
        traitLog: [...carrier.stats.traitLog, TraitKind.riposte],
      ),
    );
    EnemyEffectResolver.resolve(
      EnemyCast(
        enemyId,
        combat: combatController,
        run: runController,
        inventory: runController.ref.read(inventoryProvider.notifier),
        charges: charges,
      ),
      [
        for (final effect in riposte.effectsAt(phase))
          carrier.effectiveEffect(effect),
      ],
    );
  }

  /// Le soin de la rune Vampirique : `p × L` % des dégâts infligés, la demie
  /// vers le haut, au moins `L`, jamais plus que les dégâts — une fois par
  /// carte, après le Vol de vie du statut, sans critique (spec §4.6, A18).
  void _payRuneLifesteal(
    RunController runController,
    EffectiveCard effective,
    int dealt,
  ) {
    if (effective.lifestealLevel <= 0 || dealt < 1) return;
    final share = (effective.lifestealPercent * dealt + 50) ~/ 100;
    runController.heal(min(dealt, max(share, effective.lifestealLevel)));
  }

  /// Le soin du Vol de vie, après la résolution des dégâts (spec P-41, §1.2).
  ///
  /// Une fois par carte et jamais plus que les dégâts réellement infligés : sur
  /// une carte qui frappe tout le monde, le total sert de plafond, sinon le
  /// même statut soignerait autant de fois qu'il y a d'ennemis.
  void _payLifesteal(RunController runController, int dealt) {
    if (dealt <= 0) return;
    final buffs = runController.currentState.heroStats.statuses
        .where((s) => s.id == 'lifesteal');
    if (buffs.isEmpty) return;
    runController.heal(min(buffs.first.value, dealt));
  }
}

class HealEffectStrategy implements EffectStrategy {
  @override
  void resolve({
    required CardInstance card,
    required CardEffect effect,
    required int scaledValue,
    required RunController runController,
    required DeckNotifier deckController,
    required CombatController combatController,
    required String? selectedEnemyId,
    required StrikeLedger ledger,
  }) {
    int healVal = scaledValue;
    final heroStats = runController.currentState.heroStats;
    final random = Random();
    bool isCrit = false;
    if (random.nextInt(100) < heroStats.effectiveCritChance) {
      healVal = (healVal * heroStats.critMultiplier).round();
      isCrit = true;
    }
    runController.heal(healVal, isCrit: isCrit);
  }
}

class ArmorEffectStrategy implements EffectStrategy {
  @override
  void resolve({
    required CardInstance card,
    required CardEffect effect,
    required int scaledValue,
    required RunController runController,
    required DeckNotifier deckController,
    required CombatController combatController,
    required String? selectedEnemyId,
    required StrikeLedger ledger,
  }) {
    runController.grant(
      StatGain(GainResource.armor, scaledValue, GainSource.card),
    );
  }
}

class GainManaEffectStrategy implements EffectStrategy {
  @override
  void resolve({
    required CardInstance card,
    required CardEffect effect,
    required int scaledValue,
    required RunController runController,
    required DeckNotifier deckController,
    required CombatController combatController,
    required String? selectedEnemyId,
    required StrikeLedger ledger,
  }) {
    runController.grant(
      StatGain(GainResource.mana, scaledValue, GainSource.card),
    );
    runController.ref.read(audioDirectorProvider).onMoment(GameMoment.manaGain);
  }
}

class DrawEffectStrategy implements EffectStrategy {
  @override
  void resolve({
    required CardInstance card,
    required CardEffect effect,
    required int scaledValue,
    required RunController runController,
    required DeckNotifier deckController,
    required CombatController combatController,
    required String? selectedEnemyId,
    required StrikeLedger ledger,
  }) {
    // La carte `draw` et la rune `quick` (un `addEffect draw`) passent toutes
    // deux ici : la borne est la stat de run (spec P-43 E3, §4.3).
    deckController.drawCards(
      scaledValue,
      maxHandSize: runController.currentState.maxHandSize,
    );
  }
}

class ApplyStatusEffectStrategy implements EffectStrategy {
  @override
  void resolve({
    required CardInstance card,
    required CardEffect effect,
    required int scaledValue,
    required RunController runController,
    required DeckNotifier deckController,
    required CombatController combatController,
    required String? selectedEnemyId,
    required StrikeLedger ledger,
  }) {
    final statusId = effect.statusId;
    if (statusId == null) return;

    // Le ciblage se lit sur la carte, pas sur l'effet : `CardEffect` n'en a pas.
    final charge = runController.ref.read(chargeCatalogProvider)[statusId];
    if (charge != null) {
      // Une charge se pose par sa règle : la durée de l'effet n'est pas lue
      // (spec P-53, A7). Le bonus de Puissance de statut est déjà dans
      // [scaledValue] (Q11).
      _poseCharge(charge, scaledValue, card, runController, combatController, selectedEnemyId, ledger);
      return;
    }

    final status = EffectResolver.createStatus(
      statusId,
      // Le bonus de Puissance de statut est déjà dans [scaledValue] : le
      // résolveur le donne au seul premier statut de la résolution (Q11).
      scaledValue,
      effect.duration ?? 1,
      // L'id de la carte, jamais celui de l'exemplaire : deux exemplaires
      // d'une même carte s'additionnent (spec P-43 E0, A2).
      sourceId: StatusSource.card(card.data.id),
    );
    if (status == null) return;
    if (card.data.target == CardTarget.singleEnemy && selectedEnemyId != null) {
      final enemyIndex = combatController.currentState.enemies
          .indexWhere((e) => e.id == selectedEnemyId);
      // Un ennemi que le dernier effet de dégâts a entièrement manqué ne
      // reçoit pas ce que la carte pose ensuite sur lui (B138).
      if (enemyIndex != -1 && !ledger.missedByLastDamage(selectedEnemyId)) {
        final enemy = combatController.currentState.enemies[enemyIndex];
        combatController.updateEnemyStats(
          selectedEnemyId,
          enemy.stats.addStatus(status),
        );
      }
    } else if (card.data.target == CardTarget.allEnemies) {
      for (var enemy
          in ledger.reachable(combatController.currentState.enemies)) {
        if (ledger.missedByLastDamage(enemy.id)) continue;
        combatController.updateEnemyStats(
          enemy.id,
          enemy.stats.addStatus(status),
        );
      }
    } else if (card.data.target == CardTarget.self) {
      runController.addStatus(status);
    }
  }

  void _poseCharge(
    ChargeData charge,
    int points,
    CardInstance card,
    RunController runController,
    CombatController combatController,
    String? selectedEnemyId,
    StrikeLedger ledger,
  ) {
    void poseOn(EnemyInstance enemy) {
      // Comme un statut : rien sur un ennemi entièrement manqué (B138).
      if (ledger.missedByLastDamage(enemy.id)) return;
      combatController.updateEnemyStats(
        enemy.id,
        ChargeRules.pose(enemy.stats, charge, points, ChargeRules.bearerOf(enemy)),
      );
    }

    switch (card.data.target) {
      case CardTarget.singleEnemy:
        final target = combatController.currentState.enemies
            .where((e) => e.id == selectedEnemyId)
            .firstOrNull;
        if (target != null) poseOn(target);
      case CardTarget.allEnemies:
        ledger
            .reachable(combatController.currentState.enemies)
            .forEach(poseOn);
      case CardTarget.self:
        runController.updateHeroStats(
          (s) => ChargeRules.pose(s, charge, points, ChargeBearer.hero),
        );
      case CardTarget.none:
        break;
    }
  }
}
