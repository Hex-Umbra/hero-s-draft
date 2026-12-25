import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/systems/enemy_trait_rules.dart';
import 'package:roguelike_card_game/game/systems/pack_rules.dart';
import 'package:roguelike_card_game/game/systems/status_readout.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/enemy_collapse.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

/// Les familles d'effets (spec P-05 vague 7, A17 à A22, A35, A36) : ce qu'un
/// ennemi pose ou se donne, lu par `effectiveEffect` sur la table de
/// `encounters.json`. La famille PV suit m, l'amortie √m (B227), la famille
/// douce prend + k, le reste ne bouge pas. Les instances sont à m = 2,5 et
/// k = 2.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late GameDataRegistry registry;
  setUpAll(() async {
    registry = await loadGameDataRegistry(rootBundle);
  });

  EnemyData shipped(String id) =>
      registry.enemies.singleWhere((enemy) => enemy.id == id);

  /// Un ennemi livré à m et k, la table des familles posée comme à la
  /// composition.
  EnemyInstance at(String id, {double m = 2.5, int k = 2, String? summonerId}) {
    final enemy = CombatController.scaledEnemy(
      shipped(id),
      coefficient: m,
      softSteps: k,
      families: registry.encounterRules!.families,
    );
    return summonerId == null ? enemy : enemy.copyWith(summonerId: summonerId);
  }

  EnemyEffect effective(EnemyInstance enemy, Map<String, dynamic> json) =>
      enemy.effectiveEffect(EnemyEffect.fromJson(json));

  int valueOf(EnemyInstance enemy, Map<String, dynamic> json) =>
      effective(enemy, json).effect.value;

  test('famille PV : degats et Armure suivent m', () {
    // Slime : Puissance de frappe 4 x 2,5 = 10.
    final slime = at('slime');
    expect(slime.stats.might, 10);

    expect(valueOf(slime, {'type': 'damage', 'value': 4, 'target': 'hero'}), 10);
    expect(valueOf(slime, {'type': 'damage', 'value': 7, 'target': 'hero'}), 18);
    expect(valueOf(slime, {'type': 'armor', 'value': 5, 'target': 'self'}), 13);

    // Au moins 1 : une Armure de 1 a m = 0,2 ne tombe pas a 0.
    expect(
      valueOf(at('slime', m: 0.2), {
        'type': 'armor',
        'value': 1,
        'target': 'self',
      }),
      1,
    );

    // La table survit a copyWith.
    expect(
      valueOf(slime.copyWith(loot: 1), {
        'type': 'armor',
        'value': 5,
        'target': 'self',
      }),
      13,
    );
  });

  test('famille amortie : le Poison par tour et le Feu suivent la racine de m '
      '(B227)', () {
    final poison = {
      'type': 'apply_status',
      'statusId': 'poison',
      'value': 3,
      'duration': 3,
      'target': 'hero',
    };
    final burn = {
      'type': 'apply_status',
      'statusId': 'burn',
      'value': 2,
      'target': 'hero',
    };
    // A m = 2,5 : 3 x 1,58 = 4,74 et 2 x 1,58 = 3,16, arrondis.
    final slime = at('slime');
    expect(valueOf(slime, poison), 5);
    expect(valueOf(slime, burn), 3);

    // L'Araignee champion de l'acte 4 du playtest du 08/12 : m 8,516, 1 Poison
    // par morsure ; 3 au lieu de 9.
    expect(
      valueOf(at('araignee_venimeuse', m: 8.516), {...poison, 'value': 1}),
      3,
    );

    // Au moins 1 : 1 Feu a m = 0,2 ne tombe pas a 0.
    expect(valueOf(at('slime', m: 0.2), {...burn, 'value': 1}), 1);

    // A l'exposant 1, la famille amortie vaut la famille PV.
    final linear = CombatController.scaledEnemy(
      shipped('slime'),
      families: EffectFamilyTable(
        registry.encounterRules!.families.lines,
        dampingExponent: 1,
      ),
      coefficient: 2.5,
      softSteps: 2,
    );
    expect(valueOf(linear, poison), 8);
    expect(valueOf(linear, burn), 5);
  });

  test('famille douce : Gel, Foudre, Puissance, durees de Faiblesse et de '
      'Vulnerabilite, + k', () {
    final slime = at('slime');

    expect(
      valueOf(slime, {
        'type': 'apply_status',
        'statusId': 'freeze',
        'value': 2,
        'target': 'hero',
      }),
      4,
    );
    expect(
      valueOf(slime, {
        'type': 'apply_status',
        'statusId': 'shock',
        'value': 1,
        'target': 'hero',
      }),
      3,
    );
    expect(
      valueOf(slime, {
        'type': 'apply_status',
        'statusId': 'might',
        'value': 2,
        'target': 'self',
      }),
      4,
    );

    for (final status in ['weakness', 'vulnerable']) {
      final effect = effective(slime, {
        'type': 'apply_status',
        'statusId': status,
        'value': 1,
        'duration': 2,
        'target': 'hero',
      }).effect;
      expect(effect.duration, 4, reason: status);
      expect(effect.value, 1, reason: '$status : sa valeur reste ecrite');
    }
  });

  test('la Puissance donnee a un allie suit le m d attaque, celle qu on se '
      'donne reste douce (B241)', () {
    Map<String, dynamic> might(String target) => {
          'type': 'apply_status',
          'statusId': 'might',
          'value': 3,
          'duration': 99,
          'target': target,
          if (target == 'ally') 'select': {'rule': 'strongest'},
        };
    EnemyInstance slimeAt(double ratio) => CombatController.scaledEnemy(
          shipped('slime'),
          coefficient: 2.5,
          attackRatio: ratio,
          softSteps: 2,
          families: registry.encounterRules!.families,
        );

    // 3 x 2,5 = 7,5, arrondi ; 3 x 2,5 x 0,8 = 6 ; soi : 3 + k.
    expect(valueOf(slimeAt(1), might('ally')), 8);
    expect(valueOf(slimeAt(0.8), might('ally')), 6);
    expect(valueOf(slimeAt(1), might('self')), 5);
    expect(valueOf(slimeAt(0.8), might('self')), 5);

    // L'effet effectif garde sa cible, son sélecteur et sa durée.
    final boosted = effective(slimeAt(1), might('ally'));
    expect(boosted.target, EnemyEffectTarget.ally);
    expect(boosted.select!.rule.key, 'strongest');
    expect(boosted.effect.duration, 99);
  });

  test('le soin suit m comme l Armure', () {
    final heal = {
      'type': 'heal',
      'value': 5,
      'target': 'ally',
      'select': {'rule': 'most_wounded', 'minLost': 25},
    };
    final armor = {'type': 'armor', 'value': 5, 'target': 'self'};
    final slime = at('slime');

    expect(valueOf(slime, heal), valueOf(slime, armor));
    expect(valueOf(slime, heal), 13);
    // Le ratio d'attaque du nœud n'y entre pas.
    final elite = CombatController.scaledEnemy(
      shipped('slime'),
      coefficient: 2.5,
      attackRatio: 0.8,
      families: registry.encounterRules!.families,
    );
    expect(valueOf(elite, heal), 13);
    // Au moins 1.
    expect(valueOf(at('slime', m: 0.2), {...heal, 'value': 1}), 1);
    expect(effective(slime, heal).select!.minLost, 25);
  });

  test('le soin de soi suit m comme l Armure', () {
    final heal = {'type': 'heal', 'value': 5, 'target': 'self'};
    final armor = {'type': 'armor', 'value': 5, 'target': 'self'};
    final slime = at('slime');

    expect(valueOf(slime, heal), valueOf(slime, armor));
    expect(valueOf(slime, heal), 13);
    // Le ratio d'attaque du nœud n'y entre pas.
    final elite = CombatController.scaledEnemy(
      shipped('slime'),
      coefficient: 2.5,
      attackRatio: 0.8,
      families: registry.encounterRules!.families,
    );
    expect(valueOf(elite, heal), 13);
    // Au moins 1.
    expect(valueOf(at('slime', m: 0.2), {...heal, 'value': 1}), 1);
    expect(effective(slime, heal).target, EnemyEffectTarget.self);
    expect(effective(slime, heal).select, isNull);
  });

  test('la marque suit l attaque, sa duree telle qu ecrite', () {
    final mark = {
      'type': 'apply_status',
      'statusId': 'mark',
      'value': 5,
      'duration': 3,
      'target': 'hero',
    };
    // Un coup a deux frappes : il n'a pas le plancher de la Puissance de
    // frappe, la marque non plus.
    final blow = {'type': 'damage', 'value': 5, 'hits': 2, 'target': 'hero'};
    final elite = CombatController.scaledEnemy(
      shipped('slime'),
      coefficient: 2.5,
      attackRatio: 0.8,
      softSteps: 2,
      families: registry.encounterRules!.families,
    );

    expect(valueOf(elite, mark), valueOf(elite, blow));
    expect(valueOf(elite, mark), isNot(valueOf(at('slime'), mark)));
    expect(effective(elite, mark).effect.duration, 3);
  });

  test('telles qu ecrites : vol de vie en %, larcin 5, nombre de coups, '
      'chances', () {
    final slime = at('slime');

    expect(
      valueOf(slime, {'type': 'lifesteal', 'value': 50, 'target': 'self'}),
      50,
    );
    expect(
      valueOf(slime, {'type': 'steal_gold', 'value': 5, 'target': 'hero'}),
      5,
    );

    // Trois coups de 2 : le nombre de coups reste 3, chaque coup suit m.
    final flurry = effective(slime, {
      'type': 'damage',
      'value': 2,
      'hits': 3,
      'target': 'hero',
    });
    expect(flurry.effect.hits, 3);
    expect(flurry.effect.value, 5);

    final pierced = effective(slime, {
      'type': 'damage',
      'value': 4,
      'pierce': 50,
      'target': 'hero',
    });
    expect(pierced.pierce, 50);

    // L'invocation du Nécromancien reste celle du fichier.
    final necro = at('necromancien_novice');
    for (final intent in necro.data.intents) {
      for (final effect in intent.effects) {
        if (effect.effect.type != 'summon') continue;
        final played = necro.effectiveEffect(effect);
        expect(played.effect.value, effect.effect.value);
        expect(played.max, effect.max);
      }
    }

    // La chance d'esquive reste celle du fichier, à son rang.
    final kobold = at('kobold_eclaireur');
    final dodge = kobold.data.traits.whereType<DodgeTrait>().single;
    expect(EnemyTraitRules.dodgeChance(kobold), dodge.chanceAt(kobold.rank));
  });

  test('le Brise-armure suit la famille PV (B219)', () {
    expect(
      valueOf(at('voleur_cryptes'), {
        'type': 'break_armor',
        'value': 3,
        'target': 'hero',
      }),
      8,
    );
  });

  test('la riposte du Slime de givre pose 1 + k Gel', () {
    final givre = at('slime_givre');
    final riposte = EnemyTraitRules.riposteOf(givre)!;
    final played = [
      for (final effect in riposte.effects) givre.effectiveEffect(effect),
    ];
    expect(played.single.effect.statusId, 'freeze');
    expect(played.single.effect.value, 3);

    // La fiche écrit la dose jouée, et la chance au rang du porteur.
    final fr = lookupAppLocalizations(const Locale('fr'));
    for (final carrier in [givre, givre.copyWith(isChampion: true)]) {
      final readout =
          StatusReadout.ofTraits(carrier, registry.charges, fr, 'fr')
              .singleWhere((r) => r.key == 'trait:riposte');
      expect(
        readout.hint,
        fr.traitRiposteHint(
          riposte.chanceAt(carrier.rank),
          3,
          statusOrChargeName('freeze', registry.charges, fr, 'fr'),
        ),
      );
    }
  });

  test('la riposte du Slime de braise pose son Feu x racine de m', () {
    final braise = at('slime_braise');
    final riposte = EnemyTraitRules.riposteOf(braise)!;
    final played = braise.effectiveEffect(riposte.effects.single);
    expect(played.effect.statusId, 'burn');
    expect(played.effect.value, 2); // 1 x 1,58, arrondi
  });

  test('le seuil du deterrement suit les PV, le supplement par carte suit '
      'l attaque (C3)', () {
    const exhumer = EnemyData(
      id: 'fossoyeur_test',
      maxHp: 100,
      baseDamage: 3,
      spritePath: 'fossoyeur_test.png',
      traits: [UnearthTrait(10)],
      collapse: EnemyCollapse(
        afterTurns: 1,
        share: 50,
        riseFr: 'Il se relève !',
        riseEn: 'It rises!',
        defeatFr: 'Il est vaincu',
        defeatEn: 'It is defeated',
        pieces: [
          CollapsePiece(
            enemyId: 'cotes_test',
            armor: 6,
            brokenFr: 'La pièce se brise !',
            brokenEn: 'The piece shatters!',
          ),
        ],
      ),
    );
    // Un boss a m = 4 : fois 8 sur ses PV, fois 2 sur sa frappe.
    final boss = CombatController.scaledEnemy(
      exhumer,
      coefficient: 4,
      hpExponent: 1.5,
      attackExponent: 0.5,
      softSteps: 2,
      families: registry.encounterRules!.families,
    );

    expect(boss.unearthThreshold, 80);
    final blow = effective(boss, {
      'type': 'damage',
      'value': 20,
      'perBuried': 5,
      'target': 'hero',
    });
    expect(blow.effect.value, 40);
    expect(blow.perBuried, 10);
    final buried = effective(
      boss,
      {'type': 'bury', 'value': 1, 'max': 3, 'target': 'hero'},
    );
    expect([buried.effect.value, buried.max], [1, 3]);
    expect(
      exhumer.collapse!.pieces.single.armorAt(boss.hpCoefficient),
      48,
    );

    // Un seuil et un supplément ne tombent pas sous 1 ; sans trait, aucun
    // seuil.
    final weak = CombatController.scaledEnemy(
      exhumer.withTraits(const [UnearthTrait(1)]),
      coefficient: 0.2,
      families: registry.encounterRules!.families,
    );
    expect(weak.unearthThreshold, 1);
    expect(at('slime').unearthThreshold, isNull);
  });

  test('la duree du Poison reste ecrite', () {
    final poison = effective(at('araignee_venimeuse'), {
      'type': 'apply_status',
      'statusId': 'poison',
      'value': 2,
      'duration': 4,
      'target': 'hero',
    }).effect;
    expect(poison.value, 3); // 2 x 1,58, arrondi
    expect(poison.duration, 4);
  });

  test('la Puissance de meute reste fixe', () {
    final alpha = at('rat_alpha');
    final rat = CombatController.scaledEnemy(
      shipped('rat').withTraits([...shipped('rat').traits, const PackTrait(1)]),
      coefficient: 2.5,
      softSteps: 2,
      families: registry.encounterRules!.families,
    ).copyWith(summonerId: alpha.id);

    final pack = PackRules.refresh([alpha, rat]);
    final leader = pack.singleWhere((e) => e.id == alpha.id);
    // L'aura vaut 1 par invoqué vivant, ni x m ni + k.
    expect(leader.auraMight, 1);
    expect(leader.stats.might, 15); // 6 x 2,5
    expect(leader.effectiveMight, 16);
    // Morsure 6 : 6 x 2,5 = 15, puis l'aura, une fois.
    expect(
      valueOf(leader, {'type': 'damage', 'value': 6, 'target': 'hero'}),
      16,
    );
  });

  test('a m = 1 et k = 0, chaque valeur est celle du fichier', () {
    for (final data in registry.enemies) {
      final enemy = at(data.id, m: 1, k: 0);
      final effects = [
        for (final intent in data.allIntents) ...intent.effects,
        for (final trait in data.traits)
          if (trait is RiposteTrait) ...trait.effects,
      ];
      // Un compte à rebours vaut les tours qui lui restent, un Festin les PV
      // de sa proie : jamais écrits. La part d'un palier est mise à 100 : la
      // valeur du fichier est celle d'avant elle (biomes, vague 5, V3).
      for (final effect in effects
          .where((effect) => !effect.isCountdown && !effect.isDevour)) {
        final played = enemy.effectiveEffect(effect, share: 100);
        final reason = '${data.id} ${effect.effect.type}';
        expect(played.effect.value, effect.effect.value, reason: reason);
        expect(played.effect.duration, effect.effect.duration, reason: reason);
        expect(played.effect.hits, effect.effect.hits, reason: reason);
        expect(played.pierce, effect.pierce, reason: reason);
      }
    }
  });

  test('les degats ne prennent m qu une fois', () {
    // Slime : Puissance de frappe 10 ; un coup de 4 vaut 10, pas 25.
    expect(
      valueOf(at('slime'), {'type': 'damage', 'value': 4, 'target': 'hero'}),
      10,
    );
    // Slime de givre : 3 x 2,5 = 7,5, arrondi a 8 ; un coup de 6 vaut
    // 6 x m = 15, et non 6 x 8 / 3 = 16 lu sur la Puissance arrondie.
    final givre = at('slime_givre');
    expect(givre.stats.might, 8);
    expect(
      valueOf(givre, {'type': 'damage', 'value': 6, 'target': 'hero'}),
      15,
    );
  });

  group('La promotion (biomes, M16, M26)', () {
    // m = 2,5 et k = 2, la promotion loin de 1 sur chaque axe : chaque famille
    // dit laquelle elle prend.
    const promotion = EnemyPromotion(tiers: 2, hp: 1.7, attack: 2.1);
    EnemyInstance promoted({
      double attackRatio = 1,
      double hpExponent = 1,
      double attackExponent = 1,
    }) =>
        CombatController.scaledEnemy(
          shipped('slime'),
          coefficient: 2.5,
          attackRatio: attackRatio,
          hpExponent: hpExponent,
          attackExponent: attackExponent,
          softSteps: 2,
          promotion: promotion,
          families: registry.encounterRules!.families,
        );

    Map<String, dynamic> status(
      String id,
      int value, {
      String target = 'hero',
      bool lasts = true,
    }) =>
        {
          'type': 'apply_status',
          'statusId': id,
          'value': value,
          if (lasts) 'duration': 3,
          'target': target,
          if (target == 'ally') 'select': {'rule': 'strongest'},
        };

    test('PV, Armure et soins prennent une hausse, une seule fois et d un seul '
        'arrondi', () {
      final slime = promoted();
      // 2,5 x 1,7 = 4,25 : une valeur de 3 fait 12,75 ; arrondie au m d'abord
      // (8), elle ferait 14.
      expect(slime.stats.maxPv, (slime.data.maxHp * 2.5 * 1.7).round());
      expect(slime.stats.currentPv, slime.stats.maxPv);
      expect(
        valueOf(slime, {'type': 'armor', 'value': 3, 'target': 'self'}),
        13,
      );
      expect(
        valueOf(slime, {'type': 'heal', 'value': 3, 'target': 'self'}),
        13,
      );

      // L'exposant est celui de m, pas celui de la hausse.
      final curved = promoted(hpExponent: 2);
      expect(
        curved.stats.maxPv,
        (curved.data.maxHp * 2.5 * 2.5 * 1.7).round(),
      );
      expect(
        valueOf(curved, {'type': 'armor', 'value': 3, 'target': 'self'}),
        (3 * 2.5 * 2.5 * 1.7).round(),
      );
    });

    test('coups, Puissance et marques prennent l autre, une seule fois et d un '
        'seul arrondi', () {
      final slime = promoted();
      // 2,5 x 2,1 = 5,25 : une valeur de 3 fait 15,75 ; arrondie au m d'abord
      // (8), elle ferait 17.
      expect(slime.stats.might, (slime.data.baseDamage * 2.5 * 2.1).round());
      expect(
        valueOf(
          slime,
          {'type': 'damage', 'value': 3, 'hits': 2, 'target': 'hero'},
        ),
        16,
      );
      expect(
        valueOf(slime, {'type': 'damage', 'value': 7, 'target': 'hero'}),
        (7 * 2.5 * 2.1).round(),
      );
      expect(valueOf(slime, status('mark', 3)), 16);
      expect(valueOf(slime, status('might', 3, target: 'ally')), 16);

      final curved = promoted(attackRatio: 0.8, attackExponent: 2);
      expect(
        valueOf(curved, status('mark', 3)),
        (3 * 2.5 * 2.5 * 0.8 * 2.1).round(),
      );
    });

    // 🔒 M26 : la hausse est celle des PV, de l'Armure et des coups.
    test('🔒 Poison, Feu et effets doux ne la prennent pas (M26)', () {
      final slime = promoted();
      final plain = at('slime');
      for (final effect in [
        status('poison', 3),
        status('burn', 2, lasts: false),
        status('freeze', 2, lasts: false),
        status('shock', 1, lasts: false),
        status('might', 2, target: 'self'),
        status('weakness', 1),
        status('vulnerable', 1),
      ]) {
        final raised = effective(slime, effect).effect;
        final written = effective(plain, effect).effect;
        expect(raised.value, written.value, reason: '${effect['statusId']}');
        expect(
          raised.duration,
          written.duration,
          reason: '${effect['statusId']}',
        );
      }
    });

    test('neutre par defaut, et gardee par copyWith', () {
      final plain = at('slime');
      expect(plain.promotion.tiers, 0);
      expect(plain.promotion.hp, 1);
      expect(plain.promotion.attack, 1);

      final copy = promoted().copyWith(loot: 1);
      expect(copy.promotion, same(promotion));
      expect(copy.hpCoefficient, closeTo(2.5 * 1.7, 1e-9));
      expect(copy.attackCoefficient, closeTo(2.5 * 2.1, 1e-9));
    });
  });

  test('une table vide posee explicitement laisse chaque valeur telle '
      'qu ecrite, a m = 2,5 comme a k = 2', () {
    final plain = CombatController.scaledEnemy(
      shipped('slime'),
      families: const EffectFamilyTable([]),
      coefficient: 2.5,
      softSteps: 2,
    );
    expect(
      valueOf(plain, {
        'type': 'apply_status',
        'statusId': 'freeze',
        'value': 2,
        'target': 'hero',
      }),
      2,
    );
    expect(valueOf(plain, {'type': 'armor', 'value': 5, 'target': 'self'}), 5);
    // Au-dessus de la Puissance de frappe (4 x 2,5 = 10), un coup reste le sien.
    expect(valueOf(plain, {'type': 'damage', 'value': 12, 'target': 'hero'}), 12);
  });

  test('une Puissance de base nulle reste 0, le plancher de 1 tient ailleurs',
      () {
    EnemyData zero(int baseDamage) => EnemyData(
          id: 'inoffensif_test',
          nameFr: 'Inoffensif',
          nameEn: 'Harmless',
          maxHp: 10,
          baseDamage: baseDamage,
          spritePath: 'harmless_test.png',
        );
    EnemyInstance scaled(EnemyData data, double m) => CombatController.scaledEnemy(
          data,
          coefficient: m,
          families: registry.encounterRules!.families,
        );

    expect(scaled(zero(0), 2.5).stats.might, 0);
    expect(scaled(zero(1), 0.2).stats.might, 1);
    expect(scaled(zero(4), 2.5).stats.might, 10);
  });
}
