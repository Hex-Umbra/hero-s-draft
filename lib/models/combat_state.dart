import 'dart:math' show max;

import 'package:meta/meta.dart';
import 'enemy_instance.dart';
import 'fire_wave_report.dart';

enum TurnPhase { player, enemy }

/// L'échelle d'un combat : ce qui fait les PV et la Puissance d'un ennemi qui
/// y entre (spec P-05 vague 5, A16). Écrite à l'ouverture, lue par
/// l'invocation.
@immutable
class CombatScale {
  final int enemyLevel;
  final int act;
  final bool isBoss;
  final bool isElite;

  const CombatScale({
    this.enemyLevel = 1,
    this.act = 1,
    this.isBoss = false,
    this.isElite = false,
  });

  factory CombatScale.fromJson(Map<String, dynamic> json) => CombatScale(
        enemyLevel: json['enemyLevel'] as int? ?? 1,
        act: json['act'] as int? ?? 1,
        isBoss: json['isBoss'] as bool? ?? false,
        isElite: json['isElite'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'enemyLevel': enemyLevel,
        'act': act,
        'isBoss': isBoss,
        'isElite': isElite,
      };

  @override
  bool operator ==(Object other) =>
      other is CombatScale &&
      other.enemyLevel == enemyLevel &&
      other.act == act &&
      other.isBoss == isBoss &&
      other.isElite == isElite;

  @override
  int get hashCode => Object.hash(enemyLevel, act, isBoss, isElite);
}

@immutable
class CombatState {
  final List<EnemyInstance> enemies;
  final List<EnemyInstance> pendingEnemies;
  final List<EnemyInstance> defeatedEnemies;
  final TurnPhase turnPhase;
  final int turnCount;
  final String? selectedEnemyId;
  final bool isCombatEnded;
  final bool isVictory;

  /// Par id de signature, le tour à partir duquel elle se rejoue (spec P-43
  /// E4, §4.2 ; A7). Absente : disponible. Écrite une fois, au jeu ; lue par
  /// soustraction ; jamais décomptée. Un `CombatState` neuf la porte vide —
  /// toutes les signatures sont prêtes au premier tour de chaque combat
  /// (D41). **Jamais sérialisée** : ni `toJson` ni `fromJson` ne la lisent.
  final Map<String, int> signaturesReadyOn;

  /// Le dernier tour où une carte (ou une signature) a été jouée, et combien
  /// l'ont été ce tour-là (spec P-44 lot 1, A12). Le compte du tour se lit par
  /// [cardsPlayedThisTurn] : aucune remise à zéro au changement de tour.
  /// **Jamais sérialisés**, comme [signaturesReadyOn].
  final int lastPlayedTurn;
  final int playedOnLastPlayedTurn;

  /// Le compte rendu de la dernière vague du Feu jouée, `null` hors de la
  /// chaîne (spec P-53, A12). **Jamais sérialisé**, comme [signaturesReadyOn].
  final FireWaveReport? fireWaveReport;

  /// L'échelle du combat, que l'invoqué prend (A16).
  final CombatScale scale;

  /// Les acteurs de la phase ennemie, figés à son premier pas (A21) : seuls
  /// eux tirent leur intention à sa fin. Nulle hors d'une phase jouée : alors
  /// tous tirent.
  final List<String>? phaseActorIds;

  CombatState({
    List<EnemyInstance> enemies = const [],
    List<EnemyInstance> pendingEnemies = const [],
    List<EnemyInstance> defeatedEnemies = const [],
    this.turnPhase = TurnPhase.player,
    this.turnCount = 1,
    this.selectedEnemyId,
    this.isCombatEnded = false,
    this.isVictory = false,
    Map<String, int> signaturesReadyOn = const {},
    this.lastPlayedTurn = 0,
    this.playedOnLastPlayedTurn = 0,
    this.fireWaveReport,
    this.scale = const CombatScale(),
    List<String>? phaseActorIds,
  })  : enemies = List.unmodifiable(enemies),
        pendingEnemies = List.unmodifiable(pendingEnemies),
        defeatedEnemies = List.unmodifiable(defeatedEnemies),
        signaturesReadyOn = Map.unmodifiable(signaturesReadyOn),
        phaseActorIds =
            phaseActorIds == null ? null : List.unmodifiable(phaseActorIds);

