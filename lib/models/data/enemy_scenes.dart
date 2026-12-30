/// Les moments qu'un ennemi peut jouer en images (biomes, vague 6, W33), et la
/// clé de chacun dans son `scenes.json`.
enum SceneMoment {
  idle('idle'),
  attack('attack'),
  spell('spell'),
  stunFall('stun_fall'),
  stunLoop('stun_loop'),
  shieldKneelingClose('shield_kneeling_close'),
  shieldKneelingLoop('shield_kneeling_loop'),
  shieldKneelingHit('shield_kneeling_hit'),
  shieldKneelingOpen('shield_kneeling_open'),
  shieldStandingClose('shield_standing_close'),
  shieldStandingLoop('shield_standing_loop'),
  shieldStandingHit('shield_standing_hit'),
  shieldStandingOpen('shield_standing_open'),
  shieldBeforeAttack('shield_before_attack'),
  shieldAfterAttack('shield_after_attack'),
  wake('wake'),
  shieldWake('shield_wake'),
  seize('seize'),
  transform('transform'),

  /// La suite de [transform], dont elle reçoit les voiles en cours (vague 7, H4).
  divine('divine'),
  endFall('end_fall'),
  endLoop('end_loop'),
  endDust('end_dust');

  const SceneMoment(this.key);

  final String key;

  static SceneMoment? ofKey(Object? key) =>
      values.where((moment) => moment.key == key).firstOrNull;
}

/// Un passage en deux tons, et lequel.
enum SceneInk { impact, eye, flash }

/// Un morceau d'une couche : une image animée, posée depuis les pieds de
/// l'ennemi en pixels de l'arène de 1920 × 1080, de [startMs] à [endMs].
class SceneClip {
  final String path;
  final int left;
  final int top;
  final int width;
  final int height;

  /// L'instant où commence chaque image, puis celui où finit la dernière.
  final List<int> _bounds;

  SceneClip._({
    required this.path,
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    required int start,
    required List<int> durations,
  }) : _bounds = _boundsOf(start, durations);

  static List<int> _boundsOf(int start, List<int> durations) {
    final bounds = [start];
    for (final duration in durations) {
      bounds.add(bounds.last + duration);
    }
    return List.unmodifiable(bounds);
  }

  int get startMs => _bounds.first;
  int get endMs => _bounds.last;
  int get frameCount => _bounds.length - 1;

  /// L'instant où commence l'image [frame].
  int startOf(int frame) => _bounds[frame];

  /// L'image à montrer à l'instant [ms] ; nulle hors du morceau.
  int? frameAt(int ms) {
    if (ms < startMs || ms >= endMs) return null;
    var frame = 0;
    while (_bounds[frame + 1] <= ms) {
      frame++;
    }
    return frame;
  }

  static SceneClip _read(Object? raw, {required String folder}) {
    final json = _object(raw, 'un morceau');
    _checkKeys(json, const {'image', 'start', 'at', 'size', 'durations'});
    final image = json['image'];
    if (image is! String || !_imageName.hasMatch(image)) {
      throw FormatException(
        '`image` nomme un .webp du dossier des scènes, en minuscules — reçu '
        '`$image`',
      );
    }
    final at = _ints(json, 'at', count: 2);
    final size = _ints(json, 'size', count: 2, least: 1);
    return SceneClip._(
      path: '$folder/$image',
      left: at[0],
      top: at[1],
      width: size[0],
      height: size[1],
      start: _int(json, 'start', least: 0),
      durations: _ints(json, 'durations', least: 1),
    );
  }

  static final RegExp _imageName = RegExp(r'^[a-z0-9_]+\.webp$');
}

/// Les deux couches d'une scène : derrière les invoqués et le héros, devant eux.
class SceneLayers {
  final List<SceneClip> back;
  final List<SceneClip> front;

  const SceneLayers._(this.back, this.front);

  Iterable<SceneClip> get clips => [...back, ...front];

  static SceneLayers _read(
    Map<String, dynamic> json, {
    required String folder,
  }) {
    List<SceneClip> layer(String key) => List.unmodifiable([
          for (final clip in _list(json, key))
            SceneClip._read(clip, folder: folder),
        ]);
    return SceneLayers._(layer('back'), layer('front'));
  }
}

/// Une plage où une version sans éclat remplace les deux couches (M160).
typedef SceneCalm = ({int startMs, int endMs, SceneLayers layers});

/// Un décalage de tout l'écran, en pixels de l'arène.
typedef SceneShake = ({int startMs, int endMs, int dx, int dy});

/// Le voile sombre du décor, sur 255, tenu jusqu'au repère suivant.
typedef SceneDim = ({int startMs, int alpha});

