import 'package:flutter/material.dart';

import '../../models/data/card_data.dart';
import '../../models/enemy_instance.dart';
import '../../models/enemy_intent.dart';
import '../../models/entity_stats.dart';
import '../../ui/widgets/hud/enemy_intents_panel.dart';
import '../../ui/widgets/hud/intent_pips.dart';
import '../tutorial_engine.dart';

/// Le libellé bilingue d'un palier d'attaque, dans l'ordre des paliers. Son
/// icône, sa couleur et ses bornes se lisent sur `IntentKind` et `IntentPips`,
/// jamais recopiées ici (spec P-05 vague 3, A8).
class _IntentTierLegend {
  final String labelFr;
  final String labelEn;

  const _IntentTierLegend(this.labelFr, this.labelEn);
}

/// Étape 11 — les intentions ennemies, sur le vrai panneau du HUD.
///
/// Le panneau réellement affiché en combat (`EnemyIntentsPanel`) est
/// réutilisé tel quel, avec quatre `EnemyInstance` fixtures qui ne varient
/// que par la valeur de leur intention (4, 8, 15, 22). `effectiveIntent`
/// range chacune dans un des quatre paliers d'attaque réels : les icônes,
/// couleurs et valeurs de chaque ligne, comme les libellés de leur
/// infobulle, viennent du panneau lui-même, jamais d'une copie locale.
class TutorialEnemyIntentsWidget extends StatelessWidget {
  final TutorialEngine engine;
  const TutorialEnemyIntentsWidget({super.key, required this.engine});

  static const List<_IntentTierLegend> _tiers = [
    _IntentTierLegend('Rapide', 'Quick'),
    _IntentTierLegend('Attaque', 'Attack'),
    _IntentTierLegend('Lourde', 'Heavy'),
    _IntentTierLegend('Dévastatrice', 'Devastating'),
  ];

  /// Les bornes de chaque palier d'attaque, en texte, lues sur [thresholds] :
  /// la première sous le premier seuil, la dernière à partir du dernier.
  static List<String> attackRanges(List<int> thresholds) => [
        '< ${thresholds.first}',
        for (var i = 1; i < thresholds.length; i++)
          '${thresholds[i - 1]}–${thresholds[i] - 1}',
        '≥ ${thresholds.last}',
      ];

  /// Ennemi d'entraînement dont l'intention d'attaque affichée vaut [value].
  ///
  /// `might: data.baseDamage` annule le multiplicateur de mise à l'échelle
  /// d'`EnemyInstance.effectiveIntent` (`stats.might / data.baseDamage`) :
  /// la valeur rendue par le panneau est bien [value].
  EnemyInstance _sample(int value) {
    final data = engine.fixtures.trainingEnemy;
    return EnemyInstance(
      data: data,
      stats: EntityStats(
        maxPv: data.maxHp,
        currentPv: data.maxHp,
        armure: 0,
        might: data.baseDamage,
      ),
      currentIntent: EnemyIntent([
        EnemyEffect(
          CardEffect(type: 'damage', value: value),
          EnemyEffectTarget.hero,
        ),
      ]),
    );
  }

  /// La ligne du palier d'indice [index] : son icône et sa couleur sont celles
  /// d'une attaque à sa borne basse.
  Widget _legendRow(bool isFrench, _IntentTierLegend tier, int index) {
    final label = isFrench ? tier.labelFr : tier.labelEn;
    final lower = [0, ...IntentKind.attackThresholds][index];
    final (icon, color) = IntentPips.visuals(IntentKind.ofDamage(lower));
    final range = attackRanges(IntentKind.attackThresholds)[index];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
          Text(
            range,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isFrench = Localizations.localeOf(context).languageCode == 'fr';
    final enemies = [4, 8, 15, 22].map(_sample).toList();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(
            isFrench
                ? 'Le panneau réel (normalement en bas à droite) :'
                : 'The real panel (normally bottom-right):',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          EnemyIntentsPanel(enemies: enemies),
          const SizedBox(height: 20),
          Container(
            width: 250,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B).withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFF334155).withValues(alpha: 0.5),
                width: 1.2,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isFrench ? 'Paliers d\'attaque' : 'Attack tiers',
                  style: const TextStyle(
                    color: Colors.amberAccent,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                ),
                const Divider(color: Colors.white12, height: 14),
                for (final (i, tier) in _tiers.indexed) _legendRow(isFrench, tier, i),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
