import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/deck_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/services/damage_pipeline.dart';
import 'package:roguelike_card_game/game/services/effect_resolver.dart';
import 'package:roguelike_card_game/game/services/effects/effect_strategy.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/game/systems/enemy_trait_rules.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/charge_track.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/hero_skills_link.dart';
import 'package:roguelike_card_game/models/data/passive_data.dart';
import 'package:roguelike_card_game/models/data/relic_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

import 'enemy_phase_helper.dart';
import 'intent_fixtures.dart';
import 'scripted_random.dart';
import 'shipped_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final riposte = RiposteTrait(50, [
    EnemyEffect(
      CardEffect(type: 'apply_status', value: 1, statusId: 'freeze'),
      EnemyEffectTarget.hero,
    ),
  ]);

  EnemyInstance carrier(List<EnemyTrait> traits) => EnemyInstance(
        data: EnemyData(
          id: 'kobold_eclaireur',
          maxHp: 12,
          baseDamage: 3,
          spritePath: '',
          intents: [attackIntent(3)],
          traits: traits,
        ),
        stats: EntityStats(maxPv: 12, currentPv: 12, armure: 0, might: 3),
      );

  group('Les regles des traits', () {
    test('dodgeChance : 0 sans esquive, sa chance sinon ; riposteOf', () {
      final bare = carrier(const []);
      expect(EnemyTraitRules.dodgeChance(bare), 0);
      expect(EnemyTraitRules.riposteOf(bare), isNull);

      expect(
        EnemyTraitRules.dodgeChance(carrier(const [DodgeTrait(20)])),
        20,
      );
      expect(EnemyTraitRules.riposteOf(carrier([riposte])), same(riposte));
      expect(EnemyTraitRules.dodgeChance(carrier([riposte])), 0);
    });

    test('le rang : champion, puis elite a un noeud d elite ou de boss, '
        'sinon normal ; l esquive se lit a ce rang', () {
      const table = TraitChance(normal: 10, elite: 20, champion: 33);
      final base = carrier(const [DodgeTrait.ranked(table)]);
      final elite = base.copyWith(isElite: true);
      final boss = base.copyWith(isBoss: true);
      final champion = elite.copyWith(isChampion: true);

      expect(base.rank, EnemyRank.normal);
      expect(elite.rank, EnemyRank.elite);
      expect(boss.rank, EnemyRank.elite);
      expect(champion.rank, EnemyRank.champion);

      expect(EnemyTraitRules.dodgeChance(base), 10);
      expect(EnemyTraitRules.dodgeChance(elite), 20);
      expect(EnemyTraitRules.dodgeChance(boss), 20);
      expect(EnemyTraitRules.dodgeChance(champion), 33);
    });

    test('dodges : rien sous 1 % sans tirer, le jet compare sa chance', () {
      expect(
        DamagePipeline.dodges(0, random: ScriptedRandom(const [])),
        isFalse,
      );
      expect(DamagePipeline.dodges(100), isTrue);
      expect(DamagePipeline.dodges(20, random: ScriptedRandom([19])), isTrue);
      expect(DamagePipeline.dodges(20, random: ScriptedRandom([20])), isFalse);
    });
  });

  late GameDataRegistry registry;
  late ProviderContainer container;
  late RunController run;
  late CombatController combat;
  late DeckNotifier deck;

  setUpAll(() async => registry = await loadGameDataRegistry(rootBundle));
  setUp(() {
    container = ProviderContainer(overrides: [shippedChargeOverride()]);
    run = container.read(runProvider.notifier);
    combat = container.read(combatProvider.notifier);
    deck = container.read(deckProvider.notifier);
    // Le Paladin : ni Puissance ni critique au depart, les chiffres sont nets.
    run.startNewRun(registry.heroes.singleWhere((h) => h.id == 'paladin'));
  });
  tearDown(() => container.dispose());

  EnemyEffect posed(String id, int value, {int? duration}) => EnemyEffect(
        CardEffect(
            type: 'apply_status', value: value, statusId: id, duration: duration),
        EnemyEffectTarget.hero,
      );
  const dodger = DodgeTrait(100);
  final freezer = RiposteTrait(100, [posed('freeze', 1)]);

  EnemyInstance foe(String id,
          {List<EnemyTrait> traits = const [], int pv = 100, int armor = 0}) =>
      EnemyInstance(
        id: id,
        data: EnemyData(
            id: id, maxHp: 100, baseDamage: 1, spritePath: '', traits: traits),
        stats: EntityStats(maxPv: 100, currentPv: pv, armure: armor, might: 0),
      );

  void fight(List<EnemyInstance> enemies) => combat.state = CombatState(
        enemies: enemies,
        selectedEnemyId: enemies.first.id,
        turnPhase: TurnPhase.player,
      );

  CardInstance strike({
    int value = 5,
    int hits = 1,
    CardTarget target = CardTarget.singleEnemy,
    List<CardEffect> then = const [],
    List<String> runes = const [],
  }) =>
      CardInstance(
        data: CardData(
          id: 'test',
          cost: 0,
          type: CardType.attack,
          rarity: CardRarity.common,
          target: target,
          effects: [CardEffect(type: 'damage', value: value, hits: hits), ...then],
        ),
        forgeUpgrades: runes,
      );

  /// Joue [card] sur la sélection ; rend les ennemis entièrement manqués.
  Set<String> play(CardInstance card, {Random? random}) {
    final dodged = <String>{};
    expect(
      EffectResolver.resolveCard(card, run, deck, combat,
          combat.currentState.selectedEnemyId,
          container.read(effectRegistryProvider),
          random: random, dodgedEnemyIds: dodged),
      isTrue,
    );
    return dodged;
  }

  EnemyInstance byId(String id) =>
      combat.currentState.enemies.singleWhere((e) => e.id == id);
  EntityStats hero() => run.currentState.heroStats;
  int freezeOnHero() => ChargeRules.points(hero(), 'freeze');

  // Les aides des tests ci-dessous.
  ChargeData charge(String id) => shippedChargeCatalog()[id]!;
  EnemyInstance withStats(
          EnemyInstance enemy, EntityStats Function(EntityStats) change) =>
      enemy.copyWith(stats: change(enemy.stats));
  EnemyInstance frozen(EnemyInstance enemy) => withStats(enemy,
      (s) => ChargeRules.pose(s, charge('freeze'), 3, ChargeBearer.enemy));
  CardEffect poison(int value, int duration) => CardEffect(
      type: 'apply_status', value: value, statusId: 'poison', duration: duration);
  Iterable<int> poisonOn(EntityStats stats) =>
      stats.statuses.where((s) => s.id == 'poison').map((s) => s.value);
  int dodges(String id) =>
      byId(id).stats.traitLog.where((k) => k == TraitKind.dodge).length;
  int ripostes(String id) =>
      byId(id).stats.traitLog.where((k) => k == TraitKind.riposte).length;
  void clearHero() => run.updateHeroStats(
      (s) => s.copyWith(statuses: const [], charges: const {}));

  const mage = HeroData(
    id: 'mage',
    classCard: 'mage.png',
    maxHp: 60,
    maxMana: 3,
  );
  PassiveData mageMark() => const PassiveData(
        id: 'mage_mark',
        trigger: RelicTrigger.onDamagingCardPlayed,
        effectType: 'mage_mark',
        value: 1,
        duration: 2,
      );

  /// Un héros `paladin` avec ses vraies signatures, la Marque du Mage pour
  /// passif, et [enemy] pour seul ennemi, que personne ne cible encore.
  void startSignatures(EnemyInstance enemy) {
    run.startNewRun(
      const HeroData(
          id: 'paladin', classCard: 'paladin.png', maxHp: 100, maxMana: 3),
      mageMark(),
      registry.heroes
          .singleWhere((h) => h.id == 'paladin')
          .getSignatures(registry),
    );
    combat.updateState(CombatState(
      enemies: [enemy],
      turnPhase: TurnPhase.player,
    ));
  }

  bool playSmite(String enemyId) => combat.playSignature(
        run.currentState.signatures.singleWhere((s) => s.data.id == 'smite'),
        enemyId: enemyId,
      );

  group('L esquive dans le coup du heros', () {
    test('a 100 % : rien n est ecrit que le journal — ni degats, ni noteHit, '
        'ni critique', () {
      fight([
        withStats(foe('d', traits: [dodger]),
            (s) => ChargeRules.pose(s, charge('shock'), 3, ChargeBearer.enemy)),
      ]);
      run.updateHeroStats((s) => s.copyWith(critChance: 100));

      play(strike());

      final stats = byId('d').stats;
      expect(stats.currentPv, 100);
      expect(stats.chargeHits, isEmpty);
      expect(stats.lastActionWasCrit, isFalse);
      expect(stats.traitLog, [TraitKind.dodge]);
    });

    test('un jet par coup : trois coups, trois jets', () {
      fight([foe('d', traits: [dodger])]);
      play(strike(hits: 3));
      expect(byId('d').stats.traitLog,
          [TraitKind.dodge, TraitKind.dodge, TraitKind.dodge]);

      fight([foe('d', traits: const [DodgeTrait(50)])]);
      play(strike(hits: 3), random: ScriptedRandom([0, 99, 0]));
      expect(dodges('d'), 2);
      expect(byId('d').stats.currentPv, 95);
    });

    test('une carte sur tous les ennemis : un jet par cible', () {
      fight([
        foe('a', traits: [dodger]),
        foe('b', traits: [dodger]),
        foe('c'),
      ]);
      play(strike(target: CardTarget.allEnemies));
      expect(byId('a').stats.currentPv, 100);
      expect(byId('b').stats.currentPv, 100);
      expect(byId('c').stats.currentPv, 95);
      expect(byId('a').stats.traitLog, [TraitKind.dodge]);
      expect(byId('b').stats.traitLog, [TraitKind.dodge]);
    });

    test('a 0 %, le jeu d aujourd hui, aucun jet tire', () {
      fight([foe('d', traits: const [DodgeTrait(0)])]);
      play(strike(), random: ScriptedRandom(const []));
      expect(byId('d').stats.currentPv, 95);
      expect(byId('d').stats.traitLog, isEmpty);
    });

    test('le Poison et le Feu deja poses touchent l esquiveur', () {
      fight([
        withStats(
          foe('d', traits: [dodger]),
          (s) => ChargeRules.pose(
            s.addStatus(EffectResolver.createStatus('poison', 3, 2)!),
            charge('burn'),
            2,
            ChargeBearer.enemy,
          ),
        ),
      ]);
      runEnemyPhaseStart(combat);
      // Le Poison seul en laisserait 97.
      expect(byId('d').stats.currentPv, lessThan(97));
      expect(byId('d').stats.traitLog, isEmpty);
    });

    test('un esquiveur gele esquive (B144)', () {
      fight([frozen(foe('d', traits: [dodger]))]);
      expect(byId('d').skipsAction, isTrue);
      play(strike());
      expect(byId('d').stats.currentPv, 100);
      expect(byId('d').stats.traitLog, [TraitKind.dodge]);
    });

    test('B138 : degats puis Poison ne posent rien sur l esquiveur, la rune '
        'posee avant se pose', () {
      fight([foe('d', traits: [dodger])]);
      play(strike(
        then: [
          poison(2, 3),
          CardEffect(type: 'apply_status', value: 2, statusId: 'burn'),
        ],
        runes: ['freezing:1'],
      ));
      final stats = byId('d').stats;
      expect(poisonOn(stats), isEmpty);
      expect(ChargeRules.points(stats, 'burn'), 0);
      expect(ChargeRules.points(stats, 'freeze'), greaterThan(0));
    });

    test('B138 : ce qui precede tout coup se pose ; l echo ouvre un registre '
        'neuf', () {
      CardInstance poisonFirst({List<String> runes = const []}) =>
          CardInstance(
            data: CardData(
              id: 'test',
              cost: 0,
              type: CardType.attack,
              rarity: CardRarity.common,
              target: CardTarget.singleEnemy,
              effects: [
                poison(2, 3),
                CardEffect(type: 'damage', value: 5),
              ],
            ),
            forgeUpgrades: runes,
          );

      fight([foe('d', traits: [dodger])]);
      play(poisonFirst());
      expect(poisonOn(byId('d').stats), [2]);
      expect(byId('d').stats.currentPv, 100);

      fight([foe('d', traits: [dodger])]);
      play(poisonFirst(runes: ['echo:7']), random: ScriptedRandom([0]));
      // Un registre partage rendrait 2 : la seconde resolution ne lit pas le
      // coup manque de la premiere.
      expect(poisonOn(byId('d').stats), [4]);
    });

    test('B138 : un coup qui porte sur trois laisse poser la suite', () {
      fight([foe('d', traits: const [DodgeTrait(50)])]);
      play(strike(hits: 3, then: [poison(2, 3)]),
          random: ScriptedRandom([0, 0, 99]));
      expect(poisonOn(byId('d').stats), [2]);
    });

    test('B138 : une carte sur tous ne pose rien sur l esquiveur, tout sur les '
        'autres', () {
      fight([foe('d', traits: [dodger]), foe('o')]);
      play(strike(target: CardTarget.allEnemies, then: [poison(2, 3)]));
      expect(poisonOn(byId('d').stats), isEmpty);
      expect(poisonOn(byId('o').stats), [2]);
    });

    test('B145 : un coup esquive ne ricoche pas', () {
      fight([foe('d', traits: [dodger]), foe('o')]);
      play(strike(runes: ['splash:1']));
      expect(byId('o').stats.currentPv, 100);
    });

    test('B145 : une eclaboussure sur un esquiveur a son propre jet', () {
      fight([foe('t'), foe('d', traits: [dodger])]);
      play(strike(runes: ['splash:1']));
      expect(byId('t').stats.currentPv, 95);
      expect(byId('d').stats.currentPv, 100);
      expect(byId('d').stats.traitLog, [TraitKind.dodge]);
    });

    test('B145 : sur deux coups, celui qui porte eclabousse', () {
      fight([foe('t', traits: const [DodgeTrait(50)]), foe('o')]);
      play(strike(hits: 2, runes: ['splash:1']),
          random: ScriptedRandom([0, 99]));
      expect(byId('t').stats.currentPv, 95);
      // L'eclaboussure : 25 % de 5, au plancher de 1, une seule fois.
      expect(byId('o').stats.currentPv, 99);
    });

    test('B143 : la Marque ne se pose pas sur l ennemi entierement manque, son '
        'compteur reste', () {
      run.startNewRun(mage, mageMark());
      fight([foe('d', traits: [dodger]), foe('o')]);

      combat.applyPlayerCardPlay(strike());
      expect(byId('d').stats.statuses.where((s) => s.id == 'vulnerable'),
          isEmpty);

      combat.selectEnemy('o');
      combat.applyPlayerCardPlay(strike());
      expect(
        byId('o')
            .stats
            .statuses
            .where((s) => s.id == 'vulnerable')
            .map((s) => s.value),
        [1],
      );
    });

    test('B143 par l echo : manque puis touche, l ennemi n est pas un manque',
        () {
      fight([foe('d', traits: const [DodgeTrait(50)])]);
      // Esquive, echo, porte.
      expect(play(strike(runes: ['echo:7']), random: ScriptedRandom([0, 0, 99])),
          isEmpty);

      fight([foe('d', traits: const [DodgeTrait(50)])]);
      // Porte, echo, esquive : un collecteur qui ne lirait que la derniere
      // resolution rendrait {d}.
      expect(play(strike(runes: ['echo:7']), random: ScriptedRandom([99, 0, 0])),
          isEmpty);

      fight([foe('d', traits: const [DodgeTrait(50)])]);
      expect(play(strike(runes: ['echo:7']), random: ScriptedRandom([0, 0, 0])),
          {'d'});
    });

    test('B143 par une signature : playSignature suit le meme chemin', () {
      startSignatures(foe('d', traits: [dodger]));
      expect(playSmite('d'), isTrue);
      expect(byId('d').stats.currentPv, 100);
      expect(byId('d').stats.statuses.where((s) => s.id == 'vulnerable'),
          isEmpty);
    });
  });

  group('La riposte dans le coup du heros', () {
    test('a 100 % : la charge sur le heros, une entree riposte, le coup ecrit',
        () {
      fight([foe('p', traits: [freezer])]);
      play(strike());
      expect(byId('p').stats.currentPv, 95);
      expect(byId('p').stats.traitLog, [TraitKind.riposte]);
      expect(freezeOnHero(), 1);
    });

    test('un jet par coup', () {
      fight([foe('p', traits: [freezer])]);
      play(strike(hits: 3));
      expect(freezeOnHero(), 3);
      expect(ripostes('p'), 3);

      clearHero();
      fight([
        foe('p', traits: [
          RiposteTrait(50, [posed('freeze', 1)]),
        ]),
      ]);
      play(strike(hits: 3), random: ScriptedRandom([0, 99, 0]));
      expect(freezeOnHero(), 2);
    });

    test('d une signature', () {
      startSignatures(foe('p', traits: [freezer]));
      expect(playSmite('p'), isTrue);
      expect(freezeOnHero(), 1);
    });

    test('sur tous les ennemis : chaque porteur frappe riposte', () {
      fight([foe('a', traits: [freezer]), foe('b', traits: [freezer])]);
      play(strike(target: CardTarget.allEnemies));
      expect(freezeOnHero(), 2);
    });

    test('un porteur tue par le coup ne riposte pas, encore present a 0 PV',
        () {
      fight([foe('p', traits: [freezer], pv: 1)]);
      play(strike());
      expect(byId('p').stats.currentPv, 0);
      expect(byId('p').stats.traitLog, isEmpty);
      expect(freezeOnHero(), 0);
    });

    test('un coup esquive ne riposte pas', () {
      fight([foe('p', traits: [dodger, freezer])]);
      play(strike());
      expect(byId('p').stats.traitLog, [TraitKind.dodge]);
      expect(freezeOnHero(), 0);
    });

    test('un coup de 0 ne riposte pas', () {
      fight([foe('p', traits: [freezer])]);
      play(strike(value: 0));
      expect(byId('p').stats.traitLog, isEmpty);
      expect(freezeOnHero(), 0);
    });

    test('absorbe par l Armure, elle part', () {
      fight([foe('p', traits: [freezer], armor: 50)]);
      play(strike());
      expect(byId('p').stats.currentPv, 100);
      expect(freezeOnHero(), 1);
    });

    test('le heros gele par riposte : en attente, la suite du tour pleine', () {
      run.updateHeroStats(
          (s) => ChargeRules.pose(s, charge('freeze'), 4, ChargeBearer.hero));
      fight([foe('p', traits: [freezer])]);
      play(strike(hits: 2));
      // Deux coups pleins : le Gel du heros attend son prochain tour.
      expect(byId('p').stats.currentPv, 90);
      expect(hero().charges['freeze']!.state, ChargeState.brokenPending);
      expect(ChargeRules.weakenPercent(hero()), 0);
      expect(ripostes('p'), 2);
    });

    test('un Gel deja en attente ne recoit rien, le journal note la riposte',
        () {
      run.updateHeroStats(
          (s) => ChargeRules.pose(s, charge('freeze'), 5, ChargeBearer.hero));
      final track = hero().charges['freeze']!;
      expect(track.state, ChargeState.brokenPending);
      fight([foe('p', traits: [freezer])]);
      play(strike());
      expect(hero().charges['freeze'], track);
      expect(freezeOnHero(), 0);
      expect(ripostes('p'), 1);
    });

    test('un porteur gele riposte (B144)', () {
      fight([frozen(foe('p', traits: [freezer]))]);
      expect(byId('p').skipsAction, isTrue);
      play(strike());
      expect(freezeOnHero(), 1);
    });

    test('l echo : la seconde resolution a ses propres jets', () {
      fight([foe('p', traits: [freezer])]);
      play(strike(runes: ['echo:7']));
      expect(freezeOnHero(), 2);

      clearHero();
      fight([
        foe('p', traits: [
          RiposteTrait(50, [posed('freeze', 1)]),
        ]),
      ]);
      // Riposte, echo, pas de riposte.
      play(strike(runes: ['echo:7']), random: ScriptedRandom([0, 0, 99]));
      expect(freezeOnHero(), 1);
    });

    test('le jet de la riposte lit la chance du rang de son porteur', () {
      const table = TraitChance(normal: 10, elite: 20, champion: 33);
      final normal = foe('p', traits: [
        RiposteTrait.ranked(table, [posed('freeze', 1)]),
      ]);
      // (cas, porteur, sa chance) : le tirage juste sous elle riposte, le
      // tirage qui l'atteint non.
      for (final (label, carrier, chance) in [
        ('normal', normal, 10),
        ('elite', normal.copyWith(isElite: true), 20),
        ('champion', normal.copyWith(isElite: true, isChampion: true), 33),
      ]) {
        clearHero();
        fight([carrier]);
        play(strike(), random: ScriptedRandom([chance - 1]));
        expect(freezeOnHero(), 1, reason: label);

        clearHero();
        fight([carrier]);
        play(strike(), random: ScriptedRandom([chance]));
        expect(freezeOnHero(), 0, reason: label);
      }
    });

    test('a 0 %, rien, aucun jet', () {
      fight([
        foe('p', traits: [
          RiposteTrait(0, [posed('freeze', 1)]),
        ]),
      ]);
      play(strike(), random: ScriptedRandom(const []));
      expect(freezeOnHero(), 0);
      expect(byId('p').stats.traitLog, isEmpty);
    });

    test('la Foudre d une riposte : rompue a 3 pendant le tour, remise a 0 a '
        'la fin du tour', () {
      run.updateHeroStats(
          (s) => ChargeRules.pose(s, charge('shock'), 2, ChargeBearer.hero));
      fight([
        foe('p', traits: [
          RiposteTrait(100, [posed('shock', 1)]),
        ]),
      ]);
      play(strike());
      expect(ChargeRules.points(hero(), 'shock'), 3);
      expect(hero().charges['shock']!.state, ChargeState.brokenActive);

      combat.startEnemyTurn();
      expect(ChargeRules.points(hero(), 'shock'), 0);
    });

    test('une riposte de Poison pose sa duree', () {
      fight([
        foe('p', traits: [
          RiposteTrait(100, [posed('poison', 1, duration: 3)]),
        ]),
      ]);
      play(strike());
      final entries = hero().statuses.where((s) => s.id == 'poison').toList();
      expect(entries, hasLength(1));
      expect(entries.single.value, 1);
      expect(entries.single.duration, 3);
    });
  });
}
