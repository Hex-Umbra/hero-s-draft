import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/passive_availability.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';
import 'package:roguelike_card_game/models/data/relic_data.dart';
import 'package:roguelike_card_game/tutorial/tutorial_fixtures.dart';

import 'tutorial_test_registry.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late GameDataRegistry data;
  late TutorialFixtures fixtures;

  setUpAll(() async {
    data = await buildTutorialTestRegistry();
  });

  setUp(() {
    fixtures = TutorialFixtures(data);
  });

  group('Existence des fixtures', () {
    test('les trois classes du tutoriel existent', () {
      expect(fixtures.heroes.map((h) => h.id), ['paladin', 'berserker', 'mage']);
    });

    test('chaque classe ouvre les passifs que le point d acces lui rend', () {
      // Le tutoriel ne filtre ni ne tronque : il rend ce que rend le point
      // d'acces unique de P-49, dans son ordre (spec P-41, §8.3 — « pas de
      // take(3) »). Trois par classe aujourd'hui ; P-13 fera varier ce
      // nombre, et ce test suivra sans etre reecrit.
      for (final hero in fixtures.heroes) {
        expect(
          fixtures.passivesFor(hero),
          availablePassivesFor(hero, data),
          reason: hero.id,
        );
        expect(fixtures.passivesFor(hero), isNotEmpty, reason: hero.id);
      }
    });

    test('le premier passif de chaque classe est son choix par defaut', () {
      // Le premier par rang d'affichage : celui avec lequel la carte de
      // classe s'affiche repliee, et celui que `chooseHero` retient tant que
      // le joueur n'en designe pas un autre. Le Mage demarre sur
      // Canalisation, le premier de ses deux passifs pourvus d'un lot (O5).
      const attendus = {
        'paladin': 'regen_armor',
        'berserker': 'rage',
        'mage': 'channeling',
      };
      for (final hero in fixtures.heroes) {
        expect(fixtures.passivesFor(hero).first.id, attendus[hero.id]);
      }
    });

    test('les trois cartes de démonstration existent', () {
      expect(fixtures.card(TutorialFixtureIds.strike).id, 'strike_basic');
      expect(fixtures.card(TutorialFixtureIds.defend).id, 'defend_basic');
      expect(fixtures.card(TutorialFixtureIds.fireball).id, 'fireball');
    });

    test('l\'ennemi et la relique de démonstration existent', () {
      expect(fixtures.trainingEnemy.id, 'slime');
      expect(fixtures.sampleRelic.id, 'iron_talisman');
    });

    test('le Gobelin seul au combat normal de l acte 1 rapporte tout le '
        'budget : 28 XP, lus sur la regle', () {
      expect(fixtures.goblin.id, 'gobelin');
      expect(fixtures.goblinXp, 28);
    });

    test('la fixture signature resout les six signatures', () {
      final resolues = [
        for (final hero in fixtures.heroes)
          for (final id in hero.skills) (hero.id, fixtures.signature(id)),
      ];

      for (final (heroId, signature) in resolues) {
        expect(signature.heroClass, heroId, reason: signature.id);
      }
      expect(resolues, hasLength(6));
    });

    test('le Gobelin de l\'étape XP existe', () {
      expect(fixtures.goblin.id, 'gobelin');
    });
  });

  group('Propriétés dont la pédagogie dépend', () {
    test('Frappe est une attaque ciblée qui inflige des dégâts', () {
      final strike = fixtures.card(TutorialFixtureIds.strike);
      expect(strike.type, CardType.attack);
      expect(strike.target, CardTarget.singleEnemy);
      expect(strike.effects.any((e) => e.type == 'damage'), isTrue);
    });

    test('Défense est une Compétence sur soi qui donne de l\'armure', () {
      final defend = fixtures.card(TutorialFixtureIds.defend);
      expect(defend.type, CardType.skill);
      expect(defend.target, CardTarget.self);
      expect(defend.effects.any((e) => e.type == 'armor'), isTrue);
    });

    test('Boule de Feu applique bien Feu', () {
      final fireball = fixtures.card(TutorialFixtureIds.fireball);
      expect(fireball.type, CardType.attack);
      expect(fireball.passive, 'mage_mark');
      expect(
        fireball.effects.any((e) => e.type == 'apply_status' && e.statusId == 'burn'),
        isTrue,
      );
    });

    test('le Slime a une intention d\'attaque exploitable', () {
      final slime = fixtures.trainingEnemy;
      expect(slime.intents, isNotEmpty);
      expect(slime.maxHp, greaterThan(0));
    });

    test('le Talisman de Fer se déclenche en début de tour', () {
      final relic = fixtures.sampleRelic;
      expect(relic.trigger, RelicTrigger.startOfTurn);
      expect(relic.effectType, 'gain_armor');
    });

    test('le pool de départ est celui du prédicat d offre', () {
      final draft = fixtures.starterDraft('regen_armor');
      final pool = draft.pool;
      expect(pool, isNotEmpty);
      expect(pool.length, greaterThanOrEqualTo(5));
      expect(pool.every((c) => c.isOfferable('regen_armor')), isTrue);
      final offered = data.cards.where((c) => c.isOfferable('regen_armor')).toList()
        ..sort(CardData.compareByDisplayOrder);
      expect(draft.lot, offered.where((c) => c.passive != null).toList());
      expect(draft.neutrals, offered.where((c) => c.passive == null).toList());
      expect(draft.neutrals, hasLength(9));
    });
  });

  group('Politique fail-fast', () {
    test('un id absent lève au lieu de retomber sur une valeur en dur', () {
      expect(() => fixtures.card('id_qui_nexiste_pas'), throwsStateError);
    });

    test('une signature absente leve', () {
      expect(() => fixtures.signature('id_qui_nexiste_pas'), throwsStateError);
    });
  });
}
