import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../game/controllers/hero_selection_controller.dart';
import '../../../game/systems/hero_selection.dart';
import '../../../game/systems/passive_card_texts.dart';
import '../../../game/systems/starter_draft.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/data/card_data.dart';
import '../../../services/audio/audio_providers.dart';
import '../../../services/audio/game_moment.dart';
import '../../screens/map_screen.dart';
import '../class_identity.dart';
import '../content_editor/dashed_border.dart';
import '../notification_overlay.dart';
import '../ui_card.dart';

/// Prend ou rend [card] (spec P-05 vague 4 bis, §10, A13) : le son à chaque
/// geste ; sur un refus, l'avertissement d'aujourd'hui, celui du groupe plein.
void tapDeckCard(BuildContext context, WidgetRef ref, CardData card) {
  ref.read(audioDirectorProvider).onMoment(GameMoment.draftCardPick);
  final outcome = ref.read(heroSelectionProvider.notifier).toggleCard(card);
  if (outcome != CardToggle.refused) return;
  final l10n = AppLocalizations.of(context)!;
  final draft = ref.read(heroSelectionProvider).draft;
  context.showNotification(
    card.passive != null
        ? l10n.draftDeckSnackbarMaxLot(draft.lotQuota)
        : l10n.draftDeckSnackbarMaxNeutral(draft.neutralQuota),
    type: NotificationType.warning,
  );
}

/// Lance la run et ouvre la carte (§11.1) : rien n'est engagé avant ce geste.
/// Le bouton n'est pas un `GameButton` : le son de validation d'aujourd'hui,
/// `uiTap`, se joue donc ici.
void enterUmbra(BuildContext context, WidgetRef ref) {
  ref.read(audioDirectorProvider).onMoment(GameMoment.uiTap);
  ref.read(heroSelectionProvider.notifier).startRun();
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (context) => const MapScreen()),
    (route) => route.isFirst,
  );
}

/// La colonne du deck (B152, §10), dans la scène : le panneau de 664 × 988 en
/// (1232, 20), son contenu en (1258, 38), 612 de large. Les emplacements et le
/// bouton restent en place ; le lot et les neutres, entre eux, défilent s'ils
/// débordent (A3).
class HeroDeckColumn extends ConsumerWidget {
  const HeroDeckColumn({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(heroSelectionProvider);
    final l10n = AppLocalizations.of(context)!;
    final color = ClassIdentity.colorOf(selection.hero);
    final passive = selection.passive;
    final draft = selection.draft;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xCC10121A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.45), width: 1.5),
      ),
      // `Container` ajoute la bordure (1,5) à la marge : 24,5 + 1,5 met le
      // contenu en (1258, 38) de la scène, sur 664 − 2 × 26 = 612 de large.
      padding: const EdgeInsets.fromLTRB(24.5, 16.5, 24.5, 16.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.heroSelectDeckTitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              DeckCounter(picked: selection.chosen.length, color: color),
            ],
          ),
          const SizedBox(height: 20),
          const DeckSlotsRow(slotWidth: deckSlotWidth, spacing: 12),
          const SizedBox(height: 20),
          Container(height: 1, color: Colors.white.withValues(alpha: 0.12)),
          const SizedBox(height: 14),
          // La seule zone qui défile (A3). `Flexible` la laisse à sa hauteur
          // tant qu'elle tient : le bouton suit les neutres de 22, comme la
          // maquette, au lieu de tomber au bas du panneau.
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Sans passif, ni lot ni section (A5).
                  if (passive != null && draft.lot.isNotEmpty) ...[
                    DeckOfferSection(
                      title: l10n.draftDeckLotSection(
                        passive.getName(l10n.localeName),
                      ),
                      titleColor: color,
                      cards: draft.lot,
                      quota: draft.lotQuota,
                      cardWidth: 94,
                      runSpacing: 8,
                    ),
                    const SizedBox(height: 20),
                  ],
                  DeckOfferSection(
                    title: l10n.draftDeckNeutralSection,
                    titleColor: Colors.white,
                    cards: draft.neutrals,
                    quota: draft.neutralQuota,
                    cardWidth: 94,
                    runSpacing: 16,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          const Center(child: EnterUmbraButton(width: 440, height: 56)),
        ],
      ),
    );
  }
}

