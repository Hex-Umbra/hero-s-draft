import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../game/controllers/debug_run_controller.dart';
import '../../game/controllers/flash_setting_controller.dart';
import '../../game/controllers/run_controller.dart';
import '../../game/systems/flash_rules.dart';
import '../../game/systems/hud_layout.dart';
import '../../game/systems/portal_shape.dart';
import '../../l10n/app_localizations.dart';
import '../../services/audio/audio_providers.dart';
import '../../services/audio/game_moment.dart';
import '../widgets/debug/debug_drawer.dart';
import '../widgets/map/dialogs/relics_dialog.dart';
import '../widgets/portal/portal_choice.dart';
import '../widgets/portal/portal_painter.dart';
import '../widgets/portal/portal_scene.dart';
import '../widgets/portal/portal_stage.dart';
import 'deck_screen.dart';

/// Le choix de fin de boucle, dans l'arène du boss vaincu (biomes, vague 6,
/// W10, M153) : à gauche le lieu suivant, à droite la finale. Le choix s'écrit à
/// l'appui, sans retour ; l'ouverture grandit ensuite jusqu'à remplir l'écran.
///
/// La carte le monte à sa place tant que le choix attend, et le retire.
class PortalScreen extends ConsumerStatefulWidget {
  const PortalScreen({
    super.key,
    required this.resumed,
    required this.onPassed,
    required this.onDone,
    required this.onPause,
  });

  /// Vrai pour une partie reprise devant le choix : les ouvertures sont déjà là.
  final bool resumed;

  /// Le passage remplit l'écran : la carte peut se monter dessous.
  final VoidCallback onPassed;

  /// Il n'y a plus rien à montrer.
  final VoidCallback onDone;

  final VoidCallback onPause;

  @override
  ConsumerState<PortalScreen> createState() => _PortalScreenState();
}

