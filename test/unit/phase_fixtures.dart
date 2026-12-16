import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/enemy_phase_data.dart';
import 'package:roguelike_card_game/models/data/enemy_values.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';

import 'intent_fixtures.dart';
import 'summon_fixtures.dart';

/// Les ennemis à phases de test (bestiaire, vague 6) : aucun ennemi livré
/// n'en a dans cette partie, ils n'existent qu'ici.

/// Une phase de test sous [below] % de ses PV max, aux textes de la rage, qui
/// fait entrer [onEnter] à son passage.
EnemyPhaseData phaseTest({
  required int below,
  required List<EnemyIntent> intents,
  List<EnemyValues> onEnter = const [],
}) =>
    EnemyPhaseData(
      below: below,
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

/// Le Roi tel que son fichier le dirait, ses entrants pas encore résolus au
/// registre.
final EnemyData roiSansLien = EnemyData(
  id: 'roi_test',
  nameFr: 'Roi test',
  nameEn: 'Test King',
  boss: 'foret',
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
