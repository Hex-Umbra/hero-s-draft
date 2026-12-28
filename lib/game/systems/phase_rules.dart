import 'dart:math' show max;

import '../../models/data/enemy_phase_data.dart';
import '../../models/enemy_instance.dart';
import '../../models/enemy_intent.dart';
import '../../models/rewind_state.dart';
import 'pack_rules.dart';

/// Les règles pures des phases d'un ennemi (bestiaire, vague 6, A3 à A8,
/// A15, A16) : la phase qu'il atteint, le réglage d'une liste d'ennemis, que
/// `CombatController` pose sur chaque écriture de son état (A5), et les
/// fractions de l'encoche.
abstract final class PhaseRules {
  /// La phase que [enemy] atteint : la plus profonde de celles dont le seuil
  /// est tombé, `PV × 100 < below × PV max` (A3), jamais en deçà de la
  /// sienne — rien ne recule (A4). Un ennemi aux PV nuls reste dans la sienne :
  /// un coup mortel ne fait pas passer (A7, B195). De deux phases sœurs, ses
  /// petits vivants sur [board] en choisissent une ; tant que l'ouverture de
  /// `has_minion` n'est pas annoncée, elle cède à sa sœur dès qu'ils sont tous
  /// morts, jamais l'inverse (vague 10, A16, A25).
  static int reached(EnemyInstance enemy, Iterable<EnemyInstance> board) {
    final stats = enemy.stats;
    var phase = enemy.phaseIndex;
    if (stats.currentPv <= 0) return phase;
    final phases = enemy.data.phases;
    if (phase == phases.length) return phase;
    final hasMinion = PackRules.minionsOf(enemy, board).isNotEmpty;
    final beforeSister = _isBeforeSister(enemy);
    if (beforeSister && !hasMinion && _awaitsOpening(enemy)) phase++;
    for (var i = enemy.phaseIndex + (beforeSister ? 1 : 0);
        i < phases.length;
        i++) {
      final holds = switch (phases[i].when) {
        null => true,
        PhaseCondition.hasMinion => hasMinion,
        PhaseCondition.noMinion => !hasMinion,
      };
      if (holds && stats.currentPv <= highestUnder(phases[i].below, stats.maxPv)) {
        phase = i + 1;
      }
    }
    return phase;
  }

  /// Les PV les plus hauts qui franchissent le seuil [below] de [maxPv] PV max :
  /// le plus grand entier sous lui, `PV × 100 < below × PV max` (A3).
  static int highestUnder(int below, int maxPv) => (below * maxPv - 1) ~/ 100;

  /// Vrai si [enemy] est dans une phase `has_minion` : sa sœur suit.
  static bool _isBeforeSister(EnemyInstance enemy) =>
      enemy.phaseIndex > 0 &&
      enemy.data.phases[enemy.phaseIndex - 1].when == PhaseCondition.hasMinion;

  /// Vrai si l'ouverture de la phase de [enemy] n'est pas encore annoncée : le
  /// pas n'est à 0 qu'avant elle, le cycle la saute ensuite.
  static bool _awaitsOpening(EnemyInstance enemy) =>
      enemy.intentStep == 0 &&
      enemy.data.openingAt(enemy.phaseIndex).isNotEmpty;

  /// [enemy], à qui son Festin n'a rien laissé à manger (bestiaire, vague 10,
  /// A26) : passé à la phase sœur, au début de son ouverture. Lui-même hors
  /// d'une phase `has_minion`.
  static EnemyInstance withoutPrey(EnemyInstance enemy) => _isBeforeSister(enemy)
      ? enemy.copyWith(phaseIndex: enemy.phaseIndex + 1, intentStep: 0)
      : enemy;

  /// Le coup que [enemy] jouera au lieu de son Festin, s'il ne lui reste plus de
  /// petit : la première intention de la phase sœur, à ses valeurs effectives.
  /// Nul hors d'une phase `has_minion`, ou si ce n'est pas un coup.
  static EnemyIntent? blowWithoutPrey(EnemyInstance enemy) {
    if (!_isBeforeSister(enemy)) return null;
    final sister = enemy.phaseIndex + 1;
    final first =
        enemy.data.openingAt(sister).firstOrNull ??
            enemy.data.intentsAt(sister).first;
    return first.lead.effect.type == 'damage'
        ? enemy.effectiveIntentOf(first, share: enemy.data.shareAt(sister))
        : null;
  }

