import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/scene_reel.dart';
import 'package:roguelike_card_game/game/systems/scene_rules.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/enemy_scenes.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/models/flash_setting.dart';

/// La suite des scènes d'un ennemi (biomes, vague 6, W32, W33) : le coup de la
/// règle, les enchaînements, et ce que montre un instant.
Map<String, dynamic> _json(int duration, [Map<String, dynamic>? extra]) => {
      'duration': duration,
      'front': [
        {
          'image': 'a.webp',
          'start': 0,
          'at': [0, 0],
          'size': [1, 1],
          'durations': [duration],
        },
      ],
      ...?extra,
    };

final EnemyScenes _scenes = EnemyScenes.fromJson({
  'id': 'ombre',
  'idle': _json(400, {'loop': true}),
  'attack': _json(1000, {'hit': 600}),
  'spell': _json(200),
  'transform': _json(1000, {
    'dim': [
      [0, 102],
    ],
    'ink': [
      [100, 50, 'impact', true],
      [150, 50, 'flash', true],
    ],
    'calm': [
      {'start': 50, 'end': 500},
    ],
  }),
});

const _data = EnemyData(
  id: 'ombre',
  nameEn: 'Shade',
  maxHp: 10,
  baseDamage: 1,
  spritePath: 'ombre.png',
  shadowPath: 'ombre_shadow.png',
);

EnemyInstance _enemy({bool guarded = false, int stun = 0, int stopped = 0}) =>
    EnemyInstance(
      id: 'e1',
      data: _data,
      stats: EntityStats(
        maxPv: 10,
        currentPv: 10,
        armure: 0,
        might: 1,
        shelteredHits: stopped,
      ),
      isGuarded: guarded,
      stunTurns: stun,
    );

