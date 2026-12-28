import 'decor_frame.dart';
import 'decor_layers.dart';
import 'portal_look.dart';

/// Les écrans qu'un décor de lieu peut habiller, et le fichier de chacun
/// (spec P-05, vague 2, §4.2). Le combat, l'élite et le boss partagent
/// l'écran de combat.
enum DecorScreen {
  combat('combat.png'),
  rest('rest.png'),
  shop('shop.png'),
  event('event.png'),
  relicExchange('relic_exchange.png'),
  forgeFusion('forge_fusion.png');

  const DecorScreen(this.fileName);

  final String fileName;

  /// La planche de poses qui anime ce décor : `combat_anim.png` pour
  /// `combat.png`.
  String get sheetFileName => fileName.replaceFirst('.png', '_anim.png');
}

/// Une pose de la boucle d'un décor, et le temps qu'elle tient.
typedef DecorPose = ({int pose, int ms});

/// L'animation d'un décor de lieu (biomes, vague 5, V21, M107) : un cadre du
/// décor, repeint par les poses d'une planche, en boucle. Dans le fichier du
/// lieu, sous `animations.<écran>` : `at`, le coin haut gauche du cadre, et
/// `size`, la taille d'une pose, en pixels de décor ; `loop`, des paires
/// `[pose, durée en ms]`. Une pose est son rang dans la planche, depuis 0, de
/// gauche à droite puis rangée après rangée. `closing`, facultatif et de même
/// forme, se joue une fois, le boss du lieu vaincu, et tient sa dernière pose
/// (vague 6, A17).
class DecorAnimation {
  final int left;
  final int top;
  final int poseWidth;
  final int poseHeight;
  final List<DecorPose> loop;

  /// Ce que joue le décor une fois son boss vaincu ; vide, il garde sa boucle.
  final List<DecorPose> closing;

  /// La durée de la boucle entière.
  final int durationMs;

  DecorAnimation._({
    required this.left,
    required this.top,
    required this.poseWidth,
    required this.poseHeight,
    required this.loop,
    required this.closing,
  }) : durationMs = loop.fold(0, (sum, step) => sum + step.ms);

  static const Set<String> _allowedKeys = {
    ...DecorFrame.keys,
    'loop',
    'closing',
  };

  /// Refuse toute autre clé, une clé absente, un cadre qui sort du décor, une
  /// boucle vide, une pose négative et une durée nulle.
  factory DecorAnimation.fromJson(Map<String, dynamic> json) {
    for (final key in json.keys) {
      if (!_allowedKeys.contains(key)) {
        throw FormatException(
          'clé `$key` refusée sur une animation de décor — admises : '
          '${_allowedKeys.map((k) => '`$k`').join(', ')}',
        );
      }
    }
    final frame = DecorFrame.fromJson(json);
    return DecorAnimation._(
      left: frame.left,
      top: frame.top,
      poseWidth: frame.width,
      poseHeight: frame.height,
      loop: _readPoses(json, 'loop'),
      closing:
          json.containsKey('closing') ? _readPoses(json, 'closing') : const [],
    );
  }

  static List<DecorPose> _readPoses(Map<String, dynamic> json, String key) {
    final steps = json[key];
    if (steps is! List || steps.isEmpty) {
      throw FormatException(
        '`$key` est une liste non vide de paires [pose, ms] — reçu `$steps`',
      );
    }
    return List.unmodifiable([
      for (final step in steps)
        switch (intPair(step, least: (0, 1))) {
          (final pose, final ms) => (pose: pose, ms: ms),
          null => throw FormatException(
              'un pas de `$key` est [pose, ms], une pose depuis 0 et une '
              'durée d\'au moins 1 — reçu `$step`',
            ),
        },
    ]);
  }

  /// La pose à montrer, [elapsedMs] après le début de la première boucle.
  int poseAt(double elapsedMs) {
    var left = elapsedMs % durationMs;
    for (final step in loop) {
      if (left < step.ms) return step.pose;
      left -= step.ms;
    }
    return loop.last.pose;
  }

