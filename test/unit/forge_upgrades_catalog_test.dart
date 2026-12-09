import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/services/forge_rune_rules.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

/// Ce que la première fusion d'une attaque de dégâts lui offre (rang 1), puis
/// la deuxième (rang 2).
const _attackRank1 = {
  'sharp',
  'burning',
  'freezing',
  'shocking',
  'cheap',
  'precise',
  'spectral',
  'piercing',
  'lifesteal',
};
const _attackRank2 = {..._attackRank1, 'quick', 'eco'};

/// Une attaque à cible unique reçoit de plus Ricochant.
const _singleTargetRank1 = {..._attackRank1, 'splash'};
const _singleTargetRank2 = {..._attackRank2, 'splash'};

/// Une Compétence de dégâts n'a ni Brûlant, ni Glaçant, ni Électrisant,
/// réservés aux Attaques.
const _skillDamageRank1 = {
  'sharp',
  'precise',
  'spectral',
  'piercing',
  'lifesteal',
  'cheap',
};
const _skillDamageRank2 = {..._skillDamageRank1, 'quick', 'eco'};

/// Une attaque à cible unique à 0 mana : celles de `_singleTargetRank1` sans
/// `cheap` (rien à rendre), plus Écho ; `quick` n'y vient qu'au rang 2 et
/// `eco` jamais.
const _breachRank1 = {
  'sharp',
  'burning',
  'freezing',
  'shocking',
  'precise',
  'spectral',
  'piercing',
  'lifesteal',
  'splash',
  'echo',
};

