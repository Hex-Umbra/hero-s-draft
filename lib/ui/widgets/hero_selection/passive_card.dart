import 'dart:math' show max;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../game/controllers/hero_selection_controller.dart';
import '../../../game/systems/passive_card_texts.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/data/passive_data.dart';
import '../../../models/data/relic_data.dart';
import '../class_identity.dart';
import '../effect_style.dart';

/// Le fond d'une carte de passif (`retenue.html:267`).
const Color _cardDepth = Color(0xFF0D1020);

/// Le cyan de la Maîtrise (`retenue.html:271`).
const Color _masteryCyan = Color(0xFF40E0FF);

/// L'icône de la pastille « quand » d'un passif (spec P-05 vague 4 bis, §8.1,
/// A11, B156). Un `switch` exhaustif (D13) : un déclencheur ajouté ne compile
/// plus sans son icône. Les cinq « on joue une carte » partagent l'icône d'une
/// carte, leur libellé les distingue.
IconData passiveTriggerIcon(RelicTrigger trigger) => switch (trigger) {
      RelicTrigger.startOfTurn => Icons.wb_twilight_rounded,
      RelicTrigger.endOfTurn => Icons.hourglass_bottom_rounded,
      RelicTrigger.onDamageTaken => Icons.shield_rounded,
      RelicTrigger.onAttackPlayed ||
      RelicTrigger.onSkillPlayed ||
      RelicTrigger.onDamagingCardPlayed ||
      RelicTrigger.onCardPlayed ||
      RelicTrigger.onPowerPlayed =>
        Icons.style_rounded,
      RelicTrigger.onEnemyKilled => Icons.dangerous_rounded,
      RelicTrigger.startOfCombat || RelicTrigger.startOfRun => Icons.flag_rounded,
    };

/// La pastille « quand » d'un passif : son icône puis son libellé, qui passe à
/// la ligne s'il est long (§8.1).
class TriggerPill extends StatelessWidget {
  final RelicTrigger trigger;

  const TriggerPill({super.key, required this.trigger});

  static const Color _ink = Color(0xFFFFE082);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.fromLTRB(7, 3, 10, 3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: Colors.white.withValues(alpha: 0.19)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(passiveTriggerIcon(trigger), size: 16, color: _ink),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              passiveTriggerLabel(l10n, trigger),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: _ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// La ligne de Maîtrise d'une carte de passif (§8.2) : la flèche « base →
/// maîtrisé », ou la phrase d'aujourd'hui (B161).
class MasteryLineView extends StatelessWidget {
  final MasteryLine line;

  const MasteryLineView({super.key, required this.line});

  @override
  Widget build(BuildContext context) {
    return switch (line) {
      MasteryArrow(:final label, :final base, :final mastered, :final unit) =>
        Text.rich(
          TextSpan(
            style: const TextStyle(fontSize: 12.5, color: Colors.white),
            children: [
              TextSpan(
                text: label,
                style: TextStyle(color: Colors.white.withValues(alpha: 0.63)),
              ),
              const TextSpan(text: ' '),
              TextSpan(
                text: '$base',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withValues(alpha: 0.75),
                  decoration: TextDecoration.lineThrough,
                ),
              ),
              const TextSpan(text: ' → '),
              TextSpan(
                text: '$mastered',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: _masteryCyan,
                ),
              ),
              TextSpan(text: ' $unit'),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      MasteryAtStart(:final text) => Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12.5,
            fontStyle: FontStyle.italic,
            color: _masteryCyan.withValues(alpha: 0.75),
          ),
        ),
    };
  }
}

/// Le fond d'un passif, en carte comme en rangée : coché, bordé, teint et
/// auréolé à la couleur de la classe (§8, B150).
BoxDecoration _passiveDecoration(Color color, {required bool checked}) =>
    BoxDecoration(
      color: checked ? null : _cardDepth.withValues(alpha: 0.8),
      gradient: checked
          ? LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color.lerp(_cardDepth, color, 0.3)!, _cardDepth],
            )
          : null,
      borderRadius: BorderRadius.circular(14),
      border: checked
          ? Border.all(color: color, width: 2)
          : Border.all(color: Colors.white.withValues(alpha: 0.19), width: 1.5),
      boxShadow: checked
          ? [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 18)]
          : null,
    );

