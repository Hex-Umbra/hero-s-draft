import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import '../../../game/systems/hud_layout.dart';
import '../../../game/systems/mana_reserve.dart';
import 'hud_text.dart';

/// Le sceau de fin de tour, le compteur au-dessus, les avertissements de mana
/// au-dessus du compteur (spec P-05 vague 3 bis, §7.2, B121, B126) : le
/// symétrique de l'orbe. Inactif — tour ennemi, animation d'une carte —, il
/// est estompé, désaturé et ne prend aucun appui ; le premier clic avec du
/// mana restant montre l'avertissement, le second confirme (`GameScreen`).
/// Seul son disque prend l'appui.
class EndTurnSeal extends StatelessWidget {
  const EndTurnSeal({
    super.key,
    required this.layout,
    required this.canEndTurn,
    required this.onEndTurnTap,
    required this.showManaWarning,
    required this.showRemainingManaWarning,
    required this.turnCount,
    this.reservePreview,
  });

  final HudLayout layout;
  final bool canEndTurn;
  final VoidCallback onEndTurnTap;
  final bool showManaWarning;
  final bool showRemainingManaWarning;
  final int turnCount;
  final ManaReservePreview? reservePreview;

  static const List<double> _greyscale = [
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0, 0, 0, 1, 0,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final u = layout.u;
    final c = layout.sealCenter;
    final r = layout.sealRadius;
    final label = l10n.endTurn.toUpperCase();
    final cut = label.lastIndexOf(' ');
    final preview = reservePreview;
    final String? warning = showManaWarning
        ? l10n.manaWarning
        : showRemainingManaWarning
            ? preview == null
                ? l10n.remainingManaWarning
                : preview.capped
                    ? l10n.manaReserveFullWarning(preview.banked)
                    : l10n.manaReserveWarning(preview.banked)
            : null;
    final warningColor = showManaWarning || preview != null
        ? Colors.cyanAccent
        : Colors.amberAccent;

    Widget seal = SizedBox(
      width: 2 * (r + 6 * u),
      height: 2 * (r + 6 * u),
      child: CustomPaint(
        painter: _SealPainter(radius: r, spike: 6 * u, ring: 10 * u),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (cut > 0) HudText(label.substring(0, cut), size: 17 * u, color: const Color(0xFFFFECD2)),
              HudText(
                cut > 0 ? label.substring(cut + 1) : label,
                size: 21 * u,
                color: const Color(0xFFFFECD2),
              ),
            ],
          ),
        ),
      ),
    );
    if (!canEndTurn) {
      seal = Opacity(
        opacity: 0.5,
        child: ColorFiltered(
          colorFilter: const ColorFilter.matrix(_greyscale),
          child: seal,
        ),
      );
    }

    return Positioned.fill(
      child: Stack(
        children: [
          Positioned(
            left: c.dx - r - 6 * u,
            top: c.dy - r - 6 * u,
            child: IgnorePointer(child: seal),
          ),
          // Le disque seul prend l'appui ; les pointes se dessinent sans lui.
          Positioned(
            left: c.dx - r,
            top: c.dy - r,
            child: IgnorePointer(
              ignoring: !canEndTurn,
              child: ClipOval(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onEndTurnTap,
                  child: SizedBox(width: 2 * r, height: 2 * r),
                ),
              ),
            ),
          ),
          HudCentered(
            center: layout.turnCounterCenter,
            child: HudText(l10n.turnCount(turnCount), size: 16 * u, color: HudText.muted),
          ),
          if (warning != null)
            Positioned(
              left: c.dx - 85 * u,
              bottom: MediaQuery.sizeOf(context).height -
                  layout.turnCounterCenter.dy +
                  20 * u,
              child: IgnorePointer(
                child: Container(
                  width: 170 * u,
                  padding: EdgeInsets.all(10 * u),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E2C).withAlpha(245),
                    borderRadius: BorderRadius.circular(12 * u),
                    border: Border.all(color: warningColor.withAlpha(200), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(150),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Text(
                    warning,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12 * u,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Le sceau (`maquette_interfaces.py:249-255`) : vingt-quatre pointes, rayons
/// [radius] et [radius] + [spike] en alternance, et un cercle intérieur.
class _SealPainter extends CustomPainter {
  const _SealPainter({required this.radius, required this.spike, required this.ring});

  final double radius;
  final double spike;
  final double ring;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final path = Path();
    for (var k = 0; k < 24; k++) {
      final rr = radius + (k.isOdd ? spike : 0);
      final point = center + Offset(rr * cos(k * pi / 12), rr * sin(k * pi / 12));
      k == 0 ? path.moveTo(point.dx, point.dy) : path.lineTo(point.dx, point.dy);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = const Color(0xFF821E1E));
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0xFFDC966E),
    );
    canvas.drawCircle(
      center,
      radius - ring,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xFFDC966E),
    );
  }

  @override
  bool shouldRepaint(_SealPainter old) =>
      old.radius != radius || old.spike != spike || old.ring != ring;
}
