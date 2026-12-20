import 'dart:math' show min;

import 'package:meta/meta.dart';

import 'data/enemy_collapse.dart';
import 'enemy_instance.dart';

/// Un ennemi tombé en pièces (biomes, vague 2, C18 à C23) : hors du plateau
/// sans être vaincu, il attend de se relever ou que ses pièces soient toutes
/// brisées. Jamais sauvegardé : un combat ne l'est pas.
@immutable
class FallenEnemy {
  /// Lui, à 0 PV, sans intention, statut, charge ni Armure.
  final EnemyInstance enemy;

  /// Le tour du combat où il est tombé.
  final int fellOnTurn;

  /// Ses pièces, brisées comprises, par id de l'ennemi qui la joue sur le
  /// plateau, dans l'ordre de son `collapse`.
  final Map<String, CollapsePiece> pieces;

  /// Les ids des pièces brisées, dans l'ordre où elles se sont brisées.
  final List<String> brokenIds;

  FallenEnemy({
    required this.enemy,
    required this.fellOnTurn,
    required Map<String, CollapsePiece> pieces,
    List<String> brokenIds = const [],
  })  : pieces = Map.unmodifiable(pieces),
        brokenIds = List.unmodifiable(brokenIds);

  /// Lui, la pièce [pieceId] brisée de plus.
  FallenEnemy withBroken(String pieceId) => FallenEnemy(
        enemy: enemy,
        fellOnTurn: fellOnTurn,
        pieces: pieces,
        brokenIds: [...brokenIds, pieceId],
      );

  /// Les pièces brisées, dans l'ordre où elles se sont brisées.
  List<CollapsePiece> get brokenPieces =>
      [for (final id in brokenIds) pieces[id]!];

  /// Vrai quand plus une pièce ne tient : il est vaincu (C23).
  bool get isDefeated => brokenIds.length == pieces.length;

  int get _afterTurns => enemy.data.collapse!.afterTurns;

  /// Le tour dont la phase ennemie, en finissant, le relève : le reste de celui
  /// de la chute n'est pas compté (C21, M46).
  int get risesOnTurn => fellOnTurn + _afterTurns;

  /// Les tours qui lui restent au tour [turnCount] du combat, celui en cours
  /// compris : `afterTurns` pendant tout le tour de la chute et le suivant,
  /// puis un de moins par tour, 1 au dernier (M46).
  int turnsLeftOn(int turnCount) =>
      min(_afterTurns, risesOnTurn - turnCount + 1);
}