/// Le compteur `n/5` (`draftDeckQuota`), dans sa pastille.
class DeckCounter extends StatelessWidget {
  const DeckCounter({super.key, required this.picked, required this.color});

  final int picked;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: color.withValues(alpha: 0.7), width: 1.5),
      ),
      child: Text(
        l10n.draftDeckQuota(picked, StarterDraft.deckSize),
        style: const TextStyle(color: Colors.white, fontSize: 15),
      ),
    );
  }
}

/// La largeur d'un emplacement dans la scène (§10).
const double deckSlotWidth = 100;

/// La largeur à laquelle une carte du deck se pose avant d'être mise à
/// l'échelle de son emplacement ou de l'offre : `UiCard` garde son médaillon
/// (jusqu'à x = 21) et la pastille cochée (27 de large en `right: 8`) à leur
/// taille, quand le titre, centré, s'étale sur toute la carte. Le plus long
/// titre livré, « FRÉNÉSIE SANGLANTE » (`blood_frenzy`), mesure 108,4 au
/// `TextPainter` dans son style (Segoe UI Black, 9, interlettrage 0,5) : à
/// 180, il court de x = 35,8 à 144,2, au large de 21 comme de 180 − 35.
/// À 170, il atteindrait la pastille.
const double deckCardLayoutWidth = 180;

/// Pose [child], une face de carte, à [deckCardLayoutWidth] de large, puis la
/// met tout entière à l'échelle de la largeur reçue : médaillon et pastille
/// compris, la carte rétrécit d'un bloc.
class DeckCardScale extends StatelessWidget {
  const DeckCardScale({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 70 / 110,
      child: FittedBox(
        child: SizedBox(
          width: deckCardLayoutWidth,
          height: deckCardLayoutWidth * 110 / 70,
          child: child,
        ),
      ),
    );
  }
}

/// Les cinq emplacements, dans l'ordre de `slots` (A13) : de [slotWidth] de
/// large, ou d'un cinquième de la rangée chacun quand il est nul (§5). Sur
/// une page étroite, l'emplacement se pose à sa largeur de scène,
/// [deckSlotWidth], puis se réduit à son cinquième quand celui-ci est plus
/// étroit, sans jamais grandir au-delà : centré dans un cinquième plus large.
class DeckSlotsRow extends ConsumerWidget {
  const DeckSlotsRow({super.key, this.slotWidth, required this.spacing});

  final double? slotWidth;
  final double spacing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slots = ref.watch(heroSelectionProvider).slots;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < slots.length; i++) ...[
          if (i > 0) SizedBox(width: spacing),
          if (slotWidth == null)
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: deckSlotWidth,
                  child: DeckSlotView(slot: slots[i]),
                ),
              ),
            )
          else
            SizedBox(width: slotWidth, child: DeckSlotView(slot: slots[i])),
        ],
      ],
    );
  }
}

/// Un emplacement : sa carte, que taper rend ; vide, un cadre en pointillés
/// qui porte le nom du passif coché pour le lot (B160), « neutre » sinon.
class DeckSlotView extends ConsumerWidget {
  const DeckSlotView({super.key, required this.slot});

