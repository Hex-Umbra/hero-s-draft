import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/enemy_scenes.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

/// Les scènes en images d'un ennemi (biomes, vague 6, W32) : leur lecture, et
/// les calculs de temps que le lecteur en tire.
Map<String, dynamic> _clip(
  String image, {
  int start = 0,
  List<int> durations = const [100],
}) =>
    {
      'image': image,
      'start': start,
      'at': [-10, -20],
      'size': [20, 20],
      'durations': durations,
    };

Map<String, dynamic> _scene([Map<String, dynamic> extra = const {}]) => {
      'duration': 1000,
      'front': [_clip('coup.webp')],
      ...extra,
    };

EnemyScenes _read(Map<String, dynamic> scenes) =>
    EnemyScenes.fromJson({'id': 'ombre', ...scenes});

SceneData _only(Map<String, dynamic> extra) =>
    _read({'attack': _scene(extra)})[SceneMoment.attack]!;

EnemyScenes _borrower(
  String id, {
  required String from,
  Map<String, dynamic> scenes = const {},
}) =>
    EnemyScenes.fromJson({'id': id, 'from': from, ...scenes});

EnemyData _enemyNamed(String id) =>
    EnemyData.fromJson({..._enemyJson(const {}), 'id': id});

EnemyData _enemy(Map<String, dynamic> extra) =>
    EnemyData.fromJson(_enemyJson(extra));

Map<String, dynamic> _enemyJson(Map<String, dynamic> extra) => {
      'id': 'ombre',
      'name_fr': 'Ombre',
      'name_en': 'Shade',
      'maxHp': 10,
      'baseDamage': 1,
      'spritePath': 'ombre.png',
      'shadowPath': 'ombre_shadow.png',
      'tier': 1,
      'locations': ['foret'],
      'intents': [
        {
          'effects': [
            {'type': 'damage', 'value': 1, 'target': 'hero'},
          ],
          ...extra,
        },
      ],
    };

