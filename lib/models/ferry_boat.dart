import 'package:meta/meta.dart';

/// La barque d'un porteur de `crossing` (biomes, vague 5, V18, V19) : les crans
/// qu'elle a faits, et la longueur de la traversée en cours. Jamais
/// sauvegardée : un combat ne l'est pas.
@immutable
class FerryBoat {
  /// Les crans faits depuis le départ.
  final int covered;

  /// Les tours que dure la traversée en cours, lus à l'arrivée de celle d'avant ;
  /// nuls pour la première, qui dure ce qu'écrit la première phase.
  final int? length;

  /// Vrai si le héros vient de payer l'obole : la barque n'avance pas ce tour, et
  /// rien ne se paie deux fois. Faux dès l'annonce suivante.
  final bool isHeld;

  const FerryBoat({this.covered = 0, this.length, this.isHeld = false});

  /// Elle, un cran plus loin.
  FerryBoat advanced() => FerryBoat(covered: covered + 1, length: length);

  /// Elle, retenue ce tour, puis libre au suivant.
  FerryBoat held() =>
      FerryBoat(covered: covered, length: length, isHeld: true);
  FerryBoat released() => FerryBoat(covered: covered, length: length);

  /// Elle, repartie pour une traversée de [turns] tours, la rive ayant frappé.
  FerryBoat landed(int turns) => FerryBoat(length: turns);
}
