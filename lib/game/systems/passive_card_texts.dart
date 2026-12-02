import '../../l10n/app_localizations.dart';
import '../../models/data/passive_data.dart';
import '../../models/data/relic_data.dart';

/// La pastille « quand » d'un passif, en une phrase courte (spec P-05
/// « sélection du héros », A9, §8.1, B157). Les libellés des reliques ne
/// changent pas : cette fonction n'est lue que par la carte de passif.
String passiveTriggerLabel(AppLocalizations l10n, RelicTrigger trigger) =>
    switch (trigger) {
      RelicTrigger.startOfTurn => l10n.passiveTriggerStartOfTurn,
      RelicTrigger.endOfTurn => l10n.passiveTriggerEndOfTurn,
      RelicTrigger.onDamageTaken => l10n.passiveTriggerDamageTaken,
      RelicTrigger.onAttackPlayed => l10n.passiveTriggerAttackPlayed,
      RelicTrigger.onSkillPlayed => l10n.passiveTriggerSkillPlayed,
      RelicTrigger.onDamagingCardPlayed =>
        l10n.passiveTriggerDamagingCardPlayed,
      RelicTrigger.onEnemyKilled => l10n.passiveTriggerEnemyKilled,
      RelicTrigger.onCardPlayed => l10n.passiveTriggerCardPlayed,
      RelicTrigger.onPowerPlayed => l10n.passiveTriggerPowerPlayed,
      RelicTrigger.startOfCombat => l10n.passiveTriggerStartOfCombat,
      RelicTrigger.startOfRun => l10n.passiveTriggerStartOfRun,
    };

/// La ligne de Maîtrise d'une carte de passif (spec §8.2).
sealed class MasteryLine {
  const MasteryLine();
}

/// « Maîtrise 1 : 2 → 3 Armure » : la valeur de base, la valeur maîtrisée et
/// l'unité, que la carte compose en trois morceaux.
final class MasteryArrow extends MasteryLine {
  final String label;
  final int base;
  final int mastered;
  final String unit;

  const MasteryArrow({
    required this.label,
    required this.base,
    required this.mastered,
    required this.unit,
  });
}

/// La phrase d'aujourd'hui (B161), pour un passif dont la Maîtrise de départ
/// ne change rien à la valeur : « Maîtrise 0 au départ : +1 Puissance par
/// tranche ».
final class MasteryAtStart extends MasteryLine {
  final String text;

  const MasteryAtStart(this.text);
}

/// La ligne de Maîtrise de [passive] à [points] points, dans la langue de
/// [l10n] : la flèche quand la Maîtrise change la valeur, sinon la phrase du
/// bloc `mastery`, sinon rien (spec §8.2, A8, B161).
MasteryLine? passiveMasteryLine(
  PassiveData passive,
  int points,
  AppLocalizations l10n,
) {
  final locale = l10n.localeName;
  final values = passive.masteryValues(points);
  if (values != null && values.base != values.mastered) {
    final unit = passive.mastery!;
    return MasteryArrow(
      label: l10n.passiveMasteryAt(points),
      base: values.base,
      mastered: values.mastered,
      unit: locale == 'fr' ? unit.unitFr : unit.unitEn,
    );
  }
  final effect = passive.describeMastery(locale, from: 0, to: 1);
  if (effect == null) return null;
  return MasteryAtStart(l10n.passiveMasteryAtStart(points, effect));
}

/// Le mot qui choisit la phrase de `heroSelectPickHint` : `one` à `five` de 1 à
/// 5, `other` sinon (un `select`, car `flutter gen-l10n` refuse `=3` à `=5`
/// dans un `plural`).
String pickCountWord(int count) => switch (count) {
      1 => 'one',
      2 => 'two',
      3 => 'three',
      4 => 'four',
      5 => 'five',
      _ => 'other',
    };
