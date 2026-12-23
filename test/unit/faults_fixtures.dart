/// Le Magistrat de test (biomes, vague 4, F10 à F14), en JSON : un coup de 7
/// qui interdit les Attaques, puis un coup de 10 qui interdit les Compétences
/// et pèse les fautes, 3 chacune, 6 sous 50 % de ses 100 PV.
library;

Map<String, dynamic> blowJson(int value, {Object? perFault}) => {
      'type': 'damage',
      'value': value,
      'perFault': ?perFault,
      'target': 'hero',
    };

Map<String, dynamic> innocentJson({
  Object? statusId = 'vulnerable',
  Object? value = 2,
  Object? duration = 3,
}) =>
    {
      'statusId': statusId,
      'value': value,
      'duration': duration,
      'shout_fr': 'Blanchi !',
      'shout_en': 'Cleared!',
    };

Map<String, dynamic> lightJson() => {
      'name_fr': 'Rappel',
      'name_en': 'Reminder',
      'forbids': 'attack',
      'effects': [blowJson(7)],
    };

Map<String, dynamic> weighingJson({Object? perFault = const [3, 6]}) => {
      'name_fr': 'Verdict',
      'name_en': 'Verdict',
      'forbids': 'skill',
      'innocent': innocentJson(),
      'effects': [blowJson(10, perFault: perFault)],
    };

Map<String, dynamic> phaseJson(
  List<Map<String, dynamic>> intents, {
  Map<String, dynamic>? opening,
}) =>
    {
      'below': 50,
      if (opening == null) 'keepStep': true else ...{
        'cutsIntent': true,
        'opening': [opening],
      },
      'icon': '⚖️',
      'name_fr': 'la rigueur',
      'name_en': 'rigour',
      'state_fr': 'Rigueur',
      'state_en': 'Rigour',
      'shout_fr': 'Rigueur !',
      'shout_en': 'Rigour!',
      'intents': intents,
    };

Map<String, dynamic> magistrateJson({
  Object? intents,
  Object? phases,
  Object? traits,
  int maxHp = 100,
}) =>
    {
      'id': 'magistrat_test',
      'name_fr': 'Magistrat',
      'name_en': 'Magistrate',
      'maxHp': maxHp,
      'baseDamage': 1,
      'spritePath': 'magistrat_test.png',
      'shadowPath': 'magistrat_test_shadow.png',
      'intents': intents ?? [lightJson(), weighingJson()],
      'phases': phases ??
          [
            phaseJson([lightJson(), weighingJson()]),
          ],
      'traits': ?traits,
    };
