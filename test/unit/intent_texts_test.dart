import 'dart:ui';

import 'package:material_ui/material_ui.dart' show Icons;
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/intent_texts.dart';
import 'package:roguelike_card_game/game/systems/pack_rules.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/ui/widgets/hud/enemy_sheet_view.dart';

import 'intent_fixtures.dart';
import 'summon_fixtures.dart';
import 'shipped_data.dart';
import 'support_fixtures.dart';

/// Les textes d'une intention : la valeur de sa pastille compacte, la phrase de
/// son infobulle.
void main() {
  final fr = lookupAppLocalizations(const Locale('fr'));
  final en = lookupAppLocalizations(const Locale('en'));

  group('compactValue', () {
    test('une attaque montre ses dégâts nus', () {
      expect(IntentTexts.compactValue(attackIntent(12).lead, fr), '12');
    });
  });

  EnemyIntent strikeThen(
    int damage,
    String type,
    int value, {
    String? statusId,
    int? duration,
    EnemyEffectTarget target = EnemyEffectTarget.hero,
  }) =>
      EnemyIntent([
        attackIntent(damage).lead,
        EnemyEffect(
          CardEffect(
            type: type,
            value: value,
            statusId: statusId,
            duration: duration,
          ),
          target,
        ),
      ]);

  group('compactValue d un complement', () {
    test('un complement montre sa valeur nue, le vol de vie en pourcentage',
        () {
      EnemyEffect status(String id, int value, {int? duration}) =>
          strikeThen(1, 'apply_status', value,
                  statusId: id, duration: duration)
              .effects[1];
      expect(
          IntentTexts.compactValue(status('poison', 1, duration: 3), fr), '1');
      expect(IntentTexts.compactValue(status('freeze', 2), fr), '2');
      expect(
        IntentTexts.compactValue(
            strikeThen(1, 'steal_gold', 5).effects[1], fr),
        '5',
      );
      final drain = strikeThen(4, 'lifesteal', 50,
              target: EnemyEffectTarget.self)
          .effects[1];
      expect(IntentTexts.compactValue(drain, fr), '50 %');
      expect(IntentTexts.compactValue(drain, en), '50%');
      expect(IntentTexts.compactValue(guardIntent(10).lead, fr), '+10');
      expect(IntentTexts.compactValue(mightIntent(2).lead, fr), '+2');
    });
  });

  group('explanation d un complement', () {
    test('la phrase d un coup et de son complement, en francais et en anglais',
        () {
      final cases = [
        (
          lang: 'fr',
          l10n: fr,
          freeze: (name: 'Slime de givre', status: 'Gel'),
          crow: 'Corbeau',
          goblin: 'Gobelin',
          sentences: [
            'À son tour, Slime de givre attaquera le héros pour 3 dégâts et lui '
                'posera 2 Gel.',
            'À son tour, Corbeau attaquera le héros pour 4 dégâts et se '
                "soignera de 50 % des PV qu'il lui fera perdre.",
            'À son tour, Gobelin attaquera le héros pour 5 dégâts et lui volera '
                '5 or.',
          ],
        ),
        (
          lang: 'en',
          l10n: en,
          freeze: (name: 'Frost Slime', status: 'Freeze'),
          crow: 'Crow',
          goblin: 'Goblin',
          sentences: [
            'On its turn, Frost Slime will attack the hero for 3 damage and '
                'apply 2 Freeze.',
            'On its turn, Crow will attack the hero for 4 damage and heal for '
                '50% of the HP it takes.',
            'On its turn, Goblin will attack the hero for 5 damage and steal 5 '
                'gold.',
          ],
        ),
      ];
      for (final c in cases) {
        expect(
          IntentTexts.explanation(
            c.l10n,
            intent: strikeThen(3, 'apply_status', 2, statusId: 'freeze'),
            enemyName: c.freeze.name,
            statusName: (_) => c.freeze.status,
          ),
          c.sentences[0],
          reason: '${c.lang} : statut',
        );
        expect(
          IntentTexts.explanation(
            c.l10n,
            intent: strikeThen(4, 'lifesteal', 50,
                target: EnemyEffectTarget.self),
            enemyName: c.crow,
          ),
          c.sentences[1],
          reason: '${c.lang} : vol de vie',
        );
        expect(
          IntentTexts.explanation(
            c.l10n,
            intent: strikeThen(5, 'steal_gold', 5),
            enemyName: c.goblin,
          ),
          c.sentences[2],
          reason: '${c.lang} : larcin',
        );
      }
    });

    test('le singulier d un degat', () {
      expect(
        IntentTexts.explanation(
          fr,
          intent: strikeThen(1, 'apply_status', 2, statusId: 'freeze'),
          enemyName: 'Slime de givre',
          statusName: (_) => 'Gel',
        ),
        'À son tour, Slime de givre attaquera le héros pour 1 dégât et lui '
        'posera 2 Gel.',
      );
    });

    test('sans statusName, le nom vient de l10n.statusName', () {
      expect(
        IntentTexts.explanation(
          fr,
          intent: strikeThen(3, 'apply_status', 1,
              statusId: 'poison', duration: 3),
          enemyName: 'Gobelin',
        ),
        'À son tour, Gobelin attaquera le héros pour 3 dégâts et lui posera '
        '1 Poison.',
      );
      expect(
        IntentTexts.explanation(
          fr,
          intent: attackIntent(3),
          enemyName: 'Gobelin',
        ),
        'À son tour, Gobelin attaquera le héros pour 3 dégâts.',
      );
    });
  });

  test('3x2 : pastille du palier du total, libelle et phrases FR et EN, 1 '
      'degat au singulier', () {
    const loup = EnemyData(
      id: 'loup',
      nameFr: 'Loup',
      nameEn: 'Loup',
      maxHp: 18,
      baseDamage: 6,
      spritePath: '',
    );
    EnemyIntent multi(int value) => EnemyIntent([
          EnemyEffect(
            CardEffect(type: 'damage', value: value, hits: 2),
            EnemyEffectTarget.hero,
          ),
        ]);
    EnemySheetView sheet(AppLocalizations l10n, EnemyIntent intent) =>
        EnemySheetView.of(
          EnemyInstance(
            data: loup,
            stats: EntityStats(maxPv: 18, currentPv: 18, armure: 0, might: 6),
            currentIntent: intent,
          ),
          board: const [],
          charges: shippedChargeCatalog(),
          l10n: l10n,
          locale: l10n.localeName,
        );

    final pip = IntentPips.of(multi(3), skipped: false, l10n: fr).single;
    expect((pip.icon, pip.color, pip.value),
        (Icons.flash_on, const Color(0xFFFF7675), '3×2'));

    expect(IntentTexts.label(fr, multi(3)), 'Attaque : 3×2');
    expect(IntentTexts.label(en, multi(3)), 'Attack: 3×2');
    expect(
      IntentTexts.explanation(fr, intent: multi(3), enemyName: 'Loup'),
      'À son tour, Loup attaquera le héros 2 fois, pour 3 dégâts par coup.',
    );
    expect(
      IntentTexts.explanation(en, intent: multi(3), enemyName: 'Loup'),
      'On its turn, Loup will attack the hero 2 times, for 3 damage per hit.',
    );
    expect(sheet(fr, multi(3)).intentSentence,
        'Attaquera le héros 2 fois, pour 3 dégâts par coup.');
    expect(sheet(en, multi(3)).intentSentence,
        'Will attack the hero 2 times, for 3 damage per hit.');
    expect(
      IntentTexts.explanation(fr, intent: multi(1), enemyName: 'Loup'),
      'À son tour, Loup attaquera le héros 2 fois, pour 1 dégât par coup.',
    );
    expect(sheet(fr, multi(1)).intentSentence,
        'Attaquera le héros 2 fois, pour 1 dégât par coup.');
  });

  test('Brise-armure et Faiblesse posee : libelles et phrases, FR et EN', () {
    const voleur = EnemyData(
      id: 'voleur',
      nameFr: 'Voleur',
      nameEn: 'Voleur',
      maxHp: 20,
      baseDamage: 6,
      spritePath: '',
    );
    final breaker = EnemyIntent([
      EnemyEffect(
        const CardEffect(type: 'break_armor', value: 8),
        EnemyEffectTarget.hero,
      ),
    ]);
    EnemySheetView sheet(AppLocalizations l10n) => EnemySheetView.of(
          EnemyInstance(
            data: voleur,
            stats: EntityStats(maxPv: 20, currentPv: 20, armure: 0, might: 0),
            currentIntent: breaker,
          ),
          board: const [],
          charges: shippedChargeCatalog(),
          l10n: l10n,
          locale: l10n.localeName,
        );

    expect(IntentTexts.label(fr, breaker), 'Brise-armure : 8');
    expect(IntentTexts.label(en, breaker), 'Armor Break: 8');
    expect(
      IntentTexts.explanation(fr, intent: breaker, enemyName: 'Voleur'),
      "À son tour, Voleur brisera jusqu'à 8 d'Armure du héros, sans toucher "
      'ses PV.',
    );
    expect(
      IntentTexts.explanation(en, intent: breaker, enemyName: 'Voleur'),
      "On its turn, Voleur will break up to 8 of the hero's Armor, without "
      'touching their HP.',
    );
    expect(sheet(fr).intentName, 'Brise-armure');
    expect(sheet(fr).intentSentence,
        "Brisera jusqu'à 8 d'Armure du héros, sans toucher ses PV.");
    expect(sheet(en).intentSentence,
        "Will break up to 8 of the hero's Armor, without touching their HP.");
    expect(
      IntentTexts.explanation(
        fr,
        intent: strikeThen(8, 'apply_status', 1,
            statusId: 'weakness', duration: 1),
        enemyName: 'Squelette',
      ),
      'À son tour, Squelette attaquera le héros pour 8 dégâts et lui posera '
      '1 Faiblesse.',
    );
  });

  test('le soin de soi : le titre du soin, une phrase propre, FR et EN', () {
    final heal = EnemyIntent([healSelfEffect(228)]);
    final healer = instance(selfHealerTest, id: 'g')
        .copyWith(currentIntent: heal);
    EnemySheetView sheet(AppLocalizations l10n) => EnemySheetView.of(healer,
        board: const [],
        charges: shippedChargeCatalog(),
        l10n: l10n,
        locale: l10n.localeName);

    expect(IntentTexts.label(fr, heal), 'Soin : +228');
    expect(IntentTexts.compactValue(heal.lead, fr), '+228');
    expect(
      IntentTexts.explanation(fr, intent: heal, enemyName: 'Liche'),
      'À son tour, Liche se soignera de 228 PV.',
    );
    expect(
      IntentTexts.explanation(en, intent: heal, enemyName: 'Lich'),
      'On its turn, Lich will heal itself for 228 HP.',
    );
    expect(sheet(fr).intentSentence, 'Se soignera de 228 PV.');
    expect(sheet(en).intentSentence, 'Will heal itself for 228 HP.');
  });

  test('coup percant : la phrase de l infobulle, en ignorant son armure, FR '
      'et EN', () {
    String inFr(EnemyIntent intent) =>
        IntentTexts.explanation(fr, intent: intent, enemyName: 'Chevalier');
    String inEn(EnemyIntent intent) =>
        IntentTexts.explanation(en, intent: intent, enemyName: 'Chevalier');

    expect(inFr(pierceIntent(11)),
        'À son tour, Chevalier attaquera le héros pour 11 dégâts, en ignorant '
        'son armure.');
    expect(inEn(pierceIntent(11)),
        'On its turn, Chevalier will attack the hero for 11 damage, ignoring '
        'their armor.');
    expect(inFr(pierceIntent(1)),
        'À son tour, Chevalier attaquera le héros pour 1 dégât, en ignorant '
        'son armure.');
    expect(inFr(pierceIntent(3, hits: 2)),
        'À son tour, Chevalier attaquera le héros 2 fois, pour 3 dégâts par '
        'coup, en ignorant son armure.');
    expect(inEn(pierceIntent(3, hits: 2)),
        'On its turn, Chevalier will attack the hero 2 times, for 3 damage '
        'per hit, ignoring their armor.');

    // Un complément suit : la phrase du coup et de son complément, puis
    // « …, en ignorant son armure. » (B197).
    final poisoned = EnemyIntent([
      pierceIntent(11).lead,
      const EnemyEffect(
        CardEffect(
            type: 'apply_status', value: 2, statusId: 'poison', duration: 3),
        EnemyEffectTarget.hero,
      ),
    ]);
    expect(inFr(poisoned),
        'À son tour, Chevalier attaquera le héros pour 11 dégâts et lui posera '
        '2 Poison, en ignorant son armure.');
    expect(inEn(poisoned),
        'On its turn, Chevalier will attack the hero for 11 damage and apply '
        '2 Poison, ignoring their armor.');

    // Un coup sans `pierce` ne change pas.
    expect(inFr(attackIntent(11)),
        'À son tour, Chevalier attaquera le héros pour 11 dégâts.');
  });

  test('l infobulle compte : 0 sur 2, 1 sur 2 apres une invocation, puis '
      'apres la mort d un rat, FR et EN', () {
    final leader = instance(summonerTest, id: 'S');
    final r1 = instance(ratTest, id: 'r1', summonerId: 'S');
    final r2 = instance(ratTest, id: 'r2', summonerId: 'S');
    String tooltip(AppLocalizations l10n, List<EnemyInstance> board) {
      final s = PackRules.refresh(board).first;
      return IntentTexts.explanation(
        l10n,
        intent: summonIntent(),
        enemyName: s.data.getName(l10n.localeName),
        summon: IntentTexts.summonOf(s, l10n.localeName),
      );
    }

    expect(
      tooltip(fr, [leader]),
      'À son tour, Meneur invoquera un Rat test à ses côtés (il en a 0 sur '
      '2).',
    );
    expect(
      tooltip(en, [leader]),
      'On its turn, Leader will summon a Test Rat at its side (it has 0 of '
      '2).',
    );
    expect(tooltip(fr, [leader, r1]), contains('(il en a 1 sur 2)'));
    expect(tooltip(en, [leader, r1]), contains('(it has 1 of 2)'));
    expect(tooltip(fr, [leader, r1, r2]), contains('(il en a 2 sur 2)'));
    expect(tooltip(fr, [leader, r2]), contains('(il en a 1 sur 2)'));
    expect(tooltip(en, [leader, r2]), contains('(it has 1 of 2)'));
    expect(IntentTexts.summonOf(r1, 'fr'), isNull);
    expect(
      IntentTexts.explanation(
        fr,
        intent: summonIntent(value: 2),
        enemyName: 'Meneur',
        summon: IntentTexts.summonOf(leader, 'fr'),
      ),
      'À son tour, Meneur invoquera 2 Rat test à ses côtés (il en a 0 sur 2).',
    );
  });

  group('explanation', () {
    test('chaque type d\'intention a sa phrase, avec le nom et la valeur', () {
      expect(
        IntentTexts.explanation(
          fr,
          intent: attackIntent(25),
          enemyName: 'Gobelin',
        ),
        'À son tour, Gobelin attaquera le héros pour 25 dégâts.',
      );
      expect(
        IntentTexts.explanation(
          fr,
          intent: attackIntent(1),
          enemyName: 'Gobelin',
        ),
        'À son tour, Gobelin attaquera le héros pour 1 dégât.',
      );
      expect(
        IntentTexts.explanation(
          fr,
          intent: guardIntent(10),
          enemyName: 'Gobelin',
        ),
        'À son tour, Gobelin gagnera 10 d\'Armure.',
      );
      expect(
        IntentTexts.explanation(
          en,
          intent: mightIntent(2),
          enemyName: 'Goblin',
        ),
        'On its turn, Goblin will gain 2 Might.',
      );
    });

    test('un ennemi gelé dit qu\'il ne fera rien, à la place', () {
      expect(
        IntentTexts.explanation(
          fr,
          intent: attackIntent(12),
          enemyName: 'Gobelin',
          skippedState: 'Gelé',
        ),
        fr.intentSkipped('Gelé'),
      );
    });

    test('sans intention, la phrase dit qu\'elle n\'est pas encore connue', () {
      expect(
        IntentTexts.explanation(
          en,
          intent: null,
          enemyName: 'Goblin',
        ),
        en.intentWaitingExplanation('Goblin'),
      );
    });
  });
}
