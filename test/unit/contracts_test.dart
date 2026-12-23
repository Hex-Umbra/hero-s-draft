import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/deck_controller.dart';
import 'package:roguelike_card_game/game/controllers/inventory_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/services/effect_resolver.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/game/systems/collapse_rules.dart';
import 'package:roguelike_card_game/game/systems/contract_rules.dart';
import 'package:roguelike_card_game/game/systems/intent_texts.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/contract_ledger.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/contract_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/passive_data.dart';
import 'package:roguelike_card_game/models/data/relic_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/models/map_node.dart';

import 'contracts_fixtures.dart';
import 'enemy_phase_helper.dart';
import 'faults_fixtures.dart';
import 'shipped_data.dart';
import 'summon_fixtures.dart';

/// Les Contrats au combat (biomes, vague 4, F16 à F22) : le Colporteur de test
/// tend force, mana et sang, un tour sur deux, puis à chaque tour sous 50 % de
/// ses 100 PV. Chaque Contrat signé par le héros lui coûte 4 PV par tour.
void main() {
  late ProviderContainer container;
  late RunController run;
  late CombatController combat;
  late DeckNotifier deck;

  setUp(() {
    container = ProviderContainer(
      overrides: [shippedChargeOverride(), shippedEncounterRulesOverride()],
    );
    run = container.read(runProvider.notifier);
    combat = container.read(combatProvider.notifier);
    deck = container.read(deckProvider.notifier);
  });
  tearDown(() => container.dispose());

  CardInstance card(CardType type) => CardInstance(
        data: CardData(
          id: 'carte_test',
          cost: 0,
          type: type,
          rarity: CardRarity.common,
          target: CardTarget.self,
          effects: const [],
        ),
      );

  EnemyData peddler([Map<String, dynamic>? json]) =>
      EnemyData.fromJson(json ?? peddlerJson());

  /// Un Colporteur qui tend [list] et frappe comme la fixture.
  EnemyData peddlerOf(List<Map<String, dynamic>> list) =>
      peddler(peddlerJson(traits: [contractsTraitJson(list: list)]));

  EnemyInstance foe([String id = 'E0']) =>
      combat.currentState.enemies.singleWhere((e) => e.id == id);
  String? offered([String id = 'E0']) => foe(id).ledger.offer?.id;
  EntityStats hero() => run.currentState.heroStats;
  List<(int, int)> mights(EntityStats stats) => [
        for (final s in stats.statuses)
          if (s.id == 'might') (s.value, s.duration),
      ];

  void start({int pv = 500, PassiveData? passive}) {
    run.startNewRun(
      HeroData(id: 'berserker', classCard: 'b.png', maxHp: pv, maxMana: 3),
      passive,
    );
    deck.initializeStarterDeck(
      [for (var i = 0; i < 10; i++) card(CardType.skill)],
    );
    deck.startCombat(handSize: 0, maxHandSize: 10);
  }

  void pose(List<EnemyData> enemies, {int pv = 500, PassiveData? passive}) {
    start(pv: pv, passive: passive);
    combat.state = CombatState(
      enemies: [
        for (final (i, data) in enemies.indexed)
          combat.rollIntent(instance(data, id: 'E$i')),
      ],
    );
    combat.offerContracts();
  }

  void setPv(int pv, [String id = 'E0']) => combat.updateEnemyStats(
        id,
        foe(id).stats.copyWith(currentPv: pv),
      );

  void kill([String id = 'E0']) {
    setPv(0, id);
    combat.cleanDeadEnemies();
  }

  /// La phase ennemie entière et l'ouverture du tour suivant ; rend les PV que
  /// le héros y perd.
  int nextTurn() {
    final before = hero().currentPv;
    run.endTurn();
    deck.discardHand();
    runEnemyPhase(combat);
    combat.endEnemyTurn();
    final lost = before - hero().currentPv;
    combat.startPlayerTurn();
    return lost;
  }

  void freeze([String id = 'E0']) => combat.updateEnemyStats(
        id,
        ChargeRules.pose(
          foe(id).stats,
          shippedChargeCatalog()['freeze']!,
          3,
          ChargeRules.bearerOf(foe(id)),
        ),
      );

  group('L offre (F17)', () {
    test('le combat s ouvre sur le premier Contrat, la main pleine sans rien '
        'perdre', () {
      start();
      deck.drawCards(10, maxHandSize: 10);
      final hand = deck.state.hand;
      expect(hand, hasLength(10));

      combat.initializeCombat(1, MapNodeType.combat, [
        peddler({...peddlerJson(), 'tier': 1}),
      ]);

      for (final enemy in combat.currentState.enemies) {
        expect(enemy.ledger.offer?.id, 'force');
      }
      expect(combat.currentState.enemies, isNotEmpty);
      expect(deck.state.hand, hand);
    });

    test('un Contrat par tour dont l intention porte offers, dans l ordre, puis '
        'de nouveau le premier', () {
      pose([peddler()]);
      final seen = [offered()];
      for (var turn = 0; turn < 6; turn++) {
        nextTurn();
        seen.add(offered());
      }
      expect(seen, ['force', null, 'mana', null, 'sang', null, 'force']);
    });

    test('un passage de phase n offre rien avant le tour suivant, et le rang ne '
        'revient pas en arriere', () {
      pose([peddler()]);
      nextTurn();
      expect(offered(), isNull);

      setPv(40);
      expect(foe().phaseIndex, 1);
      expect(offered(), isNull);

      nextTurn();
      expect(offered(), 'mana');
      nextTurn();
      expect(offered(), 'sang');
    });

    test('un ennemi sans Contrat n en tend jamais', () {
      pose([slimeTest, peddler()]);
      expect(offered(), isNull);
      expect(offered('E1'), 'force');
    });
  });

  group('Le heros signe (F18)', () {
    test('la force : 5 de Puissance aussitot, pour tout le combat', () {
      pose([peddler()]);
      expect(combat.signContract('E0'), isNotNull);
      expect(hero().effectiveMight, 5);
      expect(mights(hero()), [(5, 99)]);
      expect(offered(), isNull);
    });

    test('le mana : un de plus aussitot, meme au dela du maximum, puis a chaque '
        'tour, un par Contrat', () {
      pose([peddlerOf([manaContractJson()])]);
      expect(hero().currentMana, 3);
      combat.signContract('E0');
      expect(hero().currentMana, 4);

      nextTurn();
      expect(hero().currentMana, 4);
      nextTurn();
      combat.signContract('E0');
      expect(hero().currentMana, 5);
      nextTurn();
      expect(hero().currentMana, 5);
      expect(hero().maxMana, 3);
    });

    test('le sang : 15 % des PV max, une fois, sans les depasser', () {
      pose([peddlerOf([healContractJson(), manaContractJson()])]);
      run.updateHeroStats((s) => s.copyWith(currentPv: 300));
      combat.signContract('E0');
      expect(hero().currentPv, 375);

      pose([peddlerOf([healContractJson(), manaContractJson()])]);
      run.updateHeroStats((s) => s.copyWith(currentPv: 460));
      combat.signContract('E0');
      expect(hero().currentPv, 500);
    });

    test('signer dit les PV vraiment rendus : ceux du sang, bornes au maximum, '
        'et rien pour les autres', () {
      for (final (pv, healed) in [(300, 75), (460, 40), (500, 0)]) {
        pose([peddlerOf([healContractJson(), manaContractJson()])]);
        run.updateHeroStats((s) => s.copyWith(currentPv: pv));
        expect(combat.signContract('E0'), healed, reason: '$pv PV');
      }
      pose([peddler()]);
      expect(combat.signContract('E0'), 0);
    });

    test('signer n est ni une carte, ni une faute, ni un coup de cloche, et ne '
        'reveille aucune relique', () {
      final toll = {
        'type': 'toll',
        'every': [1, 1],
        'effects': [
          {'type': 'damage', 'value': 9, 'target': 'hero'},
        ],
      };
      pose([
        peddler(peddlerJson(traits: [contractsTraitJson(), toll])),
        peddler(magistrateJson()),
      ]);
      for (final trigger in [
        RelicTrigger.onCardPlayed,
        RelicTrigger.onAttackPlayed,
        RelicTrigger.onSkillPlayed,
        RelicTrigger.onPowerPlayed,
      ]) {
        container.read(inventoryProvider.notifier).addRelic(
              RelicData(
                id: 'relique_${trigger.name}',
                trigger: trigger,
                effectType: 'gain_armor',
                value: 7,
                rarity: RelicRarity.common,
                emoji: '',
              ),
            );
      }
      combat.signContract('E0');

      expect(combat.currentState.cardsPlayedThisTurn, 0);
      expect(hero().armure, 0);
      expect(hero().currentPv, 500);
      expect(foe().bell.count, 0);
      expect(foe().bell.tolls, 0);
      expect(foe('E1').faults, 0);
    });

    test('le deck ne garde rien d un Contrat', () {
      pose([peddler()]);
      final before = jsonEncode(deck.state.toJson());
      combat.signContract('E0');
      expect(jsonEncode(deck.state.toJson()), before);
    });

    test('il ne se signe qu une fois, au tour du heros, tendu, le combat en '
        'cours', () {
      pose([peddler(), slimeTest]);
      expect(combat.signContract('E1'), isNull);
      expect(combat.signContract('inconnu'), isNull);
      expect(combat.signContract('E0'), isNotNull);
      final signed = combat.currentState;
      expect(combat.signContract('E0'), isNull);
      expect(combat.currentState, same(signed));
      expect(hero().effectiveMight, 5);

      pose([peddler()]);
      combat.startEnemyTurn();
      expect(combat.signContract('E0'), isNull);

      pose([peddler()]);
      run.updateHeroStats((s) => s.copyWith(currentPv: 0));
      expect(combat.signContract('E0'), isNull);

      pose([peddler()]);
      setPv(0);
      expect(combat.signContract('E0'), isNull);
      expect(hero().statuses, isEmpty);
    });
  });

  group('Le porteur signe a sa place (F19)', () {
    test('la force : sa Puissance compte des le tour suivant, pas dans ce '
        'coup', () {
      pose([peddler()]);
      expect(nextTurn(), 4);
      expect(foe().ledger.countOf(ContractParty.bearer), 1);
      expect(mights(foe().stats).single.$1, 3);
      expect(foe().effectiveIntent!.lead.effect.value, 8);
      expect(nextTurn(), 8);
      expect(hero().effectiveMight, 0);
    });

    test('le mana : un petit coup de plus par Contrat', () {
      pose([peddlerOf([manaContractJson()])]);
      expect(nextTurn(), 4);
      expect(foe().effectiveIntent!.lead.effect.hits, 2);
      expect(nextTurn(), 10);
      expect(nextTurn(), 4);
      expect(nextTurn(), 15);
    });

    test('le sang : une part de ses PV max, sans les depasser', () {
      final bleeder = peddlerOf([healContractJson(), manaContractJson()]);
      pose([bleeder]);
      setPv(60);
      nextTurn();
      expect(foe().stats.currentPv, 70);

      pose([bleeder]);
      setPv(95);
      nextTurn();
      expect(foe().stats.currentPv, 100);
    });

    test('le Contrat que le heros a signe n est plus a signer', () {
      pose([peddler()]);
      combat.signContract('E0');
      nextTurn();
      expect(foe().ledger.countOf(ContractParty.bearer), 0);
      expect(mights(foe().stats), isEmpty);
    });

    test('gele, personne ne signe ; l offre s eteint et le rang avance', () {
      pose([peddler()]);
      freeze();
      nextTurn();
      expect(foe().ledger.signed, isEmpty);
      expect(offered(), isNull);
      nextTurn();
      expect(offered(), 'mana');
    });

    test('son coup seulement annule, il signe quand meme', () {
      pose([
        peddler(
          peddlerJson(
            intents: [
              {
                ...offeringJson(),
                'needs': 'armor',
                'broken_fr': 'Raté',
                'broken_en': 'Missed',
              },
              smallBlowJson(),
            ],
          )..remove('phases'),
        ),
      ]);
      expect(foe().isCancelled, isTrue);
      expect(nextTurn(), 0);
      expect(foe().ledger.countOf(ContractParty.bearer), 1);
    });

    test('son coup vient de tuer le heros : il ne signe rien', () {
      pose([peddler()], pv: 4);
      runEnemyPhase(combat);
      expect(run.currentState.isDead, isTrue);
      expect(foe().ledger.signed, isEmpty);
    });

    test('il le crie, dans la langue du joueur ; la signature du heros est '
        'muette', () {
      pose([peddler()]);
      final open = combat.currentState.enemies;
      combat.signContract('E0');
      expect(
        ContractRules.cries(open, combat.currentState.enemies, 'fr'),
        isEmpty,
      );

      pose([peddler()]);
      final before = combat.currentState.enemies;
      runEnemyPhase(combat);
      final after = combat.currentState.enemies;
      expect(ContractRules.cries(before, after, 'fr'), {'Signé pour toi !'});
      expect(ContractRules.cries(before, after, 'en'), {'Signed for you!'});
      expect(ContractRules.cries(after, after, 'fr'), isEmpty);
      // Relevé, il revient sur un plateau d'où il était absent.
      expect(ContractRules.cries(const [], after, 'fr'), isEmpty);
      expect(ContractRules.signedBetween(const [], after), isEmpty);
    });

    test('derriere un elan, l offre et les coups de plus restent a leur '
        'intention', () {
      const windUp = {
        'effects': [
          {'type': 'wind_up', 'target': 'self'},
        ],
      };
      pose([
        peddler(
          peddlerJson(
            intents: [windUp, offeringJson(), windUp, smallBlowJson()],
            traits: [
              contractsTraitJson(list: [manaContractJson()]),
            ],
          )..remove('phases'),
        ),
      ]);
      expect(offered(), isNull);
      expect(nextTurn(), 0);
      expect(foe().ledger.signed, isEmpty);

      expect(offered(), 'mana');
      expect(nextTurn(), 4);
      expect(foe().ledger.signed, hasLength(1));

      expect(nextTurn(), 0);
      expect(foe().ledger.signed, hasLength(1));
      expect(nextTurn(), 10);
    });
  });

  test('entre deux etats, chaque signature neuve dit son porteur, son Contrat '
      'et qui a signe', () {
    pose([peddler()]);
    final before = combat.currentState.enemies;
    combat.signContract('E0');
    final (:bearer, :entry) = ContractRules.signedBetween(
      before,
      combat.currentState.enemies,
    ).single;
    expect(bearer.id, 'E0');
    expect(entry.contract.id, 'force');
    expect(entry.party, ContractParty.hero);
  });

  group('Ce que l ecran montre (F27, F29)', () {
    ContractFate fate(int rank, int signedBefore) => ContractRules.fateOf(
          combat.currentState.enemies.where((e) => e.id == 'E0').firstOrNull,
          rank: rank,
          signedBefore: signedBefore,
        );

    test('un Contrat tendu l est jusqu a sa signature, puis dit qui l a signe',
        () {
      pose([peddler()]);
      expect(fate(1, 0), ContractFate.offered);
      combat.signContract('E0');
      expect(fate(1, 0), ContractFate.signedByHero);

      nextTurn();
      nextTurn();
      expect(fate(2, 1), ContractFate.offered);
      runEnemyPhase(combat);
      expect(fate(2, 1), ContractFate.signedByBearer);
    });

    test('gele, ou son porteur parti, il est eteint', () {
      pose([peddler()]);
      freeze();
      expect(fate(1, 0), ContractFate.offered);
      runEnemyPhase(combat);
      expect(fate(1, 0), ContractFate.lapsed);

      pose([peddler(), slimeTest]);
      kill();
      expect(fate(1, 0), ContractFate.lapsed);
    });

    test('un Contrat encore en vol ne compte ni dans les feuilles ni dans la '
        'dette montrees', () {
      pose([peddlerOf([manaContractJson()])]);
      combat.signContract('E0');
      nextTurn();
      nextTurn();
      combat.signContract('E0');

      final ledger = foe().ledger;
      expect(ledger.groupsOf(ContractParty.hero).single.count, 2);
      final shown = ledger.without({1});
      expect(shown.groupsOf(ContractParty.hero).single.count, 1);
      expect(foe().copyWith(ledger: shown).owedDebt, 4);
      expect(ledger.without({}).countOf(ContractParty.hero), 2);
    });

    test('les gains s ecrivent en chiffres, un soin a la taille de qui signe',
        () {
      final fr = lookupAppLocalizations(const Locale('fr'));
      final en = lookupAppLocalizations(const Locale('en'));
      final ogre = EntityStats(maxPv: 210, currentPv: 50, armure: 0, might: 0);
      String card(ContractGainKind kind, int value, [AppLocalizations? l10n]) =>
          IntentTexts.contractCardGain(l10n ?? fr, ContractGain(kind, value), ogre);
      String sheet(ContractGainKind kind, int value) =>
          IntentTexts.contractSheetGain(fr, ContractGain(kind, value), ogre);

      expect(card(ContractGainKind.might, 5), '+5 Puissance');
      expect(card(ContractGainKind.mana, 1), '+1 mana par tour');
      expect(card(ContractGainKind.heal, 10), '+21 PV');
      expect(card(ContractGainKind.heal, 10, en), '+21 HP');
      expect(sheet(ContractGainKind.might, 5), '+5');
      expect(sheet(ContractGainKind.mana, 1), '+1');
      expect(sheet(ContractGainKind.heal, 10), '+21');
      expect(sheet(ContractGainKind.hits, 1), '+1 coup');
    });
  });

  group('La dette (F21)', () {
    /// Joue les actions des ennemis, puis pose [armor] d'Armure au héros.
    void actAndArm(int armor) {
      runEnemyPhase(combat);
      run.updateHeroStats((s) => s.copyWith(armure: armor));
    }

    test('a travers l Armure, des le tour de la signature, une fois par phase, '
        'et elle suffit a blesser', () {
      pose([peddler()]);
      combat.signContract('E0');
      actAndArm(50);
      final before = hero().currentPv;

      expect(combat.closeEnemyPhase(), isTrue);
      expect(hero().currentPv, before - 4);
      expect(hero().armure, 50);
      expect(combat.currentState.phaseClosing!.debt, 4);
      expect(combat.currentState.phaseClosing!.poisoned, isFalse);

      expect(combat.closeEnemyPhase(), isFalse);
      combat.endEnemyTurn();
      expect(hero().currentPv, before - 4);
    });

    test('sans Contrat signe par le heros, aucune', () {
      pose([peddler()]);
      actAndArm(0);
      final before = hero();
      expect(combat.closeEnemyPhase(), isFalse);
      expect(hero(), same(before));
      expect(combat.currentState.phaseClosing!.debt, 0);
    });

    test('deux Contrats de meme sorte se paient deux fois', () {
      pose([peddlerOf([manaContractJson()])]);
      combat.signContract('E0');
      expect(nextTurn(), 4 + 4);
      expect(nextTurn(), 5 + 4);
      combat.signContract('E0');
      expect(combat.currentState.owedDebt, 8);
      expect(nextTurn(), 4 + 8);
    });

    test('elle peut tuer, et rien ne suit', () {
      pose([peddler()], pv: 7);
      combat.signContract('E0');
      runEnemyPhase(combat);
      expect(hero().currentPv, 3);
      expect(combat.closeEnemyPhase(), isTrue);
      expect(hero().currentPv, 0);
      expect(combat.currentState.phaseClosing!.debt, 3);
      expect(run.currentState.isDead, isTrue);
      expect(combat.currentState.isVictory, isFalse);

      final dead = combat.currentState;
      combat.endEnemyTurn();
      combat.startPlayerTurn();
      expect(combat.currentState.turnCount, dead.turnCount);
      expect(combat.currentState.turnPhase, TurnPhase.enemy);
      expect(foe().ledger, same(dead.enemies.single.ledger));
      expect(offered(), isNull);
      expect(hero().currentPv, 0);
    });

    /// Pose sur [id] une marque qui le tue à la fermeture de la phase.
    void doom(String id) => combat.updateEnemyStats(
          id,
          foe(id).stats.addStatus(EffectResolver.createStatus('mark', 200, 1)!),
        );

    test('le porteur que sa marque tue a la fermeture n en prend aucune, un '
        'autre encore debout', () {
      pose([peddler(), slimeTest]);
      combat.signContract('E0');
      doom('E0');
      runEnemyPhase(combat);
      final before = hero().currentPv;

      expect(combat.closeEnemyPhase(), isFalse);
      expect(combat.currentState.enemies.single.id, 'E1');
      expect(hero().currentPv, before);
      expect(mights(hero()), isEmpty);
    });

    test('la victoire a la fermeture n en prend aucune', () {
      pose([peddler()]);
      combat.signContract('E0');
      doom('E0');
      runEnemyPhase(combat);
      final before = hero().currentPv;

      expect(combat.closeEnemyPhase(), isFalse);
      expect(combat.currentState.isVictory, isTrue);
      expect(hero().currentPv, before);
      expect(mights(hero()), isEmpty);
    });

    test('le Poison qui vient de tuer ne la laisse pas prendre', () {
      pose([peddler()], pv: 7);
      combat.signContract('E0');
      runEnemyPhase(combat);
      run.addStatus(EffectResolver.createStatus('poison', 3, 2)!);
      expect(combat.closeEnemyPhase(), isTrue);
      expect(hero().currentPv, 0);
      expect(run.strikeDebt(combat.currentState.owedDebt), isFalse);
    });

    test('elle tombe apres le Poison, que l Armure absorbe seul', () {
      pose([peddler()]);
      combat.signContract('E0');
      actAndArm(5);
      run.addStatus(EffectResolver.createStatus('poison', 5, 2)!);
      final before = hero().currentPv;
      combat.closeEnemyPhase();
      expect(hero().armure, 0);
      expect(hero().currentPv, before - 4);
      expect(combat.currentState.phaseClosing!.poisoned, isTrue);
      expect(combat.currentState.phaseClosing!.debt, 4);
    });

    test('elle ne reveille pas Ferveur', () {
      pose(
        [peddlerOf([manaContractJson()])],
        passive: PassiveData(
          id: 'fervor',
          trigger: RelicTrigger.onDamageTaken,
          effectType: 'fervor',
          value: 1,
          duration: 2,
        ),
      );
      combat.signContract('E0');
      actAndArm(50);
      combat.closeEnemyPhase();
      expect(mights(hero()), isEmpty);
    });
  });

  group('Le porteur parti (F22)', () {
    test('sa mort eteint dettes, mana et Puissance ; celle d ailleurs et le '
        'soin restent', () {
      pose([
        peddler(),
        peddlerOf([manaContractJson()]),
        peddlerOf([healContractJson(), manaContractJson()]),
        slimeTest,
      ]);
      run.addStatus(
        EffectResolver.createStatus('might', 2, 99, sourceId: 'card:autre')!,
      );
      run.updateHeroStats((s) => s.copyWith(currentPv: 300));
      for (final id in ['E0', 'E1', 'E2']) {
        combat.signContract(id);
      }
      expect(hero().effectiveMight, 7);
      expect(hero().currentPv, 375);
      expect(combat.currentState.owedDebt, 12);

      for (final id in ['E0', 'E1', 'E2']) {
        kill(id);
      }
      expect(combat.currentState.owedDebt, 0);
      expect(mights(hero()), [(2, 99)]);
      expect(hero().currentPv, 375);
      nextTurn();
      expect(hero().currentMana, 3);
    });

    test('de deux porteurs de la meme espece, seule la Puissance du mort '
        'part', () {
      pose([peddler(), peddler()]);
      combat.signContract('E0');
      combat.signContract('E1');
      expect(hero().effectiveMight, 10);
      kill();
      expect(hero().effectiveMight, 5);
      expect(combat.currentState.owedDebt, 4);
    });

    test('devore, il emporte la dette et la Puissance', () {
      pose([peddler(), slimeTest]);
      combat.signContract('E0');
      combat.devour('E1', 'E0');
      expect(combat.currentState.enemies.single.id, 'E1');
      expect(combat.currentState.owedDebt, 0);
      expect(mights(hero()), isEmpty);
    });

    test('tombe en pieces, le heros perd la Puissance et ne doit plus '
        'rien', () {
      final king = peddler({
        ...peddlerJson(),
        'collapse': {
          'afterTurns': 2,
          'share': 50,
          'rise_fr': 'Il se relève !',
          'rise_en': 'It rises!',
          'defeat_fr': 'Il est vaincu',
          'defeat_en': 'It is defeated',
          'pieces': [
            {
              'enemyId': slimeTest.id,
              'brokenShare': 25,
              'broken_fr': 'La pièce se brise !',
              'broken_en': 'The piece shatters!',
            },
          ],
        },
      }).withEntrants({slimeTest.id: slimeTest});
      pose([king]);
      combat.signContract('E0');
      expect(hero().effectiveMight, 5);

      kill();
      expect(combat.currentState.fallen, hasLength(1));
      expect(combat.currentState.enemies, hasLength(1));
      expect(mights(hero()), isEmpty);
      expect(combat.currentState.owedDebt, 0);
    });

    test('tombe en pieces, il perd ses Contrats et garde son rang', () {
      pose([peddler()]);
      combat.signContract('E0');
      final ledger = CollapseRules.stripped(foe()).ledger;
      expect(ledger.offer, isNull);
      expect(ledger.signed, isEmpty);
      expect(ledger.offered, 1);
    });
  });
}
