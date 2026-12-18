---
description: The hero selection screen (P-05 wave 4 bis) — one screen chooses the class, its passive and the five-card starter deck, replacing ClassSelectionScreen and StarterDeckDraftScreen; a pure HeroSelection state behind the repository's first AutoDisposeNotifier (NotifierProvider.autoDispose), watched by the screen; a 1920 × 1024 scene scaled by one factor k, centred and snapped to the physical pixel, falling back to a single scrolling column under k = 0.6; the combat sprite drawn by the board's crisp-scale rule; a passive's icon and Mastery unit carried by its JSON; the tutorial left untouched
---

# ADR-128 — L'Écran de Sélection du Héros

### Statut

✅ Accepté — 2026-12-02 (P-05, le bestiaire ; décisions du propriétaire **B146 à B153** au
[cadrage](../../docs/possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md), §1.14, données
les 01 et 02/12 sur les maquettes, et **B154 à B163**, §1.15, tranchées le 02/12 sur maquettes —
« Tout recommandé »). **Vague 4 bis du [chantier du bestiaire](../../docs/chantiers/chantier_bestiaire/README.md),
la sélection du héros, seconde partie de la vague 4 (B146) — livrée sur la branche
`feat/v0.6.4-bestiaire-tier-1`, en attente du test, de la PR, de la fusion et du tag du
propriétaire.** Rien n'en est dans `main`. Ce n'est pas du bestiaire : un écran du jeu, placé dans
ce chantier pour sortir avec la vague 4.
[Fiche de vague](../../docs/chantiers/chantier_bestiaire/vague_4bis_selection_du_heros.md) ;
[spec](../../docs/superpowers/specs/2026-12-02-p05-selection-du-heros-design.md) (arbitrages A1 à
A23, O1 à O4, quatre tours, un arrêt sur dix questions P et la correction V3-1, levés le 02/12) ;
[plan](../../docs/superpowers/plans/2026-12-02-p05-selection-du-heros.md) (D1 à D13, PO1 à PO3, deux
tours) ; [compte rendu](../../docs/superpowers/reports/2026-12-02-bestiaire-vague-4bis-compte-rendu.md),
ouvert. Code `8d4ee8bb`..`8ff66c02` (onze commits), sur le plan `95f13180`. Leurs motifs ne se
recopient pas ici.

**Amende [ADR-099](ADR-099-choix-du-passif-et-conditionnement-des-recompenses.md), point 4** : le
choix du passif garde sa règle — tous les passifs que `availablePassivesFor()` rend, sans
`take(3)` —, mais il ne part plus avec la run par `StarterDeckDraftScreen(passive:)` : l'écran
qui le porte est la sélection du héros, et la run naît d'un seul geste. **Complète
[ADR-090](ADR-090-identite-visuelle-de-classe-portee-par-la-donnee.md)** : l'identité d'une classe
se lit toujours dans sa donnée (`ClassIdentity`), mais l'illustration `classCard` quitte cet écran au
profit du sprite de combat (B148). **Complète
[ADR-125](ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)** : la règle de netteté de
B105 sert hors du plateau, par une fonction partagée, le combat inchangé (PO3, B158).

**Testé et validé par le propriétaire le 2026-12-02** (24 tests sur 24 ; le titre des cartes étroites
sous le médaillon accepté tel quel, T3, option a). **Fusionné dans `main` le 2026-12-02 par la PR #66**
(`e2ccab96`), avec la vague 4 entière, et **tagué `v0.6.4`** — constaté le 2026-12-03 à la porte
d'entrée de la vague 5. Clos. Le 2026-12-03, hors vague, les trois héros passent **de dos au combat** et
gardent leur sprite de face dans les menus : `portraitSprite` (`portrait.png`), optionnel, lu par
`HeroData.menuSprite`, qui retombe sur `combatSprite` ; cet écran dessine `menuSprite`.

### Contexte

