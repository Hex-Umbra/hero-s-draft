import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/enemy_gaze.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/enemy_phase_data.dart';
import 'package:roguelike_card_game/models/data/sprite_facing.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

/// Le regard des ennemis (biomes, vague 3, M63, M71) : son écriture, le côté de
/// chacun, et le sens où il se montre.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const left = SpriteFacing.left;
  const right = SpriteFacing.right;
  const front = SpriteFacing.front;

  group('`facing` (E18)', () {
    const blow = {
      'effects': [
        {'type': 'damage', 'value': 5, 'target': 'hero'},
      ],
    };
    Map<String, dynamic> phase(int below, [Map<String, dynamic>? extra]) => {
          'below': below,
          'intents': [blow],
          ...?extra,
        };
    Map<String, dynamic> sprite(String name) =>
        {'spritePath': '$name.png', 'shadowPath': '${name}_shadow.png'};
    EnemyData load(Map<String, dynamic> extra) => EnemyData.fromJson({
          'id': 'guetteur_test',
          'name_fr': 'Guetteur',
          'name_en': 'Watcher',
          'maxHp': 30,
          'baseDamage': 5,
          ...sprite('guetteur'),
          'intents': [blow],
          ...extra,
        });

    test('se lit a la racine, de face sans la cle, et les copies la gardent',
        () {
      expect(load({}).facingAt(0), front);
      for (final facing in SpriteFacing.values) {
        final data = load({'facing': facing.name});
        expect(data.facingAt(0), facing);
        expect(data.withTraits(const [DodgeTrait(20)]).facingAt(0), facing);
      }
    });

    test('une phase a son sprite a son sens, de face sans la cle ; les autres '
        'gardent celui du sprite montre', () {
      final data = load({
        'facing': 'left',
        'phases': [
          phase(75),
          phase(50, {...sprite('debout'), 'facing': 'right'}),
          phase(25),
          phase(10, sprite('enorme')),
        ],
      });
      expect(
        [for (var i = 0; i <= 4; i++) data.facingAt(i)],
        [left, left, right, right, front],
      );
    });

    test('une phase la reecrit', () {
      final json = phase(50, {...sprite('debout'), 'facing': 'right'});
      expect(EnemyPhaseData.fromJson(json).toJson(), json);
    });

    test('un sens inconnu, ou sur une phase sans sprite, est refuse, et nomme',
        () {
      final cases = <(Map<String, dynamic>, String)>[
        ({'facing': 'up'}, '`up`'),
        ({'facing': null}, '`null`'),
        (
          {
            'phases': [
              phase(50, {...sprite('debout'), 'facing': 'up'}),
            ],
          },
          '`phases[0]`',
        ),
        (
          {
            'phases': [
              phase(50, {'facing': 'left'}),
            ],
          },
          '`spritePath`',
        ),
      ];
      for (final (extra, why) in cases) {
        expect(
          () => load(extra),
          throwsA(
            isA<FormatException>().having(
              (e) => e.message,
              'message',
              allOf(
                contains('`guetteur_test`'),
                contains('`facing`'),
                contains(why),
              ),
            ),
          ),
          reason: '$extra',
        );
      }
    });
  });

  group('🔒 M63, M71, le cote se lit au rang', () {
    const l = BoardSide.left;
    const c = BoardSide.center;
    const r = BoardSide.right;

    test('sans boss : une moitie a gauche, l autre a droite, le milieu au '
        'centre', () {
      expect(boardSides(0), isEmpty);
      expect(boardSides(1), [c]);
      expect(boardSides(2), [l, r]);
      expect(boardSides(3), [l, c, r]);
      expect(boardSides(4), [l, l, r, r]);
      expect(boardSides(5), [l, l, c, r, r]);
    });

    test('avec un boss : chacun est de son cote du boss', () {
      expect(boardSides(1, boss: 0), [c]);
      expect(boardSides(3, boss: 0), [c, r, r]);
      expect(boardSides(4, boss: 1), [l, c, r, r]);
      expect(boardSides(3, boss: 2), [l, l, c]);
    });
  });

  group('🔒 M63, le sens montre', () {
    List<SpriteFacing> gazes(
      List<SpriteFacing> drawn, {
      List<SpriteFacing?>? current,
      int? boss,
    }) =>
        boardGazes(
          drawn,
          current: current ?? List.filled(drawn.length, null),
          boss: boss,
        );
    List<bool> mirrors(List<SpriteFacing> drawn, List<SpriteFacing> gazes) => [
          for (var i = 0; i < drawn.length; i++) isMirrored(drawn[i], gazes[i]),
        ];

    test('les cotes regardent le heros : un miroir quand le sprite regarde du '
        'mauvais cote, jamais de face', () {
      for (final (drawn, mirrored) in [
        (left, [true, false]),
        (right, [false, true]),
        (front, [false, false]),
      ]) {
        final pair = [drawn, drawn];
        expect(mirrors(pair, gazes(pair)), mirrored, reason: '$drawn');
      }
    });

    test('qui nait au centre est comme dessine', () {
      for (final drawn in SpriteFacing.values) {
        expect(gazes([drawn]), [drawn]);
      }
    });

    test('qui arrive au centre garde son sens', () {
      final three = [left, left, left];
      final before = gazes(three);
      expect(before, [right, left, left]);
      // Le voisin de gauche reste seul : il regardait a droite.
      final alone = gazes([left], current: [before.first]);
      expect(alone, [right]);
      expect(mirrors([left], alone), [true]);
      // Et un changement de sprite ne le fait pas pivoter.
      final changed = gazes([right], current: alone);
      expect(changed, [right]);
      expect(mirrors([right], changed), [false]);
    });

    test('un boss est toujours comme dessine', () {
      final drawn = [left, right, right];
      expect(
        gazes(drawn, current: [right, left, left], boss: 1),
        [right, right, left],
      );
    });

    test('de face, il ne se retourne pas, quel que fut son sens', () {
      expect(gazes([front, front, front], current: [left, right, left]),
          [front, front, front]);
      expect(isMirrored(front, left), isFalse);
      expect(isMirrored(left, front), isFalse);
    });
  });

  group('🔒 M71, les sprites livres', () {
    late List<EnemyData> enemies;
    setUpAll(() async {
      enemies = (await loadGameDataRegistry(rootBundle)).enemies;
    });

    test('ceux qui regardent d un cote le disent', () {
      SpriteFacing of(String id) =>
          enemies.singleWhere((e) => e.id == id).facingAt(0);
      for (final id in const [
        'voleur_cryptes',
        'kobold_eclaireur',
        'zombie_enrage',
        'cavalier_mort',
        'squelette',
        'squelette_faucheuse',
        'crane_mordeur',
        'main_rampante',
      ]) {
        expect(of(id), left, reason: id);
      }
      expect(of('docteur_peste'), right);
      for (final id in const ['bourreau', 'ogre_bourrin']) {
        expect(of(id), front, reason: id);
      }
    });

    test('tous les boss sont de face, dans toutes leurs phases', () {
      for (final boss in enemies.where((e) => e.boss != null)) {
        for (var i = 0; i <= boss.phases.length; i++) {
          expect(boss.facingAt(i), front, reason: '${boss.id}, phase $i');
        }
      }
    });
  });
}
