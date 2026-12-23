import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart';
import '../../game_constants.dart';
import '../../systems/boss_bar_layout.dart';
import '../../systems/health_trail.dart';
import '../../systems/hud_layout.dart';
import '../../systems/ornament_layout.dart';
import '../../systems/phase_notch.dart';
import '../../systems/slim_stack_layout.dart';
import '../widgets/flame_shield_icon.dart';
import '../widgets/linear_progress_bar.dart';

/// La barre de PV d'une entité de combat (spec P-05 vague 3 bis, A12), en
/// pixels de cadre, à [markPixelScale] px réf par pixel. Celle d'un ennemi
/// garde son dégradé rouge, « PV/PV max » et l'armure à côté (B12) ; celle du
/// héros, le dégradé vert et la baisse animée de la barre d'aujourd'hui,
/// « 52 / 70 PV », sans armure à côté : l'armure est dans sa paire. Celle d'un
/// ennemi à phases porte l'encoche de chaque seuil devant lui (B188, B194).
/// Celle d'un boss, en haut de l'écran, change de largeur, range l'armure
/// parmi ses statuts et efface l'encoche sous son texte (B309).
/// Elle ne décide rien et ne reçoit aucun appui : la zone de son entité le
/// prend.
class CombatHealthBar extends PositionComponent {
  CombatHealthBar.enemy()
      : this._(
          hero: false,
          width: enemyBarSize.width / markPixelScale,
          height: GameConstants.enemyHealthBarHeight,
          showsArmor: true,
        );

  CombatHealthBar.boss()
      : this._(
          hero: false,
          width: bossBarSize.width / markPixelScale,
          height: bossBarSize.height / markPixelScale,
          fontSize: _bossFontSize,
          clearsText: true,
        );

  CombatHealthBar.slim()
      : this._(
          hero: false,
          width: SlimStackLayout.barSize.width / markPixelScale,
          height: SlimStackLayout.barSize.height / markPixelScale,
          fontSize: _slimFontSize,
          showsArmor: true,
        );

  CombatHealthBar.hero()
      : this._(
          hero: true,
          width: heroBarSize.width / markPixelScale,
          height: heroBarSize.height / markPixelScale,
          fontSize: _heroFontSize,
        );

  CombatHealthBar._({
    required bool hero,
    required double width,
    required double height,
    double fontSize = GameConstants.enemyHealthBarFontSize,
    bool showsArmor = false,
    bool clearsText = false,
  })  : _hero = hero,
        _showsArmor = showsArmor,
        _clearsText = clearsText,
        super(
          size: Vector2(width, height),
          scale: Vector2.all(markPixelScale),
          priority: 1,
        ) {
    final centerY = height / 2;
    _bar = LinearProgressBarComponent(
      size: Vector2(width, height),
      percentage: 1.0,
      borderRadius: GameConstants.enemyHealthBarRadius,
      fillColors: hero ? _heroFill : LinearProgressBarComponent.enemyFill,
      trailColors: hero ? _heroTrail : const [],
    );
    _hpText = TextComponent(
      anchor: Anchor.centerLeft,
      position: Vector2(0, centerY),
      textRenderer: _renderer(Colors.white, fontSize),
    );
    _armorText = TextComponent(
      anchor: Anchor.centerLeft,
      position: Vector2(
        GameConstants.enemyHealthBarShieldSize +
            GameConstants.enemyHealthBarArmorGap,
        centerY,
      ),
      textRenderer: _renderer(
        const Color(0xFF00E5FF),
        GameConstants.enemyHealthBarFontSize,
      ),
    );
    _armorGroup = PositionComponent(
      children: [
        FlameShieldIcon(
          position: Vector2(0, centerY),
          size: Vector2.all(GameConstants.enemyHealthBarShieldSize),
          color: const Color(0xFF2196F3),
          anchor: Anchor.centerLeft,
        ),
        _armorText,
      ],
    );
  }

  /// Le vert de la barre du héros et sa traîne, ceux de l'ancienne barre du
  /// héros.
  static const List<Color> _heroFill = [
    Color(0xFF1E824C),
    Color(0xFF27AE60),
    Color(0xFF58D68D),
  ];
  static const List<Color> _heroTrail = [
    Color(0xFFC0392B),
    Color(0xFFE74C3C),
    Color(0xFFE67E22),
  ];