  /// [enemies] réglés : chaque ennemi qui atteint une phase plus profonde y
  /// passe, son pas à [_stepAfter] sur la liste neuve, son intention annoncée
  /// intacte — elle se joue, la liste neuve ne sert qu'au tirage suivant (A6,
  /// B189) —, sauf si la dernière phase atteinte la coupe et que [cuts]
  /// l'admet ([_cut]). Chaque passage l'étourdit des tours que sa phase écrit
  /// (biomes, vague 6, W17), jamais de moins qu'il ne l'était, et son
  /// Recommencement repart alors à neuf (M147).
  /// Rend [enemies] même, sans copie, quand aucun ne passe.
  static List<EnemyInstance> settle(
    List<EnemyInstance> enemies, {
    bool cuts = true,
  }) {
    List<EnemyInstance>? settled;
    for (var i = 0; i < enemies.length; i++) {
      final enemy = enemies[i];
      final phase = reached(enemy, enemies);
      if (phase == enemy.phaseIndex) continue;
      settled ??= List.of(enemies);
      final passed = cuts && enemy.data.phases[phase - 1].cutsIntent
          ? _cut(enemy, phase)
          : enemy.copyWith(
              phaseIndex: phase,
              intentStep: _stepAfter(enemy, phase),
            );
      final stun = crossed(enemy, passed)
          .fold<int>(0, (turns, phase) => max(turns, phase.stun));
      settled[i] = stun == 0
          ? passed
          : passed.copyWith(
              stunTurns: max(enemy.stunTurns, stun),
              rewind: const RewindState(),
            );
    }
    return settled ?? enemies;
  }

  /// [enemy] passé à [phase], qui coupe (biomes, vague 3, M58, M66) : la
  /// première intention de son ouverture est annoncée comme par un tirage, le
  /// pas derrière elle, et rien ne reste de l'annonce perdue. Si elle vise un
  /// allié, `SupportRules.settle` lui en désigne un dans la même écriture.
  static EnemyInstance _cut(EnemyInstance enemy, int phase) => enemy
      .copyWith(phaseIndex: phase)
      .announcing(enemy.data.openingAt(phase).first, step: 1);

  /// Le pas de [enemy] dans la liste de [phase], qu'il atteint : 0, sauf si
  /// chaque phase franchie garde le pas du cycle (`keepStep` ; biomes, vague 2,
  /// C17). L'ouverture de la phase quittée n'y compte pas.
  static int _stepAfter(EnemyInstance enemy, int phase) {
    final crossed = enemy.data.phases.sublist(enemy.phaseIndex, phase);
    if (!crossed.every((phase) => phase.keepStep)) return 0;
    return max(
      0,
      enemy.intentStep - enemy.data.openingAt(enemy.phaseIndex).length,
    );
  }

  /// Les phases que [after] vient de passer depuis [before], la même instance
  /// avant le réglage, dans l'ordre de leurs seuils : toutes celles qu'un seul
  /// coup franchit (bestiaire, vague 10, A19). Une sœur écartée y compte, sans
  /// effet : le chargement refuse `onEnter` à côté de `when`.
  static List<EnemyPhaseData> crossed(
    EnemyInstance before,
    EnemyInstance after,
  ) =>
      after.data.phases.sublist(before.phaseIndex, after.phaseIndex);

  /// La phase que l'écran montre après l'état [applied], quand il montrait
  /// [shown] : celle de l'état s'il est vivant, sinon [shown]. Un état aux PV
  /// nuls peut porter un indice avancé — une carte à deux coups, le premier
  /// fait passer, le second tue (A7) — : ni cri, ni icône, ni sprite sur un
  /// ennemi qui meurt (A14, B195). Un passage se montre quand elle dépasse
  /// [shown].
  static int shownPhase({required int shown, required EnemyInstance applied}) =>
      applied.stats.currentPv > 0 ? applied.phaseIndex : shown;

  /// Les indices des phases encore devant [enemy], une par seuil, dans l'ordre :
  /// de deux phases sœurs, la première, et aucune des deux une fois l'une
  /// atteinte (vague 10, A16).
  static List<int> ahead(EnemyInstance enemy) {
    final phases = enemy.data.phases;
    return [
      for (var i = enemy.phaseIndex; i < phases.length; i++)
        if (i == 0 || phases[i].below < phases[i - 1].below) i + 1,
    ];
  }

  /// Les fractions de PV max où l'encoche se marque sur la barre de [enemy] :
  /// les seuils encore devant lui seulement, du plus haut au plus bas — un
  /// seuil franchi n'est plus marqué (A15, B194).
  static List<double> notchFractions(EnemyInstance enemy) => [
        for (final phase in ahead(enemy))
          enemy.data.phases[phase - 1].below / 100,
      ];
}
