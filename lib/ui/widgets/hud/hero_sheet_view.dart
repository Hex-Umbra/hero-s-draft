import '../../../game/controllers/run_controller.dart';
import '../../../game/systems/passives/passive_counters.dart';
import '../../../game/systems/seduction_rules.dart';
import '../../../game/systems/seduction_status.dart';
import '../../../game/systems/status_readout.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/combat_state.dart';
import '../../../models/data/charge_data.dart';
import '../../../models/data/hero_data.dart';
import 'enemy_sheet_view.dart';

/// Une signature dans la fiche du héros : « nom · coût Mana », et « prête » ou
/// « dans N tours » (diapositive 73).
class HeroSheetSignature {
  final String text;
  final String state;
  final bool ready;

  const HeroSheetSignature({
    required this.text,
    required this.state,
    required this.ready,
  });
}

/// Ce que la fiche du héros écrit, calculé sans écran (spec P-05 vague 3 bis,
/// §7.5, B113, B122), sur le modèle d'`EnemySheetView`.
class HeroSheetView {
  final String title;
  final String level;
  final int currentPv;
  final int maxPv;
  final String armor;
  final String might;
  final List<SheetEntry> alterations;
  final List<SheetEntry> bonuses;
  final List<HeroSheetSignature> signatures;

  const HeroSheetView({
    required this.title,
    required this.level,
    required this.currentPv,
    required this.maxPv,
    required this.armor,
    required this.might,
    required this.alterations,
    required this.bonuses,
    required this.signatures,
  });

  static HeroSheetView of({
    required HeroData hero,
    required RunState run,
    required CombatState combat,
    required ChargeCatalog charges,
    required AppLocalizations l10n,
    required String locale,
  }) {
    final stats = run.heroStats;
    final passive = run.activePassive;
    final readouts = StatusReadout.of(
      stats,
      charges,
      l10n,
      locale,
      counterId: passive == null ? null : PassiveCounters.idOf(passive),
      isHero: true,
    );
    return HeroSheetView(
      title: hero.getName(locale).toUpperCase(),
      level: l10n.levelLabel(stats.level),
      currentPv: stats.currentPv,
      maxPv: stats.maxPv,
      armor: l10n.sheetArmor(stats.armure),
      might: l10n.sheetMight(stats.effectiveMight),
      alterations: [
        for (final e in [
          ?SeductionStatus.of(SeductionRules.chanceOf(combat.enemies), l10n),
          ...readouts.right,
        ])
          SheetEntry.of(e, l10n),
      ],
      bonuses: [for (final e in readouts.left) SheetEntry.of(e, l10n)],
      signatures: [
        for (final signature in run.signatures)
          () {
            final turns = combat.signatureTurnsLeft(signature.data.id);
            return HeroSheetSignature(
              text: '${signature.data.getName(locale)} · '
                  '${signature.cost} ${l10n.tooltipManaTitle}',
              state: turns > 0
                  ? l10n.signatureRechargeIn(turns)
                  : l10n.signatureReady,
              ready: turns <= 0,
            );
          }(),
      ],
    );
  }
}
