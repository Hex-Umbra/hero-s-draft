import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/biome_rules.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/location_data.dart';

import 'shipped_data.dart';

/// Un petit monde : cinq biomes à l'ordre, trois lieux faits, deux en attente.
const _loop = BiomeLoop(
  order: ['bois', 'tombes', 'geole', 'braises', 'fosse'],
  pending: ['braises', 'fosse'],
  standIn: 'bois',
);

LocationCatalog _catalog(List<String> ids) => LocationCatalog.fromAssetKeys([
      for (final id in ids) ...[
        'assets/data/locations/$id/combat.png',
        'assets/data/locations/$id/location.json',
      ],
    ]);

/// La boucle et la place d'un acte, le tirage d'une boucle et le lieu qui joue
/// un biome (biomes, vague 1, L5 à L9).
void main() {
  group('la boucle et la place d un acte', () {
    test('aux bords des boucles de cinq', () {
      const expected = {
        1: (loop: 1, place: 1),
        5: (loop: 1, place: 5),
        6: (loop: 2, place: 1),
        10: (loop: 2, place: 5),
        11: (loop: 3, place: 1),
      };
      for (final MapEntry(key: act, value: position) in expected.entries) {
        expect(BiomeRules.positionAt(act, _loop), position, reason: 'acte $act');
      }
    });

    test('la longueur d une boucle est celle de l ordre', () {
      const three = BiomeLoop(
        order: ['bois', 'tombes', 'geole'],
        pending: [],
        standIn: 'bois',
      );

      expect(BiomeRules.positionAt(3, three), (loop: 1, place: 3));
      expect(BiomeRules.positionAt(4, three), (loop: 2, place: 1));
    });

    test('un acte sous 1 se lit comme l acte 1', () {
      expect(BiomeRules.positionAt(0, _loop), (loop: 1, place: 1));
      expect(BiomeRules.positionAt(-4, _loop), (loop: 1, place: 1));
    });
  });

  group('l ordre d une boucle', () {
    // 🔒 M1 : l'ordre fixe de la première boucle, celui que le jeu livre.
    test('la premiere boucle livree suit l ordre de M1', () {
      final loop = shippedEncounterRules().loop;

      for (var seed = 0; seed < 50; seed++) {
        expect(
          BiomeRules.orderOf(1, loop, random: Random(seed)),
          ['forest', 'graveyard', 'dungeon', 'hell', 'abyss'],
        );
      }
    });

    // 🔒 M21 : chaque boucle passe par chacun des biomes, et son premier n'est
    // jamais le dernier de la précédente.
    test('sur des milliers de boucles, chaque biome une fois, et jamais deux '
        'fois de suite', () {
      final random = Random(20261219);
      var previous = BiomeRules.orderOf(1, _loop, random: random);

      for (var number = 2; number <= 5000; number++) {
        final order = BiomeRules.orderOf(
          number,
          _loop,
          previousLast: previous.last,
          random: random,
        );

        expect(order, unorderedEquals(_loop.order), reason: 'boucle $number');
        expect(order.first, isNot(previous.last), reason: 'boucle $number');
        previous = order;
      }
    });

    test('tous les ordres permis sortent, aussi souvent les uns que les autres',
        () {
      const draws = 48000;
      final random = Random(7);
      final counts = <String, int>{};
      for (var i = 0; i < draws; i++) {
        final order = BiomeRules.orderOf(
          2,
          _loop,
          previousLast: 'fosse',
          random: random,
        ).join(' ');
        counts[order] = (counts[order] ?? 0) + 1;
      }

      // 5! permutations, moins les 4! qui commencent par `fosse`.
      expect(counts, hasLength(96));
      const mean = draws / 96;
      expect(
        counts.values,
        everyElement(inInclusiveRange(mean * 0.7, mean * 1.3)),
      );
    });

    // 🔒 A9 : les biomes absents gardent leur place dans le tirage.
    test('l ordre tire garde les absents', () {
      final order =
          BiomeRules.orderOf(2, _loop, previousLast: 'fosse', random: Random(1));

      expect(order, containsAll(_loop.pending));
    });

    test('un dernier biome nul ou inconnu n interdit rien', () {
      for (final last in [null, 'grenier']) {
        final random = Random(3);
        final firsts = {
          for (var i = 0; i < 300; i++)
            BiomeRules.orderOf(2, _loop, previousLast: last, random: random)
                .first,
        };

        expect(firsts, _loop.order.toSet(), reason: '$last');
      }
    });

    test('le tirage laisse l ordre ecrit intact', () {
      BiomeRules.orderOf(2, _loop, previousLast: 'fosse', random: Random(1));

      expect(_loop.order, ['bois', 'tombes', 'geole', 'braises', 'fosse']);
    });
  });

  group('le lieu qui joue un biome', () {
    final catalog = _catalog(['bois', 'geole', 'tombes']);

    String? played(String? biome) =>
        BiomeRules.locationOf(biome, loop: _loop, locations: catalog)?.id;

    // 🔒 A9 : un biome absent se joue au remplaçant, un présent à son lieu.
    test('un absent se joue au remplacant, un present a son lieu', () {
      expect(
        [for (final biome in _loop.order) played(biome)],
        ['bois', 'tombes', 'geole', 'bois', 'bois'],
      );
    });

    test('un biome nul ou inconnu se joue au remplacant', () {
      expect(played(null), 'bois');
      expect(played('grenier'), 'bois');
    });

    test('sans lieu, ou sans regles de rencontre, aucun lieu', () {
      expect(
        BiomeRules.locationOf(
          'bois',
          loop: _loop,
          locations: const LocationCatalog.empty(),
        ),
        isNull,
      );
      expect(
        BiomeRules.locationOf('bois', loop: null, locations: catalog),
        isNull,
      );
    });
  });
}