class _PortalScreenState extends ConsumerState<PortalScreen>
    with TickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  late final AnimationController _leaving = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  );

  PortalStage? _stage;
  PortalLayout? _layout;
  PortalSide? _shown;
  bool _ready = false;
  bool _chosen = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _layout = PortalLayout.of(
      MediaQuery.sizeOf(context),
      devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
    );
  }

  @override
  void dispose() {
    _ticker.dispose();
    _leaving.dispose();
    _stage?.dispose();
    super.dispose();
  }

  PortalStage _open(PortalScene scene) {
    final stage = PortalStage(
      scene: scene,
      alreadyOpen: widget.resumed,
      still: MediaQuery.disableAnimationsOf(context),
      flash: flashPlayOf(FlashCue.portal, ref.read(flashSettingProvider)),
    )..advance(Duration.zero, _layout!);
    _ready = stage.isReady;
    _ticker.start();
    return stage;
  }

  void _tick(Duration elapsed) {
    final stage = _stage!..advance(elapsed, _layout!);
    if (stage.isReady && !_ready) setState(() => _ready = true);
    if (!stage.isPassed) return;
    _ticker.stop();
    widget.onPassed();
    _leaving.forward().whenComplete(() {
      if (mounted) widget.onDone();
    });
  }

  void _show(PortalSide? side) {
    if (_chosen || _shown == side) return;
    setState(() => _shown = side);
    _stage?.lit = side;
  }

  void _hide(PortalSide side) {
    if (_shown == side) _show(null);
  }

  void _enter(PortalSide side) {
    if (_chosen) return;
    setState(() => _chosen = true);
    ref.read(audioDirectorProvider).onMoment(GameMoment.mapNodeSelect);
    _stage!.pass(side);
    final run = ref.read(runProvider.notifier);
    switch (side) {
      case PortalSide.next:
        run.continueLoop();
      case PortalSide.finale:
        run.enterFinale();
    }
  }

  PortalTexts _textsOf(PortalSide side, PortalScene scene) {
    final l10n = AppLocalizations.of(context)!;
    final forecast = scene.forecast;
    // Le nom du lieu porte son article, en minuscule dans la phrase.
    final name = scene.nextPlace.getName(l10n.localeName);
    final place = name[0].toLowerCase() + name.substring(1);
    return switch (side) {
      PortalSide.next => (
          title: l10n.portalContinue,
          subtitle: l10n.portalContinueHint(place),
          gains: l10n.portalContinueGains('${scene.places}', scene.loopPoints),
          risks: l10n.portalContinueRisks(
            forecast.bossHp,
            forecast.bossHpNextLoop,
            forecast.blowRisePercent,
          ),
        ),
      PortalSide.finale => (
          title: l10n.portalEnter,
          subtitle: l10n.portalEnterHint,
          gains: l10n.portalEnterGains,
          risks: l10n.portalEnterRisks('${forecast.floors}', forecast.bossHp),
        ),
    };
  }

  /// La pause, le deck et les reliques, à consulter : rien ne s'y change (M153).
  Widget _icons(AppLocalizations l10n) {
    final layout = HudLayout.of(MediaQuery.sizeOf(context));
    final icons = [
      (Icons.pause_circle_outline, Colors.white, null, widget.onPause),
      (
        Icons.style,
        Colors.amber,
        l10n.myDeck,
        () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const DeckScreen(allowMerge: false),
              ),
            ),
      ),
      (
        Icons.inventory_2,
        Colors.amber,
        l10n.relics,
        () => RelicsDialog.show(context),
      ),
    ];
    return Stack(
      children: [
        for (final (i, (icon, color, tooltip, onPressed)) in icons.indexed)
          Positioned(
            left: layout.topIconCenters[i].dx - hudTopIconHalfTarget,
            top: layout.topIconCenters[i].dy - hudTopIconHalfTarget,
            child: IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(
                width: 2 * hudTopIconHalfTarget,
                height: 2 * hudTopIconHalfTarget,
              ),
              icon: Icon(icon, color: color, size: 26 * layout.u),
              tooltip: tooltip,
              onPressed: onPressed,
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // Un acte ouvert sans passer par une ouverture, au debug, retire le portail.
    ref.listen(runProvider.select((run) => run.awaitsLoopChoice), (_, awaits) {
      if (!awaits && !_chosen) widget.onDone();
    });

    final scene = ref.watch(portalSceneProvider).valueOrNull;
    if (scene == null) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) widget.onPause();
        },
        child: const ColoredBox(color: Colors.black, child: SizedBox.expand()),
      );
    }

    final stage = _stage ??= _open(scene);
    final layout = _layout!;
    final l10n = AppLocalizations.of(context)!;
    final quick = MediaQuery.disableAnimationsOf(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_chosen) widget.onPause();
      },
      child: FadeTransition(
        opacity: ReverseAnimation(_leaving),
        child: IgnorePointer(
          ignoring: _chosen,
          child: ExcludeFocus(
            excluding: _chosen,
            child: Scaffold(
              backgroundColor: Colors.black,
              body: Stack(
                fit: StackFit.expand,
                children: [
                  RepaintBoundary(
                    child: CustomPaint(
                      painter: PortalPainter(
                        stage: stage,
                        layout: layout,
                        devicePixelRatio:
                            MediaQuery.devicePixelRatioOf(context),
                      ),
                    ),
                  ),
                  IgnorePointer(
                    ignoring: !_ready,
                    child: ExcludeFocus(
                      excluding: !_ready,
                      child: AnimatedOpacity(
                        opacity: _ready ? 1 : 0,
                        duration: quick
                            ? Duration.zero
                            : const Duration(milliseconds: 200),
                        child: Stack(
                          children: [
                            for (final side in PortalSide.values)
                              PortalChoice(
                                layout: layout,
                                isRight: side == PortalSide.finale,
                                color: Color(stage.doorOf(side).look.light),
                                texts: _textsOf(side, scene),
                                gainsLabel: l10n.portalGains,
                                risksLabel: l10n.portalRisks,
                                isShown: _shown == side,
                                onShow: () => _show(side),
                                onHide: () => _hide(side),
                                onEnter: () => _enter(side),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  _icons(l10n),
                  if (kDebugMode)
                    DebugDrawer(
                      inCombat: false,
                      debugRun: ref.watch(debugRunProvider).isDebugRun,
                    ),
                  IgnorePointer(
                    child: CustomPaint(
                      painter:
                          PortalPassagePainter(stage: stage, layout: layout),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
