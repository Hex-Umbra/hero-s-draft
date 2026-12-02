import 'package:flutter/foundation.dart';

import '../../models/data/card_data.dart';
import '../../models/data/effect_kind.dart';
import '../../models/data/game_data_registry.dart';
import '../../models/data/hero_data.dart';
import '../../models/data/passive_data.dart';
import '../../models/data/signature_data.dart';
import 'passive_availability.dart';
import 'starter_draft.dart';

/// Le sort d'un geste sur une carte : prise, rendue ou refusee (D1).
enum CardToggle { taken, returned, refused }

/// Le groupe d'un emplacement du deck : le lot du passif ou les neutres.
enum SlotGroup { lot, neutral }

/// Un emplacement du deck de depart : son groupe, et sa carte s'il en porte une.
typedef DeckSlot = ({SlotGroup group, CardData? card});

/// Les statistiques de depart qu'un heros affiche (A21).
enum HeroStat { maxHp, mana, mastery, crit, luck }

/// L'etat de l'ecran de selection du heros (spec 2026-12-02, §6) : la classe,
/// son passif et les cartes du deck de depart, en une seule valeur pure.
///
/// Les regles du deck sont celles de [StarterDraft]. Une carte se reconnait a
/// son `id`, jamais a son identite : `CardData` n'a pas d'`operator ==` (A5).
@immutable
class HeroSelection {
  final GameDataRegistry registry;

  /// Les classes, triees par `displayOrder` comme l'ecran de classes.
  final List<HeroData> classes;
  final HeroData hero;

  /// Les passifs que `hero` peut prendre.
  final List<PassiveData> passives;

  /// Le passif coche, `null` pour une classe sans passif.
  final PassiveData? passive;
  final StarterDraft draft;

  /// Les cartes prises, dans l'ordre ou elles l'ont ete.
  final List<CardData> chosen;

  const HeroSelection._({
    required this.registry,
    required this.classes,
    required this.hero,
    required this.passives,
    required this.passive,
    required this.draft,
    required this.chosen,
  });

  /// La premiere classe, son premier passif, aucune carte.
  factory HeroSelection.initial(GameDataRegistry registry) {
    final classes = [...registry.heroes]
      ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
    return HeroSelection._relevel(registry, classes, classes.first, const []);
  }

  /// Relit les passifs de `hero`, coche le premier, refait le draft et garde de
  /// `kept` les seules neutres, dans l'ordre, jusqu'au nouveau quota (B155).
  factory HeroSelection._relevel(
    GameDataRegistry registry,
    List<HeroData> classes,
    HeroData hero,
    List<CardData> kept,
  ) {
    final passives = availablePassivesFor(hero, registry);
    return HeroSelection._withPassive(
      registry,
      classes,
      hero,
      passives,
      passives.firstOrNull,
      kept,
    );
  }

  factory HeroSelection._withPassive(
    GameDataRegistry registry,
    List<HeroData> classes,
    HeroData hero,
    List<PassiveData> passives,
    PassiveData? passive,
    List<CardData> kept,
  ) {
    final draft = StarterDraft.of(registry.cards, passive?.id);
    return HeroSelection._(
      registry: registry,
      classes: classes,
      hero: hero,
      passives: passives,
      passive: passive,
      draft: draft,
      chosen: kept
          .where((card) => card.passive == null)
          .take(draft.neutralQuota)
          .toList(),
    );
  }

  /// Change de classe : son premier passif est coche, l'ancien lot part, les
  /// neutres restent (B155). Rend `this` quand la classe est deja la bonne.
  HeroSelection withHero(HeroData hero) =>
      hero.id == this.hero.id
          ? this
          : HeroSelection._relevel(registry, classes, hero, chosen);

  /// Change de passif : l'ancien lot part, les neutres restent (B152). Rend
  /// `this` quand le passif est deja le bon.
  HeroSelection withPassive(PassiveData passive) =>
      passive.id == this.passive?.id
          ? this
          : HeroSelection._withPassive(
              registry,
              classes,
              hero,
              passives,
              passive,
              chosen,
            );

  /// Un geste sur `card` : reprise, prise, ou refus (quota atteint, ou carte
  /// absente de l'offre). Le refus rend `this`.
  ({HeroSelection selection, CardToggle outcome}) toggle(CardData card) {
    if (!draft.pool.any((c) => c.id == card.id)) {
      return (selection: this, outcome: CardToggle.refused);
    }
    if (isChosen(card)) {
      return (
        selection: _withChosen(chosen.where((c) => c.id != card.id).toList()),
        outcome: CardToggle.returned,
      );
    }
    if (!accepts(card)) {
      return (selection: this, outcome: CardToggle.refused);
    }
    return (
      selection: _withChosen([...chosen, card]),
      outcome: CardToggle.taken,
    );
  }

  HeroSelection _withChosen(List<CardData> chosen) => HeroSelection._(
        registry: registry,
        classes: classes,
        hero: hero,
        passives: passives,
        passive: passive,
        draft: draft,
        chosen: chosen,
      );

  bool isChosen(CardData card) => chosen.any((c) => c.id == card.id);

  bool accepts(CardData card) => draft.accepts(chosen, card);

  bool get isComplete => draft.isComplete(chosen);

  /// Les emplacements du deck : ceux du lot, puis ceux des neutres. Dans chaque
  /// groupe, les cartes prises suivent l'ordre de l'offre (A13), puis viennent
  /// les emplacements vides.
  List<DeckSlot> get slots => [
        ..._slotsOf(SlotGroup.lot, draft.lot, draft.lotQuota),
        ..._slotsOf(SlotGroup.neutral, draft.neutrals, draft.neutralQuota),
      ];

  List<DeckSlot> _slotsOf(
    SlotGroup group,
    List<CardData> offer,
    int quota,
  ) {
    final taken = [
      for (final card in offer)
        if (isChosen(card)) card,
    ];
    return [
      for (var i = 0; i < quota; i++)
        (group: group, card: i < taken.length ? taken[i] : null),
    ];
  }

  /// Les cartes des emplacements, dans leur ordre.
  List<CardData> get deck => [
        for (final slot in slots)
          if (slot.card != null) slot.card!,
      ];

  /// Le nombre de cartes du lot de `passive` (A19).
  int lotCount(PassiveData passive) =>
      StarterDraft.of(registry.cards, passive.id).lot.length;
}

/// Les statistiques de depart de `hero` : le maximum de vie et le mana
/// toujours, puis la Maitrise, le critique et la Chance quand ils ne sont pas
/// nuls (A21, B149).
List<({HeroStat stat, int value})> heroStats(HeroData hero) => [
      (stat: HeroStat.maxHp, value: hero.maxHp),
      (stat: HeroStat.mana, value: hero.maxMana),
      if (hero.mastery != 0) (stat: HeroStat.mastery, value: hero.mastery),
      if (hero.critChance != 0) (stat: HeroStat.crit, value: hero.critChance),
      if (hero.luck != 0) (stat: HeroStat.luck, value: hero.luck),
    ];

/// La sorte d'effet dont l'icone d'une signature se lit : celle de son premier
/// effet, `null` sans effet (D2, B163). Jamais `effect.type` : Posture de Rage
/// pose un statut (`status:might`).
String? signatureKind(SignatureData signature) =>
    signature.effects.isEmpty ? null : EffectKind.of(signature.effects.first);
