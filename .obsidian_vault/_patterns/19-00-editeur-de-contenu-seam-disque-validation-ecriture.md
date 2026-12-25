## 19. Éditeur de Contenu — Seam Disque, Validation, Écriture (P-30, lot 2)

> [!IMPORTANT]
> **Rien n'est écrit avant que toute la validation passe, et « Valider » juge le document que
> « Écrire » écrira.** Un fichier invalide ne casse pas que lui : il fait échouer le chargement de
> toute sa catégorie. Voir [ADR-089](../_adr/ADR-089-editeur-de-contenu-seam-disque-et-validation-totale.md),
> amendé par [ADR-092](../_adr/ADR-092-formulaire-infere-du-document-et-ressources-liees.md).

L'outil crée ou modifie une entité de `assets/data/` depuis le jeu, en `kDebugMode` seulement,
atteint par le bouton « EDITEUR DE CONTENU » de l'accueil. Il **ne supprime ni ne renomme** rien.
Le format qu'il écrit est celui de [`_patterns/17-00`](17-00-chargeur-de-donnees-generique-et-motifs-de-che.md).
Cette fiche décrit le moteur, `lib/services/content_editor/` ; l'écran vit en
[`_patterns/19-5`](19-5-editeur-de-contenu-interface.md).

### 19.1. Les seams `dart:io`, la racine et le sélecteur

| Élément | Emplacement | Rôle |
|:---|:---|:---|
| `ContentFileSystem` | `lib/services/content_editor/content_file_system.dart` | Interface : opérations disque (dont `readBytes`, pour l'aperçu d'une image) + `run` d'un processus |
| `IoContentFileSystem` | `content_file_system_io.dart` | **Seul** fichier du moteur à importer `dart:io` |
| Stub web | `content_file_system_stub.dart`, choisi par `platform_file_system.dart` | `create()` rend `null` : l'écran refuse de s'ouvrir |
| `ProjectRoot.findFrom` | `project_root.dart` | Remonte depuis `Platform.resolvedExecutable` (12 niveaux max) jusqu'à `pubspec.yaml` **et** `assets/data` |
| `AssetPicker` | `asset_picker.dart` | Sélecteur de fichier ; `FilePickerAssetPicker` (`file_picker`) en vrai, surchargé en test |
| Providers | `content_editor_providers.dart` | `projectRootProvider` nul → écran refusé ; `assetPickerProvider` |

La racine est **passée en paramètre** à tout le moteur : les tests écrivent sur une arborescence
jetable, comme `bundle` pour `GameDataLoader`.

### 19.2. La table déclarative des 11 catégories

`kEntityDescriptors` (`entity_descriptor.dart`) décrit chaque catégorie en données : motif de
chemin, clés requises et interdites, bases bilingues, `construct` (le vrai `fromJson`), gabarit,
fichier de dossier, et six familles de métadonnées. Ajouter une catégorie = ajouter une entrée,
pas du code d'interface. La 8ᵉ, **récompense de niveau**, l'a démontré : une entrée a suffi, le
catalogue, les valeurs connues, le formulaire inféré, l'écrivain et l'aller-retour sur les fichiers
livrés étant tous pilotés par la table ([ADR-100](../_adr/ADR-100-console-de-contenu-vocabulaire-du-moteur-et-ident.md)).
La 9ᵉ, **signature** (vague 4, [ADR-109](../_adr/ADR-109-signatures-hors-du-deck.md)), reprend la propriété de classe que
portait la carte : chemin `classes/<classe>/skills/<id>.json`, classe exigée, `requiredKeys`
`cost`, `cooldown`, `type` (sans `status`, lu sur `SignatureData.playableTypes`) ; `forbiddenKeys`
`heroClass`, `rarity`, `isExhaust`, `category` ; même vocabulaire que la carte, union des fichiers
de carte et de signature. La carte est désormais **neutre seulement**, sans chemin sous une classe ;
neuf sources de chargement, neuf descripteurs. La 10ᵉ, **carte de lot** (vague 5,
[ADR-112](../_adr/ADR-112-forme-c-un-lot-de-cartes-par-passif.md)), est rangée sous `cards/<passif>/`.
La 11ᵉ, **charge élémentaire** (vague 7, fusionnée dans `main` le 2026-11-18 —
[ADR-117](../_adr/ADR-117-les-charges-elementaires.md)), `EntityCategory.charge` : chemin
`charges/<id>.json`, id injecté, `construct` = `ChargeData.fromJson`, qui valide tout ; `breaksOn`,
`rupture.kind` et `heroRupture.kind` en énumérations lues sur le modèle. **Douze sources, onze
descripteurs : le lieu ne s'édite pas** ([ADR-144](../_adr/ADR-144-le-biome-donnee-de-la-run.md)) ; `intents` n'est plus une clé requise du descripteur — la pièce d'un `collapse` n'en écrit pas —, `EnemyData.fromJson` l'exige des autres ; et le gabarit d'un ennemi écrit
`"locations": ["forest"]` ; les descripteurs de carte, de signature et de rune gardent leur vocabulaire de
`statusId`, lu sur les fichiers. `_construct` passe au `fromJson` le document
augmenté de `heroClass: draft.heroClass` quand le descripteur porte la propriété de classe — le
document **écrit** n'a jamais la clé.

