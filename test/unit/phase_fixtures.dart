import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/enemy_phase_data.dart';
import 'package:roguelike_card_game/models/data/enemy_values.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

import 'intent_fixtures.dart';
import 'summon_fixtures.dart';

/// Les ennemis à phases de test (bestiaire, vague 6) : aucun ennemi livré
/// n'en a dans cette partie, ils n'existent qu'ici.

/// Une phase de test sous [below] % de ses PV max, aux textes de la rage, qui
/// fait entrer [onEnter] à son passage, au pas gardé si [keepStep].
EnemyPhaseData phaseTest({
  required int below,
  required List<EnemyIntent> intents,
  List<EnemyValues> onEnter = const [],
  bool keepStep = false,
}) =>
    EnemyPhaseData(
      below: below,
      keepStep: keepStep,
      intents: intents,
      icon: '💢',
      nameFr: 'la rage',
      nameEn: 'rage',
      stateFr: 'En rage',
      stateEn: 'Enraged',
      shoutFr: 'Rage !',
      shoutEn: 'Rage!',
      onEnter: onEnter,
    );

/// Une phase de test qui écrit son sprite et son ombre (A12), comme l'éveil
/// de la Gargouille.
extension PhaseSpriteTest on EnemyPhaseData {
  EnemyPhaseData withSprite(String spritePath, String shadowPath) =>
      EnemyPhaseData(
        below: below,
        intents: intents,
        icon: icon,
        nameFr: nameFr,
        nameEn: nameEn,
        stateFr: stateFr,
        stateEn: stateEn,
        shoutFr: shoutFr,
        shoutEn: shoutEn,
        onEnter: onEnter,
        spritePath: spritePath,
        shadowPath: shadowPath,
      );
}

/// Une Massue de [value], nommée comme celle de l'Ogre (B193, B198) : la
/// règle et la ligne de phase de la fiche la citent par son nom (B180, A21).
EnemyIntent massue(int value) => EnemyIntent(
      attackIntent(value).effects,
      nameFr: 'Massue',
      nameEn: 'Club',
    );

/// Une Frappe énorme de [value], nommée comme celle de l'Ogre (B193, B198).
EnemyIntent frappeEnorme(int value) => EnemyIntent(
      attackIntent(value).effects,
      nameFr: 'Frappe énorme',
      nameEn: 'Mighty Blow',
    );

/// L'Ogre de test : 60 PV, 10 de base, sans critique ; Massue 10, Massue 10,
/// Frappe énorme 16 en cycle, puis, sous 50 %, la rage : Massue 13, Frappe
/// énorme 20. Chaque intention est un objet distinct : le tirage se voit à
/// l'identité.
final EnemyData ogreTest = EnemyData(
  id: 'ogre_test',
  nameFr: 'Ogre test',
  nameEn: 'Test Ogre',
  tier: 3,
  maxHp: 60,
  baseDamage: 10,
  spritePath: 'ogre_test.png',
  shadowPath: 'ogre_test_shadow.png',
  intents: [massue(10), massue(10), frappeEnorme(16)],
  phases: [
    phaseTest(below: 50, intents: [massue(13), frappeEnorme(20)]),
  ],
);

/// L'Ogre aux deux seuils : la rage sous 50 %, puis la fureur (🔥) sous
/// 25 %, une Frappe énorme 24 à chaque tour.
final EnemyData ogreDeuxSeuils = EnemyData(
  id: 'ogre_deux_seuils_test',
  nameFr: 'Ogre test',
  nameEn: 'Test Ogre',
  tier: 3,
  maxHp: 60,
  baseDamage: 10,
  spritePath: 'ogre_test.png',
  shadowPath: 'ogre_test_shadow.png',
  intents: [massue(10)],
  phases: [
    phaseTest(below: 50, intents: [massue(13), frappeEnorme(20)]),
    EnemyPhaseData(
      below: 25,
      intents: [frappeEnorme(24)],
      icon: '🔥',
      nameFr: 'la fureur',
      nameEn: 'fury',
      stateFr: 'En fureur',
      stateEn: 'Furious',
      shoutFr: 'Fureur !',
      shoutEn: 'Fury!',
    ),
  ],
);

