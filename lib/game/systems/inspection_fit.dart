import 'dart:math';

// L'agrandissement d'une entité dont la fiche est ouverte, en règle pure (spec
// P-05 vague 3 bis, §5.10).

/// La marge, en px réf, entre la garde du haut et le haut de l'entité agrandie.
const double inspectionTopMargin = 8;

/// L'agrandissement d'une entité de [height] pixels d'art, aux pieds en
/// [feetY], rapporté au sprite ×1 : le double de la taille affichée (`2·k`),
/// ramené à la hauteur libre sous les icônes du haut, [guard] la garde du haut
/// du plateau.
double inspectionFactor({
  required double height,
  required double feetY,
  required double k,
  required double guard,
}) =>
    min(2 * k, (feetY - guard - inspectionTopMargin) / height);
