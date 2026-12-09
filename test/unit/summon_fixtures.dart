import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';

import 'intent_fixtures.dart';

/// Les ennemis de test de la vague 5 : chacun porte un `spritePath` et un
/// `shadowPath`, que `EnemyData.fromJson` exige quand un test relit la donnée.

/// Une intention d'un seul effet `damage` vers le héros, [hits] coups de
/// [value] dégâts.
EnemyIntent multiHitIntent(int value, int hits) => EnemyIntent([
      EnemyEffect(
        CardEffect(type: 'damage', value: value, hits: hits),
        EnemyEffectTarget.hero,
      ),
    ]);

/// Le Loup de test : 18 PV, 6 de base, 20 % de critique ; il tire au sort une
/// morsure à deux coups de 3 (poids 2) ou un croc de 9 (poids 1).
final EnemyData wolfTest = EnemyData(
  id: 'wolf_test',
  nameFr: 'Loup',
  nameEn: 'Wolf',
  maxHp: 18,
  baseDamage: 6,
  spritePath: 'wolf_test.png',
  shadowPath: 'wolf_test_shadow.png',
  critChance: 20,
  intents: [
    EnemyIntent(
      multiHitIntent(3, 2).effects,
      weight: 2,
      nameFr: 'Morsures',
      nameEn: 'Bites',
    ),
    EnemyIntent(
      attackIntent(9).effects,
      weight: 1,
      nameFr: 'Croc',
      nameEn: 'Fang',
    ),
  ],
);

/// Le Rat de test : une demi-place, un cycle de deux pas (une attaque de 3,
/// puis 1 d'Armure), pour voir le premier.
final EnemyData ratTest = EnemyData(
  id: 'rat_test',
  nameFr: 'Rat test',
  nameEn: 'Test Rat',
  maxHp: 8,
  baseDamage: 3,
  spritePath: 'rat_test.png',
  shadowPath: 'rat_test_shadow.png',
  critChance: 5,
  place: 0.5,
  namePluralFr: 'rats',
  namePluralEn: 'rats',
  intents: [attackIntent(3), guardIntent(1)],
);

/// L'intention d'invocation, lue par `EnemyIntent.fromJson` : [value]
/// invocations de [enemyId] par lancer, [max] invoqués vivants au plus.
EnemyIntent summonIntent({
  String enemyId = 'rat_test',
  int value = 1,
  int max = 2,
}) =>
    EnemyIntent.fromJson({
      'effects': [
        {
          'type': 'summon',
          'value': value,
          'enemyId': enemyId,
          'max': max,
          'target': 'self',
        },
      ],
    });

/// Le Meneur tel que son fichier le dirait, son invocation pas encore résolue
/// au registre : les valeurs du Rat alpha (spec §4.6).
final EnemyData summonerSansLien = EnemyData(
  id: 'meneur_test',
  nameFr: 'Meneur',
  nameEn: 'Leader',
  tier: 2,
  maxHp: 24,
  baseDamage: 6,
  spritePath: 'meneur_test.png',
  shadowPath: 'meneur_test_shadow.png',
  critChance: 10,
  intents: [summonIntent(), attackIntent(6)],
);

/// Le Meneur, son invocation résolue : deux Rats de test au plus.
final EnemyData summonerTest =
    summonerSansLien.withSummon(SummonLink(ratTest, 2));

/// L'alpha de test : le Meneur au trait de meute, +1 par lien (spec §4.4),
/// qui n'invoque que s'il en a la place (`when: can_summon`), sinon mord.
final EnemyData alphaTest = EnemyData(
  id: summonerSansLien.id,
  nameFr: summonerSansLien.nameFr,
  nameEn: summonerSansLien.nameEn,
  tier: summonerSansLien.tier,
  maxHp: summonerSansLien.maxHp,
  baseDamage: summonerSansLien.baseDamage,
  spritePath: summonerSansLien.spritePath,
  shadowPath: summonerSansLien.shadowPath,
  critChance: summonerSansLien.critChance,
  intents: [
    EnemyIntent(summonIntent().effects, when: IntentCondition.canSummon),
    EnemyIntent(attackIntent(6).effects, nameFr: 'Morsure', nameEn: 'Bite'),
  ],
  traits: const [PackTrait(1)],
).withSummon(SummonLink(ratTest, 2));

/// Le Slime de test : une place, sans invocation.
final EnemyData slimeTest = EnemyData(
  id: 'slime_test',
  nameFr: 'Slime test',
  nameEn: 'Test Slime',
  maxHp: 18,
  baseDamage: 4,
  spritePath: 'slime_test.png',
  shadowPath: 'slime_test_shadow.png',
  critChance: 5,
  intents: [attackIntent(4)],
);

/// Un [data] tel que le combat le fait entrer à m = 1 et k = 0 : les PV et
/// la Puissance de son fichier ; [id] remplace l'id tiré, [summonerId] le
/// marque invoqué.
EnemyInstance instance(
  EnemyData data, {
  String? id,
  String? summonerId,
}) =>
    CombatController.scaledEnemy(data, families: const EffectFamilyTable([]))
        .copyWith(id: id, summonerId: summonerId);
