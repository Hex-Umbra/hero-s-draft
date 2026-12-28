import '../../models/data/enemy_scenes.dart';
import '../../models/enemy_instance.dart';
import '../../models/flash_setting.dart';
import 'flash_rules.dart';

/// Ce qui se dessine d'une scène à un instant : [under], puis [over] à
/// l'opacité [overOpacity] ; le décor dans le ton de [ink] ; le voile sombre à
/// l'opacité [dim] ; un voile blanc de plein écran à l'opacité [veil].
typedef SceneLook = ({
  SceneLayers under,
  SceneLayers? over,
  double overOpacity,
  SceneInkCue? ink,
  double dim,
  double veil,
});

/// Ce qu'un ennemi à scènes joue de son état (biomes, vague 6, W33), en calculs
/// purs.
class SceneRules {
  SceneRules._();

  /// Ce que [scene] montre à l'instant [ms], ses éclats adoucis selon
  /// [flashes] (M152, M160). Hors d'une plage `calm`, elle se montre telle
  /// quelle.
  static SceneLook lookAt(SceneData scene, int ms, FlashSetting flashes) {
    final ink = scene.inkAt(ms);
    final calm = scene.calmAt(ms);
    final play =
        flashPlayOf(ink == null ? FlashCue.glow : _cueOf(ink), flashes);
    final strength = calm == null ? 1.0 : play.strength;
    return (
      under: strength == 1 ? scene.layers : calm!.layers,
      over: strength > 0 && strength < 1 ? scene.layers : null,
      overOpacity: strength,
      ink: ink != null && play.inked ? ink : null,
      dim: scene.dimAt(ms) / 255 * flashPlayOf(FlashCue.dim, flashes).strength,
      veil: _veilAt(scene, ms, flashes),
    );
  }

  static FlashCue _cueOf(SceneInkCue cue) =>
      FlashCue.ofInk(cue.ink.name, again: cue.again)!;

  /// Le voile blanc du dernier repère qui en porte un, qui s'éteint même après
  /// lui.
  static double _veilAt(SceneData scene, int ms, FlashSetting flashes) {
    var veil = 0.0;
    for (final cue in scene.inks) {
      final play = flashPlayOf(_cueOf(cue), flashes);
      final age = ms - cue.startMs;
      final fade = play.fade.inMilliseconds;
      if (play.veil > 0 && age >= 0 && age < fade) {
        veil = play.veil * (1 - age / fade);
      }
    }
    return veil;
  }

  /// La pose que tient [enemy].
  static SceneMoment restOf(EnemyInstance enemy) =>
      switch ((enemy.isGuarded, enemy.isStunned)) {
        (true, true) => SceneMoment.shieldKneelingLoop,
        (true, false) => SceneMoment.shieldStandingLoop,
        (false, true) => SceneMoment.stunLoop,
        (false, false) => SceneMoment.idle,
      };

  /// Les scènes qui mènent de l'état [before] à [after] : le cocon s'ouvre avant
  /// que la pose ne change dessous et se referme après, sauf au réveil, qui a sa
  /// scène sous le cocon ; un coup qu'il arrête, sans rien d'autre, a la sienne.
  static List<SceneMoment> between(EnemyInstance before, EnemyInstance after) {
    final guarded = before.isGuarded;
    final stunned = before.isStunned;
    final guards = after.isGuarded;
    final stuns = after.isStunned;
    if (guarded && guards && stunned && !stuns) {
      return const [SceneMoment.shieldWake];
    }
    if (guarded && guards && stunned == stuns) {
      return [
        if (after.stats.shelteredHits > before.stats.shelteredHits)
          stuns
              ? SceneMoment.shieldKneelingHit
              : SceneMoment.shieldStandingHit,
      ];
    }
    return [
      if (guarded)
        stunned
            ? SceneMoment.shieldKneelingOpen
            : SceneMoment.shieldStandingOpen,
      if (stunned && !stuns) SceneMoment.wake,
      if (!stunned && stuns) SceneMoment.stunFall,
      if (guards)
        stuns
            ? SceneMoment.shieldKneelingClose
            : SceneMoment.shieldStandingClose,
    ];
  }

  /// Vrai pour un coup que le cocon arrête : il n'attend rien et ne fait rien
  /// attendre.
  static bool isShieldHit(SceneMoment moment) =>
      moment == SceneMoment.shieldKneelingHit ||
      moment == SceneMoment.shieldStandingHit;

  /// Les scènes du coup [strike] de [enemy], qui sort de son cocon pour le
  /// porter.
  static List<SceneMoment> strikeOf(EnemyInstance enemy, SceneMoment strike) =>
      enemy.isGuarded
          ? [
              SceneMoment.shieldBeforeAttack,
              strike,
              SceneMoment.shieldAfterAttack,
            ]
          : [strike];
}
