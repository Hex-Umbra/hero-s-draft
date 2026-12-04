import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/data/model_extensions.dart';
import '../../models/enemy_instance.dart';
import '../../models/enemy_intent.dart';

/// Une pastille d'intention : son icône, sa couleur et sa valeur (spec P-05,
/// §4.2).
class IntentPip {
  final IconData icon;
  final Color color;
  final String value;

  /// La valeur est barrée : l'ennemi ne fait rien ce tour.
  final bool struck;

  /// La pastille d'attente d'une intention pas encore connue.
  final bool waiting;

  const IntentPip({
    required this.icon,
    required this.color,
    required this.value,
    required this.struck,
    required this.waiting,
  });
}

/// Les pastilles d'une intention, que le panneau et la fiche dessinent sans
/// rien savoir de plus.
abstract final class IntentPips {
  /// Une pastille par effet, dans l'ordre des effets (B6) ; sans intention,
  /// la pastille d'attente. Le « +1 » n'est pas construit (B56).
  static List<IntentPip> of(
    EnemyIntent? intent, {
    required bool skipped,
    required AppLocalizations l10n,
  }) {
    if (intent == null) {
      return [
        IntentPip(
          icon: Icons.hourglass_empty,
          color: Colors.white30,
          value: l10n.waitingIntents,
          struck: false,
          waiting: true,
        ),
      ];
    }
    return [for (final effect in intent.effects) _pip(effect, skipped, l10n)];
  }

  static IntentPip _pip(
    EnemyEffect effect,
    bool skipped,
    AppLocalizations l10n,
  ) {
    final (icon, color) = effect.line!.role == CastableRole.follow
        ? followVisuals(effect)
        : visuals(IntentKind.of(effect));
    return IntentPip(
      icon: icon,
      color: skipped ? Colors.white38 : color,
      value: IntentTexts.compactValue(effect, l10n),
      struck: skipped,
      waiting: false,
    );
  }

  /// L'icône et la couleur d'un genre d'intention ; les quatre paliers
  /// d'attaque suivent `IntentKind.attackThresholds`. La légende du tutoriel
  /// les lit ici.
  static (IconData, Color) visuals(IntentKind kind) => switch (kind) {
        IntentKind.quickAttack => (Icons.bolt, const Color(0xFFF39C12)),
        IntentKind.attack => (Icons.flash_on, const Color(0xFFFF7675)),
        IntentKind.heavyAttack => (Icons.whatshot, const Color(0xFFE74C3C)),
        IntentKind.devastatingAttack => (Icons.gavel, const Color(0xFFC0392B)),
        IntentKind.defend => (Icons.shield, const Color(0xFF448AFF)),
        IntentKind.buff => (Icons.trending_up, const Color(0xFFE040FB)),
        IntentKind.breakArmor =>
          (Icons.remove_moderator, const Color(0xFFFF6E40)),
        IntentKind.summon => (Icons.group_add, const Color(0xFFE040FB)),
      };

  /// L'icône et la couleur du complément d'un coup : celles du statut ou de
  /// la charge qu'il pose, le cœur vert du vol de vie, la pièce du larcin
  /// (A15).
  static (IconData, Color) followVisuals(EnemyEffect effect) {
    final key = effect.effect.type == 'apply_status'
        ? effect.effect.statusId
        : effect.effect.type;
    return switch (key) {
      'poison' => (Icons.science_rounded, Colors.greenAccent),
      'freeze' => (Icons.ac_unit_rounded, Colors.lightBlueAccent),
      'burn' => (Icons.local_fire_department_rounded, Colors.orangeAccent),
      'shock' => (Icons.flash_on_rounded, Colors.amberAccent),
      'weakness' => (Icons.trending_down_rounded, Colors.purpleAccent),
      'vulnerable' => (Icons.gps_fixed_rounded, Colors.deepOrangeAccent),
      'lifesteal' => (Icons.favorite_rounded, const Color(0xFF69F0AE)),
      'steal_gold' => (Icons.paid_rounded, const Color(0xFFFFD54F)),
      _ => throw ArgumentError.value(
          key,
          'effect',
          "aucune pastille pour ce complément",
        ),
    };
  }
}

