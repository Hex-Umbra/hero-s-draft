import 'dart:math' show max;

import 'package:meta/meta.dart';
import 'act_stage.dart';
import 'data/card_data.dart' show CardType;
import 'enemy_instance.dart';
import 'fallen_enemy.dart';
import 'fire_wave_report.dart';
import 'grave_pit.dart';
import 'rewind_state.dart';
import 'seduced_play.dart';

enum TurnPhase { player, enemy }

/// Le nœud d'un combat : l'acte, son niveau et le type de nœud, d'où se lisent la
/// récompense et, avec son tier, la force d'un ennemi (vague 7, lot 2, C12 ;
/// biomes, M22). Écrit à l'ouverture, lu par l'ennemi du debug, qui prend
/// l'échelle d'un ennemi seul à ce nœud (C17).
@immutable
class CombatScale {
  /// L'acte situé dans la run, son niveau compris.
  final ActStage stage;
  final bool isBoss;
  final bool isElite;

  const CombatScale({
    this.stage = const ActStage(act: 1, loop: 1, place: 1, level: 1),
    this.isBoss = false,
    this.isElite = false,
  });

  @override
  bool operator ==(Object other) =>
      other is CombatScale &&
      other.stage == stage &&
      other.isBoss == isBoss &&
      other.isElite == isElite;

  @override
  int get hashCode => Object.hash(stage, isBoss, isElite);
}

/// La fermeture de la phase ennemie, jouée (biomes, vague 3, M60) : une neuve à
/// chaque fois, que l'écran reconnaît à son identité. [poisoned] dit si le
/// Poison du héros y a frappé : ses dégâts en ont la couleur. [debt] est ce que
/// la dette de ses Contrats lui a pris ensuite, en PV (vague 4, F21).
@immutable
class PhaseClosing {
  final bool poisoned;
  final int debt;

  const PhaseClosing({required this.poisoned, this.debt = 0});
}

@immutable
class CombatState {
  final List<EnemyInstance> enemies;
  final List<EnemyInstance> pendingEnemies;
  final List<EnemyInstance> defeatedEnemies;

  /// Les ennemis dont d'autres tiennent la place : tombés en pièces (biomes,
  /// vague 2, C18) ou faits de parties (vague 4, F4). Hors d'[enemies] et hors
  /// de [defeatedEnemies] ; tant qu'il y en a un, le combat n'est pas gagné
  /// (C23).
  final List<DividedEnemy> divided;
  final TurnPhase turnPhase;
  final int turnCount;
  final String? selectedEnemyId;
  final bool isCombatEnded;
  final bool isVictory;

  /// Par id de signature, le tour à partir duquel elle se rejoue (spec P-43
  /// E4, §4.2 ; A7). Absente : disponible. Écrite une fois, au jeu ; lue par
  /// soustraction ; jamais décomptée. Un `CombatState` neuf la porte vide —
  /// toutes les signatures sont prêtes au premier tour de chaque combat
  /// (D41).
  final Map<String, int> signaturesReadyOn;

  /// Le dernier tour où une carte (ou une signature) a été jouée, et combien
  /// l'ont été ce tour-là (spec P-44 lot 1, A12). Le compte du tour se lit par
  /// [cardsPlayedThisTurn] : aucune remise à zéro au changement de tour.
  final int lastPlayedTurn;
  final int playedOnLastPlayedTurn;

  /// Ce que le combat ajoutera aux statistiques de la run s'il est gagné
  /// (biomes, vague 6, M149) : les cartes et signatures jouées, les PV et
  /// l'Armure ôtés aux ennemis, et le plus gros coup.
  final int cardsPlayed;
  final int damageDealt;
  final int biggestHit;

  /// Les ids des cartes que le héros a envoyées à une pile en les jouant pendant
  /// le tour courant, dans leur ordre (biomes, vague 5, V10) : ce qu'un vol
  /// remonte. Une carte refusée en est (V16). Ni signature, qui n'a pas de pile, ni carte d'un tour d'avant : la
  /// liste se vide quand un tour s'ouvre.
  final List<String> stealableIds;

  /// Ce que la Séduction a fait de la dernière carte ou signature que le héros a
  /// voulu jouer ; nul si elle s'est jouée (biomes, vague 5, V15). Écrit avant le
  /// coup qu'elle lui donne.
  final SeducedPlay? seducedPlay;

