import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/services/forge_rune_rules.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/card_delta.dart';
import 'package:roguelike_card_game/models/data/forge_upgrade_data.dart';

import 'shipped_data.dart';

ForgeUpgradeData _rune(
  String id, {
  List<String>? eligibleCardTypes,
  List<String>? eligibleEffects,
  List<String> excludesEffects = const [],
  bool requiresExhaust = false,
  int requiresMinCost = 0,
  String? requiresCost,
  List<String> excludesRunes = const [],
  int? maxLevel,
  int minFusionRank = 1,
  List<CardDelta> deltas = const [],
}) =>
    ForgeUpgradeData(
      id: id,
      nameEn: id,
      nameFr: id,
      descriptionEn: '',
      descriptionFr: '',
      icon: '',
      color: '',
      eligibleCardTypes: eligibleCardTypes,
      eligibleEffects: eligibleEffects,
      excludesEffects: excludesEffects,
      requiresExhaust: requiresExhaust,
      requiresMinCost: requiresMinCost,
      requiresCost: requiresCost,
      excludesRunes: excludesRunes,
      maxLevel: maxLevel,
      minFusionRank: minFusionRank,
      deltas: deltas,
    );

/// Une carte de test, peu commune par défaut : le rang 1 qu'atteint une
/// première fusion, où toute rune de `minFusionRank` 1 peut s'offrir (spec
/// P-43 E2, §8).
CardInstance _card({
  CardType type = CardType.attack,
  CardRarity rarity = CardRarity.uncommon,
  int cost = 1,
  int hpCost = 0,
  int armorCost = 0,
  bool isExhaust = false,
  List<CardEffect> effects = const [CardEffect(type: 'damage', value: 6)],
  List<String> runes = const [],
}) =>
    CardInstance(
      data: CardData(
        id: 'test_card',
        cost: cost,
        hpCost: hpCost,
        armorCost: armorCost,
        type: type,
        rarity: CardRarity.common,
        target: CardTarget.singleEnemy,
        isExhaust: isExhaust,
        effects: effects,
      ),
      rarity: rarity,
      forgeUpgrades: runes,
    );

bool _eligible(
  ForgeUpgradeData rune,
  CardInstance card, [
  List<ForgeUpgradeData> others = const [],
]) =>
    ForgeRuneRules.isEligible(rune, card, [rune, ...others]);