  /// 15 px réf (`maquette_interfaces.py:412`), en pixels de cadre.
  static const double _heroFontSize = 7.5;

  /// 19 px réf (`maquettes_boss.py:150`), et la marge de chaque côté du texte
  /// où une encoche perd ses traits (`maquettes_lot10.py:91-94`).
  static const double _bossFontSize = 9.5;
  static const double _textMargin = 2;

  /// Celui de la page du combat, pour un os ou un membre.
  static const double _slimFontSize = 1.05 * hudCqw / markPixelScale;

  final bool _hero;
  final bool _showsArmor;
  final bool _clearsText;
  late final LinearProgressBarComponent _bar;
  late final TextComponent _hpText;
  late final PositionComponent _armorGroup;
  late final TextComponent _armorText;
  final _NotchMarks _notches = _NotchMarks();
  HealthTrail? _trail;
  int _maxPv = 0;
  bool _hasArmor = false;

  static TextPaint _renderer(Color color, double fontSize) => TextPaint(
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          shadows: const [
            Shadow(color: Colors.black, blurRadius: 2.0, offset: Offset(1, 1)),
          ],
        ),
      );

  @override
  Future<void> onLoad() async {
    _notches.size = size;
    // Sur la barre, sous le texte des PV, que ses traits laissent lire.
    addAll([_bar, _notches, _hpText, if (_showsArmor) _armorGroup]);
    _layout();
  }

  /// Change la longueur de la barre, en px réf ; son remplissage, ses
  /// encoches et son texte suivent.
  set length(double value) {
    final width = value / markPixelScale;
    if (width == size.x) return;
    size.x = width;
    _bar.size.x = width;
    _notches.size.x = width;
    _layout();
  }

  /// [veil] est la part que couvre l'armure, déjà calculée (`ArmorVeil` pour
  /// un ennemi, armure / PV max pour le héros) ; [text] est le texte écrit ;
  /// [notches], les fractions des seuils devant l'ennemi
  /// (`PhaseRules.notchFractions`).
  void setValues({
    required int currentPv,
    required int maxPv,
    required int armor,
    required double veil,
    required String text,
    List<double> notches = const [],
  }) {
    _maxPv = maxPv;
    _notches.fractions = notches;
    if (_hero) {
      final trail = _trail ??= HealthTrail(currentPv.toDouble());
      trail.setTarget(currentPv.toDouble());
      _showTrail();
    } else {
      _bar.percentage = maxPv > 0 ? currentPv / maxPv : 0.0;
    }
    _bar.armorPercentage = veil;
    _hpText.text = text;
    _armorText.text = '$armor';
    _hasArmor = _showsArmor && armor > 0;
    _layout();
  }

  @override
  void update(double dt) {
    super.update(dt);
    final trail = _trail;
    if (trail == null) return;
    trail.advance(dt);
    _showTrail();
  }

  void _showTrail() {
    final trail = _trail!;
    _bar.percentage = _maxPv > 0 ? trail.fill / _maxPv : 0.0;
    _bar.trailPercentage = _maxPv > 0 ? trail.trail / _maxPv : 0.0;
  }

  /// Centre le groupe « PV, bouclier, armure » ; sans armure, ou pour le
  /// héros, le texte des PV seul.
  void _layout() {
    _armorGroup.scale = _hasArmor ? Vector2.all(1) : Vector2.zero();
    final armorWidth = GameConstants.enemyHealthBarShieldSize +
        GameConstants.enemyHealthBarArmorGap +
        _armorText.size.x;
    final total = _hasArmor
        ? _hpText.size.x + GameConstants.enemyHealthBarShieldGap + armorWidth
        : _hpText.size.x;
    final start = (size.x - total) / 2;
    _hpText.position.x = start;
    _armorGroup.position.x =
        start + _hpText.size.x + GameConstants.enemyHealthBarShieldGap;
    if (_clearsText) _notches.clearHalfWidth = total / 2 + _textMargin;
  }
}

/// Les encoches des seuils sur la barre (A15), dans son repère : un pixel de
/// la maquette y vaut `1 / markPixelScale`.
class _NotchMarks extends PositionComponent {
  List<double> fractions = const [];
  double clearHalfWidth = 0;

  @override
  void render(Canvas canvas) => PhaseNotch.paint(
        canvas,
        size.toRect(),
        fractions,
        1 / markPixelScale,
        clearHalfWidth: clearHalfWidth,
      );
}
