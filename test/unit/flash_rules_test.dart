import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/flash_setting_controller.dart';
import 'package:roguelike_card_game/game/systems/flash_rules.dart';
import 'package:roguelike_card_game/models/flash_setting.dart';
import 'package:roguelike_card_game/services/settings_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('un moment et une position donnent un seul effet (M152, M160)', () {
    test('normaux : tout se joue tel que dessine', () {
      for (final cue in FlashCue.values) {
        final play = flashPlayOf(cue, FlashSetting.normal);
        expect(play.strength, 1, reason: cue.name);
        expect(play.veil, 0, reason: cue.name);
        expect(play.fade, Duration.zero, reason: cue.name);
      }
    });

    test('hors de « normaux », le decor ne passe jamais a l encre', () {
      for (final cue in FlashCue.values) {
        for (final setting in [FlashSetting.off, FlashSetting.reduced]) {
          expect(flashPlayOf(cue, setting).inked, isFalse, reason: cue.name);
        }
      }
    });

    test('desactives : aucun saut de lumiere, le voile sombre seul reste', () {
      for (final cue in FlashCue.values) {
        final play = flashPlayOf(cue, FlashSetting.off);
        expect(play.veil, 0, reason: cue.name);
        expect(play.strength > 0, cue == FlashCue.dim, reason: cue.name);
      }
    });

    test('reduits : ni impact ni second oeil, le flash devient un voile', () {
      FlashPlay reduced(FlashCue cue) => flashPlayOf(cue, FlashSetting.reduced);
      expect(reduced(FlashCue.impact).strength, 0);
      expect(reduced(FlashCue.eyeAgain).strength, 0);
      expect(reduced(FlashCue.eye).strength, greaterThan(0));
      expect(reduced(FlashCue.flash).strength, 0);
      expect(reduced(FlashCue.flash).veil, greaterThan(0));
    });

    test('l ouverture sans flash apparait en fondu, reduite elle nait encore',
        () {
      expect(
        flashPlayOf(FlashCue.portal, FlashSetting.off).fade,
        greaterThan(Duration.zero),
      );
      expect(
        flashPlayOf(FlashCue.portal, FlashSetting.reduced),
        (strength: 0.0, inked: false, veil: 0.0, fade: Duration.zero),
      );
    });

    test('un repere d encre se lit a son nom, un nom inconnu ne dit rien', () {
      expect(FlashCue.ofInk('eye', again: false), FlashCue.eye);
      expect(FlashCue.ofInk('eye', again: true), FlashCue.eyeAgain);
      expect(FlashCue.ofInk('impact', again: true), FlashCue.impact);
      expect(FlashCue.ofInk('eclair', again: false), isNull);
    });
  });

  group('le reglage', () {
    test('absent ou illisible : normaux', () async {
      SharedPreferences.setMockInitialValues({});
      expect(await SettingsService.loadFlashes(), FlashSetting.normal);
      SharedPreferences.setMockInitialValues({'flashes_v1': 'fort'});
      expect(await SettingsService.loadFlashes(), FlashSetting.normal);
      SharedPreferences.setMockInitialValues({'flashes_v1': 3});
      expect(await SettingsService.loadFlashes(), FlashSetting.normal);
    });

    test('choisi, il se relit au lancement suivant', () async {
      SharedPreferences.setMockInitialValues({});
      final first = ProviderContainer();
      addTearDown(first.dispose);
      first.read(flashSettingProvider.notifier).choose(FlashSetting.off);
      expect(first.read(flashSettingProvider), FlashSetting.off);
      await pumpEventQueue();

      final second = ProviderContainer();
      addTearDown(second.dispose);
      await second.read(flashSettingHydrationProvider.future);
      expect(second.read(flashSettingProvider), FlashSetting.off);
    });
  });
}
