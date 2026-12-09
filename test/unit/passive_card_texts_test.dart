import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/passive_card_texts.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import 'package:roguelike_card_game/models/data/passive_data.dart';
import 'package:roguelike_card_game/models/data/relic_data.dart';

import 'shipped_data.dart';

/// Les textes de la carte de passif de l'écran de sélection du héros (spec
/// P-05 « sélection du héros », §8.1, §8.2, §12).
void main() {
  final fr = lookupAppLocalizations(const Locale('fr'));
  final en = lookupAppLocalizations(const Locale('en'));

  test('la ligne de Maitrise : la Rage a 0 point garde la phrase d aujourd '
      'hui (B161)', () {
    final rage = shippedPassive('rage');
    final lineFr = passiveMasteryLine(rage, 0, fr);
    expect(lineFr, isA<MasteryAtStart>());
    expect(
      (lineFr! as MasteryAtStart).text,
      'Maîtrise 0 au départ : +1 Puissance par tranche',
    );
    expect(
      (passiveMasteryLine(rage, 0, en)! as MasteryAtStart).text,
      'Mastery 0 at start: +1 Might per tranche',
    );
  });

  test('la ligne de Maitrise : rien sans bloc mastery', () {
    const nu = PassiveData(
      id: 'nu',
      trigger: RelicTrigger.startOfTurn,
      effectType: 'gain_armor',
      value: 1,
    );
    expect(passiveMasteryLine(nu, 1, fr), isNull);
  });

  test('pickCountWord : one a five de 1 a 5, other sinon', () {
    expect(
      [1, 2, 3, 4, 5].map(pickCountWord),
      ['one', 'two', 'three', 'four', 'five'],
    );
    expect(pickCountWord(0), 'other');
    expect(pickCountWord(6), 'other');
  });
}
