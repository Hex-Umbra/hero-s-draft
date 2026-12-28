import 'dart:math' show min;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/status_effect.dart';
import '../../../models/data/relic_data.dart';
import '../../../models/data/level_up_reward_data.dart';
import '../../systems/cost_rules.dart';
import '../../systems/stat_gains.dart';
import '../../services/level_up_reward_service.dart';
import '../inventory_controller.dart';
import '../run_controller.dart';
import '../run_journal_controller.dart';
import '../checkpoint_controller.dart';
import '../../../services/audio/audio_providers.dart';
import '../../../services/game_data_service.dart';
import '../../../services/audio/game_moment.dart';

class PlayerStatsManager {
  final RunController controller;
  final Ref ref;

  PlayerStatsManager(this.controller, this.ref);

  /// Applique un modificateur à la carte héro (ex: récompense de draft)
  void applyHeroStatModifier({
    int maxPvAcc = 0,
    int mightAcc = 0,
    int masteryAcc = 0,
    int maxManaAcc = 0,
    int luckAcc = 0,
    int critChanceAcc = 0,
    double critDamageAcc = 0.0,
  }) {
    final currentStats = controller.currentState.heroStats;
    final newMaxPv = currentStats.maxPv + maxPvAcc;
    final newCurrentPv =
        (currentStats.currentPv + (maxPvAcc > 0 ? maxPvAcc : 0)).clamp(
          0,
          newMaxPv,
        );

    final newMaxMana = currentStats.maxMana + maxManaAcc;
    // On ajoute aussi le bonus au mana actuel
    final newCurrentMana = (currentStats.currentMana + maxManaAcc).clamp(
      0,
      newMaxMana,
    );

    final modifiedStats = currentStats.copyWith(
      maxPv: newMaxPv,
      currentPv: newCurrentPv,
      maxMana: newMaxMana,
      currentMana: newCurrentMana,
      mastery: currentStats.mastery + masteryAcc,
      luck: currentStats.luck + luckAcc,
      critChance: currentStats.critChance + critChanceAcc,
      critMultiplier: currentStats.critMultiplier + critDamageAcc,
    );

    controller.updateState(
      controller.currentState.copyWith(
        heroStats: StatGains.apply(
          modifiedStats,
          StatGain(GainResource.might, mightAcc, GainSource.progression),
          controller.currentState.statRules,
        ),
      ),
    );
  }

  /// Applique une récompense de niveau tirée (spec P-41, §8.1).
  ///
  /// Le `switch` est **exhaustif** sur [RewardStat] : ajouter une stat à
  /// l'énumération sans l'appliquer ici ne compile plus. C'était précisément
  /// le trou de la version où `DraftScreen` composait sept accumulateurs à la
  /// main.
  ///
  /// [offered] est l'offre dont [choice] a été pris : le journal de run la
  /// note, Miroir et *Transcendance* compris.
  void applyLevelUpReward(
    DraftChoice choice, {
    List<DraftChoice> offered = const [],
  }) {
    if (ref.read(runJournalProvider.notifier).isActive) {
      ref.read(runJournalProvider.notifier).levelUpChosen(choice, offered);
    }
    final stat = choice.data.stat;
    // Le Miroir et *Transcendance* ouvrent chacun leur modale : aucun ne
    // monte de stat.
    if (stat == null) return;

    final amount = choice.amount;
    switch (stat) {
      case RewardStat.maxHp:
        applyHeroStatModifier(maxPvAcc: amount);
      case RewardStat.might:
        applyHeroStatModifier(mightAcc: amount);
      case RewardStat.mastery:
        applyHeroStatModifier(masteryAcc: amount);
      case RewardStat.maxMana:
        applyHeroStatModifier(maxManaAcc: amount);
      case RewardStat.luck:
        applyHeroStatModifier(luckAcc: amount);
      case RewardStat.critChance:
        applyHeroStatModifier(critChanceAcc: amount);
      case RewardStat.critDamage:
        // La donnée est en points de pourcentage (décision 5 du plan) : le
        // joueur lit « +30 % », `critMultiplier` reçoit 0,30.
        applyHeroStatModifier(critDamageAcc: amount / 100);
    }
  }

