import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/finale_script.dart';
import 'package:roguelike_card_game/game/systems/speech_clock.dart';
import 'package:roguelike_card_game/models/data/enemy_dialogues.dart';

/// Le déroulé des deux scènes de la finale (biomes, vague 6, W34) et l'horloge
/// de ses dialogues (W35).
void main() {
  group('le deroule', () {
    late List<String> played;
    late bool onScreen;
    late Map<String, Completer<void>> held;
    late FinaleScript script;

    /// Un pas du plateau, qui attend si le test le retient.
    Future<void> step(String name) {
      played.add(name);
      return held[name]?.future ?? Future.value();
    }

    setUp(() {
      played = [];
      held = {};
      onScreen = true;
      script = FinaleScript(
        boardReady: () => step('plateau'),
        speak: (situation) => step(situation.name),
        transform: () => step('transformation'),
        handOver: () => played.add('main'),
        bossDown: () => step('chute'),
        depart: () => step('poussiere'),
        openScores: () => played.add('scores'),
        isOnScreen: () => onScreen,
      );
    });

    test('« Passer » saute le dialogue et jamais la transformation', () async {
      final clock = SpeechClock(const ['Un.', 'Deux.']);
      held['firstFight'] = Completer<void>();
      held['transformation'] = Completer<void>();
      unawaited(script.open(DialogueSituation.firstFight));
      await pumpEventQueue();
      expect(played, ['plateau', 'firstFight']);

      clock.skip();
      expect(clock.isOver, isTrue);
      held['firstFight']!.complete();
      await pumpEventQueue();
      expect(played, ['plateau', 'firstFight', 'transformation']);

      held['transformation']!.complete();
      await pumpEventQueue();
      expect(played.last, 'main');
    });

    test('la fin ouvre les scores une seule fois, la poussiere partie',
        () async {
      held['poussiere'] = Completer<void>();
      unawaited(script.end());
      unawaited(script.end());
      await pumpEventQueue();
      expect(played, ['chute', 'defeated', 'poussiere']);

      held['poussiere']!.complete();
      await pumpEventQueue();
      await script.end();
      expect(played, ['chute', 'defeated', 'poussiere', 'scores']);
    });

    test('l ecran quitte, plus rien ne se joue', () async {
      for (final name in ['plateau', 'firstFight', 'transformation']) {
        played.clear();
        onScreen = true;
        held = {name: Completer<void>()};
        unawaited(script.open(DialogueSituation.firstFight));
        await pumpEventQueue();
        onScreen = false;
        held[name]!.complete();
        await pumpEventQueue();
        expect(played.last, name);
      }
    });

    test('l ecran quitte pendant la poussiere n ouvre pas les scores',
        () async {
      held['poussiere'] = Completer<void>();
      unawaited(script.end());
      await pumpEventQueue();
      onScreen = false;
      held['poussiere']!.complete();
      await pumpEventQueue();
      expect(played, isNot(contains('scores')));
    });
  });

  group('l horloge des mots', () {
    const long = 60000.0;

    test('un appui finit la phrase, le suivant passe a la prochaine', () {
      final clock = SpeechClock(const ['Un.', 'Deux.']);
      expect(clock.shown, 0);
      clock.tap();
      expect((clock.line, clock.isWhole), (0, true));
      clock.tap();
      expect((clock.line, clock.isWhole), (1, false));
      clock
        ..tap()
        ..tap();
      expect(clock.isOver, isTrue);
    });

    test('une phrase ecrite attend le joueur', () {
      final clock = SpeechClock(const ['Un.', 'Deux.'])..advance(long);
      expect((clock.line, clock.isWhole, clock.isOver), (0, true, false));
    });

    test('l espace ne coute rien, la ponctuation retient', () {
      int time(String line) {
        final clock = SpeechClock([line]);
        var ms = 0;
        while (!clock.isWhole) {
          clock.advance(1);
          ms++;
        }
        return ms;
      }

      expect(time('a b'), time('ab'));
      expect(time('a.b'), greaterThan(time('acb')));
      expect(time('a…b'), greaterThan(time('a.b')));
    });

    test('la derniere phrase coupee part avant sa derniere lettre, une fois',
        () {
      final clock = SpeechClock(const ['Un.', 'Umb…'], isCutShort: true)
        ..tap()
        ..tap();
      while (!clock.isOver) {
        clock.advance(1);
      }
      expect((clock.line, clock.shown), (1, 3));
      clock
        ..tap()
        ..skip()
        ..advance(long);
      expect((clock.line, clock.shown), (1, 4));
    });

    test('un appui pendant le nom le finit, et il part', () {
      final clock = SpeechClock(const ['Umb…'], isCutShort: true)..tap();
      expect((clock.isWhole, clock.isOver), (true, true));
    });

    test('« Passer » la fin en garde la derniere phrase', () {
      final clock = SpeechClock(const ['Un.', 'Umb…'], isCutShort: true)..skip();
      expect((clock.line, clock.isWhole, clock.isOver), (1, true, true));
    });

    test('sans lettre a lettre, chaque phrase est entiere et attend un appui',
        () {
      final clock =
          SpeechClock(const ['Un.', 'Umb…'], isCutShort: true, isTyped: false)
            ..advance(long);
      expect((clock.isWhole, clock.isOver), (true, false));
      clock.tap();
      expect((clock.line, clock.isWhole, clock.isOver), (1, true, false));
      clock.tap();
      expect(clock.isOver, isTrue);
    });
  });
}
