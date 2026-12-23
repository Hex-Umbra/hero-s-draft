/// L'hydre des tests de `parts` (biomes, vague 4, F3) : un corps, et trois têtes
/// de 20, 30 et 40 PV qui frappent de 3, 4 et 5. Chaque perte donne 2 de
/// Puissance aux autres.
library;

Map<String, dynamic> blowJson(int value) =>
    {'type': 'damage', 'value': value, 'target': 'hero'};

Map<String, dynamic> intentJson(
  Map<String, dynamic> effect, {
  String? skipUnless,
}) =>
    {
      'skipUnless': ?skipUnless,
      'effects': [effect],
    };

Map<String, dynamic> headJson(
  String id, {
  int maxHp = 20,
  List<Map<String, dynamic>>? intents,
  Map<String, dynamic> more = const {},
}) =>
    {
      'id': id,
      'name_fr': id,
      'name_en': id,
      'maxHp': maxHp,
      'baseDamage': 1,
      'spritePath': '$id.png',
      'shadowPath': '${id}_shadow.png',
      'summonedOnly': true,
      'intents': intents ?? [intentJson(blowJson(3))],
      ...more,
    };

Map<String, dynamic> partsJson({
  List<String> members = const ['gauche', 'milieu', 'droite'],
  int rage = 2,
}) =>
    {
      'members': members,
      'rage': rage,
      'shout_fr': 'Elles enragent !',
      'shout_en': 'They rage!',
    };

Map<String, dynamic> bodyJson({String id = 'hydre', bool boss = true}) => {
      'id': id,
      'name_fr': id,
      'name_en': id,
      'spritePath': '$id.png',
      'shadowPath': '${id}_shadow.png',
      if (boss) ...{'boss': 'marais', 'headPath': '${id}_head.png'},
      'parts': partsJson(),
    };

/// Les fichiers de l'hydre, le corps en dernier ; [middle] remplace les
/// intentions de la tête du milieu.
List<Map<String, dynamic>> hydraJson({
  bool boss = true,
  List<Map<String, dynamic>>? middle,
}) =>
    [
      headJson('gauche'),
      headJson(
        'milieu',
        maxHp: 30,
        intents: middle ?? [intentJson(blowJson(4))],
      ),
      headJson('droite', maxHp: 40, intents: [intentJson(blowJson(5))]),
      bodyJson(boss: boss),
    ];