  CombatState copyWith({
    List<EnemyInstance>? enemies,
    List<EnemyInstance>? pendingEnemies,
    List<EnemyInstance>? defeatedEnemies,
    TurnPhase? turnPhase,
    int? turnCount,
    String? selectedEnemyId,
    bool? isCombatEnded,
    bool? isVictory,
    Map<String, int>? signaturesReadyOn,
    int? lastPlayedTurn,
    int? playedOnLastPlayedTurn,
    FireWaveReport? fireWaveReport,
    CombatScale? scale,
    List<String>? phaseActorIds,
    bool clearSelectedEnemy = false,
    bool clearFireWaveReport = false,
    bool clearPhaseActorIds = false,
  }) {
    return CombatState(
      enemies: enemies ?? this.enemies,
      pendingEnemies: pendingEnemies ?? this.pendingEnemies,
      defeatedEnemies: defeatedEnemies ?? this.defeatedEnemies,
      turnPhase: turnPhase ?? this.turnPhase,
      turnCount: turnCount ?? this.turnCount,
      selectedEnemyId: clearSelectedEnemy
          ? null
          : (selectedEnemyId ?? this.selectedEnemyId),
      isCombatEnded: isCombatEnded ?? this.isCombatEnded,
      isVictory: isVictory ?? this.isVictory,
      signaturesReadyOn: signaturesReadyOn ?? this.signaturesReadyOn,
      lastPlayedTurn: lastPlayedTurn ?? this.lastPlayedTurn,
      playedOnLastPlayedTurn:
          playedOnLastPlayedTurn ?? this.playedOnLastPlayedTurn,
      fireWaveReport: clearFireWaveReport
          ? null
          : (fireWaveReport ?? this.fireWaveReport),
      scale: scale ?? this.scale,
      phaseActorIds: clearPhaseActorIds
          ? null
          : (phaseActorIds ?? this.phaseActorIds),
    );
  }

  /// Les cartes et signatures jouées pendant le tour courant : 0 dès qu'un
  /// nouveau tour s'ouvre.
  int get cardsPlayedThisTurn =>
      lastPlayedTurn == turnCount ? playedOnLastPlayedTurn : 0;

  /// Cet état, un jeu de plus compté dans le tour courant.
  CombatState recordCardPlayed() => copyWith(
        lastPlayedTurn: turnCount,
        playedOnLastPlayedTurn: cardsPlayedThisTurn + 1,
      );

  /// Dans combien de tours joueur la signature [id] revient : 0 si elle est
  /// prête. Ne bouge pas pendant le tour ennemi.
  int signatureTurnsLeft(String id) {
    final readyOn = signaturesReadyOn[id];
    return readyOn == null ? 0 : max(0, readyOn - turnCount);
  }

  bool isSignatureReady(String id) => signatureTurnsLeft(id) == 0;

  factory CombatState.fromJson(Map<String, dynamic> json) {
    var enemiesJson = json['enemies'] as List?;
    List<EnemyInstance> parsedEnemies = [];
    if (enemiesJson != null) {
      parsedEnemies = enemiesJson
          .map((e) => EnemyInstance.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    var pendingEnemiesJson = json['pendingEnemies'] as List?;
    List<EnemyInstance> parsedPendingEnemies = [];
    if (pendingEnemiesJson != null) {
      parsedPendingEnemies = pendingEnemiesJson
          .map((e) => EnemyInstance.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    var defeatedEnemiesJson = json['defeatedEnemies'] as List?;
    List<EnemyInstance> parsedDefeatedEnemies = [];
    if (defeatedEnemiesJson != null) {
      parsedDefeatedEnemies = defeatedEnemiesJson
          .map((e) => EnemyInstance.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    return CombatState(
      enemies: parsedEnemies,
      pendingEnemies: parsedPendingEnemies,
      defeatedEnemies: parsedDefeatedEnemies,
      turnPhase: TurnPhase.values.firstWhere(
        (e) => e.toString().split('.').last == json['turnPhase'],
        orElse: () => TurnPhase.player,
      ),
      turnCount: json['turnCount'] as int? ?? 1,
      selectedEnemyId: json['selectedEnemyId'] as String?,
      isCombatEnded: json['isCombatEnded'] as bool? ?? false,
      isVictory: json['isVictory'] as bool? ?? false,
      scale: json['scale'] == null
          ? const CombatScale()
          : CombatScale.fromJson(json['scale'] as Map<String, dynamic>),
      phaseActorIds: (json['phaseActorIds'] as List?)?.cast<String>(),
    );
  }

  Map<String, dynamic> toJson() => {
    'enemies': enemies.map((e) => e.toJson()).toList(),
    'pendingEnemies': pendingEnemies.map((e) => e.toJson()).toList(),
    'defeatedEnemies': defeatedEnemies.map((e) => e.toJson()).toList(),
    'turnPhase': turnPhase.toString().split('.').last,
    'turnCount': turnCount,
    'selectedEnemyId': selectedEnemyId,
    'isCombatEnded': isCombatEnded,
    'isVictory': isVictory,
    'scale': scale.toJson(),
    'phaseActorIds': phaseActorIds,
  };
}
