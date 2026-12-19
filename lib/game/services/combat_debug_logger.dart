import 'package:flutter/foundation.dart';
import '../../../models/data/encounter_rules_data.dart';
import '../../../models/map_node.dart';
import '../systems/biome_rules.dart';
import '../systems/encounter_system.dart';
import '../systems/tier_rules.dart';

/// Service responsible for logging combat initialization details with formatted output.
class CombatDebugLogger {
  /// Écrit la rencontre composée (spec P-05 vague 7, A34 ; lot 2, C18) : le
  /// niveau, la boucle et la place de l'acte (biomes, L27), la récompense du
  /// nœud, les places tirées, puis le tier, m, k, l'XP et l'or de chaque
  /// ennemi, le champion marqué ; un promu écrit son tier naturel et celui sous
  /// lequel il est tiré.
  static void logCombatInitialization({
    required EncounterRulesData rules,
    required int act,
    required MapNodeType? nodeType,
    required Encounter encounter,
  }) {
    if (!kDebugMode) return;

    // ANSI Escape codes
    const reset = '\x1B[0m';
    const bold = '\x1B[1m';
    const cyan = '\x1B[36m';
    const yellow = '\x1B[33m';
    const green = '\x1B[32m';
    const magenta = '\x1B[35m';
    const red = '\x1B[31m';

    final nodeTypeString = nodeType?.name ?? 'normal';
    final (:loop, :place) = BiomeRules.positionAt(act, rules.loop);

    final buffer = StringBuffer();

    // Helper to build a line with fixed width of 76 characters inside borders
    String buildLine(String content, {String prefix = '', String suffix = ''}) {
      const totalWidth = 76;
      final paddedContent = content.padRight(totalWidth);
      return '$cyan│$reset $prefix$paddedContent$suffix $cyan│$reset';
    }

    buffer.writeln('$cyan┌──────────────────────────────────────────────────────────────────────────────┐$reset');
    buffer.writeln(buildLine('⚔️  COMBAT INITIALIZATION', prefix: '$bold$red', suffix: reset));
    buffer.writeln('$cyan├──────────────────────────────────────────────────────────────────────────────┤$reset');

    buffer.writeln(buildLine('📊 SCALE:', prefix: '$bold$yellow', suffix: reset));
    buffer.writeln(buildLine('  • Act: ${act.toString().padRight(4)} Node Type: $nodeTypeString'));
    buffer.writeln(buildLine(
      '    niveau ${TierRules.levelAt(rules, act)}'
      ' · boucle $loop, place $place'
      ' · recompense ${encounter.reward.toStringAsFixed(1)}'
      ' · places ${encounter.places}',
      prefix: green,
      suffix: reset,
    ));
    buffer.writeln(buildLine(''));

    buffer.writeln(buildLine('👾 GENERATED ENEMIES (Count: ${encounter.enemies.length}):', prefix: '$bold$yellow', suffix: reset));
    for (final enemy in encounter.enemies) {
      final data = enemy.data;
      final champion = enemy.isChampion ? ' champion' : '';
      final climbed = enemy.promotion.tiers;
      final tier = data.boss != null
          ? 'boss'
          : 'Tier ${data.tier}${climbed > 0 ? ' → ${data.tier + climbed}' : ''}';
      final enemyLine = '  - ${data.nameEn} ($tier)$champion,'
          ' m ${enemy.coefficient.toStringAsFixed(3)},'
          ' attaque ${enemy.attackCoefficient.toStringAsFixed(3)},'
          ' pv ${enemy.hpCoefficient.toStringAsFixed(3)},'
          ' k ${enemy.openTierSteps},'
          ' xp ${enemy.xp}, or ${enemy.gold}';
      buffer.writeln(buildLine(enemyLine, prefix: magenta, suffix: reset));
    }

    buffer.writeln('$cyan└──────────────────────────────────────────────────────────────────────────────┘$reset');

    debugPrint(buffer.toString());
  }
}
