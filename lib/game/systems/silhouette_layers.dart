// L'ordre des couches d'une silhouette et le rayon de ses filtres, en règles
// pures (spec P-05 vague 3 bis, A24, A26, B127).

/// Une couche que dessine le peintre de silhouette.
enum SilhouetteLayer { chargeHalo, amberHalo, outline, flash, shadow, creature, frost }

/// Les couches à dessiner, du dessous au dessus (B127) : le halo jaune de la
/// Foudre, le halo ambre, le contour, l'éclat d'un coup sur l'armure, l'ombre,
/// la créature, le voile de gel. L'ombre et la créature sont toujours là.
List<SilhouetteLayer> silhouetteLayers({
  required bool chargeHalo,
  required bool amberHalo,
  required bool outline,
  required bool flash,
  required bool frost,
}) =>
    [
      if (chargeHalo) SilhouetteLayer.chargeHalo,
      if (amberHalo) SilhouetteLayer.amberHalo,
      if (outline) SilhouetteLayer.outline,
      if (flash) SilhouetteLayer.flash,
      SilhouetteLayer.shadow,
      SilhouetteLayer.creature,
      if (frost) SilhouetteLayer.frost,
    ];

/// Le rayon d'un filtre dans le repère de l'entité, pour qu'il vaille
/// [refPixels] px réf à l'écran : [boardUnit] est `s`, [entityScale] l'échelle
/// absolue de l'entité (A24). Nul pour une entité d'échelle nulle.
double silhouetteRadius({
  required double refPixels,
  required double boardUnit,
  required double entityScale,
}) =>
    entityScale <= 0 ? 0 : refPixels * boardUnit / entityScale;
