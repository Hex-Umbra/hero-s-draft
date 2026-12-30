import '../../models/data/enemy_data.dart';
import '../../models/data/game_data_registry.dart';
import '../controllers/run_controller.dart';
import 'score_book_rules.dart';
import 'score_price_moment.dart';

/// Les temps de l'écran des scores (biomes, vague 7, M123) : le livre, le prix de
/// la victoire, la suite, puis l'accueil.
enum ScoreStage { book, price, sequel, home }

/// Ce que fait le joueur : un appui ou une touche n'importe où, ou bien quitter,
/// par le bouton du temps en cours, Échap ou « retour ».
enum ScorePress { anywhere, leave }

/// Où en est l'écran des scores, et ce que fait un appui (H18). Une valeur : le
/// temps et l'appui en rendent une autre. L'accueil ne s'atteint que de la suite,
/// et rien n'en sort.
class ScoreFlow {
  final ScoreStage stage;

  /// Le temps passé dans [stage], en secondes.
  final double seconds;

  /// Quand le livre a tout écrit.
  final double bookEnd;

  /// Vrai si le héros de la run a un héritier : les fils ont qui prendre.
  final bool hasPrice;

  /// Vrai : les animations réduites du système. Ni livre qui se ferme, ni prix.
  final bool still;

  const ScoreFlow._({
    required this.stage,
    required this.seconds,
    required this.bookEnd,
    required this.hasPrice,
    required this.still,
  });

  const ScoreFlow.opening({required double bookEnd, required bool hasPrice})
      : this._(
          stage: ScoreStage.book,
          seconds: 0,
          bookEnd: bookEnd,
          hasPrice: hasPrice,
          still: false,
        );

  /// Le livre se ferme, tombe, puis a disparu : le prix compte de là.
  static const double _bookShut = 0.75;
  static const double _bookFallStart = 0.8;
  static const double _bookFallDuration = 0.5;
  static const double bookGone = 1.35;

  static const double priceEnd = bookGone + ScorePriceMoment.end;

  /// Les premiers instants du prix, sourds aux appuis (M180) : le temps d'un
  /// double clic lent.
  static const double _priceGuard = 0.5;

  static const double _pageDelay = 0.2;
  static const double _pageFade = 0.5;

  /// La page se quitte à partir de là, animations réduites comprises (M180).
  static const double _pageReady = _pageDelay + _pageFade;

  /// Le boss de la prochaine run : celui que devient le héros de [run], et non
  /// celui qu'elle vient de vaincre.
  static EnemyData? nextBossOf(GameDataRegistry registry, RunState run) =>
      registry.finalBossOf(run.heroClassId);

  ScoreFlow _at(ScoreStage stage, [double seconds = 0]) => ScoreFlow._(
        stage: stage,
        seconds: seconds,
        bookEnd: bookEnd,
        hasPrice: hasPrice,
        still: still,
      );

  /// Le réglage du système : réduites, les animations en cours s'achèvent.
  ScoreFlow withStill(bool still) {
    if (still == this.still) return this;
    final flow = ScoreFlow._(
      stage: stage,
      seconds: seconds,
      bookEnd: bookEnd,
      hasPrice: hasPrice,
      still: still,
    );
    if (!still) return flow;
    return switch (stage) {
      ScoreStage.book => flow._at(stage, bookEnd),
      ScoreStage.price => flow._at(ScoreStage.sequel),
      ScoreStage.sequel || ScoreStage.home => flow,
    };
  }

  /// Faux quand le temps n'apporte plus rien tant que le joueur n'agit pas.
  bool get isMoving => switch (stage) {
        ScoreStage.sequel when still => seconds < _pageReady,
        _ when still => false,
        ScoreStage.book => seconds < bookEnd,
        ScoreStage.price || ScoreStage.sequel => true,
        ScoreStage.home => false,
      };

  /// [elapsed] secondes plus tard.
  ScoreFlow after(double elapsed) {
    if (!isMoving) return this;
    final now = seconds + elapsed;
    return switch (stage) {
      ScoreStage.book => _at(stage, now < bookEnd ? now : bookEnd),
      ScoreStage.price when now >= priceEnd =>
        _at(ScoreStage.sequel, now - priceEnd),
      _ => _at(stage, now),
    };
  }

  /// Le premier appui sur le livre écrit tout ; le fermer mène au prix, tout
  /// appui sur le prix à la suite, que l'on quitte. Un double appui ne fait jamais
  /// manquer un temps (M180) : le prix est d'abord sourd, et la suite ne se quitte
  /// qu'une fois lisible.
  ScoreFlow pressed(ScorePress press) => switch (stage) {
        ScoreStage.book when seconds < bookEnd => _at(stage, bookEnd),
        ScoreStage.book when press == ScorePress.leave =>
          _at(hasPrice && !still ? ScoreStage.price : ScoreStage.sequel),
        ScoreStage.price when seconds >= _priceGuard =>
          _at(ScoreStage.sequel),
        ScoreStage.sequel when press == ScorePress.leave && seconds >= _pageReady =>
          _at(ScoreStage.home, seconds),
        _ => this,
      };

  bool get showsBook =>
      stage == ScoreStage.book ||
      (stage == ScoreStage.price && seconds < bookGone);

  bool get showsPage =>
      stage == ScoreStage.sequel || stage == ScoreStage.home;

  /// Ce que le livre a écrit.
  ScoreBookMoment get book =>
      ScoreBookMoment(stage == ScoreStage.book ? seconds : bookEnd);

  /// L'ouverture de sa couverture, de 0, fermée, à 1.
  double get coverOpening => stage == ScoreStage.book
      ? book.coverOpening
      : 1 - smoothShare(seconds / _bookShut);

  /// Sa chute, de 0 à 1, hors de l'écran.
  double get bookFall {
    if (stage == ScoreStage.book) return 0;
    final share = clampedShare((seconds - _bookFallStart) / _bookFallDuration);
    return share * share;
  }

  /// L'opacité de la page de la suite.
  double get pageOpacity => !showsPage
      ? 0
      : still
          ? 1
          : clampedShare((seconds - _pageDelay) / _pageFade);

  /// La scène derrière le livre et la page : le héros debout, pris, puis pendu.
  /// La suite continue le balancement du prix.
  ScorePriceMoment get scene => ScorePriceMoment(
        switch (stage) {
          _ when !hasPrice => 0,
          ScoreStage.book => 0,
          ScoreStage.price => seconds < bookGone ? 0 : seconds - bookGone,
          _ => ScorePriceMoment.end + seconds,
        },
        still: still,
      );
}
