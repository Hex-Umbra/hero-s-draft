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

  test('passiveTriggerLabel : les onze declencheurs, en francais (B157)', () {
    final attendu = {
      RelicTrigger.startOfTurn: 'Début du tour',
      RelicTrigger.endOfTurn: 'Fin du tour',
      RelicTrigger.onDamageTaken: 'Quand votre Armure encaisse',
      RelicTrigger.onAttackPlayed: 'Quand vous jouez une Attaque',
      RelicTrigger.onSkillPlayed: 'Quand vous jouez une Compétence',
      RelicTrigger.onDamagingCardPlayed: 'Quand vous jouez une carte de dégâts',
      RelicTrigger.onEnemyKilled: 'Quand un ennemi est abattu',
      RelicTrigger.onCardPlayed: 'Quand vous jouez une carte',
      RelicTrigger.onPowerPlayed: 'Quand vous jouez un Pouvoir',
      RelicTrigger.startOfCombat: 'Début du combat',
      RelicTrigger.startOfRun: 'Début de la partie',
    };
    expect(attendu.length, RelicTrigger.values.length);
    for (final e in attendu.entries) {
      expect(passiveTriggerLabel(fr, e.key), e.value, reason: '${e.key}');
    }
  });

  test('passiveTriggerLabel : les onze declencheurs, en anglais', () {
    final attendu = {
      RelicTrigger.startOfTurn: 'Start of turn',
      RelicTrigger.endOfTurn: 'End of turn',
      RelicTrigger.onDamageTaken: 'When your Block absorbs damage',
      RelicTrigger.onAttackPlayed: 'When you play an Attack',
      RelicTrigger.onSkillPlayed: 'When you play a Skill',
      RelicTrigger.onDamagingCardPlayed: 'When you play a damage card',
      RelicTrigger.onEnemyKilled: 'When an enemy is slain',
      RelicTrigger.onCardPlayed: 'When you play a card',
      RelicTrigger.onPowerPlayed: 'When you play a Power',
      RelicTrigger.startOfCombat: 'Start of combat',
      RelicTrigger.startOfRun: 'Start of run',
    };
    expect(attendu.length, RelicTrigger.values.length);
    for (final e in attendu.entries) {
      expect(passiveTriggerLabel(en, e.key), e.value, reason: '${e.key}');
    }
  });

  test('la ligne de Maitrise : la Regeneration du Paladin a 1 point, '
      '2 -> 3 Armure', () {
    final regen = shippedPassive('regen_armor');
    final lineFr = passiveMasteryLine(regen, 1, fr);
    expect(lineFr, isA<MasteryArrow>());
    final arrowFr = lineFr! as MasteryArrow;
    expect(arrowFr.label, 'Maîtrise 1 :');
    expect(arrowFr.base, 2);
    expect(arrowFr.mastered, 3);
    expect(arrowFr.unit, 'Armure');

    final arrowEn = passiveMasteryLine(regen, 1, en)! as MasteryArrow;
    expect(arrowEn.label, 'Mastery 1:');
    expect(arrowEn.unit, 'Block');
  });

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

  test('heroSelectPickHint : le mot choisit la phrase', () {
    expect(fr.heroSelectPickHint(pickCountWord(2)), 'Choisissez-en deux.');
    expect(fr.heroSelectPickHint(pickCountWord(3)), 'Choisissez-en trois.');
    expect(fr.heroSelectPickHint(pickCountWord(6)), 'Choisissez vos cartes.');
    expect(en.heroSelectPickHint(pickCountWord(2)), 'Pick two.');
  });
}
