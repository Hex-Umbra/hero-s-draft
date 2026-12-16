import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/target_selector.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';

import 'intent_fixtures.dart';
import 'summon_fixtures.dart';

/// Les soutiens de test de la vague 8 du bestiaire : leurs valeurs sont des
/// valeurs de fixture, non celles d'un ennemi livré.

/// Un soin de [value] vers l'allié le plus blessé, au seuil [minLost] %.
EnemyEffect healEffect(int value, {int? minLost = 25}) => EnemyEffect(
      CardEffect(type: 'heal', value: value),
      EnemyEffectTarget.ally,
      select: TargetSelector(TargetRule.mostWounded, minLost: minLost),
    );

/// Un soin de [value] vers le lanceur lui-même : ni cible, ni sélecteur.
EnemyEffect healSelfEffect(int value) => EnemyEffect(
      CardEffect(type: 'heal', value: value),
      EnemyEffectTarget.self,
    );

/// Un lanceur qui se soigne, de test : un cycle, un coup de 5 puis un soin de
/// soi de 12. Aucun effet vers un allié : il n'est pas un soutien.
final EnemyData selfHealerTest = EnemyData(
  id: 'guerisseur_test',
  nameFr: 'Guérisseur test',
  nameEn: 'Test Self-Healer',
  maxHp: 40,
  baseDamage: 5,
  spritePath: 'guerisseur_test.png',
  shadowPath: 'guerisseur_test_shadow.png',
  intents: [
    attackIntent(5),
    EnemyIntent([healSelfEffect(12)]),
  ],
);

/// [value] de Puissance pour le combat vers l'allié qui frappe le plus fort.
EnemyEffect boostEffect(int value) => EnemyEffect(
      CardEffect(
        type: 'apply_status',
        value: value,
        statusId: 'might',
        duration: 99,
      ),
      EnemyEffectTarget.ally,
      select: const TargetSelector(TargetRule.strongest),
    );

/// Le Chaman de test : il soigne de 12 l'allié le plus blessé s'il a perdu
/// 25 % de ses PV, sinon donne 2 de Puissance à celui qui frappe le plus
/// fort, sinon donne son Coup de bâton de 5.
final EnemyData shamanTest = EnemyData(
  id: 'chaman_test',
  nameFr: 'Chaman test',
  nameEn: 'Test Shaman',
  maxHp: 40,
  baseDamage: 5,
  spritePath: 'chaman_test.png',
  shadowPath: 'chaman_test_shadow.png',
  intents: [
    EnemyIntent([healEffect(12)], when: IntentCondition.hasTarget),
    EnemyIntent([boostEffect(2)], when: IntentCondition.hasTarget),
    EnemyIntent(
      attackIntent(5).effects,
      nameFr: 'Coup de bâton',
      nameEn: 'Staff Strike',
    ),
  ],
);

EnemyIntent get shamanHeal => shamanTest.intents[0];
EnemyIntent get shamanBoost => shamanTest.intents[1];
EnemyIntent get shamanStrike => shamanTest.intents[2];

/// Une brute de test : 100 PV, une attaque de 6, pour lire les parts de PV
/// en pour cent.
final EnemyData bruteTest = EnemyData(
  id: 'brute_test',
  nameFr: 'Brute test',
  nameEn: 'Test Brute',
  maxHp: 100,
  baseDamage: 6,
  spritePath: 'brute_test.png',
  shadowPath: 'brute_test_shadow.png',
  intents: [attackIntent(6)],
);

/// Un soutien qui invoque : un cycle, une invocation d'un Slime de test au
/// plus, puis un soin. Il n'est l'allié d'aucun soutien.
final EnemyData invokingSupportTest = EnemyData(
  id: 'invocateur_soutien_test',
  nameFr: 'Invocateur soutien test',
  nameEn: 'Test Invoking Support',
  maxHp: 40,
  baseDamage: 4,
  spritePath: 'invocateur_soutien_test.png',
  shadowPath: 'invocateur_soutien_test_shadow.png',
  intents: [
    summonIntent(enemyId: 'slime_test', max: 1),
    EnemyIntent([healEffect(12)]),
  ],
).withSummon(SummonLink(slimeTest, 1));

/// [enemy] à [pv] PV.
EnemyInstance wounded(EnemyInstance enemy, int pv) =>
    enemy.copyWith(stats: enemy.stats.copyWith(currentPv: pv));
