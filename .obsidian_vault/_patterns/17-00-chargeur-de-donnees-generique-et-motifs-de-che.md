## 17. Chargeur de Données Générique et Motifs de Chemin (`GameDataLoader`)

> [!IMPORTANT]
> **Le répertoire fait autorité sur l'appartenance.** Un fichier rangé dans
> `assets/data/classes/paladin/skills/` *est* une signature du paladin : le chargeur l'injecte
> depuis le chemin. Un JSON qui déclarerait `heroClass` échoue au chargement. Voir
> [ADR-086](../_adr/ADR-086-autorite-du-repertoire-avec-expiration-de-la-toler.md), complété par
> [ADR-109](../_adr/ADR-109-signatures-hors-du-deck.md) (vague 4), qui a déplacé les signatures de `cards/` à `skills/`.

### 17.1. Les deux classes

`lib/services/game_data_loader.dart` — aucune dépendance au jeu, aucun type d'entité connu.

| Classe | Rôle |
|:---|:---|
| `EntitySource<T>` | Une catégorie : **où** trouver les fichiers (`pattern`), **comment** les construire (`fromJson`), et **ce que leur emplacement dit d'elles** (`inject`) |
| `GameDataLoader` | Lit le manifeste une fois, apparie, décode, fusionne, trie, déduplique — en **accumulant** les fautes. Depuis la vague 3, il charge aussi les **documents plats** (§17.7) |

`loadGameDataRegistry(bundle)` (`lib/services/game_data_service.dart`) est l'**unique
déclaration des onze sources du jeu** — la neuvième est celle des signatures depuis la vague 4,
à la place de celle des cartes de classe ; **la dixième, `cards/*/*.json`, celle des cartes de
lot, depuis la vague 5** ([ADR-112](../_adr/ADR-112-forme-c-un-lot-de-cartes-par-passif.md)) :
`registry.cards` est la somme de deux sources, `cardSources` ; **la onzième, `charges/*.json`, celle
des charges élémentaires, depuis la vague 7** (sur la branche — [ADR-117](../_adr/ADR-117-les-charges-elementaires.md)),
`chargeSource`, que `registry.charges` porte et `chargeCatalogProvider` expose — un catalogue vide
si le registre n'est pas encore chargé. Le provider de production et le registre des tests du
tutoriel passent tous deux par elle : une seconde déclaration serait une seconde vérité.

### 17.2. Le motif de chemin porte la sélection *et* l'injection

Chaque segment d'un `pattern` est un littéral, `*` (un segment quelconque, capturé tel quel)
ou `*.json` (un segment finissant par `.json`, capturé sans son extension). Les segments
capturés alimentent `inject`, dans leur ordre d'apparition.

| Motif | Capture | Injecte |
|:---|:---|:---|
| `assets/data/cards/*.json` | `[id]` | `id`, `passive` → `null` — `category` n'existe plus (vague 4) |
| `assets/data/cards/*/*.json` | `[passif, id]` | `id`, `passive` → le dossier : une carte de lot (vague 5) |
| `assets/data/classes/*/skills/*.json` | `[classe, id]` | `id`, `heroClass` → `SignatureData`, dans `registry.signatures` |
| `assets/data/classes/*/class.json` | `[id]` | `id` |
| `assets/data/enemies/*/enemy.json` | `[id]` | `id` |
| `assets/data/relics/*.json` · `events/` · `forge_upgrades/` · `passives/` · `level_up_rewards/` | `[id]` | `id` |
| `assets/data/charges/*.json` | `[id]` | `id` → `ChargeData`, dans `registry.charges` (vague 7) |

