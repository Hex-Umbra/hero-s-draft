import 'package:material_ui/material_ui.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';

import '../../models/card_instance.dart';
import '../../models/data/forge_upgrade_data.dart';
import '../../ui/widgets/ui_card.dart';
import '../tutorial_engine.dart';

class TutorialMergeWidget extends StatefulWidget {
  final TutorialEngine engine;
  const TutorialMergeWidget({super.key, required this.engine});

  @override
  State<TutorialMergeWidget> createState() => _TutorialMergeWidgetState();
}

class _TutorialMergeWidgetState extends State<TutorialMergeWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _slideAnimation;
  bool _isMerged = false;
  bool _showFlash = false;

  @override
  void initState() {
    super.initState();
    // Pas de resetMockState() ici : `TutorialEngine.nextStep()`/`prevStep()`
    // l'ont déjà appelé avant que cette page ne soit montée. Le refaire ici
    // déclencherait notifyListeners() en plein passage de build de la
    // PageView (le AnimatedBuilder parent est déjà construit cette frame),
    // ce que Flutter refuse : « setState() or markNeedsBuild() called
    // during build. »
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _slideAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInQuad,
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          _showFlash = true;
        });
        Future.delayed(const Duration(milliseconds: 150), () {
          if (!mounted) return;
          setState(() {
            _showFlash = false;
            _isMerged = true;
          });
          widget.engine.mergeCards();
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _runMerge() {
    if (_isMerged || _controller.isAnimating) return;
    _controller.forward();
  }

  /// Le nom d'une rune du registre du tutoriel.
  String _runeName(String id, String locale) =>
      widget.engine.runeById(id)?.getName(locale) ?? id;

  /// L'offre de la fusion, puis la rune posée (spec P-43 E2, A18, §5.5) : le
  /// joueur touche une rune, la carte la porte ; sans offre, l'étape le dit.
  Widget _runeChoice(CardInstance merged, bool isFrench, String locale) {
    final style = TextStyle(color: Colors.grey.shade300, fontSize: 12);
    final offer = widget.engine.mockState.mergeOffer;
    if (offer.isNotEmpty) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            isFrench ? 'Choisissez une rune :' : 'Choose a rune:',
            style: style,
          ),
          const SizedBox(height: 6),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final id in offer)
                OutlinedButton(
                  key: ValueKey('tutorial-merge-rune-$id'),
                  onPressed: () =>
                      setState(() => widget.engine.chooseMergeRune(id)),
                  child: Text(_runeName(id, locale)),
                ),
            ],
          ),
        ],
      );
    }
    final added = merged.forgeUpgrades.isEmpty
        ? null
        : ForgeUpgradeData.parseRef(merged.forgeUpgrades.last);
    if (added == null) {
      return Text(
        isFrench
            ? 'Aucune rune ne peut s\'ajouter à cette carte.'
            : 'No rune can be added to this card.',
        style: style,
      );
    }
    final name = _runeName(added.$1, locale);
    return Text(
      isFrench ? 'Rune ajoutée : $name' : 'Rune added: $name',
      style: style,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isFrench = Localizations.localeOf(context).languageCode == 'fr';
    final locale = isFrench ? 'fr' : 'en';
    final l10n = AppLocalizations.of(context)!;
    final hand = widget.engine.mockState.hand;

    // Garde-fou : `hand` peut retomber à `[]` le temps d'une frame quand
    // `nextStep()`/`prevStep()` a déjà appelé `resetScratch()` alors que
    // cette page est encore la page courante de la `PageView` (son
    // animation de transition ne fait que démarrer). Sans ces gardes,
    // `hand[0..2]`/`hand.first` lèvent RangeError/StateError et
    // l'`AnimatedBuilder` ambiant transforme la page en `ErrorWidget`
    // visible pendant toute la transition.
    final hasUnmergedTrio = hand.length >= 3;
    final hasMergedResult = hand.isNotEmpty;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculate dynamic card width and merge slide distance based on screen size
        final cardWidth = (constraints.maxWidth * 0.24).clamp(80.0, 110.0);
        final slideDistance = cardWidth * 1.05;

        return Container(
          width: double.infinity,
          height: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (!_isMerged && hasUnmergedTrio) ...[
                        // Left Card
                        AnimatedBuilder(
                          animation: _slideAnimation,
                          builder: (context, child) {
                            return Transform.translate(
                              offset: Offset(
                                (_slideAnimation.value - 1) * slideDistance,
                                0,
                              ),
                              child: child,
                            );
                          },
                          child: Opacity(
                            opacity: (1.0 - _controller.value * 0.5).clamp(0.0, 1.0),
                            child: SizedBox(
                              width: cardWidth,
                              child: UiCard.fromInstance(
                                card: hand[0],
                                locale: locale,
                                l10n: l10n,
                              ),
                            ),
                          ),
                        ),

                        // Right Card
                        AnimatedBuilder(
                          animation: _slideAnimation,
                          builder: (context, child) {
                            return Transform.translate(
                              offset: Offset(
                                (1 - _slideAnimation.value) * slideDistance,
                                0,
                              ),
                              child: child,
                            );
                          },
                          child: Opacity(
                            opacity: (1.0 - _controller.value * 0.5).clamp(0.0, 1.0),
                            child: SizedBox(
                              width: cardWidth,
                              child: UiCard.fromInstance(
                                card: hand[1],
                                locale: locale,
                                l10n: l10n,
                              ),
                            ),
                          ),
                        ),

                        // Center Card
                        Opacity(
                          opacity: (1.0 - _controller.value * 0.2).clamp(0.0, 1.0),
                          child: SizedBox(
                            width: cardWidth,
                            child: UiCard.fromInstance(
                              card: hand[2],
                              locale: locale,
                              l10n: l10n,
                            ),
                          ),
                        ),
                      ],

                      // Upgraded Merge Result Card
                      if (_isMerged && hasMergedResult)
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.5, end: 1.1),
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.elasticOut,
                          builder: (context, val, child) {
                            return Transform.scale(scale: val, child: child);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.amber.withValues(alpha: 0.4),
                                  blurRadius: 20,
                                  spreadRadius: 4,
                                ),
                              ],
                            ),
                            width: cardWidth * 1.1,
                            child: UiCard.fromInstance(
                              card: hand.first,
                              locale: locale,
                              l10n: l10n,
                              isSelected: true,
                            ),
                          ),
                        ),

                      // Flash Screen Effect
                      if (_showFlash)
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Action Button or status text
              if (!_isMerged)
                InkWell(
                  onTap: _runMerge,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      gradient: const LinearGradient(
                        colors: [Color(0xFFD97706), Color(0xFFF59E0B)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.amber.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Text(
                      isFrench
                          ? 'Sélectionner les 3 et fusionner'
                          : 'Select all 3 and merge',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                )
              else
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isFrench ? 'Fusion Complétée ! ✨' : 'Merge Complete! ✨',
                      style: const TextStyle(
                        color: Colors.amber,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    // Une rune choisie peut changer le coût (Allégé) : la ligne
                    // ne vaut que tant qu'aucune n'a été posée.
                    if (!hasMergedResult ||
                        widget.engine.mockState.mergeOffer.isNotEmpty ||
                        hand.first.forgeUpgrades.isEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        isFrench
                            ? 'Même coût, rareté supérieure.'
                            : 'Same cost, higher rarity.',
                        style: TextStyle(
                          color: Colors.grey.shade300,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    if (hasMergedResult) ...[
                      const SizedBox(height: 8),
                      _runeChoice(hand.first, isFrench, locale),
                    ],
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}
