import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/systems/intent_texts.dart';
import 'package:roguelike_card_game/game/systems/pack_rules.dart';
import 'package:roguelike_card_game/game/systems/status_readout.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/models/status_effect.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';
import 'package:roguelike_card_game/ui/widgets/hud/enemy_sheet_view.dart';

import 'intent_fixtures.dart';
import 'phase_fixtures.dart';
import 'summon_fixtures.dart';
import 'support_fixtures.dart';

/// Ce que la fiche d'un ennemi écrit, et où son cadre se pose (spec P-05,
/// §4.4 et §4.6).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ChargeCatalog charges;
  late EffectFamilyTable families;
  setUpAll(() async {
    final registry = await loadGameDataRegistry(rootBundle);
    charges = registry.charges;
    families = registry.encounterRules!.families;
  });

  final fr = lookupAppLocalizations(const Locale('fr'));
  final en = lookupAppLocalizations(const Locale('en'));

  const goblin = EnemyData(
    id: 'goblin',
    nameFr: 'Gobelin',
    nameEn: 'Goblin',
    maxHp: 14,
    baseDamage: 2,
    spritePath: '',
  );

  /// 9/14 PV, 4 d'armure, Puissance 2 plus un bonus de +2 : l'attaque de 2
  /// s'écrit 4, la Puissance aussi.
  EnemyInstance enemy({EnemyIntent? intent}) => EnemyInstance(
        data: goblin,
        stats: EntityStats(
          maxPv: 14,
          currentPv: 9,
          armure: 4,
          might: 2,
          statuses: const [
            StatusEffect(
              id: 'might',
              name: 'Puissance',
              type: StatusType.buff,
              value: 2,
              duration: 99,
            ),
            StatusEffect(
              id: 'poison',
              name: 'Poison',
              type: StatusType.debuff,
              value: 2,
              duration: 3,
            ),
          ],
        ),
        currentIntent: intent,
      );

  EnemySheetView sheet(EnemyInstance e, AppLocalizations l10n) =>
      EnemySheetView.of(e, board: const [],
          charges: charges, l10n: l10n, locale: l10n.localeName);

  test('sans intention', () {
    final view = sheet(enemy(), fr);

    expect(view.intentSentence, 'Intention pas encore connue.');
    expect(view.intentName, isEmpty);
    expect(view.pips.single.waiting, isTrue);
  });

  group('la regle de l intention (A29, B180)', () {
    /// Le Loup à m, la table des familles posée comme à la composition
    /// (spec P-05 vague 7, A11, A22).
    EnemyInstance wolf({double m = 1}) => CombatController.scaledEnemy(
          wolfTest,
          coefficient: m,
          families: families,
        );

    test('regle ponderee : Morsures 3×2 (2 chances sur 3) ou Croc 9 (1 sur 3), '
        'FR et EN', () {
      expect(
        sheet(wolf(), fr).intentRule,
        'Choisit au hasard : Morsures 3×2 (2 chances sur 3) ou Croc 9 '
        '(1 sur 3).',
      );
      expect(
        sheet(wolf(), en).intentRule,
        'Picks at random: Bites 3×2 (2 in 3) or Fang 9 (1 in 3).',
      );
    });

    test('regle ponderee a un acte haut : valeurs effectives', () {
      expect(
        sheet(wolf(m: 2), fr).intentRule,
        'Choisit au hasard : Morsures 6×2 (2 chances sur 3) ou Croc 18 '
        '(1 sur 3).',
      );
    });

    test('regle conditionnelle : Morsure 6 seul, Morsure 8 avec deux rats, FR '
        'et EN', () {
      final alone = instance(alphaTest);
      expect(sheet(alone, fr).intentRule,
          "Invoque tant qu'il a moins de deux rats ; sinon, Morsure 6.");
      expect(sheet(alone, en).intentRule,
          'Summons while it has fewer than two rats; otherwise, Bite 6.');
      final pack = alone.copyWith(livingSummons: 2, auraMight: 2);
      expect(sheet(pack, fr).intentRule,
          "Invoque tant qu'il a moins de deux rats ; sinon, Morsure 8.");
    });

    test('un ennemi en cycle n a pas de regle', () {
      expect(sheet(enemy(intent: attackIntent(2)), fr).intentRule, isNull);
      expect(sheet(instance(ratTest), fr).intentRule, isNull);
    });
  });

  /// Le Squelette de test, l'invoqué du Nécromancien (B190, B198).
  final skeletonTest = EnemyData(
    id: 'squelette_test',
    nameFr: 'Squelette',
    nameEn: 'Skeleton',
    namePluralFr: 'squelettes',
    namePluralEn: 'skeletons',
    maxHp: 12,
    baseDamage: 3,
    spritePath: 'squelette_test.png',
    shadowPath: 'squelette_test_shadow.png',
    intents: [attackIntent(3)],
  );

  /// Le choix du Nécromancien (B190, A23) : invoquer s'il n'a pas de
  /// Squelette, sinon Trait d'ombre 7.
  List<EnemyIntent> necroIntents() => [
        EnemyIntent(
          summonIntent(enemyId: 'squelette_test', max: 1).effects,
          when: IntentCondition.canSummon,
        ),
        EnemyIntent(
          attackIntent(7).effects,
          nameFr: "Trait d'ombre",
          nameEn: 'Shadow Bolt',
        ),
      ];

  test("max 1 : Invoque s il n a pas de Squelette ; sinon, Trait d ombre 7",
      () {
    final necro = EnemyData(
      id: 'necromancien_test',
      nameFr: 'Nécromancien',
      nameEn: 'Necromancer',
      tier: 3,
      maxHp: 26,
      baseDamage: 7,
      spritePath: 'necromancien_test.png',
      shadowPath: 'necromancien_test_shadow.png',
      intents: necroIntents(),
    ).withSummon(SummonLink(skeletonTest, 1));

    expect(sheet(instance(necro), fr).intentRule,
        "Invoque s'il n'a pas de Squelette ; sinon, Trait d'ombre 7.");
    expect(sheet(instance(necro), en).intentRule,
        'Summons if it has no Skeleton; otherwise, Shadow Bolt 7.');
  });

  group('la ligne de phase (B188, A19 a A21)', () {
    /// [data] au coefficient 1, dans la phase [phaseIndex], à [pv] PV si
    /// donné.
    EnemyInstance at(
      EnemyData data, {
      int phaseIndex = 0,
      int? pv,
    }) {
      final base = CombatController.scaledEnemy(
        data,
        coefficient: 1,
        families: families,
      );
      return base.copyWith(
        phaseIndex: phaseIndex,
        stats: base.stats.copyWith(currentPv: pv ?? base.stats.currentPv),
      );
    }

    test('une phase ponderee se lit par la regle de B180', () {
      final wolfInRage = EnemyData(
        id: 'loup_phase_test',
        nameFr: 'Loup',
        nameEn: 'Wolf',
        maxHp: 18,
        baseDamage: 6,
        spritePath: 'wolf_test.png',
        shadowPath: 'wolf_test_shadow.png',
        intents: [attackIntent(6)],
        phases: [phaseTest(below: 50, intents: wolfTest.intents)],
      );
      final before = at(wolfInRage);
      expect(sheet(before, fr).phaseLines, [
        'Sous 50 % de ses PV, la rage : Choisit au hasard : Morsures 3×2 '
            '(2 chances sur 3) ou Croc 9 (1 sur 3).',
      ]);
      expect(sheet(before, en).phaseLines, [
        'Below 50% of its HP, rage: Picks at random: Bites 3×2 (2 in 3) or '
            'Fang 9 (1 in 3).',
      ]);
      expect(sheet(before, fr).intentRule, isNull);

      // Dans la phase, la règle lit la liste courante.
      final inRage = at(wolfInRage, phaseIndex: 1, pv: 5);
      expect(sheet(inRage, fr).intentRule,
          'Choisit au hasard : Morsures 3×2 (2 chances sur 3) ou Croc 9 '
          '(1 sur 3).');
      expect(sheet(inRage, fr).phaseLines, [
        '💢 En rage : Choisit au hasard : Morsures 3×2 (2 chances sur 3) ou '
            'Croc 9 (1 sur 3).',
      ]);

      // Une liste sous condition se lit de même (A20).
      final necroInRage = EnemyData(
        id: 'necromancien_phase_test',
        nameFr: 'Nécromancien',
        nameEn: 'Necromancer',
        maxHp: 26,
        baseDamage: 7,
        spritePath: 'necromancien_test.png',
        shadowPath: 'necromancien_test_shadow.png',
        intents: [necroIntents().last],
        phases: [phaseTest(below: 50, intents: necroIntents())],
      ).withSummon(SummonLink(skeletonTest, 1));
      expect(sheet(at(necroInRage), fr).phaseLines, [
        "Sous 50 % de ses PV, la rage : Invoque s'il n'a pas de Squelette ; "
            "sinon, Trait d'ombre 7.",
      ]);
      expect(sheet(at(necroInRage), en).phaseLines, [
        'Below 50% of its HP, rage: Summons if it has no Skeleton; otherwise, '
            'Shadow Bolt 7.',
      ]);
    });

    test('un elan sans nom s ecrit comme un coup nomme, sans deux-points', () {
      final king = EnemyData(
        id: 'roi_phase_test',
        nameFr: 'Roi',
        nameEn: 'King',
        maxHp: 100,
        baseDamage: 26,
        spritePath: 'king_test.png',
        shadowPath: 'king_test_shadow.png',
        intents: [attackIntent(10)],
        phases: [
          phaseTest(
            below: 25,
            intents: [
              windUpIntent(),
              EnemyIntent(
                attackIntent(26).effects,
                nameFr: 'Écrasement royal',
                nameEn: 'Royal Crush',
              ),
            ],
          ),
        ],
      );
      final risen = at(king, phaseIndex: 1, pv: 20);

      expect(sheet(risen, fr).phaseLines, [
        '💢 En rage : Élan 26, puis Écrasement royal 26.',
      ]);
      expect(sheet(risen, en).phaseLines, [
        '💢 Enraged: Wind-up 26, then Royal Crush 26.',
      ]);
    });
  });

  test('un ecran plus etroit que le cadre ne fait rien lever', () {
    late Offset topLeft;
    expect(
      () => topLeft = SheetPlacement.topLeftFor(
        card: const Rect.fromLTRB(100, 100, 200, 400),
        screen: const Size(300, 800),
      ),
      returnsNormally,
    );

    expect(topLeft.dx, 16);
  });

  /// Un rat de l'alpha à deux rats : base 3, aura 1.
  EnemyInstance packMember() => PackRules.refresh([
        instance(alphaTest, id: 'A'),
        instance(ratTest.withTraits([const PackTrait(1)]),
            id: 'r1', summonerId: 'A'),
        instance(ratTest.withTraits([const PackTrait(1)]),
            id: 'r2', summonerId: 'A'),
      ])[1];

  test('la fiche : Puissance meute comprise, Meute puis Invoque, FR et EN', () {
    final rat = packMember();
    final frView = sheet(rat, fr);
    final enView = sheet(rat, en);

    expect(frView.might, 'Puissance 4');
    expect(enView.might, 'Might 4');
    expect([for (final e in frView.traits) e.text], ['🐾 Meute +1', '🔗 Invoqué']);
    expect(frView.traits.first.hint, '+1 Puissance tant que son invocateur vit.');
    expect(
      frView.traits.last.hint,
      'Ne rapporte ni XP ni or, et sa mort ne déclenche aucun effet « à chaque '
      'ennemi abattu ».',
    );
    expect([for (final e in enView.traits) e.text], ['🐾 Pack +1', '🔗 Summoned']);
    expect(
      enView.traits.last.hint,
      'Grants no XP or gold, and its death triggers no "on enemy killed" '
      'effect.',
    );
  });

  test('Invoque n est pas dans ofTraits : traits.length + 1 dans la fiche d '
      'un invoque', () {
    final rat = packMember();

    expect(StatusReadout.ofTraits(rat, charges, fr, 'fr'),
        hasLength(rat.data.traits.length));
    expect(StatusReadout.ofSummoned(rat, fr), hasLength(1));
    expect(sheet(rat, fr).traits, hasLength(rat.data.traits.length + 1));
    expect(StatusReadout.ofSummoned(instance(alphaTest, id: 'A'), fr), isEmpty);
  });
  group('un soutien sans cible, ou dont la cible est partie', () {
    /// Le Chaman de test qui annonce [intent] sur [target] ; le plateau
    /// [board] est celui que le rendu lit.
    void readAll(EnemyIntent intent, String? target, List<EnemyInstance> board) {
      final shaman = instance(shamanTest, id: 'chaman')
          .copyWith(currentIntent: intent, intentTargetId: target);
      for (final l10n in [fr, en]) {
        EnemySheetView.of(shaman,
            board: board,
            charges: charges,
            l10n: l10n,
            locale: l10n.localeName);
        IntentTexts.explanation(
          l10n,
          intent: intent,
          enemyName: 'Chaman',
          targetName:
              IntentTexts.targetNameOf(shaman, board, l10n.localeName),
        );
      }
    }

    test('la fiche et l infobulle ne levent pas', () {
      final brute = instance(bruteTest, id: 'brute');
      final dead = wounded(brute, 0);
      for (final intent in [shamanHeal, shamanBoost, shamanStrike]) {
        // Sans cible ; une cible nulle sur un plateau ; une cible absente du
        // plateau ; une cible tombée à 0 PV que le rendu retient encore ; une
        // cible présente.
        readAll(intent, null, const []);
        readAll(intent, null, [brute]);
        readAll(intent, 'parti', [brute]);
        readAll(intent, 'brute', [dead]);
        readAll(intent, 'brute', [brute]);
      }
    });
  });
}
