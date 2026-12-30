import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/scene_rules.dart';
import 'package:roguelike_card_game/models/data/enemy_scenes.dart';
import 'package:roguelike_card_game/models/flash_setting.dart';

/// La transformation, coupée en deux moments (biomes, vague 7, H4). Ce test meurt
/// avec la vague : les repères sont ceux de la scène livrée avant la coupe.
const int _end = 9195;
const int _cut = 6155;
const int _calmStart = 3570;
const int _calmEnd = 8895;

const List<List<int>> _dim = [
  [3570, 9], [4210, 19], [4685, 28], [5035, 38], [5320, 47], [5505, 51], //
  [5555, 56], [5605, 60], [5655, 64], [5705, 68], [5755, 72], [5805, 77],
  [5855, 81], [5905, 85], [5955, 0], [6155, 32], [6215, 74], [6270, 105],
  [6440, 102], [6550, 105], [6660, 102], [6770, 105], [6880, 103], [6990, 105],
  [7650, 104], [7725, 102], [7800, 98], [7875, 93], [7950, 86], [8025, 79],
  [8100, 71], [8175, 63], [8250, 55], [8325, 47], [8400, 40], [8475, 33],
  [8550, 28], [8625, 24], [8700, 22], [8775, 16], [8835, 10], [8895, 5],
  [8955, 0],
];

/// Les repères de [from] à [to], comptés depuis [from].
Map<String, dynamic> _piece(int from, int to) => {
      'duration': to - from,
      'back': [
        {
          'image': 'a.webp',
          'start': 0,
          'at': [0, 0],
          'size': [1, 1],
          'durations': [to - from],
        },
      ],
      'dim': [
        for (final [at, alpha] in _dim)
          if (at >= from && at < to) [at - from, alpha],
      ],
      'ink': [
        for (final (at, ms, name) in const [
          (5955, 150, 'impact'),
          (6105, 50, 'flash'),
        ])
          if (at >= from && at < to) [at - from, ms, name, true],
      ],
      'calm': [
        {
          'start': (_calmStart - from).clamp(0, to - from),
          'end': (_calmEnd - from).clamp(0, to - from),
        },
      ],
    };

SceneData _sceneOf(int from, int to) => EnemyScenes.fromJson({
      'id': 'ombre',
      'transform': _piece(from, to),
    })[SceneMoment.transform]!;

/// Ce que [look] dit, sans ses couches, que chaque scène a en propre.
(SceneInk?, bool?, double, double, double, bool) _said(SceneLook look) => (
      look.ink?.ink,
      look.ink?.everyone,
      look.dim,
      look.veil,
      look.overOpacity,
      look.over == null,
    );

void main() {
  test('une scène coupée en deux rend le même `lookAt` que d un seul tenant, à '
      'chaque instant et aux trois réglages', () {
    final whole = _sceneOf(0, _end);
    final first = _sceneOf(0, _cut);
    final second = _sceneOf(_cut, _end);
    for (final flashes in FlashSetting.values) {
      for (var ms = 0; ms < _end; ms++) {
        final cut = ms < _cut
            ? SceneRules.lookAt(first, ms, flashes, after: second)
            : SceneRules.lookAt(second, ms - _cut, flashes, before: first);
        expect(
          _said(cut),
          _said(SceneRules.lookAt(whole, ms, flashes)),
          reason: '$ms ms, ${flashes.name}',
        );
      }
    }
    // Sans l'autre moitié, la couture se verrait des deux côtés.
    for (final (scene, ms, at) in [
      (first, _cut - 1, _cut - 1),
      (second, 0, _cut),
    ]) {
      expect(
        _said(SceneRules.lookAt(scene, ms, FlashSetting.reduced)),
        isNot(_said(SceneRules.lookAt(whole, at, FlashSetting.reduced))),
      );
    }
  });
}
