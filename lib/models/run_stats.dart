import 'dart:math' show max;

import 'package:meta/meta.dart';

/// Les compteurs d'une run (biomes, vague 6, W28, M149) : ils se sauvegardent
/// avec elle, si bien qu'un combat quitté puis rejoué ne compte qu'une fois.
/// Absents d'une sauvegarde plus ancienne, ils valent zéro.
@immutable
class RunStats {
  /// Le temps passé dans la run, application au premier plan. En cours de run,
  /// il s'arrête à l'ouverture de la partie : `RunController.timedState` y
  /// ajoute le temps écoulé depuis.
  final Duration playTime;

  /// Les tours du héros et les cartes jouées, signatures comprises, des combats
  /// gagnés.
  final int turns;
  final int cardsPlayed;

  /// Les PV et l'Armure ôtés aux ennemis, Feu, Poison et marques compris, et le
  /// plus grand total qu'un seul coup a ôté à un ennemi.
  final int damageDealt;
  final int biggestHit;

  /// Les PV perdus en combat, sans ceux que le héros paie pour jouer.
  final int damageTaken;

  /// Le total des gains, sans soustraire les dépenses.
  final int goldGained;

  /// Les ennemis vaincus hors des nœuds d'élite et de boss, sans les invoqués ;
  /// puis ces nœuds, gagnés. Le boss de la finale n'est pas dans [bosses].
  final int enemies;
  final int elites;
  final int bosses;

  const RunStats({
    this.playTime = Duration.zero,
    this.turns = 0,
    this.cardsPlayed = 0,
    this.damageDealt = 0,
    this.biggestHit = 0,
    this.damageTaken = 0,
    this.goldGained = 0,
    this.enemies = 0,
    this.elites = 0,
    this.bosses = 0,
  });

  RunStats copyWith({
    Duration? playTime,
    int? turns,
    int? cardsPlayed,
    int? damageDealt,
    int? biggestHit,
    int? damageTaken,
    int? goldGained,
    int? enemies,
    int? elites,
    int? bosses,
  }) =>
      RunStats(
        playTime: playTime ?? this.playTime,
        turns: turns ?? this.turns,
        cardsPlayed: cardsPlayed ?? this.cardsPlayed,
        damageDealt: damageDealt ?? this.damageDealt,
        biggestHit: biggestHit ?? this.biggestHit,
        damageTaken: damageTaken ?? this.damageTaken,
        goldGained: goldGained ?? this.goldGained,
        enemies: enemies ?? this.enemies,
        elites: elites ?? this.elites,
        bosses: bosses ?? this.bosses,
      );

  /// Ces compteurs, [hpLost] PV de plus perdus en combat.
  RunStats withDamageTaken(int hpLost) =>
      copyWith(damageTaken: damageTaken + max(0, hpLost));

  Map<String, dynamic> toJson() => {
        'playTimeMs': playTime.inMilliseconds,
        'turns': turns,
        'cardsPlayed': cardsPlayed,
        'damageDealt': damageDealt,
        'biggestHit': biggestHit,
        'damageTaken': damageTaken,
        'goldGained': goldGained,
        'enemies': enemies,
        'elites': elites,
        'bosses': bosses,
      };

  factory RunStats.fromJson(Map<String, dynamic> json) {
    int read(String key) => json[key] as int? ?? 0;
    return RunStats(
      playTime: Duration(milliseconds: read('playTimeMs')),
      turns: read('turns'),
      cardsPlayed: read('cardsPlayed'),
      damageDealt: read('damageDealt'),
      biggestHit: read('biggestHit'),
      damageTaken: read('damageTaken'),
      goldGained: read('goldGained'),
      enemies: read('enemies'),
      elites: read('elites'),
      bosses: read('bosses'),
    );
  }
}