/// Les valeurs propres des deux entrants du Roi de test, loin de celles de
/// leur fichier.
const EnemyValues slimeDetache =
    EnemyValues(enemyId: 'slime_test', maxHp: 14, attack: 6);
const EnemyValues ratDetache =
    EnemyValues(enemyId: 'rat_test', maxHp: 9, attack: 5);

/// Des valeurs propres quelconques pour l'espèce [enemyId].
EnemyValues valuesOf(String enemyId) =>
    EnemyValues(enemyId: enemyId, maxHp: 10, attack: 3);

/// Le Roi de test : 100 PV ; sous 75 %, un Slime de test entre, sous 50 %, un
/// Rat de test, chacun à ses valeurs propres. Ses entrants sont résolus.
final EnemyData roiTest = roiSansLien.withEntrants({
  slimeTest.id: slimeTest,
  ratTest.id: ratTest,
});

/// Les valeurs propres de l'éclose de test, loin de celles de son fichier.
const EnemyValues eclosion =
    EnemyValues(enemyId: 'eclose_test', maxHp: 50, attack: 10);

/// L'éclose de test : un coup, puis une garde ; un trait et un critique que
/// l'œuf n'a pas.
final EnemyData ecloseTest = EnemyData(
  id: 'eclose_test',
  nameFr: 'Éclose test',
  nameEn: 'Test Hatchling',
  maxHp: 24,
  baseDamage: 2,
  critChance: 5,
  spritePath: 'eclose_test.png',
  shadowPath: 'eclose_test_shadow.png',
  intents: [attackIntent(2), guardIntent(1)],
  traits: const [DodgeTrait(0)],
);

/// Le fichier de l'œuf de test : 100 PV, un compte à rebours, deux phases
/// muettes sous 67 et 34 %, et l'éclosion en [becomes] après [afterTurns]
/// tours.
Map<String, dynamic> oeufJson({
  String becomes = 'eclose_test',
  Object? afterTurns = 2,
}) {
  Map<String, dynamic> countdown() => {
        'effects': [
          {'type': 'countdown', 'target': 'self'},
        ],
      };
  return {
    'id': 'oeuf_test',
    'name_fr': 'Œuf test',
    'name_en': 'Test Egg',
    'name_plural_fr': 'œufs',
    'name_plural_en': 'eggs',
    'maxHp': 100,
    'baseDamage': 1,
    'spritePath': 'oeuf_test.png',
    'shadowPath': 'oeuf_test_shadow.png',
    'intents': [countdown()],
    'phases': [
      {
        'below': 67,
        'intents': [countdown()],
      },
      {
        'below': 34,
        'intents': [countdown()],
      },
      {
        'afterTurns': afterTurns,
        'becomes': {
          'enemyId': becomes,
          'maxHp': eclosion.maxHp,
          'attack': eclosion.attack,
          'shares': [100, 80, 60],
        },
      },
    ],
  };
}

/// L'œuf de test, son espèce résolue.
final EnemyData oeufTest = EnemyData.fromJson(oeufJson())
    .withEntrants({ecloseTest.id: ecloseTest});