  /// La pose à montrer, [elapsedMs] après la chute du boss : celles de
  /// [closing], dont la dernière tient ; sans elles, la boucle continue.
  int closedPoseAt(double elapsedMs) {
    if (closing.isEmpty) return poseAt(elapsedMs);
    var left = elapsedMs;
    for (final step in closing) {
      if (left < step.ms) return step.pose;
      left -= step.ms;
    }
    return closing.last.pose;
  }

  /// Le coin haut gauche de [pose] dans une planche large de [sheetWidth].
  (int, int) cornerOf(int pose, {required int sheetWidth}) {
    final perRow = sheetWidth ~/ poseWidth;
    return (pose % perRow * poseWidth, pose ~/ perRow * poseHeight);
  }

  /// Ce qui empêche une planche de [width] × [height] de jouer cette boucle ;
  /// nul si elle la joue.
  String? sheetFault(int width, int height) {
    if (width < poseWidth ||
        height < poseHeight ||
        width % poseWidth != 0 ||
        height % poseHeight != 0) {
      return 'la planche, $width × $height, ne se découpe pas en poses de '
          '$poseWidth × $poseHeight';
    }
    final count = (width ~/ poseWidth) * (height ~/ poseHeight);
    for (final step in [...loop, ...closing]) {
      if (step.pose >= count) {
        return 'l\'animation demande la pose ${step.pose}, la planche en a $count, '
            'comptées depuis 0';
      }
    }
    return null;
  }
}

/// Ce que dit le fichier d'un lieu, `assets/data/locations/<id>/location.json` :
/// son nom, dans les deux langues, les animations de ses décors, les calques de
/// celui du combat et l'aspect de l'ouverture qui y mène. Le dossier impose
/// l'`id`.
class LocationData {
  final String id;
  final String nameFr;
  final String nameEn;

  /// Les décors animés, par écran ; vide sans la clé `animations`.
  final Map<DecorScreen, DecorAnimation> animations;

  /// Les calques du décor de combat ; nul sans la clé `layers`.
  final DecorLayers? layers;

  /// L'aspect de l'ouverture qui mène ici, exigé de tout lieu.
  final PortalLook portal;

  const LocationData._({
    required this.id,
    required this.nameFr,
    required this.nameEn,
    required this.animations,
    required this.layers,
    required this.portal,
  });

  static const Set<String> _allowedKeys = {
    'id',
    'name_fr',
    'name_en',
    'animations',
    'layers',
    'portal',
  };

  static String _text(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String || value.isEmpty) {
      throw FormatException('"$key" est obligatoire (texte non vide)');
    }
    return value;
  }

  static Map<DecorScreen, DecorAnimation> _readAnimations(
    Map<String, dynamic> json,
  ) {
    if (!json.containsKey('animations')) return const {};
    final raw = json['animations'];
    if (raw is! Map<String, dynamic> || raw.isEmpty) {
      throw FormatException(
        '`animations` porte un écran au moins — reçu `$raw`',
      );
    }
    return {
      for (final MapEntry(:key, :value) in raw.entries)
        DecorScreen.values.asNameMap()[key] ??
            (throw FormatException(
              '`animations.$key` : écran inconnu — admis : '
              '${DecorScreen.values.map((s) => '`${s.name}`').join(', ')}',
            )): value is Map<String, dynamic>
            ? DecorAnimation.fromJson(value)
            : throw FormatException(
                '`animations.$key` est un objet — reçu `$value`',
              ),
    };
  }

  /// Refuse un nom absent ou vide, une animation ou des calques fautifs, une
  /// ouverture absente ou fautive, et toute clé inconnue.
  factory LocationData.fromJson(Map<String, dynamic> json) {
    for (final key in json.keys) {
      if (!_allowedKeys.contains(key)) {
        throw FormatException('"$key" n\'est pas une clé d\'un lieu');
      }
    }
    return LocationData._(
      id: _text(json, 'id'),
      nameFr: _text(json, 'name_fr'),
      nameEn: _text(json, 'name_en'),
      animations: _readAnimations(json),
      layers: json.containsKey('layers')
          ? DecorLayers.fromJson(json['layers'])
          : null,
      portal: PortalLook.fromJson(json['portal']),
    );
  }
}

