import 'package:flutter/widgets.dart' show BuildContext, MediaQuery;

/// Vrai si le joueur a demandé à son système de réduire les animations : la
/// seule lecture du réglage, en combat comme sur les écrans. iOS a le sien, que
/// Flutter dit à part.
bool reducesAnimationsIn(BuildContext context) =>
    (MediaQuery.maybeDisableAnimationsOf(context) ?? false) ||
    (MediaQuery.maybeReduceMotionOf(context) ?? false);