/// La matrice de l'offre aux 58 cartes livrées, sans rune, au rang
/// qu'atteint leur première fusion (peu commune), puis leur deuxième (rare) :
/// la table de la spec P-43 E2, §4.12.
const _offers = <String, (Set<String>, Set<String>)>{
  'strike_basic': (
    {..._singleTargetRank1, 'echo'},
    {..._singleTargetRank2, 'echo'},
  ),
  'heavy_strike': (
    {..._singleTargetRank1, 'echo'},
    {..._singleTargetRank2, 'echo'},
  ),
  'fireball': (
    {..._singleTargetRank1, 'echo'},
    {..._singleTargetRank2, 'echo'},
  ),
  'ice_bolt': (
    {..._singleTargetRank1, 'echo'},
    {..._singleTargetRank2, 'echo'},
  ),
  'poison_stab': (
    {..._singleTargetRank1, 'echo'},
    {..._singleTargetRank2, 'echo'},
  ),
  // Elle pioche : Resonant la refuse.
  'quick_attack': (_singleTargetRank1, _singleTargetRank2),
  'sweep': ({..._attackRank1, 'echo'}, {..._attackRank2, 'echo'}),
  'thunder_clap': (
    {..._singleTargetRank1, 'echo'},
    {..._singleTargetRank2, 'echo'},
  ),
  'warcry': (
    {..._attackRank1, 'hardened', 'echo'},
    {..._attackRank2, 'hardened', 'echo'},
  ),
  'awakening': ({'hardened', 'cheap'}, {'hardened', 'cheap', 'quick', 'eco'}),
  'defend_basic': (
    {'hardened', 'cheap', 'echo'},
    {'hardened', 'cheap', 'echo', 'quick', 'eco'},
  ),
  'iron_wall': (
    {'hardened', 'cheap', 'echo'},
    {'hardened', 'cheap', 'echo', 'quick', 'eco'},
  ),
  'heal_potion': (
    {'enduring', 'cheap', 'echo'},
    {'enduring', 'cheap', 'echo', 'quick', 'eco'},
  ),
  'demon_form': ({'cheap', 'echo'}, {'cheap', 'echo', 'quick', 'eco'}),
  'metallicize': ({'cheap', 'echo'}, {'cheap', 'echo', 'quick', 'eco'}),
  'concentration': (<String>{}, {'quick'}),
  'bulwark': (
    {'hardened', 'cheap', 'echo'},
    {'hardened', 'cheap', 'echo', 'quick', 'eco'},
  ),
  'fortify': (
    {'hardened', 'cheap', 'echo'},
    {'hardened', 'cheap', 'echo', 'quick', 'eco'},
  ),
  'bastion': ({'cheap', 'echo'}, {'cheap', 'echo', 'quick', 'eco'}),
  'blood_fury': ({'cheap', 'echo'}, {'cheap', 'echo', 'quick', 'eco'}),
  'trance': ({'cheap', 'echo'}, {'cheap', 'echo', 'quick', 'eco'}),
  'kindle': ({'cheap', 'echo'}, {'cheap', 'echo', 'quick', 'eco'}),
  'frost_nova': ({'cheap', 'echo'}, {'cheap', 'echo', 'quick', 'eco'}),
  'rampart_slam': (
    {..._singleTargetRank1, 'echo'},
    {..._singleTargetRank2, 'echo'},
  ),
  'last_breath': (
    {..._singleTargetRank1, 'echo'},
    {..._singleTargetRank2, 'echo'},
  ),
  'shield_burst': ({..._attackRank1, 'echo'}, {..._attackRank2, 'echo'}),
  // 0 mana : ni Economique, ni Allegee.
  'breach': (_breachRank1, {..._breachRank1, 'quick'}),
  // 0 mana, 4 PV : Transfusion s'y ajoute.
  'bloodletting': (
    {..._breachRank1, 'transfusion'},
    {..._breachRank1, 'quick', 'transfusion'},
  ),
  // Elle pioche : Resonant la refuse.
  'blood_pact': (
    {'cheap', 'transfusion'},
    {'cheap', 'transfusion', 'quick', 'eco'},
  ),
  'arcane_shard': (
    {..._skillDamageRank1, 'splash', 'echo'},
    {..._skillDamageRank2, 'splash', 'echo'},
  ),
  'spark_barrage': (
    {..._skillDamageRank1, 'splash', 'echo'},
    {..._skillDamageRank2, 'splash', 'echo'},
  ),
  'discharge': (
    {..._skillDamageRank1, 'splash', 'echo'},
    {..._skillDamageRank2, 'splash', 'echo'},
  ),
  'riposte': (
    {..._singleTargetRank1, 'hardened', 'echo'},
    {..._singleTargetRank2, 'hardened', 'echo'},
  ),
  'crusader_charge': (
    {..._singleTargetRank1, 'hardened', 'echo'},
    {..._singleTargetRank2, 'hardened', 'echo'},
  ),
  'judgment': (
    {..._attackRank1, 'hardened', 'echo'},
    {..._attackRank2, 'hardened', 'echo'},
  ),
  'holy_hammer': (
    {..._singleTargetRank1, 'echo'},
    {..._singleTargetRank2, 'echo'},
  ),
  'blessed_flail': (
    {..._singleTargetRank1, 'echo'},
    {..._singleTargetRank2, 'echo'},
  ),
  'blood_frenzy': (
    {..._singleTargetRank1, 'echo'},
    {..._singleTargetRank2, 'echo'},
  ),
  // Elles piochent : Resonant les refuse.
  'bite': (_singleTargetRank1, _singleTargetRank2),
  'feast': (_singleTargetRank1, _singleTargetRank2),
  'stalk': (_singleTargetRank1, _singleTargetRank2),
  // 0 mana, epuisable : Persistant s'y ajoute (A15).
  'laceration': (
    {..._breachRank1, 'enduring'},
    {..._breachRank1, 'enduring', 'quick'},
  ),
  'barrier': ({'cheap', 'echo'}, {'cheap', 'echo', 'quick', 'eco'}),
  'seal': ({'cheap', 'echo'}, {'cheap', 'echo', 'quick', 'eco'}),
  // Elle rend du mana par un statut : ni Persistant ni Resonant (A6).
  'meditation': ({'cheap'}, {'cheap', 'quick', 'eco'}),
  'cataclysm': (
    {..._skillDamageRank1, 'echo'},
    {..._skillDamageRank2, 'echo'},
  ),
  'ether_shield': (
    {'hardened', 'cheap', 'echo'},
    {'hardened', 'cheap', 'echo', 'quick', 'eco'},
  ),
  'arcane_wave': (
    {..._skillDamageRank1, 'echo'},
    {..._skillDamageRank2, 'echo'},
  ),
  'summons': ({'cheap', 'echo'}, {'cheap', 'echo', 'quick', 'eco'}),
  'edict': ({'cheap', 'echo'}, {'cheap', 'echo', 'quick', 'eco'}),
  'rebuke': (
    {'hardened', 'cheap', 'echo'},
    {'hardened', 'cheap', 'echo', 'quick', 'eco'},
  ),
  // Elle soigne sans rendre ni mana ni pioche : Resonant la prend (D10).
  'prayer': ({'cheap', 'echo'}, {'cheap', 'echo', 'quick', 'eco'}),
  'windmill': ({..._attackRank1, 'echo'}, {..._attackRank2, 'echo'}),
  // Elle pioche : Resonant la refuse.
  'whirlwind': (_attackRank1, _attackRank2),
  'coup_de_grace': ({..._attackRank1, 'echo'}, {..._attackRank2, 'echo'}),
  'execution': (
    {..._singleTargetRank1, 'echo'},
    {..._singleTargetRank2, 'echo'},
  ),
  'exploit': (
    {..._skillDamageRank1, 'splash', 'echo'},
    {..._skillDamageRank2, 'splash', 'echo'},
  ),
  'volley': (
    {..._skillDamageRank1, 'splash', 'echo'},
    {..._skillDamageRank2, 'splash', 'echo'},
  ),
};

