import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/victory_hold.dart';

/// L'attente de la récompense derrière le cri d'un ennemi qui tombe en pièces
/// (biomes, vague 2, C47). Un verrou : chaque sortie l'ouvre une fois, ou jamais
/// si l'écran est quitté (P2). `testWidgets` n'apporte que son horloge.
void main() {
  const delay = Duration(milliseconds: 500);
  const justBefore = Duration(milliseconds: 499);
  const last = Duration(milliseconds: 1);
  const long = Duration(minutes: 5);

  late int opened;
  late bool cardInFlight;
  late bool onScreen;
  late VictoryHold hold;

  setUp(() {
    opened = 0;
    cardInFlight = false;
    onScreen = true;
    hold = VictoryHold(
      delay: delay,
      isCardInFlight: () => cardInFlight,
      isOnScreen: () => onScreen,
      onOpen: () => opened++,
    );
  });

  /// Rien avant la fin du délai, une ouverture à sa fin, jamais deux.
  Future<void> opensOnceAfterDelay(WidgetTester tester) async {
    await tester.pump(justBefore);
    expect(opened, 0);
    await tester.pump(last);
    expect(opened, 1);
    hold
      ..cardLanded()
      ..won();
    await tester.pump(long);
    expect(opened, 1);
  }

  testWidgets('chaque sortie, une fois : la carte finie, puis le delai',
      (tester) async {
    // L'état gagne avant que le jeu ne se sache en vol, dans le même appel.
    hold.won();
    cardInFlight = true;
    await tester.pump(long);
    expect(opened, 0);
    cardInFlight = false;
    hold.cardLanded();
    await opensOnceAfterDelay(tester);
  });

  testWidgets('chaque sortie, une fois : aucune carte en vol, le delai seul',
      (tester) async {
    hold.won();
    await opensOnceAfterDelay(tester);
  });

  testWidgets('chaque sortie, une fois : la carte finit avant que l attente '
      'ne la cherche', (tester) async {
    hold
      ..won()
      ..cardLanded();
    await opensOnceAfterDelay(tester);
  });

  testWidgets('chaque sortie, une fois : la victoire dite deux fois',
      (tester) async {
    hold
      ..won()
      ..won();
    await tester.pump(const Duration(milliseconds: 200));
    hold.won();
    await tester.pump(const Duration(milliseconds: 299));
    expect(opened, 0);
    await tester.pump(last);
    expect(opened, 1);
    await tester.pump(long);
    expect(opened, 1);
  });

  testWidgets('une carte finie sans victoire n ouvre rien', (tester) async {
    hold.cardLanded();
    await tester.pump(long);
    expect(opened, 0);
    hold.won();
    await opensOnceAfterDelay(tester);
  });

  group('l ecran quitte n ouvre rien', () {
    testWidgets('avant la fin de la carte', (tester) async {
      cardInFlight = true;
      hold.won();
      await tester.pump(delay);
      hold
        ..cancel()
        ..cardLanded();
      await tester.pump(long);
      expect(opened, 0);
    });

    testWidgets('des la victoire', (tester) async {
      hold
        ..won()
        ..cancel();
      await tester.pump(long);
      expect(opened, 0);
    });

    testWidgets('pendant le delai', (tester) async {
      hold.won();
      await tester.pump(justBefore);
      hold.cancel();
      await tester.pump(long);
      hold
        ..won()
        ..cardLanded();
      await tester.pump(long);
      expect(opened, 0);
    });

    testWidgets('en train de partir, pas encore demonte', (tester) async {
      hold.won();
      await tester.pump(justBefore);
      onScreen = false;
      await tester.pump(long);
      expect(opened, 0);
    });
  });
}
