import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/systems/intent_texts.dart';
import 'package:roguelike_card_game/game/systems/pack_rules.dart';
import 'package:roguelike_card_game/game/systems/status_readout.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import 'package:roguelike_card_game/models/charge_track.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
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

/// Le m des maquettes de Q2 : la Puissance de frappe d'autrefois à l'acte 11
/// au niveau 8, 1,28 x 3,0517578125 — les nombres de leurs lignes de phase.
const double _q2 = 3.90625;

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
  EnemyInstance enemy({
    EnemyIntent? intent,
    int armor = 4,
    bool withBonus = true,
    Map<String, ChargeTrack> tracks = const {},
  }) =>
      EnemyInstance(
        data: goblin,
        stats: EntityStats(
          maxPv: 14,
          currentPv: 9,
          armure: armor,
          might: 2,
          statuses: [
            if (withBonus)
              const StatusEffect(
                id: 'might',
                name: 'Puissance',
                type: StatusType.buff,
                value: 2,
                duration: 99,
              ),
            const StatusEffect(
              id: 'poison',
              name: 'Poison',
              type: StatusType.debuff,
              value: 2,
              duration: 3,
            ),
          ],
          charges: tracks,
        ),
        currentIntent: intent,
      );

  EnemySheetView sheet(EnemyInstance e, AppLocalizations l10n) =>
      EnemySheetView.of(e,
          charges: charges, l10n: l10n, locale: l10n.localeName);

  test('la fiche d un ennemi, en francais', () {
    final view = sheet(enemy(intent: attackIntent(2)), fr);

    expect(view.title, 'GOBELIN');
    expect(view.currentPv, 9);
    expect(view.maxPv, 14);
    expect(view.armor, 'Armure 4');
    expect(view.might, 'Puissance 4');
    expect(view.intentName, 'Attaque Rapide');
    expect(view.intentSentence, 'Attaquera le héros pour 4 dégâts.');
    expect(view.bonuses, hasLength(1));
    expect(view.alterations, hasLength(1));
    expect(view.alterations.single.text, endsWith('· encore 3 tours'));
  });

  test('la fiche d un ennemi, en anglais', () {
    final view = sheet(enemy(intent: attackIntent(2)), en);

    expect(view.title, 'GOBLIN');
    expect(view.currentPv, 9);
    expect(view.maxPv, 14);
    expect(view.armor, 'Armor 4');
    expect(view.might, 'Might 4');
    expect(view.intentName, 'Quick Attack');
    expect(view.intentSentence, 'Will attack the hero for 4 damage.');
    expect(view.alterations.single.text, endsWith('· 3 turns left'));
  });

  test('un ennemi gele dit qu il ne fait rien', () {
    final frozen = charges['freeze']!;
    final view = sheet(
      enemy(intent: attackIntent(2), tracks: {
        'freeze': ChargeTrack(
          threshold: 3,
          ruptures: 1,
          state: ChargeState.brokenPending,
          rupture: frozen.ruptureFor(ChargeBearer.enemy),
        ),
      }),
      fr,
    );

    expect(view.intentSentence, 'Gelé : ne fait rien ce tour');
  });

  test('sans intention', () {
    final view = sheet(enemy(), fr);

    expect(view.intentSentence, 'Intention pas encore connue.');
    expect(view.intentName, isEmpty);
    expect(view.pips.single.waiting, isTrue);
  });

  test('sans bonus, pas de section bonus (B34)', () {
    final view = sheet(enemy(withBonus: false), fr);

    expect(view.bonuses, isEmpty);
  });

  test('l armure se montre a 0', () {
    final view = sheet(enemy(armor: 0), fr);

    expect(view.armor, 'Armure 0');
  });

  test('1 degat au singulier', () {
    const rat = EnemyData(
      id: 'rat',
      nameFr: 'Rat',
      nameEn: 'Rat',
      maxHp: 14,
      baseDamage: 1,
      spritePath: '',
    );
    final weak = EnemyInstance(
      data: rat,
      stats: EntityStats(maxPv: 14, currentPv: 14, armure: 0, might: 1),
      currentIntent: attackIntent(1),
    );

    expect(sheet(weak, fr).intentSentence, 'Attaquera le héros pour 1 dégât.');
  });

  /// Sans le bonus de Puissance, le coup s'écrit tel qu'il est posé.
  EnemyIntent strikeThen(EnemyEffect follow, int damage) =>
      EnemyIntent([attackIntent(damage).lead, follow]);

  test('la fiche d une intention a deux effets nomme la charge au catalogue',
      () {
    final intent = strikeThen(
      const EnemyEffect(
        CardEffect(type: 'apply_status', value: 2, statusId: 'freeze'),
        EnemyEffectTarget.hero,
      ),
      3,
    );
    final view = sheet(enemy(intent: intent, withBonus: false), fr);
    expect(view.intentName, 'Attaque Rapide');
    expect(view.intentSentence,
        'Attaquera le héros pour 3 dégâts et lui posera 2 Gel.');
    expect(sheet(enemy(intent: intent, withBonus: false), en).intentSentence,
        'Will attack the hero for 3 damage and apply 2 Freeze.');
  });

  test('la fiche : le vol de vie et le larcin', () {
    final drain = strikeThen(
      const EnemyEffect(
        CardEffect(type: 'lifesteal', value: 50),
        EnemyEffectTarget.self,
      ),
      4,
    );
    final steal = strikeThen(
      const EnemyEffect(
        CardEffect(type: 'steal_gold', value: 5),
        EnemyEffectTarget.hero,
      ),
      5,
    );
    expect(
      sheet(enemy(intent: drain, withBonus: false), fr).intentSentence,
      "Attaquera le héros pour 4 dégâts et se soignera de 50 % des PV qu'il "
      'lui fera perdre.',
    );
    expect(sheet(enemy(intent: steal, withBonus: false), fr).intentSentence,
        'Attaquera le héros pour 5 dégâts et lui volera 5 or.');
  });

  test('la fiche d un coup percant : Attaque perçante, en ignorant son armure, '
      'FR et EN', () {
    const knight = EnemyData(
      id: 'chevalier',
      nameFr: 'Chevalier',
      nameEn: 'Knight',
      maxHp: 40,
      baseDamage: 9,
      spritePath: '',
    );
    EnemySheetView of(AppLocalizations l10n, EnemyIntent intent) => sheet(
          EnemyInstance(
            data: knight,
            stats: EntityStats(maxPv: 40, currentPv: 40, armure: 0, might: 9),
            currentIntent: intent,
          ),
          l10n,
        );

    final fr11 = of(fr, pierceIntent(11));
    expect(fr11.intentName, 'Attaque perçante');
    expect(fr11.intentSentence,
        'Attaquera le héros pour 11 dégâts, en ignorant son armure.');
    expect(fr11.pips.single.pierce, isTrue);
    final en11 = of(en, pierceIntent(11));
    expect(en11.intentName, 'Piercing Attack');
    expect(en11.intentSentence,
        'Will attack the hero for 11 damage, ignoring their armor.');
    expect(of(fr, pierceIntent(3, hits: 2)).intentSentence,
        'Attaquera le héros 2 fois, pour 3 dégâts par coup, en ignorant son '
        'armure.');
    expect(of(en, pierceIntent(3, hits: 2)).intentSentence,
        'Will attack the hero 2 times, for 3 damage per hit, ignoring their '
        'armor.');
    final stealing = EnemyIntent([
      pierceIntent(11).lead,
      const EnemyEffect(
        CardEffect(type: 'steal_gold', value: 5),
        EnemyEffectTarget.hero,
      ),
    ]);
    expect(of(fr, stealing).intentSentence,
        'Attaquera le héros pour 11 dégâts et lui volera 5 or, en ignorant son '
        'armure.');
    expect(of(en, stealing).intentSentence,
        'Will attack the hero for 11 damage and steal 5 gold, ignoring their '
        'armor.');
  });

  test('la fiche : Invoquera un Rat test a ses cotes (il en a 0 sur 2)', () {
    final leader = instance(summonerTest).copyWith(
      currentIntent: summonerTest.intents.first,
    );
    final fiche = sheet(leader, fr);
    expect(fiche.intentName, 'Invocation');
    expect(fiche.intentSentence,
        'Invoquera un Rat test à ses côtés (il en a 0 sur 2).');
    expect(sheet(leader, en).intentSentence,
        'Will summon a Test Rat at its side (it has 0 of 2).');
  });

  group('la regle de l intention (A29, B180)', () {
    /// Le Loup à m, la table des familles posée comme à la composition
    /// (spec P-05 vague 7, A11, A22).
    EnemyInstance wolf({double m = 1, EnemyData? data}) =>
        CombatController.scaledEnemy(
          data ?? wolfTest,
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

    test('une option sans nom retombe sur le libelle de son genre', () {
      final unnamed = EnemyData(
        id: wolfTest.id,
        maxHp: wolfTest.maxHp,
        baseDamage: wolfTest.baseDamage,
        spritePath: wolfTest.spritePath,
        shadowPath: wolfTest.shadowPath,
        intents: [wolfTest.intents.first, EnemyIntent(attackIntent(9).effects, weight: 1)],
      );

      expect(
        sheet(wolf(data: unnamed), fr).intentRule,
        'Choisit au hasard : Morsures 3×2 (2 chances sur 3) ou Attaque : 9 '
        '(1 sur 3).',
      );
    });

    test('un ennemi en cycle n a pas de regle', () {
      expect(sheet(enemy(intent: attackIntent(2)), fr).intentRule, isNull);
      expect(sheet(instance(ratTest), fr).intentRule, isNull);
    });

    test('regle : le pluriel ICU au milieu de la phrase', () {
      expect(fr.sheetIntentRuleConditional('3', 'rats', 'Morsure 6'),
          "Invoque tant qu'il a moins de trois rats ; sinon, Morsure 6.");
      expect(fr.sheetIntentRuleConditional('4', 'rats', 'Morsure 6'),
          "Invoque tant qu'il a moins de 4 rats ; sinon, Morsure 6.");
      expect(en.sheetIntentRuleConditional('1', 'rats', 'Bite 6'),
          'Summons while it has fewer than one rats; otherwise, Bite 6.');
      expect(fr.intentRuleOptionFirst('Croc 9', 1, 3), 'Croc 9 (1 chance sur 3)');
      expect(fr.intentRuleOptionFirst('Croc 9', 2, 3), 'Croc 9 (2 chances sur 3)');
      expect(fr.intentRuleOption('Croc 9', 1, 3), 'Croc 9 (1 sur 3)');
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
    /// [data] au coefficient [coefficient], dans la phase [phaseIndex], à
    /// [pv] PV si donné.
    EnemyInstance at(
      EnemyData data, {
      double coefficient = 1,
      int phaseIndex = 0,
      int? pv,
    }) {
      final base = CombatController.scaledEnemy(
        data,
        coefficient: coefficient,
        families: families,
      );
      return base.copyWith(
        phaseIndex: phaseIndex,
        stats: base.stats.copyWith(currentPv: pv ?? base.stats.currentPv),
      );
    }

    test('avant le seuil : Sous 50 % de ses PV, la rage : Massue 51, puis '
        'Frappe énorme 78, au m des maquettes de Q2, FR et EN', () {
      final ogre = at(ogreTest, coefficient: _q2);
      expect(ogre.stats.might, 39);
      expect(sheet(ogre, fr).phaseLines,
          ['Sous 50 % de ses PV, la rage : Massue 51, puis Frappe énorme 78.']);
      expect(sheet(ogre, en).phaseLines,
          ['Below 50% of its HP, rage: Club 51, then Mighty Blow 78.']);
      expect(sheet(ogre, fr).notches, [0.5]);
      expect(sheet(ogre, fr).intentRule, isNull,
          reason: 'la racine de l Ogre est un cycle');

      expect(sheet(instance(slimeTest), fr).phaseLines, isEmpty);
      expect(sheet(instance(slimeTest), fr).notches, isEmpty);
    });

    test('dans la phase : 💢 En rage : …', () {
      final ogre = at(ogreTest, coefficient: _q2, phaseIndex: 1, pv: 20);
      expect(sheet(ogre, fr).phaseLines,
          ['💢 En rage : Massue 51, puis Frappe énorme 78.']);
      expect(sheet(ogre, en).phaseLines,
          ['💢 Enraged: Club 51, then Mighty Blow 78.']);
      expect(sheet(ogre, fr).notches, isEmpty);
    });

    test('une liste d une intention : …, a chaque tour', () {
      final enraged = at(ogreDeuxSeuils, phaseIndex: 1, pv: 20);
      expect(sheet(enraged, fr).phaseLines, [
        '💢 En rage : Massue 13, puis Frappe énorme 20.',
        'Sous 25 % de ses PV, la fureur : Frappe énorme 24, à chaque tour.',
      ]);
      expect(sheet(enraged, en).phaseLines, [
        '💢 Enraged: Club 13, then Mighty Blow 20.',
        'Below 25% of its HP, fury: Mighty Blow 24, every turn.',
      ]);
      expect(sheet(enraged, fr).notches, [0.25]);

      final furious = at(ogreDeuxSeuils, phaseIndex: 2, pv: 10);
      expect(sheet(furious, fr).phaseLines,
          ['🔥 En fureur : Frappe énorme 24, à chaque tour.']);
      expect(sheet(furious, en).phaseLines,
          ['🔥 Furious: Mighty Blow 24, every turn.']);
    });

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
  });

  const screen = Size(1280, 800);

  test('les vrais fichiers : la regle du Loup et celle de l alpha, la phrase de '
      'l invocation et le Brise-armure, FR et EN (spec 6.2, 6.4)', () async {
    final registry = await loadGameDataRegistry(rootBundle);
    EnemyData real(String id) => registry.enemies.firstWhere((e) => e.id == id);

    final wolf = instance(real('loup_ombres'));
    expect(
      sheet(wolf, fr).intentRule,
      'Choisit au hasard : Morsures 3×2 (2 chances sur 3) ou Croc 9 '
      '(1 sur 3).',
    );
    expect(
      sheet(wolf, en).intentRule,
      'Picks at random: Bites 3×2 (2 in 3) or Fang 9 (1 in 3).',
    );

    final alpha = instance(real('rat_alpha'));
    expect(
      sheet(alpha, fr).intentRule,
      "Invoque tant qu'il a moins de deux rats ; sinon, Morsure 6.",
    );
    expect(
      sheet(alpha, en).intentRule,
      'Summons while it has fewer than two rats; otherwise, Bite 6.',
    );
    final phrases = {
      fr: "À son tour, Rat alpha invoquera un Rat à ses côtés (il en a 0 sur 2).",
      en: 'On its turn, Alpha Rat will summon a Rat at its side (it has 0 of 2).',
    };
    for (final entry in phrases.entries) {
      final l10n = entry.key;
      expect(
        IntentTexts.explanation(
          l10n,
          intent: alpha.data.intents.first,
          enemyName: alpha.data.getName(l10n.localeName),
          summon: IntentTexts.summonOf(alpha, l10n.localeName),
        ),
        entry.value,
      );
    }

    final thief = real('voleur_cryptes');
    expect(IntentTexts.label(fr, thief.intents.first), 'Brise-armure : 8');
    expect(IntentTexts.label(en, thief.intents.first), 'Armor Break: 8');
  });

  test('les vrais fichiers du tier 3 : les phases de l Ogre et de la '
      'Gargouille, la regle du Necromancien, la phrase du Chevalier, FR et EN '
      '(B9, B10, B12)', () async {
    final registry = await loadGameDataRegistry(rootBundle);
    EnemyData real(String id) => registry.enemies.firstWhere((e) => e.id == id);
    EnemyInstance at(
      EnemyData data, {
      double coefficient = 1,
      int phaseIndex = 0,
      int? pv,
    }) {
      final base = CombatController.scaledEnemy(
        data,
        coefficient: coefficient,
        families: families,
      );
      return base.copyWith(
        phaseIndex: phaseIndex,
        stats: base.stats.copyWith(currentPv: pv ?? base.stats.currentPv),
      );
    }

    // L'Ogre au m des maquettes de Q2.
    final ogreData = real('ogre_bourrin');
    final ogre = at(ogreData, coefficient: _q2);
    expect(sheet(ogre, fr).phaseLines,
        ['Sous 50 % de ses PV, la rage : Massue 51, puis Frappe énorme 78.']);
    expect(sheet(ogre, en).phaseLines,
        ['Below 50% of its HP, rage: Club 51, then Mighty Blow 78.']);
    expect(sheet(ogre, fr).notches, [0.5]);
    final enraged = at(ogreData, coefficient: _q2, phaseIndex: 1, pv: 20);
    expect(sheet(enraged, fr).phaseLines,
        ['💢 En rage : Massue 51, puis Frappe énorme 78.']);
    expect(sheet(enraged, en).phaseLines,
        ['💢 Enraged: Club 51, then Mighty Blow 78.']);
    expect(sheet(enraged, fr).notches, isEmpty);

    // La Gargouille : une seule intention dans l'éveil, dite à chaque tour.
    final gargoyleData = real('gargouille_animee');
    final stone = at(gargoyleData);
    expect(sheet(stone, fr).phaseLines,
        ["Sous 50 % de ses PV, l'éveil : Griffes 6×2, à chaque tour."]);
    expect(sheet(stone, en).phaseLines,
        ['Below 50% of its HP, awakening: Claws 6×2, every turn.']);
    expect(sheet(stone, fr).notches, [0.5]);
    final awake = at(gargoyleData, phaseIndex: 1, pv: 10);
    expect(sheet(awake, fr).phaseLines,
        ['👁️ Éveillée : Griffes 6×2, à chaque tour.']);
    expect(sheet(awake, en).phaseLines,
        ['👁️ Awakened: Claws 6×2, every turn.']);
    expect(sheet(awake, fr).notches, isEmpty);

    // Le Nécromancien : la condition, et rien de tel pour les cycles.
    final necro = instance(real('necromancien_novice'));
    expect(sheet(necro, fr).intentRule,
        "Invoque s'il n'a pas de Squelette ; sinon, Trait d'ombre 7.");
    expect(sheet(necro, en).intentRule,
        'Summons if it has no Skeleton; otherwise, Shadow Bolt 7.');
    expect(sheet(stone, fr).intentRule, isNull);
    expect(sheet(ogre, fr).intentRule, isNull);

    // Le Chevalier : sa frappe perçante, dite à la fiche.
    final knight = instance(real('chevalier_dechu'));
    final pierce = knight.copyWith(
      currentIntent: knight.data.intents.last,
    );
    expect(sheet(pierce, fr).intentName, 'Attaque perçante');
    expect(sheet(pierce, en).intentName, 'Piercing Attack');
    expect(sheet(pierce, fr).intentSentence,
        'Attaquera le héros pour 11 dégâts, en ignorant son armure.');
    expect(sheet(pierce, en).intentSentence,
        'Will attack the hero for 11 damage, ignoring their armor.');
  });

  test('le cadre se pose a droite s il tient', () {
    final topLeft = SheetPlacement.topLeftFor(
      card: Rect.fromLTWH(100, 100, 200, 300),
      screen: screen,
    );

    expect(topLeft, const Offset(324, 100));
  });

  test('sinon a gauche', () {
    final topLeft = SheetPlacement.topLeftFor(
      card: const Rect.fromLTRB(900, 100, 1100, 400),
      screen: screen,
    );

    expect(topLeft.dx, 566);
  });

  test('sans place des deux cotes, du cote le plus large, borne', () {
    final topLeft = SheetPlacement.topLeftFor(
      card: const Rect.fromLTRB(200, 100, 450, 400),
      screen: const Size(600, 800),
    );

    expect(topLeft.dx, 16);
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

  test('le haut ne monte pas au-dessus de la marge', () {
    final topLeft = SheetPlacement.topLeftFor(
      card: Rect.fromLTWH(100, 4, 200, 300),
      screen: screen,
    );

    expect(topLeft.dy, 16);
  });

  test('la fiche : la section des traits, le butin parmi les bonus', () {
    const dodger = EnemyData(
      id: 'dodger',
      nameFr: 'Esquiveur',
      nameEn: 'Dodger',
      maxHp: 14,
      baseDamage: 2,
      spritePath: '',
      traits: [DodgeTrait(20)],
    );
    final view = sheet(
      EnemyInstance(
        data: dodger,
        stats: EntityStats(maxPv: 14, currentPv: 14, armure: 0, might: 0),
        loot: 5,
      ),
      fr,
    );

    expect(view.traits.single.text, '💨 Esquive 20 %');
    expect(
      view.traits.single.hint,
      "Esquive 20 % des coups du héros : un coup esquivé n'inflige rien, et ne "
      'pose rien de ce que la carte pose ensuite sur lui.',
    );
    expect(view.bonuses.last.text, '💰 Butin : 5 or');
    expect(sheet(enemy(), fr).traits, isEmpty);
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
}
