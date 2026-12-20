import 'package:meta/meta.dart';

/// La cloche d'un porteur de glas (biomes, vague 2, C12 à C16) : les cartes
/// qu'elle a comptées, son silence, et le dernier glas qu'elle a sonné, que le
/// rendu lit. Jamais sauvegardée : un combat ne l'est pas.
@immutable
class TollBell {
  /// Les cartes et signatures jouées depuis le dernier glas, gardées d'un tour à
  /// l'autre ; 0 pendant le silence.
  final int count;

  /// Vrai du glas jusqu'au tour du joueur suivant : rien ne compte (C16).
  final bool isSilent;

  /// Les glas sonnés depuis le début du combat. Un de plus que ce que l'écran
  /// montrait : un glas vient de tomber.
  final int tolls;

  /// Les PV que le dernier glas a fait perdre au héros, 0 si l'Armure a tout
  /// pris ; ne se lit que si [tolls] n'est pas nul.
  final int lastHpLost;

  const TollBell({
    this.count = 0,
    this.isSilent = false,
    this.tolls = 0,
    this.lastHpLost = 0,
  });

  /// Elle, une carte de plus au compte.
  TollBell counted() =>
      TollBell(count: count + 1, tolls: tolls, lastHpLost: lastHpLost);

  /// Elle, le glas tombé, qui a coûté [hpLost] PV au héros : le compte repart de
  /// zéro, et elle se tait.
  TollBell tolled(int hpLost) =>
      TollBell(isSilent: true, tolls: tolls + 1, lastHpLost: hpLost);

  /// Elle, le silence fini : un tour du joueur s'ouvre.
  TollBell resumed() =>
      TollBell(count: count, tolls: tolls, lastHpLost: lastHpLost);
}
