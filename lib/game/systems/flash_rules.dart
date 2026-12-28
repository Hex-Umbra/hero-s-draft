import '../../models/flash_setting.dart';

/// Un moment de lumière, d'une scène ou du portail, que le réglage des flashs
/// peut adoucir (biomes, vague 6, M152).
enum FlashCue {
  /// Une plage d'éclats dessinés, hors de tout repère d'encre.
  glow,

  /// Le décor à l'encre, au choc.
  impact,

  /// Le flash blanc.
  flash,

  /// L'œil du sort, puis son second battement.
  eye,
  eyeAgain,

  /// Le voile sombre posé sur le décor.
  dim,

  /// La fente blanche et l'éclatement d'où naît une ouverture de fin de boucle.
  portal;

  /// Le moment que nomme un repère d'encre d'une scène, [again] s'il a déjà
  /// sonné dans la même lecture ; nul pour un nom inconnu.
  static FlashCue? ofInk(String name, {required bool again}) => switch (name) {
        'impact' => impact,
        'flash' => flash,
        'eye' => again ? eyeAgain : eye,
        _ => null,
      };
}

/// Ce qui se joue d'un [FlashCue].
///
/// [strength], de 0 à 1, est la part de lumière gardée : pour une scène,
/// l'opacité de sa version à éclats posée sur sa version sans éclat, à 1 seule
/// en jeu, à 0 absente ; pour [FlashCue.dim], ce qui multiplie l'opacité du
/// voile ; pour [FlashCue.portal], la part de blanc, à 0 la couleur du lieu.
///
/// [inked] : le décor passe à l'encre ou au blanc. [veil], au-dessus de 0, est
/// l'opacité d'un voile blanc de plein écran qui s'éteint en [fade]. Pour
/// [FlashCue.portal], un [fade] non nul remplace la naissance de l'ouverture :
/// elle apparaît en fondu, de cette durée.
typedef FlashPlay = ({double strength, bool inked, double veil, Duration fade});

/// La seule traduction d'un moment et d'un réglage en ce qui se joue (W36,
/// M152, M160) : scènes et portail passent par elle.
FlashPlay flashPlayOf(FlashCue cue, FlashSetting setting) =>
    switch ((cue, setting)) {
      (FlashCue.glow || FlashCue.dim || FlashCue.portal, FlashSetting.normal) =>
        _play(1),
      (_, FlashSetting.normal) => _play(1, inked: true),
      (FlashCue.dim, _) => _play(0.5),
      (FlashCue.portal, FlashSetting.off) =>
        _play(0, fade: const Duration(milliseconds: 400)),
      (FlashCue.glow || FlashCue.eye, FlashSetting.reduced) => _play(0.3),
      (FlashCue.flash, FlashSetting.reduced) =>
        _play(0, veil: 0.3, fade: const Duration(milliseconds: 200)),
      _ => _play(0),
    };

FlashPlay _play(
  double strength, {
  bool inked = false,
  double veil = 0,
  Duration fade = Duration.zero,
}) =>
    (strength: strength, inked: inked, veil: veil, fade: fade);
