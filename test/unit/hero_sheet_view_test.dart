import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/card_delta.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/signature_data.dart';
import 'package:roguelike_card_game/models/data/signature_evolution_data.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/models/signature_instance.dart';
import 'package:roguelike_card_game/models/status_effect.dart';
import 'package:roguelike_card_game/ui/widgets/hud/hero_sheet_view.dart';

/// Ce que la fiche du héros écrit (spec P-05 vague 3 bis, §7.5, B113, B122).
void main() {
  final fr = lookupAppLocalizations(const Locale('fr'));
  final en = lookupAppLocalizations(const Locale('en'));

  const paladin = HeroData(
    id: 'paladin',
    nameFr: 'Paladin',
    nameEn: 'Paladin',
    classCard: '',
    maxHp: 80,
    maxMana: 3,
  );

  SignatureData signature(String id, String name, int cost) => SignatureData(
        id: id,
        heroClass: 'paladin',
        nameFr: name,
        nameEn: name,
        cost: cost,
        cooldown: 2,
        type: CardType.attack,
        effects: const [CardEffect(type: 'damage', value: 5)],
      );

  RunState run({
    List<StatusEffect> statuses = const [],
    List<SignatureInstance> signatures = const [],
    int level = 1,
  }) =>
      RunState(
        currentLevel: 1,
        heroClassId: 'paladin',
        heroStats: EntityStats(
          maxPv: 80,
          currentPv: 60,
          armure: 3,
          might: 1,
          level: level,
          statuses: statuses,
        ),
        signatures: signatures,
      );

  HeroSheetView sheet(
    RunState state,
    AppLocalizations l10n, {
    CombatState? combat,
  }) =>
      HeroSheetView.of(
        hero: paladin,
        run: state,
        combat: combat ?? CombatState(),
        charges: const ChargeCatalog.empty(),
        l10n: l10n,
        locale: l10n.localeName,
      );

  test('les alterations puis les bonus, chacun son nom, sa valeur et sa duree', () {
    final view = sheet(
      run(statuses: const [
        StatusEffect(
          id: 'poison',
          name: 'Poison',
          type: StatusType.debuff,
          value: 2,
          duration: 2,
        ),
        StatusEffect(
          id: 'might',
          name: 'Puissance',
          type: StatusType.buff,
          value: 2,
          duration: 3,
        ),
      ]),
      fr,
    );

    expect(view.alterations.single.text, endsWith('· encore 2 tours'));
    expect(view.bonuses.single.text, endsWith('· encore 3 tours'));
  });

  test('les signatures pretes ou en recharge', () {
    final state = run(signatures: [
      SignatureInstance(signature('smite', 'Châtiment', 2)),
      SignatureInstance(signature('aegis', 'Égide', 1)),
    ]);
    // La seconde, jouée au tour 1, revient au tour 3.
    final combat = CombatState(turnCount: 1, signaturesReadyOn: const {'aegis': 3});

    final inFrench = sheet(state, fr, combat: combat);
    expect(inFrench.signatures[0].text, 'Châtiment · 2 Mana');
    expect(inFrench.signatures[0].state, 'prête');
    expect(inFrench.signatures[0].ready, isTrue);
    expect(inFrench.signatures[1].text, 'Égide · 1 Mana');
    expect(inFrench.signatures[1].state, 'dans 2 tours');
    expect(inFrench.signatures[1].ready, isFalse);

    final inEnglish = sheet(state, en, combat: combat);
    expect(inEnglish.signatures[0].state, 'ready');
    expect(inEnglish.signatures[1].state, 'in 2 turns');
  });

  test('une signature dont une evolution baisse le cout ecrit le cout reduit', () {
    final data = SignatureData(
      id: 'smite',
      heroClass: 'paladin',
      nameFr: 'Châtiment',
      nameEn: 'Smite',
      cost: 2,
      cooldown: 2,
      type: CardType.attack,
      effects: const [CardEffect(type: 'damage', value: 5)],
      evolutions: const [
        SignatureEvolutionData(
          id: 'lighter',
          tier: EvolutionTier.minor,
          deltas: [ReduceCostDelta(valuePerLevel: 1)],
        ),
      ],
    );
    final view = sheet(
      run(signatures: [SignatureInstance(data, evolutions: const ['lighter:1'])]),
      fr,
    );

    expect(view.signatures.single.text, 'Châtiment · 1 Mana');
  });

  test('une section vide est absente', () {
    final view = sheet(run(), fr);

    expect(view.alterations, isEmpty);
    expect(view.bonuses, isEmpty);
    expect(view.signatures, isEmpty);
  });

  test('le haut de la fiche : la classe, puis Niv. N', () {
    final view = sheet(run(level: 3), fr);

    expect(view.title, 'PALADIN');
    expect(view.level, 'Niv. 3');
  });
}