/// Le prédicat d'éligibilité, condition par condition (spec P-43 E1, §4.6).
void main() {
  test('eligibleTargets : Ricochant refuse une carte allEnemies, accepte une '
      'singleEnemy', () {
    final splash = shippedRune('splash');
    CardInstance shipped(String id) =>
        CardInstance(data: shippedCard(id), rarity: CardRarity.uncommon);
    expect(_eligible(splash, shipped('strike_basic')), isTrue);
    expect(_eligible(splash, shipped('sweep')), isFalse);
  });

  test('Resonant : refuse une carte qui pioche ou rend du mana, ou qui porte '
      'Econome ou Veloce', () {
    final echo = shippedRune('echo');
    final eco = shippedRune('eco');
    final quick = shippedRune('quick');
    CardInstance shipped(String id, [List<String> runes = const []]) =>
        CardInstance(
            data: shippedCard(id),
            rarity: CardRarity.rare,
            forgeUpgrades: runes);
    expect(_eligible(echo, shipped('quick_attack')), isFalse);
    expect(_eligible(echo, shipped('defend_basic', const ['eco:1']), [eco]),
        isFalse);
    expect(_eligible(echo, shipped('defend_basic', const ['quick:1']), [quick]),
        isFalse);
    expect(_eligible(echo, shipped('defend_basic')), isTrue);
  });

  test('le type de carte', () {
    final rune = _rune('burning', eligibleCardTypes: const ['attack']);
    expect(_eligible(rune, _card()), isTrue);
    expect(_eligible(rune, _card(type: CardType.skill)), isFalse);
  });

  test('un effet propre du type vise', () {
    final rune = _rune('hardened', eligibleEffects: const ['armor']);
    expect(_eligible(rune, _card()), isFalse);
    expect(
      _eligible(
        rune,
        _card(effects: const [
          CardEffect(type: 'damage', value: 4),
          CardEffect(type: 'armor', value: 4),
        ]),
      ),
      isTrue,
    );
  });

  test('un effet exclu', () {
    final rune = _rune('enduring', excludesEffects: const ['draw']);
    expect(_eligible(rune, _card()), isTrue);
    expect(
      _eligible(
        rune,
        _card(effects: const [
          CardEffect(type: 'damage', value: 3),
          CardEffect(type: 'draw', value: 1),
        ]),
      ),
      isFalse,
    );
  });

  test('excludesEffects lit les statuts poses', () {
    final rune =
        _rune('enduring', excludesEffects: const ['status:mana_regen']);
    CardInstance applying(String statusId) => _card(effects: [
          CardEffect(
              type: 'apply_status', value: 1, statusId: statusId, duration: 2),
        ]);
    expect(_eligible(rune, applying('mana_regen')), isFalse);
    expect(_eligible(rune, applying('might_regen')), isTrue);
  });

  test('l epuisement', () {
    final rune = _rune('enduring', requiresExhaust: true);
    expect(_eligible(rune, _card()), isFalse);
    expect(_eligible(rune, _card(isExhaust: true)), isTrue);
  });

  test('requiresCost hp : Transfusion refuse une carte sans cout en PV', () {
    final rune = _rune('transfusion', requiresCost: 'hp');
    expect(_eligible(rune, _card(hpCost: 3)), isTrue);
    expect(_eligible(rune, _card()), isFalse);
  });

  test('requiresMinCost lit le mana : une carte a 0 mana et 4 Armure ne recoit '
      'ni Allege ni Econome', () {
    final card = _card(cost: 0, armorCost: 4, rarity: CardRarity.rare);
    expect(_eligible(shippedRune('cheap'), card), isFalse);
    expect(_eligible(shippedRune('eco'), card), isFalse);
  });

  test('le cout courant atteint le minimum', () {
    final rune = _rune('eco', requiresMinCost: 1);
    expect(_eligible(rune, _card(cost: 0)), isFalse);
    expect(_eligible(rune, _card(cost: 1)), isTrue);
  });

  // A15, Review Focus 4 : le cout courant, par l'applicateur sur le
  // catalogue recu — aucun registre global n'existe dans ce fichier.
  test('le cout courant se lit apres les runes portees, sur le catalogue '
      'recu', () {
    final light = _rune('light', deltas: const [
      ReduceCostDelta(valuePerLevel: 1),
    ]);
    final rune = _rune('eco', requiresMinCost: 1);
    expect(_eligible(rune, _card(cost: 1)), isTrue);
    expect(_eligible(rune, _card(cost: 1, runes: const ['light:1']), [light]),
        isFalse);
    expect(_eligible(rune, _card(cost: 2, runes: const ['light:1']), [light]),
        isTrue);
  });

  group('la symetrie des exclusions (D51, D61)', () {
    final eco = _rune('eco');
    final enduring = _rune('enduring', excludesRunes: const ['eco']);

    test('une rune portee qui exclut la candidate la refuse', () {
      expect(_eligible(eco, _card(runes: const ['enduring:1']), [enduring]),
          isFalse);
    });

    test('une candidate qui exclut une rune portee est refusee', () {
      expect(_eligible(enduring, _card(runes: const ['eco:1']), [eco]),
          isFalse);
    });
  });

  // D3 : une seule rune de chaque type par carte (spec P-43 E2, §4.3,
  // condition 8) ; le plafond atteint d'E1 (D75) en est un cas. Une
  // sauvegarde d'avant 0.5.3 peut porter eco:3 (Review Focus 2).
  test('une rune deja portee ne se repropose pas, plafond ou non', () {
    final capped = _rune('capped', maxLevel: 2);
    expect(_eligible(capped, _card()), isTrue,
        reason: 'sous son plafond, pas encore portee');

    final cases = [
      (label: 'sous son plafond', rune: capped, runes: const ['capped:1']),
      (label: 'sans plafond', rune: _rune('sharp'), runes: const ['sharp:5']),
      (
        label: 'deja au-dela du plafond',
        rune: _rune('eco', maxLevel: 1),
        runes: const ['eco:3'],
      ),
    ];
    for (final c in cases) {
      expect(_eligible(c.rune, _card(runes: c.runes)), isFalse,
          reason: c.label);
    }
  });

  // D48 : la condition 7, contre le rang de la carte qui recoit la rune.
  test('minFusionRank contre le rang de la carte qui recoit la rune', () {
    final rank1 = _rune('sharp');
    final rank2 = _rune('quick', minFusionRank: 2);
    expect(_eligible(rank1, _card(rarity: CardRarity.common)), isFalse);
    expect(_eligible(rank1, _card()), isTrue);
    expect(_eligible(rank2, _card()), isFalse);
    expect(_eligible(rank2, _card(rarity: CardRarity.rare)), isTrue);
  });

  test('un effet ajoute par une rune ne compte pas', () {
    // Veloce fait piocher la carte, mais la pioche n'est pas un effet propre.
    final quick = _rune('quick', deltas: const [
      AddEffectDelta(effect: 'draw', valuePerLevel: 1),
    ]);
    final card = _card(runes: const ['quick:1']);
    expect(_eligible(_rune('enduring', excludesEffects: const ['draw']), card,
        [quick]), isTrue);
    expect(_eligible(_rune('scribe', eligibleEffects: const ['draw']), card,
        [quick]), isFalse);
  });

  test('une rune portee absente du catalogue est ignoree', () {
    final rune = _rune('enduring', excludesRunes: const ['legacy']);
    expect(_eligible(rune, _card(runes: const ['legacy:1'])), isTrue);
  });
}
