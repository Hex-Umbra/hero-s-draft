import '../../models/data/enemy_data.dart';
import '../../models/enemy_instance.dart';
import '../../models/enemy_trait.dart';
import 'encounter_system.dart';

/// Les règles pures de l'invocation et de la meute sur le plateau (spec P-05
/// vague 5, §5.5, A22, A23) : le compte des invoqués, la garde d'une
/// invocation, l'aura et le rôle de meute, et les champs calculés que chaque
/// écrivain de la liste des ennemis relance.
abstract final class PackRules {
  /// Les invoqués vivants de [summonerId] sur [board], lus par `summonerId`.
  static int livingSummonsOf(
    String summonerId,
    Iterable<EnemyInstance> board,
  ) =>
      board.where((e) => e.summonerId == summonerId).length;

  /// Les petits de [parent] sur [board], à PV > 0, lus par `summonerId`
  /// (bestiaire, vague 10, A23, A25) : ceux qu'un Festin mange et qui
  /// choisissent entre deux phases sœurs. Un mort pas encore nettoyé n'en est
  /// plus.
  static Iterable<EnemyInstance> minionsOf(
    EnemyInstance parent,
    Iterable<EnemyInstance> board,
  ) =>
      board.where((e) => e.summonerId == parent.id && e.stats.currentPv > 0);

  /// Vrai si [summoner], un invocateur, peut invoquer sur [board] : moins de
  /// `max` invoqués vivants, et moins de six ennemis sur le plateau (A22).
  static bool hasRoomToSummon(
    EnemyInstance summoner,
    Iterable<EnemyInstance> board,
  ) =>
      livingSummonsOf(summoner.id, board) < summoner.data.summon!.max &&
      hasSeat(board);

  /// Vrai si un ennemi de plus tient sur [board] : moins de six.
  static bool hasSeat(Iterable<EnemyInstance> board) =>
      board.length < EncounterSystem.boardEnemies;

  /// La condition `can_summon` (spec P-05 vague 5, A27) : [enemy] invoque, et
  /// en a la place sur [board] — la règle même de l'invocation, lue sur l'état
  /// des seuls ennemis (B166).
  static bool canSummon(EnemyInstance enemy, Iterable<EnemyInstance> board) =>
      enemy.data.summon != null && hasRoomToSummon(enemy, board);

  /// Le trait de meute de [data] ; nul s'il n'en porte pas.
  static PackTrait? packOf(EnemyData data) =>
      data.traits.whereType<PackTrait>().firstOrNull;

  /// Vrai pour un chef de meute : un invocateur au trait `pack`. Un second
  /// n'entre pas sur un plateau où un premier vit (spec §5.4, `tient`).
  static bool isPackLeader(EnemyData data) =>
      data.summon != null && packOf(data) != null;

  /// La Puissance de meute de [enemy] sur [board] (spec §5.5) : `value` par
  /// invoqué vivant pour l'invocateur au trait, `value` pour l'invoqué au
  /// trait dont l'invocateur est sur [board], 0 sinon. Un invocateur au trait,
  /// invoqué lui-même par un `call`, reste le chef de la sienne (biomes, vague 6,
  /// W19).
  static int auraOf(EnemyInstance enemy, Iterable<EnemyInstance> board) {
    final pack = packOf(enemy.data);
    if (pack == null) return 0;
    final summonerId = enemy.summonerId;
    if (summonerId != null && enemy.data.summon == null) {
      return board.any((e) => e.id == summonerId) ? pack.value : 0;
    }
    return pack.value * livingSummonsOf(enemy.id, board);
  }

  /// Le rôle de meute de [enemy] : celui que [refresh] a posé ; sinon, pour
  /// une instance jamais recalculée, chef s'il invoque, orphelin s'il ne
  /// l'est pas (D12). Nul sans trait `pack`.
  static PackRole? roleOf(EnemyInstance enemy) {
    if (packOf(enemy.data) == null) return null;
    return enemy.packRole ??
        (enemy.data.summon != null ? PackRole.leader : PackRole.orphan);
  }

  /// Le rôle que [enemy] tient sur [board] : chef pour un invocateur au
  /// trait, membre ou orphelin pour un invoqué au trait, nul sinon.
  static PackRole? _roleOn(EnemyInstance enemy, Iterable<EnemyInstance> board) {
    if (packOf(enemy.data) == null) return null;
    if (enemy.data.summon != null) return PackRole.leader;
    final summonerId = enemy.summonerId;
    if (summonerId != null) {
      return board.any((e) => e.id == summonerId)
          ? PackRole.member
          : PackRole.orphan;
    }
    return null;
  }

  /// [board], chaque instance à son compte d'invoqués vivants, sa Puissance
  /// de meute et son rôle.
  static List<EnemyInstance> refresh(List<EnemyInstance> board) => [
        for (final enemy in board) _refreshed(enemy, board),
      ];

  static EnemyInstance _refreshed(
    EnemyInstance enemy,
    List<EnemyInstance> board,
  ) {
    final role = _roleOn(enemy, board);
    return enemy.copyWith(
      livingSummons: livingSummonsOf(enemy.id, board),
      auraMight: auraOf(enemy, board),
      packRole: role,
      clearPackRole: role == null,
    );
  }
}
