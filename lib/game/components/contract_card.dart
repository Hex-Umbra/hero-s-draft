import 'dart:math';
import 'dart:ui';

import 'package:flame/extensions.dart';
import 'package:flutter/animation.dart' show Curves;

import '../../l10n/app_localizations.dart';
import '../../models/card_instance.dart';
import '../../models/contract_ledger.dart';
import '../../models/data/card_data.dart';
import '../../models/data/contract_data.dart';
import '../../models/enemy_instance.dart';
import '../../services/audio/game_moment.dart';
import '../game_constants.dart';
import '../systems/contract_layout.dart';
import '../systems/contract_rules.dart';
import '../systems/intent_texts.dart';
import 'card_component.dart';
import 'entities/enemy_card.dart';
import 'widgets/ornament_paint.dart';
import 'widgets/pixel_image.dart';

/// Ce que fait le parchemin d'un Contrat : en main ; signé par le héros ; en
/// route vers son porteur, puis tenu devant lui ; signé par le porteur ; en
/// route vers sa place parmi les suspendus ; éteint.
enum _ContractMove { inHand, heroSigns, leaving, held, bearerSigns, hanging, fading }

/// Le Contrat qu'un ennemi tend au héros (biomes, vague 4, F27, M83, M88) : un
/// parchemin sans cadre, au bout de l'éventail, qui se joue comme une carte sur
/// soi. Il n'est d'aucune pile : l'écran le fait naître de l'offre du porteur.
class ContractCard extends CardComponent {
  ContractCard(EnemyInstance bearer)
      : contract = bearer.ledger.offer!,
        bearerId = bearer.id,
        rank = bearer.ledger.offered,
        signedBefore = bearer.ledger.signed.length,
        _debt = bearer.contractDebt,
        super(
          CardInstance(data: _cardOf(bearer.ledger.offer!)),
          fromBoard: true,
        );

  final ContractData contract;
  final String bearerId;

  /// Le combientième que son porteur a tendu, et combien étaient alors signés :
  /// de quoi le reconnaître, et le rang de sa signature.
  final int rank;
  final int signedBefore;

  final int _debt;

  static CardData _cardOf(ContractData contract) => CardData(
        id: contract.id,
        nameFr: contract.nameFr,
        nameEn: contract.nameEn,
        cost: 0,
        type: CardType.power,
        rarity: CardRarity.common,
        target: CardTarget.self,
        effects: const [],
      );

  // --- Les gestes ---

  static const double _pullSeconds = 0.26;
  static const double _inkSeconds = 0.42;
  static const double _readSeconds = 0.2;
  static const double _hangSeconds = 0.4;
  static const double _leaveSeconds = 0.45;
  static const double _fadeSeconds = 0.35;

  /// Sa taille au moment où le héros le signe, et devant son porteur, selon
  /// celle d'une carte en main.
  static const double _signingScale = 1.4;
  static const double _heldScale = 0.7;

  _ContractMove _move = _ContractMove.inHand;
  double _age = 0;
  Vector2 _fromPosition = Vector2.zero();
  double _fromAngle = 0;
  double _fromScale = 1;

  ContractParty _signer = ContractParty.hero;
  double _ink = 0;
  VoidCallback? _onSigned;

  /// Vrai tant que sa signature ne se montre pas parmi les suspendus.
  bool get isPending => _move != _ContractMove.fading;

  void _start(_ContractMove move) {
    _move = move;
    _age = 0;
    _fromPosition = position.clone();
    _fromAngle = angle;
    _fromScale = scale.x;
  }

  /// Quitte la main : plus rien ne le prend ni ne le range.
  void _release() {
    isPlayed = true;
    isDragging = false;
    isCancelling = false;
    isHoveringCancelZone = false;
    activeTrail?.stop();
    activeTrail = null;
    priority = GameConstants.priorityCardFocused;
  }

  /// Où le héros signe, en px réf : à côté de lui, que son gain se voie.
  static const Offset _signingAt = Offset(640, 600);

  /// Le héros l'a signé : le parchemin vient à [_signingAt], la signature s'y écrit,
  /// puis [onSigned], une fois, et il part se suspendre près de son porteur.
  void sign({required VoidCallback onSigned}) {
    _release();
    _signer = ContractParty.hero;
    _onSigned = onSigned;
    game.audio.onMoment(GameMoment.cardPlay);
    _start(_ContractMove.heroSigns);
  }

