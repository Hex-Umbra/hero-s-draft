import 'dart:math';

import '../../../models/data/charge_data.dart';
import '../../../models/data/stat_rule.dart';
import '../../../models/entity_stats.dart';
import '../../../models/status_effect.dart';
import '../../systems/charge_rules.dart';
import '../../systems/stat_gains.dart';

class StatusEffectProcessor {
  static bool _isPoison(StatusEffect status) => status.id == 'poison';

  static int _poisonOf(EntityStats stats) => stats.statuses
      .where(_isPoison)
      .fold(0, (sum, status) => sum + status.value);

  /// Les dégâts que ses statuts infligent au héros à la fin du tour ennemi
  /// (biomes, vague 3, M60) : son Feu, puis son Poison, qui y perd un tour.
  /// L'Armure qui lui reste absorbe. Sans Feu ni Poison, [stats] elle-même.
  static EntityStats strikePlayer(EntityStats stats, ChargeCatalog charges) {
    final burned = ChargeRules.resolveOwnFire(stats, charges);
    if (!burned.statuses.any(_isPoison)) return burned;
    return burned.takeDamage(_poisonOf(burned)).tickStatuses(
          charges.ids,
          family: StatusFamily.periodic,
          where: _isPoison,
        );
  }

  /// Applique les effets de statut de début de tour sur le joueur.
  /// Retourne les nouvelles statistiques du joueur.
  ///
  /// L'ordre est celui de la spec P-53, §4.10 : l'Éveil, le tic, la
  /// Métallisation, la Source de Mana et la Source de Vie, puis les déclins ; un
  /// gel en attente devient enfin actif. Le Feu et le Poison ont déjà frappé, et
  /// le Poison perdu son tour, à la fin du tour ennemi ([strikePlayer]).
  ///
  /// [rules] vient de l'appelant, `RunController.startTurn` : cette méthode ne
  /// reçoit que des stats et ne peut pas les deviner (spec P-41, §4.1).
  static EntityStats processPlayerStatuses(
    EntityStats stats,
    List<StatRule> rules,
    ChargeCatalog charges,
  ) {
    int mightGain = 0;
    int armorGain = 0;
    int manaGain = 0;
    int hpGain = 0;

    for (var status in stats.statuses) {
      if (status.id == 'might_regen') {
        mightGain += status.value;
      } else if (status.id == 'armor_regen') {
        armorGain += status.value;
      } else if (status.id == 'mana_regen') {
        manaGain += status.value;
      } else if (status.id == 'hp_regen') {
        hpGain += status.value;
      }
    }

    EntityStats updatedStats = stats;
    if (mightGain > 0) {
      updatedStats = updatedStats.addStatus(
        StatusEffect(
          id: 'might',
          name: 'Puissance',
          type: StatusType.buff,
          value: mightGain,
          duration: 2,
          // Le même statut pose à chaque tour : sa Puissance s'additionne
          // comme avant, sans rejoindre celle d'une carte (spec P-43 E0, A2).
          sourceId: StatusSource.status('might_regen'),
        ),
      );
    }
    // La Puissance de `might_regen` naît à 2 tours : ce tic ne la vieillit
    // plus, la fin du tour du héros le fera ; elle sert ce tour et le suivant,
    // comme avant (B167). Celle d'`armor_regen` naît après ce tic et garde la
    // durée de sa règle.
    updatedStats = updatedStats.tickStatuses(
      charges.ids,
      family: StatusFamily.periodic,
      where: (status) => !_isPoison(status),
    );

    if (armorGain > 0) {
      updatedStats = StatGains.apply(
        updatedStats,
        StatGain(GainResource.armor, armorGain, GainSource.status),
        rules,
      );
    }
    if (manaGain > 0) {
      updatedStats = StatGains.apply(
        updatedStats,
        StatGain(GainResource.mana, manaGain, GainSource.status),
        rules,
      );
    }
    updatedStats = _heal(updatedStats, hpGain);

    return ChargeRules.startBearerTurn(
      ChargeRules.decay(updatedStats, charges),
    );
  }

  /// Les dégâts bruts que ses statuts infligent au héros à la fin du tour
  /// ennemi, comme [strikePlayer] les applique : PV et Armure perdus par son
  /// Feu, puis le Poison de l'état brûlé.
  static int playerStatusDamage(EntityStats stats, ChargeCatalog charges) {
    final burned = ChargeRules.resolveOwnFire(stats, charges);
    final fire = (stats.currentPv + stats.armure) -
        (burned.currentPv + burned.armure);
    return fire + _poisonOf(burned);
  }

  /// Applique les effets de statut de début de tour sur un ennemi, après la
  /// chaîne du Feu (spec P-53, A10) : Poison, Éveil, Métallisation, le tic,
  /// la Source de Vie, puis les déclins. [sheltered], il est à l'abri : son
  /// Poison s'écoule sans le blesser (biomes, vague 3, M64). Retourne les
  /// nouvelles statistiques de l'ennemi.
  static EntityStats processEnemyStatuses(
    EntityStats stats,
    ChargeCatalog charges, {
    bool sheltered = false,
  }) {
    int poisonDamage = 0;
    int mightGain = 0;
    int armorGain = 0;
    int hpGain = 0;

    for (var status in stats.statuses) {
      if (status.id == 'poison') {
        poisonDamage += status.value;
      } else if (status.id == 'might_regen') {
        mightGain += status.value;
      } else if (status.id == 'armor_regen') {
        armorGain += status.value;
      } else if (status.id == 'hp_regen') {
        hpGain += status.value;
      }
    }

    EntityStats updatedStats = stats;
    if (poisonDamage > 0) {
      updatedStats =
          updatedStats.takeDamage(poisonDamage, sheltered: sheltered);
    }
    if (mightGain > 0) {
      updatedStats = updatedStats.addStatus(
        StatusEffect(
          id: 'might',
          name: 'Puissance',
          type: StatusType.buff,
          value: mightGain,
          duration: 1, // 1 tour maximum pour l'ennemi
          // Une entrée à part, qui ne rejoint pas la Puissance de l'intention
          // Buff (spec P-43 E0, §4.3 ; ADR-097). Durable, elle sert l'action
          // de la phase, puis vieillit à sa fin (spec P-05 vague 5, A11).
          sourceId: StatusSource.status('might_regen'),
        ),
      );
    }
    if (armorGain > 0) {
      updatedStats = StatGains.apply(
        updatedStats,
        StatGain(GainResource.armor, armorGain, GainSource.status),
        // Un ennemi ne porte aucune règle de classe : il ne joue pas de carte
        // et n'a pas d'identité à orienter (spec P-41, §7.1).
        const [],
      );
    }

    updatedStats = _heal(
      updatedStats.tickStatuses(charges.ids, family: StatusFamily.periodic),
      hpGain,
    );

    return ChargeRules.decay(updatedStats, charges);
  }

  /// Rend [amount] PV au porteur, bornés à ses PV max. Un porteur à 0 PV n'est
  /// pas relevé : chez un ennemi, le Poison ou le Feu du même début de tour
  /// vient de le tuer.
  /// Ni `StatGains`, ni critique, ni vol de vie (spec P-42 tranche 3, A6).
  static EntityStats _heal(EntityStats stats, int amount) {
    if (amount <= 0 || stats.currentPv <= 0) return stats;
    return stats.copyWith(
      currentPv: min(stats.maxPv, stats.currentPv + amount),
    );
  }
}
