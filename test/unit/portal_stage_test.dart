import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/flash_rules.dart';
import 'package:roguelike_card_game/game/systems/portal_shape.dart';
import 'package:roguelike_card_game/models/data/portal_look.dart';
import 'package:roguelike_card_game/models/flash_setting.dart';
import 'package:roguelike_card_game/ui/widgets/portal/portal_scene.dart';
import 'package:roguelike_card_game/ui/widgets/portal/portal_stage.dart';

import 'test_portal.dart';

/// Le temps du portail (biomes, vague 6, W12) ne previent que d un changement.
void main() {
  test('entre deux images, il ne previent que si la lumiere bouge', () async {
    final image = await createTestImage(width: 1, height: 1);
    final door = (look: PortalLook.fromJson(testPortal()), decor: image);
    final stage = PortalStage(
      scene: PortalScene(
        backdrop: image,
        sheet: null,
        animation: null,
        hero: image,
        heroShadow: image,
        next: door,
        finale: door,
      ),
      alreadyOpen: true,
      still: false,
      flash: flashPlayOf(FlashCue.portal, FlashSetting.normal),
    );
    addTearDown(stage.dispose);
    final layout = PortalLayout.of(const Size(1920, 1080), devicePixelRatio: 1);
    var told = 0;
    void advance(int ms) => stage.advance(Duration(milliseconds: ms), layout);
    advance(0);
    stage.addListener(() => told++);

    // Une partie reprise s'ouvre au milieu d'une image du portail.
    final next = portalFrameMs - portalReadyMs % portalFrameMs;
    advance(next - 1);
    expect(told, 0);
    advance(next);
    expect(told, 1);

    stage.lit = PortalSide.finale;
    advance(next + 1);
    advance(next + 2);
    expect(told, 3);
  });
}
