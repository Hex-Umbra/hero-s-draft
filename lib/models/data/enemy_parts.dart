import 'bilingual_pair.dart';

/// Les parties d'un ennemi (biomes, vague 4, F3), le bloc `parts` de son
/// fichier : son corps n'agit pas et ne se vise pas ; à l'ouverture, ses
/// [members] prennent sa place, à son échelle. Il est vaincu quand tous sont
/// brisés, et chaque perte enrage ceux qui restent. Ses PV sont la somme des
/// leurs, que le registre calcule.
class EnemyParts {
  /// Les espèces de ses membres, distinctes, dans l'ordre où elles agissent :
  /// des ennemis `summonedOnly` qui écrivent leurs intentions.
  final List<String> members;

  /// La Puissance que chaque membre perdu donne à chacun des autres, hors
  /// échelle ; au moins 1.
  final int rage;

  /// Le cri de cette rage, dans les deux langues ; le jeu y joint la Puissance
  /// gagnée.
  final String shoutFr;
  final String shoutEn;

  const EnemyParts({
    required this.members,
    required this.rage,
    required this.shoutFr,
    required this.shoutEn,
  });

  static const _keys = ['members', 'rage', 'shout_fr', 'shout_en'];

  String shoutOf(String locale) => locale == 'fr' ? shoutFr : shoutEn;

  /// Lit `{members: [ids], rage, shout_fr, shout_en}`. Refuse toute autre clé,
  /// moins de deux membres, un id vide ou en double, une `rage` sous 1 et un cri
  /// absent. L'espèce de chaque membre se juge au registre (`resolveSummons`).
  factory EnemyParts.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const FormatException('un objet est exigé');
    }
    for (final key in json.keys) {
      if (!_keys.contains(key)) {
        throw FormatException(
          'clé `$key` refusée sur `parts` — admises : '
          '${_keys.map((k) => '`$k`').join(', ')}',
        );
      }
    }
    final raw = json['members'];
    if (raw is! List || raw.length < 2) {
      throw const FormatException(
        '`members` est une liste d\'au moins deux espèces',
      );
    }
    final members = <String>[];
    for (final (i, member) in raw.indexed) {
      if (member is! String || member.isEmpty) {
        throw FormatException(
          '`members[$i]` est l\'id d\'une espèce — reçu `$member`',
        );
      }
      if (members.contains(member)) {
        throw FormatException('`members[$i]` : deux membres `$member`');
      }
      members.add(member);
    }
    final rage = json['rage'];
    if (rage is! int || rage < 1) {
      throw FormatException('`rage` est un entier, au moins 1 — reçu `$rage`');
    }
    final (shoutFr, shoutEn) = bilingualPair(json, 'shout');
    return EnemyParts(
      members: List.unmodifiable(members),
      rage: rage,
      shoutFr: shoutFr,
      shoutEn: shoutEn,
    );
  }

  Map<String, dynamic> toJson() => {
        'members': members,
        'rage': rage,
        'shout_fr': shoutFr,
        'shout_en': shoutEn,
      };
}