extension SceneDims on List<SceneDim> {
  /// L'opacité du voile à l'instant [ms], sur 255.
  int alphaAt(int ms) =>
      where((dim) => dim.startMs <= ms).lastOrNull?.alpha ?? 0;
}

/// Le décor en deux tons ; [everyone], le héros et les invoqués aussi ;
/// [again], un ton que la scène a déjà pris.
typedef SceneInkCue = ({
  int startMs,
  int endMs,
  SceneInk ink,
  bool everyone,
  bool again,
});

/// Une scène : ses couches, le coup de la règle et ses repères datés, tout en
/// millisecondes depuis son début.
class SceneData {
  final int durationMs;
  final bool loops;

  /// L'instant où tombe le coup de la règle ; nul sans coup.
  final int? hitMs;

  /// Où y entre un ennemi déjà à genoux ; à son début sans la clé.
  final int kneelingMs;

  final SceneLayers layers;
  final List<SceneCalm> calms;
  final List<SceneShake> shakes;
  final List<SceneDim> dims;
  final List<SceneInkCue> inks;

  const SceneData._({
    required this.durationMs,
    required this.loops,
    required this.hitMs,
    required this.kneelingMs,
    required this.layers,
    required this.calms,
    required this.shakes,
    required this.dims,
    required this.inks,
  });

  /// Toutes ses images, celles des plages sans éclat comprises.
  Iterable<SceneClip> get clips => [
        ...layers.clips,
        for (final calm in calms) ...calm.layers.clips,
      ];

  SceneCalm? calmAt(int ms) => calms
      .where((calm) => ms >= calm.startMs && ms < calm.endMs)
      .firstOrNull;

  SceneShake? shakeAt(int ms) => shakes
      .where((shake) => ms >= shake.startMs && ms < shake.endMs)
      .firstOrNull;

  SceneInkCue? inkAt(int ms) =>
      inks.where((cue) => ms >= cue.startMs && ms < cue.endMs).firstOrNull;

  static const Set<String> _allowedKeys = {
    'duration',
    'loop',
    'hit',
    'kneeling',
    'back',
    'front',
    'shake',
    'dim',
    'ink',
    'calm',
  };

  static SceneData _read(Object? raw, {required String folder}) {
    final json = _object(raw, 'une scène');
    _checkKeys(json, _allowedKeys);
    final duration = _int(json, 'duration', least: 1);
    final loop = json['loop'] ?? false;
    if (loop is! bool) throw const FormatException('`loop` est un booléen');
    int? instant(String key) {
      if (!json.containsKey(key)) return null;
      final ms = _int(json, key, least: 0);
      if (loop || ms >= duration) {
        throw FormatException(
          '`$key` est un instant d\'une scène qui ne se répète pas, avant sa '
          'fin — reçu `$ms`',
        );
      }
      return ms;
    }

    final scene = SceneData._(
      durationMs: duration,
      loops: loop,
      hitMs: instant('hit'),
      kneelingMs: instant('kneeling') ?? 0,
      layers: SceneLayers._read(json, folder: folder),
      calms: List.unmodifiable([
        for (final raw in _list(json, 'calm')) _readCalm(raw, folder: folder),
      ]),
      shakes: List.unmodifiable([
        for (final cue in _list(json, 'shake'))
          switch (cue) {
            [final int at, final int dx, final int dy, final int ms] =>
              (startMs: at, endMs: at + ms, dx: dx, dy: dy),
            _ => throw FormatException(
                'un repère de `shake` est [instant, dx, dy, durée] — reçu '
                '`$cue`',
              ),
          },
      ]),
      dims: List.unmodifiable([
        for (final cue in _list(json, 'dim'))
          switch (cue) {
            [final int at, final int alpha] when alpha >= 0 && alpha <= 255 =>
              (startMs: at, alpha: alpha),
            _ => throw FormatException(
                'un repère de `dim` est [instant, opacité sur 255] — reçu '
                '`$cue`',
              ),
          },
      ]),
      inks: _readInks(json),
    );
    if (scene.layers.clips.isEmpty) {
      throw const FormatException('une scène porte un morceau au moins');
    }
    for (final clip in scene.clips) {
      if (clip.endMs > duration) {
        throw FormatException(
          '${clip.path} finit à ${clip.endMs} ms, la scène à $duration',
        );
      }
    }
    return scene;
  }

