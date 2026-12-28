import 'dart:io';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/services/effect_line_texts.dart';
import 'package:roguelike_card_game/game/services/effect_resolver.dart';
import 'package:roguelike_card_game/game/components/widgets/card_text_renderer.dart';
import 'package:roguelike_card_game/game/services/effects/effect_strategy.dart';
import 'package:roguelike_card_game/game/systems/board_unit.dart';
import 'package:roguelike_card_game/game/systems/passive_availability.dart';
import 'package:roguelike_card_game/game/systems/passives/passive_strategies.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/card_delta.dart';
import 'package:roguelike_card_game/models/data/effect_kind.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/enemy_look.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';
import 'package:roguelike_card_game/models/data/signature_evolution_data.dart';
import 'package:roguelike_card_game/models/signature_instance.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';
import 'package:roguelike_card_game/ui/widgets/effect_style.dart';
import 'package:roguelike_card_game/ui/widgets/forge/rune_style.dart';
import 'package:roguelike_card_game/ui/widgets/ui_card/ui_card_helpers.dart';

/// Le type d'effet qu'un delta nomme, s'il en nomme un.
String? _effectOf(CardDelta delta) => switch (delta) {
      PercentBonusDelta(:final effect) => effect,
      AddEffectDelta(:final effect) => effect,
      FlatBonusDelta(:final effect) => effect,
      RemoveExhaustDelta() => null,
      ReduceCostDelta() => null,
      CritBonusDelta() => null,
      AddExhaustDelta() => null,
      ArmorPierceDelta() => null,
      LifestealPercentDelta() => null,
      SplashPercentDelta() => null,
      EchoChanceDelta() => null,
      RefundHpCostDelta() => null,
    };

/// Les sortes qu'une évolution vise (A39), lues sur ses deltas et sa cible.
List<String> _kindsOf(SignatureEvolutionData e) => [
      for (final delta in e.deltas)
        switch (delta) {
          FlatBonusDelta(:final effect, :final statusId) ||
          AddEffectDelta(:final effect, :final statusId) =>
            effect == 'apply_status' ? 'status:$statusId' : effect,
          CritBonusDelta() => EffectKind.crit,
          _ => null,
        },
      if (e.target != null) EffectKind.allEnemies,
    ].nonNulls.toList();

