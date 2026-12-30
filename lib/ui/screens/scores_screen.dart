import 'dart:math' show min, pi;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../game/controllers/debug_run_controller.dart';
import '../../game/controllers/deck_controller.dart';
import '../../game/controllers/inventory_controller.dart';
import '../../game/controllers/run_controller.dart';
import '../../game/systems/reduced_motion.dart';
import '../../game/systems/score_book_rules.dart';
import '../../game/systems/score_flow.dart';
import '../../game/systems/score_price_moment.dart';
import '../../l10n/app_localizations.dart';
import '../../models/data/enemy_data.dart';
import '../../models/data/game_data_registry.dart';
import '../../models/data/location_data.dart';
import '../../models/run_score.dart';
import '../../services/game_data_service.dart';
import '../widgets/scores/score_book.dart';
import '../widgets/scores/score_pages.dart';
import '../widgets/scores/score_price.dart';
import '../widgets/scores/score_scene.dart';
import '../widgets/scores/score_sequel.dart';

/// Les scores d'une run gagnée, en trois temps (biomes, vague 6, W37 ; vague 7,
/// M123) : le livre, ce que coûte la victoire, puis la suite, qui ramène à
/// l'accueil. [run] est la run telle que la victoire l'a figée, son score écrit.
/// [ScoreFlow] dit où l'on en est et ce que fait un appui ; l'écran le montre.
class ScoresScreen extends ConsumerStatefulWidget {
  const ScoresScreen({super.key, required this.run});

  final RunState run;

  static Route<void> route(RunState run) => MaterialPageRoute<void>(
        builder: (_) => ScoresScreen(run: run),
      );

  @override
  ConsumerState<ScoresScreen> createState() => _ScoresScreenState();
}