Commencer une partie prenait deux écrans. `ClassSelectionScreen` (883 lignes) montrait une carte
par classe — l'illustration, les statistiques, les signatures en tuiles compactes, les passifs
dépliés au choix, l'inclinaison au survol — puis poussait `StarterDeckDraftScreen` (288 lignes), le
draft à deux quotas d'[ADR-112](ADR-112-forme-c-un-lot-de-cartes-par-passif.md) sous
`CardDraftLayout`, avec son retour. Le joueur choisissait son passif sans voir les cartes qu'il
ouvrait, et revenait en arrière pour en changer. Les maquettes du 01/12 ont réuni les trois
choix sur une page ; le propriétaire a retenu l'une d'elles (B147 à B152). Le tutoriel partageait
deux pièces avec ces écrans, `ClassPassiveList` et `StarterDraft` — le remède de fidélité de P-45.

### Décision

1. **Un seul écran, `HeroSelectionScreen`, choisit le héros, son passif et son deck** (B147) :
   trois colonnes — la liste des classes (médaillon, nom, orientation), la fiche de la classe
   choisie, le deck. Il remplace les deux écrans. La règle du deck de départ ne change pas : cinq
   cartes, deux du lot du passif coché et trois neutres, par `StarterDraft` (B152). **La run ne naît
   qu'à « Entrer dans l'Umbra »** : rien n'est engagé avant ce geste.
2. **La fiche** : le héros en pied, son sprite de combat sur le tiers gauche (B148), ses pieds au
   centre de son ombre (B158) ; dessous, le nom, l'orientation, la phrase de la Puissance et la règle
   de stat de la classe (B162). Les statistiques en petites cartes, icône, valeur et nom (B149 ; les
   PV et le Mana toujours, les autres quand elles ne sont pas nulles, comme ADR-099 point 6). Les
   passifs en cartes côte à côte, toutes à la hauteur de la plus haute (B150, A3). Les signatures en
   tableau de quatre colonnes, juste dessous (B151).
3. **L'état de l'écran est une valeur pure, `HeroSelection`** (A4, A5) : le registre, les classes
   triées, la classe, ses passifs, le passif coché, le draft et les cartes prises dans l'ordre de
   prise. Ses transitions : **changer de passif ou de classe** retire les cartes de l'ancien lot et
   garde les neutres prises, dans leur ordre, jusqu'au nouveau quota — la nouvelle classe a son
   premier passif coché (B152, B155) ; **`toggle(card)`** rend la sélection et l'issue du geste,
   prise, rendue ou refusée (D1). Une carte se reconnaît à son `id`, jamais à son identité : le
   registre de test et le vrai construisent des instances distinctes.
4. **Derrière elle, le premier `AutoDisposeNotifier` du dépôt** :
   `heroSelectionProvider = NotifierProvider.autoDispose<HeroSelectionNotifier, HeroSelection>`.
   L'état d'un écran vit le temps de l'écran : une sélection neuve à chaque ouverture, sans remise à
   zéro écrite à la main. **L'écran l'observe (`ref.watch`)** : lu dans un geste sans observateur, le
   fournisseur renaîtrait vide. `HeroSelectionNotifier` est aussi le premier contrôleur à lire
   `gameDataLoaderProvider` (`requireValue`). **`startRun()` rejoue les trois appels de l'écran
   d'avant, dans leur ordre** — `clearDeck`, `startNewRun(hero, passive, signatures)`,
   `initializeStarterDeck` — et refuse un deck incomplet ; la navigation reste à l'écran. Les
   contrôleurs de run gardent leurs fournisseurs persistants ; l'`autoDispose` est réservé à un état
   qui n'appartient qu'à un écran.
