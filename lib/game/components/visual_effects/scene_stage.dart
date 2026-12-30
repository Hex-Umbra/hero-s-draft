import 'dart:async';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/services.dart' show Uint8List;

import '../../../models/data/enemy_scenes.dart';
import '../../../models/flash_setting.dart';
import '../../game_constants.dart';
import '../../heros_draft_game.dart';
import '../../systems/scene_reel.dart';
import '../../systems/scene_rules.dart';
import '../entities/enemy_card.dart';
import 'scene_film.dart';
import 'scene_ink.dart';

/// Une image de scène à peindre, [rect] compté depuis les pieds de l'ennemi en
/// pixels d'art.
typedef ScenePicture = ({Image image, Rect rect, double opacity});

/// Les scènes en images d'un ennemi (biomes, vague 6, W31 à W33) : il en joue la
/// suite, en images et en repères — décor à l'encre, voile, secousse. La couche
/// de derrière prend la place de la créature et se peint avec elle, sous les
/// autres ennemis et le héros ([backdrop]) ; celle de devant se peint ici.
///
/// Une scène illisible se saute ; sans pose lisible, la créature garde son
/// sprite. Si le système réduit les animations, seule la première image de
/// chaque pose se montre.
class SceneStage extends Component with HasGameReference<HerosDraftGame> {
  SceneStage(this._scenes, {required this.owner})
      : super(priority: GameConstants.prioritySceneFront);

  final EnemyScenes _scenes;
  final EnemyCard owner;

  late final SceneReel _reel = SceneReel(readinessOf: _readinessOf);
  final Map<SceneRun, SceneFilms> _films = {};
  final Set<SceneMoment> _broken = {};
  SceneRun? _prepared;
  bool _hasShown = false;
  bool _isGone = false;

  /// Vrai une fois retirée du plateau : elle ne montre plus rien.
  bool get hasLeft => _hasLeft;
  bool _hasLeft = false;

  final SceneInkDecorator _decorInk = SceneInkDecorator();
  final List<PositionComponent> _inked = [];
  final _SceneDim _dim = _SceneDim();

  SceneLook? _look;

  /// Vrai si [moment] peut se montrer.
  bool has(SceneMoment moment) =>
      _scenes[moment] != null && !_broken.contains(moment);

  /// Vrai si la pose demandée est à l'écran, ou s'il n'y en a plus à montrer.
  bool get isSettled => !_reel.isActing && _reel.next == null;

  /// Vrai sur une pose, tenue ou bouclée : ses images ne montrent que l'ennemi,
  /// quand celles d'une scène qui se joue portent aussi ses éclats.
  bool get isPosing => _reel.current?.isRest ?? true;

  /// La pose que l'ennemi prend, tout de suite ou après les scènes en cours ;
  /// [isStill], tenue sur son premier instant. Nulle, la dernière image de la
  /// scène qui finit reste à l'écran.
  void rest(SceneMoment? moment, {bool isStill = false}) {
    final scene = moment == null ? null : _scenes[moment];
    _reel.rest =
        scene == null ? null : SceneRun(moment!, scene, isStill: isStill);
  }

  /// Coupe la scène en cours et joue [moments] l'un après l'autre ; le futur
  /// s'achève à la fin du dernier, ou quand une autre scène les coupe.
  /// [kneeling] : l'ennemi est déjà à genoux. [onHit] est le coup de la règle,
  /// dit une fois quoi qu'il arrive.
  Future<void> play(
    List<SceneMoment> moments, {
    bool kneeling = false,
    void Function()? onHit,
  }) {
    final done = Completer<void>();
    final runs = _runsOf(
      moments,
      kneeling: kneeling,
      onHit: onHit,
      onEnd: done.complete,
    );
    _reel.play(runs);
    if (runs.isEmpty) {
      onHit?.call();
      done.complete();
    }
    return done.future;
  }

  /// Joue [moments], puis ne montre plus rien de l'ennemi, sprite compris.
  Future<void> playOut(List<SceneMoment> moments) async {
    rest(null);
    await play(moments);
    _isGone = true;
  }