> [!NOTE]
> **Le nombre de segments doit correspondre exactement.** C'est ce seul fait qui sépare
> `classes/*/class.json` de `classes/*/skills/*.json` — les deux commencent pareil. Aucune
> expression régulière n'est en jeu.
>
> ⚠️ **La profondeur ne suffit pas** à écarter les assets de paquets, servis sous
> `packages/<nom>/...` : un paquet peut en déclarer un à la même profondeur que nos motifs.
> Le test de profondeur passe d'abord et écarte les autres ; ceux qui le franchissent tombent
> au premier segment, sur la comparaison littérale `assets` ≠ `packages`
> (`game_data_loader.dart`, branche `p != s`).

**Les passifs ne reçoivent aucune appartenance** (décision D4) : `PassiveData` n'a pas de
champ `heroClass`, donc l'injection y serait silencieusement jetée par `fromJson` — un no-op
qu'aucun test ne pourrait détecter. Ils restent à plat sous `assets/data/passives/`.

### 17.3. Règle de conflit

Le répertoire injecte ; le fichier a le droit de **confirmer à l'identique** si le champ
figure dans `EntitySource.redundantFields` ; la **contradiction échoue**, en nommant le
fichier, le champ, la valeur imposée et la valeur trouvée.

`redundantFields` vaut `const {'id'}` partout en production. `heroClass` et `category` y ont
été tolérés le temps de la migration ; **cette tolérance a expiré** et les déclarer est
désormais une erreur de chargement. Depuis la vague 4, le refus est porté par les
modèles eux-mêmes : `CardData.fromJson` refuse `heroClass` et `category`, que plus rien
n'injecte ; `SignatureData.fromJson` exige `heroClass` — injecté — et refuse `rarity`,
`isExhaust` et `category`, nommés ([ADR-109](../_adr/ADR-109-signatures-hors-du-deck.md)). `id` y reste à titre permanent : le porter dans le
fichier le rend lisible hors contexte et inspectable en masse
(`jq -s '.' assets/data/relics/*.json`).

### 17.4. Les fautes s'accumulent, la levée est unique

Une entité dont le JSON est illisible, dont `fromJson` lève, dont l'`id` manque ou fait
doublon est **exclue** du résultat, et sa faute rejoint `_errors`. Le chargement va jusqu'au
bout ; `throwIfFailed()` lève une seule fois, à la fin, toutes catégories confondues.

Corriger une faute par cycle de rebuild, sur 71 fichiers, serait invivable. Le message est
tronqué à 10 lignes ; la liste complète part en `debugPrint`.

Les entités sont **triées par `id`** avant construction : `AssetManifest.listAssets()`
n'offre aucune garantie d'ordre, et l'ordre d'affichage ne doit jamais dépendre de
l'énumération du disque.

### 17.5. Deux seams délibérés

- **`bundle` est un paramètre**, pas `rootBundle` en dur. C'est le seul point qui rend le
  chargeur testable sur une arborescence choisie.
- **`cache: false` sur chaque lecture.** L'appelant fait son propre cache — c'est
  `GameDataRegistry`, résolu une fois par `gameDataLoaderProvider` ; le SDK Flutter procède
  de même dans `loadStructuredData`. Trois conséquences, dans cet ordre : le devtool
  d'édition à venir relit le disque à chaud au lieu de servir un `Future` déjà réglé ; les
  ~40 Ko de chaînes ne sont pas retenus après le démarrage ; et sous `flutter test`, un
  `Future` mis en cache dans la zone d'un test terminé **ne se résout jamais** depuis un
  nouveau test. Ne pas retirer ce drapeau sans traiter les trois.

L'audio reste **hors du chargeur** : `loadAudioData` ne lève jamais, fichier absent ou
malformé valant catalogue désactivé. C'est le seul sous-système auquel il est interdit de
faire échouer le démarrage — [`_patterns/16-00`](16-00-architecture-du-systeme-audio.md).

### 17.7. Les documents plats — `loadDocument`