  /// Applique un modificateur aux règles de run propres au joueur.
  /// Distinct d'`applyHeroStatModifier`, qui opère sur `EntityStats` — lequel
  /// est partagé avec les ennemis et n'a donc pas à porter de notion de deck.
  /// Le seul à recevoir les deux règles de trouvaille et celle de la
  /// *Meule* : seules les reliques les écrivent, par `applyRelicEffect` et
  /// `removeRelicEffect` (spec P-43 E3, §3.8, §4.2).
  void applyRunRuleModifier({
    int cardsPerTurnAcc = 0,
    int extraCombatCardsAcc = 0,
    int eliteCardChanceAcc = 0,
    int extraBossRuneSharpensAcc = 0,
  }) {
    final run = controller.currentState;
    controller.updateState(
      run.copyWith(
        cardsPerTurn: run.cardsPerTurn + cardsPerTurnAcc,
        extraCombatCards: run.extraCombatCards + extraCombatCardsAcc,
        eliteCardChanceBonus: run.eliteCardChanceBonus + eliteCardChanceAcc,
        extraBossRuneSharpens:
            run.extraBossRuneSharpens + extraBossRuneSharpensAcc,
      ),
    );
  }

  /// Ajoute de l'Expérience au joueur.
  /// Gère les montées de niveaux successives avec conservation de l'XP excédentaire (carry-over).
  /// Le palier est celui de l'acte courant, lu sur la courbe d'XP et relu à
  /// chaque niveau (spec P-43 E3, §4.4, A8) : il n'est stocké nulle part. Un
  /// palier qui a baissé sous l'XP accumulée — de l'acte 8 à l'acte 9 —
  /// donne donc le niveau au gain suivant.
  /// Retourne [true] si au moins un niveau a été gagné.
  bool gainXp(int amount) {
    if (amount <= 0) return false;

    final curve = ref.read(xpCurveProvider);
    final run = controller.currentState;
    var xp = run.heroStats.xp + amount;
    var level = run.heroStats.level;
    var levelsGained = 0;

    while (xp >= curve.thresholdFor(run.act)) {
      xp -= curve.thresholdFor(run.act);
      level++;
      levelsGained++;
    }

    controller.updateState(
      run.copyWith(
        heroStats: run.heroStats.copyWith(level: level, xp: xp),
        pendingDrafts: run.pendingDrafts + levelsGained,
      ),
    );
    if (ref.read(runJournalProvider.notifier).isActive) {
      ref.read(runJournalProvider.notifier).xpGained(amount, levelsGained);
    }

    return levelsGained > 0;
  }

  void decrementPendingDrafts() {
    if (controller.currentState.pendingDrafts > 0) {
      controller.updateState(
        controller.currentState.copyWith(
          pendingDrafts: controller.currentState.pendingDrafts - 1,
        ),
      );
      ref.read(checkpointProvider.notifier).bump();
    }
  }

  void resetPendingDrafts() {
    controller.updateState(
      controller.currentState.copyWith(pendingDrafts: 0),
    );
  }

  /// Applique un soin en jeu
  void heal(int amount, {bool isCrit = false}) {
    int newPv = (controller.currentState.heroStats.currentPv + amount).clamp(
      0,
      controller.currentState.heroStats.maxPv,
    );
    controller.updateState(
      controller.currentState.copyWith(
        heroStats: controller.currentState.heroStats.copyWith(
          currentPv: newPv,
          lastActionWasCrit: isCrit,
        ),
      ),
    );
  }

  /// Accorde au héros un gain d'armure, de mana ou de puissance : voir
  /// `StatGains`, seul endroit où un gain est calculé.
  void grant(StatGain gain) {
    controller.updateState(
      controller.currentState.copyWith(
        heroStats: StatGains.apply(
          controller.currentState.heroStats,
          gain,
          controller.currentState.statRules,
        ),
      ),
    );
  }

  /// Subit des dégâts ; [armorPiercePercent] % de l'Armure est ignoré (voir
  /// `EntityStats.takeDamage`). [inCombat], les PV perdus comptent dans les
  /// statistiques de la run.
  void takeDamage(
    int amount, {
    bool isCrit = false,
    int armorPiercePercent = 0,
    bool inCombat = true,
  }) {
    final run = controller.currentState;
    final after = run.heroStats.takeDamage(
      amount,
      isCrit: isCrit,
      armorPiercePercent: armorPiercePercent,
    );
    controller.updateState(
      run.copyWith(
        heroStats: after,
        stats: inCombat
            ? run.stats
                .withDamageTaken(run.heroStats.currentPv - after.currentPv)
            : null,
      ),
    );
  }

