import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/final_boss_memory.dart';

/// Persistance de la mémoire du boss final (biomes, vague 6, W30), sous une clé
/// à elle : elle ne meurt pas avec la run. Absente, illisible ou d'un autre
/// schéma, elle est vide, sans erreur, comme un réglage de `SettingsService`.
abstract final class FinalBossMemoryService {
  static const String _key = 'final_boss_memory_v1';

  static Future<FinalBossMemory> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null) return const FinalBossMemory();
      return FinalBossMemory.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const FinalBossMemory();
    }
  }

  static Future<void> save(FinalBossMemory memory) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode(memory.toJson()));
    } catch (e) {
      debugPrint('[boss final] echec de l ecriture de la memoire : $e');
    }
  }
}