*Vague 3, fusionnée dans `main` le 2026-10-04 —
[ADR-107](../_adr/ADR-107-trouvaille-et-progression.md) (A1, A27).*
`Future<T?> loadDocument<T>(String path, T Function(Map<String, dynamic>) fromJson)` charge **un
document de configuration**, pas une catégorie d'entités : ni motif, ni injection, ni id. Il lit par
le même `_read(key)` que les entités — généralisé d'un appariement à un chemin —, donc **avec
`cache: false`**, pour les trois raisons de §17.5 : les tests qui reconstruisent le registre du
tutoriel, à chaque test, en sont une. Un fichier absent, un JSON illisible ou un `fromJson` qui lève
rendent `null` et **accumulent leur faute avec celles des entités**, que `throwIfFailed` remonte en
une fois. Deux documents passent par là : `assets/data/xp_curve.json` et, depuis la vague 5,
`assets/data/effect_icons.json` ([`_patterns/05-13`](05-13-table-d-icones-d-effet.md)), que
`loadGameDataRegistry` charge avant `throwIfFailed` — **à la différence de l'audio, la courbe d'XP fait échouer le
démarrage** (`game_data_loader_test.dart` le garde). Le registre la porte en `xpCurve`,
**optionnel** comme `levelUpRewards`, pour les dizaines de registres de test construits à la main :
`loadGameDataRegistry` la renseigne toujours, et tout lecteur du palier lève sans elle —
`xpCurveProvider` par une `StateError` explicite.

**Depuis la vague 7 du bestiaire**, dans `main` depuis le 2026-12-09 ([ADR-134](../_adr/ADR-134-le-moteur-de-la-difficulte.md), A1), un troisième document passe par
`loadDocument` : **`assets/data/encounters.json`**, lu par `EncounterRulesData.fromJson`, **avant** la
courbe d'XP, dont `XpCurveData.fromJson` exige désormais la récompense (`rewardAt`, depuis le lot 2 —
[ADR-136](../_adr/ADR-136-la-difficulte-sans-budget.md) ; le budget au lot 1) pour prolonger sa table
au-delà de l'acte 15. Ses fautes s'accumulent avec les autres ; s'il est lisible, `tierWeightFaults`
ajoute par `fault` une faute par ennemi dont le tier n'a pas d'acte d'ouverture. Illisible, la courbe se
lit quand même sur une récompense plate que personne ne lira, pour que ses propres fautes remontent (S16). Le
registre le porte en `encounterRules`, optionnel comme `xpCurve`, et `encounterRulesProvider` lève sans
lui. **Le même lot ferme le schéma d'un ennemi** : `EnemyData.fromJson` refuse un `enemy.json` qui porte
`xp` ou `gold`, nommés dans la faute.

### 17.8. Les cadres de tier et les lieux (vague 2 du bestiaire)

*Fusionné dans `main` par la PR #62 — [ADR-123](../_adr/ADR-123-le-cadre-de-tier-et-la-carte-d-ennemi-composee.md).* Le chargeur gagne deux méthodes **publiques** : `assetsMatching(pattern)` rend les clés du manifeste qu'un motif sélectionne, avec leurs segments capturés, **sans lire aucun fichier** — pour ce que le manifeste suffit à dire, un dossier d'images — ; `fault(message)` ajoute une faute que `throwIfFailed` remontera avec les autres, pour une vérification que le chargeur ne fait pas lui-même. Deux apports passent par elles :

| Apport | Forme | Faute au chargement |
|:---|:---|:---|
| `assets/data/tier_frames.json` (document plat, `loadDocument`) + `assets/data/frames/tier_<n>.png` | `TierFrameTable`, `registry.tierFrames` ; `tierFrameFaults` contrôle la taille paire, la fenêtre de 64 × 96 dans le canevas et centrée, l'image présente | un ennemi livré dont le tier n'a pas de cadre |
| `assets/data/locations/<id>/` — **aucun JSON** | `LocationCatalog.fromAssetKeys` sur le manifeste, `registry.locations`, `currentLocationProvider` ; `combat.png` obligatoire, `window_1..3.png`, autres écrans optionnels | zéro lieu, deux lieux, un id hors `snake_case`, un fichier inconnu ou sans `.png` |

