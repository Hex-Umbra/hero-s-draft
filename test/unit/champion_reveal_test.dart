import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/systems/champion_reveal.dart';
import 'package:roguelike_card_game/game/systems/encounter_system.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';

import 'intent_fixtures.dart';
import 'shipped_data.dart';

/// Le deroule et la place du champion, en calculs (spec P-05 vague 7, B11 a
/// B14, B16) : le module pur que l'ecran lira, sans Flame ni Riverpod.
void main() {
  final EncounterRulesData rules = shippedEncounterRules();
  final reveal = rules.championReveal;

  Map<String, dynamic> rulesJson() =>
      jsonDecode(File('assets/data/encounters.json').readAsStringSync())
          as Map<String, dynamic>;

  ChampionRevealPlan plan({required int entrants, required int start}) =>
      ChampionReveal.plan(reveal, entrants: entrants, startIndex: start);

  group('Le deroule (B16)', () {
    test('un pas qui se joue est une etape : l echange part du depart, hors du '
        'milieu', () {
      for (var n = 2; n <= 6; n++) {
        for (var x = 0; x < n; x++) {
          final p = plan(entrants: n, start: x);
          expect(p.hasSwap, x != n ~/ 2, reason: '$n entrants, X = $x');
          expect(p.handAt, greaterThan(p.growEnd));
          expect(p.growStart, greaterThanOrEqualTo(p.swapEnd));
        }
      }
    });

    test('les durees viennent de la donnee : un bloc raccourci raccourcit le '
        'deroule', () {
      final quick = ChampionRevealRules(
        startDelay: 0.1,
        hops: const [0.1, 0.1],
        stopHold: 0.1,
        swapDuration: 0.2,
        growDuration: 0.3,
        growScale: 1.5,
        handDelay: 0.1,
      );
      final p = ChampionReveal.plan(quick, entrants: 3, startIndex: 2);

      expect(p.hops, hasLength(2));
      expect(p.stopAt, closeTo(0.3, 1e-9));
      expect(p.swapEnd, closeTo(0.6, 1e-9));
      expect(p.handAt, closeTo(1.0, 1e-9));
      expect(p.growScale, 1.5);
    });
  });

  group('L ordre de depart (B12)', () {
    test('l ordre de depart ne differe de l etat que par l echange de X et du '
        'milieu', () {
      final state = ['a', 'b', 'champion', 'd', 'e'];
      // Le champion est a l'indice 2 = ⌊5/2⌋ ; X = 4.
      expect(
        ChampionReveal.startOrder(state, startIndex: 4),
        ['a', 'b', 'e', 'd', 'champion'],
      );
      expect(ChampionReveal.startOrder(state, startIndex: 0),
          ['champion', 'b', 'a', 'd', 'e']);
      // X au milieu : pas d'echange.
      expect(ChampionReveal.startOrder(state, startIndex: 2), state);
      // L'etat n'est pas ecrit.
      expect(state, ['a', 'b', 'champion', 'd', 'e']);
    });

    test('rejouer l echange depuis l ordre de depart redonne l etat', () {
      for (var n = 1; n <= 6; n++) {
        final state = [for (var i = 0; i < n; i++) 'e$i'];
        for (var x = 0; x < n; x++) {
          final start = ChampionReveal.startOrder(state, startIndex: x);
          expect(start[x], state[n ~/ 2]);
          expect(ChampionReveal.startOrder(start, startIndex: x), state);
        }
      }
    });

    test('X est uniforme sur N tirages, et toujours un entrant', () {
      final rng = Random(23);
      for (final n in [1, 2, 3, 5]) {
        final counts = List.filled(n, 0);
        const draws = 6000;
        for (var i = 0; i < draws; i++) {
          final x = ChampionReveal.drawStartIndex(n, rng);
          expect(x, inInclusiveRange(0, n - 1));
          counts[x]++;
        }
        for (final count in counts) {
          // Cinq ecarts types de la loi binomiale au plus.
          final expected = draws / n;
          final sigma = sqrt(draws * (1 / n) * (1 - 1 / n));
          expect((count - expected).abs(), lessThan(5 * sigma + 1),
              reason: '$n entrants : $counts');
        }
      }
    });
  });

  group('La vue d escorte (B14)', () {
    final slime = EnemyData(
      id: 'slime',
      maxHp: 18,
      baseDamage: 4,
      spritePath: 'slime.png',
      tier: 1,
      critChance: 5,
      intents: [attackIntent(4)],
    );
    final squelette = EnemyData(
      id: 'squelette',
      maxHp: 22,
      baseDamage: 8,
      spritePath: 'squelette.png',
      tier: 2,
      critChance: 10,
      intents: [attackIntent(8)],
    );

    /// Un champion, et un ennemi d'escorte du meme fichier, tires au tier
    /// [tier], le leur par defaut, a un noeud de l'acte [act] : l'elite si
    /// [isElite], a son ratio d'attaque (B226).
    ({EnemyInstance champion, EnemyInstance escort}) crowned(
      EnemyData data,
      int act, {
      bool isElite = false,
      int? tier,
    }) {
      final drawn = (enemy: data, tier: tier ?? data.tier);
      final shares = EncounterSystem.scale(
        rules,
        [drawn, drawn],
        stage: stageAt(rules, act),
        isElite: isElite,
        champion: 1,
      );
      EnemyInstance enter(EncounterShare share) =>
          CombatController.scaledShare(share, families: rules.families);
      return (escort: enter(shares[0]), champion: enter(shares[1]));
    }

    test('un champion promu vaut l escorte du meme tier, promue comme lui', () {
      for (final isElite in [false, true]) {
        final (:champion, :escort) =
            crowned(squelette, 7, isElite: isElite, tier: 4);
        expect(champion.promotion.tiers, 2);
        final view = ChampionReveal.escortView(
          champion.copyWith(currentIntent: squelette.intents.single),
          rules,
        );

        expect(view.maxPv, escort.stats.maxPv);
        expect(
          view.effectiveIntent!.lead.effect.value,
          escort.effectiveIntentOf(squelette.intents.single).lead.effect.value,
        );
        // L'escorte a bien pris la hausse : la vue ne l'egale pas par oubli.
        final plainHp = EnemyInstance.hpCoefficientOf(
          escort.coefficient,
          escort.hpBonusRatio,
          escort.hpExponent,
          EnemyPromotion.none,
        );
        final plainAttack = EnemyInstance.attackCoefficientOf(
          escort.coefficient,
          escort.attackRatio,
          escort.attackExponent,
          EnemyPromotion.none,
        );
        expect(
          escort.stats.maxPv,
          greaterThan((squelette.maxHp * plainHp).round()),
        );
        expect(
          escort.stats.might,
          greaterThan((squelette.baseDamage * plainAttack).round()),
        );
      }
    });

    test('PV, Puissance et pastilles a m / 2,5 : ceux d un ennemi d escorte du '
        'meme tier, au ratio d attaque de l elite aussi (B226)', () {
      for (final (data, act, isElite) in [
        (slime, 4, false),
        (squelette, 7, false),
        (slime, 4, true),
        (squelette, 7, true),
      ]) {
        final (:champion, :escort) = crowned(data, act, isElite: isElite);
        final view = ChampionReveal.escortView(champion, rules);

        expect(champion.coefficient,
            closeTo(rules.championWeight * escort.coefficient, 1e-9));
        expect(view.maxPv, escort.stats.maxPv);
        expect(view.currentPv, escort.stats.maxPv);
        expect(view.maxPv, lessThan(champion.stats.maxPv));
        // Les pastilles, Puissance de frappe comprise : celles de l'escorte
        // pour chaque intention.
        for (final intent in data.intents) {
          final shown = ChampionReveal.escortView(
            champion.copyWith(currentIntent: intent),
            rules,
          ).effectiveIntent!;
          expect(
            [for (final e in shown.effects) e.effect.value],
            [
              for (final e in escort.copyWith(currentIntent: intent)
                  .effectiveIntent!
                  .effects)
                e.effect.value,
            ],
          );
        }
        final first = data.intents.first;
        expect(
          ChampionReveal.escortView(champion.copyWith(currentIntent: first), rules)
              .effectiveIntent!
              .effects
              .first
              .effect
              .value,
          lessThan(champion
              .copyWith(currentIntent: first)
              .effectiveIntent!
              .effects
              .first
              .effect
              .value),
        );
      }
    });

    test('l instance n est pas ecrite', () {
      final (:champion, escort: _) = crowned(slime, 4);
      final before = (
        champion.coefficient,
        champion.stats.maxPv,
        champion.stats.currentPv,
        champion.stats.might,
        champion.isChampion,
        champion.xpReward,
      );

      final view = ChampionReveal.escortView(champion, rules);
      view.effectiveIntent;
      view.maxPv;

      expect(
        (
          champion.coefficient,
          champion.stats.maxPv,
          champion.stats.currentPv,
          champion.stats.might,
          champion.isChampion,
          champion.xpReward,
        ),
        before,
      );
    });

    test('le 2,5 est lu de la donnee : un poids de 4 divise m par 4', () {
      final (:champion, escort: _) = crowned(slime, 4);
      final json = rulesJson();
      (json['champion'] as Map<String, dynamic>)['weight'] = 4;
      final heavy = EncounterRulesData.fromJson(json);

      final view = ChampionReveal.escortView(champion, heavy);

      final vitality = EnemyInstance.hpCoefficientOf(
        champion.coefficient / 4,
        champion.hpBonusRatio,
        champion.hpExponent,
        champion.promotion,
      );
      expect(view.maxPv, max(1, (slime.maxHp * vitality).round()));
    });

    test('les pastilles suivent les familles : un Gel gagne k en douceur, un '
        'coup suit m, le tout a m / 2,5', () {
      final freeze = EnemyEffect(
        CardEffect(type: 'apply_status', value: 1, statusId: 'freeze', duration: 2),
        EnemyEffectTarget.hero,
      );
      final shares = EncounterSystem.scale(
        rules,
        [(enemy: slime, tier: 1), (enemy: slime, tier: 1)],
        stage: stageAt(rules, 6),
        champion: 1,
      );
      final champion = CombatController.scaledShare(shares[1], families: rules.families)
          .copyWith(softSteps: 2);
      final escort = CombatController.scaledShare(shares[0], families: rules.families)
          .copyWith(softSteps: 2);

      final intent = EnemyIntent([freeze]);
      final view = ChampionReveal.escortView(
        champion.copyWith(currentIntent: intent),
        rules,
      );
      final shown = view.effectiveIntent!.effects.single.effect.value;

      // Le Gel : valeur douce, + k ; k ne se divise pas.
      expect(shown, 3);
      expect(
        shown,
        escort.copyWith(currentIntent: intent).effectiveIntent!.effects.single
            .effect.value,
      );
    });
  });
}
