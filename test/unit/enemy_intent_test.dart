import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';

void main() {
  Matcher refusing(Pattern message) => throwsA(
        isA<FormatException>()
            .having((e) => e.message, 'message', contains(message)),
      );

  group('EnemyEffect', () {
    test('un effet admis se lit : damage vers le heros', () {
      final json = {'type': 'damage', 'value': 8, 'target': 'hero'};
      final effect = EnemyEffect.fromJson(json);
      expect(effect.effect.type, 'damage');
      expect(effect.effect.value, 8);
      expect(effect.target, EnemyEffectTarget.hero);
      expect(effect.toJson(), json);
    });

    test('la Puissance sur soi garde son statut et sa duree', () {
      final json = {
        'type': 'apply_status',
        'statusId': 'might',
        'value': 2,
        'duration': 99,
        'target': 'self',
      };
      final effect = EnemyEffect.fromJson(json);
      expect(effect.effect.statusId, 'might');
      expect(effect.effect.duration, 99);
      expect(effect.toJson(), json);
    });

    test('une cible absente est refusee', () {
      expect(
        () => EnemyEffect.fromJson({'type': 'damage', 'value': 8}),
        refusing('`target` est exigée'),
      );
    });

    test('une cible inconnue est refusee', () {
      expect(
        () => EnemyEffect.fromJson(
            {'type': 'damage', 'value': 8, 'target': 'ally'}),
        refusing('cible `ally` inconnue'),
      );
    });

    test('une cle mal ecrite est refusee, nommee', () {
      expect(
        () => EnemyEffect.fromJson(
            {'type': 'damage', 'value': 8, 'targte': 'hero'}),
        refusing('clé `targte`'),
      );
    });

    test('hits, mightRatio et scaleWith sont refuses', () {
      final extras = <String, Object>{
        'hits': 2,
        'mightRatio': 0.5,
        'scaleWith': {'source': 'might'},
      };
      for (final entry in extras.entries) {
        expect(
          () => EnemyEffect.fromJson({
            'type': 'damage',
            'value': 8,
            'target': 'hero',
            entry.key: entry.value,
          }),
          refusing('`${entry.key}`'),
          reason: entry.key,
        );
      }
    });

    test('draw et gain_mana sont refuses, le message dit la table', () {
      expect(
        () => EnemyEffect.fromJson(
            {'type': 'draw', 'value': 1, 'target': 'hero'}),
        refusing(
          "`draw` vers `hero` n'est pas un effet d'ennemi — admis : "
          '`damage` → `hero`, `armor` → `self`, '
          '`apply_status` (`might`) → `self`',
        ),
      );
      expect(
        () => EnemyEffect.fromJson(
            {'type': 'gain_mana', 'value': 1, 'target': 'self'}),
        refusing('`gain_mana` vers `self`'),
      );
    });

    test(
        'hors de la table : soin, statut vers le heros, autre statut, charge, '
        'coup sur soi, Armure vers le heros', () {
      final refused = <Map<String, dynamic>>[
        {'type': 'heal', 'value': 5, 'target': 'self'},
        {
          'type': 'apply_status',
          'statusId': 'might',
          'value': 2,
          'target': 'hero',
        },
        {
          'type': 'apply_status',
          'statusId': 'poison',
          'value': 2,
          'target': 'self',
        },
        {
          'type': 'apply_status',
          'statusId': 'freeze',
          'value': 2,
          'target': 'self',
        },
        {'type': 'damage', 'value': 5, 'target': 'self'},
        {'type': 'armor', 'value': 5, 'target': 'hero'},
      ];
      for (final json in refused) {
        expect(
          () => EnemyEffect.fromJson(json),
          refusing("n'est pas un effet d'ennemi"),
          reason: '$json',
        );
      }
    });

    test('withValue garde la cible, le statut et la duree', () {
      final effect = EnemyEffect.fromJson({
        'type': 'apply_status',
        'statusId': 'might',
        'value': 2,
        'duration': 99,
        'target': 'self',
      }).withValue(5);
      expect(effect.effect.value, 5);
      expect(effect.effect.statusId, 'might');
      expect(effect.effect.duration, 99);
      expect(effect.target, EnemyEffectTarget.self);
    });
  });

  group('IntentKind', () {
    EnemyEffect hit(int value) => EnemyEffect.fromJson(
        {'type': 'damage', 'value': value, 'target': 'hero'});

    test('les seuils sont 6, 12 et 20', () {
      expect(IntentKind.attackThresholds, [6, 12, 20]);
    });

    test('ofDamage : 6, 12 et 20 ouvrent le palier suivant', () {
      expect([for (final d in [5, 6, 11, 12, 19, 20]) IntentKind.ofDamage(d)], [
        IntentKind.quickAttack,
        IntentKind.attack,
        IntentKind.attack,
        IntentKind.heavyAttack,
        IntentKind.heavyAttack,
        IntentKind.devastatingAttack,
      ]);
    });

    test('of : un coup a son palier, l Armure defend, la Puissance buff', () {
      expect(IntentKind.of(hit(15)), IntentKind.heavyAttack);
      expect(
        IntentKind.of(EnemyEffect.fromJson(
            {'type': 'armor', 'value': 5, 'target': 'self'})),
        IntentKind.defend,
      );
      expect(
        IntentKind.of(EnemyEffect.fromJson({
          'type': 'apply_status',
          'statusId': 'might',
          'value': 2,
          'target': 'self',
        })),
        IntentKind.buff,
      );
      expect(
        () => IntentKind.of(const EnemyEffect(
          CardEffect(type: 'apply_status', value: 1, statusId: 'poison'),
          EnemyEffectTarget.self,
        )),
        throwsArgumentError,
      );
    });
  });
}
