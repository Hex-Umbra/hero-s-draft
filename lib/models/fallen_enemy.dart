import 'dart:math' show min;

import 'package:meta/meta.dart';

import 'data/enemy_collapse.dart';
import 'enemy_instance.dart';

/// Un ennemi hors du plateau, dont d'autres ennemis tiennent la place : tombé
/// en pièces ([FallenEnemy]) ou fait de parties ([PartedEnemy]). Il n'est vaincu
/// que quand tous sont brisés, et le combat n'est pas gagné d'ici là. Jamais
/// sauvegardé : un combat ne l'est pas.
@immutable
sealed class DividedEnemy {
  /// Lui : c'est lui qui est vaincu, et qui rapporte.
  final EnemyInstance enemy;

  /// Les ids de ceux qui se sont brisés, dans l'ordre où ils l'ont fait.
  final List<String> brokenIds;

  DividedEnemy({required this.enemy, required List<String> brokenIds})
      : brokenIds = List.unmodifiable(brokenIds);

  /// Les ids des ennemis qui tiennent sa place, brisés compris, dans l'ordre du
  /// fichier.
  Iterable<String> get partIds;

  /// Vrai si l'ennemi [enemyId] tient, ou a tenu, sa place.
  bool holds(String enemyId) => partIds.contains(enemyId);

  /// Lui, [partId] brisé de plus.
  DividedEnemy withBroken(String partId);

  /// Vrai quand plus aucun ne tient : il est vaincu.
  bool get isDefeated => brokenIds.length == partIds.length;
}

/// Un ennemi tombé en pièces (biomes, vague 2, C18 à C23) : il attend de se
/// relever, ou que ses pièces, qui n'agissent pas, soient toutes brisées. Il est
/// à 0 PV, sans intention, statut, charge ni Armure.
class FallenEnemy extends DividedEnemy {
  /// Le tour du combat où il est tombé.
  final int fellOnTurn;

  /// Ses pièces, brisées comprises, par id de l'ennemi qui la joue sur le
  /// plateau, dans l'ordre de son `collapse`.
  final Map<String, CollapsePiece> pieces;

  FallenEnemy({
    required super.enemy,
    required this.fellOnTurn,
    required Map<String, CollapsePiece> pieces,
    super.brokenIds = const [],
  }) : pieces = Map.unmodifiable(pieces);

  @override
  Iterable<String> get partIds => pieces.keys;

  @override
  FallenEnemy withBroken(String partId) => FallenEnemy(
        enemy: enemy,
        fellOnTurn: fellOnTurn,
        pieces: pieces,
        brokenIds: [...brokenIds, partId],
      );

  /// Les pièces brisées, dans l'ordre où elles se sont brisées.
  List<CollapsePiece> get brokenPieces =>
      [for (final id in brokenIds) pieces[id]!];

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

/// Un ennemi fait de parties (biomes, vague 4, F4), le bloc `parts` de son
/// fichier : ses membres, des ennemis à part entière, se battent à sa place dès
/// l'ouverture. Il ne revient jamais sur le plateau.
class PartedEnemy extends DividedEnemy {
  /// Les ids de ses membres sur le plateau, brisés compris, dans l'ordre de son
  /// fichier.
  final List<String> memberIds;

  PartedEnemy({
    required super.enemy,
    required List<String> memberIds,
    super.brokenIds = const [],
  }) : memberIds = List.unmodifiable(memberIds);

  @override
  Iterable<String> get partIds => memberIds;

  @override
  PartedEnemy withBroken(String partId) => PartedEnemy(
        enemy: enemy,
        memberIds: memberIds,
        brokenIds: [...brokenIds, partId],
      );
}