  /// Applique un effet de statut
  void addStatus(StatusEffect effect) {
    controller.updateState(
      controller.currentState.copyWith(
        heroStats: controller.currentState.heroStats.addStatus(effect),
      ),
    );
  }

  /// Retire tout statut portant [id]. Les charges de reliques font aujourd'hui
  /// ce filtrage en ligne (`charge_might_combat` et ses voisins) ; les
  /// compteurs de passifs passent par ici.
  void removeStatus(String id) {
    final stats = controller.currentState.heroStats;
    controller.updateState(
      controller.currentState.copyWith(
        heroStats: stats.copyWith(
          statuses: stats.statuses.where((s) => s.id != id).toList(),
        ),
      ),
    );
  }

  /// Retire tout statut dont la source est dans [sourceIds] ; sans aucun, rien
  /// ne s'écrit.
  void removeStatusesFrom(Set<String> sourceIds) {
    final stats = controller.currentState.heroStats;
    if (!stats.statuses.any((s) => sourceIds.contains(s.sourceId))) return;
    controller.updateState(
      controller.currentState.copyWith(
        heroStats: stats.copyWith(
          statuses: [
            for (final s in stats.statuses)
              if (!sourceIds.contains(s.sourceId)) s,
          ],
        ),
      ),
    );
  }

  /// Déclenche les effets des reliques pour un trigger donné
  void applyRelics(RelicTrigger trigger) {
    final relics = ref.read(inventoryProvider).relics;
    final relevantRelics = relics.where((r) => r.trigger == trigger).toList();
    for (var relic in relevantRelics) {
      applyRelicEffect(relic);
    }
  }

  /// Déclenche les reliques d'élimination d'ennemi
  void onEnemyKilled() {
    applyRelics(RelicTrigger.onEnemyKilled);
  }

