import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/game/systems/rewind_pips.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import 'package:roguelike_card_game/models/charge_track.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/rewind_state.dart';

import 'intent_fixtures.dart';
import 'shipped_data.dart';
import 'summon_fixtures.dart';

/// Ce que le gel retire a l'acte annonce (biomes, vague 6, M162) : Encore se
/// perd avec l'attaque, Deja-vu tient.
void main() {
  final l10n = lookupAppLocalizations(const Locale('fr'));

  EnemyInstance announcing(RewindAct? act, {bool frozen = false}) {
    final enemy = instance(
      EnemyData(
        id: 'porteur',
        maxHp: 50,
        baseDamage: 0,
        spritePath: 'x.png',
        intents: [attackIntent(1)],
      ),
      id: 'R',
    );
    final freeze = shippedChargeCatalog()['freeze']!;
    return enemy.copyWith(
      rewind: RewindState(act: act),
      stats: frozen
          ? ChargeRules.pose(
              enemy.stats,
              freeze,
              ChargeTrack.start(freeze, ChargeBearer.enemy).threshold,
              ChargeBearer.enemy,
            )
          : null,
    );
  }

  for (final (act, frozen, struck) in [
    (RewindAct.again, false, false),
    (RewindAct.again, true, true),
    (RewindAct.dejaVu, false, false),
    (RewindAct.dejaVu, true, false),
  ]) {
    test('${act.name}, ${frozen ? 'gele' : 'libre'}', () {
      final enemy = announcing(act, frozen: frozen);
      expect(enemy.losesAction, frozen);
      expect(RewindPips.of(enemy, l10n).single.struck, struck);
    });
  }

  test('sans acte annonce, aucune pastille', () {
    expect(RewindPips.of(announcing(null), l10n), isEmpty);
  });
}
