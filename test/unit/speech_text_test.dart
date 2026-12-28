import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/ui/widgets/speech/speech_text.dart';

/// La mise en lignes des mots d'un boss (biomes, vague 6, W35).
void main() {
  test('la ponctuation haute reste avec son mot', () {
    expect(SpeechText.arranged('Pourquoi ? Non !'),
        'Pourquoi\u00a0? Non\u00a0!');
  });

  test('deux phrases courtes prennent chacune leur ligne', () {
    expect(SpeechText.arranged('Mon nom. Le voici.'), 'Mon nom.\nLe voici.');
    expect(SpeechText.arranged('Non… Pas toi.'), 'Non…\nPas toi.');
  });

  test('une phrase longue, ou une troisieme, laisse les lignes se faire', () {
    final long = 'Non. ${'a' * 41}';
    expect(SpeechText.arranged(long), long);
    expect(SpeechText.arranged('Un. Deux. Trois.'), 'Un. Deux. Trois.');
  });
}