  /// Joue [moments] après la scène en cours : ce que l'état de l'ennemi vient de
  /// changer. Un coup sur son cocon ne s'ajoute qu'à sa pose, et se coupe.
  void react(List<SceneMoment> moments) {
    if (moments.isEmpty) return;
    final current = _reel.current;
    final overHit = current != null && SceneRules.isShieldHit(current.moment);
    if (overHit) {
      _reel.play(_runsOf(moments));
    } else if (!_reel.isActing || !moments.every(SceneRules.isShieldHit)) {
      _reel.queue(_runsOf(moments));
    }
  }

  /// Décode d'avance le début de [moment], que l'ennemi jouera sans doute
  /// bientôt.
  void prepare(SceneMoment moment) {
    final scene = _scenes[moment];
    if (_prepared?.moment == moment || scene == null || !has(moment)) return;
    _prepared = SceneRun(moment, scene);
  }

  List<SceneRun> _runsOf(
    List<SceneMoment> moments, {
    bool kneeling = false,
    void Function()? onHit,
    void Function()? onEnd,
  }) {
    if (_hasLeft || game.reducesAnimations) return const [];
    final shown = moments.where(has).toList();
    final striking = shown.indexWhere((m) => _scenes[m]!.hitMs != null);
    final hitAt = striking < 0 ? shown.length - 1 : striking;
    return [
      for (final (i, moment) in shown.indexed)
        SceneRun(
          moment,
          _scenes[moment]!,
          fromMs: kneeling ? _scenes[moment]!.kneelingMs : 0,
          onHit: i == hitAt ? onHit : null,
          onEnd: i == shown.length - 1 ? onEnd : null,
        ),
    ];
  }

  Future<Codec> _open(String path) async {
    final data = await game.images.bundle.load(path);
    return instantiateImageCodec(Uint8List.sublistView(data));
  }

  /// Les images de [run], celles que [prepare] a déjà ouvertes si c'est elle.
  SceneFilms _filmsOf(SceneRun run) {
    final known = _films[run];
    if (known != null) return known;
    final prepared = _prepared;
    if (prepared != null &&
        prepared.moment == run.moment &&
        prepared.fromMs == run.fromMs) {
      final films = _films.remove(prepared);
      _prepared = null;
      if (films != null) return _films[run] = films;
    }
    return _films[run] = SceneFilms(run.scene, _open);
  }

  SceneFilms _follow(SceneRun run) => _filmsOf(run)
    ..follow(
      run.ms,
      lap: run.lap,
      calm: game.flashSetting() != FlashSetting.normal,
    );

  SceneReadiness _readinessOf(SceneRun run) {
    final readiness = _follow(run).readinessAt(run.ms);
    if (readiness == SceneReadiness.broken) _broken.add(run.moment);
    return readiness;
  }

  @override
  void onMount() {
    super.onMount();
    game.decor?.decorator.addLast(_decorInk);
    game.add(_dim);
  }

  @override
  void update(double dt) {
    super.update(dt);
    final still =
        (_reel.current?.isRest ?? false) && game.reducesAnimations;
    _reel.advance(still ? 0 : dt * 1000);
    if (_reel.current case final run? when _follow(run).isBroken) {
      _broken.add(run.moment);
      _reel.dropCurrent();
    }
    for (final run in [?_reel.next, ?_prepared]) {
      _follow(run);
    }
    _films.removeWhere((run, films) {
      final isKept = identical(run, _reel.current) ||
          identical(run, _reel.next) ||
          identical(run, _prepared);
      if (!isKept) films.close();
      return !isKept;
    });
    _refreshLook();
  }

  /// Relit ce que montre l'instant, et en pose les repères.
  void _refreshLook() {
    final run = _reel.current;
    if (run != null) _hasShown = true;
    final look = _look = run == null
        ? null
        : SceneRules.lookAt(
            run.scene,
            run.ms,
            game.flashSetting(),
            before: run.moment == SceneMoment.divine
                ? _scenes[SceneMoment.transform]
                : null,
            after: run.moment == SceneMoment.transform
                ? _scenes[SceneMoment.divine]
                : null,
          );
    final ink = look?.ink;
    _decorInk.ink = ink?.ink;
    _inkEveryone(ink != null && ink.everyone ? ink.ink : null);
    _dim.opacity = look?.dim ?? 0;
    final shake = run?.scene.shakeAt(run.ms);
    game.shake.scripted = shake == null
        ? Offset.zero
        : Offset(shake.dx.toDouble(), shake.dy.toDouble()) * game.boardUnit.s;
  }

