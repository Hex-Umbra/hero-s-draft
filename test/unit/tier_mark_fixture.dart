import 'dart:ui';

import 'package:roguelike_card_game/models/data/tier_mark_data.dart';

/// Les tailles des cinq marques de tier, en pixels de cadre (spec P-05,
/// mise en scène, §4.2), telles que `assets/data/tier_marks/` les livre.
const Map<int, (int, int)> testTierMarkSizes = {
  1: (12, 12),
  2: (28, 12),
  3: (32, 16),
  4: (38, 17),
  5: (44, 18),
};

/// Le catalogue des cinq marques livrées, lu depuis leurs clés de manifeste.
TierMarkCatalog testTierMarks() => TierMarkCatalog.fromAssetKeys([
      for (final tier in testTierMarkSizes.keys)
        'assets/data/tier_marks/tier_$tier.png',
    ]);

/// La taille de la marque du [tier], en pixels de cadre.
Size testMarkPixels(int tier) {
  final (width, height) = testTierMarkSizes[tier]!;
  return Size(width.toDouble(), height.toDouble());
}

/// Le chemin de la marque du [tier].
String testMarkPath(int tier) => 'assets/data/tier_marks/tier_$tier.png';
