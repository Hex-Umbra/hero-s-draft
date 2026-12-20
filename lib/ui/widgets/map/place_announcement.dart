import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../game/controllers/run_controller.dart';
import '../../../game/controllers/run_location_providers.dart';

/// Le nom du lieu, en grand, quand l'acte s'ouvre (biomes, vague 2, C35, M45) :
/// une fois par acte, sans rien verrouiller ni prendre un clic.
///
/// Elle attend que la carte soit l'écran du dessus, sans choix de niveau : la
/// carte reste montée sous le combat, où l'acte suivant s'ouvre. Couverte en
/// route, elle s'arrête là, et ne reprend pas au retour.
class PlaceAnnouncement extends ConsumerStatefulWidget {
  const PlaceAnnouncement({super.key});

  @override
  ConsumerState<PlaceAnnouncement> createState() => _PlaceAnnouncementState();
}

class _PlaceAnnouncementState extends ConsumerState<PlaceAnnouncement>
    with SingleTickerProviderStateMixin {
  static const Color _paper = Color(0xFFF3DDB3);

  /// L'attente, la montée, la pleine lecture et la sortie, en millisecondes.
  static final Animatable<double> _fade = TweenSequence<double>([
    TweenSequenceItem(tween: ConstantTween(0), weight: 300),
    TweenSequenceItem(tween: Tween(begin: 0, end: 1), weight: 350),
    TweenSequenceItem(tween: ConstantTween(1), weight: 1650),
    TweenSequenceItem(tween: Tween(begin: 1, end: 0), weight: 600),
  ]);

  late final AnimationController _controller;
  late final Animation<double> _opacity;

  /// Rien ne couvre la carte, au dernier `build`.
  bool _uncovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2900),
      // Les animations réduites du système la couperaient à un vingtième de
      // sa durée : le nom ne se lirait plus, et rien n'y bouge.
      animationBehavior: AnimationBehavior.preserve,
    );
    _opacity = _controller.drive(_fade);
  }

  void _start() {
    if (!mounted || !_uncovered || ref.read(runProvider).actAnnounced) return;
    ref.read(runProvider.notifier).announceAct();
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final place = ref.watch(currentLocationProvider);
    final announced = ref.watch(runProvider.select((run) => run.actAnnounced));
    final choosing =
        ref.watch(runProvider.select((run) => run.hasPendingChoice));

    _uncovered = !choosing && (ModalRoute.isCurrentOf(context) ?? true);
    if (!_uncovered) _controller.reset();
    if (place == null) return const SizedBox.shrink();
    if (_uncovered && !announced) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _start());
    }

    // Entre la légende et les stats ; d'un bord à l'autre sur un écran étroit.
    final width = MediaQuery.sizeOf(context).width;
    final maxWidth = width > 700 ? (width - 500).clamp(0.0, 700.0) : width - 60;

    return IgnorePointer(
      child: FadeTransition(
        opacity: _opacity,
        child: Align(
          alignment: const Alignment(0, -0.42),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: DecoratedBox(
              decoration: const BoxDecoration(
                boxShadow: [
                  BoxShadow(color: _paper, blurRadius: 34, spreadRadius: 2),
                  BoxShadow(color: _paper, blurRadius: 60, spreadRadius: 6),
                ],
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  place.getName(Localizations.localeOf(context).languageCode),
                  maxLines: 1,
                  style: const TextStyle(
                    color: Color(0xFF4A3728),
                    fontSize: 76,
                    height: 1.15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
