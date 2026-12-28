import 'package:meta/meta.dart';

/// Un acte situé dans la run (biomes, vague 6, W2) : sa boucle, sa place et son
/// niveau. Il se calcule une fois, de l'acte et du lieu, par
/// `BiomeRules.stageOf`, et se passe à tout ce qui les lit : l'acte seul ne les
/// dit pas, la finale ayant le numéro du premier acte de la boucle suivante.
@immutable
class ActStage {
  final int act;

  /// La boucle, comptée à partir de 1 ; celle que la run vient d'accomplir dans
  /// la finale.
  final int loop;

  /// La place dans la boucle, comptée à partir de 1 ; nulle dans la finale, qui
  /// n'en a pas.
  final int? place;

  /// Le niveau de difficulté (M10), qui n'est pas celui du héros.
  final int level;

  /// Le tier où s'arrête la hausse de promotion (M145) ; nul hors de la finale,
  /// où rien ne l'arrête.
  final int? promotionCap;

  const ActStage({
    required this.act,
    required this.loop,
    required int this.place,
    required this.level,
  }) : promotionCap = null;

  const ActStage.finale({
    required this.act,
    required this.loop,
    required this.level,
    required int this.promotionCap,
  }) : place = null;

  bool get isFinale => place == null;

  @override
  bool operator ==(Object other) =>
      other is ActStage &&
      other.act == act &&
      other.loop == loop &&
      other.place == place &&
      other.level == level &&
      other.promotionCap == promotionCap;

  @override
  int get hashCode => Object.hash(act, loop, place, level, promotionCap);
}
