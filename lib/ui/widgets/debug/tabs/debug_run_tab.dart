import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../game/controllers/debug_run_controller.dart';
import '../../../../game/controllers/inventory_controller.dart';
import '../../../../game/controllers/run_controller.dart';
import '../../../../game/controllers/run_location_providers.dart';
import '../../../../game/services/debug_actions.dart';
import '../../../../game/systems/biome_rules.dart';
import '../../../../models/data/enemy_dialogues.dart';
import '../../../../services/game_data_service.dart';
import '../../../screens/scores_screen.dart';
import '../../notification_overlay.dart';
import '../debug_number_field.dart';

/// Onglet de progression de la run, affiche sur la carte uniquement.
///
/// C'est ce qui rend surs « acte suivant », « aller a l'acte » et le choix du
/// biome : ils regenerent la carte et effacent la position, ce qui laisserait
/// une run en combat sans noeud courant.
class DebugRunTab extends ConsumerWidget {
  const DebugRunTab({super.key});

  static const List<(DialogueSituation?, String)> _dialogues = [
    (null, 'Selon le passe'),
    (DialogueSituation.firstFight, 'Premier combat'),
    (DialogueSituation.firstReturn, 'Premier retour'),
    (DialogueSituation.secret, 'Le secret'),
    (DialogueSituation.abandoned, 'Abandon'),
    (DialogueSituation.defeated, 'Vaincu (gagne aussitot)'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final run = ref.watch(runProvider);
    final gold = ref.watch(inventoryProvider).gold;
    final rules =
        ref.watch(gameDataLoaderProvider).valueOrNull?.encounterRules;
    final stage = rules == null
        ? null
        : BiomeRules.stageOf(rules, run.act, location: run.biome);
    final bosses = [
      for (final id in ref.watch(currentBossIdsProvider))
        ?ref.watch(gameDataLoaderProvider).valueOrNull?.enemies
            .where((e) => e.id == id)
            .firstOrNull,
    ];

    return ListView(
      children: [
        DebugNumberField(
          label: 'Or',
          value: gold,
          onSubmitted: (v) => DebugActions.setGold(ref.read, v),
        ),
        DebugNumberField(
          label: 'Acte (sans regenerer la carte)',
          value: run.act,
          onSubmitted: (v) =>
              DebugActions.updateRun(ref.read, (s) => s.copyWith(act: v)),
        ),
        DebugNumberField(
          label: 'Niveau de run',
          value: run.currentLevel,
          onSubmitted: (v) => DebugActions.updateRun(
            ref.read,
            (s) => s.copyWith(currentLevel: v),
          ),
        ),
        DebugNumberField(
          label: 'Drafts en attente',
          value: run.pendingDrafts,
          onSubmitted: (v) => DebugActions.updateRun(
            ref.read,
            (s) => s.copyWith(pendingDrafts: v),
          ),
        ),
        DebugNumberField(
          label: 'Cartes par tour',
          value: run.cardsPerTurn,
          onSubmitted: (v) => DebugActions.updateRun(
            ref.read,
            (s) => s.copyWith(cardsPerTurn: v),
          ),
        ),
        DebugNumberField(
          label: 'Main max',
          value: run.maxHandSize,
          onSubmitted: (v) => DebugActions.updateRun(
            ref.read,
            (s) => s.copyWith(maxHandSize: v),
          ),
        ),
        TextButton(
          onPressed: () {
            DebugActions.advanceToNextAct(ref.read);
            context.showNotification(
              'Acte ${ref.read(runProvider).act} — carte regeneree',
              type: NotificationType.success,
            );
          },
          child: const Text('Acte suivant (regenere la carte)'),
        ),
        DebugNumberField(
          label: 'Aller a l\'acte (regenere la carte)',
          value: run.act,
          onSubmitted: (v) {
            DebugActions.goToAct(ref.read, v);
            context.showNotification(
              'Acte ${ref.read(runProvider).act} — carte regeneree',
              type: NotificationType.success,
            );
          },
        ),
        if (stage != null && run.biomeOrder.isNotEmpty) ...[
          const Divider(),
          Text(
            'Boucle ${stage.loop}, '
            '${stage.isFinale ? 'finale' : 'place ${stage.place}'} — biome '
            '${run.biome}, joue a ${ref.watch(currentLocationProvider)?.id}',
          ),
          if (!stage.isFinale) ...[
            const Text('Biome de l\'acte (regenere la carte)'),
            Wrap(
              spacing: 4,
              children: [
                for (final biome in run.biomeOrder)
                  TextButton(
                    onPressed: () {
                      DebugActions.chooseBiome(ref.read, biome);
                      context.showNotification(
                        'Biome $biome — carte regeneree',
                        type: NotificationType.success,
                      );
                    },
                    child: Text(biome),
                  ),
              ],
            ),
          ],
        ],
        if (bosses.isNotEmpty) ...[
          const Divider(),
          const Text('Boss de fin d\'acte (sur tous ses noeuds)'),
          Wrap(
            spacing: 4,
            children: [
              for (final boss in bosses)
                TextButton(
                  onPressed: () {
                    DebugActions.chooseBoss(ref.read, boss.id);
                    context.showNotification(
                      '${boss.nameFr} — position au repos d\'avant',
                      type: NotificationType.success,
                    );
                  },
                  child: Text(boss.nameFr),
                ),
            ],
          ),
        ],
        if (rules?.finale != null) ...[
          const Divider(),
          const Text('Finale'),
          Wrap(
            spacing: 4,
            children: [
              TextButton(
                onPressed: () => DebugActions.openLoopChoice(ref.read),
                child: const Text('Portail'),
              ),
              TextButton(
                onPressed: () => DebugActions.enterFinale(ref.read),
                child: const Text('Vide'),
              ),
              TextButton(
                onPressed: () => DebugActions.faceFinalBoss(ref.read),
                child: const Text('Devant le boss final'),
              ),
              TextButton(
                onPressed: () {
                  final run = DebugActions.scoredRun(ref.read);
                  if (run == null) return;
                  Navigator.of(context).push(ScoresScreen.route(run));
                },
                child: const Text('Scores'),
              ),
            ],
          ),
          const Text('Dialogue du boss final'),
          Wrap(
            spacing: 4,
            children: [
              for (final (situation, label) in _dialogues)
                ChoiceChip(
                  label: Text(label),
                  selected: ref.watch(debugRunProvider).dialogue == situation,
                  onSelected: (_) =>
                      DebugActions.chooseDialogue(ref.read, situation),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
