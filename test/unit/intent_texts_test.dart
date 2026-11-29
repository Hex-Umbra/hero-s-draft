import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/intent_texts.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';

import 'intent_fixtures.dart';

/// Les textes d'une intention : la valeur de sa pastille compacte, la phrase de
/// son infobulle.
void main() {
  final fr = lookupAppLocalizations(const Locale('fr'));
  final en = lookupAppLocalizations(const Locale('en'));

  group('compactValue', () {
    test('une attaque montre ses dégâts nus', () {
      expect(IntentTexts.compactValue(attackIntent(12).lead), '12');
    });

    test('la défense et le buff montrent un gain signé', () {
      expect(IntentTexts.compactValue(guardIntent(10).lead), '+10');
      expect(IntentTexts.compactValue(mightIntent(2).lead), '+2');
    });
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
