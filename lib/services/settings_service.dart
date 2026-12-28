import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/flash_setting.dart';
import 'audio/audio_settings.dart';

/// Persistance des preferences du joueur.
///
/// Cle distincte de celle de `SaveService` : `autosaveOrchestratorProvider`
/// efface la sauvegarde de run a la mort du heros, et le volume ne doit pas
/// mourir avec le personnage.
///
/// Asymetrie assumee avec `SaveService` : un JSON illisible ou une version
/// de schema inconnue retombe **silencieusement** sur les defauts. Perdre un
/// reglage de volume ne justifie pas un ecran d'erreur.
class SettingsService {
  static const String _settingsKey = 'settings_v1';
  static const int _schemaVersion = 1;
  static const String _journalRecordingKey = 'journal_recording_v1';
  static const String _flashesKey = 'flashes_v1';

  static Future<void> save(AudioSettings settings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = {
        'schemaVersion': _schemaVersion,
        ...settings.toJson(),
      };
      await prefs.setString(_settingsKey, jsonEncode(payload));
    } catch (e) {
      // Meme asymetrie que `load` : perdre un reglage de volume ne doit pas
      // remonter en incident. Trace en debug pour rester diagnosticable.
      debugPrint('[settings] echec de l ecriture des reglages : $e');
    }
  }

  static Future<AudioSettings> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_settingsKey);
      if (raw == null) return const AudioSettings();

      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return const AudioSettings();
      if (decoded['schemaVersion'] != _schemaVersion) return const AudioSettings();

      return AudioSettings.fromJson(decoded);
    } catch (_) {
      return const AudioSettings();
    }
  }

  /// Lit l'interrupteur d'enregistrement du journal de run. Absent, illisible
  /// ou en erreur : active (c'est le defaut voulu chez les testeurs).
  static Future<bool> loadJournalRecording() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final value = prefs.get(_journalRecordingKey);
      return value is bool ? value : true;
    } catch (_) {
      return true;
    }
  }

  static Future<void> saveJournalRecording(bool enabled) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_journalRecordingKey, enabled);
    } catch (e) {
      debugPrint('[settings] echec de l ecriture de l interrupteur du journal : $e');
    }
  }

  /// Lit le reglage des flashs (biomes, vague 6, M139), garde par son nom.
  /// Absent, inconnu ou en erreur : normaux.
  static Future<FlashSetting> loadFlashes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final value = prefs.get(_flashesKey);
      return FlashSetting.values.where((s) => s.name == value).firstOrNull ??
          FlashSetting.normal;
    } catch (_) {
      return FlashSetting.normal;
    }
  }

  static Future<void> saveFlashes(FlashSetting setting) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_flashesKey, setting.name);
    } catch (e) {
      debugPrint('[settings] echec de l ecriture du reglage des flashs : $e');
    }
  }
}