5. **La scène mise à l'échelle par un seul facteur `k`** (A1) : une scène de référence de
   1920 × 1024 sous l'en-tête, `k = min(largeur / 1920, hauteur / 1024)`, centrée et calée sur le
   pixel physique (`snapToPhysical`, D5). **Trois colonnes tant que `k ≥ 0,6`** — la fenêtre
   maximisée d'un 1080p à 100 % et à 125 %, la fenêtre restaurée de 1280 × 720 ; **en dessous, une
   seule page qui défile** (`HeroSelectionNarrow`) : la liste en bandeau, la fiche, le deck, le
   bouton et son compteur fixés en bas (A2, B154). Les règles de mise en page sont des fonctions
   pures sous `lib/game/systems/` (`hero_selection_layout.dart`).
6. **Le portrait suit la règle du plateau** (B158) : `t = k × devicePixelRatio`, l'entier le plus
   proche quand il en est à 10 % près — net, dessiné sans lissage —, `t` lissé sinon ; en page
   étroite, net seulement si le sprite à `n` tient dans sa zone. La règle est **une** fonction,
   `nearestCrispScale` (`board_unit.dart`), que `BoardUnit.of` lit désormais aussi (PO3). Les pieds
   se lisent sur les dimensions de l'image et `spriteGroundMargin`, sans décoder ses pixels.
7. **L'icône et l'unité de Maîtrise d'un passif sont de la donnée** (A7, A10, B156) : `icon`, un nom
   du vocabulaire d'`effectIcons`, **exigé** par `PassiveData.fromJson` ; `mastery.unit_fr` /
   `unit_en`, **exigés** dans le bloc `mastery`. Les neuf fichiers de `passives/` les portent ;
   l'éditeur de contenu les connaît (`icon` requis et de vocabulaire, `unit_*` dans le gabarit).
   **La valeur avec la Maîtrise** se calcule dans le modèle, `PassiveData.masteryValues(points)` —
   la base et la valeur maîtrisée, plancher compris (A6) — et se lit « 2 → 3 Armure » ; **à Maîtrise
   de départ 0, la carte garde la phrase d'aujourd'hui** (`describeMastery`, B161). Le choix entre
   les deux est une fonction pure, `passiveMasteryLine`.
8. **La pastille « quand »** dit le déclencheur en une phrase courte (B157) : des clés
   `passiveTrigger*` neuves, une par déclencheur, les libellés des reliques intacts (A9) ; son icône
   vient d'une table du code, un `switch` exhaustif sur `RelicTrigger` (A11, D13).
9. **L'icône d'une signature dans le tableau est celle de la sorte de son premier effet**, lue par
   `EffectKind.of`, jamais par `effect.type` (B163, D2) : *Posture de Rage* donne `status:might`.
10. **Le retrait** (A14 à A16) : `ClassSelectionScreen` et `StarterDeckDraftScreen` partent avec ce
    que seuls ils lisaient — la tuile compacte de `SignatureTile` (le dictionnaire garde la version
    détaillée, seule restante), le retour `onBack` de `CardDraftLayout` (que seul l'écran du boss
    emploie encore), les clés ARB de l'ancien écran. Les trois entrées — l'accueil, la run de debug,
    « Changer de classe » à la mort — ouvrent l'écran neuf.
11. **Le tutoriel est laissé à part** (B153, O1) : ses écrans du choix de la classe et du deck
    restent, avec `ClassPassiveList` et `StarterDraft` à leur API d'aujourd'hui ; la vague ne touche
    aucun fichier de `lib/tutorial/`, commentaires compris. **Le tutoriel ne ressemble donc plus à
    l'écran réel** — accepté, et mis à la file pour une reprise.
12. **L'écran joue la musique du menu** ; celle de la carte commence quand la carte s'ouvre (B159).
    Un emplacement vide du lot porte le nom du passif coché (B160).

### Preuves dans le code

