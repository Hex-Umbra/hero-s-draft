import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../game/controllers/flash_setting_controller.dart';
import '../../game/controllers/journal_recording_controller.dart';
import '../../game/services/journal/journal_export.dart';
import '../../l10n/app_localizations.dart';
import '../../models/flash_setting.dart';
import '../../services/audio/audio_providers.dart';

/// Ecran de reglages, accessible depuis l'accueil. Trois sections : l'audio
/// (volumes + coupure globale), qui s'applique aussi bien en dehors qu'au sein
/// d'un combat, les flashs, et le journal de partie (absent sans dossier de journal).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(audioSettingsProvider);
    final notifier = ref.read(audioSettingsProvider.notifier);
    final conductor = ref.read(musicConductorProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            l10n.audioSection,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          _VolumeSlider(
            label: l10n.volumeMaster,
            value: settings.master,
            onChanged: (v) {
              notifier.setMaster(v);
              conductor.refreshVolume();
            },
          ),
          _VolumeSlider(
            label: l10n.volumeSfx,
            value: settings.sfx,
            // Pas de refreshVolume() ici : les bruitages relisent les
            // reglages a chaque tir ponctuel, ils n'ont pas d'etat a
            // rafraichir comme la boucle de musique.
            onChanged: notifier.setSfx,
          ),
          _VolumeSlider(
            label: l10n.volumeMusic,
            value: settings.music,
            onChanged: (v) {
              notifier.setMusic(v);
              conductor.refreshVolume();
            },
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            title: Text(l10n.muteAll),
            value: settings.muted,
            onChanged: (_) {
              notifier.toggleMute();
              conductor.refreshVolume();
            },
          ),
          const _FlashSection(),
          const _JournalSection(),
        ],
      ),
    );
  }
}

/// Le reglage des flashs, a trois positions (biomes, vague 6, M139).
class _FlashSection extends ConsumerWidget {
  const _FlashSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Text(
          l10n.flashesLabel,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 16),
        SegmentedButton<FlashSetting>(
          segments: [
            for (final setting in FlashSetting.values)
              ButtonSegment(
                value: setting,
                label: Text(
                  switch (setting) {
                    FlashSetting.off => l10n.flashesOff,
                    FlashSetting.reduced => l10n.flashesReduced,
                    FlashSetting.normal => l10n.flashesNormal,
                  },
                ),
              ),
          ],
          selected: {ref.watch(flashSettingProvider)},
          onSelectionChanged: (chosen) =>
              ref.read(flashSettingProvider.notifier).choose(chosen.single),
        ),
      ],
    );
  }
}

/// L'enregistrement du journal de partie et son export. Absente quand il n'y a
/// pas de dossier de journal (web). Seul l'etat « export en cours » est local.
class _JournalSection extends ConsumerStatefulWidget {
  const _JournalSection();

  @override
  ConsumerState<_JournalSection> createState() => _JournalSectionState();
}

class _JournalSectionState extends ConsumerState<_JournalSection> {
  bool _exporting = false;

  Future<void> _export(JournalExporter exporter) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _exporting = true);
    final outcome = await exporter.export();
    if (!mounted) return;
    setState(() => _exporting = false);
    ref.invalidate(journalExporterProvider);
    final message = switch (outcome) {
      JournalExportOutcome.exported => l10n.journalExportDone,
      JournalExportOutcome.cancelled => l10n.journalExportCancelled,
      JournalExportOutcome.empty => l10n.journalExportEmpty,
      JournalExportOutcome.failed => l10n.journalExportFailed,
    };
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final exporter = ref.watch(journalExporterProvider);
    if (exporter == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final isEmpty = exporter.fileCount == 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Text(
          l10n.journalSection,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        SwitchListTile(
          title: Text(l10n.journalRecordToggle),
          value: ref.watch(journalRecordingProvider),
          onChanged: ref.read(journalRecordingProvider.notifier).setEnabled,
        ),
        ListTile(
          leading: const Icon(Icons.archive_outlined),
          title: Text(l10n.journalExportButton),
          subtitle: isEmpty ? Text(l10n.journalExportEmpty) : null,
          enabled: !isEmpty && !_exporting,
          onTap: () => _export(exporter),
        ),
      ],
    );
  }
}

class _VolumeSlider extends StatelessWidget {
  const _VolumeSlider({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(width: 160, child: Text(label)),
        Expanded(
          child: Slider(
            value: value,
            onChanged: onChanged,
            label: '${(value * 100).round()} %',
            divisions: 20,
          ),
        ),
      ],
    );
  }
}
