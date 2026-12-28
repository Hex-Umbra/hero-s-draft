import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../game/controllers/debug_run_controller.dart';
import '../../game/controllers/deck_controller.dart';
import '../../game/controllers/inventory_controller.dart';
import '../../game/controllers/run_controller.dart';
import '../../game/systems/reduced_motion.dart';
import '../../game/systems/score_book_rules.dart';
import '../../l10n/app_localizations.dart';
import '../../models/data/game_data_registry.dart';
import '../../models/data/location_data.dart';
import '../../models/run_score.dart';
import '../../services/game_data_service.dart';
import '../widgets/scores/score_book.dart';
import '../widgets/scores/score_pages.dart';
import '../widgets/scores/score_scene.dart';

/// Le livre des scores d'une run gagnée (biomes, vague 6, W37). [run] est la
/// run telle que la victoire l'a figée, son score écrit. Le livre s'ouvre, puis
/// le score s'écrit ligne par ligne ; un appui montre tout. Le fermer ramène à
/// l'accueil (M143).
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

  /// Le temps du déroulé, en secondes.
  late final AnimationController _clock;

  @override
  void initState() {
    super.initState();
    final end = ScoreBookMoment.endOf(_score.lines.length);
    _clock = AnimationController(
      vsync: this,
      upperBound: end,
      duration: Duration(milliseconds: (end * 1000).round()),
    )..forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reducesAnimationsIn(context)) _showAll();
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
    _clock.dispose();
    super.dispose();
  }

  void _showAll() => _clock.value = _clock.upperBound;

  /// Le premier appui montre tout, où qu'il tombe : le livre ne se ferme qu'une
  /// fois le score écrit.
  void _close() {
    if (!_clock.isCompleted) {
      _showAll();
      return;
    }
    Navigator.of(context).popUntil((route) => route.isFirst);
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
    final bossId = registry.bossIdsOf(finale?.id).firstOrNull;
    final boss =
        registry.enemies.where((enemy) => enemy.id == bossId).firstOrNull;
    final isDebugRun = ref.watch(debugRunProvider).isDebugRun;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _showAll,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ScoreScene(
                location: finale,
                order: run.biomeOrder,
                hero: hero,
              ),
              SafeArea(
                // Le livre s'ajuste entier à la fenêtre : la taille de texte du
                // système ferait déborder ses pages.
                child: MediaQuery.withNoTextScaling(
                  child: AnimatedBuilder(
                    animation: _clock,
                    builder: (context, heroPage) {
                      final moment = ScoreBookMoment(_clock.value);
                      return ScoreBook(
                        opening: moment.coverOpening,
                        cover: ScoreBookCover(
                          heroName: l10n.scoresHero(hero.getName(locale)),
                        ),
                        firstPage: heroPage!,
                        secondPage: ScoreTotalPage(
                          score: _score,
                          moment: moment,
                          bossName: boss?.getName(locale),
                          isDebugRun: isDebugRun,
                          onClose: _close,
                        ),
                      );
                    },
                    child: ScoreHeroPage(
                      hero: hero,
                      level: run.heroStats.level,
                      stats: run.stats,
                      relics: ref.watch(inventoryProvider).relics.length,
                      deckSize: ref.watch(deckProvider).masterDeck.length,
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
    );
  }
}