| Table | Désigne | Exemple |
|:---|:---|:---|
| `enumKeys` / `enumListKeys` | Une ou plusieurs valeurs d'un **enum Dart réel** — ou, quand le fichier n'écrit pas le nom Dart, une table **exposée par le modèle** | `rarity`, `eligibleCardTypes` ; d'un ennemi, `intents[].effects[].type`, `[].target` et `[].statusId`, lus sur la table `EnemyEffect.castable` et sur `EnemyEffectTarget` — `intents[].type` avant la vague 3 du bestiaire, qui rend aussi `intents` obligatoire et écrit le gabarit au nouveau format ; un effet hors de la table est refusé par `construct` (`EnemyData.fromJson`) avant toute écriture ([ADR-124](../_adr/ADR-124-le-langage-des-intentions.md)) ; depuis la vague 4, sur sa branche ([ADR-127](../_adr/ADR-127-les-mecanismes-du-tier-1.md)), la table étendue (les compléments d'un coup), `traits[].type` lu sur `TraitKind` et `traits[].effects[].type`/`.target`/`.statusId` sur les seules lignes `apply_status` → `hero`  ; depuis la vague 6 du bestiaire, sur sa branche ([ADR-131](../_adr/ADR-131-les-phases-d-un-ennemi.md)), les mêmes listes fermées valent sous `phases[].intents[]`, le sprite d'une phase étant un chemin écrit, sans emplacement d'import ; depuis la vague 10 ([ADR-140](../_adr/ADR-140-les-boss.md)), sous `phases[].opening[]` aussi, avec `needs`, `skipUnless` et `phases[].when` ; `place` et `traits` restent hors du gabarit, facultatives, leurs refus vus par `construct` ; `statRules[].stat`/`[].mode`/`[].to`, lus sur `StatRule.statNames`/`modeNames`/`targetNames` ; `deltas[].type` d'une rune, lu sur `CardDelta.typeNames` |
| `vocabularyKeys` | Une chaîne libre dans le modèle, fermée dans le moteur | `effects[].type`, `color` et `icon` d'une forge ; `effectType` et, depuis la vague 4 bis du bestiaire, `icon` d'un passif, exigé ([ADR-128](../_adr/ADR-128-l-ecran-de-selection-du-heros.md)) ; d'une rune, les motifs d'**éléments** `eligibleEffects[]`, `excludesEffects[]`, `deltas[].effect`, `deltas[].statusId` — pour un motif `clé[]`, `vocabularyOf` lit aussi les valeurs que `knownValues` range sous la clé nue ([ADR-105](../_adr/ADR-105-moteur-de-runes-data-driven.md)) |
| `referenceKeys` | Une entité d'une autre catégorie | *(aucun descripteur livré ne l'emploie depuis P-49 — `passiveTrait` en était le seul ; le mécanisme reste, vérifié sur un descripteur de test)* |
| `referenceListKeys` | Une **liste** d'entités d'une autre catégorie — ou de la même —, non vide | `classes` d'un passif → catégorie `heroClass` ([ADR-096](../_adr/ADR-096-passifs-partages-eligibilite-et-maitrise-hybride.md)) ; `excludesRunes` d'une rune → catégorie `forgeUpgrade` |
| `hexColorKeys` | Un `#RRGGBB` | `themeColor` |
| `assetKeys` | Un `AssetSlot` son, ou image à nom imposé (jeton `{id}`) | `sfx`, `classCard`, `iconPath`, `spritePath` d'un ennemi, et `headPath` (`head.png`), exigé d'un boss et de lui seul — les trois images d'un ennemi cèdent à `byHeroClass` (`AssetSlot.replacedBy`) ; *Depuis la mise en scène* (vague 3 bis, [ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)), `combatSprite` (`combat.png`) et `combatShadow` (`combat_shadow.png`) d'une classe, `shadowPath` (`sprite_shadow.png`) d'un ennemi, obligatoires — une entité créée reçoit l'image de remplacement |

Un chemin s'écrit `effects[].type`, `[]` valant « tout élément » (`field_path.dart`). Un gabarit ne
porte **que** les clés qu'une entité de sa catégorie emploie ; `entity_descriptor_test.dart` garde
`clés lues par le modèle = gabarit ∪ assetKeys ∪ exclusions nommées` — `spritePath` d'une carte,
réservé aux illustrations à venir, `classes` d'un passif et `excludesRunes` d'une rune — deux
listes de références dont l'absence a un sens (« toutes les classes », « aucune rune ») —, et les
trois clés optionnelles d'une récompense de niveau (`requires`, `fallbackDescription`,
`shortDescription`), nommées dans le test.

