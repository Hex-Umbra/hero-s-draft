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
}

/// Ce que dit le fichier d'un lieu, `assets/data/locations/<id>/location.json` :
/// son nom, dans les deux langues. Le dossier impose l'`id`.
class LocationData {
  final String id;
  final String nameFr;
  final String nameEn;

  const LocationData._({
    required this.id,
    required this.nameFr,
    required this.nameEn,
  });

  static const Set<String> _allowedKeys = {'id', 'name_fr', 'name_en'};

  static String _text(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String || value.isEmpty) {
      throw FormatException('"$key" est obligatoire (texte non vide)');
    }
    return value;
  }

  /// Refuse un nom absent ou vide et toute clé inconnue.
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
    );
  }
}

/// Un lieu : ses noms, et ses images, ses décors par écran.
class LocationAssets {
  final String id;

  /// Le nom du lieu ; son [id] tant que son fichier n'est pas lu, ce que
  /// `loadGameDataRegistry` refuse : seul un catalogue fait à la main le montre.
  final String nameFr;
  final String nameEn;

  final Map<DecorScreen, String> _decors;

  const LocationAssets._(this.id, this.nameFr, this.nameEn, this._decors);

  /// Le chemin complet du décor de [screen], ou `null` quand le lieu n'en
  /// porte pas : le repli de B76.
  String? decorFor(DecorScreen screen) => _decors[screen];

  /// Tous les chemins d'images du lieu : ses décors.
  Iterable<String> get images => _decors.values;
}

/// Les lieux du jeu, triés par id : les images du manifeste d'assets,
/// `assets/data/locations/<id>/<fichier>`, et les noms de leurs fichiers. Les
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

  static const String _root = 'assets/data/locations';
  static const String _dataFile = 'location.json';
  static final RegExp _idPattern = RegExp(r'^[a-z0-9_]+$');

  /// Le lieu courant : le premier, ou `null` pour un catalogue sans lieu.
  LocationAssets? get current => locations.firstOrNull;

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
      if (segments.length != 5 || !key.startsWith('$_root/')) continue;
      filesByLocation.putIfAbsent(segments[3], () => []).add(segments[4]);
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
        if (screen != null) {
          decors[screen] = path;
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
      locations.add(LocationAssets._(
        id,
        dataById[id]?.nameFr ?? id,
        dataById[id]?.nameEn ?? id,
        {for (final s in DecorScreen.values) if (decors[s] != null) s: decors[s]!},
      ));
    }

    return LocationCatalog._(List.unmodifiable(locations), List.unmodifiable(faults));
  }
}