  void applyRelicEffect(RelicData relic) {
    switch (relic.effectType) {
      case 'gain_mana':
        if (relic.trigger == RelicTrigger.startOfRun) {
          applyHeroStatModifier(maxManaAcc: relic.value);
        } else {
          grant(StatGain(GainResource.mana, relic.value, GainSource.relic));
        }
        break;
      case 'gain_armor':
        grant(StatGain(GainResource.armor, relic.value, GainSource.relic));
        break;
      case 'gain_might':
        if (relic.trigger == RelicTrigger.startOfRun) {
          applyHeroStatModifier(mightAcc: relic.value);
        } else {
          addStatus(
            StatusEffect(
              id: 'might',
              name: 'Puissance (Relique)',
              type: StatusType.buff,
              value: relic.value,
              duration: 99, // 99 tours (durée du combat)
              sourceId: StatusSource.relic(relic.id),
            ),
          );
        }
        break;
      case 'gain_luck':
        if (relic.trigger == RelicTrigger.startOfRun) {
          applyHeroStatModifier(luckAcc: relic.value);
        } else {
          controller.updateState(
            controller.currentState.copyWith(
              heroStats: controller.currentState.heroStats.copyWith(
                luck: controller.currentState.heroStats.luck + relic.value,
              ),
            ),
          );
        }
        break;
      case 'gain_crit':
        if (relic.trigger == RelicTrigger.startOfRun) {
          applyHeroStatModifier(critChanceAcc: relic.value);
        } else {
          addStatus(
            StatusEffect(
              id: 'crit_chance',
              name: 'Critique (Relique)',
              type: StatusType.buff,
              value: relic.value,
              duration: 99, // 99 tours (durée du combat)
            ),
          );
        }
        break;
      case 'heal':
        heal(relic.value);
        break;
      // Ces quatre effectTypes n'ont de sens qu'en `startOfRun` : une variante
      // par combat ou par tour cumulerait indéfiniment. Aucune garde n'est
      // posée ici, le contrat étant porté par la donnée (`assets/data/relics/`)
      // et par les `case` symétriques de `removeRelicEffect`.
      case 'increase_cards_per_turn':
        applyRunRuleModifier(cardsPerTurnAcc: relic.value);
        break;
      // Les deux règles de trouvaille (spec P-43 E3, §4.2) : la *Sacoche du
      // glaneur* et le *Registre des primes*.
      case 'increase_combat_card_drops':
        applyRunRuleModifier(extraCombatCardsAcc: relic.value);
        break;
      case 'increase_elite_card_chance':
        applyRunRuleModifier(eliteCardChanceAcc: relic.value);
        break;
      // La *Meule* (spec P-43 E3, §4.2) : une rune de plus au boss « XP ».
      case 'increase_boss_rune_sharpens':
        applyRunRuleModifier(extraBossRuneSharpensAcc: relic.value);
        break;
      case 'charge_mastery_combat':
        final existing = controller.currentState.heroStats.statuses.where((s) => s.id == 'kunai_charge');
        final int newVal = (existing.isEmpty ? 0 : existing.first.value) + 1;
        if (newVal >= 3) {
          final updatedStatuses = controller.currentState.heroStats.statuses.where((s) => s.id != 'kunai_charge').toList();
          controller.updateState(
            controller.currentState.copyWith(
              heroStats: controller.currentState.heroStats.copyWith(
                statuses: updatedStatuses,
              ),
            ),
          );
          addStatus(
            StatusEffect(
              id: 'mastery',
              name: 'Maîtrise (Relique)',
              type: StatusType.buff,
              value: relic.value,
              duration: 99,
            ),
          );
        } else {
          addStatus(
            const StatusEffect(
              id: 'kunai_charge',
              name: 'Charge Kunaï',
              type: StatusType.buff,
              value: 1,
              duration: 1,
              isStackable: true,
            ),
          );
        }
        break;
      case 'charge_might_combat':
        final existing = controller.currentState.heroStats.statuses.where((s) => s.id == 'shuriken_charge');
        final int newVal = (existing.isEmpty ? 0 : existing.first.value) + 1;
        if (newVal >= 3) {
          final updatedStatuses = controller.currentState.heroStats.statuses.where((s) => s.id != 'shuriken_charge').toList();
          controller.updateState(
            controller.currentState.copyWith(
              heroStats: controller.currentState.heroStats.copyWith(
                statuses: updatedStatuses,
              ),
            ),
          );
          addStatus(
            StatusEffect(
              id: 'might',
              name: 'Puissance (Relique)',
              type: StatusType.buff,
              value: relic.value,
              duration: 99,
              sourceId: StatusSource.relic(relic.id),
            ),
          );
        } else {
          addStatus(
            const StatusEffect(
              id: 'shuriken_charge',
              name: 'Charge Shuriken',
              type: StatusType.buff,
              value: 1,
              duration: 1,
              isStackable: true,
            ),
          );
        }
        break;
      case 'charge_might_turn':
        final existing = controller.currentState.heroStats.statuses.where((s) => s.id == 'pen_nib_charge');
        final int newVal = (existing.isEmpty ? 0 : existing.first.value) + 1;
        if (newVal >= 5) {
          final updatedStatuses = controller.currentState.heroStats.statuses.where((s) => s.id != 'pen_nib_charge').toList();
          controller.updateState(
            controller.currentState.copyWith(
              heroStats: controller.currentState.heroStats.copyWith(
                statuses: updatedStatuses,
              ),
            ),
          );
          addStatus(
            StatusEffect(
              id: 'might',
              name: 'Puissance (Relique)',
              type: StatusType.buff,
              value: relic.value,
              duration: 1,
              sourceId: StatusSource.relic(relic.id),
            ),
          );
        } else {
          addStatus(
            const StatusEffect(
              id: 'pen_nib_charge',
              name: 'Charge Plume',
              type: StatusType.buff,
              value: 1,
              duration: 99,
              isStackable: true,
            ),
          );
        }
        break;
      case 'charge_armor_turn':
        final existing = controller.currentState.heroStats.statuses.where((s) => s.id == 'incense_charge');
        final int newVal = (existing.isEmpty ? 0 : existing.first.value) + 1;
        if (newVal >= 4) {
          final updatedStatuses = controller.currentState.heroStats.statuses.where((s) => s.id != 'incense_charge').toList();
          controller.updateState(
            controller.currentState.copyWith(
              heroStats: controller.currentState.heroStats.copyWith(
                statuses: updatedStatuses,
              ),
            ),
          );
          grant(StatGain(GainResource.armor, relic.value, GainSource.relic));
        } else {
          addStatus(
            const StatusEffect(
              id: 'incense_charge',
              name: 'Charge Encensoir',
              type: StatusType.buff,
              value: 1,
              duration: 99,
              isStackable: true,
            ),
          );
        }
        break;
    }
  }

