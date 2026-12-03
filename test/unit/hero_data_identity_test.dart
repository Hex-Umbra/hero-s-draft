import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';

void main() {
  Map<String, dynamic> base() => {
        'id': 'gambler',
        'name_fr': 'Le Parieur',
        'name_en': 'Gambler',
        'description_fr': 'Manipule les probabilites.',
        'description_en': 'Plays the odds.',
        'classCard': 'assets/data/classes/gambler/gambler.png',
        'combatSprite': 'assets/data/classes/gambler/combat.png',
        'combatShadow': 'assets/data/classes/gambler/combat_shadow.png',
        'maxHp': 100,
        'maxMana': 3,
        'mightTargets': ['attack'],
      };

  test('classCard est lu, et iconPath vaut null quand il est absent', () {
    final hero = HeroData.fromJson(base());
    expect(hero.classCard, 'assets/data/classes/gambler/gambler.png');
    expect(hero.iconPath, isNull);
  });

  test('combatSprite et combatShadow sont lus', () {
    final hero = HeroData.fromJson(base());
    expect(hero.combatSprite, 'assets/data/classes/gambler/combat.png');
    expect(hero.combatShadow, 'assets/data/classes/gambler/combat_shadow.png');
    expect(
      const HeroData(id: 'x', classCard: '', maxHp: 1, maxMana: 1).combatSprite,
      '',
    );
  });

  test('un champ de combat absent fait echouer la lecture, nomme', () {
    for (final key in const ['combatSprite', 'combatShadow']) {
      expect(
        () => HeroData.fromJson(base()..remove(key)),
        throwsA(isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains(key),
        )),
        reason: key,
      );
      expect(
        () => HeroData.fromJson(base()..[key] = 3),
        throwsA(isA<FormatException>()),
        reason: '$key non chaine',
      );
    }
  });

  test('deux chemins d image egaux sont refuses (A30)', () {
    expect(
      () => HeroData.fromJson(
        base()..['classCard'] = 'assets/data/classes/gambler/combat.png',
      ),
      throwsA(isA<FormatException>().having(
        (e) => e.message,
        'message',
        allOf(contains('classCard'), contains('combatSprite')),
      )),
    );
    expect(
      () => HeroData.fromJson(
        base()
          ..['iconPath'] = 'assets/data/classes/gambler/combat_shadow.png',
      ),
      throwsA(isA<FormatException>().having(
        (e) => e.message,
        'message',
        allOf(contains('iconPath'), contains('combatShadow')),
      )),
    );
  });

  test('portraitSprite est optionnel, et menuSprite retombe sur combatSprite',
      () {
    final without = HeroData.fromJson(base());
    expect(without.portraitSprite, isNull);
    expect(without.menuSprite, 'assets/data/classes/gambler/combat.png');

    final withPortrait = HeroData.fromJson(
      base()..['portraitSprite'] = 'assets/data/classes/gambler/portrait.png',
    );
    expect(withPortrait.portraitSprite,
        'assets/data/classes/gambler/portrait.png');
    expect(withPortrait.menuSprite, 'assets/data/classes/gambler/portrait.png');
    expect(withPortrait.combatSprite, 'assets/data/classes/gambler/combat.png');
  });

  test('portraitSprite ne partage pas le fichier du sprite de combat (A30)', () {
    expect(
      () => HeroData.fromJson(
        base()..['portraitSprite'] = 'assets/data/classes/gambler/combat.png',
      ),
      throwsA(isA<FormatException>().having(
        (e) => e.message,
        'message',
        allOf(contains('combatSprite'), contains('portraitSprite')),
      )),
    );
  });

  test('iconPath est lu quand il est present', () {
    final hero = HeroData.fromJson(
      base()..['iconPath'] = 'assets/data/classes/gambler/icon.png',
    );
    expect(hero.iconPath, 'assets/data/classes/gambler/icon.png');
  });

  test('themeColor decode #RRGGBB en ARGB opaque', () {
    final hero = HeroData.fromJson(base()..['themeColor'] = '#B71C1C');
    expect(hero.themeColor, 0xFFB71C1C);
  });

  // Une couleur fausse ne doit pas faire echouer le chargement du jeu entier :
  // `fromJson` est une couche de compatibilite, pas un validateur. C'est
  // l'editeur qui refuse d'ecrire une couleur malformee, pas le chargeur qui
  // refuse de demarrer.
  test('une themeColor malformee vaut null plutot que de lever', () {
    for (final bad in const ['B71C1C', '#XYZ', '#B71C1', '', '#B71C1CFF']) {
      expect(
        HeroData.fromJson(base()..['themeColor'] = bad).themeColor,
        isNull,
        reason: 'valeur refusee : "$bad"',
      );
    }
  });
}