  final DeckSlot slot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(heroSelectionProvider);
    final l10n = AppLocalizations.of(context)!;
    final card = slot.card;
    if (card != null) {
      return DeckCardScale(
        child: UiCard.fromData(
          card: card,
          locale: l10n.localeName,
          l10n: l10n,
          onTap: () => tapDeckCard(context, ref, card),
        ),
      );
    }
    final color = ClassIdentity.colorOf(selection.hero);
    final isLot = slot.group == SlotGroup.lot;
    return AspectRatio(
      aspectRatio: 70 / 110,
      child: DashedBorder(
        color: isLot
            ? color.withValues(alpha: 0.7)
            : Colors.white.withValues(alpha: 0.25),
        radius: 8,
        strokeWidth: 2,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Text(
              // Un emplacement du lot n'existe qu'avec un passif coché.
              isLot
                  ? selection.passive!.getName(l10n.localeName)
                  : l10n.heroSelectSlotNeutral,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: isLot
                    ? Color.lerp(color, Colors.white, 0.15)
                    : Colors.white.withValues(alpha: 0.33),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Une section de l'offre (§10, points 4 et 5) : le titre et son quota,
/// l'invite à droite ; 18 dessous, les cartes de [cardWidth], écart 8.
class DeckOfferSection extends ConsumerWidget {
  const DeckOfferSection({
    super.key,
    required this.title,
    required this.titleColor,
    required this.cards,
    required this.quota,
    required this.cardWidth,
    required this.runSpacing,
  });

  final String title;
  final Color titleColor;
  final List<CardData> cards;
  final int quota;
  final double cardWidth;
  final double runSpacing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(heroSelectionProvider);
    final l10n = AppLocalizations.of(context)!;
    final picked = cards.where(selection.isChosen).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      title,
                      style: TextStyle(
                        color: titleColor,
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.draftDeckQuota(picked, quota),
                    style: const TextStyle(color: Colors.white, fontSize: 17),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              l10n.heroSelectPickHint(pickCountWord(quota)),
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.63),
                fontSize: 12.5,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 8,
          runSpacing: runSpacing,
          children: [
            for (final card in cards)
              SizedBox(width: cardWidth, child: OfferCard(card: card)),
          ],
        ),
      ],
    );
  }
}

/// Une carte de l'offre : prise, l'aspect et la pastille cochée d'aujourd'hui ;
/// d'un groupe plein, estompée à 0,4 (A13).
class OfferCard extends ConsumerWidget {
  const OfferCard({super.key, required this.card});

  final CardData card;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(heroSelectionProvider);
    final l10n = AppLocalizations.of(context)!;
    final taken = selection.isChosen(card);
    // Le plafond se lit par groupe : une carte du lot reste claire tant que
    // le lot n'est pas plein, même si les neutres le sont.
    final groupFull = !taken && !selection.accepts(card);
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: groupFull ? 0.4 : 1.0,
      child: DeckCardScale(
        child: Stack(
          children: [
            UiCard.fromData(
              card: card,
              locale: l10n.localeName,
              l10n: l10n,
              isSelected: taken,
              onTap: () => tapDeckCard(context, ref, card),
            ),
            if (taken)
              Positioned(
                top: 8,
                right: 8,
                child: IgnorePointer(
                  child: _TakenBadge(
                    color: ClassIdentity.colorOf(selection.hero),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TakenBadge extends StatelessWidget {
  const _TakenBadge({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: 4),
        ],
      ),
      child: const Icon(Icons.check, color: Colors.white, size: 16),
    );
  }
}

/// « Entrer dans l'Umbra » (§10, point 6) : sur le dégradé de la classe quand
/// le deck est complet ; éteint et sans geste sinon.
class EnterUmbraButton extends ConsumerWidget {
  const EnterUmbraButton({super.key, this.width, required this.height});

  final double? width;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(heroSelectionProvider);
    final l10n = AppLocalizations.of(context)!;
    final enabled = selection.isComplete;
    // La main de l'ancien bouton de validation (`GameButton`), s'il répond.
    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: enabled ? () => enterUmbra(context, ref) : null,
        child: Container(
          width: width,
          height: height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: enabled
                ? ClassIdentity.gradientOf(
                    ClassIdentity.colorOf(selection.hero),
                  )
                : null,
            color: enabled ? null : const Color(0xFF2A2B33),
            borderRadius: BorderRadius.circular(12),
            border: enabled
                ? null
                : Border.all(color: Colors.white.withValues(alpha: 0.19)),
          ),
          child: Text(
            l10n.draftDeckProceed,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.8,
              color: enabled
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.44),
            ),
          ),
        ),
      ),
    );
  }
}