/// Une carte de passif (§8, B150) : cochée, elle est levée, bordée et teinte
/// à la couleur de la classe. Taper la carte la coche.
///
/// Sa hauteur lui vient de [EqualHeightGrid], qui la mesure par sa hauteur
/// intrinsèque : aucun `LayoutBuilder` ici, il ne sait pas en rendre une. Le
/// `Spacer` pousse la ligne de Maîtrise et le bouton radio au bas de la carte.
class PassiveCard extends ConsumerWidget {
  final PassiveData passive;

  const PassiveCard({super.key, required this.passive});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(heroSelectionProvider);
    final hero = selection.hero;
    final color = ClassIdentity.colorOf(hero);
    final checked = passive.id == selection.passive?.id;
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final line = passiveMasteryLine(passive, hero.mastery, l10n);

    final card = Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: _passiveDecoration(color, checked: checked),
      child: Column(
        children: [
          TriggerPill(trigger: passive.trigger),
          const SizedBox(height: 8 + 6),
          Icon(
            effectIcons[passive.icon] ?? Icons.help_outline,
            size: 52,
            color: checked ? color : Colors.white.withValues(alpha: 0.69),
          ),
          const SizedBox(height: 8),
          Text(
            passive.getName(locale),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            passive.getDescription(locale),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
          const Spacer(),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 1,
            child: ColoredBox(color: Colors.white.withValues(alpha: 0.12)),
          ),
          const SizedBox(height: 8),
          if (line != null) ...[
            MasteryLineView(line: line),
            const SizedBox(height: 8),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(
                checked
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                size: 22,
                color: color,
              ),
              Text(
                l10n.heroSelectLotCount(selection.lotCount(passive)),
                style: TextStyle(
                  fontSize: 12.5,
                  color: Colors.white.withValues(alpha: 0.63),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    return GestureDetector(
      onTap: () =>
          ref.read(heroSelectionProvider.notifier).choosePassive(passive),
      child: checked
          ? Transform.translate(offset: const Offset(0, -10), child: card)
          : card,
    );
  }
}

/// Un passif en disposition étroite (§5, B154) : une carte par rangée, pleine
/// largeur, cochée comme [PassiveCard] mais sans se lever — elle mordrait sur
/// la rangée d'au-dessus. À gauche la pastille et l'icône, au milieu le nom,
/// la description et la ligne de Maîtrise, à droite le bouton radio et le
/// nombre de cartes du lot. Taper la rangée la coche.
class PassiveRow extends ConsumerWidget {
  final PassiveData passive;

  const PassiveRow({super.key, required this.passive});

  /// La largeur de la colonne de gauche : la pastille y passe à la ligne.
  static const double _leadWidth = 92;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(heroSelectionProvider);
    final hero = selection.hero;
    final color = ClassIdentity.colorOf(hero);
    final checked = passive.id == selection.passive?.id;
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final line = passiveMasteryLine(passive, hero.mastery, l10n);

    return GestureDetector(
      onTap: () =>
          ref.read(heroSelectionProvider.notifier).choosePassive(passive),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: _passiveDecoration(color, checked: checked),
        child: Row(
          children: [
            SizedBox(
              width: _leadWidth,
              child: Column(
                children: [
                  TriggerPill(trigger: passive.trigger),
                  const SizedBox(height: 8),
                  Icon(
                    effectIcons[passive.icon] ?? Icons.help_outline,
                    size: 36,
                    color:
                        checked ? color : Colors.white.withValues(alpha: 0.69),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    passive.getName(locale),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    passive.getDescription(locale),
                    style: TextStyle(
                      fontSize: 12.5,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                  if (line != null) ...[
                    const SizedBox(height: 6),
                    MasteryLineView(line: line),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              children: [
                Icon(
                  checked
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  size: 22,
                  color: color,
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.heroSelectLotCount(selection.lotCount(passive)),
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Colors.white.withValues(alpha: 0.63),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Les cartes des passifs de la classe, trois par rangée, toutes à la hauteur
/// de la plus haute (§8, A3) ; rien pour une classe sans passif (A5).
class PassiveCardsGrid extends ConsumerWidget {
  const PassiveCardsGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final passives = ref.watch(heroSelectionProvider).passives;
    if (passives.isEmpty) return const SizedBox.shrink();
    return EqualHeightGrid(
      columns: 3,
      spacing: 12,
      minCellHeight: 400,
      children: [
        for (final passive in passives)
          PassiveCard(key: ValueKey(passive.id), passive: passive),
      ],
    );
  }
}

/// Une grille dont toutes les cellules ont la hauteur de la plus haute, toutes
/// rangées confondues (A3, D7) : une `IntrinsicHeight` par rangée donnerait à
/// chaque rangée la sienne.
///
/// Chaque enfant est mesuré par `getMaxIntrinsicHeight` à la largeur d'une
/// cellule, puis posé en contraintes serrées. Au-delà de [columns] enfants,
/// les rangées passent à la ligne sans rétrécir ; une rangée incomplète garde
/// des cellules de la même largeur.
class EqualHeightGrid extends MultiChildRenderObjectWidget {
  final int columns;
  final double spacing;
  final double minCellHeight;

  const EqualHeightGrid({
    super.key,
    required super.children,
    required this.columns,
    required this.spacing,
    required this.minCellHeight,
  });

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderEqualHeightGrid(
        columns: columns,
        spacing: spacing,
        minCellHeight: minCellHeight,
      );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderEqualHeightGrid)
      ..columns = columns
      ..spacing = spacing
      ..minCellHeight = minCellHeight;
  }
}

class _GridParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderEqualHeightGrid extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _GridParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _GridParentData> {
  _RenderEqualHeightGrid({
    required int columns,
    required double spacing,
    required double minCellHeight,
  })  : _columns = columns,
        _spacing = spacing,
        _minCellHeight = minCellHeight;

  int _columns;
  set columns(int value) {
    if (value == _columns) return;
    _columns = value;
    markNeedsLayout();
  }

  double _spacing;
  set spacing(double value) {
    if (value == _spacing) return;
    _spacing = value;
    markNeedsLayout();
  }

  double _minCellHeight;
  set minCellHeight(double value) {
    if (value == _minCellHeight) return;
    _minCellHeight = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _GridParentData) {
      child.parentData = _GridParentData();
    }
  }

  int get _rows => (childCount + _columns - 1) ~/ _columns;

  /// La largeur d'une cellule dans une grille de [width].
  double _cellWidth(double width) =>
      (width - (_columns - 1) * _spacing) / _columns;

  /// La hauteur commune : celle du plus haut enfant à la largeur [cellWidth],
  /// au moins [_minCellHeight].
  double _cellHeight(double cellWidth) {
    var height = _minCellHeight;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      height = max(height, child.getMaxIntrinsicHeight(cellWidth));
    }
    return height;
  }

  /// La hauteur de la grille, ses cellules à [cellHeight].
  double _gridHeight(double cellHeight) =>
      _rows == 0 ? 0 : _rows * cellHeight + (_rows - 1) * _spacing;

  double _heightForWidth(double width) =>
      _gridHeight(_cellHeight(_cellWidth(width)));

  @override
  double computeMinIntrinsicHeight(double width) => _heightForWidth(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _heightForWidth(width);

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      constraints.constrain(
        Size(constraints.maxWidth, _heightForWidth(constraints.maxWidth)),
      );

  @override
  void performLayout() {
    // La largeur est le maximum offert : la zone de droite de la fiche donne
    // des contraintes lâches, de 0 à 536.
    final width = constraints.maxWidth;
    final cellWidth = _cellWidth(width);
    final cellHeight = _cellHeight(cellWidth);
    final cell = BoxConstraints.tight(Size(cellWidth, cellHeight));
    var index = 0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      child.layout(cell);
      (child.parentData! as _GridParentData).offset = Offset(
        (index % _columns) * (cellWidth + _spacing),
        (index ~/ _columns) * (cellHeight + _spacing),
      );
      index++;
    }
    size = constraints.constrain(Size(width, _gridHeight(cellHeight)));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
