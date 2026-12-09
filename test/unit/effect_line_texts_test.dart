import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/services/effect_line_texts.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import 'package:roguelike_card_game/models/signature_instance.dart';

import 'shipped_data.dart';

/// La seule écriture des lignes de la liste de l'appui long (spec A41, §6.1).
void main() {
  final fr = lookupAppLocalizations(const Locale('fr'));
  final en = lookupAppLocalizations(const Locale('en'));
  final charges = shippedChargeCatalog();

  EffectLine line(String kind, [int? value, int? duration]) =>
      (kind: kind, value: value, duration: duration, hits: 1);

  test('hors des treize sortes, aucune phrase', () {
    for (final l10n in [fr, en]) {
      for (final kind in ['status:poison']) {
        expect(EffectLineTexts.phrase(l10n, line(kind, 2, 2), charges), isNull,
            reason: kind);
      }
    }
  });
}
