import '../../models/data/sprite_facing.dart';

// Le regard des ennemis (biomes, vague 3, M63, M71), en règles pures : le côté
// se lit au rang, jamais à une place, qui dépend des étendues, donc du sens.

/// Où un ennemi se tient, vu du héros.
enum BoardSide { left, center, right }

/// Le côté de chacun des [count] ennemis de l'arc, dans leur ordre : la première
/// moitié à gauche, la seconde à droite, celui du milieu au centre ; avec un
/// boss, au rang [boss], chacun est de son côté du boss, comme `placeAroundBoss`
/// le place.
List<BoardSide> boardSides(int count, {int? boss}) => [
      for (var i = 0; i < count; i++)
        switch (boss == null ? 2 * i + 1 - count : i - boss) {
          < 0 => BoardSide.left,
          0 => BoardSide.center,
          _ => BoardSide.right,
        },
    ];

/// Où chacun regarde, dans l'ordre de [drawn], le sens de son dessin, et de
/// [current], celui qu'il montre, nul à sa naissance : des côtés, vers le héros ;
/// au centre, il garde son sens, ou celui de son dessin s'il y naît. Le boss, au
/// rang [boss], et un sprite de face sont toujours comme dessinés.
List<SpriteFacing> boardGazes(
  List<SpriteFacing> drawn, {
  required List<SpriteFacing?> current,
  int? boss,
}) {
  final sides = boardSides(drawn.length, boss: boss);
  return [
    for (var i = 0; i < drawn.length; i++)
      if (drawn[i] == SpriteFacing.front || i == boss)
        drawn[i]
      else
        switch (sides[i]) {
          BoardSide.left => SpriteFacing.right,
          BoardSide.right => SpriteFacing.left,
          BoardSide.center => switch (current[i]) {
              null || SpriteFacing.front => drawn[i],
              final gaze => gaze,
            },
        },
  ];
}

/// Vrai si un sprite dessiné vers [drawn] se retourne pour regarder vers
/// [gaze] ; de face, jamais.
bool isMirrored(SpriteFacing drawn, SpriteFacing gaze) =>
    drawn != gaze &&
    drawn != SpriteFacing.front &&
    gaze != SpriteFacing.front;
