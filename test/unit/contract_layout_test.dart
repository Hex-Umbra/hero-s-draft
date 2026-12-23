import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/board_unit.dart';
import 'package:roguelike_card_game/game/systems/boss_bar_layout.dart';
import 'package:roguelike_card_game/game/systems/contract_layout.dart';
import 'package:roguelike_card_game/game/systems/hud_layout.dart';
import 'package:roguelike_card_game/game/systems/ornament_layout.dart';
import 'package:roguelike_card_game/models/contract_ledger.dart';

/// La géométrie des Contrats suspendus de part et d'autre de leur porteur
/// (biomes, vague 4, F29, M82).
void main() {
  /// Le plus haut des héros, en pixels d'art, et une dette large, en px réf.
  const heroHeight = 330.0;
  const totalSize = Size(190, 30);

  const parties = ContractParty.values;

  ContractSheetsLayout layoutOn(Size screen, {int kinds = 3, double? bearerX}) =>
      ContractSheetsLayout.of(
        bearerX: bearerX ?? screen.width / 2,
        s: BoardUnit.of(screen, 1).s,
        hudUnit: hudUnitFor(screen.height),
        screenWidth: screen.width,
        kinds: kinds,
      );

  Rect totalRect(ContractSheetsLayout layout, ContractParty party, int groups) =>
      Rect.fromCenter(
        center: layout.total(party, groups, totalSize.width),
        width: totalSize.width * layout.unit,
        height: totalSize.height * layout.unit,
      );

  const screens = [Size(1920, 1080), Size(1000, 460), Size(500, 460)];

  test('sur l ecran de reference, chacun est ou la maquette le pose', () {
    final layout = layoutOn(const Size(1920, 1080));
    expect(layout.unit, 1);
    expect(layout.axis(ContractParty.hero, 0), const Offset(762, 128));
    expect(layout.axis(ContractParty.hero, 1), const Offset(650, 142));
    expect(layout.axis(ContractParty.hero, 2), const Offset(538, 128));
    expect(layout.axis(ContractParty.bearer, 0), const Offset(1158, 128));
    expect(layout.axis(ContractParty.bearer, 1), const Offset(1270, 142));
    expect(
      layout.total(ContractParty.hero, 3, totalSize.width),
      const Offset(650, 316),
    );
  });

  test('ceux du heros a gauche, ceux du porteur a droite, du plus proche au '
      'plus loin', () {
    for (final screen in screens) {
      final layout = layoutOn(screen);
      for (var rank = 0; rank < 3; rank++) {
        final left = layout.sheet(ContractParty.hero, rank);
        final right = layout.sheet(ContractParty.bearer, rank);
        expect(left.right, lessThan(screen.width / 2), reason: '$screen');
        expect(right.left, greaterThan(screen.width / 2), reason: '$screen');
        if (rank == 0) continue;
        expect(
          layout.axis(ContractParty.hero, rank).dx,
          lessThan(layout.axis(ContractParty.hero, rank - 1).dx),
        );
        expect(
          layout.axis(ContractParty.bearer, rank).dx,
          greaterThan(layout.axis(ContractParty.bearer, rank - 1).dx),
        );
      }
    }
  });

  test('jusqu a trois sortes de chaque cote, rien ne sort de l ecran ni ne se '
      'couvre, feuilles de derriere comprises', () {
    for (final screen in screens) {
      final layout = layoutOn(screen);
      for (var groups = 1; groups <= 3; groups++) {
        final all = [
          for (final party in parties) ...[
            for (var rank = 0; rank < groups; rank++) layout.sheet(party, rank),
            totalRect(layout, party, groups),
          ],
        ];
        final frame = Offset.zero & screen;
        for (final (i, rect) in all.indexed) {
          final reason = '$screen, $groups sortes, $i : $rect';
          expect(frame.contains(rect.topLeft), isTrue, reason: reason);
          expect(frame.contains(rect.bottomRight), isTrue, reason: reason);
          for (final other in all.skip(i + 1)) {
            expect(rect.overlaps(other), isFalse, reason: '$reason / $other');
          }
        }
      }
    }
  });

  test('sous la barre d un boss, au-dessus de celle du heros', () {
    for (final screen in screens) {
      final layout = layoutOn(screen);
      final s = BoardUnit.of(screen, 1).s;
      final bossBottom = bossPipsBottom * hudUnitFor(screen.height);
      final heroTop = (heroFeetRefY - heroHeight - heroBarTopAboveCrown) * s;
      for (final party in parties) {
        expect(layout.sheet(party, 0).top, greaterThan(bossBottom));
        expect(totalRect(layout, party, 3).bottom, lessThan(heroTop));
      }
    }
  });

  test('un porteur loin du milieu garde les siens a l ecran', () {
    const screen = Size(1000, 460);
    for (final x in [300.0, 700.0]) {
      final layout = layoutOn(screen, bearerX: x);
      expect(layout.sheet(ContractParty.hero, 2).left, greaterThan(0));
      expect(
        layout.sheet(ContractParty.bearer, 2).right,
        lessThan(screen.width),
      );
    }
  });

  test('un parchemin qui arrive a la largeur et le haut de sa feuille', () {
    for (final screen in screens) {
      final layout = layoutOn(screen);
      for (final party in parties) {
        final (:center, :scale) = layout.landing(party, 1);
        final card = contractCardRoll.width * scale;
        expect(card, moreOrLessEquals(contractSheetBox.width * layout.unit));
        expect(center.dx, layout.axis(party, 1).dx);
        expect(
          center.dy + contractCardRoll.top * scale,
          moreOrLessEquals(
            layout.axis(party, 1).dy + contractSheetBox.top * layout.unit,
          ),
        );
      }
    }
  });

  test('le nom d un Contrat se coupe avant son dernier mot', () {
    expect(contractTitle('Contrat de force'), ('Contrat de', 'force'));
    expect(contractTitle('Contract of Blood'), ('Contract of', 'Blood'));
    expect(contractTitle('Pacte'), ('', 'Pacte'));
  });

  test('une infobulle trop haute pour sa place remonte et tient dans l ecran', () {
    double top(double height) =>
        cardTooltipTop(top: 230, height: height, screenHeight: 460);
    expect(top(100), 230);
    expect(top(300), 460 - 300 - tooltipScreenMargin);
    expect(top(600), tooltipScreenMargin);
  });
}