  /// Passe le héros et les autres ennemis dans le ton [ink], ou les en sort.
  void _inkEveryone(SceneInk? ink) {
    if (ink == null) {
      for (final figure in _inked) {
        figure.decorator.removeLast();
      }
      _inked.clear();
    } else if (_inked.isEmpty) {
      _inked.addAll([
        ?game.heroCard?.silhouette,
        for (final card in game.enemyCards)
          if (card != owner && card.isLoaded) card.silhouette,
      ]);
      for (final figure in _inked) {
        figure.decorator.addLast(SceneInkDecorator()..ink = ink);
      }
    }
  }

  /// Ce qui se peint à la place de la créature ; nul, elle garde son sprite.
  /// Vide avant la toute première image, que rien ne doit devancer.
  List<ScenePicture>? get backdrop {
    if (_isGone) return const [];
    if (_reel.current == null) {
      return _hasShown || _reel.next == null ? null : const [];
    }
    return _picturesOf((layers) => layers.back);
  }

  List<ScenePicture> _picturesOf(
    List<SceneClip> Function(SceneLayers layers) layer,
  ) {
    final run = _reel.current;
    final look = _look;
    if (run == null || look == null) return const [];
    final films = _filmsOf(run);
    ScenePicture? pictureOf(SceneClip clip, double opacity) {
      final image = films.imageOf(clip, run.ms);
      if (image == null) return null;
      return (
        image: image,
        rect: Rect.fromLTWH(
          clip.left.toDouble(),
          clip.top.toDouble(),
          clip.width.toDouble(),
          clip.height.toDouble(),
        ),
        opacity: opacity,
      );
    }

    return [
      for (final clip in layer(look.under)) ?pictureOf(clip, 1),
      if (look.over case final over?)
        for (final clip in layer(over)) ?pictureOf(clip, look.overOpacity),
    ];
  }

  @override
  void render(Canvas canvas) {
    // La fiche ouverte agrandit l'ennemi : ce qui passe devant le héros n'y a
    // plus sa place.
    if (!owner.isEnlarged) {
      final s = game.boardUnit.s;
      canvas
        ..save()
        ..translate(owner.restPosition.x, owner.restPosition.y)
        ..scale(s);
      for (final picture in _picturesOf((layers) => layers.front)) {
        paintScenePicture(
          canvas,
          picture,
          Paint()..filterQuality = owner.sprite.paint.filterQuality,
        );
      }
      canvas.restore();
    }
    if (_look?.veil case final veil? when veil > 0) {
      canvas.drawRect(
        game.size.toRect(),
        Paint()..color = Color.fromRGBO(255, 255, 255, veil),
      );
    }
  }

  @override
  void onRemove() {
    game.decor?.decorator.removeLast();
    _inkEveryone(null);
    _dim.removeFromParent();
    game.shake.scripted = Offset.zero;
    // Ce qui se jouait s'achève, coup et fin dits : personne n'attend une scène
    // que plus rien ne montrera.
    _hasLeft = true;
    _reel.play(const []);
    for (final films in _films.values) {
      films.close();
    }
    _films.clear();
    super.onRemove();
  }
}

/// Peint [picture] avec [paint], à l'opacité de l'image, l'origine de [canvas]
/// aux pieds de l'ennemi.
void paintScenePicture(Canvas canvas, ScenePicture picture, Paint paint) =>
    canvas.drawImageRect(
      picture.image,
      Rect.fromLTWH(
        0,
        0,
        picture.image.width.toDouble(),
        picture.image.height.toDouble(),
      ),
      picture.rect,
      paint
        ..color = paint.color.withValues(alpha: paint.color.a * picture.opacity),
    );

/// Le voile sombre d'une scène, sur le décor seul.
class _SceneDim extends Component with HasGameReference<HerosDraftGame> {
  _SceneDim() : super(priority: GameConstants.prioritySceneDim);

  static const Color _color = Color.fromARGB(255, 22, 24, 38);

  double opacity = 0;

  @override
  void render(Canvas canvas) {
    if (opacity <= 0) return;
    canvas.drawRect(
      game.size.toRect(),
      Paint()..color = _color.withValues(alpha: opacity),
    );
  }
}
