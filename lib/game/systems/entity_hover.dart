import 'dart:ui';

import 'sprite_metrics.dart';

/// Les [items] dans l'ordre où Flame les dessine, du dessous au dessus : par
/// [priorityOf] croissante et, à priorité égale, dans l'ordre de [items] —
/// celui des enfants de leur parent. Le tri est stable, comme le
/// rééquilibrage par lequel Flame applique un changement de priorité : il
/// reprend les enfants dans leur ordre et les replace par priorité. Une
/// priorité changée et pas encore appliquée compte donc déjà.
List<T> inDrawOrder<T>(Iterable<T> items, int Function(T item) priorityOf) {
  final list = items.toList();
  final order = [for (var index = 0; index < list.length; index++) index]
    ..sort((a, b) {
      final byPriority = priorityOf(list[a]).compareTo(priorityOf(list[b]));
      return byPriority != 0 ? byPriority : a.compareTo(b);
    });
  return [for (final index in order) list[index]];
}

/// Le dernier de [drawn], rangé par [inDrawOrder], qui satisfait [test] :
/// quand deux zones se chevauchent, celui que le joueur voit
/// par-dessus. Le même choix que l'appui, que Flame donne au dernier dessiné.
T? topmostWhere<T>(List<T> drawn, bool Function(T item) test) {
  for (final item in drawn.reversed) {
    if (test(item)) return item;
  }
  return null;
}

/// L'entité que le pointeur survole parmi [zones], une par entité vivante
/// dans l'ordre de dessin ([inDrawOrder]) : la dernière dessinée dont la zone
/// contient le pointeur, comme l'appui et le lâcher (A27) ; mais dans
/// [currentDrawer], le tiroir ouvert de la courante, la courante, avant toute
/// autre zone ; sinon `null`.
int? pickHoveredEntity({
  required List<EntityZone> zones,
  required int? current,
  Rect? currentDrawer,
  required Offset pointer,
}) {
  if (current != null &&
      current < zones.length &&
      currentDrawer != null &&
      currentDrawer.contains(pointer)) {
    return current;
  }
  return topmostWhere(
    [for (var index = 0; index < zones.length; index++) index],
    (index) => zones[index].contains(pointer),
  );
}
