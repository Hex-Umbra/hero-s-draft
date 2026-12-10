import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../game/controllers/hero_selection_controller.dart';
import '../../../game/systems/hero_selection.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/data/hero_data.dart';
import '../../../models/data/hero_skills_link.dart';
import '../../../models/data/model_extensions.dart';
import '../class_identity.dart';
import 'passive_card.dart';
import 'signature_table.dart';

/// Le fond de la fiche (`--g-card`, `retenue.html:8`).
const Color _sheetCard = Color(0xFF262A38);

/// Le fond d'une carte de statistique, en bas (`retenue.html:239`).
const Color _statDepth = Color(0xFF0D1020);

/// L'orange de la Puissance (`.might`, `retenue.html:64`).
const Color _mightInk = Color(0xFFFFB74D);

/// La fiche du héros choisi, au centre de la scène (spec P-05 vague 4 bis,
/// §4.2, B148 à B151), en coordonnées de la fiche : le halo et l'ombre du
/// portrait, le nom, l'orientation et la Puissance sous lui ; à droite, les
/// statistiques, les passifs et les signatures. Le portrait n'en est pas : la
/// scène le dessine, seul repère où il se cale au pixel physique (D6).
class HeroSheet extends ConsumerWidget {
  const HeroSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(heroSelectionProvider);
    final hero = selection.hero;
    final color = ClassIdentity.colorOf(hero);
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final hasSignatures = hero.getSignatures(selection.registry).isNotEmpty;
    final stats = heroStats(hero);
    final label = TextStyle(
      fontSize: 13.5,
      fontWeight: FontWeight.w500,
      color: color,
    );

    return Container(
      width: 910,
      height: 988,
      decoration: BoxDecoration(
        color: _sheetCard,
        border: Border.all(color: color, width: 2),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.45), blurRadius: 22),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          children: [
            // Le halo du portrait : une ellipse de 70 % × 40 % du tiers
            // gauche, centrée à 46 % de sa hauteur.
            Positioned(
              left: 0,
              top: 0,
              width: 350,
              height: 988,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.08),
                    radius: 0.7,
                    colors: [color.withValues(alpha: 0.3), Colors.transparent],
                    stops: const [0, 0.7],
                    transform: const _VerticalStretch(
                      Alignment(0, -0.08),
                      0.4 * 988 / (0.7 * 350),
                    ),
                  ),
                ),
              ),
            ),
            // L'ombre au sol, sur laquelle la scène pose les pieds du héros.
            Positioned(
              left: 46,
              top: 590,
              width: 260,
              height: 26,
              child: ClipOval(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      // L'ellipse du coin le plus loin, à la proportion de
                      // la boîte : `radial-gradient(#000a, #0000 70%)`.
                      radius: 130 * 1.4142135623730951 / 26,
                      colors: const [Color(0xAA000000), Color(0x00000000)],
                      stops: const [0, 0.7],
                      transform: const _VerticalStretch(
                        Alignment.center,
                        26 / 260,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 24,
              top: 640,
              width: 310,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    hero.getName(locale),
                    style: TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 42 * 0.02,
                      color: color,
                      shadows: const [
                        Shadow(offset: Offset(0, 2), blurRadius: 8),
                        Shadow(blurRadius: 2),
                      ],
                    ),
                  ),
                  Text(
                    hero.getDescription(locale),
                    style: TextStyle(
                      fontSize: 16,
                      fontStyle: FontStyle.italic,
                      color: Colors.white.withValues(alpha: 0.69),
                    ),
                  ),
                  const SizedBox(height: 12),
                  MightBlock(hero: hero),
                ],
              ),
            ),
            Positioned(
              left: 350,
              top: 22,
              width: 536,
              height: 944,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        for (final (i, entry) in stats.indexed) ...[
                          if (i > 0) const SizedBox(width: 12),
                          Expanded(
                            child: StatCard(
                              stat: entry.stat,
                              value: entry.value,
                            ),
                          ),
                        ],
                      ],
                    ),
                    // Une classe sans passif n'en montre ni carte ni titre
                    // (A5), comme la page étroite.
                    if (selection.passives.isNotEmpty) ...[
                      const SizedBox(height: 12 + 8),
                      Text(l10n.heroSelectPassivesLabel, style: label),
                      // L'écart de la colonne, puis les 12 de la maquette
                      // au-dessus des cartes : la carte cochée, levée de 10,
                      // reste sous le titre.
                      const SizedBox(height: 12 + 12),
                    ],
                    const PassiveCardsGrid(),
                    if (hasSignatures) ...[
                      const SizedBox(height: 12 + 14),
                      Text(l10n.signatures, style: label),
                      const SizedBox(height: 8),
                      const SignatureTable(),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Étire un dégradé radial en hauteur autour de [center] : CSS le dessine en
/// ellipse, `RadialGradient` en cercle.
class _VerticalStretch extends GradientTransform {
  final Alignment center;
  final double factor;

  const _VerticalStretch(this.center, this.factor);

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final pivot = center.withinRect(bounds);
    return Matrix4.translationValues(pivot.dx, pivot.dy, 0)
      ..multiply(Matrix4.diagonal3Values(1, factor, 1))
      ..multiply(Matrix4.translationValues(-pivot.dx, -pivot.dy, 0));
  }
}

/// Ce que renforce la Puissance de la classe, puis ce que la classe convertit
/// (A22, B162) : généré depuis `mightTargets` et `statRules`, jamais écrit
/// classe par classe (ADR-090).
class MightBlock extends StatelessWidget {
  final HeroData hero;

  const MightBlock({super.key, required this.hero});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const ink = TextStyle(fontSize: 12.5, color: _mightInk);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(hero.mightTargets.sentence(l10n), style: ink),
          for (final rule in hero.statRules) ...[
            const SizedBox(height: 4),
            Text(
              rule.describe(l10n),
              style: ink.copyWith(fontStyle: FontStyle.italic),
            ),
          ],
        ],
      ),
    );
  }
}

/// Une carte de statistique de départ (B149, A21) : l'icône et la couleur de
/// l'écran d'avant, la valeur, le nom en capitales.
class StatCard extends StatelessWidget {
  final HeroStat stat;
  final int value;

  const StatCard({super.key, required this.stat, required this.value});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (icon, tint, name) = switch (stat) {
      HeroStat.maxHp => (Icons.favorite, Colors.redAccent, l10n.heroStatMaxHp),
      HeroStat.mana => (
          Icons.diamond_rounded,
          Colors.cyanAccent,
          l10n.heroStatMana,
        ),
      HeroStat.mastery => (
          Icons.shield_outlined,
          Colors.lightBlueAccent,
          l10n.heroStatMastery,
        ),
      HeroStat.crit => (
          Icons.bolt_outlined,
          Colors.redAccent,
          l10n.heroStatCrit,
        ),
      HeroStat.luck => (
          Icons.casino_outlined,
          Colors.amberAccent,
          l10n.heroStatLuck,
        ),
    };
    return Container(
      height: 118,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.07),
            _statDepth.withValues(alpha: 0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.19),
          width: 1.5,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 28, color: tint),
          const SizedBox(height: 2),
          Text(
            stat == HeroStat.crit ? l10n.intentPercent(value) : '$value',
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            name.toUpperCase(),
            style: TextStyle(
              fontSize: 12,
              letterSpacing: 12 * 0.06,
              color: Colors.white.withValues(alpha: 0.72),
            ),
          ),
        ],
      ),
    );
  }
}
