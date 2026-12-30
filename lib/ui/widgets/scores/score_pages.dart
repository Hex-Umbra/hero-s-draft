import 'package:material_ui/material_ui.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';

import '../../../game/systems/score_book_rules.dart';
import '../../../models/data/enemy_data.dart';
import '../../../models/data/hero_data.dart';
import '../../../models/data/location_data.dart';
import '../../../models/run_score.dart';
import '../../../models/run_stats.dart';
import 'book_style.dart';
import 'decor_picture.dart';
import 'ink_line.dart';

/// La page du héros (biomes, vague 6, W37) : son portrait, les chiffres de la
/// run et les lieux de sa dernière boucle.
class ScoreHeroPage extends StatelessWidget {
  final HeroData hero;
  final int level;
  final RunStats stats;
  final int relics;
  final int deckSize;
  final List<LocationAssets> locations;

  /// L'ordre de la dernière boucle, qui range les statues du dernier lieu.
  final List<String> order;

  const ScoreHeroPage({
    super.key,
    required this.hero,
    required this.level,
    required this.stats,
    required this.relics,
    required this.deckSize,
    required this.locations,
    required this.order,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final (:hours, :minutes) = ScoreBookRules.hoursAndMinutes(stats.playTime);
    final lines = [
      (
        l10n.scoresPlayTime,
        hours == 0
            ? l10n.scoresPlayTimeMinutes(minutes)
            : l10n.scoresPlayTimeValue(hours, '$minutes'.padLeft(2, '0')),
      ),
      (l10n.scoresTurns, l10n.scoresNumber(stats.turns)),
      (l10n.scoresCardsPlayed, l10n.scoresNumber(stats.cardsPlayed)),
      (l10n.scoresDamageDealt, l10n.scoresNumber(stats.damageDealt)),
      (l10n.scoresDamageTaken, l10n.scoresNumber(stats.damageTaken)),
      (l10n.scoresBiggestHit, l10n.scoresNumber(stats.biggestHit)),
      (l10n.scoresGoldGained, l10n.scoresNumber(stats.goldGained)),
      (l10n.scoresRelics, l10n.scoresNumber(relics)),
      (l10n.scoresDeckSize, l10n.scoresNumber(deckSize)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: _Fitted(
                l10n.scoresHero(hero.getName(locale)),
                BookText.heading(2.1),
              ),
            ),
            const SizedBox(width: bookUnit),
            Text(l10n.scoresLevel(level), style: BookText.hand(1.8)),
          ],
        ),
        const Padding(
          padding: EdgeInsets.only(top: 0.7 * bookUnit),
          child: _Rule(),
        ),
        Expanded(
          child: Row(
            children: [
              SizedBox(
                width: 20.5 * bookUnit,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: bookUnit),
                  child: Image.asset(
                    hero.menuSprite,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.none,
                  ),
                ),
              ),
              const SizedBox(width: 1.6 * bookUnit),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 0.95 * bookUnit,
                  children: [
                    for (final (label, value) in lines)
                      InkLine(
                        label: label,
                        value: value,
                        size: 1.62,
                        valueSize: 1.62,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        _Fitted(l10n.scoresPlaces, BookText.heading(2.1)),
        const SizedBox(height: 1.4 * bookUnit),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: bookUnit,
          children: [
            for (final location in locations)
              Expanded(child: _place(location, locale)),
          ],
        ),
      ],
    );
  }

