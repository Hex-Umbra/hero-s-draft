import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/systems/score_flow.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';
import 'package:roguelike_card_game/models/data/taken_hero.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';

import 'intent_fixtures.dart';
import 'shipped_data.dart';

/// Le déroulé de l'écran des scores (biomes, vague 7, M123, M176, M177).
const double _bookEnd = 4;

ScoreFlow _opening({bool hasPrice = true, bool still = false}) =>
    ScoreFlow.opening(bookEnd: _bookEnd, hasPrice: hasPrice).withStill(still);

ScoreFlow _written({bool hasPrice = true, bool still = false}) =>
    _opening(hasPrice: hasPrice, still: still).after(_bookEnd);

ScoreFlow _closed({bool hasPrice = true, bool still = false}) =>
    _written(hasPrice: hasPrice, still: still).pressed(ScorePress.leave);

EnemyData _boss(String id, {String? heirOf}) => EnemyData(
      id: id,
      maxHp: 50,
      baseDamage: 0,
      spritePath: 'x.png',
      boss: 'vide',
      heirOf: heirOf,
      taken: heirOf == null
          ? null
          : TakenHero(path: 'pris_$heirOf.png', threads: const []),
      intents: [attackIntent(1)],
    );

final GameDataRegistry _registry = GameDataRegistry(
  enemies: [
    _boss('premier'),
    for (final id in ['paladin', 'mage']) _boss('ancien_$id', heirOf: id),
  ],
  heroes: const [],
  cards: const [],
  events: const [],
  passives: const [],
  relics: const [],
  forgeUpgrades: const [],
  encounterRules: EncounterRulesData.fromJson(shippedEncounterRulesJson(
    loop: {
      'order': ['bois', 'tombes', 'geole', 'braises', 'fosse'],
    },
    finale: {
      'location': 'vide',
      'levelBonus': 2,
      'summitNodes': 1,
      'promotionCap': 5,
      'score': {
        'finalBoss': 1000,
        'loop': 700,
        'boss': 100,
        'elite': 25,
        'enemy': 5,
      },
    },
  )),
);

RunState _run({required String hero, String? beaten}) => RunState(
      currentLevel: 1,
      heroStats: EntityStats(maxPv: 1, currentPv: 1, armure: 0, might: 0),
      heroClassId: hero,
      finalBossClass: beaten,
    );

void main() {
  test('🔒 la suite des temps est livre, prix, suite, accueil (M123)', () {
    final stages = <ScoreStage>[];
    var flow = _opening();
    void see() {
      if (stages.isEmpty || stages.last != flow.stage) stages.add(flow.stage);
    }

    for (var i = 0; i < 400; i++) {
      see();
      flow = flow.after(0.05);
    }
    expect(stages, [ScoreStage.book], reason: 'le livre attend le joueur');

    flow = flow.pressed(ScorePress.leave);
    for (var i = 0; i < 400; i++) {
      see();
      flow = flow.after(0.05);
    }
    expect(stages, [ScoreStage.book, ScoreStage.price, ScoreStage.sequel],
        reason: 'la suite attend le joueur');

    flow = flow.pressed(ScorePress.leave);
    see();
    expect(stages.last, ScoreStage.home);
  });

  test('le premier appui sur le livre écrit tout, sans le fermer', () {
    for (final press in ScorePress.values) {
      final flow = _opening().after(1).pressed(press);

      expect(flow.stage, ScoreStage.book);
      expect(flow.seconds, _bookEnd);
    }
    expect(_written().pressed(ScorePress.anywhere).stage, ScoreStage.book);
  });

  test('un appui pendant le prix mène à la suite', () {
    for (final press in ScorePress.values) {
      for (var t = 1.0; t < ScoreFlow.priceEnd; t += 0.1) {
        final flow = _closed().after(t);

        expect(flow.stage, ScoreStage.price);
        expect(flow.pressed(press).stage, ScoreStage.sequel);
      }
    }
  });

  test('l\'accueil ne s\'ouvre qu\'une fois, quel que soit le nombre d\'appuis',
      () {
    for (final step in [0.0, 0.01, 0.3, 2.0]) {
      var flow = _opening();
      var opened = 0;
      for (var i = 0; i < 2000; i++) {
        final before = flow.stage;
        flow = flow.after(step).pressed(ScorePress.leave);
        if (flow.stage == ScoreStage.home && before != flow.stage) opened++;
      }
      expect(opened, step == 0 ? 0 : 1, reason: 'un appui toutes les $step s');
    }
  });

  test('un double appui sur le livre laisse voir le prix (M180)', () {
    for (final press in ScorePress.values) {
      expect(_closed().pressed(press).stage, ScoreStage.price);
      expect(_closed().after(0.1).pressed(press).stage, ScoreStage.price);
    }
  });

  test('un double appui sur le prix laisse voir la suite (M180)', () {
    final flow = _closed()
        .after(1)
        .pressed(ScorePress.leave)
        .after(0.1)
        .pressed(ScorePress.leave);

    expect(flow.stage, ScoreStage.sequel);
    expect(flow.after(5).pressed(ScorePress.anywhere).stage, ScoreStage.sequel);
    expect(flow.after(5).pressed(ScorePress.leave).stage, ScoreStage.home);
  });

  test('en animations réduites, le livre fermé donne la suite, immobile', () {
    expect(_opening(still: true).seconds, _bookEnd);

    final flow = _closed(still: true);
    expect(flow.stage, ScoreStage.sequel);
    expect(flow.pageOpacity, 1);
    expect(flow.pressed(ScorePress.leave).stage, ScoreStage.sequel,
        reason: 'un double appui ne la fait pas manquer (M180)');

    final read = flow.after(5);
    expect(read.isMoving, isFalse);
    expect(read.pressed(ScorePress.leave).stage, ScoreStage.home);

    expect(_closed().after(2).withStill(true).stage, ScoreStage.sequel,
        reason: 'réduites en plein prix, il s\'achève');
  });

  test('sans héritier pour la classe, le livre fermé donne la suite', () {
    final flow = _closed(hasPrice: false);

    expect(flow.stage, ScoreStage.sequel);
    expect(flow.scene.seconds, 0, reason: 'le héros reste debout, libre');
  });

  test('la suite reprend la scène où le prix l\'a laissée', () {
    final before = _closed().after(ScoreFlow.priceEnd - 0.001);
    final after = before.after(0.002);

    expect(before.stage, ScoreStage.price);
    expect(after.stage, ScoreStage.sequel);
    expect(after.scene.seconds, closeTo(before.scene.seconds, 0.01));
  });

  test('le prix montre la classe du héros de la run, pas celle du boss vaincu',
      () {
    String? taken(RunState run) =>
        ScoreFlow.nextBossOf(_registry, run)?.taken?.path;

    expect(taken(_run(hero: 'mage', beaten: 'paladin')), 'pris_mage.png');
    expect(taken(_run(hero: 'paladin')), 'pris_paladin.png');
    expect(taken(_run(hero: 'berserker', beaten: 'mage')), isNull,
        reason: 'une classe sans héritier n\'a pas de prix');
  });
}
