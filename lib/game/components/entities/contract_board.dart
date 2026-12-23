import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/foundation.dart' show setEquals;

import '../../../models/contract_ledger.dart';
import '../../../models/data/contract_data.dart';
import '../../../models/enemy_instance.dart';
import '../../../models/entity_stats.dart';
import '../../game_constants.dart';
import '../../heros_draft_game.dart';
import '../../systems/contract_layout.dart';
import '../../systems/intent_texts.dart';
import '../widgets/ornament_paint.dart';
import '../widgets/pixel_image.dart';
import 'enemy_card.dart';

/// Les Contrats signés, suspendus de part et d'autre de leur porteur (biomes,
/// vague 4, F29, M82) : ceux du héros à gauche, leur dette dessous ; les siens à
/// droite. Une feuille par sorte, d'autres derrière et « ×n » si elle revient.
/// Une signature ne s'y montre qu'à l'arrivée de son parchemin, et tout s'efface
/// avec le porteur. Il ne prend aucun appui.
class ContractBoard extends PositionComponent
    with HasGameReference<HerosDraftGame> {
  ContractBoard() : super(priority: GameConstants.priorityContracts);

  static const double _fadeSeconds = 0.4;

  final Map<String, _HangingContracts> _hanging = {};
  final Map<String, PixelImage> _images = {};

  PixelImage _imageOf(String path) => _images.putIfAbsent(
        path,
        () => PixelImage(game.images.fromCache(path), factor: 2),
      );

  EnemyCard? _bearer(String id) => game.enemyCards
      .where((card) => card.id == id && !card.isDead)
      .firstOrNull;

  ContractSheetsLayout _layoutOf(double bearerX, int kinds) =>
      ContractSheetsLayout.of(
        bearerX: bearerX,
        s: game.boardUnit.s,
        hudUnit: game.hudUnit,
        screenWidth: game.size.x,
        kinds: kinds,
      );

  /// Où va le parchemin de [contract], que [party] vient de signer : sur la
  /// feuille de sa sorte, ou après la dernière ; nul si le porteur est parti.
  ({Offset center, double scale})? landingOf(
    String bearerId,
    ContractParty party,
    ContractData contract,
  ) {
    final bearer = _bearer(bearerId);
    final hanging = _hanging[bearerId];
    if (bearer == null || hanging == null) return null;
    final sheets = hanging.sheetsOf(party);
    final known = sheets.indexWhere((sheet) => sheet.contract.id == contract.id);
    return _layoutOf(bearer.restFeet.x, hanging.kinds)
        .landing(party, known < 0 ? sheets.length : known);
  }

  /// Le parchemin de [contract] arrive : sa feuille le reçoit d'un rebond.
  void land(String bearerId, ContractParty party, ContractData contract) =>
      _hanging[bearerId]?.bounce(party, contract.id);

  /// D'où tombe la dette, le total du héros ; nul s'il n'en montre aucun.
  Offset? get debtOrigin {
    for (final hanging in _hanging.values) {
      final label = hanging.totals[ContractParty.hero];
      if (label == null) continue;
      return _layoutOf(hanging.bearerX, hanging.kinds).total(
        ContractParty.hero,
        hanging.sheetsOf(ContractParty.hero).length,
        label.size.width,
      );
    }
    return null;
  }

  @override
  void update(double dt) {
    super.update(dt);
    final hero = game.heroCard;
    if (hero == null) return;
    for (final card in game.enemyCards) {
      final trait = card.instance.data.contracts;
      if (trait == null || card.isDead) continue;
      _hanging
          .putIfAbsent(card.id, () => _HangingContracts(trait.list))
          .show(
            card.instance,
            hero: hero.stats,
            pending: {
              for (final contract in game.contracts)
                if (contract.bearerId == card.id && contract.isPending)
                  contract.signedBefore,
            },
            bearerX: card.restFeet.x,
            texts: (
              gain: (gain, signer) =>
                  IntentTexts.contractSheetGain(hero.l10n, gain, signer),
              debt: hero.l10n.contractDebt,
              held: hero.l10n.contractSignedByBearer,
            ),
          );
    }
    for (final MapEntry(key: id, value: hanging) in _hanging.entries) {
      final fade = dt / _fadeSeconds;
      hanging
        ..opacity = (hanging.opacity + (_bearer(id) == null ? -fade : fade))
            .clamp(0, 1)
        ..age(dt);
    }
    _hanging.removeWhere(
      (id, hanging) => hanging.opacity == 0 && _bearer(id) == null,
    );
  }

  @override
  bool containsLocalPoint(Vector2 point) => false;

  @override
  void onRemove() {
    for (final image in _images.values) {
      image.dispose();
    }
    _images.clear();
    super.onRemove();
  }

  @override
  void render(Canvas canvas) {
    for (final hanging in _hanging.values) {
      if (hanging.opacity == 0) continue;
      final faded = hanging.opacity < 1;
      if (faded) {
        canvas.saveLayer(
          null,
          Paint()..color = Color.fromRGBO(0, 0, 0, hanging.opacity),
        );
      }
      final layout = _layoutOf(hanging.bearerX, hanging.kinds);
      for (final party in ContractParty.values) {
        _paintParty(canvas, layout, hanging, party);
      }
      if (faded) canvas.restore();
    }
  }

  void _paintParty(
    Canvas canvas,
    ContractSheetsLayout layout,
    _HangingContracts hanging,
    ContractParty party,
  ) {
    final sheets = hanging.sheetsOf(party);
    for (final (rank, sheet) in sheets.indexed) {
      final axis = layout.axis(party, rank);
      canvas
        ..save()
        ..translate(axis.dx, axis.dy)
        ..scale(layout.unit * sheet.swell);
      _paintSheet(canvas, sheet, party);
      canvas.restore();
    }
    final total = hanging.totals[party];
    if (total == null) return;
    final center = layout.total(party, sheets.length, total.size.width);
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..scale(layout.unit);
    total.paintCentered(canvas, Offset.zero);
    canvas.restore();
  }

  static final Rect _sheetRect =
      const Offset(-contractSheetAxis, 0) & contractSheetSize;

  /// Ce que montre une feuille de derrière : tout, sauf le bas de son devant,
  /// où pend son sceau.
  static final Path _behindClip = Path()
    ..addRect(Rect.fromLTRB(_sheetRect.left, 0, _sheetRect.right, 118))
    ..addRect(
      Rect.fromLTRB(
        _sheetRect.left + 72,
        118,
        _sheetRect.right,
        _sheetRect.bottom,
      ),
    );

  /// Autour de l'axe de la feuille, au haut de son image, en px réf.
  void _paintSheet(Canvas canvas, _Sheet sheet, ContractParty party) {
    final image = _imageOf(switch (party) {
      ContractParty.hero => sheet.contract.heroSheetPath,
      ContractParty.bearer => sheet.contract.bearerSheetPath,
    });
    final behind = contractSheetsBehind.take(sheet.count - 1).toList();
    for (final offset in behind.reversed) {
      canvas
        ..save()
        ..translate(offset.dx, offset.dy)
        ..clipPath(_behindClip);
      image.paint(canvas, _sheetRect);
      canvas.restore();
    }
    image.paint(canvas, _sheetRect);
    sheet.gain.paintCentered(canvas, const Offset(0, 82));
    sheet.times?.paintCentered(canvas, const Offset(36, 30));
  }
}

