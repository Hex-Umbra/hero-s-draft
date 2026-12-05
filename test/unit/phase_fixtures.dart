import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/enemy_phase_data.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';

import 'intent_fixtures.dart';

/// Les ennemis à phases de test (bestiaire, vague 6) : aucun ennemi livré
/// n'en a dans cette partie, ils n'existent qu'ici.

/// Une phase de test sous [below] % de ses PV max, aux textes de la rage.
EnemyPhaseData phaseTest({
  required int below,
  required List<EnemyIntent> intents,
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
  intents: [attackIntent(10), attackIntent(10), attackIntent(16)],
  phases: [
    phaseTest(below: 50, intents: [attackIntent(13), attackIntent(20)]),
  ],
);

/// L'Ogre aux deux seuils : la rage sous 50 %, puis la fureur sous 25 %,
/// une Frappe énorme 24 à chaque tour.
final EnemyData ogreDeuxSeuils = EnemyData(
  id: 'ogre_deux_seuils_test',
  nameFr: 'Ogre test',
  nameEn: 'Test Ogre',
  tier: 3,
  maxHp: 60,
  baseDamage: 10,
  spritePath: 'ogre_test.png',
  shadowPath: 'ogre_test_shadow.png',
  intents: [attackIntent(10)],
  phases: [
    phaseTest(below: 50, intents: [attackIntent(13), attackIntent(20)]),
    phaseTest(below: 25, intents: [attackIntent(24)]),
  ],
);
