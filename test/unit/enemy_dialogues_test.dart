import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/enemy_dialogues.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

/// Les dialogues d'un ennemi (biomes, vague 6, W35) : toute situation, dans les
/// deux langues, ou le chargement refuse.
void main() {
  Map<String, dynamic> line(String text) =>
      {'text_fr': '$text fr', 'text_en': '$text en'};

  Map<String, dynamic> dialogues() => {
        for (final situation in DialogueSituation.values)
          situation.name: [line(situation.name), line('suite')],
      };

  EnemyData load(Object? block) => EnemyData.fromJson({
        'id': 'gardien',
        'name_en': 'Warden',
        'name_fr': 'Gardien',
        'maxHp': 10,
        'baseDamage': 1,
        'spritePath': 'x.png',
        'shadowPath': 'y.png',
        'intents': [
          {
            'effects': [
              {'type': 'damage', 'value': 1, 'target': 'hero'},
            ],
          },
        ],
        'dialogues': block,
      });

  Matcher refuses(String word) => throwsA(
        isA<FormatException>().having((e) => e.message, 'message', contains(word)),
      );

  test('ils se lisent dans l ordre, et les copies de l ennemi les gardent', () {
    final enemy = load(dialogues()).withTraits(const []);
    expect(enemy.dialogues!.toJson(), dialogues());
    expect(
      [
        for (final l in enemy.dialogues!.linesOf(DialogueSituation.secret))
          l.textOf('fr', heroClass: 'mage'),
      ],
      ['secret fr', 'suite fr'],
    );
  });

  test('une classe a sa variante, les autres la phrase commune', () {
    final read = DialogueLine.fromJson({
      ...line('commune'),
      'byHeroClass': {'mage': line('accordee')},
    });
    expect(read.textOf('fr', heroClass: 'mage'), 'accordee fr');
    expect(read.textOf('en', heroClass: 'mage'), 'accordee en');
    expect(read.textOf('fr', heroClass: 'paladin'), 'commune fr');
  });

  test('une langue manquante refuse de charger, variante comprise', () {
    expect(
      () => load(dialogues()..['secret'] = [{'text_fr': 'seule'}]),
      refuses('secret[0]'),
    );
    expect(
      () => load(
        dialogues()
          ..['firstReturn'] = [
            line('a'),
            {
              ...line('b'),
              'byHeroClass': {
                'mage': {'text_en': 'alone'},
              },
            },
          ],
      ),
      refuses('firstReturn[1]'),
    );
  });

  test('une situation absente, vide ou inconnue refuse de charger', () {
    expect(() => load(dialogues()..remove('abandoned')), refuses('abandoned'));
    expect(() => load(dialogues()..['defeated'] = []), refuses('defeated'));
    expect(() => load(dialogues()..['adieu'] = [line('x')]), refuses('adieu'));
  });

  test('une variante pour une classe inconnue est une faute', () {
    final enemy = load(
      dialogues()
        ..['secret'] = [
          {
            ...line('a'),
            'byHeroClass': {'mage': line('b'), 'barde': line('c')},
          },
        ],
    );
    final faults = dialogueClassFaults(
      enemies: [enemy],
      heroes: const [
        HeroData(id: 'mage', classCard: 'x.png', maxHp: 1, maxMana: 1),
      ],
    );
    expect(faults.single, contains('barde'));
  });
}
