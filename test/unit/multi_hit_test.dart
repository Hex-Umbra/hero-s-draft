import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/deck_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/services/effect_resolver.dart';
import 'package:roguelike_card_game/game/services/effects/effect_strategy.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/charge_track.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/models/status_effect.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

import 'shipped_data.dart';

/// Refuse un chargement en nommant [key] (spec P-44 lot 1, §3.1).
Matcher _refuses(String key) => throwsA(
      isA<FormatException>().having((e) => e.message, 'message', contains(key)),
    );

CardData _card(List<CardEffect> effects, {CardRarity rarity = CardRarity.common}) =>
    CardData(
      id: 'test',
      cost: 1,
      type: CardType.attack,
      rarity: rarity,
      target: CardTarget.singleEnemy,
      effects: effects,
    );

void main() {
  group('chargement', () {
    test('hits absent vaut 1, mightRatio absent vaut 0 (B236)', () {
      final effect = CardEffect.fromJson({'type': 'damage', 'value': 3});
      expect(effect.hits, 1);
      expect(effect.mightRatio, 0.0);
      expect(effect.scaleWith, isNull);
    });

    test('hits sous 1 ou non entier est refuse, nomme', () {
      for (final hits in [0, 1.5]) {
        expect(
          () => CardEffect.fromJson(
              {'type': 'damage', 'value': 3, 'hits': hits}),
          _refuses('hits'),
        );
      }
    });

    test('mightRatio hors de [0, 1] est refuse, nomme (B236)', () {
      for (final ratio in [-0.5, 1.5, '1']) {
        expect(
          () => CardEffect.fromJson(
              {'type': 'damage', 'value': 3, 'mightRatio': ratio}),
          _refuses('mightRatio'),
        );
      }
      for (final ratio in [0, 1, 0.5]) {
        expect(
          CardEffect.fromJson(
              {'type': 'damage', 'value': 3, 'mightRatio': ratio}).mightRatio,
          ratio.toDouble(),
        );
      }
    });

    test(
        'hits n est permis que sur damage, mightRatio sur damage et '
        'apply_status (B236)', () {
      expect(
        () => CardEffect.fromJson({'type': 'armor', 'value': 2, 'hits': 2}),
        _refuses('hits'),
      );
      expect(
        () => CardEffect.fromJson(
            {'type': 'heal', 'value': 2, 'mightRatio': 0.5}),
        _refuses('mightRatio'),
      );
      expect(
        () => CardEffect.fromJson({
          'type': 'apply_status',
          'statusId': 'burn',
          'value': 1,
          'duration': 1,
          'hits': 2,
        }),
        _refuses('hits'),
      );
      final status = CardEffect.fromJson({
        'type': 'apply_status',
        'statusId': 'burn',
        'value': 1,
        'duration': 1,
        'mightRatio': 0.5,
      });
      expect(status.mightRatio, 0.5);
      expect(status.mightShare(7), 3);
    });

    test(
        'toJson n ecrit hits et mightRatio que hors de leur defaut ; '
        'l aller-retour les garde', () {
      final plain = CardEffect.fromJson({'type': 'damage', 'value': 3});
      expect(plain.toJson().containsKey('hits'), isFalse);
      expect(plain.toJson().containsKey('mightRatio'), isFalse);

      final multi = CardEffect.fromJson(
          {'type': 'damage', 'value': 3, 'hits': 3, 'mightRatio': 0.5});
      final back = CardEffect.fromJson(multi.toJson());
      expect(back.value, 3);
      expect(back.hits, 3);
      expect(back.mightRatio, 0.5);
    });
  });

  group('la vue jouee', () {
    setUp(() => shippedRuneRegistry(const ['sharp']));

    test(
        'une carte epique garde ses coups, son mightRatio et son scaleWith '
        'par card.effective', () {
      final card = CardInstance(
        data: _card(
          const [
            CardEffect(type: 'damage', value: 3, hits: 3, mightRatio: 0.5),
            CardEffect(
              type: 'armor',
              value: 2,
              scaleWith:
                  ScaleWith(source: ScaleSource.armor, ratio: 0.2),
            ),
          ],
          rarity: CardRarity.epic,
        ),
      );
      final effects = card.effective.effects;
      expect(effects[0].value, 6);
      expect(effects[0].hits, 3);
      expect(effects[0].mightRatio, 0.5);
      expect(effects[1].value, 5);
      expect(effects[1].scaleWith!.source, ScaleSource.armor);
      expect(effects[1].scaleWith!.ratio, 0.2);
    });

    test('A14 : Tranchant 1 sur 3 x 3 donne +1 par coup', () {
      final card = CardInstance(
        data: _card(const [
          CardEffect(type: 'damage', value: 3, hits: 3, mightRatio: 0.5),
        ]),
        forgeUpgrades: const ['sharp:1'],
      );
      final effect = card.effective.effects.single;
      expect(effect.value, 4);
      expect(effect.hits, 3);
    });

    test('A14 : Tranchant 5 sur 3 x 3 donne +3 par coup, pas +5', () {
      final card = CardInstance(
        data: _card(const [
          CardEffect(type: 'damage', value: 3, hits: 3, mightRatio: 0.5),
        ]),
        forgeUpgrades: const ['sharp:5'],
      );
      expect(card.effective.effects.single.value, 6);
    });
  });

  group('resolution', () {
    TestWidgetsFlutterBinding.ensureInitialized();

    late GameDataRegistry registry;
    late ProviderContainer container;
    late RunController run;
    late CombatController combat;
    late DeckNotifier deck;
    late String enemyId;

    // `setUpAll` : `GameDataRegistry` ecrit un singleton statique.
    setUpAll(() async {
      registry = await loadGameDataRegistry(rootBundle);
    });

    EnemyInstance foe({
      int pv = 100,
      int armor = 0,
      List<StatusEffect> statuses = const [],
    }) =>
        EnemyInstance(
          data: registry.enemies.first,
          stats: EntityStats(
            maxPv: 100,
            currentPv: pv,
            armure: armor,
            might: 0,
            statuses: statuses,
          ),
        );

    void fight(List<EnemyInstance> enemies) {
      enemyId = enemies.first.id;
      combat.state = CombatState(
        enemies: enemies,
        selectedEnemyId: enemyId,
        turnPhase: TurnPhase.player,
      );
    }

    StatusEffect status(String id, int value) => StatusEffect(
          id: id,
          name: id,
          type: id == 'shock' ? StatusType.debuff : StatusType.buff,
          value: value,
          duration: 2,
        );

    setUp(() {
      container = ProviderContainer(overrides: [shippedChargeOverride()]);
      run = container.read(runProvider.notifier);
      combat = container.read(combatProvider.notifier);
      deck = container.read(deckProvider.notifier);
      // Le Mage oriente sa Puissance vers les Competences.
      run.startNewRun(registry.heroes.singleWhere((h) => h.id == 'mage'));
      fight([foe()]);
    });

    tearDown(() => container.dispose());

    EntityStats hero() => run.currentState.heroStats;
    EntityStats enemy([int index = 0]) =>
        combat.currentState.enemies[index].stats;

    void setHero(EntityStats Function(EntityStats) change) => run.updateState(
        run.currentState.copyWith(heroStats: change(hero())));

    void playCard(CardData data, {List<String> runes = const []}) {
      setHero((h) => h.copyWith(currentMana: 9));
      final played = EffectResolver.resolveCard(
        CardInstance(data: data, forgeUpgrades: runes),
        run,
        deck,
        combat,
        enemyId,
        container.read(effectRegistryProvider),
      );
      expect(played, isTrue);
    }

    void play(
      List<CardEffect> effects, {
      CardTarget target = CardTarget.singleEnemy,
      List<String> runes = const [],
    }) =>
        playCard(
          CardData(
            id: 'test',
            cost: 1,
            type: CardType.skill,
            rarity: CardRarity.common,
            target: target,
            effects: effects,
          ),
          runes: runes,
        );

    void playShipped(String id, {List<String> runes = const []}) =>
        playCard(registry.cards.singleWhere((c) => c.id == id), runes: runes);

    const volley = CardEffect(
      type: 'damage',
      value: 3,
      hits: 3,
      mightRatio: 0.5,
    );

    test('la Puissance par coup vaut floor(bonus x mightRatio)', () {
      setHero((h) => h.copyWith(might: 0, statuses: [status('might', 3)]));
      play([volley]);
      expect(enemy().currentPv, 100 - 3 * (3 + 1));
    });

    test('l Electrocution compte a chaque coup', () {
      setHero((h) => h.copyWith(might: 0));
      fight([foe(statuses: [status('shock', 2)])]);
      play([volley]);
      expect(enemy().currentPv, 100 - 15);
    });

    test('Rafale d etincelles : 12 sur un ennemi neuf, 27 sur un ennemi a 2 '
        'points', () {
      setHero((h) => h.copyWith(might: 0));
      playShipped('spark_barrage');
      expect(enemy().currentPv, 100 - 12);

      final shock = container.read(chargeCatalogProvider)['shock']!;
      fight([
        EnemyInstance(
          data: registry.enemies.first,
          stats: ChargeRules.pose(
            EntityStats(maxPv: 100, currentPv: 100, armure: 0, might: 0),
            shock,
            2,
            ChargeBearer.enemy,
          ),
        ),
      ]);
      playShipped('spark_barrage');
      // La Foudre posee d'abord la charge : 3 points, +2 par point a chaque coup.
      expect(enemy().currentPv, 100 - 27);
      expect(enemy().charges['shock']!.state, ChargeState.brokenActive);
    });

    test('Rafale d etincelles note trois coups : +1 sur un ennemi neuf, +6 sur '
        'un ennemi a 2 points', () {
      setHero((h) => h.copyWith(might: 0));
      playShipped('spark_barrage');
      expect(enemy().chargeHits, List.filled(3, const ChargeHit(1)));

      final shock = container.read(chargeCatalogProvider)['shock']!;
      fight([
        EnemyInstance(
          data: registry.enemies.first,
          stats: ChargeRules.pose(
            EntityStats(maxPv: 100, currentPv: 100, armure: 0, might: 0),
            shock,
            2,
            ChargeBearer.enemy,
          ),
        ),
      ]);
      playShipped('spark_barrage');
      expect(enemy().chargeHits, List.filled(3, const ChargeHit(6)));
    });

    test('Coup de Tonnerre frappe avant de poser : aucun coup note', () {
      setHero((h) => h.copyWith(might: 0));
      playShipped('thunder_clap');
      expect(enemy().chargeHits, isEmpty);
      expect(ChargeRules.points(enemy(), 'shock'), 1);
    });

    test('Ricochant : chaque cible eclaboussee note son propre bonus', () {
      setHero((h) => h.copyWith(might: 0));
      fight([foe(), foe(statuses: [status('shock', 2)]), foe()]);
      playShipped('strike_basic', runes: const ['splash:1']);
      expect(enemy(1).chargeHits, [const ChargeHit(2)]);
      expect(enemy(0).chargeHits, isEmpty);
      expect(enemy(2).chargeHits, isEmpty);
    });

    test('le critique se tire a chaque coup', () {
      setHero((h) => h.copyWith(might: 0));
      play([volley], runes: const ['precise:20']);
      expect(enemy().currentPv, 100 - 3 * 5);
    });

    test('une cible unique morte perd les coups restants', () {
      setHero((h) => h.copyWith(
            might: 0,
            maxPv: 100,
            currentPv: 50,
            statuses: [status('lifesteal', 99)],
          ));
      fight([foe(pv: 5)]);
      play([volley]);
      expect(enemy().currentPv, 0);
      expect(hero().currentPv, 56);
    });

    test('allEnemies : chaque coup frappe chaque ennemi vivant, jamais un mort',
        () {
      setHero((h) => h.copyWith(
            might: 0,
            maxPv: 100,
            currentPv: 50,
            statuses: [status('lifesteal', 99)],
          ));
      fight([foe(), foe(pv: 0)]);
      play(
        [const CardEffect(type: 'damage', value: 3, hits: 2, mightRatio: 0.5)],
        target: CardTarget.allEnemies,
      );
      expect(enemy(0).currentPv, 100 - 6);
      expect(enemy(1).currentPv, 0);
      expect(hero().currentPv, 56);
    });

    test('Rafale d etincelles et Ricochant : chaque coup eclabousse', () {
      setHero((h) => h.copyWith(might: 0));
      fight([foe(), foe(), foe()]);
      playShipped('spark_barrage', runes: const ['splash:1']);
      // L'Electrocution est posee d'abord : 3 + 1 par coup sur la cible, et
      // 1 par coup (le plancher) sur chacun des deux autres.
      expect(enemy(0).currentPv, 88);
      expect(enemy(1).currentPv, 97);
      expect(enemy(2).currentPv, 97);
    });

    test('allEnemies : un ennemi mort au premier coup ne recoit pas le second',
        () {
      setHero((h) => h.copyWith(
            might: 0,
            maxPv: 100,
            currentPv: 50,
            statuses: [status('lifesteal', 99)],
          ));
      fight([foe(), foe(pv: 2)]);
      play(
        [const CardEffect(type: 'damage', value: 3, hits: 2, mightRatio: 0.5)],
        target: CardTarget.allEnemies,
      );
      expect((enemy(0).currentPv, enemy(1).currentPv), (94, 0));
      // Trois coups comptes, pas quatre.
      expect(hero().currentPv, 59);
    });

    test('Rafale d etincelles : l Armure de la cible absorbe coup apres coup',
        () {
      setHero((h) => h.copyWith(might: 0));
      fight([foe(armor: 5)]);
      playShipped('spark_barrage');
      // Chaque coup vaut 4 (3 + l'Electrocution posee d'abord) : le premier
      // laisse 1 Armure, le deuxieme la prend puis 3 PV, le troisieme 4 PV.
      expect((enemy().currentPv, enemy().armure), (93, 0));
    });
  });
}
