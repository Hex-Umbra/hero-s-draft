# Passer de Flutter 3.41.6 à Flutter 3.50.2 : ce que ça coûte, ce que ça apporte

**Date** : 10/12/2026
**Objet** : la mise à jour de Flutter tentée sur la machine du propriétaire le 10/12, pendant la branche `feat/v0.6.8-export-journal`, dans l'espoir qu'elle règle le blocage de Smart App Control. Mesures faites sur cette machine, à `5cd27e24`.
**Versions** : Flutter 3.41.6 (25/03/2026, Dart 3.11.4) → Flutter 3.50.2 (04/12/2026, Dart 3.14.2). La CI (`.github/workflows/ci.yml`, `release.yml`) épingle `flutter-version: 3.41.6`.
**Statut** : tranché le 10/12 par le propriétaire : on garde la 3.50, migrée dans la release `0.6.8` (branche `feat/v0.6.8-export-journal`). Les étapes 2 et 3 du §4 y sont faites ; la 1 et la 4 restent à faire.

---

## 0. Le verdict en cinq lignes

1. La mise à jour **ne règle pas** Smart App Control : il bloque les exécutables compilés ici parce qu'ils ne sont pas signés, quelle que soit la version de Flutter (§1).
2. Elle **aggrave** le blocage : Smart App Control refuse aussi `impellerc.exe`, le compilateur de shaders de Flutter 3.50, donc `flutter test` ne démarre plus (§2.1). Avec Smart App Control actif, la 3.50 est inutilisable sur cette machine.
3. Le code du jeu **compile** en 3.50 sans une ligne changée, mais `dart analyze` signale 199 dépréciations : la règle « zéro problème » de `CLAUDE.md` tombe jusqu'à la migration vers `material_ui` (§2.2).
4. Les gains concrets pour le jeu sont surtout sur Windows (rendu Impeller, texte plus net, chemins non ASCII) et sur le web (Wasm, cache) (§3). Aucun n'est urgent.
5. Si on la garde, il faut migrer les imports, aligner la CI et tester le rendu Windows sous Impeller, sur une branche à part (§4).

---

## 1. Pourquoi elle ne règle pas Smart App Control

Le journal Windows `Microsoft-Windows-CodeIntegrity/Operational` (événements 3077 et 3033) refuse `build\windows\x64\runner\Debug\roguelike_card_game.exe` (10:34) puis `…\Release\roguelike_card_game.exe` (10:58), avec la même raison : *« did not meet the Enterprise signing level requirements »*. Il refuse aussi, le même jour, `blender-mcp.exe`, qui n'a rien à voir avec Flutter.

Smart App Control laisse passer un programme s'il est signé par une autorité reconnue, ou si les services de Microsoft lui connaissent une réputation. Un exécutable compilé sur la machine n'a ni l'un ni l'autre, quelle que soit la version de Flutter qui l'a produit.

Aucun binaire de Flutter n'est signé non plus (`Get-AuthenticodeSignature` : `NotSigned` pour `dart.exe`, `dartvm.exe`, `impellerc.exe`, `flutter_windows.dll`). Ceux de la 3.41.6 passaient, vraisemblablement grâce à leur réputation. Conséquence pour une future signature du jeu : `flutter_windows.dll` et les DLL des paquets devront être signées par nous avec l'exécutable.

## 2. Ce qui se passe si on garde la 3.50

### 2.1 Les tests et les builds ne tournent plus (tant que Smart App Control est actif)

`flutter test` échoue avant le premier test : *« An Application Control policy or security policy has blocked execution »* sur `bin\cache\artifacts\engine\windows-x64\impellerc.exe`, appelé pour compiler le shader `ink_sparkle.frag` de Material. Le message de Flutter renvoie lui-même à Smart App Control. Les builds compilent les mêmes shaders, donc ils échoueront de la même façon (non mesuré).

Ce binaire est sorti il y a quelques semaines ; sa réputation grandira peut-être avec le temps, mais rien ne le garantit. Avec Smart App Control désactivé, ce blocage disparaît.

### 2.2 Ce que `dart analyze` signale

Une première analyse juste après la mise à jour donnait 67 erreurs dans 17 fichiers (`notifyListeners`, `Listenable`, `textDirection` introuvables). **C'était un état transitoire** : les dépendances du projet étaient encore résolues pour la 3.41. Après `flutter pub get`, il reste :

| Gravité | Nombre | Cause |
|:---|---:|:---|
| erreur | 0 | — |
| avertissement | 0 | — |
| info `deprecated_member_use` | 199 | `package:flutter/material.dart` importé (164 fichiers de `lib/`, 16 de `test/`), plus `GlobalMaterialLocalizations` et `GlobalCupertinoLocalizations` dans les tests d'écran |