void main() {
  group('au chargement', () {
    test('une scène au fichier absent refuse de charger', () {
      final scenes = _read({'attack': _scene()});
      expect(
        sceneFaults(
          scenes: {'ombre': scenes},
          enemies: [_enemy(const {})],
          images: const {},
        ),
        [contains('assets/data/enemies/ombre/scenes/coup.webp')],
      );
    });

    test('une image d\'une plage sans éclat compte aussi', () {
      final scenes = _read({
        'attack': _scene({
          'calm': [
            {
              'start': 0,
              'end': 100,
              'front': [_clip('coup_calme.webp')],
            },
          ],
        }),
      });
      expect(
        sceneFaults(
          scenes: {'ombre': scenes},
          enemies: [_enemy(const {})],
          images: {'assets/data/enemies/ombre/scenes/coup.webp'},
        ),
        [contains('coup_calme.webp')],
      );
    });

    test('des scènes sans ennemi, une intention sans sa scène', () {
      final scenes = _read({'attack': _scene()});
      expect(
        sceneFaults(
          scenes: {'absent': scenes},
          enemies: [
            _enemy(const {'scene': 'spell'}),
          ],
          images: scenes.imagePaths,
        ),
        [contains('sans ennemi'), contains('`spell`')],
      );
    });

    test('un moment absent se prend chez l\'ennemi nommé, un présent reste le '
        'sien', () {
      final lender = _read({
        'idle': _scene(const {'loop': true}),
        'attack': _scene(),
      });
      final (:scenes, :faults) = resolveScenes(
        {
          'ombre': lender,
          'reflet': _borrower(
            'reflet',
            from: 'ombre',
            scenes: {
              'attack': _scene(const {'duration': 400}),
            },
          ),
        },
        enemies: [_enemy(const {}), _enemyNamed('reflet')],
      );

      expect(faults, isEmpty);
      final own = scenes['reflet']!;
      expect(own[SceneMoment.idle], same(lender[SceneMoment.idle]));
      expect(own[SceneMoment.attack]!.durationMs, 400);
      expect(own[SceneMoment.spell], isNull);
      expect(scenes['ombre'], same(lender));
      // L'image qui manque chez le prêteur ne se dit qu'une fois.
      expect(
        sceneFaults(
          scenes: scenes,
          enemies: [_enemy(const {}), _enemyNamed('reflet')],
          images: const {'assets/data/enemies/reflet/scenes/coup.webp'},
        ),
        [contains('enemies/ombre/scenes/coup.webp')],
      );
    });

    test('emprunter à un inconnu, à un ennemi sans scènes ou à un emprunteur '
        'est une faute', () {
      for (final (from, why) in const [
        ('absent', 'inconnu'),
        ('muet', 'pas de scènes'),
        ('reflet', 'emprunte lui-même'),
        ('echo', 'emprunte lui-même'),
      ]) {
        final (:scenes, :faults) = resolveScenes(
          {
            'ombre': _read({'attack': _scene()}),
            'reflet': _borrower('reflet', from: 'ombre'),
            'echo': _borrower('echo', from: from),
          },
          enemies: [
            _enemy(const {}),
            for (final id in const ['muet', 'reflet', 'echo']) _enemyNamed(id),
          ],
        );
        expect(
          faults,
          [allOf(contains('enemies/echo/'), contains('`$from`'), contains(why))],
          reason: from,
        );
        expect(scenes['echo']![SceneMoment.attack], isNull);
      }
      expect(() => _read({'from': 3}), throwsFormatException);
      expect(() => _read({'from': ''}), throwsFormatException);
    });

    test('un moment inconnu, une clé inconnue, un morceau trop long', () {
      expect(() => _read({'danse': _scene()}), throwsFormatException);
      expect(() => _only({'son': 'a.mp3'}), throwsFormatException);
      expect(
        () => _only({
          'front': [
            _clip('coup.webp', durations: [1001]),
          ],
        }),
        throwsFormatException,
      );
    });

    test('une boucle ne porte pas de coup', () {
      expect(() => _only({'loop': true, 'hit': 10}), throwsFormatException);
    });

    test('`scenes` ne s\'écrit pas dans le fichier de l\'ennemi', () {
      expect(
        () => EnemyData.fromJson({
          ..._enemyJson(const {}),
          'scenes': <String, dynamic>{},
        }),
        throwsFormatException,
      );
    });
  });

  test('l\'intention à ses valeurs effectives garde sa scène', () {
    final data = _enemy({'scene': 'spell'});
    expect(
      EnemyInstance(
        data: data,
        stats: EntityStats(maxPv: 10, currentPv: 10, armure: 0, might: 0),
      )
          .effectiveIntentOf(data.intents.single)
          .scene,
      SceneMoment.spell,
    );
  });

  group('à un instant', () {
    test('l\'image suit les durées, et rien hors du morceau', () {
      final clip = _only({
        'front': [
          _clip('coup.webp', start: 200, durations: [50, 100, 30]),
        ],
      }).layers.front.single;
      expect(
        [199, 200, 249, 250, 349, 350, 379, 380].map(clip.frameAt),
        [null, 0, 0, 1, 1, 2, 2, null],
      );
    });

    test('le voile se tient jusqu\'au repère suivant', () {
      final scene = _only({
        'dim': [
          [100, 40],
          [300, 0],
        ],
      });
      expect([0, 100, 299, 300].map(scene.dims.alphaAt), [0, 40, 40, 0]);
    });

    test('un ton repris dans la même scène se dit', () {
      final scene = _only({
        'ink': [
          [100, 50, 'eye', false],
          [200, 50, 'eye', false],
        ],
      });
      expect(scene.inkAt(149)!.again, isFalse);
      expect(scene.inkAt(150), isNull);
      expect(scene.inkAt(200)!.again, isTrue);
    });
  });
}
