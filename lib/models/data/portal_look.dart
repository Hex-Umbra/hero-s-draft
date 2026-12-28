/// Un éclat du décor cassé, qui flotte autour de l'ouverture : son angle autour
/// d'elle, en radians, sa distance au centre, 1 étant le bord, sa couleur
/// (`0xFFRRGGBB`), son côté en pixels de décor, sa phase, de 0 à 1, et l'ampleur
/// de son flottement, en pixels de décor.
typedef PortalShard = ({
  double angle,
  double distance,
  int color,
  int size,
  double phase,
  double sway,
});

/// L'aspect de l'ouverture qui mène à un lieu (biomes, vague 6, W12), en fin de
/// boucle. Dans le fichier du lieu, sous `portal` : `light`, la couleur du bord
/// et de la lumière au sol ; `shade`, celle de la tranche à l'ombre ; `edges`,
/// les cassures du bord gauche (`left`), du bord droit (`right`) et de la fente
/// d'où l'ouverture naît (`crack`), un écart de -0,5 à 0,5 tous les
/// [edgeStep] pixels depuis le haut du décor ; `shards`, les éclats, chacun
/// `[angle, distance, couleur, côté, phase, ampleur]`.
class PortalLook {
  final int light;
  final int shade;
  final List<double> leftEdge;
  final List<double> rightEdge;
  final List<double> crack;
  final List<PortalShard> shards;

  const PortalLook._({
    required this.light,
    required this.shade,
    required this.leftEdge,
    required this.rightEdge,
    required this.crack,
    required this.shards,
  });

  /// Les pixels de décor entre deux cassures d'un bord.
  static const int edgeStep = 11;

  /// Le nombre de cassures d'un bord : de quoi couvrir la hauteur d'une
  /// ouverture, que son ondulation déborde.
  static const int edgeCount = 20;

  static const Set<String> _keys = {'light', 'shade', 'edges', 'shards'};
  static const Set<String> _edgeKeys = {'left', 'right', 'crack'};
  static final RegExp _hex = RegExp(r'^#([0-9a-fA-F]{6})$');

  /// Refuse un bloc absent, une clé absente ou inconnue, une couleur qui n'est
  /// pas `#RRGGBB`, un bord qui n'a pas [edgeCount] écarts de -0,5 à 0,5, et un
  /// éclat mal formé.
  factory PortalLook.fromJson(Object? json) {
    final block = _object(json, _keys, 'portal');
    final edges = _object(block['edges'], _edgeKeys, 'portal.edges');
    final shards = block['shards'];
    if (shards is! List || shards.isEmpty) {
      throw FormatException(
        '`portal.shards` est une liste non vide — reçu `$shards`',
      );
    }
    return PortalLook._(
      light: _color(block['light'], 'portal.light'),
      shade: _color(block['shade'], 'portal.shade'),
      leftEdge: _edge(edges['left'], 'portal.edges.left'),
      rightEdge: _edge(edges['right'], 'portal.edges.right'),
      crack: _edge(edges['crack'], 'portal.edges.crack'),
      shards: List.unmodifiable([for (final shard in shards) _shard(shard)]),
    );
  }

  static Map<String, dynamic> _object(
    Object? json,
    Set<String> keys,
    String name,
  ) {
    if (json is! Map<String, dynamic> ||
        json.length != keys.length ||
        !json.keys.every(keys.contains)) {
      throw FormatException(
        '`$name` porte ${keys.map((k) => '`$k`').join(', ')}, et rien '
        'd\'autre — reçu `$json`',
      );
    }
    return json;
  }

  static int _color(Object? value, String name) {
    final match = value is String ? _hex.firstMatch(value) : null;
    if (match == null) {
      throw FormatException(
        '`$name` est une couleur `#RRGGBB` — reçu `$value`',
      );
    }
    return 0xFF000000 | int.parse(match.group(1)!, radix: 16);
  }

  static List<double> _edge(Object? json, String name) {
    if (json is! List ||
        json.length != edgeCount ||
        !json.every((gap) => gap is num && gap.abs() <= 0.5)) {
      throw FormatException(
        '`$name` porte $edgeCount écarts de -0,5 à 0,5 — reçu `$json`',
      );
    }
    return List.unmodifiable([for (final gap in json) (gap as num).toDouble()]);
  }

  static PortalShard _shard(Object? json) => switch (json) {
        [
          final num angle,
          final num distance,
          final Object? color,
          final int size,
          final num phase,
          final num sway,
        ]
            when distance > 0 && size > 0 && phase >= 0 && phase <= 1 =>
          (
            angle: angle.toDouble(),
            distance: distance.toDouble(),
            color: _color(color, 'portal.shards'),
            size: size,
            phase: phase.toDouble(),
            sway: sway.toDouble(),
          ),
        _ => throw FormatException(
            'un éclat de `portal.shards` est [angle, distance, couleur, côté, '
            'phase, ampleur] — reçu `$json`',
          ),
      };
}
