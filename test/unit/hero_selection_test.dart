import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/hero_selection.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/hero_skills_link.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

import 'shipped_data.dart';

/// L'etat pur de l'ecran de selection du heros (spec 2026-12-02, §6) : les
/// transitions, les emplacements du deck, les statistiques et l'icone de la
/// signature.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late GameDataRegistry registry;
  late GameDataRegistry withoutPassive;

  Map<String, dynamic> paladinJson() => jsonDecode(
        File('assets/data/classes/paladin/class.json').readAsStringSync(),
      ) as Map<String, dynamic>;

  // `setUpAll` : `GameDataRegistry` ecrit un singleton statique dans son
  // constructeur ; le registre de test est donc construit apres le vrai.
  setUpAll(() async {
    registry = await loadGameDataRegistry(rootBundle);
    final apprenti = HeroData.fromJson(
      {...paladinJson(), 'id': 'apprenti', 'displayOrder': 0},
    );
    withoutPassive = GameDataRegistry(
      enemies: const [],
      heroes: [apprenti, ...registry.heroes],
      cards: registry.cards,
      events: const [],
      passives: registry.passives,
      relics: const [],
      forgeUpgrades: const [],
      signatures: registry.signatures,
      effectIcons: registry.effectIcons,
    );
  });

  CardData lot(HeroSelection s, int i) => s.draft.lot[i];
  CardData neutral(HeroSelection s, int i) => s.draft.neutrals[i];

  HeroSelection take(HeroSelection s, Iterable<CardData> cards) {
    var current = s;
    for (final card in cards) {
      current = current.toggle(card).selection;
    }
    return current;
  }

  List<String> ids(Iterable<CardData?> cards) =>
      [for (final card in cards) card?.id ?? ''];

  group('HeroSelection', () {
    test(
        'initial : le Paladin, Regeneration d Armure, cinq emplacements vides, '
        'incomplet', () {
      final s = HeroSelection.initial(registry);

      expect(s.classes.map((h) => h.id), ['paladin', 'berserker', 'mage']);
      expect(s.hero.id, 'paladin');
      expect(s.passives.map((p) => p.id),
          ['regen_armor', 'fervor', 'blessing']);
      expect(s.passive!.id, 'regen_armor');
      expect(s.chosen, isEmpty);
      expect(s.slots.map((slot) => slot.group), [
        SlotGroup.lot,
        SlotGroup.lot,
        SlotGroup.neutral,
        SlotGroup.neutral,
        SlotGroup.neutral,
      ]);
      expect(s.slots.every((slot) => slot.card == null), isTrue);
      expect(s.isComplete, isFalse);
    });

    test('une troisieme carte du lot est refusee, chosen inchange', () {
      final s0 = HeroSelection.initial(registry);
      final s = take(s0, [lot(s0, 0), lot(s0, 1)]);

      final result = s.toggle(lot(s, 2));

      expect(result.outcome, CardToggle.refused);
      expect(identical(result.selection, s), isTrue);
    });

    test('reprendre une carte la rend', () {
      final s0 = HeroSelection.initial(registry);
      final s = take(s0, [lot(s0, 0)]);

      final result = s.toggle(lot(s, 0));

      expect(result.outcome, CardToggle.returned);
      expect(result.selection.chosen, isEmpty);
    });

    test(
        'deux du lot et trois neutres : complet, les emplacements lot puis '
        'neutres, dans l ordre de l offre', () {
      final s0 = HeroSelection.initial(registry);
      final s = take(s0, [
        lot(s0, 3),
        lot(s0, 0),
        neutral(s0, 5),
        neutral(s0, 1),
        neutral(s0, 2),
      ]);

      final expected = ids([
        lot(s0, 0),
        lot(s0, 3),
        neutral(s0, 1),
        neutral(s0, 2),
        neutral(s0, 5),
      ]);
      expect(s.isComplete, isTrue);
      expect(ids(s.slots.map((slot) => slot.card)), expected);
      expect(ids(s.deck), expected);
    });

    test('withPassive(Ferveur) : les cartes de Regeneration partent, les '
        'neutres restent', () {
      final s0 = HeroSelection.initial(registry);
      final s = take(s0, [lot(s0, 0), lot(s0, 1), neutral(s0, 0)]);
      final fervor = s.passives.firstWhere((p) => p.id == 'fervor');

      final next = s.withPassive(fervor);

      expect(next.passive!.id, 'fervor');
      expect(ids(next.chosen), [neutral(s0, 0).id]);
      expect(next.draft.lot.length, 5);
      expect(next.draft.lot.every((c) => c.passive == 'fervor'), isTrue);
    });

    test('withPassive du coche et withHero du choisi ne changent rien', () {
      final s = HeroSelection.initial(registry);

      expect(identical(s.withPassive(s.passive!), s), isTrue);
      expect(identical(s.withHero(s.hero), s), isTrue);
    });

    test(
        'withHero(Berserker) : Rage cochee, le lot du Paladin parti, les '
        'neutres restees (B155)', () {
      final s0 = HeroSelection.initial(registry);
      final s = take(s0, [lot(s0, 0), neutral(s0, 0), neutral(s0, 1)]);
      final berserker = s.classes.firstWhere((h) => h.id == 'berserker');

      final next = s.withHero(berserker);

      expect(next.hero.id, 'berserker');
      expect(next.passive!.id, 'rage');
      expect(ids(next.chosen), ids([neutral(s0, 0), neutral(s0, 1)]));
      expect(next.draft.lot.every((c) => c.passive == 'rage'), isTrue);
      expect(next.draft.lot, isNotEmpty);
    });

    test('revenir a une classe recoche son premier passif', () {
      final s = HeroSelection.initial(registry);
      final fervor = s.passives.firstWhere((p) => p.id == 'fervor');
      final berserker = s.classes.firstWhere((h) => h.id == 'berserker');
      final paladin = s.classes.firstWhere((h) => h.id == 'paladin');

      final back =
          s.withPassive(fervor).withHero(berserker).withHero(paladin);

      expect(back.passive!.id, 'regen_armor');
    });

    test('une classe sans passif : cinq neutres exigees', () {
      final s0 = HeroSelection.initial(withoutPassive);

      expect(s0.hero.id, 'apprenti');
      expect(s0.passive, isNull);
      expect(s0.draft.lot, isEmpty);
      expect(s0.slots.map((slot) => slot.group),
          List.filled(5, SlotGroup.neutral));

      final s = take(s0, [for (var i = 0; i < 5; i++) neutral(s0, i)]);
      expect(s.isComplete, isTrue);
    });

    test(
        'de la classe sans passif vers une classe a lot, les trois premieres '
        'neutres prises restent', () {
      final s0 = HeroSelection.initial(withoutPassive);
      final s = take(s0, [
        neutral(s0, 4),
        neutral(s0, 0),
        neutral(s0, 2),
        neutral(s0, 1),
        neutral(s0, 3),
      ]);
      final paladin = s.classes.firstWhere((h) => h.id == 'paladin');

      final next = s.withHero(paladin);

      expect(ids(next.chosen),
          ids([neutral(s0, 4), neutral(s0, 0), neutral(s0, 2)]));
      expect(
        ids(next.slots
            .where((slot) => slot.group == SlotGroup.neutral)
            .map((slot) => slot.card)),
        ids([neutral(s0, 0), neutral(s0, 2), neutral(s0, 4)]),
      );
    });

    test('une carte se reconnait a son id', () {
      final s0 = HeroSelection.initial(registry);
      final inRegistry =
          s0.draft.neutrals.firstWhere((c) => c.id == 'defend_basic');
      final s = take(s0, [inRegistry]);
      final other = shippedCard('defend_basic');

      expect(identical(other, inRegistry), isFalse);
      expect(s.isChosen(other), isTrue);
      expect(s.toggle(other).outcome, CardToggle.returned);
    });

    test('lotCount : 6, 5, 5 pour les passifs du Paladin', () {
      final s = HeroSelection.initial(registry);
      int count(String id) =>
          s.lotCount(s.passives.firstWhere((p) => p.id == id));

      expect(count('regen_armor'), 6);
      expect(count('fervor'), 5);
      expect(count('blessing'), 5);
    });
  });

  group('heroStats', () {
    HeroData hero(String id) => registry.heroes.firstWhere((h) => h.id == id);

    test('le Paladin, le Berserker, le Mage', () {
      expect(heroStats(hero('paladin')), [
        (stat: HeroStat.maxHp, value: 100),
        (stat: HeroStat.mana, value: 3),
        (stat: HeroStat.mastery, value: 1),
      ]);
      expect(heroStats(hero('berserker')), [
        (stat: HeroStat.maxHp, value: 80),
        (stat: HeroStat.mana, value: 3),
        (stat: HeroStat.crit, value: 10),
      ]);
      expect(heroStats(hero('mage')), [
        (stat: HeroStat.maxHp, value: 60),
        (stat: HeroStat.mana, value: 3),
      ]);
    });

    test('les cinq, dans l ordre, la Chance comprise', () {
      final full = HeroData.fromJson(
        {...paladinJson(), 'critChance': 5, 'luck': 2},
      );

      expect(heroStats(full), [
        (stat: HeroStat.maxHp, value: 100),
        (stat: HeroStat.mana, value: 3),
        (stat: HeroStat.mastery, value: 1),
        (stat: HeroStat.crit, value: 5),
        (stat: HeroStat.luck, value: 2),
      ]);
    });
  });

  test('l icone d une signature : la sorte de son premier effet (B163)', () {
    final rageForm = registry.signatures.firstWhere((s) => s.id == 'rage_form');
    expect(signatureKind(rageForm), 'status:might');

    for (final hero in registry.heroes) {
      for (final signature in hero.getSignatures(registry)) {
        final kind = signatureKind(signature);
        expect(kind, isNotNull, reason: signature.id);
        expect(registry.effectIcons.entryOf(kind!), isNotNull,
            reason: '${signature.id} : $kind');
      }
    }
  });
}
