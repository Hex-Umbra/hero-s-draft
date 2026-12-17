import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../game/controllers/combat_controller.dart';
import '../../../../game/controllers/run_controller.dart';
import '../../../../game/services/debug_actions.dart';
import '../../../../models/enemy_trait.dart';
import '../../../../services/game_data_service.dart';
import '../../notification_overlay.dart';
import '../debug_number_field.dart';

/// Seul onglet affiche pendant un combat : il doit donc etre autosuffisant.
///
/// Il porte les statistiques du heros qui bougent au fil des tours — PV, mana,
/// armure — la ou l'onglet Heros garde celles qui relevent de la progression :
/// maxima, Puissance, chance, niveau.
class DebugCombatTab extends ConsumerWidget {
  const DebugCombatTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enemies = ref.watch(combatProvider).enemies;
    final stats = ref.watch(runProvider).heroStats;
    final charges = ref.watch(chargeCatalogProvider);
    final chargeOptions = [
      for (final charge in charges.all) (charge.id, charge.nameFr),
    ];
    final buffs = [
      for (final id in DebugActions.buffIds)
        if (DebugActions.buffOf(id) case final buff?) (id, buff.name),
    ];
    // Tout le bestiaire sauf les boss, par tier puis par nom.
    final catalogue = DebugActions.spawnable([
      ...?ref.watch(gameDataLoaderProvider).valueOrNull?.enemies,
    ]);

