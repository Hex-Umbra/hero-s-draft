import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/intent_texts.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/ui/widgets/hud/enemy_sheet_view.dart';

import 'intent_fixtures.dart';
import 'shipped_data.dart';

/// Les textes d'une intention : la valeur de sa pastille compacte, la phrase de
/// son infobulle.
void main() {
  final fr = lookupAppLocalizations(const Locale('fr'));
  final en = lookupAppLocalizations(const Locale('en'));

  group('compactValue', () {
    test('une attaque montre ses dégâts nus', () {
      expect(IntentTexts.compactValue(attackIntent(12).lead, fr), '12');
    });

    test('la défense et le buff montrent un gain signé', () {
      expect(IntentTexts.compactValue(guardIntent(10).lead, fr), '+10');
      expect(IntentTexts.compactValue(mightIntent(2).lead, fr), '+2');
    });
  });

  EnemyIntent strikeThen(
    int damage,
    String type,
    int value, {
    String? statusId,
    int? duration,
    EnemyEffectTarget target = EnemyEffectTarget.hero,
  }) =>
      EnemyIntent([
        attackIntent(damage).lead,
        EnemyEffect(
          CardEffect(
            type: type,
            value: value,
            statusId: statusId,
            duration: duration,
          ),
          target,
        ),
      ]);

  group('compactValue d un complement', () {
    test('un complement montre sa valeur nue, le vol de vie en pourcentage',
        () {
      EnemyEffect status(String id, int value, {int? duration}) =>
          strikeThen(1, 'apply_status', value,
                  statusId: id, duration: duration)
              .effects[1];
      expect(
          IntentTexts.compactValue(status('poison', 1, duration: 3), fr), '1');
      expect(IntentTexts.compactValue(status('freeze', 2), fr), '2');
      expect(
        IntentTexts.compactValue(
            strikeThen(1, 'steal_gold', 5).effects[1], fr),
        '5',
      );
      final drain = strikeThen(4, 'lifesteal', 50,
              target: EnemyEffectTarget.self)
          .effects[1];
      expect(IntentTexts.compactValue(drain, fr), '50 %');
      expect(IntentTexts.compactValue(drain, en), '50%');
      expect(IntentTexts.compactValue(guardIntent(10).lead, fr), '+10');
      expect(IntentTexts.compactValue(mightIntent(2).lead, fr), '+2');
    });
  });

  group('explanation d un complement', () {
    test('la phrase d un coup et de son complement, en francais', () {
      expect(
        IntentTexts.explanation(
          fr,
          intent: strikeThen(3, 'apply_status', 2, statusId: 'freeze'),
          enemyName: 'Slime de givre',
          statusName: (_) => 'Gel',
        ),
        'À son tour, Slime de givre attaquera le héros pour 3 dégâts et lui '
        'posera 2 Gel.',
      );
      expect(
        IntentTexts.explanation(
          fr,
          intent: strikeThen(4, 'lifesteal', 50,
              target: EnemyEffectTarget.self),
          enemyName: 'Corbeau',
        ),
        'À son tour, Corbeau attaquera le héros pour 4 dégâts et se soignera '
        "de 50 % des PV qu'il lui fera perdre.",
      );
      expect(
        IntentTexts.explanation(
          fr,
          intent: strikeThen(5, 'steal_gold', 5),
          enemyName: 'Gobelin',
        ),
        'À son tour, Gobelin attaquera le héros pour 5 dégâts et lui volera '
        '5 or.',
      );
    });

    test('la phrase d un coup et de son complement, en anglais', () {
      expect(
        IntentTexts.explanation(
          en,
          intent: strikeThen(3, 'apply_status', 2, statusId: 'freeze'),
          enemyName: 'Frost Slime',
          statusName: (_) => 'Freeze',
        ),
        'On its turn, Frost Slime will attack the hero for 3 damage and apply '
        '2 Freeze.',
      );
      expect(
        IntentTexts.explanation(
          en,
          intent: strikeThen(4, 'lifesteal', 50,
              target: EnemyEffectTarget.self),
          enemyName: 'Crow',
        ),
        'On its turn, Crow will attack the hero for 4 damage and heal for 50% '
        'of the HP it takes.',
      );
      expect(
        IntentTexts.explanation(
          en,
          intent: strikeThen(5, 'steal_gold', 5),
          enemyName: 'Goblin',
        ),
        'On its turn, Goblin will attack the hero for 5 damage and steal 5 '
        'gold.',
      );
    });

    test('le singulier d un degat', () {
      expect(
        IntentTexts.explanation(
          fr,
          intent: strikeThen(1, 'apply_status', 2, statusId: 'freeze'),
          enemyName: 'Slime de givre',
          statusName: (_) => 'Gel',
        ),
        'À son tour, Slime de givre attaquera le héros pour 1 dégât et lui '
        'posera 2 Gel.',
      );
    });

    test('sans statusName, le nom vient de l10n.statusName', () {
      expect(
        IntentTexts.explanation(
          fr,
          intent: strikeThen(3, 'apply_status', 1,
              statusId: 'poison', duration: 3),
          enemyName: 'Gobelin',
        ),
        'À son tour, Gobelin attaquera le héros pour 3 dégâts et lui posera '
        '1 Poison.',
      );
      expect(
        IntentTexts.explanation(
          fr,
          intent: attackIntent(3),
          enemyName: 'Gobelin',
        ),
        'À son tour, Gobelin attaquera le héros pour 3 dégâts.',
      );
    });
  });

  test('Brise-armure et Faiblesse posee : libelles et phrases, FR et EN', () {
    const voleur = EnemyData(
      id: 'voleur',
      nameFr: 'Voleur',
      nameEn: 'Voleur',
      maxHp: 20,
      baseDamage: 6,
      spritePath: '',
    );
    final breaker = EnemyIntent([
      EnemyEffect(
        const CardEffect(type: 'break_armor', value: 8),
        EnemyEffectTarget.hero,
      ),
    ]);
    EnemySheetView sheet(AppLocalizations l10n) => EnemySheetView.of(
          EnemyInstance(
            data: voleur,
            stats: EntityStats(maxPv: 20, currentPv: 20, armure: 0, might: 0),
            currentIntent: breaker,
          ),
          charges: shippedChargeCatalog(),
          l10n: l10n,
          locale: l10n.localeName,
        );

    expect(IntentTexts.label(fr, breaker), 'Brise-armure : 8');
    expect(IntentTexts.label(en, breaker), 'Armor Break: 8');
    expect(
      IntentTexts.explanation(fr, intent: breaker, enemyName: 'Voleur'),
      "À son tour, Voleur brisera jusqu'à 8 d'Armure du héros, sans toucher "
      'ses PV.',
    );
    expect(
      IntentTexts.explanation(en, intent: breaker, enemyName: 'Voleur'),
      "On its turn, Voleur will break up to 8 of the hero's Armor, without "
      'touching their HP.',
    );
    expect(sheet(fr).intentName, 'Brise-armure');
    expect(sheet(fr).intentSentence,
        "Brisera jusqu'à 8 d'Armure du héros, sans toucher ses PV.");
    expect(sheet(en).intentSentence,
        "Will break up to 8 of the hero's Armor, without touching their HP.");
    expect(
      IntentTexts.explanation(
        fr,
        intent: strikeThen(8, 'apply_status', 1,
            statusId: 'weakness', duration: 1),
        enemyName: 'Squelette',
      ),
      'À son tour, Squelette attaquera le héros pour 8 dégâts et lui posera '
      '1 Faiblesse.',
    );
  });

  group('explanation', () {
    test('chaque type d\'intention a sa phrase, avec le nom et la valeur', () {
      expect(
        IntentTexts.explanation(
          fr,
          intent: attackIntent(25),
          enemyName: 'Gobelin',
        ),
        'À son tour, Gobelin attaquera le héros pour 25 dégâts.',
      );
      expect(
        IntentTexts.explanation(
          fr,
          intent: attackIntent(1),
          enemyName: 'Gobelin',
        ),
        'À son tour, Gobelin attaquera le héros pour 1 dégât.',
      );
      expect(
        IntentTexts.explanation(
          fr,
          intent: guardIntent(10),
          enemyName: 'Gobelin',
        ),
        'À son tour, Gobelin gagnera 10 d\'Armure.',
      );
      expect(
        IntentTexts.explanation(
          en,
          intent: mightIntent(2),
          enemyName: 'Goblin',
        ),
        'On its turn, Goblin will gain 2 Might.',
      );
    });

    test('les quatre paliers d\'attaque partagent la même phrase', () {
      for (final value in [4, 8, 15, 22]) {
        expect(
          IntentTexts.explanation(
            en,
            intent: attackIntent(value),
            enemyName: 'Goblin',
          ),
          'On its turn, Goblin will attack the hero for $value damage.',
        );
      }
    });

    test('un ennemi gelé dit qu\'il ne fera rien, à la place', () {
      expect(
        IntentTexts.explanation(
          fr,
          intent: attackIntent(12),
          enemyName: 'Gobelin',
          skippedState: 'Gelé',
        ),
        fr.intentSkipped('Gelé'),
      );
    });

    test('sans intention, la phrase dit qu\'elle n\'est pas encore connue', () {
      expect(
        IntentTexts.explanation(
          en,
          intent: null,
          enemyName: 'Goblin',
        ),
        en.intentWaitingExplanation('Goblin'),
      );
    });
  });
}
