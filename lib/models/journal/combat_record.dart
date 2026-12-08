import 'package:meta/meta.dart';

import '../map_node.dart';
import '../reward_rarity.dart';

/// Le bilan chiffré d'un combat fini, tel que le point d'acte le consomme.
@immutable
class CombatRecord {
  const CombatRecord({
    required this.nodeType,
    required this.turns,
    required this.heroTurns,
    required this.enemyTurns,
    required this.enemyHpStart,
    required this.heroHpStart,
    required this.heroMaxHp,
    required this.heroDealt,
    required this.enemyRaw,
    required this.absorbed,
    required this.hpLost,
    required this.hpPaid,
    required this.peakRaw,
    required this.healed,
    required this.enemyActed,
    required this.victory,
    required this.playerPower,
    required this.expectedPower,
  });

  final MapNodeType nodeType;
  final int turns;
  final int heroTurns;
  final int enemyTurns;
  final int enemyHpStart;
  final int heroHpStart;
  final int heroMaxHp;

  /// PV réellement retirés aux ennemis par le héros.
  final int heroDealt;

  /// Dégâts des ennemis sur le héros, avant Armure.
  final int enemyRaw;

  /// Part de [enemyRaw] arrêtée par l'Armure du héros.
  final int absorbed;

  /// PV perdus par le héros, tout compris : coups, Poison, Feu et PV payés
  /// pour des cartes.
  final int hpLost;

  /// Part de [hpLost] payée pour des cartes : elle n'use pas, elle se note à
  /// part (spec P-05 vague 7, A29).
  final int hpPaid;

  /// Le plus gros total de dégâts bruts, avant l'Armure, que le héros a subi
  /// sur une seule phase ennemie (A28).
  final int peakRaw;
  final int healed;
  final bool enemyActed;
  final bool victory;
  final double playerPower;
  final double expectedPower;
}

/// Le cumul de l'économie d'un acte : or, deck et récompenses de niveau
/// proposées.
@immutable
class EconomyTally {
  const EconomyTally({
    this.goldGained = 0,
    this.goldSpent = 0,
    this.cardsAdded = 0,
    this.cardsRemoved = 0,
    this.deckSize = 0,
    this.levelUpOffered = const {},
  });

  final int goldGained;
  final int goldSpent;
  final int cardsAdded;
  final int cardsRemoved;
  final int deckSize;
  final Map<RewardRarity, int> levelUpOffered;

  EconomyTally copyWith({
    int? goldGained,
    int? goldSpent,
    int? cardsAdded,
    int? cardsRemoved,
    int? deckSize,
    Map<RewardRarity, int>? levelUpOffered,
  }) =>
      EconomyTally(
        goldGained: goldGained ?? this.goldGained,
        goldSpent: goldSpent ?? this.goldSpent,
        cardsAdded: cardsAdded ?? this.cardsAdded,
        cardsRemoved: cardsRemoved ?? this.cardsRemoved,
        deckSize: deckSize ?? this.deckSize,
        levelUpOffered: levelUpOffered ?? this.levelUpOffered,
      );
}