  Widget _place(LocationAssets location, String locale) => Column(
        children: [
          _photoBorder(
            0.1,
            BookColors.photoEdge,
            _photoBorder(
              0.2,
              BookColors.photoMat,
              _photoBorder(
                0.1,
                BookColors.photoEdge,
                FittedBox(
                  child: DecorPicture(
                    location: location,
                    order: order,
                    filterQuality: FilterQuality.medium,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 0.4 * bookUnit),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(location.getName(locale), style: BookText.hand(1)),
          ),
        ],
      );

  static Widget _photoBorder(double width, Color color, Widget child) =>
      Container(
        color: color,
        padding: EdgeInsets.all(width * bookUnit),
        child: child,
      );
}

/// La page du score (biomes, vague 6, W37) : une ligne par source, écrite
/// jusqu'où en est [moment], le total, et le bouton qui ferme le livre.
class ScoreTotalPage extends StatelessWidget {
  final RunScore score;
  final ScoreBookMoment moment;

  /// Le boss vaincu ; nul si le jeu n'en a pas.
  final EnemyData? boss;
  final bool isDebugRun;
  final VoidCallback onClose;

  const ScoreTotalPage({
    super.key,
    required this.score,
    required this.moment,
    required this.boss,
    required this.isDebugRun,
    required this.onClose,
  });

  /// Ce qui se lit d'une ligne avant qu'elle ne s'écrive, et la vitesse à
  /// laquelle l'encre prend ensuite.
  static const double _faint = 0.15;
  static const double _inkSpeed = 4;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Fitted(l10n.scoresTitle, BookText.heading(3.1)),
        const SizedBox(height: 0.8 * bookUnit),
        if (boss case final boss?)
          _Fitted(
            l10n.scoresFreed(boss.genderFr, boss.getName(locale)),
            BookText.hand(1.8),
          ),
        const SizedBox(height: 2.4 * bookUnit),
        for (final (i, line) in score.lines.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 1.35 * bookUnit),
            child: Opacity(
              opacity: _faint +
                  (1 - _faint) * (moment.lineShare(i) * _inkSpeed).clamp(0, 1),
              child: InkLine(
                label: _labelOf(l10n, line.source),
                note: _noteOf(l10n, line),
                value: l10n.scoresNumber(moment.pointsOf(score, i)),
                size: 1.95,
                valueSize: 2.2,
              ),
            ),
          ),
        const SizedBox(height: 0.85 * bookUnit),
        const _Rule(),
        const SizedBox(height: 0.12 * bookUnit),
        const _Rule(),
        const SizedBox(height: 1.4 * bookUnit),
        FittedRow(
          children: [
            Text(l10n.scoresTotal, style: BookText.heading(2.8)),
            const SizedBox(width: 2 * bookUnit),
            const Spacer(),
            Text(
              l10n.scoresNumber(moment.totalOf(score)),
              style: BookText.display(8.2),
            ),
          ],
        ),
        const Spacer(),
        Row(
          children: [
            if (isDebugRun)
              Text(l10n.scoresDebugRun, style: BookText.hand(1.8)),
            const Spacer(),
            TextButton(
              onPressed: onClose,
              style: TextButton.styleFrom(
                foregroundColor: BookColors.action,
                padding: const EdgeInsets.all(bookUnit),
              ),
              child: Text(
                l10n.scoresClose,
                style: BookText.hand(2.3, color: BookColors.action),
              ),
            ),
          ],
        ),
      ],
    );
  }

  static String _labelOf(AppLocalizations l10n, ScoreSource source) =>
      switch (source) {
        ScoreSource.finalBoss => l10n.scoresFinalBoss,
        ScoreSource.loop => l10n.scoresLoops,
        ScoreSource.boss => l10n.scoresBosses,
        ScoreSource.elite => l10n.scoresElites,
        ScoreSource.enemy => l10n.scoresEnemies,
      };

  /// Le détail d'une ligne, « 20 × 100 » ; rien pour le boss de la finale, qui
  /// ne tombe qu'une fois.
  static String? _noteOf(AppLocalizations l10n, ScoreLine line) =>
      switch (line) {
        ScoreLine(source: ScoreSource.finalBoss) => null,
        ScoreLine(source: ScoreSource.loop, count: 0) => l10n.scoresNoLoop,
        _ => l10n.scoresCount(line.count, line.points),
      };
}

/// Un texte sur une ligne, à gauche, qui rétrécit plutôt que de déborder.
class _Fitted extends StatelessWidget {
  final String text;
  final TextStyle style;

  const _Fitted(this.text, this.style);

  @override
  Widget build(BuildContext context) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(text, style: style),
      );
}

class _Rule extends StatelessWidget {
  const _Rule();

  @override
  Widget build(BuildContext context) => const ColoredBox(
        color: BookColors.rule,
        child: SizedBox(height: 0.12 * bookUnit),
      );
}