Le jeu n'importe jamais `package:flutter/cupertino.dart`. Aucun shader n'est déclaré dans `pubspec.yaml`.

### 2.3 Ce que `flutter pub get` a modifié dans le dépôt

- `pubspec.lock` : 7 dépendances transitives montent (`clock`, `intl`, `matcher`, `meta`, `stack_trace`, `test_api`, `vector_math`) et une nouvelle apparaît, `listen` 1.0.1.
- `analysis_options.yaml` : Flutter ajoute de lui-même une section `analyzer: exclude:` (`build/**` et les dossiers de plateforme).
- `lib/l10n/app_localizations.dart` (généré) : la liste des délégués devient `...GlobalMaterialLocalizations.delegates`.

Ces trois fichiers ne sont pas committés. Si on revient en 3.41.6, il faut les remettre comme avant (`git checkout --` sur les trois). La CI tourne en 3.41.6 : un `pubspec.lock` résolu en 3.50 risque d'y être refusé, puisque le SDK fixe les versions de certains paquets (`meta`, `test_api`…).

### 2.4 Ce qui n'a pas pu être vérifié

- Un build Windows ou web en 3.50 (bloqué, §2.1).
- **Le rendu Windows sous Impeller.** Depuis la 3.47, Impeller est le moteur de rendu par défaut sous Windows (Vulkan), et la 3.50 demande OpenGL ES 3 avec repli sur ES 2. Le jeu n'a jamais tourné ainsi : les sprites, les effets et le texte des cartes sont à revoir à l'œil.
- Flame (`^1.17.0`), `file_picker`, `archive`, `path_provider` : ils compilent, mais aucun test n'a tourné.

## 3. Ce que la mise à jour apporte

D'après les annonces officielles de [Flutter 3.44](https://flutter.dev/blog/whats-new-in-flutter-3-44), [3.47](https://flutter.dev/blog/whats-new-in-flutter-3-47) et [3.50](https://flutter.dev/blog/whats-new-in-flutter-3-50), et la page [What's new de Dart](https://dart.dev/guides/whats-new). Rien de cette section n'a été mesuré sur le jeu.

**Pour la version Windows** (celle des testeurs)
- Impeller par défaut (3.47) ; texte rendu en SDF, plus net ; en 3.50, anticrénelage amélioré et une copie plein écran par image en moins.
- Chemins d'assets et de fichiers avec des caractères non ASCII (3.50). Utile pour des testeurs francophones dont le dossier utilisateur contient un accent ; l'ampleur du problème en 3.41 n'a pas été vérifiée.
- Saveurs de build sur Windows (`flutter build windows --flavor`, 3.47).
- Canonical maintient désormais les versions bureau de Flutter (3.44).

**Pour la version web**
- Wasm (option `--wasm`) : sur les bancs d'essai de Google, plus de deux fois la fréquence d'images de JavaScript sur Safari 26.2+ et Firefox 147+ (3.50).
- `flutter build web --web-content-hash` : des noms de fichiers qui changent à chaque version, donc plus de vieux fichiers en cache chez un testeur après une mise en ligne.
- Un moteur de texte expérimental qui réduit CanvasKit d'environ 5,5 Mo à 3,75 Mo.

**Pour l'écriture du code** (Dart 3.12 à 3.14)
- Constructeurs primaires et paramètres nommés privés : moins de code répétitif dans les modèles de `lib/models/data/`.
- `dart migrate`, qui automatise les montées de version du SDK.

**Pour la suite**
- `material.dart` est gelé depuis la 3.44 : il ne reçoit plus de correctifs, ils vont à `material_ui`. Il n'a pas de date de retrait.
- Rester en 3.41 empêchera tôt ou tard de monter de version des paquets qui exigeront un SDK récent (`flutter pub get` signale déjà 31 paquets dont la nouvelle version est incompatible avec les contraintes actuelles).

## 4. Ce qu'il faudrait pour la garder

1. Régler d'abord Smart App Control sur la machine de développement (le désactiver, ou attendre que les binaires de Flutter 3.50 aient une réputation), sinon rien ne tourne.
2. Sur une branche à part, après la fusion de `0.6.8` : `flutter pub add material_ui`, puis `dart fix --apply --code=migrate_design_widgets`, jusqu'à `dart analyze` propre.
3. Passer `flutter-version` à `3.50.2` dans `ci.yml` et `release.yml`, dans le même commit que le `pubspec.lock`.
4. Jouer une run complète sur Windows et sur le web pour revoir le rendu sous Impeller.
5. Annoncer la nouvelle version minimale aux autres sessions et aux branches en cours (bestiaire tier 4).