/// L'animation d'un décor et le chemin de sa planche.
typedef AnimatedDecor = ({String sheetPath, DecorAnimation animation});

/// Un lieu : ses noms, ses images, ses décors par écran, ce qui les anime et ce
/// qui s'y pose, et l'ouverture qui y mène.
class LocationAssets {
  final String id;

  /// Le nom du lieu ; son [id] tant que son fichier n'est pas lu, ce que
  /// `loadGameDataRegistry` refuse : seul un catalogue fait à la main le montre.
  final String nameFr;
  final String nameEn;

  final Map<DecorScreen, String> _decors;

  final Map<DecorScreen, AnimatedDecor> _animations;

  final DecorLayers? _layers;

  /// L'aspect de l'ouverture qui mène ici ; nul tant que le fichier du lieu
  /// n'est pas lu, comme [nameFr].
  final PortalLook? portal;

  const LocationAssets._(
    this.id,
    this.nameFr,
    this.nameEn,
    this._decors,
    this._animations,
    this._layers,
    this.portal,
  );

  String getName(String locale) => locale == 'fr' ? nameFr : nameEn;

  /// Le chemin complet du décor de [screen], ou `null` quand le lieu n'en
  /// porte pas : le repli de B76.
  String? decorFor(DecorScreen screen) => _decors[screen];

  /// Ce qui anime le décor de [screen], ou `null` quand il est fixe.
  AnimatedDecor? animationFor(DecorScreen screen) => _animations[screen];

  /// Les biomes que figure le décor de combat par calques ; nul s'il est d'une
  /// seule image.
  Set<String>? get layeredBiomes => _layers?.biomes;

  /// Les pièces à poser sur le décor de combat, pour une run qui a visité les
  /// biomes [order] (`DecorLayers.piecesFor`) ; vide s'il est d'une seule image.
  List<DecorPiece> decorPiecesFor(List<String> order) =>
      _layers?.piecesFor(order, root: '${LocationCatalog._root}/$id') ??
      const [];

  /// Toutes les animations du lieu, dont le chargement vérifie la planche.
  Iterable<AnimatedDecor> get animations => _animations.values;
}

/// Les lieux du jeu, triés par id : les images du manifeste d'assets,
/// `assets/data/locations/<id>/<fichier>`, les pièces d'un décor par calques dans
/// leur sous-dossier, et les noms de leurs fichiers. Les
/// fautes du manifeste sont conservées dans [faults], que
/// `loadGameDataRegistry` remonte avec celles des entités ; un catalogue vide
/// (registre fait à la main) n'en a aucune.
class LocationCatalog {
  final List<LocationAssets> locations;
  final List<String> faults;

  const LocationCatalog.empty()
      : locations = const [],
        faults = const [];

  const LocationCatalog._(this.locations, this.faults);

  /// Le lieu [id] ; nul s'il n'existe pas.
  LocationAssets? byId(String? id) =>
      locations.where((location) => location.id == id).firstOrNull;

  static const String _root = 'assets/data/locations';
  static const String _dataFile = 'location.json';
  static final RegExp _idPattern = RegExp(r'^[a-z0-9_]+$');