/// L'offre des runes livrées aux 58 cartes livrées, et les clés que lit leur
/// modèle (spec P-43 E2, §4.11, §4.12).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late GameDataRegistry registry;

  setUpAll(() async {
    registry = await loadGameDataRegistry(rootBundle);
  });

  CardData cardOf(String id) => registry.cards.singleWhere((c) => c.id == id);

  Set<String> offeredTo(CardInstance card) => {
        for (final rune in registry.forgeUpgrades)
          if (ForgeRuneRules.isEligible(rune, card, registry.forgeUpgrades))
            rune.id,
      };

  // Spec P-43 E2, §4.11 : une cle qu'aucun modele ne lit passerait le
  // chargement en silence, comme toute cle inconnue ; aucun fichier n'en
  // porte.
  test('chaque cle d un fichier de rune est lue par le modele', () {
    const read = {
      'id',
      'name_en',
      'name_fr',
      'description_en',
      'description_fr',
      'icon',
      'color',
      'minFusionRank',
      'eligibleCardTypes',
      'eligibleTargets',
      'eligibleEffects',
      'excludesEffects',
      'requiresExhaust',
      'requiresMinCost',
      'requiresCost',
      'excludesRunes',
      'maxLevel',
      'binary',
      'deltas',
      'weight',
      'emoji',
    };
    final offenders = [
      for (final file in Directory('assets/data/forge_upgrades').listSync())
        if (file is File && file.path.endsWith('.json'))
          for (final key in (jsonDecode(file.readAsStringSync())
                  as Map<String, dynamic>)
              .keys)
            if (!read.contains(key)) '${file.path} : $key',
    ];
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test('la matrice couvre les 58 cartes livrees', () {
    expect(registry.cards.map((c) => c.id).toSet(), _offers.keys.toSet());
  });

  for (final MapEntry(key: cardId, value: (rank1, rank2)) in _offers.entries) {
    for (final (rarity, runes) in [
      (CardRarity.uncommon, rank1),
      (CardRarity.rare, rank2),
    ]) {
      test('$cardId ${rarity.name} recoit ${runes.length} rune(s)', () {
        expect(
          offeredTo(CardInstance(data: cardOf(cardId), rarity: rarity)),
          runes,
        );
      });
    }
  }
}
