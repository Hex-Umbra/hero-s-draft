import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/ornament_layout.dart';
import 'package:roguelike_card_game/game/systems/status_readout.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import 'package:roguelike_card_game/models/charge_track.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/models/status_effect.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

/// Les piles d'ornements des ennemis et du héros, en px réf absolus (spec P-05
/// vague 3 bis, §5.6, §5.7, §6.2, §6.5).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ChargeCatalog charges;
  setUpAll(() async {
    charges = (await loadGameDataRegistry(rootBundle)).charges;
  });

  StatusReadout entry(String key) => StatusReadout(
        key: key,
        emoji: '',
        restValue: key,
        tone: ReadoutTone.buff,
        title: key,
      );

  ({List<StatusReadout> left, List<StatusReadout> right}) readout(
    List<StatusReadout> left,
    List<StatusReadout> right,
  ) =>
      (left: left, right: right);

  test('la pile d un ennemi aux cinq tiers', () {
    const marks = [
      (Size(12, 12), 147.0, 24.0),
      (Size(28, 12), 147.0, 24.0),
      (Size(32, 16), 155.0, 32.0),
      (Size(38, 17), 157.0, 34.0),
      (Size(44, 18), 159.0, 36.0),
    ];
    for (final (pixels, stack, markHeight) in marks) {
      final layout =
          EnemyStackLayout.of(crown: Offset.zero, markPixels: pixels);

      expect(layout.stack, stack);
      expect(layout.bar, const Rect.fromLTWH(-88, -86, 176, 26));
      expect(layout.mark.bottom, layout.bar.top);
      expect(layout.mark.center.dx, 0);
      expect(layout.mark.height, markHeight);
      expect(layout.pipsBottom, layout.mark.top - 4);
      expect(layout.statusRowY, -38);
    }
  });

  test('la pile se lit sans couronne', () {
    const marks = [
      (Size(12, 12), 147.0),
      (Size(28, 12), 147.0),
      (Size(32, 16), 155.0),
      (Size(38, 17), 157.0),
      (Size(44, 18), 159.0),
    ];
    for (final (pixels, stack) in marks) {
      expect(EnemyStackLayout.stackFor(pixels), stack);
      expect(
        EnemyStackLayout.stackFor(pixels),
        EnemyStackLayout.of(crown: const Offset(300, 400), markPixels: pixels)
            .stack,
      );
    }
  });

  test('les pastilles cote a cote a 6, centrees, de 57 plus leur texte', () {
    final rects = pipRects(valueWidths: [10, 30], bottom: -100);

    expect(rects, const [
      Rect.fromLTWH(-80, -133, 67, 33),
      Rect.fromLTWH(-7, -133, 87, 33),
    ]);
    expect(pipRects(valueWidths: [], bottom: 0), isEmpty);
  });

  test('les icones, le +N et le panneau des caches', () {
    final layout = EnemyStackLayout.of(
        crown: Offset.zero, markPixels: const Size(12, 12));

    expect(layout.iconCenters(3),
        const [Offset(-46, -38), Offset(0, -38), Offset(46, -38)]);
    expect(layout.morePill, const Rect.fromLTWH(72, -27, 38, 22));
    expect(layout.drawer(2), const Rect.fromLTWH(-54, -2, 108, 46));
    expect(layout.drawerIconCenters(2),
        const [Offset(-23, 20), Offset(23, 20)]);
  });

  test('la couronne se pose a gauche de la barre, sans decaler barre ni '
      'statuts', () {
    const pixels = Size(12, 12);
    final layout = EnemyStackLayout.of(crown: Offset.zero, markPixels: pixels);

    // La marque du champion (B5, `maquettes_champion.py:54-56`) : la
    // couronne de 26 centrée 22 à gauche du bord de la barre, à sa hauteur.
    final crown = layout.championCrown();
    expect(crown, Rect.fromCenter(
      center: const Offset(-110, -73),
      width: 26,
      height: 26,
    ));
    expect(crown.right, lessThanOrEqualTo(layout.bar.left));
    expect(crown.overlaps(layout.mark), isFalse);
    for (final center in layout.iconCenters(3)) {
      expect(
        crown.overlaps(Rect.fromCenter(center: center, width: 22, height: 22)),
        isFalse,
      );
    }
    // L'arrêt de la roulette la gonfle sur place.
    expect(layout.championCrown(pulse: 1).center, crown.center);
    expect(layout.championCrown(pulse: 1).width, closeTo(26 * 1.4, 1e-9));

    // L'anneau d'or cerne la barre : un liseré d'or, un liseré sombre.
    expect(layout.championRingGold, layout.bar.inflate(1));
    expect(layout.championRingDark, layout.bar.inflate(3));

    // Rien d'autre ne bouge.
    expect(layout.bar, const Rect.fromLTWH(-88, -86, 176, 26));
    expect(layout.statusRowY, -38);
    expect(layout.iconCenters(3),
        const [Offset(-46, -38), Offset(0, -38), Offset(46, -38)]);
    expect(layout.stack, EnemyStackLayout.stackFor(pixels));
  });

  test('statusIcons : les alterations avant les bonus, trois montrees, le '
      'reste cache', () {
    final b1 = entry('b1');
    final b2 = entry('b2');
    final d1 = entry('d1');
    final d2 = entry('d2');
    final d3 = entry('d3');

    final many = statusIcons(readout([b1, b2], [d1, d2, d3]));
    expect(many.shown, [d1, d2, d3]);
    expect(many.hidden, [b1, b2]);

    final few = statusIcons(readout([b1], [d1]));
    expect(few.shown, [d1, b1]);
    expect(few.hidden, isEmpty);
  });

  test('statusIcons : les traits d abord, toujours montres, jamais sous +N', () {
    final t1 = entry('t1');
    final b1 = entry('b1');
    final d1 = entry('d1');
    final d2 = entry('d2');
    final d3 = entry('d3');

    final one = statusIcons(readout([b1], [d1, d2, d3]), traits: [t1]);
    expect(one.shown, [t1, d1, d2]);
    expect(one.hidden, [d3, b1]);

    final four = [for (var i = 0; i < 4; i++) entry('t$i')];
    final many = statusIcons(readout([b1], [d1]), traits: four);
    expect(many.shown, four);
    expect(many.hidden, [d1, b1]);
  });

  test('l icone de phase apres les traits, avant les alterations, jamais '
      'sous +N', () {
    final t1 = entry('t1');
    final phase = entry('phase');
    final b1 = entry('b1');
    final d1 = entry('d1');
    final d2 = entry('d2');

    final counted =
        statusIcons(readout([b1], [d1, d2]), traits: [t1], phase: phase);
    expect(counted.shown, [t1, phase, d1]);
    expect(counted.hidden, [d2, b1]);

    final alone = statusIcons(readout([b1], [d1]), phase: phase);
    expect(alone.shown, [phase, d1, b1]);
    expect(alone.hidden, isEmpty);

    final three = [for (var i = 0; i < 3; i++) entry('t$i')];
    final crowded = statusIcons(readout([b1], [d1]), traits: three, phase: phase);
    expect(crowded.shown, [...three, phase]);
    expect(crowded.hidden, [d1, b1]);
  });

  test('statusIcons garde les entrees : 2/3 et Gele relus de StatusReadout',
      () {
    final fr = lookupAppLocalizations(const Locale('fr'));
    ChargeTrack track(ChargeState state, {int? threshold}) {
      final charge = charges['freeze']!;
      return ChargeTrack(
        threshold: threshold ?? charge.startThreshold(ChargeBearer.enemy),
        ruptures: state == ChargeState.none ? 0 : 1,
        state: state,
        rupture: charge.ruptureFor(ChargeBearer.enemy),
      );
    }

    EntityStats stats(
            {List<StatusEffect> statuses = const [],
            required ChargeTrack freeze}) =>
        EntityStats(
          maxPv: 20,
          currentPv: 20,
          armure: 0,
          might: 0,
          statuses: statuses,
          charges: {'freeze': freeze},
        );

    final cold = StatusReadout.of(
      stats(
        statuses: const [
          StatusEffect(
            id: 'freeze',
            name: 'freeze',
            type: StatusType.debuff,
            value: 2,
            duration: 1,
          ),
        ],
        freeze: track(ChargeState.none, threshold: 3),
      ),
      charges,
      fr,
      fr.localeName,
    );
    final coldIcons = statusIcons(cold);
    expect(coldIcons.shown.first.restValue, '2/3');
    expect(identical(coldIcons.shown.first, cold.right.first), isTrue);

    final frozen = StatusReadout.of(
      stats(freeze: track(ChargeState.brokenPending)),
      charges,
      fr,
      fr.localeName,
    );
    final frozenIcons = statusIcons(frozen);
    expect(frozenIcons.shown.first.restValue, 'Gelé');
    expect(identical(frozenIcons.shown.first, frozen.right.first), isTrue);
  });

  test('statusIcons : trois ou moins, rien de cache', () {
    final three = statusIcons(
        readout([entry('b')], [entry('d1'), entry('d2')]));
    expect(three.shown, hasLength(3));
    expect(three.hidden, isEmpty);

    final none = statusIcons(readout(const [], const []));
    expect(none.shown, isEmpty);
    expect(none.hidden, isEmpty);
  });

  final hero = HeroOrnamentLayout.of(
    feet: const Offset(960, 940),
    crown: const Offset(960, 610),
    silhouette: const Rect.fromLTRB(845, 610, 1075, 940),
  );

  test('la pile du heros', () {
    expect(hero.bar, const Rect.fromLTWH(850, 570, 220, 24));
    expect(hero.statPairOrigin, const Offset(898, 548));
  });

  test('les languettes du heros contre ses flancs, et le +N a la quatrieme '
      'place', () {
    expect(hero.tabSlot(StatusSide.left, 0),
        const Rect.fromLTWH(801, 680, 36, 46));
    expect(hero.tabSlot(StatusSide.left, 2).top, 784);
    expect(hero.tabSlot(StatusSide.right, 0).left, 1083);
    expect(hero.morePill(StatusSide.left),
        const Rect.fromLTWH(800, 836, 38, 22));
  });

  test('les medaillons de part et d autre, puis en alternant vers le haut', () {
    expect(hero.medallionCenter(0), const Offset(735, 820));
    expect(hero.medallionCenter(1), const Offset(1185, 820));
    expect(hero.medallionCenter(2), const Offset(735, 720));
    expect(hero.medallionCenter(3), const Offset(1185, 720));
  });
}