  /// Le compte rendu de la dernière vague du Feu jouée, `null` hors de la
  /// chaîne (spec P-53, A12).
  final FireWaveReport? fireWaveReport;

  /// Le nœud du combat : son acte et son type (C17).
  final CombatScale scale;

  /// Les acteurs de la phase ennemie, figés à son premier pas (A21) : seuls
  /// eux tirent leur intention à sa fin ; qui y a passé son tour étourdi n'en est
  /// plus (biomes, vague 6, W17). Nulle hors d'une phase jouée : alors
  /// tous tirent.
  final List<String>? phaseActorIds;

  /// Les ennemis que le passage d'un autre a fait entrer pendant la phase
  /// ennemie ouverte (bestiaire, vague 10, A20) : ils n'y agissent pas, et
  /// gardent l'intention qu'ils ont tirée en entrant. Vide à l'ouverture de
  /// chaque phase ennemie.
  final Set<String> phaseEntrantIds;

  /// La fermeture de la phase ennemie ouverte, si elle est jouée ; nulle sinon.
  /// Elle ne se joue qu'une fois par phase (biomes, vague 3, M60).
  final PhaseClosing? phaseClosing;

  /// La fosse du combat, vide et sans marque tant que personne n'enterre
  /// (biomes, vague 2, C7).
  final GravePit pit;

  /// Les espèces que les `call` de ce combat ont déjà tirées (biomes, vague 6,
  /// W18) : aucune ne revient. Les petits d'un invoqué n'y comptent pas.
  final Set<String> calledSpecies;

  /// La main que Déjà-vu rendra au tour suivant ; nulle sans lui (biomes, vague
  /// 6, W21).
  final NotedHand? notedHand;

  CombatState({
    List<EnemyInstance> enemies = const [],
    List<EnemyInstance> pendingEnemies = const [],
    List<EnemyInstance> defeatedEnemies = const [],
    List<DividedEnemy> divided = const [],
    this.turnPhase = TurnPhase.player,
    this.turnCount = 1,
    this.selectedEnemyId,
    this.isCombatEnded = false,
    this.isVictory = false,
    Map<String, int> signaturesReadyOn = const {},
    this.lastPlayedTurn = 0,
    this.playedOnLastPlayedTurn = 0,
    this.cardsPlayed = 0,
    this.damageDealt = 0,
    this.biggestHit = 0,
    List<String> stealableIds = const [],
    this.seducedPlay,
    this.fireWaveReport,
    this.scale = const CombatScale(),
    List<String>? phaseActorIds,
    Set<String> phaseEntrantIds = const {},
    this.phaseClosing,
    GravePit? pit,
    Set<String> calledSpecies = const {},
    this.notedHand,
  })  : enemies = List.unmodifiable(enemies),
        pendingEnemies = List.unmodifiable(pendingEnemies),
        defeatedEnemies = List.unmodifiable(defeatedEnemies),
        divided = List.unmodifiable(divided),
        signaturesReadyOn = Map.unmodifiable(signaturesReadyOn),
        stealableIds = List.unmodifiable(stealableIds),
        phaseActorIds =
            phaseActorIds == null ? null : List.unmodifiable(phaseActorIds),
        phaseEntrantIds = Set.unmodifiable(phaseEntrantIds),
        calledSpecies = Set.unmodifiable(calledSpecies),
        pit = pit ?? GravePit();