/// Les trois textes d'une intention : la valeur de sa pastille, la phrase et le
/// libellé de son infobulle.
abstract final class IntentTexts {
  /// La valeur affichée dans la pastille d'un effet : la valeur nue d'un
  /// complément (un pourcentage pour le vol de vie), les dégâts nus d'un
  /// `damage` (« 3×2 » à plusieurs coups), l'Armure nue d'un `break_armor`, un gain signé pour tout autre
  /// effet.
  static String compactValue(EnemyEffect effect, AppLocalizations l10n) {
    final value = effect.effect.value;
    final hits = effect.effect.hits;
    if (effect.effect.type == 'damage' && hits > 1) return '$value×$hits';
    if (effect.line?.role == CastableRole.follow) {
      return effect.effect.type == 'lifesteal'
          ? l10n.intentPercent(value)
          : '$value';
    }
    return const ['damage', 'break_armor'].contains(effect.effect.type)
        ? '$value'
        : '+$value';
  }

  /// L'invocation de [enemy], lue sur l'instance (spec P-05 vague 5, A23) :
  /// le nom de l'invoqué, ses invoqués vivants et leur plus grand nombre ;
  /// nulle s'il n'invoque pas.
  static ({String name, int current, int max})? summonOf(
    EnemyInstance enemy,
    String locale,
  ) {
    final link = enemy.data.summon;
    if (link == null) return null;
    return (
      name: link.enemy.getName(locale),
      current: enemy.livingSummons,
      max: link.max,
    );
  }

  /// La phrase de l'infobulle d'une intention, sous son libellé complet,
  /// choisie sur le genre de son premier effet (B10), ou, avec un complément,
  /// sur le genre de celui-ci. [skippedState] est le nom de l'état rompu d'un
  /// ennemi qui ne fera rien ce tour : sa phrase remplace l'explication de
  /// l'intention. [statusName] nomme le statut ou la charge d'un complément ;
  /// `l10n.statusName` par défaut. [summon], lu par [summonOf], est exigé
  /// pour une invocation.
  static String explanation(
    AppLocalizations l10n, {
    required EnemyIntent? intent,
    required String enemyName,
    String? skippedState,
    String Function(String id)? statusName,
    ({String name, int current, int max})? summon,
  }) {
    if (intent == null) return l10n.intentWaitingExplanation(enemyName);
    if (skippedState != null) return l10n.intentSkipped(skippedState);
    final value = intent.lead.effect.value;
    if (intent.effects.length == 2) {
      final follow = intent.effects[1];
      final amount = follow.effect.value;
      return switch (IntentFollow.of(follow)) {
        IntentFollow.afflict => l10n.intentAttackAfflictExplanation(
            enemyName,
            value,
            amount,
            (statusName ?? l10n.statusName)(follow.effect.statusId!),
          ),
        IntentFollow.drain =>
          l10n.intentAttackDrainExplanation(enemyName, value, amount),
        IntentFollow.steal =>
          l10n.intentAttackStealExplanation(enemyName, value, amount),
      };
    }
    final hits = intent.lead.effect.hits;
    return switch (IntentKind.of(intent.lead)) {
      IntentKind.quickAttack ||
      IntentKind.attack ||
      IntentKind.heavyAttack ||
      IntentKind.devastatingAttack =>
        hits > 1
            ? l10n.intentMultiAttackExplanation(enemyName, value, hits)
            : l10n.intentAttackExplanation(enemyName, value),
      IntentKind.defend => l10n.intentDefendExplanation(enemyName, value),
      IntentKind.buff => l10n.intentBuffExplanation(enemyName, value),
      IntentKind.breakArmor =>
        l10n.intentBreakArmorExplanation(enemyName, value),
      IntentKind.summon => l10n.intentSummonExplanation(
          enemyName,
          summon!.name,
          summon.current,
          summon.max,
          value,
        ),
    };
  }

  /// Le libellé de l'infobulle : celui du premier effet, avec sa valeur, et ses
  /// coups quand il en porte plusieurs.
  static String label(AppLocalizations l10n, EnemyIntent? intent) {
    if (intent == null) return l10n.waitingIntents;
    final lead = intent.lead;
    final kind = IntentKind.of(lead);
    final value = lead.effect.value;
    final hits = lead.effect.hits;
    return hits > 1
        ? l10n.intentLabelHits(kind.title(l10n), value, hits)
        : kind.label(l10n, value);
  }
}