  /// Réunit les fichiers de [keys], les clés du manifeste, et les noms de
  /// [data]. Un `location.json` présent dans [keys] mais absent de [data] a été
  /// refusé à sa lecture : sa faute est déjà levée, le catalogue la tait.
  factory LocationCatalog.fromAssetKeys(
    Iterable<String> keys, {
    List<LocationData> data = const [],
  }) {
    final dataById = {for (final entry in data) entry.id: entry};
    final filesByLocation = <String, List<String>>{};
    for (final key in keys) {
      final segments = key.split('/');
      if (segments.length < 5 || !key.startsWith('$_root/')) continue;
      filesByLocation
          .putIfAbsent(segments[3], () => [])
          .add(segments.skip(4).join('/'));
    }

    final faults = <String>[];
    final locations = <LocationAssets>[];
    final ids = filesByLocation.keys.toList()..sort();

    if (ids.isEmpty) {
      faults.add('$_root : aucun lieu, il en faut un dossier');
    }

    for (final id in ids) {
      final folder = '$_root/$id';
      if (!_idPattern.hasMatch(id)) {
        faults.add('$folder : l\'id d\'un lieu est en snake_case ASCII minuscule');
      }
      final decors = <DecorScreen, String>{};
      final sheets = <DecorScreen, String>{};
      final pieces = <String>{};
      for (final file in filesByLocation[id]!) {
        if (file == _dataFile) continue;
        final path = '$folder/$file';
        if (!file.endsWith('.png')) {
          faults.add(
            '$path : un fichier de lieu est $_dataFile ou un .png en minuscules',
          );
          continue;
        }
        final screen =
            DecorScreen.values.where((s) => s.fileName == file).firstOrNull;
        final animated = DecorScreen.values
            .where((s) => s.sheetFileName == file)
            .firstOrNull;
        if (file.startsWith('${DecorLayers.folder}/')) {
          pieces.add(file);
        } else if (screen != null) {
          decors[screen] = path;
        } else if (animated != null) {
          sheets[animated] = path;
        } else {
          faults.add('$path : nom de fichier inconnu');
        }
      }
      if (!decors.containsKey(DecorScreen.combat)) {
        faults.add('$folder : combat.png manquant');
      }
      if (!filesByLocation[id]!.contains(_dataFile)) {
        faults.add('$folder : $_dataFile manquant');
      }
      final entry = dataById[id];
      if (entry != null) {
        faults
          ..addAll(_animationFaults(folder, entry, decors, sheets))
          ..addAll(_pieceFaults(folder, entry, pieces));
      }
      locations.add(LocationAssets._(
        id,
        entry?.nameFr ?? id,
        entry?.nameEn ?? id,
        {for (final s in DecorScreen.values) if (decors[s] != null) s: decors[s]!},
        {
          for (final s in DecorScreen.values)
            if ((sheets[s], entry?.animations[s])
                case (final sheetPath?, final animation?))
              s: (sheetPath: sheetPath, animation: animation),
        },
        entry?.layers,
        entry?.portal,
      ));
    }

    return LocationCatalog._(List.unmodifiable(locations), List.unmodifiable(faults));
  }

  /// Le sous-dossier des pièces porte celles que `layers` nomme, toutes et elles
  /// seules.
  static List<String> _pieceFaults(
    String folder,
    LocationData entry,
    Set<String> pieces,
  ) {
    final named = entry.layers?.files ?? const {};
    return [
      for (final file in named.difference(pieces))
        '$folder/$file manquant, `layers` de $_dataFile le demande',
      for (final file in pieces.difference(named))
        '$folder/$file : une pièce que `layers` de $_dataFile ne nomme pas',
    ];
  }

  /// Une planche va avec sa boucle, et les deux avec leur décor ; celui du
  /// combat, exigé de tout lieu, a déjà sa faute.
  static List<String> _animationFaults(
    String folder,
    LocationData entry,
    Map<DecorScreen, String> decors,
    Map<DecorScreen, String> sheets,
  ) =>
      [
        for (final screen in DecorScreen.values)
          if (sheets[screen] case final sheet?
              when !entry.animations.containsKey(screen))
            '$sheet : sa boucle manque, `animations.${screen.name}` de $_dataFile'
          else if (entry.animations.containsKey(screen)) ...[
            if (!sheets.containsKey(screen))
              '$folder : ${screen.sheetFileName} manquant, '
                  '`animations.${screen.name}` de $_dataFile le demande',
            if (screen != DecorScreen.combat && !decors.containsKey(screen))
              '$folder : ${screen.fileName} manquant, '
                  '`animations.${screen.name}` de $_dataFile l\'anime',
          ],
      ];
}
