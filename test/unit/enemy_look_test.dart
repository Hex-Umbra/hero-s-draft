import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

import 'fake_bundle.dart';

/// L'allure par classe (biomes, vague 5, V22) : un boss de test qui a un corps,
/// une ombre, une tête et la place de son tourbillon par classe de héros.
void main() {
  Map<String, dynamic> lookOf(String heroClass) => {
        'spritePath': 'sprite_$heroClass.png',
        'shadowPath': 'sprite_${heroClass}_shadow.png',
        'headPath': 'head_$heroClass.png',
        'vortex': [53.5, 32],
      };
  Map<String, dynamic> byClass(List<String> classes) => {
        for (final heroClass in classes) heroClass: lookOf(heroClass),
      };
  const blow = {
    'effects': [
      {'type': 'damage', 'value': 2, 'target': 'hero'},
    ],
  };
  Map<String, dynamic> file([Map<String, dynamic> extra = const {}]) => {
        'id': 'miroir_test',
        'boss': 'lieu_test',
        'maxHp': 40,
        'baseDamage': 2,
        'byHeroClass': byClass(const ['a', 'b']),
        'vortexPath': 'vortex.png',
        'intents': [blow],
        ...extra,
      };
  Map<String, dynamic> without(String key, [Map<String, dynamic>? from]) =>
      {...from ?? file()}..remove(key);

  test('chaque classe a ses images, a toutes les phases', () {
    final data = EnemyData.fromJson(file({
      'phases': [
        {
          'below': 50,
          'icon': 'x',
          for (final key in const ['name', 'state', 'shout']) ...{
            '${key}_fr': key,
            '${key}_en': key,
          },
          'intents': [blow],
        },
      ],
    }));
    for (final heroClass in const ['a', 'b']) {
      expect(data.lookFor(heroClass).toJson(), lookOf(heroClass));
      for (final phase in const [0, 1]) {
        expect(data.spriteAt(phase, heroClass: heroClass), (
          spritePath: 'sprite_$heroClass.png',
          shadowPath: 'sprite_${heroClass}_shadow.png',
        ));
      }
    }
    expect(data.vortexPath, 'vortex.png');
    final copy = data.withTraits(const []);
    expect(copy.lookFor('b').toJson(), lookOf('b'));
    expect(copy.vortexPath, 'vortex.png');
    // Rien ne se montre à la place d'une classe que le chargement a refusée.
    expect(() => data.lookFor('c'), throwsStateError);
    expect(() => data.lookFor(null), throwsStateError);
  });

  test('sans le bloc, une seule allure, quelle que soit la classe', () {
    final data = EnemyData.fromJson({
      ...file()
        ..remove('byHeroClass')
        ..remove('vortexPath'),
      'spritePath': 'sprite.png',
      'shadowPath': 'ombre.png',
      'headPath': 'tete.png',
    });
    for (final heroClass in const ['a', null]) {
      expect(data.lookFor(heroClass).toJson(), {
        'spritePath': 'sprite.png',
        'shadowPath': 'ombre.png',
        'headPath': 'tete.png',
      });
    }
  });

  test('un ennemi ordinaire peut la porter, sans tete ni tourbillon', () {
    Map<String, dynamic> bare(String heroClass) =>
        without('vortex', without('headPath', lookOf(heroClass)));
    final data = EnemyData.fromJson({
      ...without('vortexPath', without('boss')),
      'byHeroClass': {'a': bare('a')},
    });
    expect(data.lookFor('a').toJson(), bare('a'));
  });

  test('chaque refus dit pourquoi', () {
    void refused(Map<String, dynamic> json, String why) => expect(
          () => EnemyData.fromJson(json),
          throwsA(
            isA<FormatException>().having(
              (e) => e.message,
              'message',
              allOf(contains('`miroir_test`'), contains(why)),
            ),
          ),
          reason: why,
        );
    Map<String, dynamic> withLook(Map<String, dynamic> look) =>
        file({'byHeroClass': {...byClass(const ['b']), 'a': look}});

    for (final bad in <Object?>[null, const <String, dynamic>{}, 'a']) {
      refused(file({'byHeroClass': bad}), '`byHeroClass`');
    }
    refused(file({'byHeroClass': const {'a': 'x.png'}}), '`byHeroClass.a`');
    for (final key in const ['spritePath', 'shadowPath', 'headPath']) {
      refused(withLook(without(key, lookOf('a'))), '`$key`');
      refused(withLook({...lookOf('a'), key: ''}), '`$key`');
      // Celles de la racine n'auraient plus de lecteur.
      refused(file({key: 'x.png'}), '`$key`');
    }
    refused(withLook({...lookOf('a'), 'facing': 'left'}), '`facing`');
    refused(without('boss'), '`headPath`');
    for (final bad in const [
      [50],
      [50, 101],
      [-1, 50],
      ['50', 50],
      50,
    ]) {
      refused(withLook({...lookOf('a'), 'vortex': bad}), '`vortex`');
    }
    // Le tourbillon et ses places vont ensemble.
    refused(withLook(without('vortex', lookOf('a'))), '`vortexPath`');
    refused(without('vortexPath'), '`vortexPath`');
    refused(file({'vortexPath': ''}), '`vortexPath`');
    refused(
      {
        ...without('byHeroClass'),
        'spritePath': 'sprite.png',
        'shadowPath': 'ombre.png',
        'headPath': 'tete.png',
      },
      '`vortexPath`',
    );
    // Ce qui remplacerait le corps de la classe, ou se découpe dans un seul.
    refused(
      file({'swingPath': 'cloche.png', 'stillPath': 'corps.png'}),
      '`swingPath`',
    );
    refused(
      file({
        'phases': [
          {
            'below': 50,
            'icon': 'x',
            for (final key in const ['name', 'state', 'shout']) ...{
              '${key}_fr': key,
              '${key}_en': key,
            },
            'spritePath': 'autre.png',
            'shadowPath': 'autre_ombre.png',
            'intents': [blow],
          },
        ],
      }),
      '`phases[0]`',
    );
  });

  group('au registre', () {
    HeroData hero(String id) =>
        HeroData(id: id, classCard: '', maxHp: 1, maxMana: 1);

    test('une classe manquante et une classe inconnue sont des fautes', () {
      List<String> faults(List<String> heroes) => heroClassLookFaults(
            enemies: [
              EnemyData.fromJson(file()),
              const EnemyData(
                id: 'ordinaire_test',
                maxHp: 1,
                baseDamage: 1,
                spritePath: 'x.png',
              ),
            ],
            heroes: [for (final id in heroes) hero(id)],
          );
      expect(faults(const ['a', 'b']), isEmpty);
      expect(
        faults(const ['a', 'b', 'c']).single,
        allOf(contains('miroir_test'), contains('`c`'), contains('manque')),
      );
      expect(
        faults(const ['a']).single,
        allOf(contains('miroir_test'), contains('`b`'), contains('inconnue')),
      );
    });

    test('le chargement les leve', () async {
      final bundle = FakeBundle({
        'assets/data/enemies/miroir_test/enemy.json': jsonEncode(file()),
      });
      await expectLater(
        loadGameDataRegistry(bundle),
        throwsA(predicate((e) => '$e'.contains('`a`, dans `byHeroClass`'))),
      );
    });

    test('toutes les images de toutes les classes et le tourbillon sont '
        'precharges, les corps seuls mesures', () {
      final registry = GameDataRegistry(
        cards: const [],
        relics: const [],
        events: const [],
        passives: const [],
        forgeUpgrades: const [],
        heroes: const [],
        enemies: [EnemyData.fromJson(file())],
      );
      expect(
        registry.imagesToPreload,
        unorderedEquals([
          for (final heroClass in const ['a', 'b']) ...[
            'sprite_$heroClass.png',
            'sprite_${heroClass}_shadow.png',
            'head_$heroClass.png',
          ],
          'vortex.png',
        ]),
      );
      expect(
        registry.creatureSprites,
        unorderedEquals(['sprite_a.png', 'sprite_b.png']),
      );
    });
  });
}
