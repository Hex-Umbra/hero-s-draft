import 'package:meta/meta.dart';

import 'card_instance.dart';

/// La fosse d'un combat (biomes, vague 2, C4 à C11) : les cartes enterrées, et
/// ce que le tour du joueur en sait. Une seule par combat, celle du premier
/// porteur du plateau (C6) ; jamais sauvegardée, neuve à chaque combat (C7).
@immutable
class GravePit {
  /// Les cartes enterrées, de la première à la dernière : c'est la dernière
  /// qu'un déterrement rend.
  final List<CardInstance> buried;

  /// Le `uniqueId` de la carte marquée, celle que la Pelletée annoncée
  /// enterrera ; nul si rien ne partira : aucune marque ce tour, ou la carte
  /// est sortie de la main (C5).
  final String? markedCardId;

  /// Les PV et l'Armure que le porteur a perdus dans le tour du joueur (C10).
  final int effort;

  /// Vrai si une carte a déjà été déterrée ce tour (C11).
  final bool hasUnearthed;

  GravePit({
    List<CardInstance> buried = const [],
    this.markedCardId,
    this.effort = 0,
    this.hasUnearthed = false,
  }) : buried = List.unmodifiable(buried);

  GravePit copyWith({
    List<CardInstance>? buried,
    String? markedCardId,
    int? effort,
    bool? hasUnearthed,
    bool clearMark = false,
  }) =>
      GravePit(
        buried: buried ?? this.buried,
        markedCardId: clearMark ? null : (markedCardId ?? this.markedCardId),
        effort: effort ?? this.effort,
        hasUnearthed: hasUnearthed ?? this.hasUnearthed,
      );
}
