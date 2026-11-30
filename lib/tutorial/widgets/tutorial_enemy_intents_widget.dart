import 'package:flutter/material.dart';

import '../../game/systems/intent_texts.dart';
import '../../l10n/app_localizations.dart';
import '../../models/data/card_data.dart';
import '../../models/enemy_intent.dart';
import '../../ui/widgets/hud/intent_pip_chip.dart';
import '../tutorial_engine.dart';
import 'tutorial_scene_painters.dart';

/// Le libellé bilingue d'un palier d'attaque, dans l'ordre des paliers. Son
/// icône, sa couleur et ses bornes se lisent sur `IntentKind` et `IntentPips`,
/// jamais recopiées ici (spec P-05 vague 3, A8).
class _IntentTierLegend {
  final String labelFr;
  final String labelEn;

  const _IntentTierLegend(this.labelFr, this.labelEn);
}

/// Étape 11 — les intentions ennemies, sur un schéma de la scène neuve.
///
/// Un ennemi schématique sur le sol de la scène, ses pastilles d'intention
/// (`IntentPipChip`, bâties par `IntentPips.of`) au-dessus de sa barre de PV,
/// comme en combat. La légende des paliers d'attaque lit `IntentKind` et
/// `IntentPips` : les icônes, couleurs et bornes de chaque ligne ne sont
/// jamais recopiées ici.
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

  /// Le schéma : un ennemi sur le sol de la scène, sa pastille d'intention
  /// au-dessus de sa marque de tier et de sa barre de PV.
  Widget _scheme(AppLocalizations l10n) {
    final pips = IntentPips.of(
      EnemyIntent([
        EnemyEffect(
          CardEffect(type: 'damage', value: 8),
          EnemyEffectTarget.hero,
        ),
      ]),
      skipped: false,
      l10n: l10n,
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: CustomPaint(
        painter: const SceneBackdropPainter(horizon: 0.72),
        child: SizedBox(
          width: 250,
          height: 200,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [for (final pip in pips) IntentPipChip(pip)],
              ),
              const Icon(Icons.diamond, color: Colors.amber, size: 12),
              const SizedBox(height: 2),
              Container(
                width: 110,
                height: 14,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFD64541),
                  borderRadius: BorderRadius.circular(3),
                ),
                child: const Text(
                  '21/28',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: 64,
                height: 90,
                child: CustomPaint(
                  painter: const SilhouettePainter(
                    pathOf: creatureSilhouettePath,
                    color: enemySilhouetteColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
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
    final l10n = AppLocalizations.of(context)!;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(
            isFrench
                ? 'Leur intention s\'affiche au-dessus de leur barre de PV :'
                : 'Their intent shows above their HP bar:',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          _scheme(l10n),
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