  /// Le tour finit sans lui : il part vers son porteur, qui le signera ou non.
  void leave() {
    _release();
    _start(_ContractMove.leaving);
  }

  EnemyCard? get _bearer =>
      game.enemyCards.where((card) => card.id == bearerId).firstOrNull;

  /// Son devenir ; tant que son porteur attend de montrer sa mort, il l'attend.
  ContractFate get _fate {
    final state = game.currentCombatState;
    if (state == null) return ContractFate.offered;
    final bearer = state.enemies.where((e) => e.id == bearerId).firstOrNull;
    if (bearer == null && _bearer != null) return ContractFate.offered;
    return ContractRules.fateOf(
      bearer,
      rank: rank,
      signedBefore: signedBefore,
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    _age += dt;
    if (_move != _ContractMove.inHand) clearEffects();
    switch (_move) {
      case _ContractMove.inHand:
        if (_fate != ContractFate.offered) {
          game.dropFromHand(this);
          _release();
          _settle();
        }
      case _ContractMove.heroSigns:
        _heroSigns();
      case _ContractMove.leaving:
        _glide(_share(_leaveSeconds), _heldAt, _heldScale);
        if (_age >= _leaveSeconds) _start(_ContractMove.held);
      case _ContractMove.held:
        position = _heldAt;
        if (_fate != ContractFate.offered) _settle();
      case _ContractMove.bearerSigns:
        position = _heldAt;
        _ink = _share(_inkSeconds);
        if (_age >= _inkSeconds) _start(_ContractMove.hanging);
      case _ContractMove.hanging:
        _hang();
      case _ContractMove.fading:
        opacity = 1 - _share(_fadeSeconds);
        if (_age >= _fadeSeconds) _end();
    }
  }

  /// L'offre n'est plus : le porteur l'a signée, ou elle s'éteint.
  void _settle() {
    if (_fate == ContractFate.signedByBearer) {
      _signer = ContractParty.bearer;
      _start(_ContractMove.bearerSigns);
    } else {
      _start(_ContractMove.fading);
    }
  }

  void _heroSigns() {
    final center = game.boardUnit.toScreen(
      _signingAt,
      screenWidth: game.size.x,
    );
    _glide(_share(_pullSeconds), center.toVector2(), _signingScale);
    _ink = ((_age - _pullSeconds) / _inkSeconds).clamp(0.0, 1.0);
    if (_ink < 1) return;
    final onSigned = _onSigned;
    _onSigned = null;
    onSigned?.call();
    if (_age >= _pullSeconds + _inkSeconds + _readSeconds) {
      _start(_ContractMove.hanging);
    }
  }

  void _hang() {
    final landing = game.contractBoard.landingOf(bearerId, _signer, contract);
    if (landing == null) {
      _start(_ContractMove.fading);
      return;
    }
    _glide(
      _share(_hangSeconds),
      landing.center.toVector2(),
      landing.scale / game.handCardScale,
    );
    if (_age < _hangSeconds) return;
    game.contractBoard.land(bearerId, _signer, contract);
    _end();
  }

  void _end() {
    game.contracts.remove(this);
    removeFromParent();
  }

  double _share(double seconds) => (_age / seconds).clamp(0.0, 1.0);

  /// Va de sa pose de départ à [to], droit, à [size] fois une carte en main.
  void _glide(double share, Vector2 to, double size) {
    final t = Curves.easeInOutCubic.transform(share);
    position = _fromPosition + (to - _fromPosition) * t;
    angle = _fromAngle * (1 - t);
    scale = Vector2.all(
      lerpDouble(_fromScale, game.handCardScale * size, t)!,
    );
  }

  /// Devant son porteur ; là où il est s'il vient de partir.
  Vector2 get _heldAt => _bearer?.bodyCenter ?? position.clone();

  // --- Ce qu'en lit la main ---

  /// Signer est gratuit, et aucune loi ne l'interdit (F18).
  @override
  bool get canAfford => true;
  @override
  bool get bearsSeal => false;
  @override
  bool get tellsOnHover => true;

  @override
  Color getElementalColor() => const Color(0xFFE8C476);

  AppLocalizations get _l10n => lookupAppLocalizations(Locale(activeLocale));

  @override
  String buildDetailedDescription() {
    final l10n = _l10n;
    final bearer = _bearer?.instance;
    final hero = game.currentRunState?.heroStats;
    return [
      if (hero != null)
        l10n.contractCardSigned(
          IntentTexts.contractCardGain(l10n, contract.hero, hero),
          _debt,
        ),
      if (bearer != null)
        l10n.contractCardRefused(
          IntentTexts.contractCardGain(l10n, contract.bearer, bearer.stats),
        ),
      l10n.contractCardHint,
    ].join('\n\n');
  }

  // --- Son dessin ---

  /// L'image dans le repère de la carte, deux unités par pixel : le rouleau et
  /// la plume en débordent.
  static const Rect _imageRect = Rect.fromLTWH(-10, -34, 160, 264);

  static const Color _inkColor = Color(0xFF322418);
  static const Color _debtColor = Color(0xFF9C0E14);
  static const Color _signatureColor = Color(0xFF2A1A3E);

  PixelImage? _image;
  List<_FittedLine> _lines = const [];

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _image = PixelImage(game.images.fromCache(contract.cardPath), factor: 4);
  }

