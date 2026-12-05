import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';
import 'package:roguelike_card_game/models/data/model_extensions.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';
import 'package:roguelike_card_game/ui/widgets/effect_style.dart';
import 'package:roguelike_card_game/tutorial/widgets/tutorial_enemy_intents_widget.dart';
import 'package:roguelike_card_game/game/systems/intent_texts.dart';

import 'intent_fixtures.dart';
import 'summon_fixtures.dart';

/// Les pastilles d'une intention, calculées sans écran (spec P-05, §4.2).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late GameDataRegistry registry;
  setUpAll(() async {
    registry = await loadGameDataRegistry(rootBundle);
  });

  final fr = lookupAppLocalizations(const Locale('fr'));
  final en = lookupAppLocalizations(const Locale('en'));

  IntentPip single(EnemyIntent? intent, {bool skipped = false}) {
    final pips = IntentPips.of(intent, skipped: skipped, l10n: fr);
    expect(pips, hasLength(1));
    return pips.single;
  }

  test('chaque palier d attaque a son icone et sa couleur', () {
    final low = single(attackIntent(5));
    expect(low.icon, Icons.bolt);
    expect(low.color, const Color(0xFFF39C12));
    expect(low.value, '5');

    final medium = single(attackIntent(8));
    expect(medium.icon, Icons.flash_on);
    expect(medium.color, const Color(0xFFFF7675));
    expect(medium.value, '8');

    final heavy = single(attackIntent(15));
    expect(heavy.icon, Icons.whatshot);
    expect(heavy.color, const Color(0xFFE74C3C));

    final devastating = single(attackIntent(22));
    expect(devastating.icon, Icons.gavel);
    expect(devastating.color, const Color(0xFFC0392B));
  });

  test('coup percant : icone propre, couleur du palier de son total aux trois '
      'seuils', () {
    for (final (below, at) in [(5, 6), (11, 12), (19, 20)]) {
      for (final total in [below, at]) {
        final pip = single(pierceIntent(total));
        final tier = single(attackIntent(total));
        expect(pip.pierce, isTrue, reason: '$total');
        expect(tier.pierce, isFalse, reason: '$total');
        expect(pip.color, tier.color, reason: '$total');
        expect(pip.value, '$total');
      }
      expect(single(pierceIntent(below)).color,
          isNot(single(pierceIntent(at)).color));
    }
    // 3×2 : le palier de son total, 6, une Attaque.
    final multi = single(pierceIntent(3, hits: 2, pierce: 50));
    expect((multi.pierce, multi.color, multi.value),
        (true, const Color(0xFFFF7675), '3×2'));
    // Un ennemi gelé : grisée et barrée, toujours perçante.
    final frozen = single(pierceIntent(11), skipped: true);
    expect((frozen.pierce, frozen.color, frozen.struck),
        (true, Colors.white38, true));
    expect(() => IntentPips.visuals(IntentKind.piercingAttack),
        throwsArgumentError);
  });

  test('le Chevalier livre : la pastille percante (B197)', () {
    final knight = registry.enemies.firstWhere((e) => e.id == 'chevalier_dechu');
    final pip = single(knight.intents.last);
    expect(pip.pierce, isTrue);
    expect(pip.value, '11');
    expect(pip.color, single(attackIntent(11)).color);
    expect(IntentTexts.label(fr, knight.intents.last), 'Attaque perçante : 11');
    expect(IntentTexts.label(en, knight.intents.last), 'Piercing Attack: 11');
    // Ses deux autres intentions restent des pastilles ordinaires.
    expect(single(knight.intents.first).pierce, isFalse);
    expect(single(knight.intents[1]).pierce, isFalse);
  });

  test('titre Attaque percante, FR et EN', () {
    expect(IntentKind.piercingAttack.title(fr), 'Attaque perçante');
    expect(IntentKind.piercingAttack.title(en), 'Piercing Attack');
    expect(IntentTexts.label(fr, pierceIntent(11)), 'Attaque perçante : 11');
    expect(IntentTexts.label(en, pierceIntent(11)), 'Piercing Attack: 11');
    expect(IntentTexts.label(fr, pierceIntent(3, hits: 2)),
        'Attaque perçante : 3×2');
    expect(IntentTexts.label(en, pierceIntent(3, hits: 2)),
        'Piercing Attack: 3×2');
  });

  test('les seuils 6, 12 et 20 ouvrent le palier suivant', () {
    for (final (below, at) in [(5, 6), (11, 12), (19, 20)]) {
      expect(single(attackIntent(below)).icon, isNot(single(attackIntent(at)).icon));
    }
  });

  test('la Defense prend le bouclier bleu, le Buff la fleche violette (B31)',
      () {
    final defend = single(guardIntent(3));
    expect(defend.icon, Icons.shield);
    expect(defend.color, const Color(0xFF448AFF));
    expect(defend.value, '+3');

    final buff = single(mightIntent(2));
    expect(buff.icon, Icons.trending_up);
    expect(buff.color, const Color(0xFFE040FB));
    expect(buff.value, '+2');
  });

  test('sans intention : le sablier, En attente... et waiting', () {
    final waiting = single(null);

    expect(waiting.icon, Icons.hourglass_empty);
    expect(waiting.color, Colors.white30);
    expect(waiting.waiting, isTrue);
    expect(waiting.struck, isFalse);
    expect(waiting.value, 'En attente...');
    expect(IntentPips.of(null, skipped: false, l10n: en).single.value,
        'Waiting...');
  });

  test('un ennemi gele garde icone et valeur, grisees et barrees', () {
    final frozen = single(attackIntent(8), skipped: true);

    expect(frozen.icon, Icons.flash_on);
    expect(frozen.color, Colors.white38);
    expect(frozen.value, '8');
    expect(frozen.struck, isTrue);
    expect(frozen.waiting, isFalse);

    final idle = single(null, skipped: true);
    expect(idle.icon, Icons.hourglass_empty);
    expect(idle.waiting, isTrue);
    expect(idle.struck, isFalse);
  });

  test('une intention de deux effets rend deux pastilles dans l ordre de ses '
      'effets', () {
    final pips = IntentPips.of(
      EnemyIntent([
        EnemyEffect(
          const CardEffect(type: 'armor', value: 6),
          EnemyEffectTarget.self,
        ),
        EnemyEffect(
          const CardEffect(type: 'damage', value: 8),
          EnemyEffectTarget.hero,
        ),
      ]),
      skipped: false,
      l10n: fr,
    );
    expect([for (final pip in pips) pip.icon], [Icons.shield, Icons.flash_on]);
    expect([for (final pip in pips) pip.value], ['+6', '8']);
  });

  EnemyEffect status(String id, int value) => EnemyEffect(
        CardEffect(type: 'apply_status', value: value, statusId: id),
        EnemyEffectTarget.hero,
      );

  test('les pastilles d un statut pose : celles de effect_icons.json', () {
    for (final id in ['poison', 'freeze', 'burn', 'shock']) {
      final (icon, color) = IntentPips.followVisuals(status(id, 1));
      final expected = effectVisualsOf(registry.effectIcons, 'status:$id');
      expect(icon, expected.icon, reason: id);
      expect(color, expected.color, reason: id);
    }
  });

  test('Brise-armure : remove_moderator, 0xFFFF6E40, 8 sans signe', () {
    final pip = single(EnemyIntent([
      EnemyEffect(
        const CardEffect(type: 'break_armor', value: 8),
        EnemyEffectTarget.hero,
      ),
    ]));
    expect(pip.icon, Icons.remove_moderator);
    expect(pip.color, const Color(0xFFFF6E40));
    expect(pip.value, '8');
  });

  test('Invocation : group_add, 0xFFE040FB, +1 ; libelle Invocation : +1 et '
      'Summon: +1', () {
    final intent = summonIntent();
    final pip = single(intent);
    expect(pip.icon, Icons.group_add);
    expect(pip.color, const Color(0xFFE040FB));
    expect(pip.value, '+1');
    expect(IntentTexts.label(fr, intent), 'Invocation : +1');
    expect(IntentTexts.label(en, intent), 'Summon: +1');
  });

  test('Faiblesse et Vulnerable en complement : leurs pastilles', () {
    final pips = {
      for (final id in ['weakness', 'vulnerable'])
        id: IntentPips.followVisuals(status(id, 1)),
    };
    expect(pips['weakness'], (Icons.trending_down_rounded, Colors.purpleAccent));
    expect(
        pips['vulnerable'], (Icons.gps_fixed_rounded, Colors.deepOrangeAccent));
    expect(IntentTexts.compactValue(status('weakness', 1), fr), '1');
  });

  test('le vol de vie et le larcin : favorite_rounded vert, paid_rounded or',
      () {
    expect(
      IntentPips.followVisuals(EnemyEffect(
        const CardEffect(type: 'lifesteal', value: 50),
        EnemyEffectTarget.self,
      )),
      (Icons.favorite_rounded, const Color(0xFF69F0AE)),
    );
    expect(
      IntentPips.followVisuals(EnemyEffect(
        const CardEffect(type: 'steal_gold', value: 5),
        EnemyEffectTarget.hero,
      )),
      (Icons.paid_rounded, const Color(0xFFFFD54F)),
    );
  });

  test('deux pastilles dans l ordre ; un ennemi gele les barre toutes', () {
    final intent = EnemyIntent([attackIntent(3).lead, status('freeze', 2)]);
    final pips = IntentPips.of(intent, skipped: false, l10n: fr);
    expect([for (final pip in pips) pip.icon],
        [Icons.bolt, Icons.ac_unit_rounded]);
    expect([for (final pip in pips) pip.color],
        [const Color(0xFFF39C12), Colors.lightBlueAccent]);
    expect([for (final pip in pips) pip.value], ['3', '2']);

    final frozen = IntentPips.of(intent, skipped: true, l10n: fr);
    expect([for (final pip in frozen) pip.struck], [true, true]);
    expect([for (final pip in frozen) pip.color],
        [Colors.white38, Colors.white38]);
  });

  test('la legende du tutoriel lit ses bornes et ses couleurs', () {
    expect(
      TutorialEnemyIntentsWidget.attackRanges(IntentKind.attackThresholds),
      ['< 6', '6–11', '12–19', '≥ 20'],
    );
    expect(
      [
        for (final lower in [0, ...IntentKind.attackThresholds])
          IntentPips.visuals(IntentKind.ofDamage(lower)),
      ],
      [
        (Icons.bolt, const Color(0xFFF39C12)),
        (Icons.flash_on, const Color(0xFFFF7675)),
        (Icons.whatshot, const Color(0xFFE74C3C)),
        (Icons.gavel, const Color(0xFFC0392B)),
      ],
    );
  });
}
