import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';

import 'book_button.dart';
import 'book_style.dart';
import 'score_frame.dart';

/// La suite (biomes, vague 7, M177) : une page déchirée du livre, qui dit qui
/// attendra le joueur et garde son score.
class ScoreSequelPage extends StatelessWidget {
  /// Le genre du boss de la prochaine run.
  final String bossGender;
  final int score;
  final VoidCallback onLeave;

  const ScoreSequelPage({
    super.key,
    required this.bossGender,
    required this.score,
    required this.onLeave,
  });

  static const double _width = 42 * bookUnit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ScoreFrame(
      left: 6 * bookUnit,
      top: 31 * bookUnit,
      bandShare: 0.33,
      builder: (context, _) => Transform.rotate(
        angle: -1.5 * pi / 180,
        child: ClipPath(
          clipper: const _TornEdge(),
          child: Container(
            width: _width,
            padding: const EdgeInsets.fromLTRB(3, 2.6, 3, 1.4) * bookUnit,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(-0.1, -1),
                end: Alignment(0.1, 1),
                colors: [BookColors.paperLight, BookColors.tornPaper],
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.scoresNextBoss(bossGender),
                  style: BookText.heading(2.9).copyWith(height: 1.12),
                ),
                const SizedBox(height: bookUnit),
                Text(l10n.scoresFinal(score), style: BookText.hand(1.8)),
                Align(
                  alignment: Alignment.centerRight,
                  child: BookButton(
                    label: l10n.scoresHome,
                    onPressed: onLeave,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Le haut de la page, arraché au livre.
class _TornEdge extends CustomClipper<Path> {
  const _TornEdge();

  static const List<Offset> _corners = [
    Offset(0, 0.03),
    Offset(0.07, 0),
    Offset(0.18, 0.02),
    Offset(0.31, 0),
    Offset(0.46, 0.03),
    Offset(0.6, 0),
    Offset(0.74, 0.02),
    Offset(0.88, 0),
    Offset(1, 0.03),
    Offset(1, 1),
    Offset(0, 1),
  ];

  @override
  Path getClip(Size size) => Path()
    ..addPolygon(
      [for (final corner in _corners) corner.scale(size.width, size.height)],
      true,
    );

  @override
  bool shouldReclip(_TornEdge oldClipper) => false;
}