    return ListView(
      children: [
        const Text('Statistiques du heros'),
        DebugNumberField(
          label: 'PV  (max ${stats.maxPv})',
          value: stats.currentPv,
          onSubmitted: (v) => DebugActions.updateHeroStats(
            ref.read,
            (s) => s.copyWith(currentPv: v),
          ),
        ),
        DebugNumberField(
          label: 'Mana  (max ${stats.maxMana})',
          value: stats.currentMana,
          onSubmitted: (v) => DebugActions.updateHeroStats(
            ref.read,
            (s) => s.copyWith(currentMana: v),
          ),
        ),
        DebugNumberField(
          label: 'Armure',
          value: stats.armure,
          onSubmitted: (v) => DebugActions.updateHeroStats(
            ref.read,
            (s) => s.copyWith(armure: v),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: TextButton(
                onPressed: () => DebugActions.updateHeroStats(
                  ref.read,
                  (s) => s.copyWith(currentPv: s.maxPv),
                ),
                child: const Text('Soin complet'),
              ),
            ),
            Expanded(
              child: TextButton(
                onPressed: () => DebugActions.updateHeroStats(
                  ref.read,
                  (s) => s.copyWith(currentMana: s.maxMana),
                ),
                child: const Text('Mana plein'),
              ),
            ),
          ],
        ),
        const Divider(),
        Text('Ennemis (${enemies.length})'),
        for (var i = 0; i < enemies.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DebugNumberField(
                  // Le rang distingue deux ennemis du meme type.
                  label:
                      '${i + 1}. ${enemies[i].data.nameFr}'
                      '  (${enemies[i].stats.currentPv}'
                      '/${enemies[i].stats.maxPv})',
                  value: enemies[i].stats.currentPv,
                  onSubmitted: (v) =>
                      DebugActions.setEnemyHp(ref.read, enemies[i].id, v),
                ),
                Wrap(
                  children: [
                    TextButton(
                      onPressed: () =>
                          DebugActions.setEnemyHp(ref.read, enemies[i].id, 0),
                      child: const Text('0 PV'),
                    ),
                    if (DebugActions.thresholdHp(enemies[i]) case final hp?)
                      TextButton(
                        onPressed: () =>
                            DebugActions.passThreshold(ref.read, enemies[i].id),
                        child: Text('Passer le seuil ($hp PV)'),
                      ),
                    if (enemies[i].data.hatching != null)
                      TextButton(
                        onPressed: () =>
                            DebugActions.hatch(ref.read, enemies[i].id),
                        child: const Text('Eclore'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        const Text('Faire apparaitre'),
        Wrap(
          spacing: 4,
          children: [
            for (final data in catalogue)
              TextButton(
                onPressed: enemies.length < DebugActions.maxEnemiesOnBoard
                    ? () => DebugActions.spawnEnemy(ref.read, data)
                    : null,
                child: Text('+ ${data.nameFr} (tier ${data.tier})'),
              ),
          ],
        ),
        for (var i = 0; i < enemies.length; i++)
          if (enemies[i].data.traits.whereType<ChanceTrait>().isNotEmpty)
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('${i + 1}. ${enemies[i].data.nameFr} :'),
                for (final (label, chance) in const [
                  ('Trait 0 %', 0),
                  ('normal', null),
                  ('100 %', 100),
                ])
                  TextButton(
                    onPressed: () => DebugActions.setTraitChance(
                      ref.read,
                      enemies[i].id,
                      chance,
                    ),
                    child: Text(label),
                  ),
              ],
            ),
        const Divider(),
        TextButton(
          onPressed: () {
            DebugActions.killAllEnemies(ref.read);
            context.showNotification(
              'Vague videe',
              type: NotificationType.success,
            );
          },
          child: const Text('Tous les ennemis a 0 PV'),
        ),
        // Aucun `Navigator.pop()` ici : ce panneau est ancre dans l'ecran de
        // combat, pas pousse comme route. C'est le jeu qui navigue — la
        // victoire mene aux recompenses, la mort a `DeathOverlay`.
        TextButton(
          onPressed: () => DebugActions.winCombat(ref.read),
          child: const Text('Gagner le combat'),
        ),
        TextButton(
          onPressed: () => DebugActions.loseCombat(ref.read),
          child: const Text('Perdre le combat'),
        ),
        TextButton(
          onPressed: () {
            DebugActions.skipEnemyPhase(ref.read);
            context.showNotification(
              'Phase joueur forcee',
              type: NotificationType.success,
            );
          },
          child: const Text('Sauter la phase ennemie'),
        ),
        const Divider(),
        const Text('Bonus (languette de gauche)'),
        _PoseButtons(
          label: 'Heros',
          options: buffs,
          onPose: (buffId) => DebugActions.poseBuff(ref.read, buffId),
        ),
        for (var i = 0; i < enemies.length; i++)
          _PoseButtons(
            label: '${i + 1}. ${enemies[i].data.nameFr}',
            options: buffs,
            onPose: (buffId) => DebugActions.poseBuff(
              ref.read,
              buffId,
              enemyId: enemies[i].id,
            ),
          ),
        TextButton(
          onPressed: () => DebugActions.clearBuffs(ref.read),
          child: const Text('Retirer les bonus'),
        ),
        const Divider(),
        Text(
          'Marque (${DebugActions.markValue} a ${DebugActions.markTurns} tours)',
        ),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text('Heros :'),
            TextButton(
              onPressed: () => DebugActions.poseMark(ref.read),
              child: const Text('+ Marque'),
            ),
          ],
        ),
        for (var i = 0; i < enemies.length; i++)
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('${i + 1}. ${enemies[i].data.nameFr} :'),
              TextButton(
                onPressed: () =>
                    DebugActions.poseMark(ref.read, enemyId: enemies[i].id),
                child: const Text('+ Marque'),
              ),
            ],
          ),
        const Divider(),
        const Text('Charges'),
        _PoseButtons(
          label: 'Heros',
          options: chargeOptions,
          onPose: (chargeId) => DebugActions.poseCharge(ref.read, chargeId),
        ),
        for (var i = 0; i < enemies.length; i++)
          _PoseButtons(
            label: '${i + 1}. ${enemies[i].data.nameFr}',
            options: chargeOptions,
            onPose: (chargeId) => DebugActions.poseCharge(
              ref.read,
              chargeId,
              enemyId: enemies[i].id,
            ),
          ),
        TextButton(
          onPressed: () => DebugActions.clearCharges(ref.read),
          child: const Text('Retirer les charges'),
        ),
      ],
    );
  }
}

/// Une ligne des sections « Bonus » et « Charges » : un bouton « +1 » par
/// option, `(id, nom)`, pour un porteur.
class _PoseButtons extends StatelessWidget {
  final String label;
  final List<(String, String)> options;
  final void Function(String id) onPose;

  const _PoseButtons({
    required this.label,
    required this.options,
    required this.onPose,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('$label :'),
        for (final (id, name) in options)
          TextButton(
            onPressed: () => onPose(id),
            child: Text('+1 $name'),
          ),
      ],
    );
  }
}
