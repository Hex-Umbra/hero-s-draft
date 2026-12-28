import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/flash_setting.dart';
import '../../services/settings_service.dart';

/// Le réglage des flashs (biomes, vague 6, M139), « normaux » au départ (M152).
class FlashSettingNotifier extends Notifier<FlashSetting> {
  @override
  FlashSetting build() => FlashSetting.normal;

  /// Relit la valeur persistée. Appelé une seule fois, au démarrage.
  Future<void> hydrate() async {
    state = await SettingsService.loadFlashes();
  }

  /// L'état change tout de suite ; la sauvegarde suit sans être attendue (le
  /// service avale ses erreurs).
  void choose(FlashSetting setting) {
    state = setting;
    SettingsService.saveFlashes(setting);
  }
}

final flashSettingProvider =
    NotifierProvider<FlashSettingNotifier, FlashSetting>(
  FlashSettingNotifier.new,
);

/// Charge le réglage persisté une seule fois, au démarrage.
final flashSettingHydrationProvider = FutureProvider<void>(
  (ref) => ref.read(flashSettingProvider.notifier).hydrate(),
);