class _ScoresScreenState extends ConsumerState<ScoresScreen>
    with SingleTickerProviderStateMixin {
  late final RunScore _score = widget.run.score!;

  /// Où tombe le livre fermé, en hauteurs d'écran, et de combien il penche.
  static const double _bookDrop = 1.1;
  static const double _bookTilt = 7 * pi / 180;

  /// Le héros pris, et le boss qu'il devient.
  late final EnemyData? _nextBoss = ScoreFlow.nextBossOf(
    ref.read(gameDataLoaderProvider).requireValue,
    widget.run,
  );

  late final ValueNotifier<ScoreFlow> _flow = ValueNotifier(ScoreFlow.opening(
    bookEnd: ScoreBookMoment.endOf(_score.lines.length),
    hasPrice: _nextBoss?.taken != null,
  ));

  /// La scène à part : elle ne se repeint que si elle change.
  late final ValueNotifier<ScorePriceMoment> _scene =
      ValueNotifier(_flow.value.scene);

  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;

  final FocusNode _focus = FocusNode(debugLabel: 'scores');

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _show(_flow.value.withStill(reducesAnimationsIn(context)));
    // La page des lieux ne se construit qu'à mi-ouverture : ses images se
    // lisent dès la couverture, pour y être quand elle paraît.
    for (final location in _visitedLocations(ref.read(gameDataLoaderProvider))) {
      if (location.decorFor(DecorScreen.combat) case final path?) {
        precacheImage(AssetImage(path), context);
      }
    }
  }

  List<LocationAssets> _visitedLocations(AsyncValue<GameDataRegistry> data) {
    final registry = data.requireValue;
    return ScoreBookRules.visitedLocations(
      widget.run.biomeOrder,
      rules: registry.encounterRules,
      locations: registry.locations,
    );
  }

  @override
  void dispose() {
    _ticker.dispose();
    _flow.dispose();
    _scene.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Le plus long pas entre deux images : un onglet quitté puis repris ne fait
  /// pas manquer la scène.
  static const double _longestStep = 0.1;

  void _tick(Duration elapsed) {
    final step = elapsed - _last;
    _last = elapsed;
    _show(_flow.value.after(
      min(step.inMicroseconds / Duration.microsecondsPerSecond, _longestStep),
    ));
  }

  void _press(ScorePress press) => _show(_flow.value.pressed(press));

  void _leave() => _press(ScorePress.leave);

  /// Montre [next] : la seule porte vers l'accueil, passée une fois.
  void _show(ScoreFlow next) {
    final stage = _flow.value.stage;
    _flow.value = next;
    _scene.value = next.scene;
    if (next.isMoving && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    } else if (!next.isMoving) {
      _ticker.stop();
    }
    if (next.stage == stage) return;
    if (next.stage == ScoreStage.home) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else {
      // Le bouton du temps d'avant s'en va : les touches ne le suivent pas.
      _focus.requestFocus();
      setState(() {});
    }
  }

  /// Les touches qui n'agissent pas : celles qui en modifient d'autres, le son et
  /// les médias. Le « retour » d'Android vient à part, par [PopScope].
  static final Set<LogicalKeyboardKey> _deafKeys = {
    LogicalKeyboardKey.shift,
    LogicalKeyboardKey.shiftLeft,
    LogicalKeyboardKey.shiftRight,
    LogicalKeyboardKey.control,
    LogicalKeyboardKey.controlLeft,
    LogicalKeyboardKey.controlRight,
    LogicalKeyboardKey.alt,
    LogicalKeyboardKey.altLeft,
    LogicalKeyboardKey.altRight,
    LogicalKeyboardKey.altGraph,
    LogicalKeyboardKey.meta,
    LogicalKeyboardKey.metaLeft,
    LogicalKeyboardKey.metaRight,
    LogicalKeyboardKey.fn,
    LogicalKeyboardKey.fnLock,
    LogicalKeyboardKey.capsLock,
    LogicalKeyboardKey.numLock,
    LogicalKeyboardKey.scrollLock,
    LogicalKeyboardKey.audioVolumeUp,
    LogicalKeyboardKey.audioVolumeDown,
    LogicalKeyboardKey.audioVolumeMute,
    LogicalKeyboardKey.mediaPlay,
    LogicalKeyboardKey.mediaPause,
    LogicalKeyboardKey.mediaPlayPause,
    LogicalKeyboardKey.mediaStop,
    LogicalKeyboardKey.mediaTrackNext,
    LogicalKeyboardKey.mediaTrackPrevious,
    LogicalKeyboardKey.mediaRewind,
    LogicalKeyboardKey.mediaFastForward,
    LogicalKeyboardKey.mediaRecord,
    LogicalKeyboardKey.goBack,
  };

  /// Une touche vaut un appui, Échap vaut « retour ». Le bouton qui a le focus
  /// garde les siennes.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || _deafKeys.contains(event.logicalKey)) {
      return KeyEventResult.ignored;
    }
    final before = _flow.value;
    _press(event.logicalKey == LogicalKeyboardKey.escape
        ? ScorePress.leave
        : ScorePress.anywhere);
    return identical(_flow.value, before)
        ? KeyEventResult.ignored
        : KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final run = widget.run;
    final data = ref.watch(gameDataLoaderProvider);
    final registry = data.requireValue;
    final hero = registry.heroes.firstWhere((h) => h.id == run.heroClassId);
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final finale =
        registry.locations.byId(registry.encounterRules?.finale?.location);
    // Le vaincu, que garde la run : la mémoire nomme déjà le vainqueur.
    final boss = registry.finalBossOf(run.finalBossClass);
    final isDebugRun = ref.watch(debugRunProvider).isDebugRun;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        body: Focus(
          focusNode: _focus,
          autofocus: true,
          onKeyEvent: _onKey,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _press(ScorePress.anywhere),
            child: Stack(
              fit: StackFit.expand,
              children: [
                ScoreScene(
                  location: finale,
                  order: run.biomeOrder,
                  hero: hero,
                  taken: _nextBoss?.taken,
                  moment: _scene,
                ),
                if (_flow.value.stage == ScoreStage.price)
                  SafeArea(
                    bottom: false,
                    child: MediaQuery.withNoTextScaling(
                      child: ScorePriceCaption(moment: _scene),
                    ),
                  ),
                SafeArea(
                  // Le livre et la page s'ajustent entiers à la fenêtre : la
                  // taille de texte du système ferait déborder leurs pages.
                  child: MediaQuery.withNoTextScaling(
                    child: _flow.value.showsPage
                        ? ValueListenableBuilder(
                            valueListenable: _flow,
                            builder: (context, flow, page) =>
                                Opacity(opacity: flow.pageOpacity, child: page),
                            child: ScoreSequelPage(
                              bossGender: _nextBoss?.genderFr ?? 'other',
                              score: _score.total,
                              onLeave: _leave,
                            ),
                          )
                        : ValueListenableBuilder(
                            valueListenable: _flow,
                            builder: (context, flow, heroPage) => _book(
                              flow,
                              heroPage!,
                              cover: ScoreBookCover(
                                heroName: l10n.scoresHero(hero.getName(locale)),
                              ),
                              boss: boss,
                              isDebugRun: isDebugRun,
                            ),
                            child: ScoreHeroPage(
                              hero: hero,
                              level: run.heroStats.level,
                              stats: run.stats,
                              relics: ref.watch(inventoryProvider).relics.length,
                              deckSize:
                                  ref.watch(deckProvider).masterDeck.length,
                              locations: _visitedLocations(data),
                              order: run.biomeOrder,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Le livre : il s'ouvre et s'écrit, puis se ferme et tombe hors de l'écran.
  Widget _book(
    ScoreFlow flow,
    Widget heroPage, {
    required Widget cover,
    required EnemyData? boss,
    required bool isDebugRun,
  }) {
    if (!flow.showsBook) return const SizedBox.shrink();
    return FractionalTranslation(
      translation: Offset(0, flow.bookFall * _bookDrop),
      child: Transform.rotate(
        angle: flow.bookFall * _bookTilt,
        child: ScoreBook(
          opening: flow.coverOpening,
          cover: cover,
          firstPage: heroPage,
          secondPage: ScoreTotalPage(
            score: _score,
            moment: flow.book,
            boss: boss,
            isDebugRun: isDebugRun,
            onClose: _leave,
          ),
        ),
      ),
    );
  }
}