Le registre les porte avec un défaut vide, comme `charges` : un registre construit à la main n'a ni cadre ni lieu, et un écran sans lieu garde son fond d'avant. `entity_id_convention_test.dart` compte `tier_frames.json` parmi les documents de configuration.

*Depuis la mise en scène* (vague 3 bis, [ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)) : **les cadres partent** (B101) — `tier_frames.json`, `frames/`, `TierFrameTable` et
`tierFrameFaults` avec eux. À leur place, `loadGameDataRegistry` lit `assetsMatching('assets/data/tier_marks/*')`
et le passe à `TierMarkCatalog.fromAssetKeys` (`lib/models/data/tier_mark_data.dart`), **sans JSON** : un nom
autre que `tier_<n>.png` ou un fichier qui n'est pas un `.png` y sont des fautes, que `fault` remonte, et
`tierMarkFaults` refuse un ennemi livré dont le tier n'a pas de marque ; le registre porte `tierMarks`, vide par
défaut. `LocationCatalog` perd `windowBackgrounds` et la faute « trois fonds exactement » : un `window_<n>.png`
laissé dans un lieu est un fichier inconnu. `imagesToPreload` rend les sprites et les ombres des ennemis, les
sprites de combat des héros et leurs ombres, les marques et les images du lieu — plus `classCard`.

*Depuis la vague 10*, sur sa branche ([ADR-140](../_adr/ADR-140-les-boss.md)) : `bossLocationFaults` refuse un boss d'un lieu absent et **un
lieu sans boss** ; un boss, sans tier, échappe à `tierWeightFaults` et à `tierMarkFaults`. `resolveSummons`
relie aussi les ennemis qu'une phase fait entrer et l'espèce d'une éclosion, et refuse une espèce inconnue,
qui en fait venir d'autres, ou dont les coups n'ont pas tous la même valeur.

### 17.6. Ce qui garde la structure

| Garde | Ce qu'il rend impossible |
|:---|:---|
| `tool/sync_assets.dart` | Régénère la section `assets:` du `pubspec.yaml` depuis le disque ; `--check` sort 1 sur dérive. Refuse de travailler plutôt que de deviner sur un pubspec ambigu |
| `test/unit/real_bundle_load_test.dart` | Une **ligne de pubspec oubliée**. Les déclarations d'assets ne sont récursives à aucun niveau, et un répertoire non déclaré ne produit **aucun message** : son contenu se charge en développement et disparaît en build. Seul un chargement par le vrai bundle prouve que l'application voit les fichiers |
| `test/unit/referential_integrity_test.dart` | Un **dossier incomplet** : classe dont `classCard` ne vaut pas `classes/<id>/<id>.png`, `skills` différent du contenu de `skills/` ; depuis la vague 5, un passif aux `feeds` hors des cinq formes, une carte de lot que `LotRules` refuse, une classe sans passif disponible |
| `test/unit/flame_image_prefix_test.dart` | La **collision de clés du cache d'images de Flame**. `Images.prefix` ne fait pas partie des clés : sous un préfixe par dossier, deux images de même nom dans des dossiers distincts s'écraseraient — le cas des trois `icon.png` de classes jusqu'à leur renommage en `<id>.png` ([ADR-090](../_adr/ADR-090-identite-visuelle-de-classe-portee-par-la-donnee.md)), et toujours celui des `sprite.png` d'ennemis |

> [!NOTE]
> **Coût de démarrage** : mesuré, et sous le seuil d'alerte — aucune parallélisation
> nécessaire. Le chiffre et sa réserve vivent dans
> [`_memory_bank/progress.md`](../_memory_bank/progress.md) §Architecture des Données.

Structure des données et règle de partage catalogue / configuration —
[`_rules/07-00`](../_rules/07-00-architecture-des-donnees.md) et
[ADR-085](../_adr/ADR-085-regle-de-partage-catalogue-configuration.md).
