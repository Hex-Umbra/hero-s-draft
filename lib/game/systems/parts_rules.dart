import '../../l10n/app_localizations.dart';
import '../../models/data/enemy_parts.dart';
import '../../models/enemy_instance.dart';
import '../../models/fallen_enemy.dart';
import '../../models/status_effect.dart';
import '../services/effect_resolver.dart';

/// Les règles pures d'un ennemi fait de parties (biomes, vague 4, F8) : la rage
/// que chaque perte donne aux membres qui restent, et son cri.
/// `CombatController` ouvre les parties et compte les perdues.
abstract final class PartsRules {
  /// Les ennemis de [after] qui ont perdu des membres depuis [before], et la
  /// Puissance que chacun de ceux qui restent y gagne : `rage` par membre perdu.
  /// Un ennemi vaincu n'y est plus : au dernier membre, nul n'enrage.
  static List<({PartedEnemy bearer, int might})> rages(
    Iterable<DividedEnemy> before,
    Iterable<DividedEnemy> after,
  ) =>
      [
        for (final bearer in after.whereType<PartedEnemy>())
          if (bearer.brokenIds.length - _brokenOf(bearer, before)
              case final lost when lost > 0)
            (bearer: bearer, might: lost * bearer.enemy.data.parts!.rage),
      ];

  /// Les membres que [bearer] avait déjà perdus dans [states] ; 0 s'il n'y est
  /// pas.
  static int _brokenOf(PartedEnemy bearer, Iterable<DividedEnemy> states) =>
      states
          .where((divided) => divided.enemy.id == bearer.enemy.id)
          .firstOrNull
          ?.brokenIds
          .length ??
      0;

  /// Les tours que dure la rage : tout le combat.
  static const int _rageTurns = 99;

  /// [board], chaque membre des ennemis de [rages] enragé : leur Puissance, hors
  /// échelle, sous sa propre source, où deux pertes s'ajoutent.
  static List<EnemyInstance> enraged(
    List<EnemyInstance> board,
    List<({PartedEnemy bearer, int might})> rages,
  ) =>
      rages.isEmpty
          ? board
          : [
              for (final enemy in board)
                rages.where((r) => r.bearer.holds(enemy.id)).fold(
                      enemy,
                      (enemy, rage) => enemy.copyWith(
                        stats: enemy.stats.addStatus(
                          EffectResolver.createStatus(
                            'might',
                            rage.might,
                            _rageTurns,
                            sourceId:
                                StatusSource.rage(rage.bearer.enemy.data.id),
                          )!,
                        ),
                      ),
                    ),
            ];

  /// Le cri de [parts], et la Puissance [might] que les autres gagnent.
  static String shoutOf(
    EnemyParts parts,
    int might,
    AppLocalizations l10n,
    String locale,
  ) =>
      l10n.rageShout(parts.shoutOf(locale), might);
}