/// Le fichier de la Mère de test : 200 PV ; son cycle pond un œuf s'il lui
/// reste une place parmi deux petits, puis frappe de 3, puis de 5 ; sous 50 %,
/// deux phases sœurs du même cycle : la faim, qui s'ouvre par un Festin, ou la
/// colère, qui s'ouvre par un coup de 24.
Map<String, dynamic> mereJson() {
  Map<String, dynamic> strike(String name, int value) => {
        'name_fr': name,
        'name_en': name,
        'effects': [
          {'type': 'damage', 'value': value, 'target': 'hero'},
        ],
      };
  List<Object?> cycle() => [
        {
          'name_fr': 'Ponte',
          'name_en': 'Laying',
          'skipUnless': 'can_summon',
          'effects': [
            {
              'type': 'summon',
              'value': 1,
              'enemyId': 'oeuf_test',
              'max': 2,
              'target': 'self',
            },
          ],
        },
        strike('Toile', 3),
        strike('Morsure', 5),
      ];
  Map<String, dynamic> phase(String when, Map<String, dynamic> opening) => {
        'below': 50,
        'when': when,
        'icon': '🍖',
        'name_fr': 'la faim',
        'name_en': 'hunger',
        'state_fr': 'Vorace',
        'state_en': 'Ravenous',
        'shout_fr': 'Affamée !',
        'shout_en': 'Starving!',
        'opening': [opening],
        'intents': cycle(),
      };
  return {
    'id': 'mere_test',
    'name_fr': 'Mère test',
    'name_en': 'Test Mother',
    'boss': 'foret',
    'maxHp': 200,
    'baseDamage': 3,
    'headPath': 'mere_test_head.png',
    'spritePath': 'mere_test.png',
    'shadowPath': 'mere_test_shadow.png',
    'intents': cycle(),
    'phases': [
      phase('has_minion', {
        'name_fr': 'Festin',
        'name_en': 'Feast',
        'effects': [
          {
            'type': 'devour',
            'target': 'ally',
            'select': {'rule': 'strongest'},
          },
        ],
      }),
      phase('no_minion', strike('Morsure furieuse', 24)),
    ],
  };
}

/// La Mère de test, ses œufs et leur éclose résolus comme au registre.
final EnemyData mereTest = resolveSummons([
  EnemyData.fromJson(mereJson()),
  EnemyData.fromJson(oeufJson()),
  ecloseTest,
]).enemies.first;

/// Le Roi tel que son fichier le dirait, ses entrants pas encore résolus au
/// registre.
final EnemyData roiSansLien = EnemyData(
  id: 'roi_test',
  nameFr: 'Roi test',
  nameEn: 'Test King',
  boss: 'foret',
  headPath: 'roi_test_head.png',
  maxHp: 100,
  baseDamage: 10,
  spritePath: 'roi_test.png',
  shadowPath: 'roi_test_shadow.png',
  intents: [massue(10), massue(11)],
  phases: [
    phaseTest(below: 75, intents: [massue(13)], onEnter: const [slimeDetache]),
    phaseTest(below: 50, intents: [massue(15)], onEnter: const [ratDetache]),
  ],
);

/// Le fichier du Seigneur de test : 100 PV ; trois Griffes de 4, une Écorce de
/// 24 d'Armure, une Ramure de 28 qui ne part pas sans Armure ; sous 50 %, un
/// coup de 10 qui le couvre de 24, puis la Ramure.
Map<String, dynamic> seigneurJson() {
  Map<String, dynamic> blow(int value, {int? hits}) => {
        'type': 'damage',
        'value': value,
        'hits': ?hits,
        'target': 'hero',
      };
  final bark = {'type': 'armor', 'value': 24, 'target': 'self'};
  Map<String, dynamic> intent(
    String name,
    List<Map<String, dynamic>> effects,
  ) =>
      {'name_fr': name, 'name_en': name, 'effects': effects};
  Map<String, dynamic> antlers() => {
        ...intent('Ramure', [blow(28)]),
        'needs': 'armor',
        'broken_fr': "L'écorce cède !",
        'broken_en': 'The bark gives way!',
      };
  return {
    'id': 'seigneur_test',
    'name_fr': 'Seigneur test',
    'name_en': 'Test Lord',
    'boss': 'foret',
    'maxHp': 100,
    'baseDamage': 4,
    'headPath': 'seigneur_test_head.png',
    'spritePath': 'seigneur_test.png',
    'shadowPath': 'seigneur_test_shadow.png',
    'intents': [
      intent('Griffes', [blow(4, hits: 3)]),
      intent('Écorce', [bark]),
      antlers(),
    ],
    'phases': [
      {
        'below': 50,
        'icon': '🌲',
        'name_fr': "l'éveil",
        'name_en': 'awakening',
        'state_fr': 'Éveillé',
        'state_en': 'Awake',
        'shout_fr': 'Éveil !',
        'shout_en': 'Awake!',
        'intents': [
          intent('Écorce', [blow(10), bark]),
          antlers(),
        ],
      },
    ],
  };
}

/// Le Seigneur de test.
final EnemyData seigneurTest = EnemyData.fromJson(seigneurJson());