> [!IMPORTANT]
> **Un vocabulaire n'est jamais recopié dans un descripteur, il est lu sur le moteur.**
> `_names(RuleTarget.values)` rendrait `statusMight`, que nul `class.json` ne porte : le fichier
> écrit `status:might`, et le seul endroit qui connaisse la correspondance est le parseur. Le
> modèle expose donc sa table — `StatRule.statNames`, précédent `PassiveMastery.fields` — et le
> descripteur la lit. Une liste écrite à la main divergerait du parseur au premier ajout.
> Un gabarit, lui, ne porte jamais une valeur « toute faite » d'une clé optionnelle : `statRules`
> y figure **vide**, faute de quoi toute classe créée naîtrait convertisseuse d'armure.
> **Une borne numérique vit au modèle, pas au descripteur** : le `ratio` d'une règle de `statRules`,
> borné à ]0, 1], est refusé par `StatRule.fromJson`, que la famille 7 appelle
> ([ADR-104](../_adr/ADR-104-un-statut-par-source-et-ratio-de-conversion.md)) ; de même,
> `maxLevel`, `deltas` et `minFusionRank` d'une rune sont exigés par `ForgeUpgradeData.fromJson`,
> et le descripteur de rune **n'exige aucune clé** (`requiredKeys` vide) depuis que `pools` a
> disparu ([ADR-106](../_adr/ADR-106-fusion-egale-forge.md)). Le gabarit de rune porte
> `"maxLevel": 1`, valeur prudente — un plafond oublié ne laisse pas monter une rune sans fin —, et
> `"minFusionRank": 1` ; il ne porte plus ni `pools` ni `stackable`. Depuis la vague 3,
> il gagne `"binary": false`, refusé à vrai avec un `maxLevel` autre que 1 par le modèle ; les
> bornes neuves d'E3 vivent elles aussi au modèle — `mastery.floor` (`PassiveData.fromJson`),
> `requiresHpBelowPercent` et les valeurs des quatre actions d'événement (`EventChoice.fromJson`,
> `EventAction.fromJson`) —, et les trois `effectType` de relique, les quatre types d'action,
> `raiseRuneCap` et `raisableRune` entrent par les vocabulaires, sans code
> ([ADR-107](../_adr/ADR-107-trouvaille-et-progression.md)) ; `xp_curve.json` reste hors de
> l'éditeur, comme `audio.json`. Le gabarit de carte a perdu `baseMaxForgeUpgrades`. `color` et `icon` d'une rune sont des noms que `runeColors` et `runeIcons`
> (`lib/ui/widgets/forge/rune_style.dart`) traduisent ; un nom inconnu y retombe sur du gris.

### 19.3. Le pipeline de validation