  void removeRelicEffect(RelicData relic) {
    if (relic.trigger == RelicTrigger.startOfRun) {
      switch (relic.effectType) {
        case 'gain_mana':
          applyHeroStatModifier(maxManaAcc: -relic.value);
          break;
        case 'gain_might':
          applyHeroStatModifier(mightAcc: -relic.value);
          break;
        case 'gain_luck':
          applyHeroStatModifier(luckAcc: -relic.value);
          break;
        case 'gain_crit':
          applyHeroStatModifier(critChanceAcc: -relic.value);
          break;
        case 'increase_cards_per_turn':
          applyRunRuleModifier(cardsPerTurnAcc: -relic.value);
          break;
        case 'increase_combat_card_drops':
          applyRunRuleModifier(extraCombatCardsAcc: -relic.value);
          break;
        case 'increase_elite_card_chance':
          applyRunRuleModifier(eliteCardChanceAcc: -relic.value);
          break;
        case 'increase_boss_rune_sharpens':
          applyRunRuleModifier(extraBossRuneSharpensAcc: -relic.value);
          break;
      }
    }
  }

  void exchangeRelics(List<RelicData> sacrificed, RelicData gained) {
    for (var relic in sacrificed) {
      removeRelicEffect(relic);
    }
    final sacrificedIds = sacrificed.map((r) => r.id).toList();
    ref.read(inventoryProvider.notifier).removeRelics(sacrificedIds);
    ref.read(inventoryProvider.notifier).addRelic(gained);
  }

  /// Débite le coût d'une carte — [mana], [hp], [armor] — en **une seule**
  /// écriture d'état (spec §4.1) : ni `takeDamage`, ni absorption, ni
  /// critique, ni vol de vie, ni `onDamageTaken`, ni soin négatif. Rend
  /// `false` sans rien écrire si `CostRules.canPay` refuse.
  bool consumeResource({int mana = 0, int hp = 0, int armor = 0}) {
    final stats = controller.currentState.heroStats;
    if (!stats.canPay(mana: mana, hp: hp, armor: armor)) {
      ref.read(audioDirectorProvider).onMoment(GameMoment.insufficientMana);
      return false;
    }
    controller.updateState(
      controller.currentState.copyWith(
        heroStats: stats.copyWith(
          currentMana: stats.currentMana - mana,
          currentPv: stats.currentPv - hp,
          armure: stats.armure - armor,
        ),
      ),
    );
    return true;
  }

  /// Rend [amount] PV hors du pipeline et hors de [heal] — ni critique, ni
  /// soin —, borné aux PV max : le remboursement de *Transfusion* (A20).
  void refundHp(int amount) {
    final stats = controller.currentState.heroStats;
    controller.updateState(
      controller.currentState.copyWith(
        heroStats: stats.copyWith(
          currentPv: min(stats.maxPv, stats.currentPv + amount),
        ),
      ),
    );
  }

  /// Arme le Vol de vie : [value] PV drainés par carte de dégâts résolue,
  /// pendant [duration] tours.
  ///
  /// Le statut ne fait rien par lui-même — c'est `DamageEffectStrategy` qui le
  /// paie, après la résolution des dégâts. Il était affiché et sans effet
  /// depuis P-40 (spec P-41, §1.2) ; *Soif de Sang* lui donne son appelant.
  /// Le statut n'est pas cumulable : deux Attaques dans le tour rafraîchissent
  /// la durée et gardent la plus forte valeur, elles ne l'additionnent pas.
  void applyLifestealBuff({required int value, required int duration}) {
    controller.updateState(
      controller.currentState.copyWith(
        heroStats: controller.currentState.heroStats.addStatus(
          StatusEffect(
            id: 'lifesteal',
            name: 'Vol de Vie',
            type: StatusType.buff,
            value: value,
            duration: duration,
            isStackable: false,
          ),
        ),
      ),
    );
  }
}
