/// Les familles de lettres du livre des scores et des dialogues (biomes, vague
/// 6, M155), une par style des maquettes. Les fichiers de lettres ne sont pas
/// au dépôt : tous les styles prennent [_family], la police du jeu. Une famille
/// embarquée s'écrit ici, sur sa ligne.
abstract final class AppFonts {
  /// Nulle : la police du thème.
  static const String? _family = null;

  /// IM Fell English : le texte du livre et des dialogues.
  static const String? book = _family;

  /// IM Fell English SC : les titres du livre, en petites capitales.
  static const String? bookCaps = _family;

  /// Grenze Gotisch 800 : le titre de la couverture et le total du score.
  static const String? gothic = _family;

  /// Grenze 600 : les nombres du livre.
  static const String? figures = _family;

  /// Caveat 700 : ce qui est écrit à la main.
  static const String? hand = _family;
}