/// Sans ce fichier, le probleme §2.2 de la spec n est pas resolu : un dossier
/// de classe incomplet serait aussi silencieux qu une entree manquante l etait
/// quand la classe vivait eclatee dans quatre fichiers.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late GameDataRegistry registry;

  // `setUpAll` : `GameDataRegistry` ecrit un singleton statique dans son
  // constructeur, donc un seul registre par fichier de test.
  setUpAll(() async {
    registry = await loadGameDataRegistry(rootBundle);
  });

  // Un statut se pose soit par `createStatus`, soit par la pose d'une charge
  // du catalogue (spec P-53, A4).
  bool isMade(String statusId) =>
      EffectResolver.createStatus(statusId, 1, 1) != null ||
      registry.charges.isCharge(statusId);

  // Garde de tete de fichier : sans elle, les tests suivants
  // bouclent sur `registry.heroes` et `registry.enemies` et passeraient a
  // vide si le bundle perdait la totalite de assets/data/classes/*/ ou
  // assets/data/enemies/*/ — une boucle for sur une liste vide ne produit
  // aucun coupable, donc `expect(offenders, isEmpty)` serait trivialement
  // vrai plus bas. Un fichier de garde doit se suffire a lui-meme : il ne
  // doit pas dependre de real_bundle_load_test.dart (qui verifie
  // hasLength(3) et hasLength(4)) pour detecter une perte totale.
  test('le registre contient au moins un heros et un ennemi', () {
    expect(registry.heroes, isNotEmpty);
    expect(registry.enemies, isNotEmpty);
  });

  test('chaque effectType de passif a sa strategie', () {
    final offenders = [
      for (final passive in registry.passives)
        if (!PassiveStrategies.byEffectType.containsKey(passive.effectType))
          '${passive.id} → effectType "${passive.effectType}" sans stratégie',
    ];

    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  // Un type d'effet que nomme une rune et qu'aucune stratégie ne résout ne
  // ferait rien en jeu (spec P-43 E1, A13).
  test('chaque type d effet que nomme une rune a sa strategie', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final strategies = container.read(effectRegistryProvider);

    final offenders = [
      for (final rune in registry.forgeUpgrades)
        for (final type in {
          ...?rune.eligibleEffects,
          ...rune.excludesEffects,
          for (final delta in rune.deltas) ?_effectOf(delta),
        })
          // `status:<id>` n'est pas un type d'effet : il se valide comme les
          // `feeds`, par la fabrique de statuts.
          if (type.startsWith('status:')
              ? EffectResolver.createStatus(type.substring(7), 1, 1) == null
              : strategies.get(type) == null)
            '${rune.id} → type d effet "$type" sans stratégie',
    ];

    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  // Un nom que les tables ne connaissent pas retomberait en silence sur du
  // gris et une icone d'aide (spec P-43 E2, A19).
  test('chaque icone et chaque couleur de rune livree est connue des tables',
      () {
    final offenders = [
      for (final rune in registry.forgeUpgrades) ...[
        if (!runeIcons.containsKey(rune.icon)) '${rune.id} → icone "${rune.icon}"',
        if (!runeColors.containsKey(rune.color))
          '${rune.id} → couleur "${rune.color}"',
      ],
    ];

    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  // Les icones d effet (spec §3.7, A35, A39) : un nom que les tables ne
  // connaissent pas retomberait en silence sur du gris et une icone d aide.
  test(
      'chaque icone et chaque couleur d evolution livree, d effect_icons.json '
      'et de chaque passif est connue d effectIcons et effectColors', () {
    final entries = [
      for (final k in registry.effectIcons.kinds) (k, registry.effectIcons.entryOf(k)!),
    ];
    final offenders = [
      for (final p in registry.passives)
        if (!effectIcons.containsKey(p.icon)) '${p.id} → icone "${p.icon}"',
      for (final s in registry.signatures)
        for (final e in s.evolutions) ...[
          if (!effectIcons.containsKey(e.icon)) '${s.id}/${e.id} → icone "${e.icon}"',
          if (!effectColors.containsKey(e.color))
            '${s.id}/${e.id} → couleur "${e.color}"',
        ],
      for (final (kind, entry) in entries) ...[
        if (!effectIcons.containsKey(entry.icon)) '$kind → icone "${entry.icon}"',
        if (!effectColors.containsKey(entry.color))
          '$kind → couleur "${entry.color}"',
      ],
    ];

    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test(
      'chaque entree d effectIcons et d effectColors sert au moins une '
      'evolution, une sorte ou un passif', () {
    final entries = [
      for (final k in registry.effectIcons.kinds) registry.effectIcons.entryOf(k)!,
    ];
    final usedIcons = {
      ...registry.passives.map((p) => p.icon),
      for (final s in registry.signatures) ...s.evolutions.map((e) => e.icon),
      ...entries.map((e) => e.icon),
    };
    final usedColors = {
      for (final s in registry.signatures) ...s.evolutions.map((e) => e.color),
      ...entries.map((e) => e.color),
    };

    final offenders = [
      for (final name in effectIcons.keys)
        if (!usedIcons.contains(name)) 'effectIcons → "$name" ne sert a rien',
      for (final name in effectColors.keys)
        if (!usedColors.contains(name)) 'effectColors → "$name" ne sert a rien',
    ];

    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test(
      'deux evolutions d une meme signature de meme icone ne sont jamais deux '
      'mineures ni deux majeures (A37)', () {
    final offenders = [
      for (final s in registry.signatures)
        for (final tier in EvolutionTier.values)
          for (final icon in {
            for (final e in s.evolutions.where((e) => e.tier == tier)) e.icon,
          })
            if (s.evolutions.where((e) => e.tier == tier && e.icon == icon).length >
                1)
              '${s.id} → deux ${tier.name} d icone "$icon"',
    ];

    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test(
      'chaque sorte que produit une signature livree ou une evolution de son '
      'pool figure au document ; chaque status:<id> du document est cree par '
      'createStatus ou est une charge du catalogue', () {
    final documented = registry.effectIcons.kinds.toSet();
    final offenders = [
      for (final s in registry.signatures)
        for (final line in SignatureInstance(
          s,
          evolutions: [for (final e in s.evolutions) '${e.id}:1'],
        ).effectLines())
          if (!documented.contains(line.kind)) '${s.id} → sorte "${line.kind}"',
      for (final kind in documented)
        if (kind.startsWith('status:') && !isMade(kind.substring(7)))
          '$kind → ni createStatus ni le catalogue ne creent rien',
    ];

    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  // Une sorte sans phrase montrerait son icone seule dans la liste de
  // l appui long (A41).
  test(
      'chaque sorte que produit une signature livree ou une evolution de son '
      'pool a sa phrase (A41)', () {
    final fr = lookupAppLocalizations(const Locale('fr'));
    final en = lookupAppLocalizations(const Locale('en'));
    final offenders = [
      for (final s in registry.signatures)
        for (final line in SignatureInstance(
          s,
          evolutions: [for (final e in s.evolutions) '${e.id}:1'],
        ).effectLines())
          for (final l10n in [fr, en])
            if (EffectLineTexts.phrase(l10n, line, registry.charges) == null)
              '${s.id} → sorte "${line.kind}" sans phrase (${l10n.localeName})',
    ];

    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test(
      'une evolution sans cooldown qui vise une seule sorte porte son icon et '
      'sa color (A39)', () {
    final checkedIds = <String>[];
    final offenders = <String>[];
    for (final s in registry.signatures) {
      for (final e in s.evolutions) {
        final kinds = _kindsOf(e);
        if (e.cooldown != 0 || kinds.length != 1) continue;
        checkedIds.add(e.id);
        final entry = registry.effectIcons.entryOf(kinds.single);
        if (entry == null) {
          offenders.add('${s.id}/${e.id} → sorte "${kinds.single}" absente');
        } else if (entry.icon != e.icon || entry.color != e.color) {
          offenders.add('${s.id}/${e.id} → ${e.icon}/${e.color} au lieu de '
              '${entry.icon}/${entry.color}');
        }
      }
    }

    expect(offenders, isEmpty, reason: offenders.join('\n'));
    expect(checkedIds, hasLength(32));
    expect(checkedIds, containsAll(['zeal', 'sentence']));
  });

  test(
      'chaque effet qu ajoute une evolution a sa strategie, et chaque statut '
      'qu elle pose est cree par createStatus ou est une charge du catalogue', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final strategies = container.read(effectRegistryProvider);

    final offenders = <String>[];
    for (final s in registry.signatures) {
      for (final e in s.evolutions) {
        for (final delta in e.deltas) {
          final (effect, statusId) = switch (delta) {
            AddEffectDelta(:final effect, :final statusId) => (effect, statusId),
            FlatBonusDelta(:final effect, :final statusId) => (effect, statusId),
            _ => (null, null),
          };
          if (effect == null) continue;
          if (strategies.get(effect) == null) {
            offenders.add('${s.id}/${e.id} → effet "$effect" sans strategie');
          }
          if (statusId != null && !isMade(statusId)) {
            offenders.add('${s.id}/${e.id} → statut "$statusId" non fabrique');
          }
        }
      }
    }

    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  // P-6 (a) : la table du document est alignee sur les faces des cartes.
  test(
      'les faces des cartes et le document donnent la meme icone et la meme '
      'couleur a chaque sorte commune', () {
    final effects = [
      for (final type in ['damage', 'armor', 'heal', 'gain_mana', 'draw'])
        CardEffect(type: type, value: 1),
      for (final id in [
        'might',
        'might_regen',
        'mana_regen',
        'hp_regen',
        'armor_regen',
        'poison',
        'weakness',
        'vulnerable',
        'burn',
        'freeze',
        'shock',
      ])
        CardEffect(type: 'apply_status', value: 1, statusId: id, duration: 1),
    ];

    final offenders = <String>[];
    for (final effect in effects) {
      final kind = EffectKind.of(effect);
      final table = effectVisualsOf(registry.effectIcons, kind);
      final cardFace = getEffectVisuals(effect);
      final flameFace = CardTextRenderer.getEffectVisuals(effect);
      if (cardFace.icon != table.icon || cardFace.color != table.color) {
        offenders.add('$kind → la face de carte differe du document');
      }
      if (flameFace.icon != table.icon || flameFace.color != table.color) {
        offenders.add('$kind → la face Flame differe du document');
      }
    }

    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test('chaque id d excludesRunes designe une rune livree', () {
    final known = registry.forgeUpgrades.map((r) => r.id).toSet();
    final offenders = [
      for (final rune in registry.forgeUpgrades)
        for (final id in rune.excludesRunes)
          if (!known.contains(id)) '${rune.id} → excludesRunes "$id" introuvable',
    ];

    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test(
      'chaque statut que pose une rune est cree par createStatus ou est une '
      'charge du catalogue', () {
    final statuses = {
      for (final rune in registry.forgeUpgrades)
        for (final delta in rune.deltas)
          if (delta case AddEffectDelta(:final statusId?)) statusId,
    };
    expect(statuses, isNotEmpty, reason: 'aucune rune ne pose de statut');

    final offenders = [
      for (final statusId in statuses)
        if (!isMade(statusId))
          'statut "$statusId" que ni createStatus ni le catalogue ne creent',
    ];

    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test(
      'chaque charge du catalogue a son entree status:<id> dans '
      'effect_icons.json', () {
    final offenders = [
      for (final charge in registry.charges.all)
        if (registry.effectIcons.entryOf('status:${charge.id}') == null)
          charge.id,
    ];

    expect(registry.charges.isEmpty, isFalse);
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test('chaque status:<id> de feeds est fabrique par createStatus', () {
    final offenders = [
      for (final passive in registry.passives)
        for (final entry in passive.feeds)
          if (entry.startsWith('status:') &&
              EffectResolver.createStatus(entry.substring(7), 1, 1) == null)
            '${passive.id} → "$entry" que createStatus ne fabrique pas',
    ];

    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test('toute classe declaree par un passif existe', () {
    final known = registry.heroes.map((h) => h.id).toSet();
    final offenders = <String>[];

    for (final passive in registry.passives) {
      for (final heroId in passive.classes ?? const <String>[]) {
        if (!known.contains(heroId)) {
          offenders.add('${passive.id} → classe "$heroId" introuvable');
        }
      }
    }

    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  // Une classe sans passif disponible démarrerait sa run sans passif : le jeu
  // le permet (`passive_absent_test`), mais aucune classe livrée n'est dans ce
  // cas (spec P-49, §4.2).
  test('chaque classe a au moins un passif disponible', () {
    final offenders = [
      for (final hero in registry.heroes)
        if (availablePassivesFor(hero, registry).isEmpty) hero.id,
    ];

    expect(
      offenders,
      isEmpty,
      reason: 'classes sans passif : ${offenders.join(', ')}',
    );
  });

  test(
      'chaque passif livre est disponible pour sa classe : aucun passif '
      'masque', () {
    final offenders = <String>[];
    for (final hero in registry.heroes) {
      final available =
          availablePassivesFor(hero, registry).map((p) => p.id).toSet();
      for (final passive in registry.passives) {
        if (!(passive.classes?.contains(hero.id) ?? true)) continue;
        if (!available.contains(passive.id)) {
          offenders.add('${hero.id} → ${passive.id}');
        }
      }
      expect(available, hasLength(3), reason: hero.id);
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  // O5 (spec P-42 T1 et P-44 lot 1, §4.8) : la disponibilité se lit sur le
  // registre. Aucun passif n'est nommé : la tranche qui livre un lot n'a
  // rien à réécrire ici.
  test('un passif est disponible pour sa classe si et seulement si il a un lot',
      () {
    final withLot = registry.cards.map((c) => c.passive).nonNulls.toSet();
    final offenders = <String>[];
    for (final hero in registry.heroes) {
      final available =
          availablePassivesFor(hero, registry).map((p) => p.id).toSet();
      for (final passive in registry.passives) {
        if (!(passive.classes?.contains(hero.id) ?? true)) continue;
        if (available.contains(passive.id) != withLot.contains(passive.id)) {
          offenders.add('${hero.id} → ${passive.id}');
        }
      }
    }
    expect(withLot, isNotEmpty);
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  // Le nom du dossier est l'id du passif (spec §3.2) : un dossier mal nommé
  // ouvrirait un passif qui n'existe pas, et n'en ouvrirait aucun.
  test('chaque dossier de cards/ est l id d un passif', () {
    final passiveIds = registry.passives.map((p) => p.id).toSet();
    final folders = [
      for (final entity in Directory('assets/data/cards').listSync())
        if (entity is Directory)
          entity.uri.pathSegments.where((s) => s.isNotEmpty).last,
    ];
    expect(folders, isNotEmpty);
    expect(folders.where((f) => !passiveIds.contains(f)), isEmpty);
  });

  test('chaque id de skills est une signature de sa classe, rangee sous elle',
      () {
    final offenders = <String>[];

    for (final hero in registry.heroes) {
      for (final skillId in hero.skills) {
        final matches = registry.signatures.where((s) => s.id == skillId);
        if (matches.isEmpty) {
          offenders.add('${hero.id} → signature "$skillId" introuvable');
          continue;
        }
        final signature = matches.single;
        if (signature.heroClass != hero.id) {
          offenders.add(
            '${hero.id} → signature "$skillId" rangee sous '
            '"${signature.heroClass}"',
          );
        }
        if (!File('assets/data/classes/${hero.id}/skills/$skillId.json')
            .existsSync()) {
          offenders.add(
            '${hero.id} → signature "$skillId" absente du dossier skills',
          );
        }
      }
    }

    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  // Une signature n entre jamais dans le deck (spec P-43 E4, §3.1) : un id
  // partage avec une carte laisserait un pool, un `masterDeck` ou une source
  // de statut `card:<id>` designer l une pour l autre.
  test('aucun id de signature n est un id de carte', () {
    expect(registry.signatures, isNotEmpty);

    final signatureIds = registry.signatures.map((s) => s.id).toSet();
    final cardIds = registry.cards.map((c) => c.id).toSet();

    expect(signatureIds.intersection(cardIds), isEmpty);
  });

  test('_enemyImages : l allure par classe a ses images, sans celles de la '
      'racine', () {
    EnemyLook look(String heroClass) => EnemyLook(
          spritePath: '$heroClass.png',
          shadowPath: '${heroClass}_ombre.png',
          headPath: '${heroClass}_tete.png',
        );
    expect(
      _enemyImages(EnemyData(
        id: 't',
        maxHp: 1,
        baseDamage: 1,
        spritePath: '',
        byHeroClass: {'a': look('a'), 'b': look('b')},
        vortexPath: 'v.png',
      )),
      [
        for (final c in const ['a', 'b']) ...[
          ('byHeroClass.$c.spritePath', '$c.png', 'sprite_$c.png'),
          ('byHeroClass.$c.shadowPath', '${c}_ombre.png',
              'sprite_${c}_shadow.png'),
          ('byHeroClass.$c.headPath', '${c}_tete.png', 'head_$c.png'),
        ],
        ('vortexPath', 'v.png', 'vortex.png'),
      ],
    );
  });

  test('chaque dossier de classe et d ennemi porte son image', () {
    final offenders = <String>[];

    for (final hero in registry.heroes) {
      final expected = 'assets/data/classes/${hero.id}/${hero.id}.png';
      if (hero.classCard != expected) {
        offenders.add('${hero.id} → classCard vaut "${hero.classCard}"');
      }
      if (!File(expected).existsSync()) {
        offenders.add('${hero.id} → $expected manquant');
      }
      final combat = {
        'combatSprite': (hero.combatSprite, 'combat.png'),
        'combatShadow': (hero.combatShadow, 'combat_shadow.png'),
      };
      for (final entry in combat.entries) {
        final (actual, file) = entry.value;
        final wanted = 'assets/data/classes/${hero.id}/$file';
        if (actual != wanted) {
          offenders.add('${hero.id} → ${entry.key} vaut "$actual"');
        }
        if (!File(wanted).existsSync()) {
          offenders.add('${hero.id} → $wanted manquant');
        }
      }
      final portrait = hero.portraitSprite;
      if (portrait != null) {
        final wanted = 'assets/data/classes/${hero.id}/portrait.png';
        if (portrait != wanted) {
          offenders.add('${hero.id} → portraitSprite vaut "$portrait"');
        }
        if (!File(wanted).existsSync()) {
          offenders.add('${hero.id} → $wanted manquant');
        }
      }
    }

    for (final enemy in registry.enemies) {
      for (final (key, actual, file) in _enemyImages(enemy)) {
        final expected = 'assets/data/enemies/${enemy.id}/$file';
        if (actual != expected) {
          offenders.add('${enemy.id} → $key vaut "$actual"');
        }
        if (!File(expected).existsSync()) {
          offenders.add('${enemy.id} → $expected manquant');
        }
      }
    }

    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test('chaque tourbillon est une seule ligne de poses carrees', () async {
    for (final enemy in registry.enemies) {
      final path = enemy.vortexPath;
      if (path == null) continue;
      final (width, height, _) = await _decode(path);
      expect(width % height, 0, reason: '${enemy.id} → $width x $height');
    }
  });

  // D12 : l'ombre est une image a part, et la creature ne descend jamais sous
  // son sol. Mesure : l'ombre occupe H - 17 a H - 9, la creature au plus H - 13.
  test('chaque heros : sprite de combat et ombre de meme taille, rien de la '
      'creature sous son sol', () async {
    final offenders = <String>[];
    for (final hero in registry.heroes) {
      offenders.addAll(
          await _spriteFaults(hero.id, hero.combatSprite, hero.combatShadow));
      final (w, h, shadow) = await _decode(hero.combatShadow);
      var lastShadowRow = -1;
      for (var y = 0; y < h; y++) {
        for (var x = 0; x < w; x++) {
          if (shadow.getUint8((y * w + x) * 4 + 3) != 0) lastShadowRow = y;
        }
      }
      if ((lastShadowRow + 1) - (h - 12) != heroShadowBelowFeet) {
        offenders.add('${hero.id} → l ombre finit a la rangee $lastShadowRow, '
            'heroShadowBelowFeet vaut $heroShadowBelowFeet');
      }
    }

    expect(registry.heroes, isNotEmpty);
    expect(offenders.take(20), isEmpty, reason: offenders.take(20).join('\n'));
  });

  test('chaque dossier skills contient exactement les signatures de sa classe',
      () {
    // Un dossier `skills/` qui porterait une signature orpheline — non listee
    // dans `skills` — serait chargee sans que rien ne le dise.
    for (final hero in registry.heroes) {
      final onDisk = Directory('assets/data/classes/${hero.id}/skills')
          .listSync()
          .whereType<File>()
          // Windows laisse trainer Thumbs.db/desktop.ini dans les dossiers
          // consultes par l explorateur ; ni l un ni l autre n est couvert
          // par .gitignore. Sans ce filtre, un fichier parasite local ferait
          // rougir ce test pour une raison etrangere a l integrite.
          .where((f) => f.path.endsWith('.json'))
          .map((f) => f.uri.pathSegments.last.replaceAll('.json', ''))
          .toSet();
      expect(onDisk, hero.skills.toSet(), reason: 'classe ${hero.id}');
    }
  });

  // A19 : une regle pour tous les ennemis, non pour deux ids. Le Corbeau vole,
  // donc sans ombre ; l'Araignee, remontee a `--pieds 136`, descend jusqu'a la
  // borne de `creature_grille.py` (MARGE - 1 = 11 pixels sous son sol).
  test('chaque ennemi : sprite et ombre de meme taille, la creature au plus 11 '
      'pixels sous son sol, une ombre vide admise', () async {
    final offenders = <String>[];
    // Ceux de ses phases aussi (bestiaire, vague 6, A12) : `metricsOf` mesure
    // le sprite éveillé comme celui de la racine.
    for (final enemy in registry.enemies) {
      for (final sprite in enemy.allSprites) {
        offenders.addAll(await _spriteFaults(
          enemy.id,
          sprite.spritePath,
          sprite.shadowPath,
          allowEmptyShadow: true,
          maxBelowFloor: 11,
          maxShadowAboveFloor: _shadowAboveFloor(sprite.spritePath),
        ));
      }
    }

    expect(registry.enemies, isNotEmpty);
    expect(offenders.take(20), isEmpty, reason: offenders.take(20).join('\n'));
  });

  // La regle stricte des heros et la taille du canevas (spec 4.8), appliquees
  // aux seuls sprites des tiers 2 a 5 ; les autres restent sous la regle
  // tolerante ci-dessus. Au tier 3 (bestiaire, vague 6, B4 et B11), la
  // Gargouille en porte deux, la pierre et l'eveillee, chacun avec son ombre ;
  // au tier 5, le Demon en porte trois, a genoux, debout et dechaine.
  test('les sprites des tiers 2 a 5 : la regle stricte, sans tolerance, et '
      'leur canevas (spec 4.8)', () async {
    const canvasByTier = <int, Map<String, (int, int)>>{
      2: {
        'archer/sprite': (168, 286),
        'chien_enfers/sprite': (223, 256),
        'fondeur/sprite': (216, 256),
        'golem_argile/sprite': (200, 286),
        'harpie/sprite': (184, 226),
        'loup_ombres/sprite': (103, 256),
        'oeil_errant/sprite': (200, 166),
        'pleureuse/sprite': (316, 226),
        'rat_alpha/sprite': (162, 196),
        'squelette/sprite': (183, 316),
        'tentacule/sprite': (143, 256),
        'voleur_cryptes/sprite': (217, 286),
        'zombie_enrage/sprite': (188, 286),
      },
      3: {
        'squelette_faucheuse/sprite': (224, 376),
        'necromancien_novice/sprite': (194, 316),
        'chevalier_dechu/sprite': (149, 346),
        'sorciere_marais/sprite': (227, 346),
        'ogre_bourrin/sprite': (265, 346),
        'gargouille_animee/sprite': (209, 316),
        'heaume_vide/sprite': (207, 346),
        'gargouille_animee/sprite_eveil': (222, 316),
        'orc/sprite': (318, 346),
        'tourmenteur/sprite': (232, 346),
        'stele_eveillee/sprite': (151, 286),
        'cultiste/sprite': (132, 316),
        'cultiste/sprite_revele': (252, 316),
        'murene_etoiles/sprite': (283, 226),
      },
      4: {
        'ange_dechu/sprite': (343, 376),
        'cornu/sprite': (289, 316),
        'elementaire_feu/sprite': (206, 346),
        'elementaire_givre/sprite': (247, 346),
        'elementaire_foudre/sprite': (236, 346),
        'chevalier_spectral/sprite': (193, 346),
        'chaman_orc/sprite': (222, 346),
        'geolier/sprite': (213, 346),
        'docteur_peste/sprite': (152, 316),
        'roue_yeux/sprite': (367, 338),
      },
      5: {
        'liche_mineure/sprite': (263, 376),
        'noye/sprite': (214, 376),
        'bourreau/sprite': (251, 406),
        'cavalier_mort/sprite': (239, 406),
        'golem_moine/sprite': (199, 256),
        'demon_enchaine/sprite': (161, 256),
        'demon_enchaine/sprite_debout': (155, 316),
        'demon_enchaine/sprite_dechaine': (224, 346),
      },
    };
    for (final MapEntry(key: tier, value: canvas) in canvasByTier.entries) {
      final offenders = <String>[];
      for (final MapEntry(key: name, value: (width, height))
          in canvas.entries) {
        final id = name.split('/').first;
        final sprite = 'assets/data/enemies/$name.png';
        final shadow = 'assets/data/enemies/${name}_shadow.png';
        // L'Elementaire de foudre flotte : pas d'ombre, comme le Corbeau ; le
        // Golem moine est sans ombre lui aussi, la robe de la Liche mineure
        // traine au sol, et l'anneau d'eau du Tentacule le pose.
        offenders.addAll(await _spriteFaults(id, sprite, shadow,
            allowEmptyShadow: const {
              'elementaire_foudre',
              'golem_moine',
              'liche_mineure',
              'tentacule',
            }.contains(id),
            maxShadowAboveFloor: _shadowAboveFloor(sprite)));
        for (final file in [sprite, shadow]) {
          final (w, h, _) = await _decode(file);
          if ((w, h) != (width, height)) {
            offenders.add('$id → $file : ${w}x$h au lieu de ${width}x$height');
          }
        }
      }

      expect(offenders, isEmpty,
          reason: 'tier $tier\n${offenders.join('\n')}');
    }
  });

  // Une image de 4 x 20, alpha 255 aux points donnes, 0 ailleurs. Le sol
  // commence a la rangee 8 (h - 12) ; la derniere rangee permise a la creature
  // est la 7 (h - 13).
  (int, int, ByteData) image(List<(int, int)> opaque) {
    final data = ByteData(4 * 20 * 4);
    for (final (x, y) in opaque) {
      data.setUint8((y * 4 + x) * 4 + 3, 255);
    }
    return (4, 20, data);
  }

  test('_spriteFaultsOf : par defaut, la regle stricte d aujourd hui', () {
    final shadow = image([(1, 15)]);

    expect(_spriteFaultsOf('t', image([(1, 7)]), shadow), isEmpty);
    expect(_spriteFaultsOf('t', image([(1, 8)]), shadow),
        ['t → creature opaque sous son sol en (1, 8)']);
    expect(_spriteFaultsOf('t', image([(1, 7)]), image([])),
        ['t → aucune ombre dans les 12 dernieres rangees']);
  });

  test('_spriteFaultsOf : une ombre vide admise sur demande, une ombre non '
      'vide toujours au sol', () {
    final creature = image([(1, 7)]);

    expect(
        _spriteFaultsOf('t', creature, image([]), allowEmptyShadow: true),
        isEmpty);
    expect(
        _spriteFaultsOf('t', creature, image([(1, 2)]), allowEmptyShadow: true),
        ['t → aucune ombre dans les 12 dernieres rangees']);
  });

  test('_spriteFaultsOf : une ombre jusqu a maxShadowAboveFloor pixels '
      'au-dessus du sol, pas un de plus', () {
    final creature = image([(1, 2)]);

    expect(
        _spriteFaultsOf('t', creature, image([(1, 5)]), maxShadowAboveFloor: 3),
        isEmpty);
    expect(
        _spriteFaultsOf('t', creature, image([(1, 4)]), maxShadowAboveFloor: 3),
        ['t → aucune ombre dans les 12 dernieres rangees']);
  });

  test('_spriteFaultsOf : la creature jusqu a maxBelowFloor pixels sous son '
      'sol, pas un de plus', () {
    final shadow = image([(1, 15)]);

    expect(_spriteFaultsOf('t', image([(1, 18)]), shadow, maxBelowFloor: 11),
        isEmpty);
    expect(_spriteFaultsOf('t', image([(1, 19)]), shadow, maxBelowFloor: 11),
        ['t → creature opaque sous son sol en (1, 19)']);
    expect(_spriteFaultsOf('t', image([(1, 18)]), shadow),
        ['t → creature opaque sous son sol en (1, 18)']);
  });
}

Future<(int, int, ByteData)> _decode(String path) async {
  final bytes = await rootBundle.load(path);
  final codec = await instantiateImageCodec(
    bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
  );
  final image = (await codec.getNextFrame()).image;
  final rgba = (await image.toByteData(format: ImageByteFormat.rawRgba))!;
  return (image.width, image.height, rgba);
}

/// D12 : l'ombre est une image a part, et la creature ne descend jamais sous
/// son sol. Les fautes du sprite [sprite] et de son ombre [shadow] : tailles
/// differentes, alpha ni 0 ni 255, creature opaque dans les 12 dernieres
/// rangees, aucune ombre sous le sol. Trois tolerances, strictes par defaut :
/// [allowEmptyShadow] (faux) admet une ombre sans aucun pixel, [maxBelowFloor]
/// (0) laisse la creature descendre de ce nombre de pixels sous son sol, et
/// [maxShadowAboveFloor] (0) laisse l'ombre finir d'autant au-dessus de lui.
Future<List<String>> _spriteFaults(
  String id,
  String sprite,
  String shadow, {
  bool allowEmptyShadow = false,
  int maxBelowFloor = 0,
  int maxShadowAboveFloor = 0,
}) async {
  return _spriteFaultsOf(
    id,
    await _decode(sprite),
    await _decode(shadow),
    allowEmptyShadow: allowEmptyShadow,
    maxBelowFloor: maxBelowFloor,
    maxShadowAboveFloor: maxShadowAboveFloor,
  );
}

/// Les images que [enemy] doit porter : la cle de chacune, le chemin qu'il ecrit,
/// le nom de fichier attendu dans son dossier. Un ennemi a allure par classe
/// (biomes, vague 5, V22) a celles de chaque classe, et aucune a la racine.
List<(String, String?, String)> _enemyImages(EnemyData enemy) => [
      if (enemy.byHeroClass.isEmpty) ...[
        ('spritePath', enemy.spritePath, 'sprite.png'),
        ('shadowPath', enemy.shadowPath, 'sprite_shadow.png'),
      ],
      for (final MapEntry(key: heroClass, value: look)
          in enemy.byHeroClass.entries) ...[
        ('byHeroClass.$heroClass.spritePath', look.spritePath,
            'sprite_$heroClass.png'),
        ('byHeroClass.$heroClass.shadowPath', look.shadowPath,
            'sprite_${heroClass}_shadow.png'),
        if (look.headPath != null)
          ('byHeroClass.$heroClass.headPath', look.headPath,
              'head_$heroClass.png'),
      ],
      if (enemy.vortexPath != null)
        ('vortexPath', enemy.vortexPath, 'vortex.png'),
    ];

/// Le Demon a genoux : ses anneaux, plantes devant lui, font le bas de
/// l'image ; l'ombre est sous ses genoux, plus haut que son sol. La Main
/// rampante, posee a plat : son ombre, sous toute son empreinte, s'arrete a la
/// rangee juste au-dessus de son sol. Les trois tetes du Cerbere, au cadre de
/// son corps : chacune n'a que la part de l'ombre qui part avec elle, et le corps
/// porte celle qui touche le sol. La Tentatrice et le Passeur, sur l'eau : la leur
/// s'arrete un peu plus haut que la bande du sol.
int _shadowAboveFloor(String spritePath) => switch (spritePath) {
      'assets/data/enemies/demon_enchaine/sprite.png' => 12,
      'assets/data/enemies/main_rampante/sprite.png' => 1,
      'assets/data/enemies/cerbere_mordeuse/sprite.png' => 6,
      'assets/data/enemies/cerbere_veilleuse/sprite.png' => 48,
      'assets/data/enemies/cerbere_hurleuse/sprite.png' => 14,
      'assets/data/enemies/tentatrice/sprite.png' => 6,
      'assets/data/enemies/passeur/sprite.png' => 3,
      _ => 0,
    };

/// Le calcul de [_spriteFaults], sur deux images deja decodees.
List<String> _spriteFaultsOf(
  String id,
  (int, int, ByteData) creatureImage,
  (int, int, ByteData) shadowImage, {
  bool allowEmptyShadow = false,
  int maxBelowFloor = 0,
  int maxShadowAboveFloor = 0,
}) {
  final (w, h, creature) = creatureImage;
  final (shadowW, shadowH, shadowData) = shadowImage;
  if ((w, h) != (shadowW, shadowH)) {
    return ['$id → ${w}x$h contre ${shadowW}x$shadowH'];
  }
  final offenders = <String>[];
  var shadowBelowFloor = false;
  var shadowAnywhere = false;
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      for (final (name, data) in [('sprite', creature), ('ombre', shadowData)]) {
        final alpha = data.getUint8((y * w + x) * 4 + 3);
        if (alpha != 0 && alpha != 255 && name == 'sprite') {
          offenders.add('$id → $name : alpha $alpha en ($x, $y)');
        }
      }
      if (shadowData.getUint8((y * w + x) * 4 + 3) != 0) {
        shadowAnywhere = true;
      }
      if (y >= h - 12 + maxBelowFloor &&
          creature.getUint8((y * w + x) * 4 + 3) != 0) {
        offenders.add('$id → creature opaque sous son sol en ($x, $y)');
      }
      if (y >= h - 12 - maxShadowAboveFloor &&
          shadowData.getUint8((y * w + x) * 4 + 3) != 0) {
        shadowBelowFloor = true;
      }
    }
  }
  if (!shadowBelowFloor && !(allowEmptyShadow && !shadowAnywhere)) {
    offenders.add('$id → aucune ombre dans les 12 dernieres rangees');
  }
  return offenders;
}