/// Ce que les suspendus écrivent, dans la langue du jeu.
typedef _ContractTexts = ({
  String Function(ContractGain gain, EntityStats signer) gain,
  String Function(int debt) debt,
  String Function(int count) held,
});

/// Les Contrats signés d'un porteur, tels que l'écran les montre.
class _HangingContracts {
  _HangingContracts(List<ContractData> list)
      : kinds = {for (final contract in list) contract.id}.length;

  /// Combien de sortes il tend : la place que ses feuilles gardent.
  final int kinds;

  double bearerX = 0;
  double opacity = 0;

  Map<ContractParty, List<_Sheet>> _sheets = const {};

  /// La dette du héros, et le titre de ceux du porteur ; rien sans feuille.
  Map<ContractParty, OutlinedLabel> totals = const {};

  EnemyInstance? _shown;
  EntityStats? _hero;
  Set<int> _pending = const {};

  List<_Sheet> sheetsOf(ContractParty party) => _sheets[party] ?? const [];

  /// Montre les Contrats de [bearer], hors ceux de rang [pending].
  void show(
    EnemyInstance bearer, {
    required EntityStats hero,
    required Set<int> pending,
    required double bearerX,
    required _ContractTexts texts,
  }) {
    this.bearerX = bearerX;
    if (identical(bearer, _shown) &&
        identical(hero, _hero) &&
        setEquals(pending, _pending)) {
      return;
    }
    _shown = bearer;
    _hero = hero;
    _pending = pending;
    final ledger = bearer.ledger.without(pending);
    _sheets = {
      for (final party in ContractParty.values)
        party: [
          for (final (:contract, :count) in ledger.groupsOf(party))
            _Sheet(
              contract,
              count,
              switch (party) {
                ContractParty.hero => texts.gain(contract.hero, hero),
                ContractParty.bearer =>
                  texts.gain(contract.bearer, bearer.stats),
              },
            )..bounceAge = _bounceAge(party, contract.id),
        ],
    };
    final held = ledger.countOf(ContractParty.bearer);
    totals = {
      if (ledger.countOf(ContractParty.hero) > 0)
        ContractParty.hero: OutlinedLabel(
          texts.debt(bearer.copyWith(ledger: ledger).owedDebt),
          fontSize: 24,
          color: const Color(0xFFFF7A6C),
          stroke: 3,
        ),
      if (held > 0)
        ContractParty.bearer: OutlinedLabel(
          texts.held(held),
          fontSize: 20,
          color: const Color(0xFFCEB0F0),
          stroke: 3,
        ),
    };
  }

  _Sheet? _find(ContractParty party, String id) =>
      sheetsOf(party).where((sheet) => sheet.contract.id == id).firstOrNull;

  double _bounceAge(ContractParty party, String id) =>
      _find(party, id)?.bounceAge ?? 0;

  void bounce(ContractParty party, String id) =>
      _find(party, id)?.bounceAge = 0;

  void age(double dt) {
    for (final sheet in _sheets.values.expand((sheets) => sheets)) {
      sheet.bounceAge += dt;
    }
  }
}

/// Une sorte de Contrat suspendue, et combien de fois elle est signée.
class _Sheet {
  _Sheet(this.contract, this.count, String gain)
      : gain = OutlinedLabel(
          gain,
          fontSize: gain.length > 3 ? 17 : 25,
          color: _ink,
          stroke: 0.4,
          strokeColor: _ink,
        ),
        times = count < 2
            ? null
            : OutlinedLabel(
                '×$count',
                fontSize: 24,
                color: const Color(0xFFFFFFFF),
                stroke: 3,
              );

  static const Color _ink = Color(0xFF322418);
  static const double _bounceSeconds = 0.25;

  final ContractData contract;
  final int count;
  final OutlinedLabel gain;
  final OutlinedLabel? times;

  /// Le temps passé depuis l'arrivée de sa dernière feuille.
  double bounceAge = 0;

  double get swell =>
      1 + 0.12 * sin(pi * min(1, bounceAge / _bounceSeconds));
}
