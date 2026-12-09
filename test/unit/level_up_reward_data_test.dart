import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/models/data/level_up_reward_data.dart';
import 'package:roguelike_card_game/models/data/passive_data.dart';
import 'package:roguelike_card_game/models/data/relic_data.dart';
import 'package:roguelike_card_game/models/reward_rarity.dart';

/// Une récompense de niveau est de la donnée (spec P-41, §8.1, décision D3).
void main() {
  Map<String, dynamic> vitalityJson() => {
        'id': 'vitality',
        'name_fr': 'Vitalité',
        'name_en': 'Vitality',
        'description_fr': '+{amount} PV Max',
        'description_en': '+{amount} Max HP',
        'effect': 'stat',
        'stat': 'maxHp',
        'pool': 'draft',
        'displayOrder': 1,
        'values': {
          'common': 5,
          'uncommon': 8,
          'rare': 10,
          'epic': 15,
          'legendary': 20,
        },
      };

  Map<String, dynamic> affinityJson() => {
        'id': 'affinity',
        'name_fr': 'Affinité',
        'name_en': 'Affinity',
        'description_fr': '{passive} : {effect}',
        'description_en': '{passive}: {effect}',
        'fallbackDescription_fr': '+{amount} Maîtrise, sans effet sur votre passif',
        'fallbackDescription_en': '+{amount} Mastery, no effect on your passive',
        'shortDescription_fr': '+{amount} Maîtrise',
        'shortDescription_en': '+{amount} Mastery',
        'effect': 'stat',
        'stat': 'mastery',
        'pool': 'draft',
        'displayOrder': 3,
        'values': {
          'common': 1,
          'uncommon': 2,
          'rare': 3,
          'epic': 5,
          'legendary': 7,
        },
      };

  Map<String, dynamic> mirrorJson() => {
        'id': 'mirror',
        'name_fr': 'Miroir',
        'name_en': 'Mirror',
        'description_fr': 'Cloner une carte au choix parmi 3 cartes aléatoires de votre deck',
        'description_en': 'Clone a card chosen from 3 random cards in your deck',
        'shortDescription_fr': 'Cloner une carte',
        'shortDescription_en': 'Clone a card',
        'effect': 'cloneCard',
        'pool': 'mythic',
        'displayOrder': 8,
        'values': <String, dynamic>{},
      };

  PassiveData regen({PassiveMastery? mastery}) => PassiveData(
        id: 'regen_armor',
        nameEn: 'Armor Regeneration',
        nameFr: "Régénération d'Armure",
        trigger: RelicTrigger.endOfTurn,
        effectType: 'gain_armor',
        value: 2,
        mastery: mastery,
      );

  const masteryBlock = PassiveMastery(
    field: 'value',
    perPoint: 1,
    descriptionEn: '+{amount} Block at end of turn',
    descriptionFr: '+{amount} Armure en fin de tour',
  );

  group('lecture', () {
    test('une récompense de stat porte sa table par rareté', () {
      final vitality = LevelUpRewardData.fromJson(vitalityJson());

      expect(vitality.id, 'vitality');
      expect(vitality.effect, RewardEffect.stat);
      expect(vitality.stat, RewardStat.maxHp);
      expect(vitality.pool, RewardPool.draft);
      expect(vitality.amountFor(RewardRarity.epic), 15);
      // Un palier qu'une récompense `draft` ne peut pas atteindre rend 0
      // plutôt que de lever en plein tirage.
      expect(vitality.amountFor(RewardRarity.mythic), 0);
    });
  });

  group('lectures refusées', () {
    void refuse(Map<String, dynamic> json, String fragment, String reason) {
      expect(
        () => LevelUpRewardData.fromJson(json),
        throwsA(
          isA<FormatException>().having((e) => e.message, 'message', contains(fragment)),
        ),
        reason: reason,
      );
    }

    test('une valeur d énumération inconnue : effet, stat, groupe de tirage', () {
      final cases = [
        (name: 'effet', key: 'effect', value: 'gain_gold'),
        (name: 'stat', key: 'stat', value: 'charisma'),
        (name: 'groupe de tirage', key: 'pool', value: 'shop'),
      ];
      for (final c in cases) {
        refuse(vitalityJson()..[c.key] = c.value, c.key, c.name);
      }
    });

    test('la stat suit l effet : exigée pour une récompense de stat, refusée '
        'sans', () {
      refuse(vitalityJson()..remove('stat'), 'stat',
          'une récompense de stat sans stat');
      refuse(mirrorJson()..['stat'] = 'luck', 'stat',
          'une récompense sans stat qui en déclare une');
    });

    test('la table des paliers : ni palier manquant dans une récompense '
        'tirable, ni palier inconnu', () {
      final missing = vitalityJson();
      (missing['values'] as Map<String, dynamic>).remove('epic');
      refuse(missing, 'epic', 'un palier manquant');

      final unknown = vitalityJson();
      (unknown['values'] as Map<String, dynamic>)['fabuleux'] = 99;
      refuse(unknown, 'fabuleux', 'un palier inconnu');
    });

    // La règle de `CLAUDE.md` : tout texte joueur porte ses deux langues. Une
    // traduction perdue au passage en donnée doit faire échouer le
    // chargement, pas s'afficher en anglais dans un jeu en français.
    test('chaque texte porte ses deux langues : nom, description, texte '
        'optionnel', () {
      refuse(vitalityJson()..remove('name_en'), 'name_en',
          'un nom sans sa variante anglaise');
      refuse(vitalityJson()..remove('description_fr'), 'description_fr',
          'une description sans sa variante française');
      refuse(affinityJson()..remove('shortDescription_en'), 'shortDescription',
          'un texte optionnel traduit à moitié');
    });
  });

  group('description', () {
    test('{amount} devient la valeur tirée', () {
      final vitality = LevelUpRewardData.fromJson(vitalityJson());

      expect(vitality.describe('fr', amount: 15, currentMastery: 0),
          '+15 PV Max');
      expect(vitality.describe('en', amount: 15, currentMastery: 0),
          '+15 Max HP');
    });

    test('{passive} et {effect} composent avec le passif actif', () {
      final affinity = LevelUpRewardData.fromJson(affinityJson());

      expect(
        affinity.describe('fr', amount: 2, passive: regen(mastery: masteryBlock), currentMastery: 0),
        "Régénération d'Armure : +2 Armure en fin de tour",
      );
      expect(
        affinity.describe('en', amount: 2, passive: regen(mastery: masteryBlock), currentMastery: 0),
        'Armor Regeneration: +2 Block at end of turn',
      );
    });

    test('sans passif, ou sans Maîtrise déclarée, le gabarit de repli sert', () {
      final affinity = LevelUpRewardData.fromJson(affinityJson());

      expect(
        affinity.describe('fr', amount: 3, currentMastery: 0),
        '+3 Maîtrise, sans effet sur votre passif',
      );
      expect(
        affinity.describe('fr', amount: 3, passive: regen(), currentMastery: 0),
        '+3 Maîtrise, sans effet sur votre passif',
      );
    });

    // La Maîtrise effective (spec P-43 E3, §4.11, A23 ; C1.2).
    test('{effect} part de la Maitrise effective : un gain qui ne change '
        'rien rend le repli', () {
      final affinity = LevelUpRewardData.fromJson(affinityJson());
      const flux = PassiveData(
        id: 'mana_flux',
        nameFr: 'Flux de Mana',
        nameEn: 'Mana Flux',
        trigger: RelicTrigger.onSkillPlayed,
        effectType: 'mana_flux',
        value: 1,
        threshold: 3,
        mastery: PassiveMastery(
          field: 'threshold',
          perPoint: -1,
          floor: 2,
          descriptionEn: '-{amount} Skill to gather',
          descriptionFr: '-{amount} Compétence à réunir',
        ),
      );

      expect(
        affinity.describe('fr', amount: 3, passive: flux, currentMastery: 0),
        'Flux de Mana : -1 Compétence à réunir',
      );
      expect(
        affinity.describe('fr', amount: 3, passive: flux, currentMastery: 1),
        '+3 Maîtrise, sans effet sur votre passif',
      );
    });

    test('une description sans placeholder de passif ignore le passif', () {
      final vitality = LevelUpRewardData.fromJson(vitalityJson());

      expect(
        vitality.describe('fr', amount: 5, passive: regen(mastery: masteryBlock), currentMastery: 0),
        '+5 PV Max',
      );
    });
  });

  group('libellé court', () {
    test('il sert quand il est déclaré', () {
      final affinity = LevelUpRewardData.fromJson(affinityJson());
      expect(affinity.shortLabel('fr', amount: 3), '+3 Maîtrise');
      expect(affinity.shortLabel('en', amount: 3), '+3 Mastery');
    });

    test('absent, il se rabat sur la description, jamais sur un placeholder', () {
      final vitality = LevelUpRewardData.fromJson(vitalityJson());
      expect(vitality.shortLabel('fr', amount: 10), '+10 PV Max');
      // Le rouleau n'a pas de passif : un `{passive}` qui fuirait à l'écran
      // serait le défaut que ce repli existe pour empêcher.
      expect(vitality.shortLabel('fr', amount: 10), isNot(contains('{')));
    });
  });
}
