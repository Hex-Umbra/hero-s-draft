/// Le Colporteur de test (biomes, vague 4, F15 à F22), en JSON : un coup de 4 qui
/// tend un Contrat, puis un petit coup de 5, un coup de plus par Contrat à
/// `hits` qu'il a signé ; sous 50 % de ses 100 PV, les deux en tendent un. Trois
/// Contrats, force, mana et sang, 4 PV de dette chacun.
library;

Map<String, dynamic> contractJson(
  String id, {
  required Object? hero,
  required Object? bearer,
}) =>
    {
      'id': id,
      'name_fr': 'Contrat de $id',
      'name_en': '$id Contract',
      'hero': hero,
      'bearer': bearer,
      'cardPath': '${id}_carte.png',
      'heroSheetPath': '${id}_heros.png',
      'bearerSheetPath': '${id}_porteur.png',
    };

Map<String, dynamic> gainJson(Object? type, Object? value) =>
    {'type': type, 'value': value};

Map<String, dynamic> mightContractJson() => contractJson(
      'force',
      hero: gainJson('might', 5),
      bearer: gainJson('might', 3),
    );

Map<String, dynamic> manaContractJson() => contractJson(
      'mana',
      hero: gainJson('mana', 1),
      bearer: gainJson('hits', 1),
    );

Map<String, dynamic> healContractJson() => contractJson(
      'sang',
      hero: gainJson('heal', 15),
      bearer: gainJson('heal', 10),
    );

Map<String, dynamic> contractsTraitJson({
  Object? debt = 4,
  Object? list,
}) =>
    {
      'type': 'contracts',
      'debt': debt,
      'shout_fr': 'Signé pour toi !',
      'shout_en': 'Signed for you!',
      'list': list ??
          [mightContractJson(), manaContractJson(), healContractJson()],
    };

Map<String, dynamic> offeringJson({bool perContract = false}) => {
      'offers': true,
      'effects': [
        {
          'type': 'damage',
          'value': 4,
          if (perContract) 'perContract': true,
          'target': 'hero',
        },
      ],
    };

Map<String, dynamic> smallBlowJson({Object? perContract = true}) => {
      'effects': [
        {
          'type': 'damage',
          'value': 5,
          'perContract': ?perContract,
          'target': 'hero',
        },
      ],
    };

Map<String, dynamic> peddlerJson({
  Object? intents,
  Object? phases,
  Object? traits,
  int maxHp = 100,
}) =>
    {
      'id': 'colporteur_test',
      'name_fr': 'Colporteur',
      'name_en': 'Peddler',
      'maxHp': maxHp,
      'baseDamage': 4,
      'spritePath': 'colporteur_test.png',
      'shadowPath': 'colporteur_test_shadow.png',
      'intents': intents ?? [offeringJson(), smallBlowJson()],
      'phases': phases ??
          [
            {
              'below': 50,
              'keepStep': true,
              'icon': '📜',
              'name_fr': 'la hâte',
              'name_en': 'haste',
              'state_fr': 'Pressé',
              'state_en': 'Hasty',
              'shout_fr': 'Vite !',
              'shout_en': 'Quick!',
              'intents': [
                offeringJson(),
                {...smallBlowJson(), 'offers': true},
              ],
            },
          ],
      'traits': traits ?? [contractsTraitJson()],
    };
