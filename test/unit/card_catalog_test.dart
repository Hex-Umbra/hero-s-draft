import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';
import 'package:roguelike_card_game/models/data/lot_rules.dart';
import 'package:roguelike_card_game/models/data/passive_data.dart';
import 'package:roguelike_card_game/models/data/passive_feeds.dart';
import 'package:roguelike_card_game/models/signature_instance.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

/// Les cartes et signatures livrées, vues comme (id, coût, effets).
Iterable<(String, int, List<CardEffect>)> _costed(GameDataRegistry registry) =>
    [
      for (final c in registry.cards) (c.id, c.cost, c.effects),
      for (final s in registry.signatures) (s.id, s.cost, s.effects),
    ];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late GameDataRegistry registry;
  setUpAll(() async => registry = await loadGameDataRegistry(rootBundle));

  test(
      'D38 : la somme hits x mightRatio ne depasse pas le cout en mana + 1, '
      'cartes et signatures', () {
    final faulty = [
      for (final (id, cost, effects) in _costed(registry))
        if (effects
                .where((e) => e.type == 'damage')
                .fold<double>(0, (sum, e) => sum + e.hits * e.mightRatio) >
            cost + 1 + 1e-9)
          id,
    ];
    expect(faulty, isEmpty);
  });

  test(
      'A33 : chaque signature, toutes ses evolutions prises, tient le budget '
      'de D38', () {
    final faulty = <String>[];
    for (final s in registry.signatures) {
      final card = SignatureInstance(
        s,
        evolutions: [for (final e in s.evolutions) '${e.id}:1'],
      ).asCard;
      final effective = card.effective;
      final budget = [...effective.addedEffects, ...effective.effects]
          .where((e) => e.type == 'damage')
          .fold<double>(0, (sum, e) => sum + e.hits * e.mightRatio);
      if (budget > card.currentCost + 1 + 1e-9) faulty.add(s.id);
    }
    expect(faulty, isEmpty);
  });

  test('D17 : aucune neutre ne porte de cout autre que du mana', () {
    final faulty = [
      for (final c in registry.cards)
        if (c.passive == null && (c.hpCost != 0 || c.armorCost != 0)) c.id,
    ];
    expect(faulty, isEmpty);
  });

  PassiveData passiveOf(String id) =>
      registry.passives.singleWhere((p) => p.id == id);

  test('D45 : chaque carte de lot touche une entree des feeds de son passif',
      () {
    final faulty = [
      for (final c in registry.cards.where((c) => c.passive != null))
        if (!PassiveFeeds.touches(c, passiveOf(c.passive!).feeds)) c.id,
    ];
    expect(faulty, isEmpty);
  });

  test(
      'A7 : aucune carte de lot ne coute d Armure sous une classe qui '
      'convertit l Armure', () {
    final faulty = [
      for (final c in registry.cards.where((c) => c.passive != null))
        ...LotRules.faultsOf(
          c,
          passive: passiveOf(c.passive!),
          heroClass: registry.heroes.singleWhere(
            (h) => h.id == passiveOf(c.passive!).classes!.single,
          ),
        ).map((f) => '${c.id} : $f'),
    ];
    expect(faulty, isEmpty);
  });

  test(
      'D50 : par passif pourvu d un lot, au plus deux cartes offertes a cout '
      'total nul, toutes isExhaust ; aucun lot n en porte plus d une', () {
    int total(CardData c) => c.cost + c.hpCost + c.armorCost;
    final signatureIds = registry.signatures.map((s) => s.id).toSet();
    for (final p in registry.passives) {
      if (!registry.cards.any((c) => c.passive == p.id)) continue;
      final free = registry.cards.where(
        (c) =>
            !signatureIds.contains(c.id) &&
            c.isOfferable(p.id) &&
            total(c) == 0,
      );
      expect(free.length, lessThanOrEqualTo(2), reason: p.id);
      expect(free.every((c) => c.isExhaust), isTrue, reason: p.id);
      expect(
        registry.cards.where((c) => c.passive == p.id && total(c) == 0).length,
        lessThanOrEqualTo(1),
        reason: p.id,
      );
    }
  });

  test('D12 : chaque mecanisme a ses cartes', () {
    final cards = registry.cards;
    int withScale(String source) => cards
        .where((c) => c.effects.any((e) => e.scaleWith?.source.name == source))
        .length;
    expect(cards.where((c) => c.hpCost > 0).length, greaterThanOrEqualTo(2));
    expect(cards.where((c) => c.armorCost > 0).length, greaterThanOrEqualTo(2));
    expect(withScale('armor'), greaterThanOrEqualTo(2));
    expect(withScale('missingHp'), greaterThanOrEqualTo(2));
    expect(withScale('cardsPlayedThisTurn'), greaterThanOrEqualTo(1));
    expect(withScale('targetStatus'), greaterThanOrEqualTo(1));
    expect(withScale('targetMissingHp'), greaterThanOrEqualTo(1));
    expect(
      cards.where((c) => c.effects.any((e) => e.hits >= 2)).length,
      greaterThanOrEqualTo(1),
    );
  });

  test('une carte a scaleWith garde une valeur de base d au moins 1', () {
    final faulty = [
      for (final c in registry.cards)
        for (final e in c.effects)
          if (e.scaleWith != null && e.value < 1) c.id,
    ];
    expect(faulty, isEmpty);
  });

  test('D38 : un effet a plusieurs coups declare mightRatio < 1', () {
    final faulty = [
      for (final (id, _, effects) in _costed(registry))
        if (effects.any((e) => e.hits >= 2 && e.mightRatio >= 1)) id,
    ];
    expect(faulty, isEmpty);
  });
}
