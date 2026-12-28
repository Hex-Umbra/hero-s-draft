import 'decor_frame.dart';

/// Une image à poser sur le fond d'un décor : son chemin et son cadre.
typedef DecorPiece = ({String path, DecorFrame frame});

/// Les deux couches de pièces d'un décor, du fond vers l'avant, et la fin du
/// nom de leurs fichiers.
enum _Layer {
  shadow('ombre'),
  statue('statue');

  const _Layer(this.fileSuffix);

  final String fileSuffix;
}

/// Le décor par calques d'un lieu (biomes, vague 6, W6) : sur le fond,
/// `combat.png`, une statue et son ombre par biome de la boucle, à la place où
/// la run l'a visité. Dans le fichier du lieu, sous `layers` : à chaque biome,
/// la liste de ses places, dans l'ordre, chacune `{"shadow": {"at", "size"},
/// "statue": {"at", "size"}}`. Il y a autant de places que de biomes. L'image
/// d'une pièce est `pieces/<biome>_<place>_ombre.png` ou `_statue.png`, la place
/// comptée à partir de 1.
class DecorLayers {
  /// Par biome, puis par place : les cadres de ses couches.
  final Map<String, List<Map<_Layer, DecorFrame>>> _places;

  const DecorLayers._(this._places);

  /// Le sous-dossier du lieu où vivent les pièces.
  static const String folder = 'pieces';

  /// Refuse un bloc vide, un biome qui n'a pas une place par biome, une place
  /// sans son ombre ou sa statue, ou avec autre chose, et un cadre fautif.
  factory DecorLayers.fromJson(Object? json) {
    if (json is! Map<String, dynamic> || json.isEmpty) {
      throw FormatException('`layers` porte un biome au moins — reçu `$json`');
    }
    return DecorLayers._({
      for (final MapEntry(key: biome, value: places) in json.entries)
        biome: places is List && places.length == json.length
            ? [
                for (final (i, place) in places.indexed)
                  _place(place, '`layers.$biome`, place ${i + 1}'),
              ]
            : throw FormatException(
                '`layers.$biome` porte une place par biome, soit '
                '${json.length} — reçu `$places`',
              ),
    });
  }

  static Map<_Layer, DecorFrame> _place(Object? json, String where) {
    final names = {for (final layer in _Layer.values) layer.name};
    if (json is! Map<String, dynamic> ||
        json.length != names.length ||
        !json.keys.every(names.contains)) {
      throw FormatException(
        '$where : ${names.map((n) => '`$n`').join(' et ')}, rien d\'autre — '
        'reçu `$json`',
      );
    }
    return {
      for (final layer in _Layer.values)
        layer: _frame(json[layer.name], '$where, `${layer.name}`'),
    };
  }

  static DecorFrame _frame(Object? json, String where) {
    if (json is! Map<String, dynamic> ||
        !json.keys.every(DecorFrame.keys.contains)) {
      throw FormatException('$where : `at` et `size` seulement — reçu `$json`');
    }
    try {
      return DecorFrame.fromJson(json);
    } on FormatException catch (e) {
      throw FormatException('$where : ${e.message}');
    }
  }

  static String _fileOf(String biome, int place, _Layer layer) =>
      '$folder/${biome}_${place + 1}_${layer.fileSuffix}.png';

  /// Les biomes dont le lieu a la statue.
  Set<String> get biomes => _places.keys.toSet();

  /// Les fichiers de toutes les pièces, dans le dossier du lieu.
  Set<String> get files => {
        for (final MapEntry(key: biome, value: places) in _places.entries)
          for (var place = 0; place < places.length; place++)
            for (final layer in _Layer.values) _fileOf(biome, place, layer),
      };

  /// Les pièces à poser sur le fond pour une run qui a visité [order], du fond
  /// vers l'avant : toutes les ombres, de la première place à la dernière, puis
  /// toutes les statues. Les chemins partent de [root], le dossier du lieu. Une
  /// place sans biome connu reste vide.
  List<DecorPiece> piecesFor(List<String> order, {required String root}) => [
        for (final layer in _Layer.values)
          for (final (place, biome) in order.indexed)
            if (_places[biome]?.elementAtOrNull(place)?[layer]
                case final frame?)
              (path: '$root/${_fileOf(biome, place, layer)}', frame: frame),
      ];
}