| Décision | Fichiers |
|:---|:---|
| L'écran, ses trois entrées | `lib/ui/screens/hero_selection_screen.dart`, `home_screen.dart`, `lib/ui/widgets/hud/death_overlay.dart` |
| Les colonnes et la page étroite | `lib/ui/widgets/hero_selection/` — `class_rail.dart`, `class_medal.dart`, `hero_sheet.dart`, `hero_portrait.dart`, `passive_card.dart` (dont `EqualHeightGrid`, D7), `signature_table.dart`, `hero_deck_column.dart` (`tapDeckCard`, `enterUmbra`), `hero_selection_scene.dart`, `hero_selection_narrow.dart` |
| L'état pur | `lib/game/systems/hero_selection.dart` — `HeroSelection`, `CardToggle`, `heroStats`, `signatureKind` |
| Le contrôleur `autoDispose` | `lib/game/controllers/hero_selection_controller.dart` |
| La scène, le seuil, le portrait | `lib/game/systems/hero_selection_layout.dart`, `nearestCrispScale` dans `lib/game/systems/board_unit.dart` |
| L'icône et l'unité | `lib/models/data/passive_data.dart` (`icon`, `PassiveMastery.unitFr`/`unitEn`, `masteryValues`), `assets/data/passives/*.json`, `lib/ui/widgets/effect_style.dart` (sept noms neufs), `lib/services/content_editor/entity_descriptor.dart` |
| Les textes de la carte de passif | `lib/game/systems/passive_card_texts.dart` (`passiveTriggerLabel`, `passiveMasteryLine`, `pickCountWord`), `lib/l10n/app_fr.arb`, `app_en.arb` |
| Le retrait | `class_selection_screen.dart` et `starter_deck_draft_screen.dart` supprimés ; `lib/ui/widgets/signature_tile.dart`, `lib/ui/widgets/draft/card_draft_layout.dart` |
| Les tests (calculs, données, contrôleur — [ADR-113](ADR-113-les-tests-gardent-les-calculs-et-les-donnees.md)) | `test/unit/hero_selection_test.dart`, `hero_selection_controller_test.dart` (l'`autoDispose` écouté puis relâché), `hero_selection_layout_test.dart` (la limite de netteté encadrée), `passive_card_texts_test.dart`, `passive_data_test.dart`, `referential_integrity_test.dart` (l'icône et l'unité de chaque passif livré), `content_editor/entity_descriptor_test.dart` |

**2335 tests** (2284 à l'ouverture de la vague), `dart analyze` propre — **vérifié le 2026-12-02**,
sur la branche à `7d26801b`. Aucun test d'écran neuf.

### Conséquences

- **Ajouter une classe ne réorganise pas l'écran** : la liste l'accueille, sa fiche se lit dans sa
  donnée. **Ajouter un passif** demande son `icon` et ses `unit_*` dans son fichier, et rien d'autre
  — un nom d'icône hors d'`effectIcons` rougit `referential_integrity_test`.
- **L'`autoDispose` a un piège** : un `ref.read` sans `ref.watch` sur le même fournisseur le recrée
  vide. Le prochain état d'écran qui en prend un observe son fournisseur dans `build`.
- **Le tutoriel diverge de l'écran réel** (B153) : ses étapes 02 et 03 gardent les cartes de classe
  et la grille ; `ClassPassiveList.isMobile` n'a plus d'appelant pour sa branche `false` (A15) ; ses
  commentaires nomment encore les écrans retirés. Une reprise du tutoriel sur ce nouvel écran est à
  la file (compte rendu §4).
- **Un défaut connu, laissé au propriétaire** : dans la colonne du deck, une carte fait 94 ou 100 px
  de large et son titre déborde sous le médaillon de coût et la coche ; trois options au compte
  rendu §0, à trancher au test puis dans une session de correction.
- **Risques connus** : la fenêtre maximisée d'un 1080p à 125 % lisse le héros à ×0,90, à un pixel de
  la limite (V3-1, B158) ; la page étroite n'a pas de largeur maximale (M14) ; rien n'a été vu sous
  Windows ni au doigt — le jeu a été vu dans un build web de debug.
- **La sauvegarde ne change pas** : l'écran n'écrit rien avant `startRun`, qui appelle les mêmes
  méthodes qu'avant.