L'écran juge d'abord les **fautes de conversion** du document (`EditorDocument.conversionFaults`,
« 1a » n'est pas un entier) et celles de la recette de classe. Puis `fillPlaceholders`
(`placeholder_filler.dart`) complète la prose vide en `[À REMPLIR] <id>` — et, **en création
seulement**, la mécanique vide par le gabarit : en modification, le fichier fait foi. Sans cette
complétion préalable, le contrôle bilingue refuserait exactement ce qu'elle fournit.

`EntityValidator.validate` (`entity_validator.dart`) s'arrête ensuite au **premier** contrôle en échec :

1. **Identité** — convention d'`id`, fichier déjà présent (création) ou absent (modification), doublon dans le registre
2. **Syntaxe** — le JSON décode en objet
3. **Clés** — interdites (celles que le répertoire impose), `id` redéclaré différent, requises
4. **Énumérations**, chemins imbriqués compris
5. **Vocabulaires** — usage de la catégorie sur le disque, fichier édité compris, plus le gabarit (`vocabularyOf`, `known_values.dart`)
6. **Couleurs** `#RRGGBB`
7. **Bilingue** — `_fr` et `_en`
8. **Références** — contre le registre **uni aux `pendingIds`**, sautées si le registre est nul
9. **Ressources** — `sfx` déclaré dans `audio.json` ou importé ; import copiable (source, extension, identifiant neuf, destination libre) ; image obligatoire, ou optionnelle et déclarée, présente
10. **Signatures** — bijection `skills` ↔ `skills/` **lue sur le disque** (`_signatures`, vague 4) ; une carte neutre qui porterait un propriétaire est refusée
11. **Construction** — le vrai `fromJson` ne lève pas

**`pendingIds` : ce que la même transaction va écrire.** `Map<EntityCategory, Set<String>>`, uni au
registre par `_idsOf` **pour la famille 8 seulement**. Une recette écrit la classe, puis un passif
qui la nomme : au moment où ce passif est jugé, la classe n'est ni dans le registre chargé au
démarrage, ni sur le disque. L'unicité (famille 1) lit `_registryIdsOf`, le registre **seul** —
sans quoi un brouillon se comparerait à son propre identifiant et se déclarerait doublon de
lui-même. Registre nul ⇒ contrôle sauté : une référence ne se juge **jamais** sur les seuls
pendants, qui ne couvrent qu'une partie de la catégorie
([ADR-100](../_adr/ADR-100-console-de-contenu-vocabulaire-du-moteur-et-ident.md), D4).

### 19.4. L'écriture transactionnelle

`EntityWriter.writeAll` (`entity_writer.dart`), dans cet ordre : dossiers, ressources importées,
`audio.json`, puis chaque entité.

- **Une pile de rollback partagée** par tous les brouillons et imports d'un geste : fichier créé →
  supprimé, fichier modifié → contenu d'origine rendu.
- **Import sur une destination existante** : copie de sauvegarde `<destination>.editor-backup`
  avant, restaurée sur échec, retirée **au mieux** après succès — une sauvegarde verrouillée ne
  transforme pas un geste abouti en échec, et `*.editor-backup` est ignoré par git.
- **Un son importé est déclaré dans `audio.json` par insertion textuelle** (`insertSound`,
  `audio_catalog.dart`) : le fichier est aligné à la main. Le résultat décodé doit valoir
  l'original plus l'entrée, sinon l'insertion lève et tout se défait.
- **Signature = deux écritures** : son fichier, et son `id` ajouté (trié) au `skills` de
  `class.json` (`_registerSignature`, vague 4).
- **Classe = dossier + `skills/` vide** : `referential_integrity_test` appelle `listSync()` sur
  `skills/` sans garde.
- **Image placeholder copiée si absente et sans import** (`assets/placeholders/images/`) ; l'icône
  d'une classe ne l'est que si le corps porte `iconPath`.
- **`tool/sync_assets.dart` lancé une fois, en fin de geste** ; son échec est signalé, l'écriture
  est conservée.

`ClassRecipe` (`class_recipe.dart`) transforme « une classe et ses signatures »
(`ClassRecipe.signatures`, des `SignatureInput` depuis la vague 4) en une
liste de brouillons pour un seul `writeAll` ; `faults()` refuse deux signatures de même `id`.
Elle écrit **trois** sortes de brouillons, dans cet ordre imposé : la classe, **un passif de
départ**, puis les signatures. Le passif porte l'identifiant de la classe — dérivé, jamais saisi,
même doctrine qu'`iconPath` — et `"classes": ["<id>"]`, sans quoi il serait ouvert à toutes les
classes. Sans lui, une classe créée n'avait aucun passif disponible : choix vide à la sélection,
et `referential_integrity_test` rouge *après* écriture des fichiers.

> [!NOTE]
> **Angles morts connus** : le rollback ne défait ni les dossiers ni les images placeholder ; le
> registre ne voit pas ce que la session vient d'écrire — `pendingIds` ne couvre que la
> transaction **en cours**, une écriture précédente demande toujours un redémarrage à chaud ; une
> valeur de vocabulaire fautive déjà sur le disque passe en modification ; un son remplacé reste
> sur le disque ; une liste vide (`statRules` d'une classe neuve) donne un champ « JSON brut » et
> non un formulaire, faute d'élément-modèle découplé du gabarit.

### 19.5. L'interface

Formulaire inféré du document, habillage « éditeur » et contrat de choix :
[`_patterns/19-5`](19-5-editeur-de-contenu-interface.md).

### 19.6. Après l'écriture

Création comme modification → **redémarrage à chaud** (`WriteReport.createdEntity` ne change que
le libellé). Pour une création, `pubspec.yaml` modifié compris, c'est vérifié à la main le
2026-09-14 (commit `35e4a9f`).

### 19.7. Tests du moteur

| Emplacement | Couvre |
|:---|:---|
| `test/unit/content_editor/` (14 fichiers + `fixtures.dart`, **re-compté le 2026-09-20**) | Racine, table, brouillon, complétion, validation, écriture et rollback des imports, catalogue, valeurs connues, recette, document, chemins, inférence, `audio.json` |
| `test/unit/stat_rule_vocabulary_test.dart` | Chaque nom exposé par `StatRule` se relit par son `fromJson`, et la parité énumération ↔ vocabulaire est asservie : le descripteur ne peut pas diverger du parseur |
| `test/unit/content_editor/shipped_entities_round_trip_test.dart` | Chaque fichier livré, relu comme l'écran le relit, passe la validation et recompose exactement l'original |