  static List<SceneInkCue> _readInks(Map<String, dynamic> json) {
    final names = SceneInk.values.asNameMap();
    final seen = <SceneInk>{};
    return List.unmodifiable([
      for (final cue in _list(json, 'ink'))
        switch (cue) {
          [final int at, final int ms, final String name, final bool everyone]
              when names.containsKey(name) =>
            (
              startMs: at,
              endMs: at + ms,
              ink: names[name]!,
              everyone: everyone,
              again: !seen.add(names[name]!),
            ),
          _ => throw FormatException(
              'un repère de `ink` est [instant, durée, nom, tous], le nom parmi '
              '${names.keys.map((name) => '`$name`').join(', ')} — reçu `$cue`',
            ),
        },
    ]);
  }

  static SceneCalm _readCalm(Object? raw, {required String folder}) {
    final json = _object(raw, 'une plage de `calm`');
    _checkKeys(json, const {'start', 'end', 'back', 'front'});
    final start = _int(json, 'start', least: 0);
    return (
      startMs: start,
      endMs: _int(json, 'end', least: start + 1),
      layers: SceneLayers._read(json, folder: folder),
    );
  }
}

/// Les scènes d'un ennemi (biomes, vague 6, W32) : le fichier
/// `assets/data/enemies/<id>/scenes/scenes.json`, une entrée par moment. Le
/// dossier impose l'[id].
class EnemyScenes {
  final String id;

  /// L'ennemi chez qui se prend tout moment absent (vague 7, H3), la clé `from` ;
  /// nul, il n'emprunte rien.
  final String? from;
  final Map<SceneMoment, SceneData> _byMoment;

  const EnemyScenes._(this.id, this.from, this._byMoment);

  /// Les mêmes, tout moment absent pris chez [lender].
  EnemyScenes borrowing(EnemyScenes lender) => EnemyScenes._(
        id,
        from,
        Map.unmodifiable({...lender._byMoment, ..._byMoment}),
      );

  SceneData? operator [](SceneMoment moment) => _byMoment[moment];

  static String folderOf(String id) => 'assets/data/enemies/$id/scenes';

  Set<String> get imagePaths => {
        for (final scene in _byMoment.values)
          for (final clip in scene.clips) clip.path,
      };

  /// Refuse un `from` qui n'est pas un id, un moment inconnu et une scène fautive, nommée par son moment.
  factory EnemyScenes.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String;
    final from = json['from'];
    if (json.containsKey('from') && (from is! String || from.isEmpty)) {
      throw FormatException(
        '`from` est l\'id d\'un ennemi, un texte non vide — reçu `$from`',
      );
    }
    final scenes = <SceneMoment, SceneData>{};
    for (final MapEntry(:key, :value) in json.entries) {
      if (key == 'id' || key == 'from') continue;
      final moment = SceneMoment.ofKey(key);
      if (moment == null) {
        throw FormatException(
          'scène `$key` inconnue — admises : '
          '${SceneMoment.values.map((m) => '`${m.key}`').join(', ')}',
        );
      }
      try {
        scenes[moment] = SceneData._read(value, folder: folderOf(id));
      } on FormatException catch (e) {
        throw FormatException('scène `$key` : ${e.message}');
      }
    }
    return EnemyScenes._(id, from as String?, Map.unmodifiable(scenes));
  }
}

Map<String, dynamic> _object(Object? raw, String what) =>
    raw is Map<String, dynamic>
        ? raw
        : throw FormatException('$what est un objet — reçu `$raw`');

void _checkKeys(Map<String, dynamic> json, Set<String> allowed) {
  for (final key in json.keys) {
    if (!allowed.contains(key)) {
      throw FormatException(
        'clé `$key` refusée — admises : '
        '${allowed.map((k) => '`$k`').join(', ')}',
      );
    }
  }
}

List<dynamic> _list(Map<String, dynamic> json, String key) {
  final raw = json[key] ?? const [];
  return raw is List
      ? raw
      : throw FormatException('`$key` est une liste — reçu `$raw`');
}

int _int(Map<String, dynamic> json, String key, {required int least}) {
  final raw = json[key];
  return raw is int && raw >= least
      ? raw
      : throw FormatException(
          '`$key` est un entier d\'au moins $least — reçu `$raw`',
        );
}

/// Les entiers de [key], une liste non vide : de [count] entiers s'il est dit,
/// d'au moins [least] chacun s'il l'est.
List<int> _ints(
  Map<String, dynamic> json,
  String key, {
  int? count,
  int? least,
}) {
  final raw = json[key];
  if (raw is! List ||
      raw.isEmpty ||
      (count != null && raw.length != count) ||
      raw.any((v) => v is! int || (least != null && v < least))) {
    throw FormatException(
      '`$key` est une liste ${count == null ? '' : 'de $count '}entiers'
      '${least == null ? '' : ' d\'au moins $least'} — reçu `$raw`',
    );
  }
  return raw.cast<int>();
}
