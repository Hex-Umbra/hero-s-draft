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
    test('le deroule de la video : roulette a 0,8 s, arret a 3,02 s, echange '
        'de 3,6 a 4,6 s, croissance de 4,6 a 5,3 s, la main a 5,8 s', () {
      final p = plan(entrants: 3, start: 2);

      expect(p.hasRoulette, isTrue);
      expect(p.hasSwap, isTrue);
      expect(p.hops, hasLength(9));
      expect(p.hops.first.start, closeTo(0.8, 1e-9));
      expect(p.stopAt, closeTo(3.02, 1e-9));
      expect(p.hops.last.end, closeTo(3.02, 1e-9));
      expect(p.swapStart, closeTo(3.6, 1e-9));
      expect(p.swapEnd, closeTo(4.6, 1e-9));
      expect(p.growStart, closeTo(4.6, 1e-9));
      expect(p.growEnd, closeTo(5.3, 1e-9));
      expect(p.handAt, closeTo(5.8, 1e-9));
      expect(p.growScale, 1.15);
    });

    test('seul (B224), ni roulette ni echange : la main a 2,58 s', () {
      final p = plan(entrants: 1, start: 0);

      expect(p.hasRoulette, isFalse);
      expect(p.hasSwap, isFalse);
      expect(p.hops, isEmpty);
      expect(p.stopAt, closeTo(0.8, 1e-9));
      expect(p.growStart, closeTo(1.38, 1e-9));
      expect(p.growEnd, closeTo(2.08, 1e-9));
      expect(p.handAt, closeTo(2.58, 1e-9));
      expect(p.markAt(0.79), isNull);
      expect(p.markAt(0.8), 0);
    });

    test('deja au milieu, sans echange : la main a 4,8 s', () {
      // Trois entrants : le milieu est l'indice 1 ; cinq : l'indice 2.
      for (final (n, middle) in [(3, 1), (4, 2), (5, 2)]) {
        final p = plan(entrants: n, start: middle);
        expect(p.hasRoulette, isTrue);
        expect(p.hasSwap, isFalse);
        expect(p.stopAt, closeTo(3.02, 1e-9));
        expect(p.growStart, closeTo(3.6, 1e-9));
        expect(p.growEnd, closeTo(4.3, 1e-9));
        expect(p.handAt, closeTo(4.8, 1e-9));
      }
    });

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

    test('la progression de l echange et de la croissance, bornee a [0, 1]',
        () {
      final p = plan(entrants: 3, start: 2);

      expect(p.swapProgress(3.59), 0);
      expect(p.swapProgress(4.1), closeTo(0.5, 1e-9));
      expect(p.swapProgress(9), 1);
      expect(p.growProgress(4.59), 0);
      expect(p.growProgress(4.95), closeTo(0.5, 1e-9));
      expect(p.growProgress(9), 1);
      // La taille adoucie de la video, x²(3 − 2x) : au milieu de la
      // croissance, la moitie ; au quart, 0,15625 du chemin, pas 0,25.
      expect(p.scaleAt(0), 1);
      expect(p.scaleAt(4.95), closeTo(1.075, 1e-9));
      expect(p.scaleAt(4.775), closeTo(1 + 0.15 * 0.15625, 1e-9));
      expect(p.scaleAt(9), closeTo(1.15, 1e-9));

      final noSwap = plan(entrants: 3, start: 1);
      expect(noSwap.swapProgress(0), 0);
      expect(noSwap.swapProgress(3.6), 1);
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

  group('La marque (B13)', () {
    test('la marque ne visite que les entrants, de gauche a droite en boucle, '
        'et son dernier saut tombe sur X', () {
      for (var n = 2; n <= 6; n++) {
        for (var x = 0; x < n; x++) {
          final p = plan(entrants: n, start: x);
          final marks = [for (final hop in p.hops) hop.mark];

          expect(marks.every((m) => m >= 0 && m < n), isTrue,
              reason: '$n entrants, X = $x');
          for (var i = 1; i < marks.length; i++) {
            expect(marks[i], (marks[i - 1] + 1) % n,
                reason: '$n entrants, X = $x, saut $i');
          }
          expect(marks.last, x, reason: '$n entrants, X = $x');
        }
      }
    });

    test('markAt : rien avant la roulette, un saut par duree, X des l arret',
        () {
      final p = plan(entrants: 3, start: 2);

      expect(p.markAt(0), isNull);
      expect(p.markAt(0.79), isNull);
      // La video : le premier saut sur l'entrant 0, le neuvieme sur X = 2.
      expect(p.markAt(0.8), 0);
      expect(p.markAt(0.8 + 0.14 - 0.001), 0);
      expect(p.markAt(0.8 + 0.14 + 0.001), 1);
      expect(p.markAt(3.019), 2);
      expect(p.markAt(3.02), 2);
      expect(p.markAt(9), 2);
    });

    test('l impulsion de l arret retombe en 0,58 s', () {
      final p = plan(entrants: 3, start: 2);

      expect(p.stopPulseAt(3.0), 0);
      expect(p.stopPulseAt(3.02), closeTo(1, 1e-9));
      expect(p.stopPulseAt(3.02 + 0.29), closeTo(0.5, 1e-9));
      expect(p.stopPulseAt(3.02 + 0.58), 0);
      expect(p.stopPulseAt(9), 0);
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

    test('seul, l ordre de depart est l etat', () {
      expect(ChampionReveal.startOrder(['x'], startIndex: 0), ['x']);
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

    /// Un champion, et un ennemi d'escorte du meme fichier, au budget [budget]
    /// et au ratio d'attaque [attackRatio] (B226).
    ({EnemyInstance champion, EnemyInstance escort}) crowned(
      EnemyData data,
      double budget, {
      double attackRatio = 1,
    }) {
      final shares = EncounterSystem.share(
        rules,
        budget,
        [data, data],
        champion: 1,
        attackRatio: attackRatio,
      );
      return (
        escort: CombatController.scaledShare(shares[0], families: rules.families),
        champion:
            CombatController.scaledShare(shares[1], families: rules.families),
      );
    }

    test('PV, Puissance et pastilles a m / 2,5 : ceux d un ennemi d escorte du '
        'meme tier, au ratio d attaque de l elite aussi (B226)', () {
      for (final (data, budget, ratio) in [
        (slime, 200.0, 1.0),
        (squelette, 370.0, 1.0),
        (slime, 200.0, rules.attackRatios.elite),
        (squelette, 370.0, rules.attackRatios.elite),
      ]) {
        final (:champion, :escort) =
            crowned(data, budget, attackRatio: ratio);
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
      final (:champion, escort: _) = crowned(slime, 200);
      final before = (
        champion.coefficient,
        champion.stats.maxPv,
        champion.stats.currentPv,
        champion.stats.might,
        champion.isChampion,
        champion.share,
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
          champion.share,
        ),
        before,
      );
    });

    test('le 2,5 est lu de la donnee : un poids de 4 divise m par 4', () {
      final (:champion, escort: _) = crowned(slime, 200);
      final json = rulesJson();
      (json['champion'] as Map<String, dynamic>)['weight'] = 4;
      final heavy = EncounterRulesData.fromJson(json);

      final view = ChampionReveal.escortView(champion, heavy);

      final vitality = EnemyInstance.hpCoefficientOf(
        champion.coefficient / 4,
        champion.hpBonusRatio,
      );
      expect(view.maxPv, max(1, (slime.maxHp * vitality).round()));
    });

    test('les pastilles suivent les familles : un Gel gagne k en douceur, un '
        'coup suit m, le tout a m / 2,5', () {
      final freeze = EnemyEffect(
        CardEffect(type: 'apply_status', value: 1, statusId: 'freeze', duration: 2),
        EnemyEffectTarget.hero,
      );
      final shares = EncounterSystem.share(rules, 400, [slime, slime], champion: 1);
      final champion = CombatController.scaledShare(shares[1], families: rules.families)
          .copyWith(openTierSteps: 2);
      final escort = CombatController.scaledShare(shares[0], families: rules.families)
          .copyWith(openTierSteps: 2);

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