void main() {
  late SceneReadiness readiness;
  late SceneReel reel;
  late List<String> said;

  SceneRun run(SceneMoment moment) => SceneRun(
        moment,
        _scenes[moment]!,
        onHit: () => said.add('${moment.key} coup'),
        onEnd: () => said.add('${moment.key} fin'),
      );

  setUp(() {
    readiness = SceneReadiness.ready;
    said = [];
    reel = SceneReel(readinessOf: (_) => readiness)
      ..rest = SceneRun(SceneMoment.idle, _scenes[SceneMoment.idle]!);
  });

  test('une scène interrompue joue son impact une fois', () {
    reel
      ..play([run(SceneMoment.attack)])
      ..advance(100)
      ..play([run(SceneMoment.spell)]);
    expect(said, ['attack coup', 'attack fin']);

    reel.advance(5000);
    expect(said.where((word) => word == 'attack coup'), hasLength(1));
  });

  test('une scène interrompue après son impact ne le rejoue pas', () {
    reel
      ..play([run(SceneMoment.attack)])
      ..advance(700);
    expect(said, ['attack coup']);
    reel
      ..play([run(SceneMoment.spell)])
      ..advance(5000);
    expect(said.where((word) => word == 'attack coup'), hasLength(1));
  });

  test('le coup tombe à son instant, puis la pose revient', () {
    reel
      ..play([run(SceneMoment.attack)])
      ..advance(599);
    expect(said, isEmpty);
    reel.advance(1);
    expect(said, ['attack coup']);
    reel.advance(500);
    expect(said, ['attack coup', 'attack fin']);
    expect(reel.current!.moment, SceneMoment.idle);
    expect(reel.current!.ms, 100);
  });

  test('vidée, la suite dit la fin de tout ce qui se jouait ou attendait', () {
    reel
      ..play([run(SceneMoment.attack), run(SceneMoment.spell)])
      ..advance(100)
      ..play(const []);
    expect(said, ['attack coup', 'attack fin', 'spell coup', 'spell fin']);
    expect(reel.isActing, isFalse);
  });

  test('la même scène jouée deux fois frappe deux fois', () {
    reel
      ..play([run(SceneMoment.attack)])
      ..advance(1000)
      ..play([run(SceneMoment.attack)])
      ..advance(1000);
    expect(said.where((word) => word == 'attack coup'), hasLength(2));
  });

  test('la scène en cours reste tant que la suivante n\'est pas prête', () {
    reel.advance(0);
    readiness = SceneReadiness.waiting;
    reel
      ..play([run(SceneMoment.attack)])
      ..advance(700);
    expect(reel.current!.moment, SceneMoment.idle);
    expect(said, isEmpty);
    readiness = SceneReadiness.ready;
    reel.advance(10);
    expect(reel.current!.moment, SceneMoment.attack);
    expect(reel.current!.ms, 10);
  });

  test('une scène illisible se saute, et son coup tombe quand même', () {
    readiness = SceneReadiness.broken;
    reel
      ..play([run(SceneMoment.attack)])
      ..advance(10);
    expect(said, ['attack coup', 'attack fin']);
    expect(reel.current, isNull);
    expect(reel.isActing, isFalse);
  });

  group('ce que l\'état change', () {
    List<String> between(EnemyInstance before, EnemyInstance after) => [
          for (final moment in SceneRules.between(before, after)) moment.key,
        ];

    test('un seuil l\'abat, puis le cocon se referme sur lui', () {
      expect(
        between(_enemy(), _enemy(guarded: true, stun: 1)),
        ['stun_fall', 'shield_kneeling_close'],
      );
    });

    test('le réveil a deux scènes, à découvert et sous le cocon', () {
      expect(between(_enemy(stun: 1), _enemy()), ['wake']);
      expect(
        between(_enemy(guarded: true, stun: 1), _enemy(guarded: true)),
        ['shield_wake'],
      );
      expect(
        between(_enemy(guarded: true, stun: 1), _enemy()),
        ['shield_kneeling_open', 'wake'],
      );
    });

    test('un coup sur le cocon se montre, un état égal non', () {
      final guarded = _enemy(guarded: true);
      expect(
        between(guarded, _enemy(guarded: true, stopped: 1)),
        ['shield_standing_hit'],
      );
      expect(between(guarded, guarded), isEmpty);
      expect(between(_enemy(), _enemy()), isEmpty);
    });
  });

  group('selon le réglage des flashs', () {
    final scene = _scenes[SceneMoment.transform]!;
    SceneLook at(int ms, FlashSetting flashes) =>
        SceneRules.lookAt(scene, ms, flashes);

    test('normal : la scène telle quelle, et l\'encre', () {
      final look = at(120, FlashSetting.normal);
      expect(look.under, scene.layers);
      expect(look.over, isNull);
      expect(look.ink!.ink, SceneInk.impact);
      expect(look.dim, closeTo(0.4, 1e-9));
    });

    test('coupés : la version sans éclat seule, sans encre ni voile blanc', () {
      for (final ms in [60, 120, 160, 300]) {
        final look = at(ms, FlashSetting.off);
        expect(look.under, scene.calms.single.layers);
        expect(look.over, isNull);
        expect(look.ink, isNull);
        expect(look.veil, 0);
        expect(look.dim, closeTo(0.2, 1e-9));
      }
    });

    test('réduits : les éclats par-dessus, sauf à l\'impact et au flash', () {
      expect(at(60, FlashSetting.reduced).over, scene.layers);
      expect(at(120, FlashSetting.reduced).over, isNull);
      expect(at(160, FlashSetting.reduced).over, isNull);
      // Le voile blanc finit de s'éteindre après le repère du flash.
      expect(at(250, FlashSetting.reduced).veil, greaterThan(0));
      expect(at(400, FlashSetting.reduced).veil, 0);
    });

    test('l\'encre absente, le voile tient jusqu\'à ce qu\'il remonte', () {
      final scene = EnemyScenes.fromJson({
        'id': 'ombre',
        'transform': _json(1000, {
          'dim': [
            [0, 102],
            [100, 0],
            [200, 51],
            [300, 153],
            [400, 0],
          ],
          'ink': [
            [100, 50, 'impact', true],
            [150, 50, 'flash', true],
          ],
        }),
      })[SceneMoment.transform]!;
      double dim(int ms, FlashSetting flashes) =>
          SceneRules.lookAt(scene, ms, flashes).dim;

      expect(dim(120, FlashSetting.normal), 0);
      for (final setting in [FlashSetting.off, FlashSetting.reduced]) {
        for (final ms in [50, 120, 160, 250]) {
          expect(dim(ms, setting), closeTo(0.2, 1e-9), reason: '$ms ms');
        }
        expect(dim(300, setting), closeTo(0.3, 1e-9));
        expect(dim(400, setting), 0);
      }
    });

    test('un voile qui ne remonte pas ne tient que le temps de l\'encre', () {
      final scene = EnemyScenes.fromJson({
        'id': 'ombre',
        'transform': _json(1000, {
          'dim': [
            [0, 102],
            [100, 0],
            [200, 51],
          ],
          'ink': [
            [100, 50, 'impact', true],
          ],
        }),
      })[SceneMoment.transform]!;
      double dim(int ms) => SceneRules.lookAt(scene, ms, FlashSetting.off).dim;
      expect(dim(149), closeTo(0.2, 1e-9));
      expect(dim(150), 0);
      expect(dim(200), closeTo(0.1, 1e-9));
    });

    test('hors d\'une plage sans éclat, rien ne change', () {
      for (final setting in FlashSetting.values) {
        expect(at(700, setting).under, scene.layers);
        expect(at(700, setting).over, isNull);
      }
    });
  });
}
