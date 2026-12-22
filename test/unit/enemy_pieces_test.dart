import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/piece_rules.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/enemy_piece.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';
import 'package:roguelike_card_game/models/enemy_action.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';

/// Les pièces de décor d'un ennemi et les images du sac qu'il lance (biomes,
/// vague 3, E23 à E25, M72) : leur écriture, leurs refus, celles qui se
/// montrent. Le porteur de test a une phase sous 50 %, une intention à l'abri
/// et un sac.
void main() {
  const steal = {
    'effects': [
      {'type': 'damage', 'value': 6, 'perCoin': 50, 'target': 'hero'},
      {'type': 'steal_gold', 'value': 10, 'target': 'hero'},
    ],
  };
  const plain = {
    'effects': [
      {'type': 'damage', 'value': 6, 'target': 'hero'},
    ],
  };
  const hide = {
    'shelter': true,
    'effects': [
      {'type': 'armor', 'value': 3, 'target': 'self'},
    ],
  };
  const hurl = {
    'effects': [
      {'type': 'damage', 'value': 6, 'perCoin': 100, 'target': 'hero'},
      {'type': 'burst_sack', 'target': 'self'},
    ],
  };
  const images = {'thrownPath': 'lance.png', 'burstPath': 'creve.png'};

  Map<String, dynamic> bearer({
    Object? pieces,
    List<Map<String, dynamic>> intents = const [steal, hide, hurl],
    Map<String, dynamic>? sack = const {'type': 'sack', ...images},
  }) =>
      {
        'id': 'porteur_test',
        'name_fr': 'Porteur',
        'name_en': 'Bearer',
        'maxHp': 100,
        'baseDamage': 6,
        'spritePath': 'porteur.png',
        'shadowPath': 'porteur_shadow.png',
        'intents': intents,
        'phases': [
          {
            'below': 50,
            'intents': [plain],
          },
        ],
        'traits': [?sack],
        'pieces': ?pieces,
      };
  Map<String, dynamic> piece([Map<String, dynamic>? extra]) =>
      {'path': 'piece.png', 'layer': 'behind', ...?extra};

  EnemyInstance instanceOf(EnemyData data, {int phase = 0, int step = 0, int loot = 0}) =>
      EnemyInstance(
        data: data,
        stats: EntityStats(maxPv: 100, currentPv: 100, armure: 0, might: 6),
        phaseIndex: phase,
        currentIntent: data.intentsAt(phase)[step],
        loot: loot,
      );

  Matcher refusal(String key, String why) => throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          allOf(contains('`porteur_test`'), contains(key), contains(why)),
        ),
      );

  group('`pieces`', () {
    final full = piece({
      'layer': 'front',
      'phases': [0, 1],
      'when': 'sheltered',
      'loot': {'from': 10, 'below': 30},
      'ground': 100,
    });

    test('se lit, se reecrit a l identique, et les copies le gardent', () {
      final data = EnemyData.fromJson(bearer(pieces: [full, piece()]));
      final [first, last] = data.pieces;
      expect(first.path, 'piece.png');
      expect(first.layer, PieceLayer.front);
      expect(first.phases, [0, 1]);
      expect(first.when, PieceMoment.sheltered);
      expect((first.lootFrom, first.lootBelow), (10, 30));
      expect(first.ground, 100);
      expect(last.layer, PieceLayer.behind);
      expect(last.phases, isNull);
      expect(last.when, isNull);
      expect(last.readsLoot, isFalse);
      expect(last.ground, EnemyPiece.defaultGround);

      expect([for (final p in data.pieces) p.toJson()], [full, piece()]);
      for (final loot in const [
        {'from': 30},
        {'below': 10},
      ]) {
        final json = piece({'loot': loot});
        expect(EnemyPiece.fromJson(json).toJson(), json);
      }
      expect(data.withTraits(const [PackTrait(1)]).pieces, same(data.pieces));
      expect(EnemyData.fromJson(bearer()).pieces, isEmpty);
    });

    test('chaque faute est refusee, et nommee', () {
      final cases = <(Object, String, String)>[
        (const <Object>[], '`pieces`', 'non vide'),
        ('piece.png', '`pieces`', 'liste'),
        (['piece.png'], '`pieces[0]`', 'objet'),
        ([piece(), piece({'afterThrow': false})], '`pieces[1]`', '`afterThrow`'),
        ([piece({'path': ''})], '`pieces[0]`', '`path`'),
        (
          [
            {'layer': 'front'},
          ],
          '`pieces[0]`',
          '`path`',
        ),
        (
          [
            {'path': 'piece.png'},
          ],
          '`pieces[0]`',
          '`layer`',
        ),
        ([piece({'layer': 'middle'})], '`pieces[0]`', '`middle`'),
        ([piece({'phases': <int>[]})], '`pieces[0]`', '`phases`'),
        ([piece({'phases': [0, 0]})], '`pieces[0]`', '`phases`'),
        ([piece({'phases': [-1]})], '`pieces[0]`', '`phases`'),
        ([piece({'phases': 1})], '`pieces[0]`', '`phases`'),
        ([piece({'phases': [0, 2]})], '`pieces[0]`', 'phase 2'),
        ([piece({'when': 'hidden'})], '`pieces[0]`', '`hidden`'),
        ([piece({'loot': 10})], '`pieces[0]`', '`loot`'),
        ([piece({'loot': <String, int>{}})], '`pieces[0]`', '`loot`'),
        ([piece({'loot': {'above': 3}})], '`pieces[0]`', '`above`'),
        ([piece({'loot': {'from': -1}})], '`pieces[0]`', '`loot`'),
        ([piece({'loot': {'below': 0}})], '`pieces[0]`', 'vide'),
        ([piece({'loot': {'from': 10, 'below': 10}})], '`pieces[0]`', 'vide'),
        ([piece({'ground': -1})], '`pieces[0]`', '`ground`'),
        ([piece({'ground': 'bas'})], '`pieces[0]`', '`ground`'),
      ];
      for (final (pieces, key, why) in cases) {
        expect(
          () => EnemyData.fromJson(bearer(pieces: pieces)),
          refusal(key, why),
          reason: '$pieces',
        );
      }
    });

    test('`when` exige une intention a l abri, `loot` le trait `sack`', () {
      for (final when in const ['sheltered', 'exposed']) {
        expect(
          () => EnemyData.fromJson(
            bearer(pieces: [piece({'when': when})], intents: const [steal, hurl]),
          ),
          refusal('`pieces[0]`', '`shelter`'),
        );
      }
      expect(
        () => EnemyData.fromJson(
          bearer(
            pieces: [
              piece(),
              piece({
                'loot': {'from': 1},
              }),
            ],
            intents: const [plain],
            sack: null,
          ),
        ),
        refusal('`pieces[1]`', '`sack`'),
      );
    });
  });

  group('les pieces montrees (M72)', () {
    test('la phase, l abri et l or se cumulent, dans l ordre de la liste', () {
      final data = EnemyData.fromJson(bearer(pieces: [
        piece({'path': 'socle'}),
        piece({
          'path': 'fermee',
          'phases': [0],
          'when': 'sheltered',
        }),
        piece({
          'path': 'ouverte',
          'phases': [0],
          'when': 'exposed',
        }),
        piece({
          'path': 'brisee',
          'phases': [1],
        }),
        piece({
          'path': 'vide',
          'phases': [0],
          'loot': {'below': 10},
        }),
        piece({
          'path': 'vide',
          'phases': [1],
          'loot': {'from': 1, 'below': 10},
        }),
        piece({
          'path': 'moitie',
          'loot': {'from': 10, 'below': 30},
        }),
        piece({
          'path': 'plein',
          'loot': {'from': 30},
        }),
      ]));
      List<String> shown({
        int phase = 0,
        int step = 0,
        int loot = 0,
        bool away = false,
      }) =>
          [
            for (final p in PieceRules.shown(
              instanceOf(data, phase: phase, step: step, loot: loot),
              sackAway: away,
            ))
              p.path,
          ];

      expect(shown(), ['socle', 'ouverte', 'vide']);
      expect(shown(step: 1, loot: 9), ['socle', 'fermee', 'vide']);
      expect(shown(loot: 10), ['socle', 'ouverte', 'moitie']);
      expect(shown(loot: 29), ['socle', 'ouverte', 'moitie']);
      expect(shown(loot: 30), ['socle', 'ouverte', 'plein']);
      // Plus de sac juste après un lancer ; il revient à la première pièce.
      expect(shown(phase: 1), ['socle', 'brisee']);
      expect(shown(phase: 1, loot: 1), ['socle', 'brisee', 'vide']);
      expect(shown(phase: 1, loot: 40), ['socle', 'brisee', 'plein']);
      // En vol, le sac n'est plus dans ses mains.
      expect(shown(phase: 1, loot: 40, away: true), ['socle', 'brisee']);
    });

    test('seule tombe la piece que la phase neuve ote, si son image ne reste '
        'pas', () {
      final data = EnemyData.fromJson(bearer(pieces: [
        piece({
          'path': 'anneau',
          'phases': [0],
        }),
        piece({
          'path': 'sac',
          'phases': [0],
        }),
        piece({
          'path': 'sac',
          'phases': [1],
        }),
        piece({'path': 'ouverte', 'when': 'exposed'}),
      ]));
      final [ring, held, _, open] = data.pieces;
      final before = PieceRules.shown(instanceOf(data));
      expect(before, [ring, held, open]);

      final passed = PieceRules.shown(instanceOf(data, phase: 1));
      expect(PieceRules.falling(before, passed, phase: 1), [ring]);
      final sheltered = PieceRules.shown(instanceOf(data, step: 1));
      expect(PieceRules.falling(before, sheltered, phase: 0), isEmpty);
    });
  });

  group('les images du sac', () {
    test('se lisent et se reecrivent, ensemble ou aucune', () {
      const json = {'type': 'sack', ...images};
      final sack = EnemyTrait.fromJson(json) as SackTrait;
      expect(sack.images, (thrownPath: 'lance.png', burstPath: 'creve.png'));
      expect(sack.toJson(), json);
      final bare = EnemyTrait.fromJson(const {'type': 'sack'}) as SackTrait;
      expect(bare.images, isNull);
      expect(bare.toJson(), {'type': 'sack'});

      for (final faulty in const [
        {'thrownPath': 'lance.png'},
        {'burstPath': 'creve.png'},
        {'thrownPath': '', 'burstPath': 'creve.png'},
        {'thrownPath': 'lance.png', 'burstPath': 3},
      ]) {
        expect(
          () => EnemyData.fromJson(bearer(sack: {'type': 'sack', ...faulty})),
          refusal('`thrownPath`', '`burstPath`'),
          reason: '$faulty',
        );
      }
    });

    test('sont refusees sur un autre trait', () {
      expect(
        () => EnemyTrait.fromJson(
          const {'type': 'dodge', 'chance': 20, ...images},
        ),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            allOf(contains('`thrownPath`'), contains('`sack`')),
          ),
        ),
      );
    });
  });

  test('le sac se lance s il a de l or et ses deux images ; sinon, un coup '
      'ordinaire (M72)', () {
    EnemyActionCue? cue({
      int step = 2,
      int loot = 10,
      Map<String, dynamic> sack = const {'type': 'sack', ...images},
    }) =>
        EnemyActionCue.of(instanceOf(
          EnemyData.fromJson(bearer(sack: sack)),
          step: step,
          loot: loot,
        ));
    expect(cue(), EnemyActionCue.hurlSack);
    expect(cue(loot: 0), EnemyActionCue.strike);
    expect(cue(step: 0), EnemyActionCue.strike);
    expect(cue(sack: const {'type': 'sack'}), EnemyActionCue.strike);
  });

  test('le registre precharge les pieces et les images du sac, et mesure '
      'celles qui se touchent ou se lancent', () {
    final registry = GameDataRegistry(
      cards: const [],
      relics: const [],
      events: const [],
      passives: const [],
      forgeUpgrades: const [],
      heroes: const [],
      enemies: [
        EnemyData.fromJson(bearer(pieces: [
          piece({'path': 'puits.png'}),
          piece({'path': 'cage.png', 'layer': 'front'}),
          piece({
            'path': 'sac.png',
            'loot': {'from': 1},
          }),
        ])),
      ],
    );
    expect(
      registry.imagesToPreload,
      unorderedEquals([
        'porteur.png',
        'porteur_shadow.png',
        'puits.png',
        'cage.png',
        'sac.png',
        'lance.png',
        'creve.png',
      ]),
    );
    expect(
      registry.creatureSprites,
      unorderedEquals(['porteur.png', 'cage.png', 'sac.png']),
    );
  });
}