  CombatState copyWith({
    List<EnemyInstance>? enemies,
    List<EnemyInstance>? pendingEnemies,
    List<EnemyInstance>? defeatedEnemies,
    List<DividedEnemy>? divided,
    TurnPhase? turnPhase,
    int? turnCount,
    String? selectedEnemyId,
    bool? isCombatEnded,
    bool? isVictory,
    Map<String, int>? signaturesReadyOn,
    int? lastPlayedTurn,
    int? playedOnLastPlayedTurn,
    int? cardsPlayed,
    int? damageDealt,
    int? biggestHit,
    List<String>? stealableIds,
    SeducedPlay? seducedPlay,
    FireWaveReport? fireWaveReport,
    CombatScale? scale,
    List<String>? phaseActorIds,
    Set<String>? phaseEntrantIds,
    PhaseClosing? phaseClosing,
    GravePit? pit,
    Set<String>? calledSpecies,
    NotedHand? notedHand,
    bool clearNotedHand = false,
    bool clearSelectedEnemy = false,
    bool clearSeducedPlay = false,
    bool clearFireWaveReport = false,
    bool clearPhaseActorIds = false,
    bool clearPhaseClosing = false,
  }) {
    return CombatState(
      enemies: enemies ?? this.enemies,
      pendingEnemies: pendingEnemies ?? this.pendingEnemies,
      defeatedEnemies: defeatedEnemies ?? this.defeatedEnemies,
      divided: divided ?? this.divided,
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
      cardsPlayed: cardsPlayed ?? this.cardsPlayed,
      damageDealt: damageDealt ?? this.damageDealt,
      biggestHit: biggestHit ?? this.biggestHit,
      stealableIds: stealableIds ?? this.stealableIds,
      seducedPlay:
          clearSeducedPlay ? null : (seducedPlay ?? this.seducedPlay),
      fireWaveReport: clearFireWaveReport
          ? null
          : (fireWaveReport ?? this.fireWaveReport),
      scale: scale ?? this.scale,
      phaseActorIds: clearPhaseActorIds
          ? null
          : (phaseActorIds ?? this.phaseActorIds),
      phaseEntrantIds: phaseEntrantIds ?? this.phaseEntrantIds,
      phaseClosing:
          clearPhaseClosing ? null : (phaseClosing ?? this.phaseClosing),
      pit: pit ?? this.pit,
      calledSpecies: calledSpecies ?? this.calledSpecies,
      notedHand: clearNotedHand ? null : (notedHand ?? this.notedHand),
    );
  }

  /// Ceux de [divided] qui sont tombés en pièces : les seuls qui se relèvent, et
  /// dont les pièces n'agissent pas.
  Iterable<FallenEnemy> get fallen => divided.whereType<FallenEnemy>();

  /// L'ennemi de [divided] dont [enemyId] tient la place, pièce ou membre ; nul
  /// pour tout autre ennemi.
  DividedEnemy? dividedOf(String enemyId) =>
      divided.where((d) => d.holds(enemyId)).firstOrNull;

  /// L'ennemi tombé dont [enemyId] est une pièce ; nul pour tout autre ennemi,
  /// un membre de `parts` compris.
  FallenEnemy? fallenOf(String enemyId) =>
      fallen.where((f) => f.holds(enemyId)).firstOrNull;

  /// Vrai si la loi d'un ennemi interdit [type], celui d'une carte ou d'une
  /// signature (biomes, vague 4, F10) : la jouer compte une faute.
  bool forbids(CardType type) =>
      enemies.any((enemy) => enemy.forbiddenType == type);

  /// Ce que ses Contrats coûteront au héros à la fin de la phase ennemie, tous
  /// porteurs vivants réunis (biomes, vague 4, F21).
  int get owedDebt => enemies.fold(0, (sum, enemy) => sum + enemy.owedDebt);

  /// Les cartes et signatures jouées pendant le tour courant : 0 dès qu'un
  /// nouveau tour s'ouvre.
  int get cardsPlayedThisTurn =>
      lastPlayedTurn == turnCount ? playedOnLastPlayedTurn : 0;

  /// Cet état, un jeu de plus compté dans le tour courant.
  CombatState recordCardPlayed() => copyWith(
        lastPlayedTurn: turnCount,
        playedOnLastPlayedTurn: cardsPlayedThisTurn + 1,
        cardsPlayed: cardsPlayed + 1,
      );

  /// Cet état, les coups que ses ennemis ont pris depuis [before] comptés.
  CombatState countingHitsSince(CombatState before) {
    if (identical(enemies, before.enemies)) return this;
    final known = {for (final enemy in before.enemies) enemy.id: enemy.stats};
    var dealt = 0;
    var biggest = biggestHit;
    for (final EnemyInstance(:id, :stats) in enemies) {
      final lost = stats.hitLosses - (known[id]?.hitLosses ?? stats.hitLosses);
      if (lost <= 0) continue;
      dealt += lost;
      biggest = max(biggest, stats.biggestHit);
    }
    return dealt == 0
        ? this
        : copyWith(damageDealt: damageDealt + dealt, biggestHit: biggest);
  }

  /// Dans combien de tours joueur la signature [id] revient : 0 si elle est
  /// prête. Ne bouge pas pendant le tour ennemi.
  int signatureTurnsLeft(String id) {
    final readyOn = signaturesReadyOn[id];
    return readyOn == null ? 0 : max(0, readyOn - turnCount);
  }

  bool isSignatureReady(String id) => signatureTurnsLeft(id) == 0;
}