  @override
  void onRemove() {
    _image?.dispose();
    _image = null;
    game.contracts.remove(this);
    super.onRemove();
  }

  @override
  void refreshVisuals() {
    final l10n = _l10n;
    final (lead, word) = contractTitle(contract.nameOf(activeLocale));
    final hero = game.currentRunState?.heroStats;
    _lines = [
      _FittedLine(lead.toUpperCase(), y: 34, fontSize: 7.5, color: _inkColor),
      _FittedLine(
        word.toUpperCase(),
        y: 46.5,
        fontSize: 14.5,
        color: _inkColor,
      ),
      if (hero != null)
        _FittedLine(
          IntentTexts.contractCardGain(l10n, contract.hero, hero),
          y: 120,
          fontSize: 11,
          color: _inkColor,
        ),
      _FittedLine(
        l10n.contractDebt(_debt),
        y: 135,
        fontSize: 11,
        color: _debtColor,
      ),
    ];
  }

  @override
  void render(Canvas canvas) {
    final image = _image;
    if (image == null || opacity <= 0) return;
    if (game.hoveredCard == this || isSelected || isDragging) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTRB(-4, -4, 144, 202),
          const Radius.circular(8),
        ),
        Paint()
          ..color = const Color(0xCCFFBF40)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
      );
    }
    final layered = opacity < 1 || isCancelling;
    if (layered) {
      canvas.saveLayer(
        null,
        Paint()
          ..color = Color.fromRGBO(0, 0, 0, opacity)
          ..colorFilter = isCancelling
              ? const ColorFilter.mode(Color(0x99000000), BlendMode.srcATop)
              : null,
      );
    }
    image.paint(canvas, _imageRect);
    for (final line in _lines) {
      line.paint(canvas, size.x / 2);
    }
    _paintSignature(canvas);
    if (layered) canvas.restore();
  }

  /// Le paraphe, sur la ligne vide, après la croix de l'image.
  static final PathMetric _signature = (Path()
        ..moveTo(42, 168)
        ..cubicTo(46, 150, 53, 151, 49, 164)
        ..cubicTo(47, 173, 42, 171, 48, 165)
        ..cubicTo(53, 159, 55, 160, 55, 166)
        ..cubicTo(57, 169, 60, 158, 62, 160)
        ..cubicTo(61, 170, 66, 168, 68, 160)
        ..cubicTo(68, 170, 73, 168, 76, 159)
        ..cubicTo(75, 171, 82, 167, 92, 161)
        ..cubicTo(80, 173, 60, 175, 45, 174))
      .computeMetrics()
      .first;

  void _paintSignature(Canvas canvas) {
    if (_ink <= 0) return;
    canvas.drawPath(
      _signature.extractPath(0, _signature.length * min(1, _ink)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 2.2
        ..color = _signatureColor,
    );
  }
}

/// Une ligne écrite sur le parchemin, centrée, réduite si elle en débordait.
class _FittedLine {
  _FittedLine(
    String text, {
    required this.y,
    required double fontSize,
    required Color color,
  }) : _label = OutlinedLabel(
          text,
          fontSize: fontSize,
          color: color,
          stroke: 0.25,
          strokeColor: color,
        );

  static const double _maxWidth = 98;

  /// Son milieu, dans le repère de la carte.
  final double y;
  final OutlinedLabel _label;

  void paint(Canvas canvas, double centerX) {
    canvas
      ..save()
      ..translate(centerX, y)
      ..scale(min(1, _maxWidth / _label.size.width));
    _label.paintCentered(canvas, Offset.zero);
    canvas.restore();
  }
}
