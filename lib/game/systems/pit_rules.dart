import 'dart:math' show max;

import '../../models/combat_state.dart';
import '../../models/enemy_instance.dart';
import '../../models/grave_pit.dart';

/// Ce que l'annonce d'un enterrement peut dire (biomes, vague 2, C8) : la carte
/// marquée partira, la fosse est pleine, ou aucune carte n'est marquée.
enum Burial { marked, pitFull, noMark }

/// Les règles pures de la fosse (biomes, vague 2, C4 à C11) : qui la porte, ce
/// qu'une écriture du combat y change, quand une carte se marque et quand une
/// autre se déterre. `CombatController` les applique et déplace les cartes.
abstract final class PitRules {
  /// Celui dont la fosse du combat est la fosse (C6) : le premier de [board]
  /// qui enterre ; nul si aucun ne le fait.
  static EnemyInstance? bearerOf(Iterable<EnemyInstance> board) =>
      board.where((enemy) => enemy.data.pitSize != null).firstOrNull;

  /// [after], l'état qui va s'écrire sur [before], sa fosse à jour et le nombre
  /// de cartes enterrées posé sur son porteur (C9). La carte marquée se libère
  /// quand l'enterrement annoncé est coupé (biomes, vague 3, M66). Rend [after]
  /// même, sans copie, quand rien ne change.
  static CombatState settle(CombatState before, CombatState after) {
    final bearer = bearerOf(after.enemies);
    final followed = _followed(before, after, bearer);
    final pit = followed.markedCardId != null && !_announcesBurial(bearer)
        ? followed.copyWith(clearMark: true)
        : followed;
    List<EnemyInstance>? enemies;
    for (final (i, enemy) in after.enemies.indexed) {
      final buried = enemy.id == bearer?.id ? pit.buried.length : 0;
      if (buried == enemy.buriedCards) continue;
      enemies ??= List.of(after.enemies);
      enemies[i] = enemy.copyWith(buriedCards: buried);
    }
    return enemies == null && identical(pit, after.pit)
        ? after
        : after.copyWith(enemies: enemies, pit: pit);
  }

  /// La fosse de [after] (C10) : le tour du joueur qui s'ouvre n'en garde que
  /// les cartes ; pendant ce tour, ce que [bearer] vient de perdre s'ajoute au
  /// compte ; la phase ennemie n'y touche pas.
  static GravePit _followed(
    CombatState before,
    CombatState after,
    EnemyInstance? bearer,
  ) {
    if (after.turnPhase != TurnPhase.player) return after.pit;
    if (before.turnPhase != TurnPhase.player) {
      return GravePit(buried: after.pit.buried);
    }
    final was = bearerOf(before.enemies);
    if (was == null || was.id != bearer?.id) return after.pit;
    final lost = _lost(was.stats.currentPv, bearer!.stats.currentPv) +
        _lost(was.stats.armure, bearer.stats.armure);
    return lost == 0
        ? after.pit
        : after.pit.copyWith(effort: after.pit.effort + lost);
  }

  /// Ce qui a baissé de [before] à [after], jamais plus que ce qu'il y avait.
  static int _lost(int before, int after) => max(0, before - max(0, after));

  static bool _announcesBurial(EnemyInstance? bearer) =>
      bearer?.currentIntent?.effects.any((effect) => effect.isBury) ?? false;

  /// Vrai si le porteur annonce un enterrement et que sa fosse a une place
  /// (C4).
  static bool canMark(CombatState state) {
    final bearer = bearerOf(state.enemies);
    return bearer != null &&
        _announcesBurial(bearer) &&
        state.pit.buried.length < bearer.data.pitSize!;
  }

  /// Ce que dit l'annonce de [enemyId] s'il enterre (C8). Un second porteur n'a
  /// ni fosse ni marque (C6) : rien ne partira par lui.
  static Burial burialOf(CombatState state, String enemyId) {
    final bearer = bearerOf(state.enemies);
    final pit = state.pit;
    if (bearer == null || bearer.id != enemyId) return Burial.noMark;
    if (pit.markedCardId != null) return Burial.marked;
    return pit.buried.length >= bearer.data.pitSize!
        ? Burial.pitFull
        : Burial.noMark;
  }

  /// Vrai si la dernière carte enterrée revient (C11) : le compte du tour est au
  /// seuil du porteur, et rien n'a encore été déterré ce tour.
  static bool canUnearth(CombatState state) {
    final threshold = bearerOf(state.enemies)?.unearthThreshold;
    final pit = state.pit;
    return threshold != null &&
        pit.buried.isNotEmpty &&
        !pit.hasUnearthed &&
        pit.effort >= threshold;
  }
}
