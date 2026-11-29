# P-05 vague 3 bis — la mise en scène, partie 2 : la bascule — Plan d'implémentation

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:subagent-driven-development (méthode fixée par l'orchestrateur). Steps use checkbox (`- [ ]`) syntax for tracking. **Pas de worktree** : le checkout principal, sur la branche existante ; l'étape `finishing-a-development-branch` du sous-skill est sautée. La revue d'ensemble de fin a pour base le commit où ce plan commence (orchestration §3.5), non `git merge-base main HEAD`.

**Goal :** basculer le combat sur la scène neuve — les ennemis et le héros nus, au sol, sur l'arène des pins, posés en arc par le moteur, leurs ornements au-dessus de la tête, leur silhouette cernée et touchée au masque, deux fiches qui agrandissent sur place, les signatures en médaillons, une interface sans panneau et une main qui se range — en lisant les calculs et la donnée que la partie 1 a laissés, et en retirant ce que la vague 2 a construit et qui ne sert plus.

**Architecture :** Flame dessine tout ce qui appartient au plateau et que le voile estompe (A1) : l'entité composée (`CombatEntity` ancrée aux pieds, `SilhouetteFx` qui est la créature et dessine ses canaux, un calque d'ornements en px réf), l'arc (`LayoutSystem` sur `placeOnArc`), la profondeur, les médaillons. Flutter garde l'interface (`CombatHud`, les deux panneaux de fiche, les infobulles, le détail d'une signature). Flame annonce par rappels, Flutter répond par setters ; aucun état Riverpod neuf. Les calculs neufs restent sous `lib/game/systems/`, purs.

**Tech Stack :** Flutter 3.41.6, Flame 1.38.2, Riverpod 2.x, `flutter_test` ; Aseprite 1.3.18.6 en ligne de commande et Python 3.14.3 (Pillow 13.0.0) pour l'export (`art_src/tools/export_jeu.py`, options de la partie 1).

**Spec :** `docs/superpowers/specs/2026-11-29-p05-mise-en-scene-design.md` — §13, « Partie 2 — la bascule », tâches 2.1 à 2.9, et ce qu'elles mettent en œuvre : §1 (B94 à B127, A1 à A32), §2, §3, §4, §5, §6, §7, §8, §9, §10, §11, §12, §14, « Pour le Review Focus du plan » ; ses vérifications, `docs/superpowers/specs/2026-11-29-p05-mise-en-scene-design-verifications.md` §3 et §4.4. **Ne rouvrir aucun de ces arbitrages.** Décisions : le cadrage `docs/possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md` §1 (B118 à B127, §1.11). Modèle de forme et prédécesseur : `docs/superpowers/plans/2026-11-29-p05-mise-en-scene-partie-1.md` ; ce que sa revue d'ensemble porte ici : `docs/superpowers/reports/2026-11-29-bestiaire-vague-3bis-compte-rendu.md` §2.3 (S1, S2) et §4.

Branche : `feat/v0.6.3-langage-des-intentions`, sans en créer, un commit par tâche. **Base de tests : 2196** (`flutter test` sur la branche, relevé par l'orchestrateur après la partie 1). **Base de code : `8ecd93df`**, la partie 1 implémentée et son compte rendu ouvert. Toute référence `fichier:ligne` est lue le 29/11 sur `8ecd93df` ; les fichiers que la partie 1 n'a pas touchés gardent les lignes que la spec cite (lues sur `82844357`, `git diff --stat 82844357 8ecd93df -- lib` ne les nomme pas) — `heros_draft_game.dart`, `hero_data.dart`, `game_data_registry.dart`, `game_data_service.dart`, `signature_bar.dart` et `enemy_intents_panel.dart` ont bougé, et ce plan cite leurs lignes d'aujourd'hui. Total attendu à la fin : **2155**.

**Ordre d'exécution : 1 → 2 → … → 12**, chaque tâche lisant la précédente.

| Après la tâche | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `flutter test` | 2197 | 2199 | 2202 | 2206 | 2138 | 2153 | 2155 | 2153 | 2155 | 2155 | 2155 | 2155 |
| Tâche de la spec (§13) | S1 | 2.1 | 2.1 | 2.1 | 2.1 + 2.2 | 2.3 | 2.4 | 2.5 | 2.6 | 2.7 | 2.8 | 2.9 |
| À risque (code en entier) | — | oui | oui | oui | oui | oui | — | oui | — | — | — | — |

---

## Contraintes globales

Recopiées du fichier d'orchestration (`docs/possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md` §3.5) ; elles valent pour chaque tâche :

- `dart analyze` rend `No issues found!` et `flutter test` est entièrement vert **à la fin de chaque tâche**.
- Ne rien pousser, n'ouvrir aucune PR, ne rien commiter sur `main`, n'invoquer aucun skill de livraison — ni `finishing-a-development-branch`, ni `patch-notes-writer`, ni `memory-bank-sync`.
- **Jamais `dart format`** ; Write / Edit plutôt que heredoc.
- Les fichiers que `flutter` régénère sont suivis par git — `macos/Flutter/GeneratedPluginRegistrant.swift`, et sous `linux/flutter/` et `windows/flutter/` les `generated_plugin_registrant.*` et `generated_plugins.cmake` : ne jamais indexer leur modification (**`git add` par chemin, jamais `git add -A`**), les restaurer par `git restore` s'ils apparaissent modifiés. Ne jamais indexer `docs/.obsidian/workspace.json`.
- Après toute retouche d'un fichier ARB : `flutter gen-l10n`, et les trois `lib/l10n/app_localizations*.dart` régénérés entrent dans le commit (Tasks 4, 5, 6, 8, 10).
- Après une suppression ou un déplacement sous `assets/` : **supprimer `build/unit_test_assets`** (PowerShell : `Remove-Item -Recurse -Force build/unit_test_assets`) avant de croire un `real_bundle_load_test` rouge — `flutter test` ne purge jamais ce dossier. La partie 2 en supprime : `tier_frames.json`, `frames/`, les trois `window_<n>.png` (Task 5) ; elle en remplace : les quatre `sprite.png`, le `combat.png` de la forêt (Task 2).
- Tout texte joueur d'un JSON porte `_fr` et `_en` (aucun n'est ajouté) ; un id est le nom de son fichier, en `snake_case` ; **un dossier qui apparaît ou disparaît sous `assets/` demande `dart run tool/sync_assets.dart`** (Task 5 : `assets/data/frames/` part), puis `--check` rend 0.
- Les trois couches de `CLAUDE.md` ne se mélangent pas : `lib/game/` n'importe rien de `lib/ui/` (D13), les calculs sous `lib/game/systems/` n'importent ni Flame ni widget (exception nommée d'A16, `intent_texts.dart`). **Pas de code sans lecteur** : un symbole qu'une tâche crée et que la suivante lit n'a que ses tests pour lecteurs entre les deux (l'intervalle de la spec §13, borné au plan) ; la Task 12 vérifie qu'il n'en reste aucun. Pas de code mort, pas de bloc commenté.
- **Aucun test d'écran neuf** (ADR-113, D77) : aucun `testWidgets(` ajouté à un fichier commité ; les calculs, les données, les contrôleurs, les composants Flame non montés. Les trois tests **jetables** des Tasks 5, 6 et 8 ne sont jamais commités (`git status` les montre non suivis ; supprimés avant le commit).
- Commits en français, `type(portee): message`, sans accents ni apostrophes, terminés par la ligne `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Ne toucher ni à `assets/data/patch_notes.json`, ni au champ `version:` de `pubspec.yaml`, ni à `site/` : ils appartiennent à `patch-notes-writer`.
- **Aucune règle de combat ne change** : `git diff 82844357 -- lib/game/controllers lib/game/services` reste vide ; `lib/models` ne change que sous `lib/models/data/` et dans `enemy_instance.dart` (§14).

Ce que la partie 2 change à celles de la partie 1 : elle **retire** (spec §4.5, re-mesuré en Task 12) — `creature_fit.dart`, `window_background.dart`, `enemy_row.dart`, `board_scale.dart`, `tier_frame_data.dart`, `tierFrameFaults`, `target_outline.dart`, `charge_halo.dart`, `health_bar.dart`, `enemy_health_bar.dart` (renommé), `player_health_bar.dart`, `combat_side_panels.dart`, `combat_bottom_hud.dart`, `turn_control_panel.dart`, `status_effects_panel.dart`, `enemy_intents_panel.dart`, la bande de `SignatureBar`, le déroulé de `StatusTabs`, `StatusReadout.subtitle`, la table des cadres et ses images, les fonds de fenêtre, et leurs tests ; elle **ajoute** des clés ARB (`heroHpBar`, `signatureReady`, `signatureRechargeIn`, `drawPileLabel`, `discardPileLabel`) et en retire vingt-cinq (§7.6).

## Review Focus

Les cinq modes d'échec de la partie 2 qu'aucun test du dépôt ne garde encore, choisis dans « Pour le Review Focus du plan » de la spec et dans ses vérifications (§3, §4.4) ; chacun a son test dans la tâche nommée. Les autres trous sont confiés un à un à leur tâche, ligne « Trous confiés ».

1. **Une entité qui naît avant ses métriques** (spec, Review Focus ; A2) : `HerosDraftGame.onLoad` ajoute aujourd'hui `StateSyncSystem` avant `images.loadAll` (`heros_draft_game.dart:451-456`) ; la créature, sa zone et l'arc liraient un cache vide. → **Task 5** : `onLoad` lit les images et les métriques avant d'ajouter les systèmes ; `un prechargement qui echoue ne cree aucun systeme` et `metricsOf leve pour un sprite hors de creatureSprites` (commités) ; le test jetable monte le jeu et lit les pieds de chaque ennemi.
2. **Les ornements à la mauvaise échelle** (§5.5, Review Focus « sous la réduction et la fiche », « six ennemis ») : à `k` < 1 ils doivent rester à `s` (le calque à `1/k`), sauter avec l'entité, se masquer de l'ouverture de la fiche à la fin de son retour, et l'entité ouverte valoir `s·inspectionFactor`, non `s·k·inspectionFactor`. → **Task 5** (`l ennemi au repos est a s fois k, un boss aussi`, qui lit aussi le calque à `1/k`) et **Task 6** (`l echelle de la fiche est s fois inspectionFactor, k ne compte pas deux fois`, `les ornements restent masques de l ouverture a la fin du retour`) ; les deux tests jetables, six ennemis construits en 1920 × 1009.
3. **Survol, appui et lâcher qui désignent deux ennemis** (A27) : sur deux zones qui se chevauchent, les trois chemins prennent le dessiné par-dessus, sauf dans le tiroir ouvert, qui appartient à son ennemi. → **Task 5** : `entity_hover_test` (`deux zones qui se recouvrent : la dessinee par-dessus, meme courante`, `le tiroir ouvert de la courante l emporte sur la zone dessinee par-dessus`) et `HerosDraftGame.enemyAt`, seul arbitre de l'appui et du lâcher.
4. **L'appui long sur les pastilles** (§5.9, Review Focus) : l'enchaînement `onTapDown`, `onLongTapDown`, `onTapUp` de Flame, la rétention du pointeur avant le `Listener` de `GameScreen` (`game_screen.dart:589-595`), qui fermerait la fiche au même appui. → **Task 6** : `l appui sur les pastilles retient le pointeur, la fiche s ouvre au relache sans appui long` et `l appui long sur les pastilles annonce l infobulle et n ouvre pas la fiche`.
5. **Les médaillons sous le voile et sous la main** (A11, B119, Review Focus) : leur priorité passe de 9 à 185 quand le voile se pose et revient quand il part ; un médaillon que la main couvre ne reçoit pas le survol (D25) ; la main est au repos sous une fiche et pendant le tour ennemi. → **Task 7** (`les medaillons passent au-dessus du voile pendant la fiche, puis dessous`, `le survol d un medaillon que la main couvre n ouvre pas son detail ; decouvert, il l ouvre`) et **Task 9** (`sous une fiche ou au tour ennemi, la main reste au repos`).

## Décisions du plan

Classe T, tranchées par l'arbre du §5 du fichier d'orchestration (« le brainstorm v3 » s'y lit « le cadrage », D1 à D76 s'y lisent B1 à B127). Aucune ne se voit hors de ce que la spec et ses maquettes fixent ; D17 reprend les mesures des maquettes que le texte de la spec n'écrit pas. D23 et D24 sont deux questions nées en écrivant, signalées P, que l'orchestrateur a reclassées T (filtre 1) ; D25 et D26, deux constats de la vérification que l'orchestrateur a tranchés.

- **D1 — Le découpage** (*filtre 8* ; le skill : une tâche, un cycle de test qu'un relecteur peut refuser seul). S1 en tête (Task 1). La tâche 2.1 en quatre : la donnée (Task 2), le peintre (Task 3), les ornements (Task 4), l'entité ; **2.1 et 2.2 se rejoignent dans la Task 5** — les cadres partent avec l'entité, et `placeRow` (`enemy_row.dart`) ne place que des cadres (`layout_system.dart:118-123`, `slotOf(enemy.frame)`) : l'entité sans cadre doit naître sur l'arc. Puis 2.3 → Task 6, 2.4 → 7, 2.5 → 8, 2.6 → 9, 2.7 → 10, 2.8 → 11, 2.9 → 12.
- **D2 — Une seule source pour la carte en main** (*filtre 5* ; S1). `hand_geometry.dart` porte `handCardWidth = 140`, `handCardHeight = 196`, `handCardShare = 0.88` et `handCardScaleFor(h)` ; `GameConstants.cardWidth` et `cardHeight` (`game_constants.dart:35-36`) les reprennent, et chaque `scaleFactor * 0.88` de `lib/` lit `game.handCardScale` (treize sites, Task 1).
- **D3 — `BoardUnit` garde son rapport de pixels** (*filtre 5* ; revue, §4). Le champ `devicePixelRatio` ; `toScreen` ne le reçoit plus. Et `boardTopGuard` reçoit `s:` et non `boardUnit:`, un nom que `BoardUnit` prend déjà (Task 5, son premier lecteur).
- **D4 — Ce qu'« en entier » écrit** (*filtre 8* ; la consigne de l'orchestrateur, ADR-108 D1). Dans les tâches à risque, le code de `lib/` est écrit tel que l'implémenteur le transcrit — un fichier neuf en entier, un fichier modifié par ses membres remplacés, chacun nommé ; les tests commités sont nommés avec leurs assertions ; le test jetable est écrit en entier. Les exports et les retraits sont des commandes. Le rejeu sur composants montés de 2.1 et 2.2 est le test jetable de la Task 5 (les Tasks 2 à 4 ne montent rien : leurs pièces n'entrent dans le jeu qu'à la Task 5), celui de 2.3 est à la Task 6, celui de 2.5 à la Task 8.
- **D5 — Le cache des métriques** (*filtres 1 puis 5* ; A2, Review Focus 1). `GameDataRegistry.creatureSprites` (les `spritePath` des ennemis, les `combatSprite` des héros) entre au constructeur de `HerosDraftGame` ; `onLoad` lit images et métriques **avant** d'ajouter `StateSyncSystem` ; `metricsOf(path)` lève sans repli.
- **D6 — L'ennemi reçoit ses métriques et sa marque à sa naissance** (*filtre 5*). `StateSyncSystem` lit `metricsOf`, `markFor` et la taille de la marque (`images.fromCache`) et les donne au constructeur : `LayoutSystem.repositionEnemies` place l'ennemi dans la même image, avant son `onLoad` (`state_sync_system.dart:189-197`).
- **D7 — Les ornements dans un calque, en px réf** (*filtres 5 puis 6* ; A8, §5.5). Chaque entité porte un `OrnamentLayer`, enfant posé sur sa couronne (`(feetX, top)` du canevas), d'échelle `s / restScale` (`1/k` pour un ennemi, 1 pour le héros) : une unité y vaut un px réf, le pixel de cadre y est à 2. Il suit les sursauts ; il se masque pendant la fiche (Task 6).
- **D8 — Une seule mort** (*filtre 5* ; Review Focus « l'opacité de mort »). `EnemyCard.playDeath()` remplace les deux copies (`heros_draft_game.dart:557-569`, `state_sync_system.dart:119-128`) : le fondu sur `SilhouetteFx` (qui porte l'ombre et les canaux), les ornements cachés, l'écrasement vers les pieds.
- **D9 — Le gel est un état de `SilhouetteFx`** (*filtre 5* ; A17, R7). `FrostVeil` (un objet, pas un composant) que l'entité tient comme elle tenait la gangue ; `releaseFrost()` le rend ; `shatter()` laisse place à `FrostShards`, les éclats de `frost_shell.dart`. `FrostShell` y devient la classe de ses constantes (couleur, opacités, montée, fondu).
- **D10 — L'ordre de B127 est un calcul pur** (*filtre 6*). `silhouetteLayers(...)` sous `lib/game/systems/silhouette_layers.dart`, lu par `SilhouetteFx.render`, testé ; de même `silhouetteRadius` (A24).
- **D11 — La fiche monte dans `CombatEntity`** (*filtre 5* ; A13). L'état ouvert, l'agrandissement, le retour, le rectangle et le masque des ornements y vivent une fois ; `EnemyCard` et `HeroCard` ne donnent que leur facteur.
- **D12 — La zone des pastilles** (*filtre 5* ; §5.9). Les rectangles des pastilles sont ceux qu'`EnemyCrest` dessine ; `EnemyCard` les lit pour `TapCallbacks` (`onTapDown`, `onLongTapDown`, `onTapUp`, `onTapCancel`).
- **D13 — Les médaillons ne lisent rien de `lib/ui/`** (*filtre 5* ; A1). `HerosDraftGame` reçoit `effectVisuals`, la fonction `effectVisualsOf` (`effect_style.dart`) close sur la table, et `classColor` (`ClassIdentity.colorOf`), au lieu de la table `effectIcons` qu'A29 nomme : le sens d'A29 tient (l'icône et la couleur viennent de `GameScreen`), sa lettre change.
- **D14 — La bande de `SignatureBar` part avec son renommage** (*filtre 8*). `signature_bar.dart` devient `signature_detail.dart` à la Task 7, qui retire `SignatureBar`, `signatureBandPlacement`, `_RenderSignatureBand` et `CombatTopBar.bandTop`, que seule la bande lit (`signature_bar.dart:30`).
- **D15 — Le HUD se compose dans `CombatHud`** (*filtres 5 puis 8*). Un widget, `lib/ui/widgets/hud/combat_hud.dart`, pose la barre du haut, l'orbe, le sceau, le compteur, les avertissements et les piles ; `GameScreen` le pose une fois, **hors de la `SafeArea`**, et le test jetable de la Task 8 le monte seul. Il se mesure sur `MediaQuery.sizeOf`, la taille de l'écran et du canevas de Flame : A15 ancre chaque élément « à un bord, à un coin ou au centre de l'écran », et `u` suit la hauteur du jeu. Dans la `SafeArea`, il se mesurerait sur l'écran (`SafeArea` ôte les marges de `MediaQueryData`, pas sa taille) mais se poserait dans la boîte rognée de ces marges : décalé du plateau sur un appareil qui en a.
- **D16 — Le coût d'une signature dans la fiche du héros** (*filtre 5* : aucune clé neuve). « nom · coût Mana » s'écrit `'${name} · $cost ${l10n.tooltipManaTitle}'` (« Mana » dans les deux langues).
- **D17 — Les mesures des maquettes que la spec n'écrit pas** (*filtre 1* : B108, la maquette fait foi). Pastille d'intention (`maquette_interfaces.py:76-86`, ×1,5) : hauteur 33, rayon 10, fond `(12, 10, 16, 235)`, liseré 2 de sa couleur, icône 22 centrée à 22,5 du bord, valeur 22 à 40,5, largeur `57 + texte`. Icône de statut (`maquette_statuts.py:40-48`). Languette (`maquette_interfaces.py:195-205`). Paire Puissance / armure (`:172-181`, police 17, émoji 19). Orbe, sceau, compteur, piles, icônes du haut (`:138-146`, `:249-280`). Couleurs `GOLD (118, 103, 52)`, `PANEL (20, 20, 30)`, `AMBER (255, 191, 64)`, `CYAN (0, 229, 255)`, `MUTED (169, 163, 180)` (`:24-25`).
- **D18 — Le haut de la pile du héros** (*filtre 8*). Les textes flottants du héros partent de `crown.y − 74` px réf, le haut de sa paire Puissance / armure (centrée à 62, haute de 24) : `heroStackAboveCrown = 74`.
- **D19 — Un seul état pour l'arbitre et la zone de la main** (*filtre 5* ; S2). `HandFrame`, pur, dans son propre fichier (`lib/game/systems/hand_frame.dart`, qui lit les poses de `hand_geometry.dart` : la boucle de §13 leur trouve ce lecteur), construit une fois par lecture depuis le compte, l'écran et la carte survolée ; `refreshHover`, le déclencheur de la main et `LayoutSystem` lisent le même (Task 9).
- **D20 — L'éclat d'un coup sur l'armure dure 0,26 s** (*filtre 8*) : la séquence de `shieldHitAnimation` (`combat_entity.dart:161-175`, 0,06 + 0,2 s), au bout de laquelle la bordure revenait.
- **D21 — La boucle des lecteurs de la partie 1 lit `pipRects` au lieu de `pipGap`** (*filtre 5*). `pipGap` ne se lit que par `pipRects`, dans son propre fichier (`ornament_layout.dart`) : la crête lit `pipRects`, et la boucle de §13, mécanique, le compte.
- **D22 — Les tests commités ne construisent aucun événement de Flame** (*filtre 5*). Les décisions d'un toucher vivent dans des méthodes du jeu — `handleHeroTap`, `pressIntentPips`, `longPressIntentPips`, `releaseIntentPips`, `tapSignature` — que les gestionnaires `TapCallbacks` appellent et que les tests appellent directement, comme `handlePlayerTargeting` aujourd'hui. Le survol de la souris aussi : `hoverAt(Vector2 pointer)`, que `onPointerMove` appelle (D25).
- **D23 — La phrase d'effet d'une charge du héros part avec le déroulé** (*filtre 1* ; reclassée T par l'orchestrateur, de P-a). Le retrait de `StatusReadout.subtitle` (spec §4.5) s'applique tel quel. B103 supprime le déroulé des statuts ; B113 fixe le contenu de la fiche du héros — ses altérations puis ses bonus : le nom, la valeur, la durée ; B34 ne donne une ligne de description qu'à la Faiblesse et au Vulnérable, et B106 dit que le contenu de la fiche ne change pas. La phrase d'effet d'une charge du héros (« −50 % de dégâts au prochain tour », « ce tour », le bonus de la Foudre chargée), que seule la languette déroulée montrait, part donc avec le déroulé ; `hint` ne la reprend pas, et `tabChargeBonus`, `tabChargeWeakenNext`, `tabChargeWeakenNow` partent avec `tabTurns` (Task 5).
- **D24 — Les trois textes d'illustration que §8 ne cite pas se réécrivent** (*filtre 1* ; reclassée T par l'orchestrateur, de P-b). « carte Héros » à `tutorial_play_card_widget.dart:192` et `:539`, et la légende « Le panneau réel (normalement en bas à droite) » à `tutorial_enemy_intents_widget.dart:129-130`, se réécrivent en Task 10 : B123 veut des visuels de la scène neuve, les laisser la contredirait. Leur texte reprend le vocabulaire des textes de §8 que le propriétaire a validés en B123 — « votre Héros » pour la carte, comme « Glissez la carte sur votre Héros, ou touchez-le ! » ; pour la légende, l'idée de « leur intention s'affiche au-dessus de leur barre de PV » —, en français et en anglais. Les trois chaînes sont écrites en dur dans leurs widgets (`isFrench ? '…' : '…'`, re-mesuré le 29/11), pas dans un ARB : elles le restent ; aucun test ne les lit.
- **D25 — Le médaillon ne reçoit le survol que de l'arbitre du jeu** (*filtre 5* ; tranchée par l'orchestrateur, constats P2-1 et 7.1). Flame livre un survol à tous les composants sous le pointeur (`pointer_move_dispatcher.dart:22`, flame 1.38.2) : un médaillon à `HoverCallbacks` ouvrirait son détail sous une carte de la main remontée qui le couvre (prouvé par une sonde montée). Le médaillon n'a donc pas de `HoverCallbacks` ; `refreshHover`, l'arbitre du survol de la main, désigne aussi le médaillon sous le pointeur, **seulement quand aucune carte de la main n'y est désignée** — la règle d'A27 : un seul arbitre, le dessiné par-dessus. L'appui long reste aux `TapCallbacks` du médaillon, que Flame donne déjà au dessiné par-dessus. La souris sortie de la fenêtre, `pointerLeft` relâche le médaillon désigné comme la carte et l'entité survolées (`onSignatureDetail(null)`).
- **D26 — `CardTooltipAnchor` est déclaré dans `hud_layout.dart`** (*filtre 5* ; tranchée par l'orchestrateur, constats P2-14 et 8.2). Le `typedef` vit dans le calcul pur que le jeu (Flame) et l'infobulle (Flutter) importent déjà ; `combat_tooltip_overlay.dart` n'importe plus `heros_draft_game.dart`, qui tirerait Flame dans l'interface.

## Ce que la re-mesure ajoute à la spec

Re-mesuré le 29/11 sur `8ecd93df` :

- **Juste** : les six fichiers de test qui partent et leurs 59 tests (`creature_fit_test` 3, `window_background_test` 3, `enemy_row_test` 21, `board_scale_test` 21, `tier_frames_test` 9, `target_outline_test` 2, comptés à l'exécution) ; le cache de Flame passe de 16 images à 20 ; les vingt sites d'ancrage de §5.12 ; la boucle des clés ARB écrit ses neuf clés.
- **Faux ou incomplet, sans arrêt** : `enemy_sheet_view_test` compte 12 tests et `status_readout_test` 18 (le rapport JSON de `flutter test` y ajoute `(setUpAll)` et `(tearDownAll)`, qui ne comptent pas) ; `heros_draft_game_targeting_test` 34 (sa boucle des cinq tiers) ; `test/widget/signature_bar_test.dart` ne porte plus que le test de `signatureBandPlacement` (1), qui part ; `enemy_intents_panel_texts_test.dart` ne porte plus que `intentsPanelMaxHeight` (3), qui part (Task 8) ; `game_data_loader_test.dart:325-334` refuse un registre sans `tier_frames.json` et part, `:337-350` ne lit que des clés factices ; `TierMarkCatalog` n'expose ni ses chemins ni rien que `imagesToPreload` puisse lire (D10 de la partie 1) : la Task 5 lui ajoute `paths` ; le doc-commentaire de `classCard` (`hero_data.dart:14-15`, « C'est elle que `HeroCard` affiche en combat ») devient faux, celui de `combatSprite` (`:18-22`) cite une tâche ; `art_src/docs/workflow_creature.md:353` exporte encore en `--taille 128x192`, et `art_src/docs/workflow_fond.md:38` décrit les fonds de fenêtre qui partent (Task 11).
- **Deux questions nées en écrivant, signalées P, reclassées T par l'orchestrateur** : D23 et D24.

## Carte des fichiers

| Fichier | Tâche | Rôle |
|:---|:---:|:---|
| `lib/game/systems/hand_geometry.dart` ; `game_constants.dart` ; `board_unit.dart` ; `heros_draft_game.dart:90-92`, `:357` ; `layout_system.dart` ; `card_animation_system.dart` ; `card_component.dart:503`, `:516` ; `card_animator.dart:92-93` ; `card_interaction_handler.dart:70` | 1 | La carte en main en une source ; `BoardUnit` et son rapport de pixels |
| `assets/data/enemies/*/sprite.png` (remplacés), `sprite_shadow.png` (neufs), `enemy.json` (`shadowPath`) ; `assets/data/locations/forest/combat.png` (l'arène) | 2 | Les sprites, les ombres, le décor |
| `lib/models/data/enemy_data.dart`, `lib/models/enemy_instance.dart`, `lib/models/data/hero_data.dart` (doc), `lib/services/content_editor/entity_descriptor.dart` | 2 | `shadowPath`, l'aller-retour, l'éditeur |
| `lib/game/systems/silhouette_layers.dart` *(neuf)* ; `lib/game/components/visual_effects/silhouette_fx.dart` *(neuf)* ; `frost_shell.dart` | 3 | Le peintre de silhouette, `FrostVeil`, `FrostShards` |
| `lib/game/systems/health_trail.dart` *(neuf)* ; `ornament_layout.dart` ; `lib/game/components/widgets/ornament_paint.dart` *(neuf)* ; `linear_progress_bar.dart` ; `entities/enemy_health_bar.dart` → `combat_health_bar.dart` ; `entities/enemy_crest.dart`, `hero_crest.dart`, `status_drawer.dart` *(neufs)* ; ARB (`heroHpBar`) | 4 | Les ornements |
| `combat_entity.dart`, `enemy_card.dart`, `hero_card.dart`, `status_tabs.dart` ; `heros_draft_game.dart` ; `state_sync_system.dart`, `layout_system.dart`, `entity_hover.dart`, `combat_visual_system.dart`, `card_animator.dart`, `card_interaction_handler.dart`, `status_readout.dart`, `game_constants.dart` ; `game_data_registry.dart`, `tier_mark_data.dart`, `location_data.dart`, `game_data_service.dart`, `hud_layout.dart` (`boardTopGuard`) ; `game_screen.dart:318` ; ARB ; retraits ; `test/unit/sprite_metrics_fixture.dart` *(neuf)* | 5 | L'entité composée, posée sur l'arc |
| `combat_entity.dart`, `enemy_card.dart`, `hero_card.dart`, `heros_draft_game.dart` ; `lib/ui/widgets/hud/{enemy_sheet_panel,enemy_sheet_view}.dart` ; `hero_sheet_view.dart`, `hero_sheet_panel.dart`, `sheet_health_bar.dart`, `intent_tooltip.dart` *(neufs)* ; `game_screen.dart` ; ARB | 6 | Les deux fiches, l'infobulle d'intention |
| `lib/game/components/signature_medallion.dart` *(neuf)* ; `heros_draft_game.dart` ; `state_sync_system.dart` ; `signature_bar.dart` → `signature_detail.dart` ; `combat_top_bar.dart`, `combat_side_panels.dart` ; `game_screen.dart` | 7 | Les médaillons, le détail |
| `lib/ui/widgets/hud/{combat_hud,mana_orb,end_turn_seal,draw_piles}.dart` *(neufs)* ; `combat_top_bar.dart`, `mana_indicator.dart`, `combat_tooltip_overlay.dart` ; `hud_layout.dart` ; `game_screen.dart` ; ARB ; retraits | 8 | L'interface sans panneau |
| `lib/game/systems/hand_frame.dart` *(neuf)* ; `layout_system.dart`, `card_animation_system.dart`, `heros_draft_game.dart`, `card_interaction_handler.dart`, `state_sync_system.dart`, `game_constants.dart` | 9 | La main au repos et remontée |
| `lib/tutorial/tutorial_data.dart`, `lib/tutorial/widgets/{tutorial_combat_overview,tutorial_play_card,tutorial_enemy_intents,tutorial_elements}_widget.dart` ; retraits ; ARB | 10 | Le tutoriel |
| `art_src/docs/workflow_creature.md`, `art_src/docs/workflow_fond.md`, `art_src/tools/README.md` ; `CLAUDE.md` | 11 | La documentation |
| — | 12 | La vérification finale |

---
### Task 1: La carte en main en une seule source, et `BoardUnit` qui garde son rapport de pixels

En tête, avant que le dessin de la main au repos ne s'y appuie (compte rendu §2.3, S1) : 196 et 0,88 sont recopiés dans `board_unit.dart:20-24` sans source commune ni test qui les relie. Comportement identique : aucune valeur ne change.

**Files :**
- Modify : `lib/game/systems/hand_geometry.dart` (ajouts) ; `lib/game/game_constants.dart:35-36` ; `lib/game/systems/board_unit.dart:20-24`, `:28-32`, `:40-55`, `:64-76` ; `lib/game/heros_draft_game.dart:90-92`, `:357` ; `lib/game/systems/layout_system.dart:22`, `:54`, `:58`, `:62` ; `lib/game/systems/card_animation_system.dart:44`, `:68`, `:93` ; `lib/game/components/card_component.dart:503`, `:516` ; `lib/game/components/visual_effects/card_animator.dart:92-93` ; `lib/game/components/widgets/card_interaction_handler.dart:70`
- Modify (test) : `test/unit/board_unit_test.dart` (le test `toScreen`, un test ajouté)

**Interfaces :**
- Produces — `hand_geometry.dart` : `const double handCardWidth = 140;`, `const double handCardHeight = 196;`, `const double handCardShare = 0.88;` (la carte en main, avant l'échelle de l'écran) ; `double handCardScaleFor(double logicalHeight) => handScaleFor(logicalHeight) * handCardShare;`.
- Produces — `GameConstants.cardWidth = handCardWidth`, `GameConstants.cardHeight = handCardHeight` (`game_constants.dart` importe `systems/hand_geometry.dart`, pur) ; `HerosDraftGame.handCardScale => handCardScaleFor(size.y)`. Les treize `scaleFactor * 0.88` de `lib/` (listés en Files) deviennent `game.handCardScale` (ou `cardComponent.game.handCardScale`), le facteur qui suit restant écrit (`* 1.25`, `* GameConstants.cardHoverScale`, `* factor`).
- Produces — `BoardUnit` : `final double devicePixelRatio;` au constructeur (`const BoardUnit({required this.s, required this.crisp, required this.devicePixelRatio})`) ; `Offset toScreen(Offset ref, {required double screenWidth})` cale sur `devicePixelRatio` ; `static double restingCardHeight(double logicalHeight) => handCardHeight * handCardScaleFor(logicalHeight) * restingHandScale;`, que `BoardUnit.of` lit au lieu de `_handCardHeight` et `_handCardShare`, qui partent.
- Aucun lecteur de `toScreen` hors du test : la Task 5 est la première.

**Trous confiés à cette tâche :** S1 (la source commune et le test qui relie `BoardUnit` à la carte au repos) ; « `BoardUnit` qui garde son ratio de pixels » (§4).

- [ ] **Step 1 : le test rouge.** Dans `board_unit_test.dart` : `la carte au repos de BoardUnit est celle de la main` — pour `h` ∈ {681, 985, 997, 998, 1009, 1080} : `BoardUnit.restingCardHeight(h) == GameConstants.cardHeight * handCardScaleFor(h) * restingHandScale` et `CardComponent.cardHeight == handCardHeight` ; en 1080, `restingCardHeight(1080)` ≈ 116,424 à `1e-9`. Le test `toScreen` (le dixième) construit ses unités par `BoardUnit.of` et appelle `toScreen(ref, screenWidth: w)` sans rapport de pixels, mêmes attendus : (960, 530) ; (632, 334) ; (750, 399).
- [ ] **Step 2 : rougir.** `flutter test test/unit/board_unit_test.dart` → échec de compilation.
- [ ] **Step 3 : implémenter** les signatures ci-dessus.
- [ ] **Step 4 : vérifier.** `git grep -n "0\.88" -- lib` → seulement `hand_geometry.dart` (la constante) et les trois dessins de `flame_shield_icon.dart:55-79` ; `flutter test test/unit/board_unit_test.dart test/unit/hand_geometry_test.dart test/unit/heros_draft_game_targeting_test.dart` → vert ; `dart analyze` → `No issues found!` ; `flutter test` → **2197** (2196 + 1).
- [ ] **Step 5 : commit.** `git add` des fichiers listés ; `refactor(bestiaire): la carte en main en une source, BoardUnit garde son rapport de pixels`.

### Task 2: La donnée du plateau — les sprites, leurs ombres, `shadowPath` et l'arène

À risque (2.1, D4). Les sprites neufs entrent dans le jeu, encore dessinés par la carte d'aujourd'hui jusqu'à la Task 5 (un état de la branche que le propriétaire ne teste pas, §13).

**Files :**
- Replace : `assets/data/enemies/{slime,gobelin,squelette,orc}/sprite.png` ; `assets/data/locations/forest/combat.png`
- Create : `assets/data/enemies/{slime,gobelin,squelette,orc}/sprite_shadow.png`
- Modify : les quatre `assets/data/enemies/<id>/enemy.json` ; `lib/models/data/enemy_data.dart:10`, `:32`, `:46-87` ; `lib/models/enemy_instance.dart:100-118` ; `lib/models/data/hero_data.dart:14-22` (doc seulement) ; `lib/services/content_editor/entity_descriptor.dart:683`
- Modify (test) : `test/unit/referential_integrity_test.dart:11`, `:547-587`, `:589-636`, `:657-683` ; `test/unit/content_editor/entity_validator_test.dart:1082-1095` ; `test/unit/enemy_intent_test.dart:220-226` (et un test) ; `test/unit/combat_state_test.dart` (un test) ; `test/unit/audio/audio_source_models_test.dart:48-52` ; `test/unit/tier_marks_test.dart:30-31` ; `test/unit/tier_frames_test.dart:30-31` ; `test/unit/asset_path_convention_test.dart:49` ; `test/unit/real_bundle_load_test.dart:92-94` ; `test/unit/content_editor/entity_descriptor_test.dart:243-244` ; `test/widget/content_editor_screen_test.dart:702-716`

**Interfaces :**
- Produces — `EnemyData.shadowPath` (`String`), l'ombre du sprite, même taille que lui.

**Trous confiés à cette tâche :** « L'ombre dans le masque : le test des sprites livrés vérifie que l'ombre n'est pas dans le PNG de la créature » (ennemis) ; « `heroShadowBelowFeet` relié au test des sprites livrés » (§4) ; « les champs neufs obligatoires : un défaut au constructeur, l'obligation au chargement ; l'aller-retour `EnemyInstance` avec `shadowPath`, à créer » ; « deux doc-commentaires qui citent une tâche (`hero_data.dart`) » (§4).

- [ ] **Step 1 : les tests rouges.**
  - `referential_integrity_test.dart` : le test des héros (`:589-636`) et un test neuf qui remplace `chaque sprite livre est un sprite neuf ou une peinture…` (`:657-683`) partagent une aide, `_spriteFaults(String id, String sprite, String shadow)`, extraite du corps d'aujourd'hui : même taille ; alpha 0 ou 255 ; aucune rangée `H − 12` à `H − 1` opaque dans la créature ; au moins un pixel d'ombre sous le sol. Le test des héros gagne `heroShadowBelowFeet` : pour chaque héros, `(dernière rangée opaque de l'ombre + 1) − (H − 12) == heroShadowBelowFeet` (4, mesuré : ombre de `H − 17` à `H − 9`). Le test neuf, `chaque ennemi : sprite et ombre de meme taille, rien de la creature sous son sol`, applique l'aide aux quatre ennemis. L'import de `creature_fit.dart` (`:11`), que seul le test retiré lisait (pour `oldSpriteRect`, déclarée dans `creature_fit.dart`, qui part avec lui à la Task 5), cède la place à celui de `board_unit.dart` (`heroShadowBelowFeet`). `chaque dossier de classe et d ennemi porte son image` (`:547-587`) exige `shadowPath == 'assets/data/enemies/<id>/sprite_shadow.png'` et le fichier.
  - `enemy_intent_test.dart` : `shadowPath absent fait echouer la lecture, nomme` — `EnemyData.fromJson(enemy(...)..remove('shadowPath'))` lève une `FormatException` dont le message contient `shadowPath` et l'id ; l'aide `enemy()` (`:220-226`) gagne `'shadowPath': 'orc_shadow.png'`.
  - `combat_state_test.dart` : `l aller-retour d EnemyInstance garde shadowPath` — `EnemyInstance.fromJson(instance.toJson()).data.shadowPath == 'assets/data/enemies/orc/sprite_shadow.png'`.
- [ ] **Step 2 : rougir.** `flutter test test/unit/referential_integrity_test.dart test/unit/enemy_intent_test.dart test/unit/combat_state_test.dart` → rouge.
- [ ] **Step 3 : l'export**, depuis `art_src/tools`, neuf commandes (A21, §11) — pour chaque ennemi, `--calques Créature` vers `sprite.png` puis `--calques Ombre` vers `sprite_shadow.png` :
  `python export_jeu.py ../sprites/slimes/tier_1/slime.aseprite ../../assets/data/enemies/slime/sprite.png --calques Créature --taille 162x152`
  `python export_jeu.py ../sprites/slimes/tier_1/slime.aseprite ../../assets/data/enemies/slime/sprite_shadow.png --calques Ombre --taille 162x152`
  et de même `gobelin/tier_1/gobelin.aseprite` (`198x278`), `squelette/tier_2/squelette.aseprite` (`166x286`), `orc/tier_3/orc.aseprite` (`280x306`) ; puis l'arène : `python export_jeu.py ../decors/forest/arene/forest_arene_pins_detail.aseprite ../../assets/data/locations/forest/combat.png --calques Décor --taille 640x360`. Sortie attendue de chaque sprite : `exportés :`, le calque demandé, `laissés :`, l'autre, puis `<cible> : <L>x<H>`, code 0 ; de l'arène, qui n'a que son calque « Décor » : `exportés :`, `  Décor`, `laissés :`, `  aucun`, puis `../../assets/data/locations/forest/combat.png : 640x360`, code 0. Les dossiers sont déclarés (`pubspec.yaml:47-61`) : `dart run tool/sync_assets.dart --check` → code 0, `pubspec.yaml` inchangé. Supprimer `build/unit_test_assets`.
- [ ] **Step 4 : implémenter.** Le code, en entier :

`enemy_data.dart` — le champ après `spritePath`, le constructeur, la lecture :

```dart
  final String spritePath;

  /// L'ombre du sprite, un PNG de même taille que lui (spec P-05 vague 3 bis,
  /// A3) : elle se dessine sous la créature, n'entre ni dans son masque ni
  /// dans son contour. Obligatoire dans `enemy.json` ; la valeur par défaut ne
  /// sert qu'aux constructions écrites en code.
  final String shadowPath;
```

```dart
    required this.spritePath,
    this.shadowPath = '',
```

```dart
    final shadowPath = json['shadowPath'];
    if (shadowPath is! String || shadowPath.isEmpty) {
      throw FormatException(
        '`$id` : `shadowPath` est exigé sur un ennemi : l\'ombre de son sprite',
      );
    }
```

posé après la lecture des intentions, et `shadowPath: shadowPath,` après `spritePath:` dans le `return EnemyData(...)`.

`enemy_instance.dart:108`, après `'spritePath': data.spritePath,` : `'shadowPath': data.shadowPath,`.

`entity_descriptor.dart:683`, après `'spritePath': AssetSlot.image('sprite.png'),` : `'shadowPath': AssetSlot.image('sprite_shadow.png'),` (§9).

Les quatre `enemy.json`, après `spritePath` : `"shadowPath": "assets/data/enemies/<id>/sprite_shadow.png",`.

`hero_data.dart:14-22`, les deux doc-commentaires, sans tâche citée :

```dart
  /// L'illustration de la classe — 1696 x 2528 pour les trois classes
  /// livrées : la sélection de classe, les stats et l'éditeur la montrent ;
  /// le combat dessine [combatSprite].
  final String classCard;

  /// Le sprite de combat de la classe et son ombre : deux PNG de même taille,
  /// que la créature et son sol ne partagent pas (spec P-05 vague 3 bis,
  /// §4.1). Obligatoires dans `class.json` ; la valeur par défaut ne sert
  /// qu'aux constructions écrites en code.
```

- [ ] **Step 5 : réécrire ce que la donnée neuve casse**, chaque fois sur la même raison qu'avant : les JSON d'ennemi écrits par les tests gagnent `shadowPath` — `audio_source_models_test.dart:48-52`, `tier_marks_test.dart:30-31` et `tier_frames_test.dart:30-31` (`"shadowPath":"rat_shadow.png"`), l'ennemi ensemencé de `content_editor_screen_test.dart:702-716` (`seedGobelin` : le chemin et le fichier `sprite_shadow.png` à côté de `sprite.png`) ; `asset_path_convention_test.dart:49` gagne `check('enemies', 'shadowPath')` ; `real_bundle_load_test.dart:92-94` exige `assets/data/enemies/$id/sprite_shadow.png` ; `entity_descriptor_test.dart:243-244` exige `imagePathOf('gobelin', 'shadowPath') == 'assets/data/enemies/gobelin/sprite_shadow.png'` et `isComputedImage('shadowPath')` ; `entity_validator_test.dart:1082-1095` (`une image obligatoire absente est refusee en modification`) écrit `sprite_shadow.png` à côté de l'`enemy.json` du troll (`File('$root/assets/data/enemies/troll/sprite_shadow.png').writeAsBytesSync(const [])`), pour que `spritePath` reste sa seule faute. Un autre test qui rougirait sur `shadowPath` reçoit le même chemin ; aucun n'est retiré.
- [ ] **Step 6 : vérifier.** `flutter test test/unit/referential_integrity_test.dart test/unit/enemy_intent_test.dart test/unit/combat_state_test.dart test/unit/content_editor test/widget/content_editor_screen_test.dart test/unit/asset_path_convention_test.dart test/unit/real_bundle_load_test.dart test/unit/tier_marks_test.dart test/unit/tier_frames_test.dart test/unit/location_catalog_test.dart test/unit/audio` → vert (la forêt garde ses 640 × 360, `location_catalog_test` 14) ; `git diff --stat 8ecd93df -- assets` → les quatre `sprite.png`, les quatre `sprite_shadow.png`, les quatre `enemy.json`, `combat.png` ; `dart analyze` → `No issues found!` ; `flutter test` → **2199** (2197 + 2 : `enemy_intent_test` 1, `combat_state_test` 1 ; le test des sprites d'ennemis remplace celui des peintures).
- [ ] **Step 7 : commit.** `git add` par chemin ; `feat(bestiaire): les sprites des ennemis et leurs ombres, l arene des pins`.

### Task 3: Le peintre de silhouette

À risque (2.1, D4). `SilhouetteFx` est la créature d'une entité et dessine, sous et sur elle, ses canaux (A17, A24 à A28). Il n'a pas encore de lecteur hors de ses tests : la Task 5 en fait le `sprite` de chaque entité.

**Files :**
- Create : `lib/game/systems/silhouette_layers.dart` ; `lib/game/components/visual_effects/silhouette_fx.dart` ; `test/unit/silhouette_layers_test.dart`
- Modify : `lib/game/components/visual_effects/frost_shell.dart:19-52`, `:96-135` (les éclats sortent dans `FrostShards`) ; `lib/game/heros_draft_game.dart:94-97`, `:469-479` (`boardUnit`, à côté de `boardScale` jusqu'à la Task 5)

**Interfaces :**
- Consumes (partie 1) : `SpriteMetrics` (`sprite_metrics.dart:73`), `BoardUnit.of` (`board_unit.dart:40`, Task 1).
- Produces — `HerosDraftGame.boardUnit` : `BoardUnit get boardUnit => _boardUnit; late BoardUnit _boardUnit;`, posé en tête d'`onGameResize` par `_boardUnit = BoardUnit.of(Size(size.x, size.y), devicePixelRatio);`, avant `_boardScale`, qui reste jusqu'à son retrait (Task 5).
- Produces — `silhouette_layers.dart` (pur, aucun import) : `enum SilhouetteLayer { chargeHalo, amberHalo, outline, flash, shadow, creature, frost }` ; `List<SilhouetteLayer> silhouetteLayers({required bool chargeHalo, required bool amberHalo, required bool outline, required bool flash, required bool frost})` ; `double silhouetteRadius({required double refPixels, required double boardUnit, required double entityScale})`.
- Produces — `silhouette_fx.dart` : `enum SilhouetteOutline { none, cyan, amber }` ; `class FrostVeil { FrostVeil(double opacity); void fadeOut(); void shatter(); }` ; `class SilhouetteFx extends SpriteComponent with HasGameReference<HerosDraftGame>` — `SilhouetteFx({required Sprite creature, required Sprite shadow, required SpriteMetrics metrics})`, `SilhouetteOutline outline`, `bool amberHalo`, `bool get chargeHalo`, `void setChargeHalo(bool on)`, `void flash()`, `FrostVeil raiseFrost(double opacity)`, `static const Color chargeColor`.
- Produces — `frost_shell.dart` : `class FrostShards extends PositionComponent { FrostShards({required Rect area}); }` ; `FrostShell.fadeSeconds` public.

**Trous confiés à cette tâche :** « L'anneau du contour (A24) sur une hampe, une diagonale, une pointe ; son épaisseur de 2 px réf sous la réduction et dans la fiche » — la dilatation est gardée par `sprite_metrics_test` (partie 1) pour le masque ; ici le rayon à toute échelle ; l'anneau dessiné se regarde en M24 ; l'ordre de B127.

- [ ] **Step 1 : le test rouge**, `test/unit/silhouette_layers_test.dart` (3) :
  1. `les sept couches dans l ordre de B127` — tous les canaux allumés → `[chargeHalo, amberHalo, outline, flash, shadow, creature, frost]`.
  2. `sans canal, l ombre puis la creature ; chaque canal a sa place` — aucun → `[shadow, creature]` ; le gel seul → `[shadow, creature, frost]` ; le contour et le halo jaune → `[chargeHalo, outline, shadow, creature]`.
  3. `le rayon garde ses px ref a toute echelle (A24)` — `silhouetteRadius(refPixels: 2, boardUnit: 1, entityScale: 1)` → 2 ; `entityScale: 0.87` → 2,29885 à `1e-5` (l'arc réduit) ; `entityScale: 1.607` → 1,24456 à `1e-5` (la fiche) ; `boardUnit: 0.631, entityScale: 1.262` → 1 ; `entityScale: 0` → 0.
- [ ] **Step 2 : rougir.** `flutter test test/unit/silhouette_layers_test.dart` → échec de compilation.
- [ ] **Step 3 : implémenter**, en entier.

`lib/game/systems/silhouette_layers.dart` :

```dart
// L'ordre des couches d'une silhouette et le rayon de ses filtres, en règles
// pures (spec P-05 vague 3 bis, A24, A26, B127).

/// Une couche que dessine le peintre de silhouette.
enum SilhouetteLayer { chargeHalo, amberHalo, outline, flash, shadow, creature, frost }

/// Les couches à dessiner, du dessous au dessus (B127) : le halo jaune de la
/// Foudre, le halo ambre, le contour, l'éclat d'un coup sur l'armure, l'ombre,
/// la créature, le voile de gel. L'ombre et la créature sont toujours là.
List<SilhouetteLayer> silhouetteLayers({
  required bool chargeHalo,
  required bool amberHalo,
  required bool outline,
  required bool flash,
  required bool frost,
}) =>
    [
      if (chargeHalo) SilhouetteLayer.chargeHalo,
      if (amberHalo) SilhouetteLayer.amberHalo,
      if (outline) SilhouetteLayer.outline,
      if (flash) SilhouetteLayer.flash,
      SilhouetteLayer.shadow,
      SilhouetteLayer.creature,
      if (frost) SilhouetteLayer.frost,
    ];

/// Le rayon d'un filtre dans le repère de l'entité, pour qu'il vaille
/// [refPixels] px réf à l'écran : [boardUnit] est `s`, [entityScale] l'échelle
/// absolue de l'entité (A24). Nul pour une entité d'échelle nulle.
double silhouetteRadius({
  required double refPixels,
  required double boardUnit,
  required double entityScale,
}) =>
    entityScale <= 0 ? 0 : refPixels * boardUnit / entityScale;
```

`lib/game/components/visual_effects/silhouette_fx.dart` :

```dart
import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/material.dart' show Colors;

import '../../heros_draft_game.dart';
import '../../systems/silhouette_layers.dart';
import '../../systems/sprite_metrics.dart';
import 'frost_shell.dart';

/// Le contour d'une silhouette : aucun, cible possible, cible choisie ou
/// fiche ouverte (B107).
enum SilhouetteOutline { none, cyan, amber }

/// Le voile de gel d'une silhouette (A17) : il monte du bas, tient tant que
/// l'entité le tient — ni le dégel ni une transition ne l'éteignent une fois
/// relâché —, puis fond ou se brise en éclats.
class FrostVeil {
  FrostVeil(this.opacity);

  final double opacity;
  double _age = 0;
  double _fadeAge = 0;
  bool _fadingOut = false;
  bool _shattered = false;

  /// Le fondu de sortie, puis le retrait du voile.
  void fadeOut() => _fadingOut = true;

  /// Les éclats autour de la silhouette, et le retrait du voile.
  void shatter() => _shattered = true;
}

/// La créature d'une entité de combat et ce qui se dessine sur sa silhouette
/// (spec P-05 vague 3 bis, A17, A24 à A28). Il ne décide rien : l'entité
/// allume ses canaux, qui se cumulent dans l'ordre de B127, l'ombre entre eux
/// et la créature. Les teintes des coups jouent sur [paint], que la créature
/// porte ; les canaux et l'ombre suivent son opacité. L'ombre n'est jamais
/// teintée ni dilatée.
class SilhouetteFx extends SpriteComponent
    with HasGameReference<HerosDraftGame> {
  SilhouetteFx({
    required Sprite creature,
    required this.shadow,
    required SpriteMetrics metrics,
  })  : _box = metrics.box,
        super(
          sprite: creature,
          size: Vector2(
            metrics.canvasWidth.toDouble(),
            metrics.canvasHeight.toDouble(),
          ),
        );

  /// La couleur et la pulsation du halo de la Foudre chargée (A28), que le
  /// « +N » d'un coup reprend.
  static const Color chargeColor = Color(0xFFFFEA00);
  static const double chargeBirthSeconds = 0.2;
  static const double chargePulseSeconds = 0.6;
  static const double chargeTroughOpacity = 0.35;
  static const double chargeFadeSeconds = 0.2;

  /// L'éclat d'un coup sur l'armure (D20).
  static const double flashSeconds = 0.26;

  static const double _outlineRef = 2;
  static const double _haloDilateRef = 4;
  static const double _haloBlurRef = 5;
  static const double _haloAlpha = 150 / 255;

  final Sprite shadow;
  final Rect _box;
  final Paint _shadowPaint = Paint();

  SilhouetteOutline outline = SilhouetteOutline.none;
  bool amberHalo = false;

  double? _chargeAge;
  double? _chargeFade;
  double _flash = 0;
  FrostVeil? _frost;

  bool get chargeHalo => _chargeAge != null;

  /// Allume le halo jaune, qui naît puis pulse ; l'éteindre le fond.
  void setChargeHalo(bool on) {
    if (on) {
      if (_chargeAge == null || _chargeFade != null) {
        _chargeAge = 0;
        _chargeFade = null;
      }
    } else if (_chargeAge != null && _chargeFade == null) {
      _chargeFade = 0;
    }
  }

  /// Le contour cyan bref d'un coup sur l'armure.
  void flash() => _flash = flashSeconds;

  /// Pose un voile de gel neuf, que l'entité tient.
  FrostVeil raiseFrost(double opacity) => _frost = FrostVeil(opacity);

  @override
  void update(double dt) {
    super.update(dt);
    final age = _chargeAge;
    if (age != null) {
      _chargeAge = age + dt;
      final fade = _chargeFade;
      if (fade != null) {
        _chargeFade = fade + dt;
        if (_chargeFade! >= chargeFadeSeconds) {
          _chargeAge = null;
          _chargeFade = null;
        }
      }
    }
    if (_flash > 0) _flash = max(0, _flash - dt);
    final frost = _frost;
    if (frost != null) {
      frost._age += dt;
      if (frost._shattered) {
        add(FrostShards(area: _box));
        _frost = null;
      } else if (frost._fadingOut) {
        frost._fadeAge += dt;
        if (frost._fadeAge >= FrostShell.fadeSeconds) _frost = null;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    final creature = sprite;
    if (creature == null) return;
    final opacity = paint.color.a;
    final s = game.boardUnit.s;
    final scale = absoluteScale.x;
    double radius(double ref) =>
        silhouetteRadius(refPixels: ref, boardUnit: s, entityScale: scale);
    final layers = silhouetteLayers(
      chargeHalo: chargeHalo,
      amberHalo: amberHalo,
      outline: outline != SilhouetteOutline.none,
      flash: _flash > 0,
      frost: _frost != null,
    );
    for (final layer in layers) {
      switch (layer) {
        case SilhouetteLayer.chargeHalo:
          _halo(canvas, creature, chargeColor, _haloAlpha * _chargeOpacity * opacity, radius);
        case SilhouetteLayer.amberHalo:
          _halo(canvas, creature, Colors.amber, _haloAlpha * opacity, radius);
        case SilhouetteLayer.outline:
          _ring(
            canvas,
            creature,
            outline == SilhouetteOutline.amber ? Colors.amber : Colors.cyanAccent,
            opacity,
            radius(_outlineRef),
          );
        case SilhouetteLayer.flash:
          _ring(canvas, creature, Colors.cyanAccent, opacity, radius(_outlineRef));
        case SilhouetteLayer.shadow:
          _shadowPaint
            ..color = Color.fromRGBO(255, 255, 255, opacity)
            ..filterQuality = paint.filterQuality;
          shadow.render(canvas, size: size, overridePaint: _shadowPaint);
        case SilhouetteLayer.creature:
          super.render(canvas);
        case SilhouetteLayer.frost:
          _frostVeil(canvas, creature, _frost!, opacity);
      }
    }
  }

  /// La silhouette teinte, dilatée d'un carré : sous la créature, il n'en
  /// reste que l'anneau (A24).
  void _ring(Canvas canvas, Sprite creature, Color color, double opacity, double r) {
    creature.render(
      canvas,
      size: size,
      overridePaint: Paint()
        ..colorFilter = ColorFilter.mode(
          color.withValues(alpha: color.a * opacity),
          BlendMode.srcIn,
        )
        ..imageFilter = ImageFilter.dilate(radiusX: r, radiusY: r)
        ..filterQuality = paint.filterQuality,
    );
  }

  /// La silhouette teinte, dilatée puis floutée (A24 : 4 et 5 px réf).
  void _halo(
    Canvas canvas,
    Sprite creature,
    Color color,
    double alpha,
    double Function(double) radius,
  ) {
    final blur = radius(_haloBlurRef);
    final dilate = radius(_haloDilateRef);
    creature.render(
      canvas,
      size: size,
      overridePaint: Paint()
        ..colorFilter = ColorFilter.mode(
          color.withValues(alpha: alpha.clamp(0.0, 1.0)),
          BlendMode.srcIn,
        )
        ..imageFilter = ImageFilter.compose(
          outer: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          inner: ImageFilter.dilate(radiusX: dilate, radiusY: dilate),
        ),
    );
  }

  /// La silhouette bleu glace par-dessus la créature, découpée par un
  /// rectangle qui monte du bas de sa boîte.
  void _frostVeil(Canvas canvas, Sprite creature, FrostVeil frost, double opacity) {
    final t = (frost._age / FrostShell.riseSeconds).clamp(0.0, 1.0);
    final rise = 1 - (1 - t) * (1 - t);
    final fade =
        frost._fadingOut ? 1 - frost._fadeAge / FrostShell.fadeSeconds : 1.0;
    canvas.save();
    canvas.clipRect(
      Rect.fromLTRB(0, _box.bottom - _box.height * rise, size.x, size.y),
    );
    creature.render(
      canvas,
      size: size,
      overridePaint: Paint()
        ..colorFilter = ColorFilter.mode(
          FrostShell.veilColor
              .withValues(alpha: (frost.opacity * fade * opacity).clamp(0.0, 1.0)),
          BlendMode.srcIn,
        ),
    );
    canvas.restore();
  }

  /// L'opacité du halo jaune : naissance, pouls, creux, fondu (A28).
  double get _chargeOpacity {
    final age = _chargeAge ?? 0;
    final alive = age < chargeBirthSeconds
        ? age / chargeBirthSeconds
        : chargeTroughOpacity +
            (1 - chargeTroughOpacity) *
                (0.5 +
                    0.5 *
                        cos(2 * pi * (age - chargeBirthSeconds) / chargePulseSeconds));
    final fade = _chargeFade;
    final value = fade == null ? alive : alive * (1 - fade / chargeFadeSeconds);
    return value.clamp(0.0, 1.0);
  }
}
```

`frost_shell.dart` — `_fadeSeconds` (`:21`) devient public, `static const double fadeSeconds = 0.2;` (son lecteur `:67-68` suit) ; les constantes des éclats (`:20`, `:23-26`), `_Shard` (`:119-135`) et `_renderShards` (`:96-116`) passent dans une classe neuve du même fichier :

```dart
/// Les éclats d'un voile de gel qui se brise, projetés depuis [area] puis
/// retirés (spec P-53, §5.2, G-a ; P-05 vague 3 bis, A17).
class FrostShards extends PositionComponent {
  FrostShards({required Rect area})
      : super(
          position: Vector2(area.left, area.top),
          size: Vector2(area.width, area.height),
        ) {
    final rand = Random();
    final count = _minShards + rand.nextInt(_extraShards);
    _shards = List.generate(count, (i) {
      final angle = (i + rand.nextDouble()) / count * 2 * pi;
      return _Shard(
        origin: Offset(rand.nextDouble() * size.x, rand.nextDouble() * size.y),
        direction: Offset(cos(angle), sin(angle)),
        reach: _shardReach * (0.6 + rand.nextDouble() * 0.6),
        size: _shardSize * (0.6 + rand.nextDouble() * 0.8),
        color: i.isEven ? Colors.white : FrostShell.veilColor,
        turn: rand.nextDouble() * pi,
      );
    });
  }

  static const double _shatterSeconds = 0.4;
  static const int _minShards = 6;
  static const int _extraShards = 3;
  static const double _shardReach = 70;
  static const double _shardSize = 9;

  late final List<_Shard> _shards;
  double _age = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _age += dt;
    if (_age >= _shatterSeconds) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final t = (_age / _shatterSeconds).clamp(0.0, 1.0);
    final travel = Curves.easeOutCubic.transform(t);
    for (final shard in _shards) {
      final center = shard.origin + shard.direction * (shard.reach * travel);
      final half = shard.size / 2;
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(shard.turn + t * pi);
      final path = Path()
        ..moveTo(0, -half)
        ..lineTo(half * 0.7, half)
        ..lineTo(-half * 0.7, half)
        ..close();
      canvas.drawPath(path, Paint()..color = shard.color.withValues(alpha: 1 - t));
      canvas.restore();
    }
  }
}
```

  et `FrostShell.shatter()` ne génère plus d'éclats : il pose les éclats **sur son parent**, à sa place, puis se retire — `if (_shattered) return; _shattered = true; parent?.add(FrostShards(area: Rect.fromLTWH(position.x, position.y, size.x, size.y))); removeFromParent();` (ajoutés à la gangue elle-même, les éclats partiraient avec elle sans se voir) ; son `render` ne dessine plus que le voile ; `_shards`, `_shatterAge` et `_renderShards` partent. La gangue d'aujourd'hui se brise donc par les mêmes éclats que le voile de demain, à l'identique.
- [ ] **Step 4 : vérifier.** `flutter test test/unit/silhouette_layers_test.dart test/unit/heros_draft_game_targeting_test.dart` → vert, le premier `+3` ; `git grep --untracked -l -w -e SilhouetteFx -e FrostVeil -- lib` → `silhouette_fx.dart` seul (son lecteur est la Task 5 ; `--untracked`, le fichier n'étant pas encore suivi) ; `git grep -n "class FrostShards" -- lib` → `frost_shell.dart` ; `dart analyze` → `No issues found!` ; `flutter test` → **2202** (2199 + 3).
- [ ] **Step 5 : commit.** `git add lib/game/systems/silhouette_layers.dart lib/game/components/visual_effects/silhouette_fx.dart lib/game/components/visual_effects/frost_shell.dart lib/game/heros_draft_game.dart test/unit/silhouette_layers_test.dart` ; `feat(bestiaire): le peintre de silhouette, contour halos et voile de gel`.

### Task 4: Les ornements — la barre généralisée, la crête de l'ennemi, celle du héros, les statuts cachés

À risque (2.1, D4). Des composants Flame qui ne décident rien et ne lisent ni l'entité ni le jeu : on leur donne des valeurs, ils dessinent en px réf (D7). La barre d'aujourd'hui devient `CombatHealthBar` dès cette tâche (la carte d'ennemi d'aujourd'hui la lit) ; `EnemyCrest`, `HeroCrest` et `StatusDrawer` n'ont de lecteur qu'à la Task 5.

**Files :**
- Create : `lib/game/systems/health_trail.dart` ; `lib/game/components/widgets/ornament_paint.dart` ; `lib/game/components/entities/enemy_crest.dart`, `hero_crest.dart`, `status_drawer.dart` ; `test/unit/health_trail_test.dart`
- Move : `lib/game/components/entities/enemy_health_bar.dart` → `combat_health_bar.dart` (`git mv`, puis réécrit)
- Modify : `lib/game/systems/ornament_layout.dart` (ajouts ; doc de `statPairOrigin`, `:154-155`, `:175`) ; `lib/game/components/widgets/linear_progress_bar.dart:4-14`, `:25-56` ; `lib/game/game_constants.dart` (`priorityStatusDrawer`) ; `lib/game/components/entities/enemy_card.dart:17`, `:33`, `:303-304`, `:340-347` ; `lib/l10n/app_en.arb`, `app_fr.arb` (`heroHpBar`) et les trois `app_localizations*.dart`
- Modify (test) : `test/unit/ornament_layout_test.dart` (deux tests) ; `test/unit/combat_tap_forwarding_test.dart:7`, `:38`

**Interfaces :**
- Consumes (partie 1) : `EnemyStackLayout`, `HeroOrnamentLayout`, `pipHeight`, `pipGap`, `morePillRadius`, `markPixelScale`, `enemyBarSize`, `heroBarSize`, `statusPitch` (`ornament_layout.dart`) ; `IntentPip` (`intent_texts.dart:9`) ; `StatusReadout.toneColor` (`status_readout.dart:202`).
- Produces — `ornament_layout.dart` : `static double EnemyStackLayout.stackFor(Size markPixels)` (la pile sans couronne, que l'arc lit) ; `const double pipBaseWidth = 57`, `pipRadius = 10`, `pipIconX = 22.5`, `pipValueX = 40.5`, `pipFontSize = 22`, `pipIconSize = 22` (D17) ; `List<Rect> pipRects({required List<double> valueWidths, required double bottom, double centerX = 0})` ; `const double heroStackAboveCrown = 74` (D18).
- Produces — `HealthTrail` (pur) : `HealthTrail(double value)`, `double get fill`, `double get trail`, `void setTarget(double value)`, `void advance(double dt)`, `static const damageSeconds = 1.2`, `healSeconds = 0.5`.
- Produces — `CombatHealthBar.enemy()`, `CombatHealthBar.hero()` ; `void setValues({required int currentPv, required int maxPv, required int armor, required double veil, required String text})` ; en pixels de cadre, à l'échelle `markPixelScale` posée par son constructeur.
- Produces — `EnemyCrest({required EnemyStackLayout layout, required Sprite mark, required Size markPixels})` : `bar`, `setIntent(List<IntentPip> pips, {required Color hoverColor})`, `int? hoveredPip`, `List<Rect> get pipRects`, `Rect? get pipsBounds`, `int? pipAt(Offset local)`, `setStatuses(List<StatusReadout> shown, int hiddenCount)`, `setMarkFiltering(FilterQuality)`, `List<Rect> get zoneRects` — tout en px réf, la couronne en (0, 0).
- Produces — `HeroCrest({required HeroOrnamentLayout layout})` : `bar`, `setStats({required int might, required int armor})`, `List<Rect> get zoneRects`.
- Produces — `StatusDrawer` : `show({required Object owner, required Vector2 origin, required double scale, required Rect panel, required List<Offset> iconCenters, required List<StatusReadout> entries, required void Function(int pointerId) onTap})`, `hide()`, `hideFor(Object owner)`, `Rect? rectOf(Object owner)`, `Object? ownerAt(Offset point)`.
- Produces — `GameConstants.priorityStatusDrawer = 5` (A20) ; la clé ARB `heroHpBar` (§7.6).

**Trous confiés à cette tâche :** « `EnemyStackLayout.stack` lisible sans couronne » et « le sens de `statPairOrigin` » (§4) ; la barre du héros verte, sa baisse animée, sans armure à côté (A12, I13).

- [ ] **Step 1 : les tests rouges.**
  - `ornament_layout_test.dart` (+2) : `la pile se lit sans couronne` — pour les cinq tailles de marque, `EnemyStackLayout.stackFor(size) == EnemyStackLayout.of(crown: const Offset(300, 400), markPixels: size).stack` (147, 147, 155, 157, 159) ; `les pastilles cote a cote a 6, centrees, de 57 plus leur texte` — `pipRects(valueWidths: [10, 30], bottom: -100)` → `Rect.fromLTWH(-80, -133, 67, 33)` et `Rect.fromLTWH(-7, -133, 87, 33)` ; `pipRects(valueWidths: [], bottom: 0)` vide.
  - `test/unit/health_trail_test.dart` (+2) : `un coup : le remplissage tombe, la traine le rejoint en 1,2 s` — `HealthTrail(70)..setTarget(52)` : `fill` 52, `trail` 70 ; `advance(0.6)` → `trail` 56,5 ; `advance(0.6)` → 52 ; `un soin : la traine saute, le remplissage monte en 0,5 s` — `HealthTrail(40)..setTarget(50)` : `trail` 50, `fill` 40 ; `advance(0.25)` → `fill` 47,5 ; `advance(0.25)` → 50.
- [ ] **Step 2 : rougir.** `flutter test test/unit/ornament_layout_test.dart test/unit/health_trail_test.dart` → échec de compilation.
- [ ] **Step 3 : implémenter**, en entier.

`ornament_layout.dart`, ajouts — dans `EnemyStackLayout`, après `stack` (`:97-99`) :

```dart
  /// La hauteur de la pile pour une marque de [markPixels], sans couronne :
  /// l'arc la lit avant que l'ennemi ne soit posé.
  static double stackFor(Size markPixels) =>
      EnemyStackLayout.of(crown: Offset.zero, markPixels: markPixels).stack;
```

  après `pipsAboveMark` (`:22`) :

```dart
/// Une pastille d'intention, d'après la maquette à ×1,5
/// (`maquette_interfaces.py:76-86`) : sa largeur hors texte, son rayon, la
/// place de son icône et de sa valeur depuis son bord gauche, leurs tailles.
const double pipBaseWidth = 57;
const double pipRadius = 10;
const double pipIconX = 22.5;
const double pipValueX = 40.5;
const double pipFontSize = 22;
const double pipIconSize = 22;

/// Les pastilles d'une intention, côte à côte à [pipGap], centrées sur
/// [centerX], leur bas en [bottom] : une par largeur de texte de
/// [valueWidths].
List<Rect> pipRects({
  required List<double> valueWidths,
  required double bottom,
  double centerX = 0,
}) {
  final widths = [for (final width in valueWidths) pipBaseWidth + width];
  if (widths.isEmpty) return const [];
  final total =
      widths.reduce((a, b) => a + b) + pipGap * (widths.length - 1);
  var left = centerX - total / 2;
  final rects = <Rect>[];
  for (final width in widths) {
    rects.add(Rect.fromLTWH(left, bottom - pipHeight, width, pipHeight));
    left += width + pipGap;
  }
  return rects;
}
```

  et, après `heroStatPairOffset`, le doc-commentaire de la paire et la hauteur de la pile du héros :

```dart
/// L'origine de la paire Puissance / armure, depuis les pieds et la
/// couronne : son `dx` est le bord gauche de la Puissance, son `dy` le milieu
/// vertical des deux nombres.
const Offset heroStatPairOffset = Offset(-62, -62);

/// Le haut de la pile du héros au-dessus de sa couronne, d'où partent ses
/// textes flottants : la paire, centrée à 62 et haute de 24 (D18).
const double heroStackAboveCrown = 74;
```

  (le champ `statPairOrigin`, `:175`, prend le même doc-commentaire : « le bord gauche de la Puissance, le milieu vertical des deux nombres »).

`lib/game/systems/health_trail.dart` :

```dart
import 'dart:math';

/// Le remplissage d'une barre de PV et sa traîne, en règle pure (spec P-05
/// vague 3 bis, A12 : la baisse animée de la barre du héros). Un coup : le
/// remplissage tombe d'un coup, la traîne le rejoint en [damageSeconds]. Un
/// soin : la traîne saute, le remplissage monte en [healSeconds].
class HealthTrail {
  HealthTrail(double value)
      : _fillFrom = value,
        _fillTo = value,
        _trailFrom = value,
        _trailTo = value;

  static const double damageSeconds = 1.2;
  static const double healSeconds = 0.5;

  double _fillFrom;
  double _fillTo;
  double _trailFrom;
  double _trailTo;
  double _elapsed = 0;
  double _duration = 0;

  double get fill => _at(_fillFrom, _fillTo);
  double get trail => _at(_trailFrom, _trailTo);

  void setTarget(double value) {
    if (value == _fillTo) return;
    final fillNow = fill;
    final trailNow = trail;
    if (value < _fillTo) {
      _fillFrom = value;
      _trailFrom = trailNow;
      _duration = damageSeconds;
    } else {
      _fillFrom = fillNow;
      _trailFrom = value;
      _duration = healSeconds;
    }
    _fillTo = value;
    _trailTo = value;
    _elapsed = 0;
  }

  void advance(double dt) => _elapsed = min(_duration, _elapsed + dt);

  double _at(double from, double to) {
    if (_duration <= 0) return to;
    final t = _elapsed / _duration;
    return from + (to - from) * (1 - (1 - t) * (1 - t));
  }
}
```

`linear_progress_bar.dart` — le constructeur et le remplissage (`:4-14`, `:25-56`) :

```dart
class LinearProgressBarComponent extends PositionComponent {
  double percentage;
  double armorPercentage;

  /// La part que couvre la traîne, sous le remplissage : la baisse animée de
  /// la barre du héros ; 0 pour un ennemi.
  double trailPercentage;
  final double borderRadius;
  final List<Color> fillColors;
  final List<Color> trailColors;

  /// Le rouge d'un ennemi : foncé, vif, corail.
  static const List<Color> enemyFill = [
    Color(0xFF8B0000),
    Color(0xFFE74C3C),
    Color(0xFFFF7675),
  ];

  LinearProgressBarComponent({
    required Vector2 size,
    required this.percentage,
    this.armorPercentage = 0.0,
    this.trailPercentage = 0.0,
    this.borderRadius = 4.0,
    this.fillColors = enemyFill,
    this.trailColors = const [],
  }) : super(size: size);
```

  et dans `render`, avant le remplissage, la traîne (même rectangle intérieur, sa part), puis le remplissage lit `fillColors` au lieu de la liste écrite (`:44-52`) :

```dart
    if (trailPercentage > 0 && trailColors.isNotEmpty) {
      _drawFill(canvas, rrect, trailPercentage, trailColors);
    }
    if (percentage > 0) {
      _drawFill(canvas, rrect, percentage, fillColors);
    }
```

```dart
  /// Le remplissage intérieur, à [part] de la largeur, dans le dégradé [colors].
  void _drawFill(Canvas canvas, RRect frame, double part, List<Color> colors) {
    canvas.save();
    canvas.clipRRect(frame);
    const vertical = 2.0;
    const horizontal = 1.5;
    final fillRect = Rect.fromLTWH(
      horizontal,
      vertical,
      size.x * part.clamp(0.0, 1.0) - horizontal * 2,
      size.y - vertical * 2,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(fillRect, const Radius.circular(2.0)),
      Paint()
        ..shader = LinearGradient(
          colors: colors,
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ).createShader(fillRect),
    );
    canvas.restore();
  }
```

`lib/game/components/entities/combat_health_bar.dart` (le `git mv` d'`enemy_health_bar.dart`, réécrit) :

```dart
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../../game_constants.dart';
import '../../systems/health_trail.dart';
import '../../systems/ornament_layout.dart';
import '../widgets/flame_shield_icon.dart';
import '../widgets/linear_progress_bar.dart';

/// La barre de PV d'une entité de combat (spec P-05 vague 3 bis, A12), en
/// pixels de cadre, à [markPixelScale] px réf par pixel. Celle d'un ennemi
/// garde son dégradé rouge, « PV/PV max » et l'armure à côté (B12) ; celle du
/// héros, le dégradé vert et la baisse animée de la barre d'aujourd'hui,
/// « 52 / 70 PV », sans armure à côté : l'armure est dans sa paire. Elle ne
/// décide rien et ne reçoit aucun appui : la zone de son entité le prend.
class CombatHealthBar extends PositionComponent {
  CombatHealthBar.enemy()
      : this._(
          hero: false,
          width: enemyBarSize.width / markPixelScale,
          height: GameConstants.enemyHealthBarHeight,
        );

  CombatHealthBar.hero()
      : this._(
          hero: true,
          width: heroBarSize.width / markPixelScale,
          height: heroBarSize.height / markPixelScale,
        );

  CombatHealthBar._({
    required bool hero,
    required double width,
    required double height,
  })  : _hero = hero,
        super(
          size: Vector2(width, height),
          scale: Vector2.all(markPixelScale),
          priority: 1,
        ) {
    final centerY = height / 2;
    _bar = LinearProgressBarComponent(
      size: Vector2(width, height),
      percentage: 1.0,
      borderRadius: GameConstants.enemyHealthBarRadius,
      fillColors: hero ? _heroFill : LinearProgressBarComponent.enemyFill,
      trailColors: hero ? _heroTrail : const [],
    );
    _hpText = TextComponent(
      anchor: Anchor.centerLeft,
      position: Vector2(0, centerY),
      textRenderer: _renderer(
        Colors.white,
        hero ? _heroFontSize : GameConstants.enemyHealthBarFontSize,
      ),
    );
    _armorText = TextComponent(
      anchor: Anchor.centerLeft,
      position: Vector2(
        GameConstants.enemyHealthBarShieldSize +
            GameConstants.enemyHealthBarArmorGap,
        centerY,
      ),
      textRenderer: _renderer(
        const Color(0xFF00E5FF),
        GameConstants.enemyHealthBarFontSize,
      ),
    );
    _armorGroup = PositionComponent(
      children: [
        FlameShieldIcon(
          position: Vector2(0, centerY),
          size: Vector2.all(GameConstants.enemyHealthBarShieldSize),
          color: const Color(0xFF2196F3),
          anchor: Anchor.centerLeft,
        ),
        _armorText,
      ],
    );
  }

  /// Le vert de la barre du héros et sa traîne, ceux de la barre d'aujourd'hui
  /// (`player_health_bar.dart:239-241`, `:211-213`).
  static const List<Color> _heroFill = [
    Color(0xFF1E824C),
    Color(0xFF27AE60),
    Color(0xFF58D68D),
  ];
  static const List<Color> _heroTrail = [
    Color(0xFFC0392B),
    Color(0xFFE74C3C),
    Color(0xFFE67E22),
  ];

  /// 15 px réf (`maquette_interfaces.py:412`), en pixels de cadre.
  static const double _heroFontSize = 7.5;

  final bool _hero;
  late final LinearProgressBarComponent _bar;
  late final TextComponent _hpText;
  late final PositionComponent _armorGroup;
  late final TextComponent _armorText;
  HealthTrail? _trail;
  int _maxPv = 0;
  bool _hasArmor = false;

  static TextPaint _renderer(Color color, double fontSize) => TextPaint(
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          shadows: const [
            Shadow(color: Colors.black, blurRadius: 2.0, offset: Offset(1, 1)),
          ],
        ),
      );

  @override
  Future<void> onLoad() async {
    addAll([_bar, _hpText, if (!_hero) _armorGroup]);
    _layout();
  }

  /// [veil] est la part que couvre l'armure, déjà calculée (`ArmorVeil` pour
  /// un ennemi, armure / PV max pour le héros) ; [text] est le texte écrit.
  void setValues({
    required int currentPv,
    required int maxPv,
    required int armor,
    required double veil,
    required String text,
  }) {
    _maxPv = maxPv;
    if (_hero) {
      final trail = _trail ??= HealthTrail(currentPv.toDouble());
      trail.setTarget(currentPv.toDouble());
      _showTrail();
    } else {
      _bar.percentage = maxPv > 0 ? currentPv / maxPv : 0.0;
    }
    _bar.armorPercentage = veil;
    _hpText.text = text;
    _armorText.text = '$armor';
    _hasArmor = !_hero && armor > 0;
    _layout();
  }

  @override
  void update(double dt) {
    super.update(dt);
    final trail = _trail;
    if (trail == null) return;
    trail.advance(dt);
    _showTrail();
  }

  void _showTrail() {
    final trail = _trail!;
    _bar.percentage = _maxPv > 0 ? trail.fill / _maxPv : 0.0;
    _bar.trailPercentage = _maxPv > 0 ? trail.trail / _maxPv : 0.0;
  }

  /// Centre le groupe « PV, bouclier, armure » ; sans armure, ou pour le
  /// héros, le texte des PV seul.
  void _layout() {
    _armorGroup.scale = _hasArmor ? Vector2.all(1) : Vector2.zero();
    final armorWidth = GameConstants.enemyHealthBarShieldSize +
        GameConstants.enemyHealthBarArmorGap +
        _armorText.size.x;
    final total = _hasArmor
        ? _hpText.size.x + GameConstants.enemyHealthBarShieldGap + armorWidth
        : _hpText.size.x;
    final start = (size.x - total) / 2;
    _hpText.position.x = start;
    _armorGroup.position.x =
        start + _hpText.size.x + GameConstants.enemyHealthBarShieldGap;
  }
}
```

`lib/game/components/widgets/ornament_paint.dart` :

```dart
import 'package:flutter/material.dart';

import '../../systems/ornament_layout.dart';
import '../../systems/status_readout.dart';

/// Les couleurs des ornements, celles des maquettes
/// (`maquette_interfaces.py:24-25`).
abstract final class OrnamentColors {
  static const Color gold = Color(0xFF766734);
  static const Color panel = Color(0xFF14141E);
  static const Color amber = Color(0xFFFFBF40);
  static const Color cyan = Color(0xFF00E5FF);
  static const Color ink = Color(0xFF0A080E);
}

/// Un texte cerné de sombre, comme les maquettes l'écrivent (`outlined`).
class OutlinedLabel {
  OutlinedLabel(
    String text, {
    required double fontSize,
    required Color color,
    double stroke = 2,
    FontWeight fontWeight = FontWeight.bold,
    FontStyle? fontStyle,
    bool struck = false,
  })  : _stroke = _layout(
          text,
          TextStyle(
            fontSize: fontSize,
            fontWeight: fontWeight,
            fontStyle: fontStyle,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2 * stroke
              ..color = OrnamentColors.ink,
          ),
        ),
        _fill = _layout(
          text,
          TextStyle(
            fontSize: fontSize,
            fontWeight: fontWeight,
            fontStyle: fontStyle,
            color: color,
            decoration: struck ? TextDecoration.lineThrough : null,
            decorationColor: color,
          ),
        );

  final TextPainter _stroke;
  final TextPainter _fill;

  Size get size => _fill.size;

  void paintCentered(Canvas canvas, Offset center) =>
      _paint(canvas, center - Offset(size.width / 2, size.height / 2));

  /// Le texte commence en [leftCenter], centré verticalement.
  void paintLeft(Canvas canvas, Offset leftCenter) =>
      _paint(canvas, leftCenter - Offset(0, size.height / 2));

  void _paint(Canvas canvas, Offset topLeft) {
    _stroke.paint(canvas, topLeft);
    _fill.paint(canvas, topLeft);
  }

  static TextPainter _layout(String text, TextStyle style) => TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: TextDirection.ltr,
      )..layout();
}

/// Un émoji ou une icône Material, dessiné centré.
class Glyph {
  Glyph.emoji(String emoji, double size)
      : _painter = OutlinedLabel._layout(emoji, TextStyle(fontSize: size));

  Glyph.icon(IconData icon, double size, Color color)
      : _painter = OutlinedLabel._layout(
          String.fromCharCode(icon.codePoint),
          TextStyle(
            fontSize: size,
            color: color,
            fontFamily: icon.fontFamily,
            package: icon.fontPackage,
          ),
        );

  final TextPainter _painter;

  void paintCentered(Canvas canvas, Offset center) => _painter.paint(
        canvas,
        center - Offset(_painter.width / 2, _painter.height / 2),
      );
}

/// Une icône de statut : son émoji, sa valeur cernée en bas à droite, à la
/// couleur de sa lecture (`maquette_statuts.py:40-43`).
class StatusIconPainter {
  StatusIconPainter(StatusReadout entry)
      : _emoji = Glyph.emoji(entry.emoji, 22),
        _value = OutlinedLabel(
          entry.restValue,
          fontSize: 16,
          color: StatusReadout.toneColor(entry.tone),
        );

  final Glyph _emoji;
  final OutlinedLabel _value;

  void paint(Canvas canvas, Offset center) {
    _emoji.paintCentered(canvas, center);
    _value.paintCentered(canvas, center + const Offset(13, 13));
  }
}

/// La pastille « +N » des statuts (`maquette_statuts.py:46-48`).
class MorePillPainter {
  MorePillPainter(int count)
      : _label = OutlinedLabel(
          '+$count',
          fontSize: 14,
          color: OrnamentColors.amber,
        );

  final OutlinedLabel _label;

  void paint(Canvas canvas, Rect rect) {
    paintPanel(canvas, rect, radius: morePillRadius, alpha: 240);
    _label.paintCentered(canvas, rect.center);
  }
}

/// Un panneau des ornements : fond sombre arrondi, liseré d'or de 2.
void paintPanel(
  Canvas canvas,
  Rect rect, {
  double radius = 10,
  int alpha = 225,
}) {
  final frame = RRect.fromRectAndRadius(rect, Radius.circular(radius));
  canvas.drawRRect(frame, Paint()..color = OrnamentColors.panel.withAlpha(alpha));
  canvas.drawRRect(
    frame.deflate(1),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = OrnamentColors.gold,
  );
}
```

`lib/game/components/entities/enemy_crest.dart` :

```dart
import 'dart:ui';

import 'package:flame/components.dart';

import '../../systems/intent_texts.dart';
import '../../systems/ornament_layout.dart';
// Le getter `pipRects` de la crête masque la fonction de même nom.
import '../../systems/ornament_layout.dart' as ornament show pipRects;
import '../../systems/status_readout.dart';
import '../widgets/ornament_paint.dart';
import 'combat_health_bar.dart';

/// La pile au-dessus d'un ennemi (spec P-05 vague 3 bis, §5.6, §6.2, §6.4) :
/// de bas en haut, la ligne des statuts, la barre, la marque du tier, les
/// pastilles d'intention. En px réf, la couronne en (0, 0) ; elle ne décide
/// rien et ne reçoit aucun appui (ADR-123, point 8).
class EnemyCrest extends PositionComponent {
  EnemyCrest({
    required this.layout,
    required Sprite mark,
    required Size markPixels,
  }) : super(priority: 1) {
    bar.position = Vector2(layout.bar.left, layout.bar.top);
    _mark = SpriteComponent(
      sprite: mark,
      size: Vector2(markPixels.width, markPixels.height),
      position: Vector2(layout.mark.left, layout.mark.top),
      scale: Vector2.all(markPixelScale),
    );
    addAll([bar, _mark]);
  }

  final EnemyStackLayout layout;
  final CombatHealthBar bar = CombatHealthBar.enemy();
  late final SpriteComponent _mark;

  List<_PipPainter> _pips = const [];
  List<Rect> _pipRects = const [];
  Color? _hoverColor;
  List<StatusIconPainter> _statuses = const [];
  MorePillPainter? _more;

  /// La pastille sous la souris, qui prend le liseré de l'infobulle (§6.4).
  int? hoveredPip;

  /// Les pastilles d'une intention, ou celle d'attente ; [hoverColor] est le
  /// liseré de l'infobulle.
  void setIntent(List<IntentPip> pips, {required Color hoverColor}) {
    _pips = [for (final pip in pips) _PipPainter(pip)];
    _pipRects = ornament.pipRects(
      valueWidths: [for (final pip in _pips) pip.valueWidth],
      bottom: layout.pipsBottom,
    );
    _hoverColor = hoverColor;
    if (hoveredPip != null && hoveredPip! >= _pips.length) hoveredPip = null;
  }

  List<Rect> get pipRects => _pipRects;

  Rect? get pipsBounds => _pipRects.isEmpty
      ? null
      : _pipRects.reduce((a, b) => a.expandToInclude(b));

  /// La pastille sous [local], en px réf de la crête, ou nulle.
  int? pipAt(Offset local) {
    for (var i = 0; i < _pipRects.length; i++) {
      if (_pipRects[i].contains(local)) return i;
    }
    return null;
  }

  /// Les trois statuts montrés et le nombre des cachés (§5.7).
  void setStatuses(List<StatusReadout> shown, int hiddenCount) {
    _statuses = [for (final entry in shown) StatusIconPainter(entry)];
    _more = hiddenCount > 0 ? MorePillPainter(hiddenCount) : null;
  }

  void setMarkFiltering(FilterQuality quality) =>
      _mark.paint.filterQuality = quality;

  /// Ce que la zone de l'ennemi prend de sa pile (A5) : la barre, la marque,
  /// les pastilles, les statuts montrés et le « +N ».
  List<Rect> get zoneRects => [
        layout.bar,
        layout.mark,
        ?pipsBounds,
        for (final center in layout.iconCenters(_statuses.length))
          Rect.fromCenter(center: center, width: statusPitch, height: statusPitch),
        if (_more != null) layout.morePill,
      ];

  @override
  void render(Canvas canvas) {
    for (var i = 0; i < _pips.length; i++) {
      _pips[i].paint(canvas, _pipRects[i], hover: hoveredPip == i ? _hoverColor : null);
    }
    final centers = layout.iconCenters(_statuses.length);
    for (var i = 0; i < _statuses.length; i++) {
      _statuses[i].paint(canvas, centers[i]);
    }
    _more?.paint(canvas, layout.morePill);
  }
}

/// Une pastille d'intention dessinée (D17).
class _PipPainter {
  _PipPainter(this.pip)
      : _icon = Glyph.icon(pip.icon, pipIconSize, pip.color),
        _value = OutlinedLabel(
          pip.value,
          fontSize: pipFontSize,
          color: pip.color,
          fontWeight: pip.waiting ? FontWeight.normal : FontWeight.bold,
          fontStyle: pip.waiting ? FontStyle.italic : null,
          struck: pip.struck,
        );

  final IntentPip pip;
  final Glyph _icon;
  final OutlinedLabel _value;

  double get valueWidth => _value.size.width;

  void paint(Canvas canvas, Rect rect, {Color? hover}) {
    final frame = RRect.fromRectAndRadius(rect, const Radius.circular(pipRadius));
    canvas.drawRRect(frame, Paint()..color = const Color(0xEB0C0A10));
    canvas.drawRRect(
      frame.deflate(1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = hover == null ? 2 : 3
        ..color = hover ?? pip.color,
    );
    _icon.paintCentered(canvas, Offset(rect.left + pipIconX, rect.center.dy));
    _value.paintLeft(canvas, Offset(rect.left + pipValueX, rect.center.dy));
  }
}
```

`lib/game/components/entities/hero_crest.dart` :

```dart
import 'dart:ui';

import 'package:flame/components.dart';

import '../../systems/ornament_layout.dart';
import '../widgets/ornament_paint.dart';
import 'combat_health_bar.dart';

/// Ce qui se pose au-dessus de la tête du héros (spec P-05 vague 3 bis, §5.6,
/// A12) : sa barre, verte, et au-dessus la Puissance puis l'armure. En px
/// réf, la couronne en (0, 0) ; aucun appui propre.
class HeroCrest extends PositionComponent {
  HeroCrest({required this.layout}) : super(priority: 1) {
    bar.position = Vector2(layout.bar.left, layout.bar.top);
    add(bar);
  }

  final HeroOrnamentLayout layout;
  final CombatHealthBar bar = CombatHealthBar.hero();
  List<(Glyph, OutlinedLabel, double)> _pair = const [];

  /// La paire, d'après `maquette_interfaces.py:172-181` : émoji 19 à 11 du
  /// bord, valeur 17 à 24, chaque entrée large de 26 + texte + 12.
  void setStats({required int might, required int armor}) {
    _pair = [
      for (final (emoji, value, color) in [
        ('⚡', might, OrnamentColors.amber),
        ('🛡', armor, OrnamentColors.cyan),
      ])
        () {
          final label = OutlinedLabel('$value', fontSize: 17, color: color);
          return (Glyph.emoji(emoji, 19), label, 26 + label.size.width + 12);
        }(),
    ];
  }

  Rect get _pairRect {
    final width = _pair.fold<double>(0, (sum, item) => sum + item.$3);
    return Rect.fromLTWH(
      layout.statPairOrigin.dx,
      layout.statPairOrigin.dy - 12,
      width,
      24,
    );
  }

  List<Rect> get zoneRects => [layout.bar, if (_pair.isNotEmpty) _pairRect];

  @override
  void render(Canvas canvas) {
    var x = layout.statPairOrigin.dx;
    final y = layout.statPairOrigin.dy;
    for (final (glyph, label, width) in _pair) {
      glyph.paintCentered(canvas, Offset(x + 11, y + 1));
      label.paintLeft(canvas, Offset(x + 24, y));
      x += width;
    }
  }
}
```

`lib/game/components/entities/status_drawer.dart` :

```dart
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/events.dart';

import '../../game_constants.dart';
import '../../systems/status_readout.dart';
import '../widgets/ornament_paint.dart';

/// Les statuts cachés de l'ennemi survolé (spec P-05 vague 3 bis, A20,
/// §5.7) : un panneau au-dessus de toutes les entités, sous la main. Son
/// rectangle appartient à son ennemi avant toute autre zone (A27) : il lui
/// rend l'appui qu'il reçoit.
class StatusDrawer extends PositionComponent with TapCallbacks {
  StatusDrawer() : super(priority: GameConstants.priorityStatusDrawer);

  Object? _owner;
  void Function(int pointerId)? _onTap;
  Rect _panel = Rect.zero;
  List<(StatusIconPainter, Offset)> _icons = const [];

  /// Ouvre le panneau de [owner] : [origin] est sa couronne à l'écran,
  /// [scale] les pixels logiques d'un px réf ; [panel] et [iconCenters] sont
  /// en px réf depuis la couronne.
  void show({
    required Object owner,
    required Vector2 origin,
    required double scale,
    required Rect panel,
    required List<Offset> iconCenters,
    required List<StatusReadout> entries,
    required void Function(int pointerId) onTap,
  }) {
    _owner = owner;
    _onTap = onTap;
    _panel = panel;
    _icons = [
      for (var i = 0; i < entries.length; i++)
        (StatusIconPainter(entries[i]), iconCenters[i]),
    ];
    position = origin;
    this.scale = Vector2.all(scale);
  }

  void hide() {
    _owner = null;
    _onTap = null;
    _icons = const [];
  }

  void hideFor(Object owner) {
    if (_owner == owner) hide();
  }

  /// Le rectangle du panneau ouvert de [owner], à l'écran ; nul sinon.
  Rect? rectOf(Object owner) => _owner == owner ? _screenRect : null;

  /// Le propriétaire du panneau ouvert sous [point], à l'écran ; nul sinon.
  Object? ownerAt(Offset point) =>
      _owner != null && _screenRect.contains(point) ? _owner : null;

  Rect get _screenRect => Rect.fromLTWH(
        position.x + _panel.left * scale.x,
        position.y + _panel.top * scale.y,
        _panel.width * scale.x,
        _panel.height * scale.y,
      );

  @override
  bool containsLocalPoint(Vector2 point) =>
      _owner != null && _panel.contains(point.toOffset());

  @override
  void onTapDown(TapDownEvent event) => _onTap?.call(event.pointerId);

  @override
  void render(Canvas canvas) {
    if (_owner == null) return;
    paintPanel(canvas, _panel);
    for (final (icon, center) in _icons) {
      icon.paint(canvas, center);
    }
  }
}
```

`game_constants.dart`, après `priorityFrostVignette` : `/// Les statuts cachés d'un ennemi survolé (A20) : au-dessus des entités, sous la main.` `static const int priorityStatusDrawer = 5;`.

`enemy_card.dart` (la carte d'aujourd'hui, jusqu'à la Task 5) : l'import `combat_health_bar.dart` ; `late final CombatHealthBar healthBar;` ; `healthBar = CombatHealthBar.enemy()..scale = Vector2.all(1)..position = Vector2(anchorLocalRect.left, anchorLocalRect.top + GameConstants.enemyHealthBarTop);` (le gabarit est en pixels de cadre, l'échelle de la carte fait le reste) ; `_refreshHealthBar` passe `text: '${stats.currentPv}/${stats.maxPv}'`.

ARB — `app_en.arb`, à côté de `sheetHp` : `"heroHpBar": "{current} / {max} HP",` et `"@heroHpBar": { "placeholders": { "current": { "type": "int" }, "max": { "type": "int" } } },` ; `app_fr.arb` : `"heroHpBar": "{current} / {max} PV",`. Puis `flutter gen-l10n`.

`combat_tap_forwarding_test.dart` : l'import et `:38` lisent `CombatHealthBar.enemy()` (`isNot(isA<TapCallbacks>())`), même raison.
- [ ] **Step 4 : vérifier.** `flutter test test/unit/ornament_layout_test.dart test/unit/health_trail_test.dart test/unit/combat_tap_forwarding_test.dart test/unit/heros_draft_game_targeting_test.dart` → vert ; `git grep --untracked -l -w -e EnemyCrest -e HeroCrest -e StatusDrawer -- lib` → leurs trois fichiers seuls (leur lecteur est la Task 5) ; `git grep -n "EnemyHealthBar\|enemy_health_bar" -- lib test` → rien ; `dart analyze` → `No issues found!` ; `flutter test` → **2206** (2202 + 4).
- [ ] **Step 5 : commit.** `git add` par chemin (le `git mv` compris, les trois `app_localizations*.dart`) ; `feat(bestiaire): les ornements, la barre generalisee la crete et les statuts caches`.

### Task 5: L'entité composée, posée sur l'arc

À risque (2.1 et 2.2, D1, D4). La bascule du plateau — l'arc posé à l'échelle de l'écran, depuis le haut, par `s` (B124, `BoardUnit.toScreen`) : `EnemyCard` et `HeroCard` deviennent des entités au sol, à `s·k` et `s`, dont `SilhouetteFx` est la créature et dont les ornements vivent dans un calque ; `LayoutSystem` les pose sur l'arc et par profondeur ; la zone suit le masque ; les effets partent du corps ; la carte d'ennemi de la vague 2 et tout ce qui la servait partent. La fiche garde ici son ×2 d'aujourd'hui (`GameConstants.inspectionScale`), ancrée aux pieds : son facteur, le héros et le rappel neuf sont la Task 6.

**Files :**
- Rewrite : `lib/game/components/entities/combat_entity.dart`, `enemy_card.dart`, `hero_card.dart`, `status_tabs.dart` ; `lib/game/systems/entity_hover.dart`
- Modify : `lib/game/heros_draft_game.dart` (imports `:22`, `:40-41` ; `:70-72`, `:86-87`, `:94-97`, `:120-123`, `:221`, `:293-334`, `:417-424`, `:438-491`, `:551-574`) ; `lib/game/systems/state_sync_system.dart:1-27`, `:49-62`, `:112-135`, `:168-188` ; `lib/game/systems/layout_system.dart:7-8`, `:106-137` ; `lib/game/systems/combat_visual_system.dart:51-75` ; `lib/game/components/visual_effects/card_animator.dart:219-220`, `:269-272`, `:302-320`, `:340`, `:399`, `:425-436`, `:547-562` ; `lib/game/components/widgets/card_interaction_handler.dart:161-166` ; `lib/game/components/visual_effects/frost_shell.dart` (le composant `FrostShell` part, ses constantes restent) ; `lib/game/systems/sprite_metrics.dart:180-185` ; `lib/game/systems/status_readout.dart:31-33`, `:38-41`, `:50`, `:82-83`, `:178`, `:187-189` ; `lib/game/game_constants.dart:13-15`, `:48-49`, `:57-103` ; `lib/models/data/game_data_registry.dart:15`, `:55-63`, `:87`, `:95-107` ; `lib/models/data/tier_mark_data.dart` ; `lib/models/data/location_data.dart:17-34`, `:52-53`, `:82-114` ; `lib/services/game_data_service.dart:5`, `:9`, `:183-189`, `:199-200`, `:208-217`, `:241`, `:262-313` ; `lib/game/systems/hud_layout.dart:18-21` ; `lib/ui/screens/game_screen.dart:318` ; `pubspec.yaml` (`assets:`, par l'outil) ; ARB (quatre clés retirées) et les trois `app_localizations*.dart`
- Delete : `lib/models/data/tier_frame_data.dart` ; `lib/game/systems/{creature_fit,window_background,enemy_row,board_scale}.dart` ; `lib/game/components/entities/{target_outline,health_bar}.dart` ; `lib/game/components/visual_effects/charge_halo.dart` ; `assets/data/tier_frames.json`, `assets/data/frames/`, `assets/data/locations/forest/window_{1,2,3}.png` ; `test/unit/{creature_fit,window_background,enemy_row,board_scale,tier_frames,target_outline}_test.dart`, `test/unit/tier_frame_fixture.dart`
- Create (test) : `test/unit/sprite_metrics_fixture.dart`
- Modify (test) : `test/unit/heros_draft_game_targeting_test.dart`, `combat_tap_forwarding_test.dart`, `entity_hover_test.dart`, `sprite_metrics_test.dart`, `location_catalog_test.dart`, `game_data_registry_preload_test.dart`, `game_data_loader_test.dart:325-350`, `real_bundle_load_test.dart:80`, `:88-99`, `entity_id_convention_test.dart:18-24`, `flame_image_prefix_test.dart:12-35`, `:51-75`, `tier_marks_test.dart:15-31`, `status_readout_test.dart:131-158`, `:160-165`, `:167-179`, `:206-220`, `:366-376`, `tier_mark_fixture.dart`, `hud_layout_test.dart` et `inspection_fit_test.dart` (`boardTopGuard(…, s:)`)

**Interfaces :**
- Consumes : `SpriteMetrics`, `EntityZone` (partie 1) ; `placeOnArc`, `ArcEntity`, `ArcMode`, `arcBandHalfWidth`, `depthRanks` (`arc_layout.dart`) ; `BoardUnit`, `heroFeetRefY` (Task 1) ; `hudUnitFor`, `boardTopGuard` (`hud_layout.dart:11`, `:20`) ; `TierMarkCatalog.markFor` ; `statusIcons`, `EnemyStackLayout`, `HeroOrnamentLayout`, `heroStackAboveCrown` (`ornament_layout.dart`, Task 4) ; `SilhouetteFx`, `SilhouetteOutline`, `FrostVeil` (Task 3) ; `EnemyCrest`, `HeroCrest`, `StatusDrawer`, `CombatHealthBar`, `MorePillPainter`, `OutlinedLabel`, `Glyph`, `paintPanel` (Task 4) ; `EnemyData.shadowPath` (Task 2).
- Produces — `HerosDraftGame` : `HerosDraftGame({..., List<String> creatureSprites = const [], TierMarkCatalog tierMarks = const TierMarkCatalog.empty(), ...})` (au lieu de `tierFrames`) ; `double boardK` ; `double get hudUnit` ; `double get boardGuard` ; `Vector2 get heroFeet` ; `SpriteMetrics metricsOf(String path)` ; `late final StatusDrawer statusDrawer` ; `EnemyCard? enemyAt(Vector2 point)`.
- Produces — `CombatEntity({required SpriteMetrics metrics})` : `metrics`, `ornaments` (`OrnamentLayer`), `silhouette`, `feet`, `crown`, `bodyCenter`, `silhouetteRect`, `pileTop`, `zone`, `zoneContains`, `restScale`, `entityBaseScale`, `refreshRestScale()`, `snapScale()`, `refreshFiltering()`, `flashArmorHit()`, `releaseFrost()` (rend un `FrostVeil?`).
- Produces — `EnemyCard({required EnemyInstance instance, required SpriteMetrics metrics, required String markPath, required Size markPixels, required onTapEnemy})` : `stackLayout`, `markPixels`, `place(Vector2 feet, {required int depth})`, `restPosition`, `playDeath()`, `inspectionRect()` ; `HeroCard(EntityStats stats, {required HeroData hero, required SpriteMetrics metrics})`.
- Produces — `pickHoveredEntity({required List<EntityZone> zones, required int? current, Rect? currentDrawer, required Offset pointer})` ; `boardTopGuard({required double hudUnit, required double s})` (D3) ; `TierMarkCatalog.paths` ; `GameDataRegistry.creatureSprites` ; `GameConstants.priorityEnemyDepthBase = -40`, `priorityFloatingText = 200`.

**Trous confiés à cette tâche :** Review Focus 1, 2 (part repos) et 3 ; « l'ancre des pieds sur les sprites de largeur impaire (la Mage, 229 ; le Berserker, 233) », « `EntityZone.contains` gardé contre une échelle nulle », « le paramètre de `boardTopGuard` » (§4) ; « les particules et l'opacité de mort » ; « un `onGameResize` à taille inchangée ne coupe ni l'agrandissement ni une secousse » ; « six ennemis sur composants montés, la réduction de l'arc, la garde `g`, le filtrage lissé sous `k` < 1 » ; « l'appui sur un ennemi réduit puis agrandi, au bout d'une arme, dans l'anneau de 4 px et juste au-delà » ; « `build/unit_test_assets` ne se purge jamais » ; les tests existants que la bascule casse (spec, Review Focus) : `flame_image_prefix_test.dart:69-75`, `real_bundle_load_test.dart:80` et `:88-99`, `entity_id_convention_test.dart:18-24`, `game_data_registry_preload_test.dart:75-131`, `game_data_loader_test.dart:325-350`, `combat_tap_forwarding_test`, la boucle des cinq tiers de `heros_draft_game_targeting_test`, `entity_hover_test`, `location_catalog_test`.

- [ ] **Step 1 : la fixture et les tests rouges.**
  - `test/unit/sprite_metrics_fixture.dart` : `SpriteMetrics testMetrics({int width = 20, int height = 30, Rect opaque = const Rect.fromLTRB(4, 6, 16, 18)})` — les octets RGBA d'un canevas transparent dont le rectangle `opaque` est à alpha 255 ; `tier_mark_fixture.dart` gagne `Size testMarkPixels(int tier)` (les tailles de `testTierMarkSizes`) et `String testMarkPath(int tier) => 'assets/data/tier_marks/tier_$tier.png'`.
  - `heros_draft_game_targeting_test.dart` — le jeu des tests reçoit `tierMarks: testTierMarks()`, et `_slime` (`:27-33`) `shadowPath: 'slime_shadow.png'` (le test de chargement met son ombre au cache) ; `_enemy(game, id, {int tier = 1, SpriteMetrics? metrics})` construit `EnemyCard(instance:, metrics: metrics ?? testMetrics(), markPath: testMarkPath(tier), markPixels: testMarkPixels(tier), onTapEnemy:)`. Réécrits : `la carte au repos…` devient `l ennemi au repos est a s fois k, un boss aussi` (1280 × 800 : `game.boardUnit.s` ≈ 0,740741, lissé ; `e1.restScale` et `boss.restScale` valent `s · game.boardK`, `boardK` 1 ; puis `game.boardK = 0.87` et `e1.refreshRestScale()` : `e1.scale.x` vaut `s · 0,87` et `e1.ornaments.scale.x` `1 / 0,87`, à `1e-6` (une échelle de `Vector2` est en Float32) — le calque garde les ornements à `s`, D7) ; `la carte d un ennemi mesure le canevas…` devient `l ennemi mesure le canevas de son sprite, ancre a ses pieds` (`size` (20, 30), `anchor` `Anchor(10 / 20, 18 / 30)`) ; `la selection et la surbrillance posees avant le chargement se voient au chargement` met au cache le sprite, l'ombre et la marque (`createTestImage`, comme aujourd'hui `:453-455`) et lit `highlighted.silhouette.outline == SilhouetteOutline.cyan`, `selected.silhouette.outline == SilhouetteOutline.amber` et `selected.silhouette.amberHalo`. Retirés : `la carte ouverte qui sortirait se decale…` (`:433-447`) et la boucle des cinq tiers (`:470-484`). Ajoutés (6) :
    1. `un sprite de largeur impaire : les pieds sur la colonne W ~/ 2` — `testMetrics(width: 229, height: 346, opaque: Rect.fromLTRB(4, 4, 224, 334))` : `anchor.x == 114 / 229` ; après `place(Vector2(640, 600), depth: 0)`, `feet` vaut (640, 600) à `1e-3` (Float32).
    2. `les ennemis prennent la priorite de leur profondeur` — trois ennemis, `game.layoutSystem = LayoutSystem()..game = game` ; `repositionEnemies()` : arc à trois places, `priority` [−39, −40, −38] (pieds 575,6 ; 530 ; 575,6) ; `boardK` 1.
    3. `le heros a ses pieds en 940 s` — `game.heroFeet == Vector2(640, 696)` (940 × 0,740741 = 696,3, calé au pixel).
    4. `un tier sans marque leve (A31)` — un jeu sans marques, `StateSyncSystem()..game = game` reçoit `CombatState(enemies: [_instance('e')])` : `update(0)` lève un `StateError` qui nomme `e` et le tier 1.
    5. `metricsOf leve pour un sprite hors de creatureSprites` — `expect(() => game.metricsOf('absent.png'), throwsStateError)`.
    6. `un prechargement qui echoue ne cree aucun systeme` — un jeu dont `imagesToPreload` est `['absent.png']` : `await runZonedGuarded(() => expectLater(failing.onLoad(), throwsA(anything)), (error, _) => leaked.add(error));` — le cache de Flame garde un `then` sans gestionnaire d'erreur (`flame-1.38.2/lib/src/cache/images.dart:196-201`), et l'échec remonte une seconde fois hors d'`onLoad`, que la zone retient (`import 'dart:async';`) ; puis `failing.stateSyncSystem` reste nul (Review Focus 1).
  - `combat_tap_forwarding_test.dart` (5, réécrit) : `ni la barre ni les cretes ni les languettes ne prennent d appui` (`CombatHealthBar.enemy()`, `CombatHealthBar.hero()`, `HeroCrest(...)`, `StatusTabs(side: StatusSide.right)`) ; `la zone par le masque : l anneau de 4 pixels d art recoit l appui, au-dela non` (`containsLocalPoint(Vector2(0.5, 10))` vrai, `(-0.5, 10)` faux, `(19.5, 10)` vrai, `(20.5, 10)` faux) ; `la barre et la pile recoivent l appui par la zone` (le point du calque (0, −70), soit `(10, -64)` dans l'ennemi à l'échelle 1, vrai ; `(10, -200)` faux) ; `une silhouette vide ne prend que sa pile` (`testMetrics(opaque: Rect.zero)` : `(5, 5)` faux, la barre vraie) ; `sous la reduction et dans la fiche, l anneau suit l echelle` (un ennemi d'un `HerosDraftGame` construit dans le test et redimensionné en 1280 × 800, posé par `e.place(Vector2(640, 400), depth: 0)` — l'agrandissement de la Task 6 lit ses pieds —, `boardK` 0,87 puis `refreshRestScale()`, puis `isInspected = true` et `snapScale()` : à chaque fois `zone.contains` du point `absolutePositionOf(Vector2(0.5, 10))` vrai, de `(-0.5, 10)` faux).
  - `sprite_metrics_test.dart` (+1) : `EntityZone a echelle nulle ne contient que ses rectangles` — `EntityZone(mask: (masque plein), origin: Offset.zero, scale: 0)` : `(0, 0)` faux ; avec `rects: [Rect.fromLTWH(0, 0, 4, 4)]`, `(1, 1)` vrai.
  - `entity_hover_test.dart` (10, réécrit sur `EntityZone` ; les zones de test sont des masques pleins posés) : gardés et réécrits — `le pointeur dans une zone la designe` (`:14-25`), `ailleurs : aucune`, `deux zones qui se recouvrent : la dessinee par-dessus, meme courante` (A27 : la courante ne l'emporte plus hors de son tiroir), `l appui, le survol et le lacher choisissent la meme entite : la derniere dessinee qui contient le point`, `la barre et la pile appartiennent a l ennemi` (un rectangle de la zone) ; neuf, à la place de `dans les languettes deroulees de la courante, hors de sa carte : la courante` (`:27-…`) — `le tiroir ouvert de la courante l emporte sur la zone dessinee par-dessus` (`currentDrawer` contient le point : la courante ; hors du tiroir : la dessinée par-dessus) ; inchangés — les quatre tests d'`inDrawOrder` et de `topmostWhere`. Retirés : les deux tests des languettes voisines au repos (B91), `une languette au repos designe sa carte`, les trois d'`unfoldsInward`, les trois de `la zone d un ennemi` (cinq tiers, coins, gabarit).
  - `location_catalog_test.dart` (13) : `la foret : son decor de combat` (`images` vaut `[combat.png]`) ; retirés : `deux fonds sont refuses`, `quatre fonds sont refuses` ; neuf : `un window_1.png est un nom de fichier inconnu` (`[..._forestKeys(), window_1.png]`, la seule faute contient `nom de fichier inconnu`) ; trois tests se rebâtissent sans les clés `window_<n>` — `un lieu sans combat.png est refuse` sur `rest.png` seul, `deux lieux sont refuses` et `un dossier de lieu hors snake_case est refuse` sans les fonds de leur second dossier — et `le chargement refuse un second lieu` perd `tier_frames.json` et les fonds de son `FakeBundle` ; le test des tailles livrées devient `le lieu courant livre est la foret, son decor a la taille de B74` (`images` vaut le seul décor, 640 × 360) ; `_forestKeys` ne rend que `combat.png`.
  - `game_data_registry_preload_test.dart` (4, réécrits) : `rassemble les sprites de combat, les ombres et les sprites d ennemis sans doublon` ; `ignore les chemins vides` ; `prend le sprite de combat, ni la carte de classe ni l icone ; creatureSprites ne prend pas les ombres` ; `ajoute les cinq marques et le decor du lieu courant` (`tierMarks: testTierMarks()`, un seul `combat.png`).
  - `flame_image_prefix_test.dart` : `les 20 images se chargent sous des cles distinctes egales a leur chemin` — `hasLength(20)` (sept sprites, sept ombres, cinq marques, le décor) ; la boucle finale lit `hero.combatSprite` (`:69-75`).
  - `real_bundle_load_test.dart` : `:80` n'attend plus `tier_frames.json` ; `:88-99` n'attend plus `frames/tier_<n>.png` ni `window_<n>.png`, et attend `combat.png`.
  - `entity_id_convention_test.dart:18-24` : `tier_frames.json` quitte `_configDocuments` (quatre documents ; le doc-commentaire dit « Les quatre »).
  - `game_data_loader_test.dart` : `le demarrage du jeu refuse un registre sans tier_frames.json` (`:325-334`) part ; `assetsMatching…` (`:337-350`) lit `tier_marks/` au lieu de `frames/`, mêmes assertions.
  - `tier_marks_test.dart:15-31` : le `FakeBundle` du premier test perd `tier_frames.json`, `frames/` et les fonds ; mêmes assertions.
  - `status_readout_test.dart` : les attendus de `subtitle` partent (`:138`, `:144`, `:151-157`, `:163`, `:176`, `:214-219`, `:233`, `:236`, et celui de `:366-376`) ; dans `une alteration…`, `two.turnsLeft` vaut 2 à la place de ses sous-titres, et `final one` (`:155`), sans lecteur, part ; `un heros gele : l etat et la baisse de degats…` devient `un heros gele : l etat, au prochain tour puis ce tour` (`title` 'Gelé' pour les deux) ; `une charge sur le heros n a pas de ligne d aide : son sous-titre dit…` devient `une charge sur le heros n a pas de ligne d aide` ; compte inchangé (18).
- [ ] **Step 2 : rougir.** `flutter test test/unit/heros_draft_game_targeting_test.dart test/unit/combat_tap_forwarding_test.dart test/unit/entity_hover_test.dart` → échec de compilation.
- [ ] **Step 3 : implémenter**, en entier.

`lib/game/components/entities/combat_entity.dart` :

```dart
import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/particles.dart';
import 'package:flutter/material.dart' show Colors, Curves, Localizations;
import '../../heros_draft_game.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/entity_stats.dart';
import '../../../models/combat_state.dart';
import '../../../services/audio/game_moment.dart';
import '../../../models/charge_track.dart';
import '../../../models/data/charge_data.dart';
import '../floating_text.dart';
import '../../game_constants.dart';
import '../../systems/board_unit.dart';
import '../../systems/sprite_metrics.dart';
import '../visual_effects/fire_wave_effects.dart';
import '../visual_effects/frost_shell.dart';
import '../visual_effects/silhouette_fx.dart';

/// Le calque des ornements d'une entité (D7) : posé sur sa couronne, une unité
/// y vaut un px réf ; il suit les sursauts de l'entité.
class OrnamentLayer extends PositionComponent with HasVisibility {
  OrnamentLayer({super.position}) : super(priority: 1);
}

/// Une entité de combat au sol (spec P-05 vague 3 bis, §6.1) : sa taille est
/// celle du canevas de son sprite, son ancre ses pieds (A4), son échelle `s·k`
/// ou `s` (§5.5). [silhouette] est la créature ; [ornaments] porte ce qui se
/// pose au-dessus de sa tête.
abstract class CombatEntity extends PositionComponent
    with HasGameReference<HerosDraftGame> {
  CombatEntity({required this.metrics})
      : ornaments = OrnamentLayer(
          position: Vector2(metrics.feetX.toDouble(), metrics.top.toDouble()),
        ),
        super(
          size: Vector2(
            metrics.canvasWidth.toDouble(),
            metrics.canvasHeight.toDouble(),
          ),
          anchor: Anchor(
            metrics.feetX / metrics.canvasWidth,
            metrics.ground / metrics.canvasHeight,
          ),
        );

  /// Delai entre les « +N » de deux coups d'une meme vague de coups.
  static const int chargeHitStaggerMs = 100;
  static const double chargeHitSpreadX = 28;

  final SpriteMetrics metrics;
  final OrnamentLayer ornaments;
  late final SilhouetteFx silhouette;

  String get spritePath;
  String get shadowPath;
  bool get isPlayer;
  EntityStats get stats;

  /// L'échelle de repos : `s·k` pour un ennemi, `s` pour le héros (§5.5).
  double get restScale;

  /// L'échelle à laquelle les effets ramènent l'entité.
  double get entityBaseScale;

  /// La hauteur de la pile au-dessus de la couronne, en px réf.
  double get pileHeight;

  /// Les rectangles de la pile, en px réf, la couronne en (0, 0) : la part
  /// des ornements dans la zone (A5).
  List<Rect> get ornamentRects;

  void refreshBorderVisuals();

  /// La créature, que les teintes des coups visent.
  SpriteComponent get sprite => silhouette;

  /// Pose la créature et le calque des ornements : la première chose que fait
  /// le `onLoad` d'une entité.
  void mountSilhouette() {
    silhouette = SilhouetteFx(
      creature: Sprite(game.images.fromCache(spritePath)),
      shadow: Sprite(game.images.fromCache(shadowPath)),
      metrics: metrics,
    );
    addAll([silhouette, ornaments]);
  }

  String get activeLocale {
    final context = game.buildContext;
    if (context != null) {
      return Localizations.localeOf(context).languageCode;
    }
    return 'fr'; // Langue par défaut en secours
  }

  /// Les textes de la langue active : la couche Flame n'a pas de contexte de
  /// widget où les lire.
  AppLocalizations get l10n => lookupAppLocalizations(Locale(activeLocale));

  /// Le point d'ancrage, au sol (A4).
  Vector2 get feet => absolutePositionOf(
        Vector2(metrics.feetX.toDouble(), metrics.ground.toDouble()),
      );

  /// Au-dessus des pieds, à la hauteur du pixel opaque le plus haut : où
  /// s'empilent la barre et les textes.
  Vector2 get crown => absolutePositionOf(
        Vector2(metrics.feetX.toDouble(), metrics.top.toDouble()),
      );

  /// Entre la couronne et les pieds : où frappent les cartes et partent les
  /// particules.
  Vector2 get bodyCenter => (feet + crown) / 2;

  /// La boîte de la créature, à l'écran.
  Rect get silhouetteRect {
    final box = metrics.box;
    return Rect.fromPoints(
      absolutePositionOf(Vector2(box.left, box.top)).toOffset(),
      absolutePositionOf(Vector2(box.right, box.bottom)).toOffset(),
    );
  }

  /// Le haut de la pile, d'où partent les textes flottants.
  Vector2 get pileTop =>
      crown - Vector2(0, pileHeight * game.boardUnit.s);

  Iterable<Rect> get _shownOrnamentRects =>
      ornaments.isVisible ? ornamentRects : const <Rect>[];

  /// La zone de l'entité à l'écran (A5) : son masque élargi, à l'échelle
  /// affichée, et les rectangles de sa pile.
  EntityZone get zone {
    final origin = absolutePositionOf(Vector2.zero());
    final c = crown;
    final k = absoluteScale.x * ornaments.scale.x;
    return EntityZone(
      mask: metrics.hitMask,
      origin: origin.toOffset(),
      scale: absoluteScale.x,
      rects: [
        for (final r in _shownOrnamentRects)
          Rect.fromLTRB(
            c.x + r.left * k,
            c.y + r.top * k,
            c.x + r.right * k,
            c.y + r.bottom * k,
          ),
      ],
    );
  }

  bool zoneContains(Vector2 point) => zone.contains(point.toOffset());

  /// L'appui suit la même zone : le masque élargi, puis la pile (A5).
  @override
  bool containsLocalPoint(Vector2 point) {
    if (metrics.hitMask.at(point.x.floor(), point.y.floor())) return true;
    final local = Offset(
      (point.x - ornaments.position.x) / ornaments.scale.x,
      (point.y - ornaments.position.y) / ornaments.scale.y,
    );
    return _shownOrnamentRects.any((rect) => rect.contains(local));
  }

  bool _hovered = false;

  /// L'entité est sous la souris.
  bool get isHovered => _hovered;

  /// Sa priorité parmi les entités : le héros, le plus proche, à 0 (A6).
  int get layerPriority => 0;

  /// Le survol ne change plus la priorité (A6) : l'ennemi y ouvre ses statuts
  /// cachés.
  void setHovered(bool hovered) => _hovered = hovered;

  /// Relit l'échelle de repos — `s` ou `k` ont changé — et la compensation
  /// des ornements (D7), puis le filtrage.
  void refreshRestScale() {
    ornaments.scale = Vector2.all(game.boardUnit.s / restScale);
    snapScale();
    if (isLoaded) refreshFiltering();
  }

  /// Pose l'échelle de base.
  void snapScale() => scale = Vector2.all(entityBaseScale);

  /// Net si et seulement si l'échelle physique affichée est entière (§5.1).
  void refreshFiltering() {
    final crisp = BoardUnit.crispAt(
      entityBaseScale * game.boardUnit.devicePixelRatio,
    );
    silhouette.paint.filterQuality =
        crisp ? FilterQuality.none : FilterQuality.medium;
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    refreshRestScale();
  }

  /// L'éclat cyan d'un coup encaissé sur l'armure (§5.8, D20).
  void flashArmorHit() => silhouette.flash();

  void shieldHitAnimation() {
    removeAll(children.whereType<ScaleEffect>());
    final double bScale = entityBaseScale;

    // Bump d'échelle pour l'armure
    add(
      SequenceEffect([
        ScaleEffect.to(
          Vector2.all(bScale * 1.08),
          EffectController(duration: 0.06, curve: Curves.easeOut),
        ),
        ScaleEffect.to(
          Vector2.all(bScale),
          EffectController(duration: 0.2, curve: Curves.easeIn),
          onComplete: () {
            refreshBorderVisuals();
          },
        ),
      ]),
    );

    flashArmorHit();
  }
```

  `shakeAndFlashAnimation` (`:181-235` d'aujourd'hui), `_replaceSpriteTint` et `_spriteTint` (`:270-278`), `emberFlash` et `_emberSeconds` (`:280-301`), `dashAnimation` (`:303-317`), `_squeezeAnimation` (`:419-436`), `onRemove` (`:438-443`), `_frostKind` et `_hasActiveAmplify` (`:445-465`) et `triggerHitReactions` (`:467-549`) se recopient tels quels, sauf les lignes qui suivent ; `_localZone`, `zone` (en rectangles), `addStatusTabs`, `refreshStatusTabs`, `leftTabs`, `rightTabs`, `anchorLocalRect`, `windowLocalRect`, `bodyLocalRect` et le déroulé de `setHovered` partent :

```dart
  void spawnDamageParticles({required Color color, required int count}) {
    final rand = Random();
    final centerPos = bodyCenter;

    game.add(
      ParticleSystemComponent(
        particle: Particle.generate(
          count: count,
          lifespan: 0.6,
          generator: (i) {
            final angle = rand.nextDouble() * 2 * pi;
            final targetOffset =
                Vector2(cos(angle), sin(angle)) * (40 + rand.nextDouble() * 60);

            return MovingParticle(
              curve: Curves.easeOutCubic,
              from: centerPos,
              to: centerPos + targetOffset,
              child: ScaledParticle(
                child: CircleParticle(
                  radius: 1.5 + rand.nextDouble() * 2.0,
                  paint: Paint()
                    ..color = color.withValues(alpha: 0.95)
                    ..style = PaintingStyle.fill,
                ),
              ),
            );
          },
        ),
      )..priority = GameConstants.priorityFloatingText,
    );
  }

  void spawnFloatingText(
    String text,
    Color color,
    Vector2 globalPos, {
    bool isCritical = false,
    bool isPoison = false,
    bool isShield = false,
  }) {
    final ft = FloatingText(
      text: text,
      color: color,
      position: globalPos,
      isUpward: isPlayer,
      isCritical: isCritical,
      isPoison: isPoison,
      isShield: isShield,
    );
    ft.priority = GameConstants.priorityFloatingText;
    game.add(ft);
  }

  /// Le « +N » de chaque coup que le nouvel etat a de plus que l'ancien, un
  /// texte par coup, decales dans le temps et de cote, au haut de la pile.
  void _spawnChargeHitBonuses(EntityStats oldStats, EntityStats newStats) {
    final fresh = newStats.chargeHits.skip(oldStats.chargeHits.length).toList();
    for (var k = 0; k < fresh.length; k++) {
      final text = '+${fresh[k].bonus}';
      final offsetX = (k - (fresh.length - 1) / 2) * chargeHitSpreadX;
      Future.delayed(Duration(milliseconds: k * chargeHitStaggerMs), () {
        if (!isMounted) return;
        spawnFloatingText(
          text,
          SilhouetteFx.chargeColor,
          pileTop + Vector2(offsetX, 0),
        );
      });
    }
  }

  FrostVeil? _frostVeil;
  FrostVignette? _frostVignette;

  /// Pose et retire les etats qui durent, a la transition de leur piste de
  /// charge : le halo jaune d'une piste `amplifyHits` active, le voile de gel
  /// d'une piste `skipAction` en attente ou `weakenDealt` active, et le givre
  /// aux coins de l'ecran pour cette derniere.
  void refreshChargeVisuals(EntityStats oldStats, EntityStats newStats) {
    final wasHaloed = _hasActiveAmplify(oldStats);
    final isHaloed = _hasActiveAmplify(newStats);
    if (isHaloed != wasHaloed) silhouette.setChargeHalo(isHaloed);

    final oldFrost = _frostKind(oldStats);
    final newFrost = _frostKind(newStats);
    if (newFrost != null && oldFrost == null) {
      _frostVeil = silhouette.raiseFrost(
        newFrost == RuptureKind.skipAction
            ? FrostShell.enemyOpacity
            : FrostShell.heroOpacity,
      );
      if (newFrost == RuptureKind.skipAction) {
        _squeezeAnimation();
      } else {
        _frostVignette = FrostVignette(
          size: game.size.clone(),
          priority: GameConstants.priorityFrostVignette,
        );
        game.add(_frostVignette!);
      }
    } else if (newFrost == null && oldFrost != null) {
      _frostVeil?.fadeOut();
      _frostVeil = null;
      _frostVignette?.fadeOut();
      _frostVignette = null;
    }
  }

  /// Cesse de tenir le voile et le rend (nul s'il n'y en a pas) : il reste
  /// posé, mais aucune transition ne le retrouve plus (R7).
  FrostVeil? releaseFrost() {
    final veil = _frostVeil;
    _frostVeil = null;
    return veil;
  }
```

  et, dans `triggerHitReactions`, les trois textes : la perte d'armure en `bodyCenter` (au lieu de `position + Vector2(0, (anchorLocalRect.height / 2 - 20) * scale.y)`), le gain en `pileTop`, la perte de PV en `bodyCenter` (`verticalOffset` part).

`lib/game/components/entities/enemy_card.dart` :

```dart
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart' show Colors;
import '../../../models/entity_stats.dart';
import '../../../models/data/enemy_data.dart';
import '../../../models/enemy_action.dart';
import '../../../models/enemy_instance.dart';
import '../../game_constants.dart';
import '../../systems/armor_veil.dart';
import '../../systems/board_unit.dart';
import '../../systems/intent_texts.dart';
import '../../systems/ornament_layout.dart';
import '../../systems/status_readout.dart';
import '../visual_effects/frost_shell.dart';
import '../visual_effects/silhouette_fx.dart';
import '../effect_icon.dart';
import 'combat_entity.dart';
import 'enemy_crest.dart';

/// Un ennemi sur le plateau, nu sur le sol (spec P-05 vague 3 bis, §6.1) : sa
/// créature, et au-dessus de sa tête sa pile — intention, marque du tier,
/// barre, statuts.
class EnemyCard extends CombatEntity with TapCallbacks {
  EnemyCard({
    required this.instance,
    required super.metrics,
    required this.markPath,
    required this.markPixels,
    required this.onTapEnemy,
  }) : _armorPeak = instance.stats.armure;

  EnemyInstance instance;

  /// La marque du tier et sa taille en pixels de cadre, lues à la naissance
  /// (D6) : l'arc lit la pile avant le chargement.
  final String markPath;
  final Size markPixels;

  /// Le toucher de l'ennemi, n'importe où dans sa zone, avec le pointeur de
  /// l'appui : `HerosDraftGame` le retient quand il ouvre ou garde une fiche.
  final void Function(EnemyCard enemy, int pointerId) onTapEnemy;

  late final EnemyStackLayout stackLayout =
      EnemyStackLayout.of(crown: Offset.zero, markPixels: markPixels);
  EnemyCrest? _crest;

  @override
  bool get isPlayer => false;
  @override
  String get spritePath => data.spritePath;
  @override
  String get shadowPath => data.shadowPath;

  String get id => instance.id;
  EnemyData get data => instance.data;
  @override
  EntityStats get stats => instance.stats;

  bool isSelected = false;
  bool isDead = false;
  bool isPendingDeath = false;
  EnemyInstance? _pendingVisualInstance;
  bool _pendingFireDamage = false;
  bool _holdingVisualStats = false;

  /// Le plus haut montant d'armure atteint depuis qu'elle est tombee a 0 : le
  /// plein du voile de la barre de PV (`ArmorVeil`).
  int _armorPeak;

  ({List<StatusReadout> shown, List<StatusReadout> hidden}) _statuses =
      (shown: const [], hidden: const []);

  @override
  double get restScale => game.boardUnit.s * game.boardK;

  /// L'échelle à laquelle les effets ramènent l'ennemi : agrandi tant que sa
  /// fiche est ouverte.
  double get baseScale =>
      restScale * (_isInspected ? GameConstants.inspectionScale : 1.0);

  @override
  double get entityBaseScale => baseScale;

  @override
  double get pileHeight => stackLayout.stack;

  @override
  List<Rect> get ornamentRects =>
      _crest?.zoneRects ?? [stackLayout.bar, stackLayout.mark];

  bool _isInspected = false;

  /// La fiche de cet ennemi est ouverte. Seul `HerosDraftGame` l'écrit.
  bool get isInspected => _isInspected;
  set isInspected(bool value) {
    _isInspected = value;
    if (isLoaded) _refreshBorderVisuals();
  }

  /// Les pieds que l'arc donne à l'ennemi (§5.3).
  Vector2 restPosition = Vector2.zero();

  /// Les pieds vers lesquels l'ennemi va : chaque placement s'ajoute à la
  /// position par écart relatif, si bien qu'une secousse en vol, qui revient
  /// à 0, ne fausse jamais l'arrivée (ADR-121, point 6).
  Vector2 _headingTo = Vector2.zero();
  int _depth = 0;

  ScaleEffect? _inspectionScale;
  double? _inspectionScaleTarget;

  /// Pose l'échelle de base, sauf si l'agrandissement de la fiche y va déjà :
  /// chaque reconstruction de `GameScreen` rappelle `onGameResize` à taille
  /// inchangée, et ne doit pas couper l'animation.
  @override
  void snapScale() {
    final target = baseScale;
    final running = _inspectionScale;
    if (running != null &&
        !running.isRemoving &&
        !running.isRemoved &&
        _inspectionScaleTarget == target) {
      return;
    }
    running?.removeFromParent();
    _inspectionScale = null;
    scale = Vector2.all(target);
  }

  static bool _carriesScale(Component c) =>
      c is ScaleEffect ||
      (c is SequenceEffect && c.children.any((e) => e is ScaleEffect));

  /// Pose les pieds et le rang de profondeur que l'arc donne à l'ennemi.
  /// `LayoutSystem.repositionEnemies` est le seul à l'appeler.
  void place(Vector2 feet, {required int depth}) {
    restPosition = feet.clone();
    position += feet - _headingTo;
    _headingTo = feet.clone();
    _depth = depth;
    priority = layerPriority;
    refreshRestScale();
  }

  /// Le temps écoulé du retour d'un ennemi fermé qui reste au-dessus du voile
  /// pendant qu'il s'efface ; nul hors de ce retour.
  double? _returnAboveVeil;

  @override
  int get layerPriority => _isInspected || _returnAboveVeil != null
      ? GameConstants.priorityInspectedEnemy
      : GameConstants.priorityEnemyDepthBase + _depth;

  /// Joue l'agrandissement ou le retour, sur place, ancré aux pieds.
  void animateInspection({bool aboveVeil = false}) {
    _returnAboveVeil = !_isInspected && aboveVeil ? 0 : null;
    priority = layerPriority;
    _inspectionScale?.removeFromParent();
    removeAll(children.where(_carriesScale).toList());
    _inspectionScaleTarget = baseScale;
    add(
      _inspectionScale = ScaleEffect.to(
        Vector2.all(baseScale),
        EffectController(duration: GameConstants.inspectionSeconds),
      ),
    );
    _refreshBorderVisuals();
  }

  /// La silhouette de l'ennemi ouvert à l'arrivée, ancrée à ses pieds.
  Rect inspectionRect() {
    final box = metrics.box;
    final s = baseScale;
    return Rect.fromLTRB(
      restPosition.x + (box.left - metrics.feetX) * s,
      restPosition.y + (box.top - metrics.ground) * s,
      restPosition.x + (box.right - metrics.feetX) * s,
      restPosition.y + (box.bottom - metrics.ground) * s,
    );
  }

  @override
  void refreshBorderVisuals() => _refreshBorderVisuals();

  @override
  Future<void> onLoad() async {
    mountSilhouette();
    final crest = EnemyCrest(
      layout: stackLayout,
      mark: Sprite(game.images.fromCache(markPath)),
      markPixels: markPixels,
    );
    _crest = crest;
    ornaments.add(crest);
    refreshRestScale();
    refreshFiltering();
    _refreshHealthBar();
    _refreshIntent();
    _refreshStatuses();
    _refreshBorderVisuals();
  }

  /// La marque se filtre à son échelle physique, `2·s·dpr` (§5.1).
  @override
  void refreshFiltering() {
    super.refreshFiltering();
    final unit = game.boardUnit;
    _crest?.setMarkFiltering(
      BoardUnit.crispAt(markPixelScale * unit.s * unit.devicePixelRatio)
          ? FilterQuality.none
          : FilterQuality.medium,
    );
  }

  void _refreshHealthBar() {
    _crest?.bar.setValues(
      currentPv: stats.currentPv,
      maxPv: stats.maxPv,
      armor: stats.armure,
      veil: ArmorVeil.fraction(armor: stats.armure, peak: _armorPeak),
      text: '${stats.currentPv}/${stats.maxPv}',
    );
  }

  void _refreshIntent() {
    final crest = _crest;
    if (crest == null) return;
    final intent = instance.effectiveIntent;
    final skipped = intent != null && instance.skippingCharge != null;
    final pips = IntentPips.of(intent, skipped: skipped, l10n: l10n);
    crest.setIntent(
      pips,
      hoverColor: skipped ? Colors.lightBlueAccent : pips.first.color,
    );
  }

  void _refreshStatuses() {
    _statuses = statusIcons(
      StatusReadout.of(stats, game.chargeCatalog, l10n, activeLocale),
    );
    _crest?.setStatuses(_statuses.shown, _statuses.hidden.length);
    if (isHovered) _openDrawer();
  }

  /// Survolé, l'ennemi ouvre ses statuts cachés (A20).
  @override
  void setHovered(bool hovered) {
    super.setHovered(hovered);
    if (hovered) {
      _openDrawer();
    } else {
      game.statusDrawer.hideFor(this);
    }
  }

  void _openDrawer() {
    final hidden = _statuses.hidden;
    if (hidden.isEmpty || !ornaments.isVisible) {
      game.statusDrawer.hideFor(this);
      return;
    }
    game.statusDrawer.show(
      owner: this,
      origin: crown,
      scale: game.boardUnit.s,
      panel: stackLayout.drawer(hidden.length),
      iconCenters: stackLayout.drawerIconCenters(hidden.length),
      entries: hidden,
      onTap: (pointerId) => onTapEnemy(this, pointerId),
    );
  }

  String _brokenNameOf(String chargeId) =>
      game.chargeCatalog[chargeId]?.brokenName(activeLocale) ?? '';
```

  `updateStats`, `holdVisualStats` et `resolvePendingVisualStats` (`:352-381` d'aujourd'hui) se recopient tels quels ; puis :

```dart
  /// L'unique application d'un etat a l'ennemi, que `updateStats` la joue tout
  /// de suite ou que `resolvePendingVisualStats` la rejoue apres l'impact.
  void _applyInstance(EnemyInstance next, {bool fireDamage = false}) {
    triggerHitReactions(stats, next.stats, fireDamage: fireDamage);
    refreshChargeVisuals(stats, next.stats);
    _armorPeak = ArmorVeil.nextPeak(
      peak: _armorPeak,
      oldArmor: stats.armure,
      newArmor: next.stats.armure,
    );
    instance = next;
    _refreshHealthBar();
    _refreshIntent();
    _refreshStatuses();
  }

  /// Fiche ouverte ou ennemi choisi : le contour ambre et son halo ; cible
  /// possible : le contour cyan ; au repos, rien (B107, §5.8).
  void _refreshBorderVisuals() {
    final amber = _isInspected || isSelected;
    silhouette
      ..outline = amber
          ? SilhouetteOutline.amber
          : _isHighlighted
              ? SilhouetteOutline.cyan
              : SilhouetteOutline.none
      ..amberHalo = amber;
  }

  void setSelection(bool selected) {
    isSelected = selected;
    if (!isLoaded) return;
    _refreshBorderVisuals();
  }

  bool _isHighlighted = false;

  void setHighlight(bool highlight) {
    if (_isHighlighted == highlight) return;
    _isHighlighted = highlight;
    if (!isLoaded) return;
    _refreshBorderVisuals();
  }

  @override
  void update(double dt) {
    super.update(dt);
    // Lu avant les effets de l'ennemi, que Flame met à jour après lui : la fin
    // se constate à l'image qui suit celle où le retour s'est achevé.
    final returned = _returnAboveVeil;
    if (returned != null) {
      if (returned >= GameConstants.inspectionSeconds) {
        _returnAboveVeil = null;
        priority = layerPriority;
      } else {
        _returnAboveVeil = returned + dt;
      }
    }
  }

  @override
  void dashAnimation({bool isDownward = true}) {
    super.dashAnimation(isDownward: isDownward);
  }

  void buffAnimation(EnemyActionCue cue) {
    final effectIcon = EffectIcon(
      iconType: cue == EnemyActionCue.guard ? 'defend' : 'buff',
      position: pileTop,
    );
    effectIcon.priority = GameConstants.priorityFloatingText;
    game.add(effectIcon);
  }

  /// L'action perdue d'un ennemi gele (spec P-53, §5.2, G-a) : trois secousses
  /// a la place de l'elan, puis le voile se brise et l'etat rompu flotte
  /// au-dessus de la pile. Le voile n'est plus tenu des le debut, pour que
  /// l'etat consomme, qui arrive vers la fin des secousses, n'en trouve aucun
  /// a faire fondre.
  void frozenTurnAnimation() {
    final veil = releaseFrost();
    final skipping = instance.skippingCharge;
    final name = skipping == null ? '' : _brokenNameOf(skipping);
    add(
      MoveEffect.by(
        Vector2(10, 0),
        EffectController(
          duration: GameConstants.combatDelayFrozenShakeMs / 1000 / 6,
          alternate: true,
          repeatCount: 3,
        ),
        onComplete: () {
          veil?.shatter();
          if (name.isEmpty || !isMounted) return;
          spawnFloatingText(name, FrostShell.veilColor, pileTop);
        },
      ),
    );
  }

  /// La mort (D8) : la créature, son ombre et ses canaux s'estompent, la pile
  /// disparaît, l'ennemi s'écrase vers ses pieds puis part.
  void playDeath() {
    isDead = true;
    isPendingDeath = true;
    ornaments.isVisible = false;
    game.statusDrawer.hideFor(this);
    if (isLoaded) {
      silhouette.add(OpacityEffect.to(0.0, EffectController(duration: 0.4)));
    }
    add(
      ScaleEffect.to(
        Vector2.zero(),
        EffectController(duration: 0.4),
        onComplete: removeFromParent,
      ),
    );
  }

  @override
  void onTapDown(TapDownEvent event) {
    onTapEnemy(this, event.pointerId);
  }
}
```

`lib/game/components/entities/hero_card.dart` :

```dart
import 'dart:ui';

import 'package:flame/events.dart';
import '../../../models/entity_stats.dart';
import '../effect_icon.dart';
import '../../../models/data/card_data.dart';
import '../../../models/data/charge_data.dart';
import '../../../models/data/hero_data.dart';
import '../../../services/audio/game_moment.dart';
import '../../game_constants.dart';
import '../../systems/charge_rules.dart';
import '../../systems/ornament_layout.dart';
import '../../systems/passives/passive_counters.dart';
import '../../systems/status_readout.dart';
import '../visual_effects/fire_wave_effects.dart';
import '../visual_effects/silhouette_fx.dart';
import 'combat_entity.dart';
import 'hero_crest.dart';
import 'status_tabs.dart';

/// Le héros sur le plateau, nu sur le sol comme les ennemis (spec P-05 vague
/// 3 bis, B115, §6.2) : sa créature, sa barre et sa paire au-dessus de sa
/// tête, ses languettes contre ses flancs.
class HeroCard extends CombatEntity with TapCallbacks {
  HeroCard(this.stats, {required this.hero, required super.metrics});

  @override
  EntityStats stats;
  final HeroData hero;
  bool suppressArmorChangeAnimation = false;

  HeroCrest? _crest;
  final StatusTabs bonusTabs = StatusTabs(side: StatusSide.left);
  final StatusTabs alterationTabs = StatusTabs(side: StatusSide.right);

  /// Ses ornements, dans le repère du calque : la couronne en (0, 0), les
  /// pieds dessous, sa silhouette au repos.
  late final HeroOrnamentLayout ornamentLayout = HeroOrnamentLayout.of(
    feet: Offset(0, metrics.height.toDouble()),
    crown: Offset.zero,
    silhouette: Rect.fromLTRB(
      metrics.box.left - metrics.feetX,
      metrics.box.top - metrics.top,
      metrics.box.right - metrics.feetX,
      metrics.box.bottom - metrics.top,
    ),
  );

  @override
  bool get isPlayer => true;
  @override
  String get spritePath => hero.combatSprite;
  @override
  String get shadowPath => hero.combatShadow;

  @override
  double get restScale => game.boardUnit.s;

  @override
  double get entityBaseScale => restScale;

  @override
  double get pileHeight => heroStackAboveCrown;

  @override
  List<Rect> get ornamentRects => [
        ...?_crest?.zoneRects,
        ...bonusTabs.zoneRects,
        ...alterationTabs.zoneRects,
      ];

  @override
  void refreshBorderVisuals() => _refreshBorderVisuals();

  /// L'id du compteur du passif actif, que la languette nomme « Compteur ».
  String? get _counterId {
    final passive = game.currentRunState?.activePassive;
    return passive == null ? null : PassiveCounters.idOf(passive);
  }

  bool _isHighlighted = false;

  /// Cible possible d'une carte sur soi : le contour cyan (§5.8).
  void setHighlight(bool highlight) {
    if (_isHighlighted == highlight) return;
    _isHighlighted = highlight;
    if (isLoaded) _refreshBorderVisuals();
  }

  void _refreshBorderVisuals() {
    silhouette.outline =
        _isHighlighted ? SilhouetteOutline.cyan : SilhouetteOutline.none;
  }

  @override
  void onTapDown(TapDownEvent event) {
    super.onTapDown(event);

    // Système Click-to-Play : Ciblage de soi-même
    if (game.focusedCard != null) {
      if (game.focusedCard!.card.data.target == CardTarget.self) {
        final cardToPlay = game.focusedCard!;
        if (!cardToPlay.canAfford) {
          game.audio.onMoment(GameMoment.insufficientMana);
          cardToPlay.shakeAnimation();
          return;
        }
        game.setFocusedCard(null);
        bool played = game.tryPlayCard(cardToPlay, null);
        if (played) {
          return;
        }
      }
    }
  }

  @override
  Future<void> onLoad() async {
    mountSilhouette();
    final crest = HeroCrest(layout: ornamentLayout);
    _crest = crest;
    bonusTabs.place(ornamentLayout);
    alterationTabs.place(ornamentLayout);
    ornaments.addAll([crest, bonusTabs, alterationTabs]);
    refreshRestScale();
    refreshFiltering();
    _refreshOrnaments();
    _refreshBorderVisuals();
  }

  /// La barre, la paire et les languettes, relues sur [stats].
  void _refreshOrnaments() {
    _crest?.bar.setValues(
      currentPv: stats.currentPv,
      maxPv: stats.maxPv,
      armor: stats.armure,
      veil: stats.maxPv > 0
          ? (stats.armure / stats.maxPv).clamp(0.0, 1.0).toDouble()
          : 0.0,
      text: l10n.heroHpBar(stats.currentPv, stats.maxPv),
    );
    _crest?.setStats(might: stats.effectiveMight, armor: stats.armure);
    final readout = StatusReadout.of(
      stats,
      game.chargeCatalog,
      l10n,
      activeLocale,
      counterId: _counterId,
    );
    bonusTabs.setEntries(readout.left);
    alterationTabs.setEntries(readout.right);
  }
```

  `_pendingStats`, `_pendingSuppressArmorChange`, `updateStats`, `resolvePendingVisualStats` (`:165-199` d'aujourd'hui) et `_ownFire` (`:224-247`) se recopient tels quels ; puis :

```dart
  void _applyStats(EntityStats newStats, bool suppressArmorChange) {
    final ownFire = _ownFire(stats, newStats);
    triggerHitReactions(
      stats,
      newStats,
      suppressArmorChange: suppressArmorChange,
      fireDamage: ownFire.burst || ownFire.ember,
    );
    // Apres les reactions : le rougeoiement remplace la teinte des degats.
    if (ownFire.burst) {
      game.add(
        FireBurst(
          position: bodyCenter,
          radius: 1.5 * silhouetteRect.width,
        ),
      );
    }
    if (ownFire.ember) emberFlash();
    refreshChargeVisuals(stats, newStats);
    stats = newStats;
    _refreshOrnaments();
  }

  void buffAnimation(String iconType) {
    final effectIcon = EffectIcon(iconType: iconType, position: pileTop);
    effectIcon.priority = GameConstants.priorityFloatingText;
    game.add(effectIcon);
  }
}
```

`lib/game/components/entities/status_tabs.dart` (réécrit ; le déroulé et `StatusReadout.subtitle` partent, §4.5) :

```dart
import 'dart:ui';

import 'package:flame/components.dart';

import '../../systems/ornament_layout.dart';
import '../../systems/status_readout.dart';
import '../widgets/ornament_paint.dart';

/// Les languettes d'un flanc du héros, au repos seulement (spec P-05 vague 3
/// bis, §6.2, B118) : les bonus contre le flanc gauche, les altérations contre
/// le droit, 36 × 46 px réf, l'émoji en haut, la valeur dessous ; au-delà de
/// trois, « +N ». En px réf, dans le calque du héros ; aucun appui propre.
class StatusTabs extends PositionComponent {
  StatusTabs({required this.side}) : super(priority: 1);

  final StatusSide side;
  HeroOrnamentLayout? _layout;
  List<_Tab> _tabs = const [];
  MorePillPainter? _more;

  void place(HeroOrnamentLayout layout) => _layout = layout;

  void setEntries(List<StatusReadout> entries) {
    _tabs = [for (final entry in entries.take(shownStatusCount)) _Tab(entry)];
    final hidden = entries.length - _tabs.length;
    _more = hidden > 0 ? MorePillPainter(hidden) : null;
  }

  /// La part des languettes dans la zone du héros (A5).
  List<Rect> get zoneRects {
    final layout = _layout;
    if (layout == null) return const [];
    return [
      for (var i = 0; i < _tabs.length; i++) layout.tabSlot(side, i),
      if (_more != null) layout.morePill(side),
    ];
  }

  @override
  void render(Canvas canvas) {
    final layout = _layout;
    if (layout == null) return;
    for (var i = 0; i < _tabs.length; i++) {
      _tabs[i].paint(canvas, layout.tabSlot(side, i));
    }
    _more?.paint(canvas, layout.morePill(side));
  }
}

/// Une languette, d'après `maquette_interfaces.py:195-205`.
class _Tab {
  _Tab(StatusReadout entry)
      : _emoji = Glyph.emoji(entry.emoji, 22),
        _value = OutlinedLabel(
          entry.restValue,
          fontSize: 14,
          color: StatusReadout.toneColor(entry.tone),
        );

  final Glyph _emoji;
  final OutlinedLabel _value;

  void paint(Canvas canvas, Rect slot) {
    paintPanel(canvas, slot, radius: 6, alpha: 235);
    _emoji.paintCentered(canvas, slot.topLeft + const Offset(18, 15));
    _value.paintCentered(canvas, slot.topLeft + const Offset(18, 35));
  }
}
```

`lib/game/systems/entity_hover.dart` (réécrit ; `enemyWindowRect`, `enemyTemplateRect`, `enemyZoneRect`, `unfoldsInward` partent, `inDrawOrder` et `topmostWhere` restent tels quels, doc-commentaires compris, hors la phrase des languettes de `topmostWhere`, qui devient « quand deux zones se chevauchent ») ; le fichier importe `dart:ui` et `sprite_metrics.dart`, et la fonction du survol devient :

```dart
/// L'entité que le pointeur survole parmi [zones], une par entité vivante
/// dans l'ordre de dessin ([inDrawOrder]) : la dernière dessinée dont la zone
/// contient le pointeur, comme l'appui et le lâcher (A27) ; mais dans
/// [currentDrawer], le tiroir ouvert de la courante, la courante, avant toute
/// autre zone ; sinon `null`.
int? pickHoveredEntity({
  required List<EntityZone> zones,
  required int? current,
  Rect? currentDrawer,
  required Offset pointer,
}) {
  if (current != null &&
      current < zones.length &&
      currentDrawer != null &&
      currentDrawer.contains(pointer)) {
    return current;
  }
  return topmostWhere(
    [for (var index = 0; index < zones.length; index++) index],
    (index) => zones[index].contains(pointer),
  );
}
```

`lib/game/systems/sprite_metrics.dart:180-185` — `EntityZone.contains` gardé contre une échelle nulle (une entité qui meurt s'écrase à 0) :

```dart
  bool contains(Offset point) {
    if (rects.any((rect) => rect.contains(point))) return true;
    if (scale <= 0) return false;
    final x = ((point.dx - origin.dx) / scale).floor();
    final y = ((point.dy - origin.dy) / scale).floor();
    return mask.at(x, y);
  }
```

`lib/game/heros_draft_game.dart` — les membres remplacés, dans l'ordre du fichier. Les imports : `tier_frame_data.dart` (`:22`) devient `tier_mark_data.dart` ; `board_scale.dart` et `enemy_row.dart` (`:40-41`) partent ; s'ajoutent `components/entities/status_drawer.dart`, `systems/board_unit.dart`, `systems/hud_layout.dart`, `systems/sprite_metrics.dart`. Puis :

```dart
  /// L'entité sous la souris, ennemi ou héros : un ennemi survolé ouvre ses
  /// statuts cachés. Nulle au doigt, qui ne survole jamais.
  CombatEntity? hoveredEntity;
```

  `heroRowY` (`:86-87`) et `boardScale` (`:94-97`) partent ; `boardUnit` (Task 3) reste, suivi de :

```dart
  /// Le facteur commun de l'arc (A7), que seul `LayoutSystem.repositionEnemies`
  /// écrit.
  double boardK = 1;

  /// L'unité du HUD, `u` (A15).
  double get hudUnit => hudUnitFor(size.y);

  /// La garde du haut du plateau, `g`, en px réf de plateau (A15).
  double get boardGuard => boardTopGuard(hudUnit: hudUnit, s: boardUnit.s);

  /// Les pieds du héros, en (W/2, 940·s), depuis le haut de l'écran (B109,
  /// B124).
  Vector2 get heroFeet {
    final feet = boardUnit.toScreen(
      const Offset(960, heroFeetRefY),
      screenWidth: size.x,
    );
    return Vector2(feet.dx, feet.dy);
  }
```

  à la place de `tierFrames` (`:120-123`) :

```dart
  /// Les marques des tiers, injectées comme [chargeCatalog] : un ennemi y
  /// prend celle de son tier. Vide, aucun ennemi ne naît (`StateSyncSystem` le
  /// refuse, A31).
  final TierMarkCatalog tierMarks;

  /// Les sprites dont les métriques se lisent au chargement (A2) : les
  /// créatures, jamais leurs ombres.
  final List<String> creatureSprites;

  final Map<String, SpriteMetrics> _metrics = {};

  /// Les métriques du sprite [path], lues sur son alpha au chargement. Sans
  /// repli : un sprite hors de [creatureSprites] est un bug de données.
  SpriteMetrics metricsOf(String path) =>
      _metrics[path] ??
      (throw StateError(
        'Aucune metrique pour $path : le sprite n est pas dans creatureSprites',
      ));

  /// Le panneau des statuts cachés de l'ennemi survolé (A20).
  late final StatusDrawer statusDrawer = StatusDrawer();
```

  au constructeur, `this.tierFrames = const TierFrameTable.empty(),` (`:221`) devient `this.tierMarks = const TierMarkCatalog.empty(), this.creatureSprites = const [],` ; puis le survol (`:293-334`) :

```dart
  void refreshEntityHover() {
    if (inspectedEnemy != null) {
      _setHoveredEntity(null);
      return;
    }
    final hero = heroCard;
    final entities = [
      for (final entity in _inDrawOrder(children.whereType<CombatEntity>()))
        if (entity == hero
            ? entity.isLoaded
            : entity is EnemyCard &&
                enemyCards.contains(entity) &&
                _isAlive(entity) &&
                entity.isLoaded)
          entity,
    ];
    final hovered = hoveredEntity;
    final current = hovered == null ? -1 : entities.indexOf(hovered);
    final pointer = _lastPointerPos;
    if (pointer == null) {
      // Sans point connu, rien ne se désigne ; mais une entité morte ou
      // mourante cesse d'être survolée (A9).
      if (current < 0) _setHoveredEntity(null);
      return;
    }
    final index = pickHoveredEntity(
      zones: [for (final entity in entities) entity.zone],
      current: current < 0 ? null : current,
      currentDrawer: hovered == null ? null : statusDrawer.rectOf(hovered),
      pointer: pointer.toOffset(),
    );
    _setHoveredEntity(index == null ? null : entities[index]);
  }

  void _setHoveredEntity(CombatEntity? entity) {
    if (entity == hoveredEntity) return;
    hoveredEntity?.setHovered(false);
    hoveredEntity = entity;
    entity?.setHovered(true);
  }
```

  `_livingEnemyAt` (`:417-424`) devient l'arbitre public de l'appui et du lâcher :

```dart
  /// L'ennemi vivant sous [point], pour l'appui et le lâcher : le tiroir
  /// ouvert appartient à son ennemi avant toute autre zone, sinon le dessiné
  /// par-dessus — celui que l'appui de Flame choisit (A27).
  EnemyCard? enemyAt(Vector2 point) {
    final owner = statusDrawer.ownerAt(point.toOffset());
    if (owner is EnemyCard && enemyCards.contains(owner) && _isAlive(owner)) {
      return owner;
    }
    return topmostWhere(
      enemiesInDrawOrder,
      (enemy) => _isAlive(enemy) && enemy.zoneContains(point),
    );
  }
```

  (`onPointerMove`, `:269`, lit `enemyAt(pointer)`) ; `onLoad` et `onGameResize` (`:438-491`) :

```dart
  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Les images et les métriques d'abord (A2) : `StateSyncSystem`, qui fait
    // naître les entités, n'est ajouté qu'après.
    await images.loadAll(imagesToPreload);
    await _readSpriteMetrics();

    final system = StateSyncSystem();
    stateSyncSystem = system;
    final animSys = CardAnimationSystem();
    cardAnimationSystem = animSys;
    final visualSys = CombatVisualSystem();
    combatVisualSystem = visualSys;
    final laySys = LayoutSystem();
    layoutSystem = laySys;

    await add(system);
    await add(animSys);
    await add(visualSys);
    await add(laySys);

    final decorPath = location?.decorFor(DecorScreen.combat);
    if (decorPath != null) {
      final decor = decorSpriteFor(await images.load(decorPath));
      _decor = decor;
      await add(decor);
      _placeDecor();
    }
    add(_inspectionVeil = InspectionVeil(size: size.clone()));
    add(statusDrawer);
  }

  /// Lit l'alpha de chaque créature, une fois (A2).
  Future<void> _readSpriteMetrics() async {
    for (final path in creatureSprites) {
      final image = images.fromCache(path);
      final bytes = await image.toByteData(format: ImageByteFormat.rawRgba);
      _metrics[path] = SpriteMetrics.fromRgba(
        bytes!.buffer.asUint8List(),
        image.width,
        image.height,
      );
    }
  }

  @override
  void onGameResize(Vector2 size) {
    _boardUnit = BoardUnit.of(Size(size.x, size.y), devicePixelRatio);
    super.onGameResize(size);
    heroCard?.position = heroFeet;
    if (enemyCards.isNotEmpty) {
      repositionEnemies();
    }
    layoutHand();
    _inspectionVeil?.size = size;

    _placeDecor();
  }
```

  et les morts différées (`:551-574`) :

```dart
  void resolvePendingDeaths() {
    resolvePendingHits();

    final deadCards = enemyCards.where((c) => c.isPendingDeath).toList();
    if (deadCards.isEmpty) return;

    for (var card in deadCards) {
      audio.onMoment(GameMoment.enemyDeath, source: card.data);
      card.playDeath();
      enemyCards.remove(card);
    }
    repositionEnemies();
    onEnemiesSpawned?.call();
  }
```

`lib/game/systems/state_sync_system.dart` — `dart:math`, `window_background.dart` et `_backgroundRandom` (`:1`, `:13`, `:26-27`) partent, `import 'dart:ui' show Size;` s'ajoute ; le héros (`:57-61`) :

```dart
      game.heroCard = HeroCard(
        state.heroStats,
        hero: heroData,
        metrics: game.metricsOf(heroData.combatSprite),
      );
      game.heroCard!.position = game.heroFeet;
```

  la mort immédiate (`:116-128`) : `game.audio.onMoment(GameMoment.enemyDeath, source: card.data);` puis `card.playDeath();` ; la naissance (`:168-188`) :

```dart
      } else {
        final tier = enemyInstance.data.tier;
        final markPath = game.tierMarks.markFor(tier);
        if (markPath == null) {
          throw StateError(
            "L'ennemi ${enemyInstance.id} est du tier $tier, "
            "dont aucune marque n'est declaree",
          );
        }
        final mark = game.images.fromCache(markPath);
        final enemyCard = EnemyCard(
          instance: enemyInstance,
          metrics: game.metricsOf(enemyInstance.data.spritePath),
          markPath: markPath,
          markPixels: Size(mark.width.toDouble(), mark.height.toDouble()),
          onTapEnemy: game.handlePlayerTargeting,
        );
```

  (la marque est lue avant les métriques : un tier sans marque lève son propre message, A31).

`lib/game/systems/layout_system.dart` — `board_scale.dart` et `enemy_row.dart` (`:7-8`) deviennent `arc_layout.dart` et `ornament_layout.dart` ; `repositionEnemies` (`:106-137`) :

```dart
  /// Pose les ennemis sur l'arc (spec P-05 vague 3 bis, §5.3) : leurs pieds,
  /// le facteur commun `k`, le rang de profondeur de chacun (A6). Le seul
  /// écrivain de la place d'un ennemi.
  void repositionEnemies() {
    final enemyCards = game.enemyCards;
    if (enemyCards.isEmpty) {
      // Le dernier ennemi vient de partir : il ne reste pas survolé.
      game.refreshEntityHover();
      return;
    }

    final unit = game.boardUnit;
    final placement = placeOnArc(
      [
        for (final enemy in enemyCards)
          ArcEntity(
            left: enemy.metrics.left.toDouble(),
            right: enemy.metrics.right.toDouble(),
            height: enemy.metrics.height.toDouble(),
            stack: EnemyStackLayout.stackFor(enemy.markPixels),
          ),
      ],
      bandHalfWidth: arcBandHalfWidth(game.size.x, unit.s),
      guard: game.boardGuard,
    );
    game.boardK = placement.k;
    final ranks = depthRanks([for (final feet in placement.feet) feet.dy]);
    for (var i = 0; i < enemyCards.length; i++) {
      final feet = unit.toScreen(placement.feet[i], screenWidth: game.size.x);
      enemyCards[i].place(Vector2(feet.dx, feet.dy), depth: ranks[i]);
    }

    // Le plateau vient de changer sous un pointeur peut-être immobile :
    // l'arbitre du survol relit les entités.
    game.refreshEntityHover();
  }
```

`lib/game/systems/hud_layout.dart:18-21` — `boardTopGuard({required double hudUnit, required double s}) => boardTopClearance * hudUnit / s;` (D3) ; `hud_layout_test.dart` et `inspection_fit_test.dart` passent `s:` au lieu de `boardUnit:`, mêmes attendus.

`lib/game/systems/combat_visual_system.dart:51-75` — `FireBurst(position: bearer.bodyCenter, radius: 1.5 * bearer.silhouetteRect.width, …)`, `Fireball(from: bearer.bodyCenter, to: neighbour.bodyCenter, …)`, le texte en `neighbour.pileTop`.

`lib/game/components/visual_effects/card_animator.dart` — deux aides, en tête de la classe :

```dart
  /// Le point de lancer d'une carte (A32) : le px réf (960, 570), porté à
  /// l'écran comme l'arc.
  Vector2 get _castingPos {
    final point = card.game.boardUnit.toScreen(
      const Offset(960, 570),
      screenWidth: card.game.size.x,
    );
    return Vector2(point.dx, point.dy);
  }

  /// La moyenne des corps des ennemis vivants (A32), nulle sans ennemi.
  Vector2? get _enemiesCenter {
    final living = [
      for (final enemy in card.game.enemyCards)
        if (!enemy.isDead && !enemy.isPendingDeath) enemy.bodyCenter,
    ];
    if (living.isEmpty) return null;
    return living.reduce((a, b) => a + b) / living.length.toDouble();
  }
```

  puis : `:219-220` `final castingPos = _castingPos; final targetPos = target?.bodyCenter ?? castingPos;` ; `:269-272` `final castingPos = _castingPos; final targetPos = target?.bodyCenter ?? _enemiesCenter ?? castingPos;` ; `:302-320` chaque `SlashEffect(position: enemy.bodyCenter, size: Vector2(enemy.silhouetteRect.width, enemy.silhouetteRect.height) * 1.5, …)` ; `:340` `final castingPos = _castingPos;` ; `:399` `_spawnHealParticles(hero.bodyCenter)` ; `:432-435`, les écarts à `s` (`final s = card.game.boardUnit.s;` puis `* 80 * s`, `+ 40 * s`, `- (120 + rand.nextDouble() * 60) * s`, `* 30 * s`) ; `ShieldDome` (`:547-562`) : `position = hero.bodyCenter;` et `final double radius = hero.silhouetteRect.height / 2 * pulse;`.

`lib/game/components/widgets/card_interaction_handler.dart:161-166` — `EnemyCard? findHoveredEnemy(Vector2 canvasPos) => cardComponent.game.enemyAt(canvasPos);` (« l'ennemi sous la carte glissée, celui qui recevra le lâcher : l'arbitre du jeu »).

`lib/game/components/visual_effects/frost_shell.dart` — le composant `FrostShell` part ; ses constantes restent sous son nom, `FrostShards` et `FrostVignette` inchangés :

```dart
/// Les constantes du gel d'une silhouette (spec P-53, §5.2, G-a ; P-05 vague
/// 3 bis, A17) : sa couleur, son opacité sur un ennemi et sur le héros, la
/// durée de sa montée, que le serrement de l'ennemi partage, et de son fondu.
abstract final class FrostShell {
  static const Color veilColor = Color(0xFF81D4FA);
  static const double enemyOpacity = 0.45;
  static const double heroOpacity = 0.25;
  static const double riseSeconds = 0.4;
  static const double fadeSeconds = 0.2;
}
```

`lib/game/systems/status_readout.dart` — `subtitle` part : le champ et son doc (`:31-33` : « Ce que la languette déroulée écrit » devient `/// Le nom et la valeur de l'entrée, que la fiche écrit.` sur `title` seul), le paramètre du constructeur (`:50`), ses quatre écritures (`:82-83`, `:178`, `:187-189`) ; la phrase du doc de `hint` (`:38-41`) « pour une charge sur le héros, dont le sous-titre dit déjà l'effet » devient « pour une charge sur le héros » (D23). ARB : `tabTurns`, `tabChargeBonus`, `tabChargeWeakenNext`, `tabChargeWeakenNow` (et leurs `@`) partent des deux fichiers ; `flutter gen-l10n`.

`lib/game/game_constants.dart` — partent `priorityEntityHovered` (`:13-15`), `enemyHealthBarTop` (`:49`), et de `:57` à `:103` les cadres, la rangée, les languettes, le palier et son arrondi ; s'ajoutent, après `priorityFrostVignette` :

```dart
  /// Les ennemis, par profondeur (A6) : `priorityEnemyDepthBase + rang`, le
  /// rang 0 au plus loin ; sous le héros, à 0.
  static const int priorityEnemyDepthBase = -40;
```

  et, avant `priorityCardDraggingMax` : `/// Les textes flottants, les icônes d'effet et les particules d'un coup.` `static const int priorityFloatingText = 200;`.

`lib/models/data/game_data_registry.dart` — `tier_frame_data.dart` et `tierFrames` (`:15`, `:55-58`, `:87`) partent ; le doc de `tierMarks` dit « Vide par défaut, comme [charges] » ; `imagesToPreload` (`:95-107`) et un getter neuf :

```dart
  List<String> get imagesToPreload => <String>{
        for (final hero in heroes) ...[hero.combatSprite, hero.combatShadow],
        for (final enemy in enemies) ...[enemy.spritePath, enemy.shadowPath],
        ...tierMarks.paths,
        ...?locations.current?.images,
      }.where((path) => path.isNotEmpty).toList();

  /// Les sprites dont `HerosDraftGame` lit les métriques au chargement (A2) :
  /// les créatures, jamais leurs ombres.
  List<String> get creatureSprites => <String>{
        for (final hero in heroes) hero.combatSprite,
        for (final enemy in enemies) enemy.spritePath,
      }.where((path) => path.isNotEmpty).toList();
```

`lib/models/data/tier_mark_data.dart`, après `markFor` : `/// Les chemins des marques, que le préchargement lit.` `Iterable<String> get paths => _marks.values;`.

`lib/models/data/location_data.dart` — `windowBackgrounds` (`:23-24`), `_windowPattern` et `_windowNumbers` (`:52-53`), la branche des fonds (`:89-96`), la faute « trois fonds » (`:103-109`) partent ; `LocationAssets._(this.id, this._decors)` ; `Iterable<String> get images => _decors.values;` (« Tous les chemins d'images du lieu : ses décors ») ; le doc de la classe dit « ses décors par écran » ; un `window_<n>.png` tombe dans « nom de fichier inconnu » (§4.3).

`lib/services/game_data_service.dart` — `game_constants.dart` et `tier_frame_data.dart` (`:5`, `:9`), le document des cadres (`:183-189`), `tierFrameFaults` et son appel (`:208-217`, `:262-313`), `tierFrames: tierFrames!` (`:241`) partent ; le commentaire `:199-200` dit « un tier d'ennemi sans marque est une faute ».

`lib/ui/screens/game_screen.dart:318` — `tierMarks: …tierMarks, creatureSprites: …creatureSprites,` au lieu de `tierFrames:`.
- [ ] **Step 4 : les retraits.** Les quatre imports que la bascule laisse sans lecteur partent : `package:flame/effects.dart` de `heros_draft_game.dart` et de `state_sync_system.dart` (la mort est `playDeath`), `../../systems/entity_hover.dart` de `card_interaction_handler.dart` (le lâcher lit `enemyAt`), `package:flame/components.dart` de `hero_card.dart` (le bloc ci-dessus ne le porte plus ; la Task 6 le rend, pour le `Vector2` de `restFeet`). `git rm` des huit fichiers de `lib/`, des sept de `test/` et de `assets/data/tier_frames.json`, `assets/data/frames/`, `assets/data/locations/forest/window_{1,2,3}.png` ; `dart run tool/sync_assets.dart` → la ligne `- assets/data/frames/` part, rien d'autre (`git diff -- pubspec.yaml`, `version:` intact) ; `--check` → 0 ; **supprimer `build/unit_test_assets`**.
- [ ] **Step 5 : le test jetable, non commité** — `test/unit/jetable_bascule_plateau_test.dart`, le rejeu sur composants montés de la spec (« Pour le Review Focus du plan ») :

```dart
// JETABLE : ni commité, ni gardé. Monte HerosDraftGame sans écran par les
// membres internes de Flame (load, mount), pour rejouer le plateau.
// ignore_for_file: invalid_use_of_internal_member
import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/game_constants.dart';
import 'package:roguelike_card_game/game/heros_draft_game.dart';
import 'package:roguelike_card_game/game/systems/arc_layout.dart';
import 'package:roguelike_card_game/game/systems/board_unit.dart';
import 'package:roguelike_card_game/game/systems/hud_layout.dart';
import 'package:roguelike_card_game/game/systems/ornament_layout.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/audio_data.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/services/audio/audio_director.dart';
import 'package:roguelike_card_game/services/audio/audio_settings.dart';
import 'package:roguelike_card_game/services/audio/silent_audio_backend.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

late GameDataRegistry registre;

HerosDraftGame jeu() => HerosDraftGame(
      audio: AudioDirector(
        backend: const SilentAudioBackend(),
        data: const AudioData.disabled(),
        settings: () => const AudioSettings(),
      ),
      imagesToPreload: registre.imagesToPreload,
      creatureSprites: registre.creatureSprites,
      chargeCatalog: registre.charges,
      tierMarks: registre.tierMarks,
      location: registre.locations.current,
      onEnemiesDead: () {},
      onPhaseChanged: (_) {},
      onShowTooltip: (_, _, _) {},
      onHideTooltip: () {},
      onPlayCard: (_, _) => false,
      onEnemyKilled: () {},
      onResolveEnemyIntent: (_) {},
      onEnemyActions: () => const [],
      onStartEnemyTurn: () => false,
      onResolveFireWave: () => false,
      onResolveEnemyStatuses: () {},
      onEndEnemyTurn: () {},
      onSelectEnemy: (_) {},
      onUpdateEnemyStats: (_, _) {},
      onInspectionChanged: (_) {},
    );

EnemyInstance ennemi(String id, int n) => EnemyInstance(
      id: '$id$n',
      data: registre.enemies.firstWhere((e) => e.id == id),
      stats: EntityStats(maxPv: 20, currentPv: 20, armure: 0, might: 2),
    );

Future<void> avancer(HerosDraftGame game, {int images = 3, double dt = 0}) async {
  for (var i = 0; i < images; i++) {
    game.update(dt);
    await game.ready();
  }
}

Future<HerosDraftGame> monter(Vector2 taille, List<EnemyInstance> ennemis) async {
  final game = jeu()..availableHeroes = registre.heroes;
  game.onGameResize(taille);
  await game.load();
  game.mount();
  await avancer(game, images: 1);
  game.syncState(RunState(
    currentLevel: 1,
    heroClassId: 'paladin',
    heroStats: EntityStats(
      maxPv: 70,
      currentPv: 52,
      maxMana: 3,
      currentMana: 3,
      armure: 0,
      might: 0,
    ),
  ));
  game.syncCombat(CombatState(enemies: ennemis));
  await avancer(game);
  return game;
}

void verifierPlateau(HerosDraftGame game) {
  final unit = game.boardUnit;
  final ennemis = game.enemyCards;
  final placement = placeOnArc(
    [
      for (final e in ennemis)
        ArcEntity(
          left: e.metrics.left.toDouble(),
          right: e.metrics.right.toDouble(),
          height: e.metrics.height.toDouble(),
          stack: EnemyStackLayout.stackFor(e.markPixels),
        ),
    ],
    bandHalfWidth: arcBandHalfWidth(game.size.x, unit.s),
    guard: game.boardGuard,
  );
  expect(game.boardK, placement.k);
  final rangs = depthRanks([for (final f in placement.feet) f.dy]);
  for (var i = 0; i < ennemis.length; i++) {
    final e = ennemis[i];
    final attendu = unit.toScreen(placement.feet[i], screenWidth: game.size.x);
    expect(e.feet.x, closeTo(attendu.dx, 1e-6));
    expect(e.feet.y, closeTo(attendu.dy, 1e-6));
    // Calés sur le pixel physique, sur l'ellipse à un pixel physique près.
    final dpr = unit.devicePixelRatio;
    expect((attendu.dx * dpr - (attendu.dx * dpr).roundToDouble()).abs(), lessThan(1e-6));
    expect((attendu.dy * dpr - (attendu.dy * dpr).roundToDouble()).abs(), lessThan(1e-6));
    final t = (((attendu.dx - game.size.x / 2) / unit.s) / 760).clamp(-1.0, 1.0);
    expect(attendu.dy / unit.s, closeTo(830 - 300 * sqrt(1 - t * t), 1 / (unit.s * dpr) + 1e-6));
    expect(e.priority, GameConstants.priorityEnemyDepthBase + rangs[i]);
    expect(e.scale.x, closeTo(unit.s * placement.k, 1e-6));
    expect(e.ornaments.absoluteScale.x, closeTo(unit.s, 1e-6));
    final hautPastilles = e.crown.y - EnemyStackLayout.stackFor(e.markPixels) * unit.s;
    expect(hautPastilles, greaterThanOrEqualTo(boardTopClearance * game.hudUnit - 0.02 * unit.s));
    expect(
      e.silhouette.paint.filterQuality,
      BoardUnit.crispAt(unit.s * placement.k * dpr) ? FilterQuality.none : FilterQuality.medium,
    );
  }
  final hero = game.heroCard!;
  expect(hero.feet.x, closeTo(game.size.x / 2, 1e-6));
  expect(hero.feet.y, closeTo(game.heroFeet.y, 1e-6));
  expect(hero.scale.x, closeTo(unit.s, 1e-6));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async => registre = await loadGameDataRegistry(rootBundle));

  for (final taille in [Vector2(1920, 1080), Vector2(1920, 1009), Vector2(1264, 681)]) {
    test('cinq ennemis des tiers 1, 1, 2, 3, 3 en ${taille.x.toInt()} x ${taille.y.toInt()}', () async {
      final game = await monter(taille, [
        ennemi('slime', 1),
        ennemi('gobelin', 2),
        ennemi('squelette', 3),
        ennemi('orc', 4),
        ennemi('orc', 5),
      ]);
      expect(game.enemyCards, hasLength(5));
      verifierPlateau(game);
      expect(game.boardUnit.crisp, taille.y != 681);
    });
  }

  test('six ennemis construits directement en 1920 x 1009 : reduits, gardes, lisses', () async {
    final game = await monter(Vector2(1920, 1009), [for (var i = 0; i < 6; i++) ennemi('orc', i)]);
    expect(game.boardK, lessThan(1));
    verifierPlateau(game);
    for (final e in game.enemyCards) {
      expect(e.silhouette.paint.filterQuality, FilterQuality.medium);
    }
  });

  test('un redimensionnement a taille inchangee ne coupe pas une secousse', () async {
    final game = await monter(Vector2(1920, 1080), [ennemi('orc', 1)]);
    final orc = game.enemyCards.single;
    final avant = orc.position.clone();
    orc.shakeAndFlashAnimation();
    await avancer(game, images: 1, dt: 0.01);
    game.onGameResize(Vector2(1920, 1080));
    await avancer(game, images: 40, dt: 0.02);
    expect(orc.position.x, closeTo(avant.x, 1e-3));
    expect(orc.position.y, closeTo(avant.y, 1e-3));
    expect(orc.scale.x, closeTo(game.boardUnit.s * game.boardK, 1e-6));

    // L'agrandissement de la fiche (`EnemyCard.snapScale`) ne se coupe pas non plus.
    game.handlePlayerTargeting(orc, 1);
    await avancer(game, images: 1, dt: 0.05);
    final enCours = orc.scale.x;
    game.onGameResize(Vector2(1920, 1080));
    expect(orc.scale.x, enCours);
    await avancer(game, images: 10, dt: 0.02);
    expect(orc.scale.x, closeTo(orc.baseScale, 1e-6));
    expect(orc.scale.x, greaterThan(game.boardUnit.s * game.boardK));
  });

  test('l appui au bord de la silhouette, dans l anneau de 4 px et juste au-dela, reduit puis agrandi', () async {
    for (final (ennemis, ouvrir) in [
      ([for (var i = 0; i < 6; i++) ennemi('orc', i)], false),
      ([ennemi('squelette', 1)], true),
    ]) {
      final game = await monter(Vector2(1920, 1009), ennemis);
      final e = game.enemyCards.first;
      if (ouvrir) {
        game.handlePlayerTargeting(e, 1);
        await avancer(game, images: 10, dt: 0.02);
        expect(e.scale.x, greaterThan(game.boardUnit.s * game.boardK));
      }
      final m = e.metrics;
      final x = m.box.left.toInt();
      final y = [for (var j = 0; j < m.canvasHeight; j++) if (m.mask.at(x, j)) j].first;
      Vector2 ecran(double lx, double ly) => e.absolutePositionOf(Vector2(lx, ly));
      expect(game.enemyAt(ecran(x - 3.5, y + 0.5)), e);
      expect(game.enemyAt(ecran(x - 4.5, y + 0.5)), isNot(e));
    }
  });

  test('le rendu du plateau ne leve pas, tous les canaux allumes', () async {
    final game = await monter(Vector2(1920, 1009), [ennemi('orc', 1), ennemi('slime', 2)]);
    final orc = game.enemyCards.first;
    orc.setSelection(true);
    orc.silhouette
      ..setChargeHalo(true)
      ..flash()
      ..raiseFrost(0.45);
    game.heroCard!.setHighlight(true);
    await avancer(game, images: 5, dt: 0.05);
    final recorder = PictureRecorder();
    game.render(Canvas(recorder));
    recorder.endRecording().dispose();
  });
}
```

  `flutter test test/unit/jetable_bascule_plateau_test.dart` → `+7` ; puis **supprimer le fichier**.
- [ ] **Step 6 : vérifier.**
  - `flutter test test/unit/heros_draft_game_targeting_test.dart test/unit/combat_tap_forwarding_test.dart test/unit/entity_hover_test.dart test/unit/sprite_metrics_test.dart test/unit/location_catalog_test.dart test/unit/game_data_registry_preload_test.dart test/unit/game_data_loader_test.dart test/unit/real_bundle_load_test.dart test/unit/entity_id_convention_test.dart test/unit/flame_image_prefix_test.dart test/unit/tier_marks_test.dart test/unit/status_readout_test.dart test/unit/hud_layout_test.dart test/unit/inspection_fit_test.dart` → vert : `heros_draft_game_targeting_test` 34, `combat_tap_forwarding_test` 5, `entity_hover_test` 10, `location_catalog_test` 13, `game_data_loader_test` 19, `flame_image_prefix_test` 3 à 20 images.
  - `git grep -n -w -e TierFrame -e tier_frames -e windowBackground -e creatureFitOf -e placeRow -e boardScaleFor -e BoardScale -e enemyZoneRect -e unfoldsInward -e TargetOutline -e ChargeHalo -e HealthBarComponent -e heroRowY -e enemyHealthBarTop -e setUnfolded -e priorityEntityHovered -e anchorLocalRect -e windowLocalRect -e subtitle -- lib/game lib/models lib/services test/unit` → rien (`-w` : `setChargeHalo` n'est pas `ChargeHalo` ; `test/unit` : le `subtitle` d'un dialogue, `test/widget/rest_card_selection_screen_test.dart:50`, n'est pas celui des languettes) ; `git grep -n -e tabTurns -e tabChargeBonus -e tabChargeWeaken -- lib ':!lib/l10n'` → rien.
  - `git status --short` → aucun `jetable_` ; `dart analyze` → `No issues found!` ; `flutter test` → **2138** (2206 − 59 des six fichiers − 9 d'`entity_hover_test` − 1 de `location_catalog_test` − 1 de `game_data_loader_test` + 1 de `combat_tap_forwarding_test` + 1 de `sprite_metrics_test` ; `heros_draft_game_targeting_test` en retire 6 et en ajoute 6).
- [ ] **Step 7 : commit.** `git add` par chemin (les `git rm` compris, `pubspec.yaml`, les trois `app_localizations*.dart`) ; `feat(bestiaire): l entite composee posee sur l arc, la carte d ennemi de la vague 2 retiree`.

### Task 6: Les deux fiches et l'infobulle des intentions

À risque (2.3, D4). L'entité ouverte se généralise (A13) : ennemi ou héros, `s·inspectionFactor` (§5.10), sur place, ancrée aux pieds, ses ornements masqués de l'ouverture à la fin du retour ; le rappel porte `EntityInspection` ; les deux panneaux ; l'infobulle d'une intention au survol et à l'appui long des pastilles (A10, §5.9, §7.4).

**Files :**
- Modify : `lib/game/components/entities/combat_entity.dart`, `enemy_card.dart`, `hero_card.dart` (l'état de la fiche monte dans `CombatEntity`, D11) ; `lib/game/heros_draft_game.dart` (`:43-52`, `:168-175`, `:293-297`, `:339-344`, `:595-730` aujourd'hui) ; `lib/game/systems/state_sync_system.dart` (`_applyState`) ; `lib/game/game_constants.dart:24-32` ; `lib/ui/widgets/hud/enemy_sheet_view.dart:30-89` ; `lib/ui/widgets/hud/enemy_sheet_panel.dart:12-19`, `:127-145` ; `lib/ui/screens/game_screen.dart:79-81`, `:411-419`, `:736-742` ; ARB (`sheetHp` part ; `signatureReady`, `signatureRechargeIn` arrivent) et les trois `app_localizations*.dart`
- Create : `lib/ui/widgets/hud/hero_sheet_view.dart`, `hero_sheet_panel.dart`, `sheet_health_bar.dart`, `intent_tooltip.dart` ; `test/unit/hero_sheet_view_test.dart`, `test/unit/intent_tooltip_test.dart`
- Modify (test) : `test/unit/heros_draft_game_targeting_test.dart` (`inspectedEnemy` → `inspected`, `EnemyInspection` → `EntityInspection` ; dix tests) ; `test/unit/enemy_sheet_view_test.dart:85`, `:100`

**Interfaces :**
- Consumes : `inspectionFactor` (`inspection_fit.dart:13`) ; `heroFeetRefY` (`board_unit.dart:15`) ; `SheetEntry`, `SheetPlacement` (`enemy_sheet_view.dart:14`, `:107`) ; `IntentTexts.label`, `IntentTexts.explanation`, `IntentPips` (`intent_texts.dart`) ; Task 5.
- Produces — `heros_draft_game.dart` : `class EntityInspection { final String? enemyId; final Rect rect; final double armorVeil; bool get isHero; }` ; `class IntentTooltipRequest { final String enemyId; final Rect rect; }` ; `CombatEntity? get inspected` ; `void inspect(CombatEntity entity)` (au lieu d'`inspectEnemy`) ; `void handleHeroTap(int pointerId)` ; `bool pressIntentPips(EnemyCard enemy, int pointerId)`, `void longPressIntentPips(EnemyCard enemy)`, `void releaseIntentPips(EnemyCard enemy, int pointerId, {required bool long})`, `void hideIntentTooltip()` ; au constructeur, `final void Function(EntityInspection? inspection) onInspectionChanged;` et `final void Function(IntentTooltipRequest? request)? onIntentTooltip;`.
- Produces — `CombatEntity` : `bool isInspected` (setter), `double get inspectionScaleFactor`, `double get baseScale`, `Vector2 get restFeet`, `double get armorVeil`, `bool get isGone`, `int get restPriority`, `void animateInspection({bool aboveVeil = false})`, `void revealOrnaments()`, `Rect inspectionRect()`.
- Produces — `GameConstants.priorityInspectedEntity = 190` (renommé de `priorityInspectedEnemy`) ; `inspectionScale` part.
- Produces — `HeroSheetView.of({required HeroData hero, required RunState run, required CombatState combat, required ChargeCatalog charges, required AppLocalizations l10n, required String locale})` : `title`, `level`, `currentPv`, `maxPv`, `armor`, `might`, `alterations`, `bonuses` (`List<SheetEntry>`), `signatures` (`List<HeroSheetSignature>`, chacune `text`, `state`, `ready`) ; `EnemySheetView` perd `hp`, gagne `currentPv` et `maxPv` ; `bool intentTooltipFitsAbove({required Rect pips, required double height, required double topClearance, double gap = 8})`.

**Trous confiés à cette tâche :** Review Focus 2 (part fiche) et 4 ; « la fiche du héros : pas au tour ennemi, ni avec une carte non-soi focalisée, ni avec une signature armée ; ouverte après un état appliqué » (§5.10, I1, I2) ; « fiche ouverte : l'échelle, les pieds immobiles, les ornements masqués, le rectangle du rappel » ; « fiche ouverte sous `k` < 1 » ; `enemy_sheet_view_test.dart:85`, `:100` (`sheetHp`) ; l'infobulle d'intention « au-dessus s'il y tient sous les icônes du haut, sinon dessous », retirée quand une fiche s'ouvre (§7.4, R14).

- [ ] **Step 1 : les tests rouges.**
  - `heros_draft_game_targeting_test.dart` (+10) ; le héros des tests est `HeroCard(stats, hero: _paladin, metrics: testMetrics())..game = game`, posé en `game.heroCard`, `_paladin` une `HeroData` de code dont `combatSprite` et `combatShadow` sont posés (`'paladin_combat.png'`, `'paladin_combat_shadow.png'`), que les tests 5 et 7 mettent au cache :
    1. `la fiche du heros s ouvre au tour du joueur, son pointeur retenu` — `handleHeroTap(1)` : `inspected` est le héros, `inspections.single!.isHero`, `enemyId` nul ; `closeInspectionUnlessOn(1)` la garde.
    2. `pas de fiche du heros au tour ennemi ni la run morte` — `currentPhase = TurnPhase.enemy` puis une run à 0 PV : `inspected` nul, aucun rappel.
    3. `une carte focalisee garde le toucher du heros : sur soi elle se joue, toute autre ne fait rien` — une carte `CardTarget.self` focalisée : `playedCards` la contient, aucune fiche ; une carte `singleEnemy` focalisée : rien joué, aucune fiche (le modèle de `:214-223`).
    4. `pas de fiche du heros avec une signature armee` — `awaitingEnemyTarget = true` : `handleHeroTap(1)` n'ouvre rien.
    5. `la fiche du heros reste ouverte apres un etat applique, et ferme sur la fin du combat, la phase ennemie, la run morte` — le héros chargé à la main (son sprite et son ombre mis au cache par `createTestImage`, puis `await hero.onLoad()` : la run morte joue les réactions du coup sur sa créature) ; `closeInspectionIfStale(CombatState())` la garde (aucun ennemi n'y est nommé) ; `isCombatEnded`, puis `turnPhase: enemy`, la ferment ; rouverte, un `RunState` à 0 PV appliqué par `StateSyncSystem()..game = game` (`nextState`, `update(0)`) la ferme.
    6. `l echelle de la fiche est s fois inspectionFactor, k ne compte pas deux fois` — `boardK = 0.87`, `e1.place(Vector2(640, 600), depth: 0)`, ouverte : `e1.baseScale == s · inspectionFactor(height: 12, feetY: 600 / s, k: 0.87, guard: game.boardGuard)` à `1e-9`, et différent de `s · 0.87 · ce facteur`.
    7. `les ornements restent masques de l ouverture a la fin du retour` — `e1` chargé à la main (sprite, ombre, marque au cache, `await e1.onLoad()` : `animateInspection` repeint son contour), posé par `e1.place(Vector2(640, 600), depth: 0)` ; `e1.isInspected = true` : `ornaments.isVisible` faux ; `isInspected = false` puis `animateInspection(aboveVeil: true)` : faux, `priority` 190 ; `update(0.1)` puis `update(0.1)` : faux (le retour atteint 0,2 s, la fin se constate à l'image suivante) ; `update(0)` : vrai, et `priority` revient à sa profondeur.
    8. `le rectangle du rappel est la silhouette agrandie, ancree aux pieds` — `e1` posé en (640, 600), ouvert : `inspections.last!.rect == Rect.fromLTRB(640 − 6b, 600 − 12b, 640 + 6b, 600)`, `b = e1.baseScale` ; `armorVeil` 0.
    9. `l appui sur les pastilles retient le pointeur, la fiche s ouvre au relache sans appui long` — la fiche de `e2` ouverte ; `pressIntentPips(e1, 7)` vrai ; `closeInspectionUnlessOn(7)` garde celle de `e2` ; `releaseIntentPips(e1, 7, long: false)` : `inspected == e1` ; avec une carte focalisée, `pressIntentPips` rend faux.
    10. `l appui long sur les pastilles annonce l infobulle et n ouvre pas la fiche` — `pressIntentPips(e1, 7)`, `longPressIntentPips(e1)` : le dernier rappel d'infobulle porte `enemyId: 'e1'` ; `releaseIntentPips(e1, 7, long: true)` : aucune fiche, le dernier rappel est nul.
  - `test/unit/hero_sheet_view_test.dart` (4) : `les alterations puis les bonus, chacun son nom, sa valeur et sa duree` (Poison 2 pour 2 tours, Puissance 2 pour 3 : `alterations.single.text` finit par `· encore 2 tours`, `bonuses.single.text` par `· encore 3 tours`) ; `les signatures pretes ou en recharge` (deux signatures, la seconde jouée au tour 1 et prête au tour 3 : `'<nom> · <coût> Mana'`, `'prête'`, puis `'dans 2 tours'` ; en anglais `'ready'`, `'in 2 turns'`) ; `une section vide est absente` (ni statut ni signature : les trois listes vides) ; `le haut de la fiche : la classe, puis Niv. N` (`title` 'PALADIN', `level` 'Niv. 3').
  - `test/unit/intent_tooltip_test.dart` (1) : `l infobulle d intention se pose au-dessus si elle tient sous les icones du haut, sinon dessous` — pastilles `Rect.fromLTWH(900, 60, 120, 33)`, hauteur 80, garde 56 : faux ; pastilles en y = 200 : vrai.
  - `enemy_sheet_view_test.dart:85`, `:100` : `view.hp` devient `view.currentPv` 9 et `view.maxPv` 14.
- [ ] **Step 2 : rougir.** `flutter test test/unit/heros_draft_game_targeting_test.dart test/unit/hero_sheet_view_test.dart test/unit/intent_tooltip_test.dart test/unit/enemy_sheet_view_test.dart` → échec de compilation.
- [ ] **Step 3 : implémenter**, en entier.

`combat_entity.dart` — l'état de la fiche, ajouté à `CombatEntity` (D11) ; `entityBaseScale` y devient concret, `layerPriority` lit la fiche :

```dart
  bool _isInspected = false;

  /// La fiche de cette entité est ouverte. Seul `HerosDraftGame` l'écrit ;
  /// l'ouvrir masque ses ornements, qui passent dans le panneau (B106).
  bool get isInspected => _isInspected;
  set isInspected(bool value) {
    _isInspected = value;
    if (value) {
      ornaments.isVisible = false;
      _returning = null;
      game.statusDrawer.hideFor(this);
    }
    if (isLoaded) refreshBorderVisuals();
  }

  /// L'agrandissement de la fiche, rapporté au sprite ×1 (§5.10).
  double get inspectionScaleFactor;

  /// Les pieds au repos, d'où l'entité ouverte grandit.
  Vector2 get restFeet;

  /// La part de la barre que couvre l'armure, que le rappel porte au panneau.
  double get armorVeil;

  /// L'entité est morte : ses ornements ne reviennent pas.
  bool get isGone => false;

  /// Sa priorité hors de la fiche.
  int get restPriority => 0;

  /// L'échelle de repos, ou `s·inspectionFactor` fiche ouverte : jamais le
  /// repos × le facteur, qui compterait `k` deux fois (§5.5).
  double get baseScale =>
      _isInspected ? game.boardUnit.s * inspectionScaleFactor : restScale;

  double get entityBaseScale => baseScale;

  ScaleEffect? _inspectionScale;
  double? _inspectionScaleTarget;

  /// Le temps écoulé du retour, nul hors de lui ; [_returnAboveVeil] : au-dessus
  /// du voile qui s'efface pendant ce retour.
  double? _returning;
  bool _returnAboveVeil = false;

  int get layerPriority =>
      _isInspected || (_returning != null && _returnAboveVeil)
          ? GameConstants.priorityInspectedEntity
          : restPriority;

  /// Pose l'échelle de base, sauf si l'agrandissement y va déjà : une
  /// reconstruction de `GameScreen` à taille inchangée ne le coupe pas.
  void snapScale() {
    final target = baseScale;
    final running = _inspectionScale;
    if (running != null &&
        !running.isRemoving &&
        !running.isRemoved &&
        _inspectionScaleTarget == target) {
      return;
    }
    running?.removeFromParent();
    _inspectionScale = null;
    scale = Vector2.all(target);
  }

  static bool _carriesScale(Component c) =>
      c is ScaleEffect ||
      (c is SequenceEffect && c.children.any((e) => e is ScaleEffect));

  /// Joue l'agrandissement ou le retour, sur place, ancré aux pieds (A4) ;
  /// au retour, [aboveVeil] garde l'entité au-dessus du voile jusqu'au bout.
  void animateInspection({bool aboveVeil = false}) {
    if (!_isInspected) {
      _returning = 0;
      _returnAboveVeil = aboveVeil;
    }
    priority = layerPriority;
    _inspectionScale?.removeFromParent();
    removeAll(children.where(_carriesScale).toList());
    _inspectionScaleTarget = baseScale;
    add(
      _inspectionScale = ScaleEffect.to(
        Vector2.all(baseScale),
        EffectController(duration: GameConstants.inspectionSeconds),
      ),
    );
    refreshBorderVisuals();
  }

  /// Les ornements reviennent, l'entité à sa taille de repos.
  void revealOrnaments() {
    _returning = null;
    if (!isGone) ornaments.isVisible = true;
    priority = layerPriority;
    if (isLoaded) refreshFiltering();
  }

  @override
  void update(double dt) {
    super.update(dt);
    // Lu avant les effets de l'entité, que Flame met à jour après elle : la
    // fin se constate à l'image qui suit celle où le retour s'est achevé.
    final returning = _returning;
    if (returning == null) return;
    if (returning >= GameConstants.inspectionSeconds) {
      revealOrnaments();
    } else {
      _returning = returning + dt;
    }
  }

  /// La silhouette ouverte à l'arrivée, ancrée aux pieds : ce que
  /// `SheetPlacement` lit pour poser le panneau.
  Rect inspectionRect() {
    final box = metrics.box;
    final s = baseScale;
    final f = restFeet;
    return Rect.fromLTRB(
      f.x + (box.left - metrics.feetX) * s,
      f.y + (box.top - metrics.ground) * s,
      f.x + (box.right - metrics.feetX) * s,
      f.y + (box.bottom - metrics.ground) * s,
    );
  }
```

  (`entityBaseScale`, `layerPriority` et `snapScale` **remplacent** les membres de même nom que la Task 5 déclarait dans `CombatEntity` — l'abstrait, `=> 0` et le `snapScale` simple : ils ne les surchargent pas, d'où l'absence d'`@override` ; `refreshFiltering` lit `entityBaseScale`, donc l'échelle de la fiche : ×2 nette reste nette, ×1,71 se lisse, §5.1.)

`enemy_card.dart` — partent `baseScale`, `entityBaseScale`, `_isInspected` et son setter, `_inspectionScale`, `_inspectionScaleTarget`, `snapScale`, `_carriesScale`, `_returnAboveVeil`, `layerPriority`, `animateInspection`, `inspectionRect` et le corps d'`update` (tous dans `CombatEntity`) ; `_refreshBorderVisuals` lit `isInspected` ; s'ajoutent :

```dart
  @override
  double get inspectionScaleFactor => inspectionFactor(
        height: metrics.height.toDouble(),
        feetY: restPosition.y / game.boardUnit.s,
        k: game.boardK,
        guard: game.boardGuard,
      );

  @override
  Vector2 get restFeet => restPosition;

  @override
  double get armorVeil =>
      ArmorVeil.fraction(armor: stats.armure, peak: _armorPeak);

  @override
  bool get isGone => isDead;

  @override
  int get restPriority => GameConstants.priorityEnemyDepthBase + _depth;

  /// Les pastilles d'intention à l'écran ; leur bande sous la marque tant
  /// qu'elles ne sont pas dessinées.
  Rect get pipsScreenRect {
    final local = _crest?.pipsBounds ??
        Rect.fromLTRB(0, stackLayout.pipsTop, 0, stackLayout.pipsBottom);
    final c = crown;
    final k = absoluteScale.x * ornaments.scale.x;
    return Rect.fromLTRB(
      c.x + local.left * k,
      c.y + local.top * k,
      c.x + local.right * k,
      c.y + local.bottom * k,
    );
  }

  /// La pastille sous [screen], ou nulle — ses ornements masqués, aucune.
  int? pipAtScreen(Offset screen) {
    final crest = _crest;
    if (crest == null || !ornaments.isVisible) return null;
    final local = absoluteToLocal(Vector2(screen.dx, screen.dy));
    return crest.pipAt(Offset(
      (local.x - ornaments.position.x) / ornaments.scale.x,
      (local.y - ornaments.position.y) / ornaments.scale.y,
    ));
  }

  /// La pastille survolée prend le liseré de l'infobulle (§6.4).
  set hoveredPip(int? index) => _crest?.hoveredPip = index;

  bool _pipPress = false;
  bool _longPress = false;

  /// Sur les pastilles, l'appui ouvre la fiche au relâché, sauf appui long,
  /// qui montre l'infobulle (§5.9) ; une carte focalisée ou une signature
  /// armée y agit à l'appui, comme sur le reste de la zone.
  @override
  void onTapDown(TapDownEvent event) {
    final onPips =
        pipAtScreen(absolutePositionOf(event.localPosition).toOffset()) != null;
    if (onPips && game.pressIntentPips(this, event.pointerId)) {
      _pipPress = true;
      _longPress = false;
      return;
    }
    _pipPress = false;
    onTapEnemy(this, event.pointerId);
  }

  @override
  void onLongTapDown(TapDownEvent event) {
    if (!_pipPress) return;
    _longPress = true;
    game.longPressIntentPips(this);
  }

  @override
  void onTapUp(TapUpEvent event) {
    if (!_pipPress) return;
    _pipPress = false;
    game.releaseIntentPips(this, event.pointerId, long: _longPress);
  }

  @override
  void onTapCancel(TapCancelEvent event) {
    if (!_pipPress) return;
    _pipPress = false;
    if (_longPress) game.hideIntentTooltip();
  }
```

  (imports : `inspection_fit.dart`.) `_openDrawer` garde son test `!ornaments.isVisible`.

`hero_card.dart` — `entityBaseScale => restScale` (Task 5) part : l'échelle d'un sursaut se lit sur `CombatEntity.baseScale`, sans quoi une secousse ramènerait le héros ouvert à ×1 ; s'ajoutent, et `_refreshBorderVisuals` lit la fiche ; `onTapDown` ne garde que `game.handleHeroTap(event.pointerId);` (le jeu porte le toucher d'une carte sur soi, `handleHeroTap`) :

```dart
  @override
  double get inspectionScaleFactor => inspectionFactor(
        height: metrics.height.toDouble(),
        feetY: heroFeetRefY,
        k: 1,
        guard: game.boardGuard,
      );

  @override
  Vector2 get restFeet => game.heroFeet;

  @override
  double get armorVeil => stats.maxPv > 0
      ? (stats.armure / stats.maxPv).clamp(0.0, 1.0).toDouble()
      : 0.0;

  void _refreshBorderVisuals() {
    silhouette
      ..outline = isInspected
          ? SilhouetteOutline.amber
          : _isHighlighted
              ? SilhouetteOutline.cyan
              : SilhouetteOutline.none
      ..amberHalo = isInspected;
  }
```

  (imports : `package:flame/components.dart` (le `Vector2` de `restFeet`), `inspection_fit.dart`, `board_unit.dart` ; `game_moment.dart` et `card_data.dart` partent avec le toucher.)

`heros_draft_game.dart` — `EnemyInspection` (`:43-52`) devient :

```dart
/// La fiche ouverte, telle que `GameScreen` la reflète (spec P-05 vague 3
/// bis, A13) : l'ennemi par son id, ou le héros ; la silhouette agrandie à
/// l'arrivée, sur le canevas ; la part du voile d'armure, que Flame tient. Le
/// rectangle ne sert qu'à poser le panneau ; aucune décision de Flame ne le
/// relit.
class EntityInspection {
  final String? enemyId;
  final Rect rect;
  final double armorVeil;

  const EntityInspection({
    required this.enemyId,
    required this.rect,
    required this.armorVeil,
  });

  bool get isHero => enemyId == null;
}

/// L'infobulle d'une intention que Flutter dessine (A10) : l'ennemi, et le
/// rectangle de ses pastilles à l'écran.
class IntentTooltipRequest {
  final String enemyId;
  final Rect rect;

  const IntentTooltipRequest({required this.enemyId, required this.rect});
}
```

  les rappels et l'entité ouverte (`:168-175`) :

```dart
  /// Chaque ouverture, remplacement, fermeture de la fiche, et chaque
  /// rectangle neuf d'une fiche ouverte dont l'entité se replace.
  final void Function(EntityInspection? inspection) onInspectionChanged;

  /// L'infobulle d'une intention à montrer, ou nulle pour la retirer.
  final void Function(IntentTooltipRequest? request)? onIntentTooltip;

  /// L'entité dont la fiche est ouverte, ennemi ou héros : un état
  /// d'affichage, que seul ce jeu écrit et que `GameScreen` reflète.
  CombatEntity? get inspected => _inspected;
  CombatEntity? _inspected;

  /// L'ennemi dont l'infobulle est montrée, pour ne la rappeler qu'au
  /// changement.
  String? _tooltipEnemy;
```

  (au constructeur, `this.onIntentTooltip,` parmi les optionnels) ; dans `refreshEntityHover` et `refreshHover`, `inspectedEnemy != null` devient `inspected != null` ; `refreshEntityHover` finit par `_refreshPipHover(pointer.toOffset());` après `_setHoveredEntity(...)`, et sa branche de la fiche (`inspected != null`) par `_refreshPipHover(null);` ; puis, à la place d'`inspectEnemy` et de ce qui suit jusqu'à `_emitInspection` (`:595-730` aujourd'hui) :

```dart
  /// Replace les ennemis ; une fiche ouverte réémet son rectangle s'il a
  /// changé, pour que le panneau suive l'entité (A12, D16).
  void repositionEnemies() {
    layoutSystem?.repositionEnemies();
    _reemitInspection();
  }

  void _reemitInspection() {
    final entity = inspected;
    if (entity == null) return;
    if (entity is EnemyCard && (!enemyCards.contains(entity) || !_isAlive(entity))) {
      return;
    }
    if (entity.inspectionRect() != _emittedRect) _emitInspection(entity);
  }

  void handlePlayerTargeting(EnemyCard target, int pointerId) {
    _handlePlayerTargeting(target, pointerId);
  }
```

  `_handlePlayerTargeting` (`:612-652`) se recopie tel quel, sa dernière ligne `inspect(target);` ; puis :

```dart
  /// Le toucher du héros (§5.10, B113) : une carte focalisée le garde — sur
  /// soi, elle se joue ; toute autre ne fait rien — ; une signature armée
  /// aussi ; sinon, au tour du joueur et la run vivante, sa fiche s'ouvre et
  /// le pointeur est retenu.
  void handleHeroTap(int pointerId) {
    final hero = heroCard;
    if (hero == null) return;
    final focused = focusedCard;
    if (focused != null) {
      if (focused.card.data.target == CardTarget.self) {
        if (!focused.canAfford) {
          audio.onMoment(GameMoment.insufficientMana);
          focused.shakeAnimation();
          return;
        }
        setFocusedCard(null);
        tryPlayCard(focused, null);
      }
      return;
    }
    if (_awaitingEnemyTarget ||
        currentRunState == null ||
        currentRunState!.isDead ||
        currentPhase != TurnPhase.player) {
      return;
    }
    inspect(hero);
    _inspectionPointer = pointerId;
  }

  /// L'appui sur les pastilles d'un ennemi (§5.9) : retenu — et le pointeur
  /// avec lui, que le `Listener` de `GameScreen` ne ferme pas la fiche au même
  /// appui — si aucune carte n'est focalisée ni aucune signature armée.
  bool pressIntentPips(EnemyCard enemy, int pointerId) {
    if (focusedCard != null || _awaitingEnemyTarget) return false;
    _inspectionPointer = pointerId;
    return true;
  }

  void longPressIntentPips(EnemyCard enemy) => _showIntentTooltip(enemy);

  /// Le relâché des pastilles : après un appui long, l'infobulle se retire ;
  /// sinon, un toucher sur l'ennemi.
  void releaseIntentPips(EnemyCard enemy, int pointerId, {required bool long}) {
    if (long) {
      hideIntentTooltip();
    } else {
      _handlePlayerTargeting(enemy, pointerId);
    }
  }

  void _showIntentTooltip(EnemyCard enemy) {
    _tooltipEnemy = enemy.id;
    onIntentTooltip?.call(
      IntentTooltipRequest(enemyId: enemy.id, rect: enemy.pipsScreenRect),
    );
  }

  void hideIntentTooltip() {
    if (_tooltipEnemy == null) return;
    _tooltipEnemy = null;
    onIntentTooltip?.call(null);
  }

  /// La pastille sous la souris : son liseré, et l'infobulle de son ennemi.
  void _refreshPipHover(Offset? pointer) {
    final hovered = hoveredEntity;
    for (final enemy in enemyCards) {
      enemy.hoveredPip = null;
    }
    if (pointer == null || hovered is! EnemyCard) {
      hideIntentTooltip();
      return;
    }
    final pip = hovered.pipAtScreen(pointer);
    hovered.hoveredPip = pip;
    if (pip == null) {
      hideIntentTooltip();
    } else if (_tooltipEnemy != hovered.id) {
      _showIntentTooltip(hovered);
    }
  }

  /// Ouvre la fiche de [entity], ou remplace celle d'une autre ; sans effet si
  /// elle est déjà ouverte. L'état change d'abord ; l'agrandissement ne joue
  /// que sur une entité chargée (spec P-05 vague 1, A11). L'infobulle d'une
  /// intention se retire (§7.4).
  void inspect(CombatEntity entity) {
    if (inspected == entity) return;
    final previous = inspected;
    if (previous != null) _releaseInspected(previous, aboveVeil: false);

    _inspected = entity;
    _setHoveredEntity(null);
    setHoveredCard(null);
    hideIntentTooltip();
    entity.isInspected = true;
    if (entity.isLoaded) entity.animateInspection();
    _inspectionVeil?.show();
    _emitInspection(entity);
  }

  /// Ferme la fiche ouverte ; sans effet si aucune ne l'est.
  void closeInspection() => _closeInspection(rereadHover: true);

  void _closeInspection({required bool rereadHover}) {
    final entity = inspected;
    if (entity == null) return;
    _inspectionPointer = null;
    _emittedRect = null;
    _inspected = null;
    _releaseInspected(entity, aboveVeil: true);
    _inspectionVeil?.hide();
    onInspectionChanged(null);
    if (rereadHover) {
      refreshHover();
      refreshEntityHover();
    }
  }
```

  `closeInspectionUnlessOn` se recopie, son doc-commentaire (`:695-697`) disant « est celui que Flame vient de retenir en l'ouvrant, en la gardant ou en appuyant sur des pastilles » ; celui d'`_inspectionPointer` (`:177-179`) dit de même « Le pointeur de l'appui qui vient d'ouvrir ou de garder la fiche, ou d'appuyer sur des pastilles » ; puis :

```dart
  /// Après chaque état de combat appliqué : le combat fini ou la phase du
  /// joueur quittée ferment la fiche (B35) ; celle d'un ennemi ferme aussi à
  /// son départ — non celle du héros, qu'aucun état ne nomme.
  void closeInspectionIfStale(CombatState state) {
    final entity = inspected;
    if (entity == null) return;
    final stale = state.isCombatEnded ||
        state.turnPhase != TurnPhase.player ||
        (entity is EnemyCard && !state.enemies.any((e) => e.id == entity.id));
    if (stale) closeInspection();
  }

  /// Rend sa taille et sa bordure à une entité qui n'est plus ouverte ;
  /// [aboveVeil] la garde au-dessus du voile pendant son retour. Une entité
  /// morte garde ses effets de mort (D8) ; une entité non chargée retrouve
  /// ses ornements tout de suite.
  void _releaseInspected(CombatEntity entity, {required bool aboveVeil}) {
    entity.isInspected = false;
    if (entity.isGone) return;
    if (entity.isLoaded) {
      entity.animateInspection(aboveVeil: aboveVeil);
    } else {
      entity.revealOrnaments();
    }
  }

  void _emitInspection(CombatEntity entity) {
    final rect = entity.inspectionRect();
    _emittedRect = rect;
    onInspectionChanged(EntityInspection(
      enemyId: entity is EnemyCard ? entity.id : null,
      rect: rect,
      armorVeil: entity.armorVeil,
    ));
  }
```

  et `onGameResize` appelle `_reemitInspection();` après `heroCard?.position = heroFeet;` (le héros ouvert se replace avec l'écran).

`state_sync_system.dart` — à la fin d'`_applyState` : `if (state.isDead) game.closeInspection();` (la run morte ferme toute fiche, celle du héros comprise, §5.10).

`game_constants.dart:24-32` — `priorityInspectedEnemy` devient `priorityInspectedEntity` (« L'entité dont la fiche est ouverte, au-dessus du voile ») ; `inspectionScale` et son doc partent (`:29-30`) ; le doc d'`inspectionSeconds` dit « Agrandissement et fondu du voile ».

`lib/ui/widgets/hud/sheet_health_bar.dart` :

```dart
import 'package:flutter/material.dart';

/// La barre d'une fiche (spec P-05 vague 3 bis, §7.5, B106) : celle du
/// plateau, en Flutter — rouge pour un ennemi, verte pour le héros —, ses PV
/// dedans, son voile d'armure de la part que le rappel porte.
class SheetHealthBar extends StatelessWidget {
  const SheetHealthBar({
    super.key,
    required this.currentPv,
    required this.maxPv,
    required this.armorVeil,
    required this.hero,
    required this.text,
  });

  final int currentPv;
  final int maxPv;
  final double armorVeil;
  final bool hero;
  final String text;

  static const List<Color> _enemyFill = [
    Color(0xFF8B0000),
    Color(0xFFE74C3C),
    Color(0xFFFF7675),
  ];
  static const List<Color> _heroFill = [
    Color(0xFF1E824C),
    Color(0xFF27AE60),
    Color(0xFF58D68D),
  ];

  @override
  Widget build(BuildContext context) {
    final part = maxPv > 0 ? (currentPv / maxPv).clamp(0.0, 1.0) : 0.0;
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: SizedBox(
        height: 20,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: Color(0xC8000000)),
            FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: part,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: hero ? _heroFill : _enemyFill),
                ),
              ),
            ),
            if (armorVeil > 0)
              FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: armorVeil.clamp(0.0, 1.0),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                      Colors.blueAccent.withValues(alpha: 0.45),
                      Colors.lightBlueAccent.withValues(alpha: 0.65),
                    ]),
                  ),
                ),
              ),
            Center(
              child: Text(
                text,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(color: Colors.black, blurRadius: 2, offset: Offset(1, 1)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

`enemy_sheet_view.dart` — `hp` et sa lecture (`:35`, `:47`, `:71`) partent ; `final int currentPv; final int maxPv;` (constructeur requis) et `currentPv: stats.currentPv, maxPv: stats.maxPv,` dans `of`.

`enemy_sheet_panel.dart` — `const EnemySheetPanel({super.key, required this.enemyId, required this.card, required this.armorVeil});` (`final double armorVeil;`, « la part du voile, que le rappel porte ») ; dans `build`, avant `_figures(view)`, `SheetHealthBar(currentPv: view.currentPv, maxPv: view.maxPv, armorVeil: armorVeil, hero: false, text: '${view.currentPv}/${view.maxPv}'), const SizedBox(height: _lineGap),` ; `_figures` perd `Text(view.hp, …)` (`:134`) ; le doc de `card` dit « la silhouette agrandie, sur le canevas du jeu ».

`lib/ui/widgets/hud/hero_sheet_view.dart` :

```dart
import '../../../game/controllers/run_controller.dart';
import '../../../game/systems/passives/passive_counters.dart';
import '../../../game/systems/status_readout.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/combat_state.dart';
import '../../../models/data/charge_data.dart';
import '../../../models/data/hero_data.dart';
import 'enemy_sheet_view.dart';

/// Une signature dans la fiche du héros : « nom · coût Mana », et « prête » ou
/// « dans N tours » (diapositive 73).
class HeroSheetSignature {
  final String text;
  final String state;
  final bool ready;

  const HeroSheetSignature({
    required this.text,
    required this.state,
    required this.ready,
  });
}

/// Ce que la fiche du héros écrit, calculé sans écran (spec P-05 vague 3 bis,
/// §7.5, B113, B122), sur le modèle d'`EnemySheetView`.
class HeroSheetView {
  final String title;
  final String level;
  final int currentPv;
  final int maxPv;
  final String armor;
  final String might;
  final List<SheetEntry> alterations;
  final List<SheetEntry> bonuses;
  final List<HeroSheetSignature> signatures;

  const HeroSheetView({
    required this.title,
    required this.level,
    required this.currentPv,
    required this.maxPv,
    required this.armor,
    required this.might,
    required this.alterations,
    required this.bonuses,
    required this.signatures,
  });

  static HeroSheetView of({
    required HeroData hero,
    required RunState run,
    required CombatState combat,
    required ChargeCatalog charges,
    required AppLocalizations l10n,
    required String locale,
  }) {
    final stats = run.heroStats;
    final passive = run.activePassive;
    final readouts = StatusReadout.of(
      stats,
      charges,
      l10n,
      locale,
      counterId: passive == null ? null : PassiveCounters.idOf(passive),
    );
    return HeroSheetView(
      title: hero.getName(locale).toUpperCase(),
      level: l10n.levelLabel(stats.level),
      currentPv: stats.currentPv,
      maxPv: stats.maxPv,
      armor: l10n.sheetArmor(stats.armure),
      might: l10n.sheetMight(stats.effectiveMight),
      alterations: [for (final e in readouts.right) SheetEntry.of(e, l10n)],
      bonuses: [for (final e in readouts.left) SheetEntry.of(e, l10n)],
      signatures: [
        for (final signature in run.signatures)
          () {
            final turns = combat.signatureTurnsLeft(signature.data.id);
            return HeroSheetSignature(
              text: '${signature.data.getName(locale)} · '
                  '${signature.data.cost} ${l10n.tooltipManaTitle}',
              state: turns > 0
                  ? l10n.signatureRechargeIn(turns)
                  : l10n.signatureReady,
              ready: turns <= 0,
            );
          }(),
      ],
    );
  }
}
```

`lib/ui/widgets/hud/hero_sheet_panel.dart` — le panneau d'`EnemySheetPanel`, 380 de large (`maquette_detail_heros.py:76`), même cadre, mêmes styles, `AbsorbPointer` :

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../game/controllers/combat_controller.dart';
import '../../../game/controllers/run_controller.dart';
import '../../../l10n/app_localizations.dart';
import '../../../services/game_data_service.dart';
import 'enemy_sheet_view.dart';
import 'hero_sheet_view.dart';
import 'sheet_health_bar.dart';

/// Le panneau de la fiche du héros (spec P-05 vague 3 bis, §7.5, B113), posé à
/// côté de sa silhouette agrandie : sa classe et son niveau, sa barre, son
/// armure et sa Puissance, ses altérations puis ses bonus, ses signatures.
/// Une section vide ne s'affiche pas (B34).
class HeroSheetPanel extends ConsumerWidget {
  const HeroSheetPanel({super.key, required this.card, required this.armorVeil});

  /// La silhouette agrandie du héros, sur le canevas du jeu.
  final Rect card;
  final double armorVeil;

  static const double _width = 380;
  static const double _lineGap = 5;
  static const Color _hintColor = Color(0xFFC9C9D6);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final run = ref.watch(runProvider);
    final hero = ref
        .watch(gameDataLoaderProvider)
        .requireValue
        .heroes
        .where((h) => h.id == run.heroClassId)
        .firstOrNull;
    if (hero == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final view = HeroSheetView.of(
      hero: hero,
      run: run,
      combat: ref.watch(combatProvider),
      charges: ref.watch(chargeCatalogProvider),
      l10n: l10n,
      locale: Localizations.localeOf(context).languageCode,
    );
    final topLeft = SheetPlacement.topLeftFor(
      card: card,
      screen: MediaQuery.sizeOf(context),
      width: _width,
    );

    return Positioned(
      left: topLeft.dx,
      top: topLeft.dy,
      child: AbsorbPointer(
        child: SizedBox(
          width: _width,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E2C).withAlpha(245),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.amberAccent.withAlpha(100), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(150),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Flexible(
                      child: Text(
                        view.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFFFD740),
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      view.level,
                      style: const TextStyle(color: Color(0xFF7C7C8A), fontSize: 12),
                    ),
                  ],
                ),
                const Divider(color: Colors.white12, height: 12),
                SheetHealthBar(
                  currentPv: view.currentPv,
                  maxPv: view.maxPv,
                  armorVeil: armorVeil,
                  hero: true,
                  text: l10n.heroHpBar(view.currentPv, view.maxPv),
                ),
                const SizedBox(height: _lineGap),
                Wrap(
                  spacing: 18,
                  runSpacing: _lineGap,
                  children: [
                    Text(view.armor, style: _figure(const Color(0xFF00E5FF))),
                    Text('⚡ ${view.might}', style: _figure(const Color(0xFFFF5252))),
                  ],
                ),
                if (view.alterations.isNotEmpty)
                  ..._entries(l10n.sheetSectionAlterations, view.alterations,
                      const Color(0xFFFF8A80)),
                if (view.bonuses.isNotEmpty)
                  ..._entries(l10n.sheetSectionBonuses, view.bonuses,
                      const Color(0xFF69F0AE)),
                if (view.signatures.isNotEmpty) ...[
                  const SizedBox(height: _lineGap),
                  _sectionTitle(l10n.signatures.toUpperCase()),
                  for (final signature in view.signatures) ...[
                    const SizedBox(height: _lineGap),
                    Row(
                      children: [
                        Expanded(
                          child: Text(signature.text, style: _figure(Colors.white)),
                        ),
                        Text(
                          signature.state,
                          style: _figure(signature.ready
                              ? const Color(0xFF69F0AE)
                              : const Color(0xFFFFBF40)),
                        ),
                      ],
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _entries(String title, List<SheetEntry> entries, Color color) => [
        const SizedBox(height: _lineGap),
        _sectionTitle(title),
        for (final entry in entries) ...[
          const SizedBox(height: _lineGap),
          Text(entry.text, style: _figure(color)),
          if (entry.hint case final hint?)
            Text(hint, style: const TextStyle(color: _hintColor, fontSize: 12)),
        ],
      ];

  static Widget _sectionTitle(String title) => Text(
        title,
        style: const TextStyle(
          color: Color(0xFF8E8E9C),
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      );

  static TextStyle _figure(Color color) =>
      TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold);
}
```

`lib/ui/widgets/hud/intent_tooltip.dart` — l'infobulle de `_IntentPipRow` (`enemy_intents_panel.dart:235-…`) sortie, posée par un délégué :

```dart
import 'package:flutter/material.dart';

import '../../../game/systems/intent_texts.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/data/charge_data.dart';
import '../../../models/enemy_instance.dart';

/// Vrai si l'infobulle, haute de [height], tient au-dessus des pastilles
/// [pips] sans passer sur les icônes du haut, dont le bas est [topClearance]
/// (§7.4).
bool intentTooltipFitsAbove({
  required Rect pips,
  required double height,
  required double topClearance,
  double gap = 8,
}) =>
    pips.top - gap - height >= topClearance;

/// L'infobulle d'une intention (spec P-05 vague 3 bis, A10, §7.4) : le
/// libellé dans la couleur de la première pastille, barré pour un ennemi
/// gelé, puis sa phrase ; 280 de large au plus, au-dessus des pastilles s'il y
/// a la place, sinon dessous. Aucun appui.
class IntentTooltip extends StatelessWidget {
  const IntentTooltip({
    super.key,
    required this.enemy,
    required this.pips,
    required this.topClearance,
    required this.charges,
    required this.locale,
  });

  final EnemyInstance enemy;
  final Rect pips;
  final double topClearance;
  final ChargeCatalog charges;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final intent = enemy.effectiveIntent;
    final skippingCharge = enemy.skippingCharge;
    final skippedState = skippingCharge == null
        ? null
        : charges[skippingCharge]?.brokenName(locale);
    final skipped = intent != null && skippedState != null;
    final pipList = IntentPips.of(intent, skipped: skipped, l10n: l10n);
    final borderColor = skipped ? Colors.lightBlueAccent : pipList.first.color;
    return IgnorePointer(
      child: CustomSingleChildLayout(
        delegate: _IntentTooltipLayout(pips: pips, topClearance: topClearance),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 280),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E2C).withAlpha(245),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(185),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Text.rich(
            TextSpan(
              style: const TextStyle(color: Colors.white, fontSize: 12, height: 1.3),
              children: [
                TextSpan(
                  text: '${IntentTexts.label(l10n, intent)}\n',
                  style: TextStyle(
                    color: intent == null
                        ? Colors.white70
                        : IntentPips.of(intent, skipped: false, l10n: l10n).first.color,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    decoration: skipped ? TextDecoration.lineThrough : null,
                  ),
                ),
                TextSpan(
                  text: IntentTexts.explanation(
                    l10n,
                    intent: intent,
                    enemyName: enemy.data.getName(locale),
                    skippedState: skippedState,
                  ),
                  style: skipped
                      ? const TextStyle(
                          color: Colors.lightBlueAccent,
                          fontWeight: FontWeight.bold,
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IntentTooltipLayout extends SingleChildLayoutDelegate {
  const _IntentTooltipLayout({required this.pips, required this.topClearance});

  final Rect pips;
  final double topClearance;

  static const double _gap = 8;
  static const double _margin = 16;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final x = (pips.center.dx - childSize.width / 2)
        .clamp(_margin, size.width - _margin - childSize.width)
        .toDouble();
    final above = intentTooltipFitsAbove(
      pips: pips,
      height: childSize.height,
      topClearance: topClearance,
      gap: _gap,
    );
    return Offset(
      x,
      above ? pips.top - _gap - childSize.height : pips.bottom + _gap,
    );
  }

  @override
  bool shouldRelayout(_IntentTooltipLayout old) =>
      old.pips != pips || old.topClearance != topClearance;
}
```

`game_screen.dart` — `EnemyInspection? _inspection;` (`:79-81`) devient `EntityInspection? _inspection;` et s'ajoute `IntentTooltipRequest? _intentTooltip;` ; au constructeur du jeu, après `onInspectionChanged` (`:414-419`) :

```dart
      onIntentTooltip: (request) {
        if (!mounted) return;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _intentTooltip = request);
        });
      },
```

  et, hors de la `SafeArea` (`:736-742`) :

```dart
              if (_intentTooltip case final request?)
                if (combatState.enemies
                        .where((e) => e.id == request.enemyId)
                        .firstOrNull
                    case final enemy?)
                  Positioned.fill(
                    child: IntentTooltip(
                      enemy: enemy,
                      pips: request.rect,
                      topClearance: boardTopClearance * _game.hudUnit,
                      charges: ref.watch(chargeCatalogProvider),
                      locale: Localizations.localeOf(context).languageCode,
                    ),
                  ),
              if (_inspection case final inspection?)
                inspection.isHero
                    ? HeroSheetPanel(card: inspection.rect, armorVeil: inspection.armorVeil)
                    : EnemySheetPanel(
                        enemyId: inspection.enemyId!,
                        card: inspection.rect,
                        armorVeil: inspection.armorVeil,
                      ),
```

  (imports : `hero_sheet_panel.dart`, `intent_tooltip.dart`, `../../game/systems/hud_layout.dart`.)

ARB — `sheetHp` part des deux fichiers ; `app_en.arb` : `"signatureReady": "ready",`, `"signatureRechargeIn": "in {count, plural, =1{1 turn} other{{count} turns}}",` et `"@signatureRechargeIn": { "placeholders": { "count": { "type": "int" } } },` ; `app_fr.arb` : `"signatureReady": "prête",`, `"signatureRechargeIn": "dans {count, plural, =1{1 tour} other{{count} tours}}",` (§7.6) ; `flutter gen-l10n`.
- [ ] **Step 4 : le test jetable, non commité** — `test/unit/jetable_bascule_fiches_test.dart`. Il reprend `registre`, `ennemi`, `avancer` et `verifierPlateau` du test jetable de la Task 5 tels quels, avec deux changements : `jeu({List<EntityInspection?>? rappels})` passe `onInspectionChanged: (i) => rappels?.add(i)`, et `monter(taille, ennemis, {List<EntityInspection?>? rappels})` le lui transmet ; il importe aussi `inspection_fit.dart`. Puis :

```dart
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async => registre = await loadGameDataRegistry(rootBundle));

  test('la fiche d un ennemi : le facteur aux pieds, les ornements masques, le rappel', () async {
    final rappels = <EntityInspection?>[];
    final game = await monter(Vector2(1920, 1080), [ennemi('orc', 1)], rappels: rappels);
    final orc = game.enemyCards.single;
    final pieds = orc.position.clone();
    game.handlePlayerTargeting(orc, 1);
    await avancer(game, images: 12, dt: 0.02);
    final f = inspectionFactor(
      height: orc.metrics.height.toDouble(),
      feetY: pieds.y / game.boardUnit.s,
      k: game.boardK,
      guard: game.boardGuard,
    );
    expect(f, closeTo(1.607, 1e-3));
    expect(orc.scale.x, closeTo(game.boardUnit.s * f, 1e-6));
    expect(orc.position, pieds);
    expect(orc.ornaments.isVisible, isFalse);
    expect(rappels.last!.rect, orc.inspectionRect());
    expect(rappels.last!.rect.bottom, closeTo(pieds.y + (orc.metrics.box.bottom - orc.metrics.ground) * game.boardUnit.s * f, 1e-6));

    game.closeInspection();
    await avancer(game, images: 1, dt: 0.1);
    expect(orc.ornaments.isVisible, isFalse);
    await avancer(game, images: 4, dt: 0.05);
    expect(orc.ornaments.isVisible, isTrue);
    expect(orc.scale.x, closeTo(game.boardUnit.s * game.boardK, 1e-6));
    expect(orc.position, pieds);
  });

  test('un redimensionnement a taille inchangee ne coupe pas l agrandissement', () async {
    final game = await monter(Vector2(1920, 1080), [ennemi('gobelin', 1)]);
    final gobelin = game.enemyCards.single;
    game.handlePlayerTargeting(gobelin, 1);
    await avancer(game, images: 1, dt: 0.05);
    final enCours = gobelin.scale.x;
    game.onGameResize(Vector2(1920, 1080));
    expect(gobelin.scale.x, enCours);
    await avancer(game, images: 10, dt: 0.02);
    expect(gobelin.scale.x, closeTo(game.boardUnit.s * gobelin.inspectionScaleFactor, 1e-6));
  });

  test('six ennemis en 1920 x 1009 : la fiche vaut s fois inspectionFactor, k une fois', () async {
    final game = await monter(Vector2(1920, 1009), [for (var i = 0; i < 6; i++) ennemi('orc', i)]);
    final orc = game.enemyCards[2];
    final k = game.boardK;
    expect(k, lessThan(1));
    game.handlePlayerTargeting(orc, 1);
    await avancer(game, images: 12, dt: 0.02);
    final f = inspectionFactor(
      height: orc.metrics.height.toDouble(),
      feetY: orc.restPosition.y / game.boardUnit.s,
      k: k,
      guard: game.boardGuard,
    );
    expect(orc.scale.x, closeTo(game.boardUnit.s * f, 1e-6));
    expect(orc.scale.x, isNot(closeTo(game.boardUnit.s * k * f, 1e-6)));
  });

  test('la fiche du heros : x2, sur place, son rappel', () async {
    final rappels = <EntityInspection?>[];
    final game = await monter(Vector2(1920, 1080), [ennemi('slime', 1)], rappels: rappels);
    final hero = game.heroCard!;
    final pieds = hero.position.clone();
    game.handleHeroTap(1);
    await avancer(game, images: 12, dt: 0.02);
    expect(hero.scale.x, closeTo(2 * game.boardUnit.s, 1e-6));
    expect(hero.position, pieds);
    expect(hero.ornaments.isVisible, isFalse);
    expect(rappels.last!.isHero, isTrue);
  });
}
```

  `flutter test test/unit/jetable_bascule_fiches_test.dart` → `+4` ; puis **supprimer le fichier**.
- [ ] **Step 5 : vérifier.** `flutter test test/unit/heros_draft_game_targeting_test.dart test/unit/hero_sheet_view_test.dart test/unit/intent_tooltip_test.dart test/unit/enemy_sheet_view_test.dart test/unit/combat_tap_forwarding_test.dart` → vert, `heros_draft_game_targeting_test` 44 ; `git grep -n -w -e inspectedEnemy -e EnemyInspection -e inspectEnemy -e inspectionScale -e priorityInspectedEnemy -e sheetHp -- lib test ':!lib/l10n/app_localizations*'` → rien (`-w` : ni `_inspectionScale` ni `inspectionScaleFactor`) ; `git status --short` → aucun `jetable_` ; `dart analyze` → `No issues found!` ; `flutter test` → **2153** (2138 + 10 + 4 + 1).
- [ ] **Step 6 : commit.** `git add` par chemin ; `feat(bestiaire): les deux fiches sur place, l entite ouverte generalisee, l infobulle des intentions`.

### Task 7: Les médaillons des signatures et leur détail

Pas à risque : signatures et décisions (A11, A29, B120, §6.5). Les médaillons sont des composants Flame autour du héros ; `GameScreen` garde le jeu, l'armement et le son (A29) ; la tuile déployée d'aujourd'hui devient le détail, posé par Flutter à côté du médaillon.

**Files :**
- Create : `lib/game/components/signature_medallion.dart`
- Modify : `lib/game/heros_draft_game.dart` (constructeur ; setters ; `refreshMedallions`, `tapSignature`, `medallionAt` ; `onPointerMove` et `hoverAt` ; `refreshHover`, le survol du médaillon, D25 ; `onGameResize` ; `inspect` et `_closeInspection`, la priorité) ; `lib/game/systems/state_sync_system.dart` (`_applyState`, `_applyCombatState`) ; `lib/game/game_constants.dart` ; `lib/ui/screens/game_screen.dart:313-425`, `:679-708`, `:736-742` ; `lib/ui/widgets/hud/combat_top_bar.dart:8-10`
- Move : `lib/ui/widgets/hud/signature_bar.dart` → `signature_detail.dart` (`git mv`) : `signatureBandPlacement` (`:24-46`), `SignatureBar` (`:47-156`), `_SignatureBandLayout` et `_RenderSignatureBand`, doc-commentaire compris (`:154-228`), partent ; `_medallionSize` et `_medallionGap` (`:230-232`), que la tuile gardée lit (`:395`, `:419`, `:870-871`), restent avec elle
- Delete (test) : `test/widget/signature_bar_test.dart`
- Modify (test) : `test/unit/heros_draft_game_targeting_test.dart` (trois tests) ; les `HerosDraftGame(...)` des tests reçoivent les deux rappels neufs

**Interfaces :**
- Consumes : `signatureTileStateOf`, `SignatureTileState` (`signature_state.dart`) ; `HeroOrnamentLayout.medallionCenter`, `medallionRadius` (`ornament_layout.dart`) ; `DisplayedEffectValue.signatureLines` (`displayed_effect_value.dart:94`) ; `EffectResolver.canAfford` ; `effectVisualsOf` (`effect_style.dart`, lu par `GameScreen` seul, D13) ; `ClassIdentity.colorOf`.
- Produces — `class SignatureDetailRequest { final String signatureId; final Rect rect; final bool onLeft; }` (dans `heros_draft_game.dart`) ; au constructeur de `HerosDraftGame` : `void Function(String signatureId)? onSignatureTap`, `void Function(SignatureDetailRequest? request)? onSignatureDetail`, `({IconData icon, Color color}) Function(String effectKind)? effectVisuals`, `Color classColor = const Color(0xFFFFFFFF)` ; les setters `String? armedSignatureId` et `bool signaturesInteractive` (sur le modèle d'`awaitingEnemyTarget`, `heros_draft_game.dart:192-200`), chacun relit les médaillons ; `List<SignatureMedallion> get medallions` ; `void refreshMedallions()` ; `void tapSignature(String signatureId)` ; `SignatureMedallion? medallionAt(Vector2 point)` (le dessiné par-dessus des médaillons qui contiennent le point) ; `pointerLeft()` (`heros_draft_game.dart:283-287`) relâche aussi le médaillon désigné (`onSignatureDetail(null)`), la souris sortie de la fenêtre ; `void hoverAt(Vector2 pointer)` — le corps d'`onPointerMove` (`heros_draft_game.dart:264-273`), que `onPointerMove` appelle avec `event.localPosition` et que les tests appellent directement (D22) ; `HeroOrnamentLayout? _heroLayoutRef()`, la mise en page du héros au repos en px réf — pieds (960, 940), couronne `940 − metrics.height`, sa boîte translatée sur ses pieds —, nulle sans héros, que les médaillons lisent ici et l'infobulle d'une carte à la Task 8.
- Produces — `SignatureMedallion(SignatureInstance signature, {required int index})`, `extends PositionComponent with TapCallbacks, HasGameReference<HerosDraftGame>` — **sans `HoverCallbacks`** (D25) : `void refresh({required SignatureTileState state, required int turnsLeft, required IconData icon})`, `void shake()`, `Rect get screenRect`, `SignatureDetailRequest get detailRequest`.
- Produces — `GameConstants.priorityMedallion = 9`, `priorityMedallionUnveiled = 185` (§5.4) ; `SignatureDetail({required SignatureInstance signature, required CombatState combatState, required EntityStats heroStats, required EffectIconTable effectIcons, required ChargeCatalog charges, required Color classColor})`, la tuile déployée, sous `IgnorePointer`.

**Trous confiés à cette tâche :** Review Focus 5 (part médaillons) ; « l'état des médaillons par setters, posés par `GameScreen` à chaque reconstruction, sans état Riverpod neuf » (A29) ; « le survol entre la main remontée et un médaillon qu'elle couvre » (P2-1, 7.1) — la main (10 et plus) passe au-dessus du médaillon (9) : Flame donne l'appui au dessiné par-dessus, et le survol passe par l'arbitre du jeu (D25), testé ci-dessous ; M17 le regarde.

**Ce que le médaillon dessine** (§6.5, B120 ; en px réf, à l'échelle `s`, centré sur `medallionCenter(index)` de la silhouette du héros **au repos**, portée à l'écran par `toScreen`) : un disque de rayon 40, fond `PANEL` à 240, bordé de 3 — la couleur de la classe, grise (90, 90, 100) en recharge ou sans mana ; l'icône du premier effet (`DisplayedEffectValue.signatureLines(...).first.kind`, par `effectVisuals`) à 30 ; le coût dans un rond de 13 en haut à gauche (`maquette_interfaces.py:222-237`), rouge sans mana ; le nom en 14, cerné, 14 sous le disque. Les états de `signatureTileStateOf` : inactif, opacité 0,45 ; en recharge, voilé `(0, 0, 0, 120)` et son compte de tours au centre (28) ; sans mana, le coût rouge ; armé, le liseré pulsant de la couleur de la classe vers le blanc en 0,7 s aller-retour (la tuile d'aujourd'hui), et `signatureChooseTarget` sous le nom. Au-delà de deux signatures, `medallionCenter` alterne et empile de 100 (partie 1).

**Le toucher** : `onTapDown` → `game.tapSignature(id)`, qui relit l'état — inactif ou en recharge, rien ; sans mana, `shake()` et le rappel (`GameScreen` joue le son) ; sinon le rappel ; `GameScreen._onSignatureTap(id)` reprend `_SignatureTile._onTap` (`signature_bar.dart:331-347` aujourd'hui) : armé → `_disarmSignature` ; disponible → `_armSignature` si `asCard.data.target == CardTarget.singleEnemy`, sinon `_playSignature` (après `_disarmSignature` si une autre attendait) ; sans mana → le son. **Le détail** : au survol, par l'arbitre du jeu (D25) — `refreshHover` désigne la carte de la main sous le pointeur, puis, **seulement si aucune ne l'est**, `medallionAt(pointer)` ; au changement de médaillon désigné, `onSignatureDetail(medallion.detailRequest)` ou `null` (la fiche ouverte, où aucune carte ne se désigne, laisse les médaillons, nets au-dessus du voile, se survoler) ; au doigt, l'appui long (`onLongTapDown`, puis `onTapUp` / `onTapCancel`) du médaillon même. `detailRequest` vaut `SignatureDetailRequest(signatureId: id, rect: screenRect, onLeft: index.isEven)` ; `GameScreen` pose `SignatureDetail` à côté du médaillon, vers l'extérieur (à gauche du médaillon de gauche, son bord droit à 12 de lui ; à droite sinon), son haut au haut du médaillon, borné à l'écran.

**La priorité** : `priorityMedallion` au repos ; `inspect` les passe à `priorityMedallionUnveiled`, `_closeInspection` les rend (A11, B36). Ils ne bougent pas quand la fiche du héros s'ouvre : leur place se lit sur la silhouette au repos (`heroFeet`, `metrics`), jamais sur l'entité agrandie.

- [ ] **Step 1 : les tests rouges.** Dans `heros_draft_game_targeting_test.dart` (+3), la run des tests porte deux signatures livrées (`registry`, comme `combat_signature_test.dart:225`, ou deux `SignatureData` de code) :
  1. `toucher un medaillon interactif le rapporte ; inactif ou en recharge, rien` — `refreshMedallions()` : deux médaillons ; `signaturesInteractive = false`, `tapSignature(id)` : aucun rappel ; `true` : `onSignatureTap` reçoit l'id ; la signature en recharge (`signaturesReadyOn`) : aucun rappel.
  2. `les medaillons passent au-dessus du voile pendant la fiche, puis dessous` — `priority` 9 ; `handlePlayerTargeting(e1, 1)` : 185 ; `closeInspection()` : 9.
  3. `le survol d un medaillon que la main couvre n ouvre pas son detail ; decouvert, il l ouvre` (D25 ; la sonde montée `jetable_sonde_m17_test.dart` du rejeu pour modèle, sans monter le jeu) — le jeu reçoit `onSignatureDetail: details.add`, et `game.cardAnimationSystem = CardAnimationSystem()..game = game;` (import de `card_animation_system.dart` : `setHoveredCard` délègue à `cardAnimationSystem?.setHoveredCard`, et `hoveredCard` resterait nul sans lui)  ; après `refreshMedallions()`, `expect(game.medallions.first, isNot(isA<HoverCallbacks>()))`, sur le modèle `isNot(isA<TapCallbacks>())` de `combat_tap_forwarding_test` (rendre les `HoverCallbacks` au médaillon rougit le test), puis `centre = game.medallions.first.absoluteCenter` ; une `CardComponent(CardInstance(data: _strike))..game = game`, `isEnteringHand` faux, `originalPosition = centre`, `originalAngle = 0`, ajoutée à `game.handCards` ; `hoverAt(centre)` : `hoveredCard` est la carte, `details` vide ; la carte retirée de `handCards`, `hoverAt(centre)` : `details.last!.signatureId` est l'id du premier médaillon ; `hoverAt(Vector2(5, 5))` : `details.last` nul ; de nouveau `hoverAt(centre)`, puis `pointerLeft()` : `details.last` nul.
- [ ] **Step 2 : rougir**, puis **implémenter** les signatures et ce qui est décrit ; `GameScreen` pose dans `build`, à chaque reconstruction, `_game.armedSignatureId = _armedSignature?.data.id;` et `_game.signaturesInteractive = isPlayerActionable && !combatState.isCombatEnded;` (la condition de `game_screen.dart:689-690`) ; le bloc `SignatureBar` (`:679-708`) part ; `StateSyncSystem._applyState` et `_applyCombatState` appellent `game.refreshMedallions()` (signatures, coût, mana, recharge) ; `onGameResize` replace les médaillons. `CombatTopBar.bandTop`, que seule la bande lit, part (D14) ; les constantes de `CombatSidePanels` restent, lues par le panneau lui-même (`combat_side_panels.dart:116`, `:122`), jusqu'à son retrait (Task 8).
- [ ] **Step 3 : vérifier.** `flutter test test/unit/heros_draft_game_targeting_test.dart test/unit/signature_state_test.dart` → vert, le premier 47 ; `git grep -n -e SignatureBar -e signatureBandPlacement -e _RenderSignatureBand -e bandTop -- lib test` → rien ; `dart analyze` → `No issues found!` ; `flutter test` → **2155** (2153 + 3 − 1).
- [ ] **Step 4 : commit.** `git add` par chemin (le `git mv`, le `git rm`) ; `feat(bestiaire): les signatures en medaillons autour du heros, le detail a cote`.

### Task 8: L'interface sans panneau

À risque (2.5, D4). L'interface Flutter bascule d'un coup, avec l'appui de Flame dessous (§7) : la barre du haut compacte, l'orbe, le sceau, le compteur, les avertissements, les piles, en px réf × `u` (A15), composés par `CombatHud` (D15) ; l'infobulle d'une carte à côté du héros (B125) ; partent `CombatSidePanels`, `CombatBottomHud`, `TurnControlPanel`, `PlayerHealthBar` et ce que seul `CombatBottomHud` lisait dans `GameScreen`.

**Files :**
- Create : `lib/ui/widgets/hud/combat_hud.dart`, `mana_orb.dart`, `end_turn_seal.dart`, `draw_piles.dart`, `hud_text.dart`
- Rewrite : `lib/ui/widgets/hud/combat_top_bar.dart` ; `lib/ui/widgets/hud/combat_tooltip_overlay.dart`
- Modify : `lib/ui/widgets/hud/mana_indicator.dart:4-25` ; `lib/game/systems/hud_layout.dart` (ajouts, dont `CardTooltipAnchor`, D26) ; `lib/game/heros_draft_game.dart:138` (le rappel de l'infobulle d'une carte) ; `lib/game/systems/card_animation_system.dart:100-104` ; `lib/ui/screens/game_screen.dart:32-36`, `:55-58`, `:330-342`, `:559-564`, `:600-677`, `:714-721` ; ARB et les trois `app_localizations*.dart`
- Delete : `lib/ui/widgets/hud/combat_side_panels.dart`, `combat_bottom_hud.dart`, `turn_control_panel.dart`, `player_health_bar.dart` ; `test/unit/enemy_intents_panel_texts_test.dart`
- Modify (test) : `test/unit/hud_layout_test.dart` (un test) ; les `onShowTooltip: (_, _, _) {}` des tests (`heros_draft_game_targeting_test.dart`, `flame_image_prefix_test.dart`, et le `HerosDraftGame` que la Task 5 ajoute à `combat_tap_forwarding_test.dart`, pour son test `sous la reduction et dans la fiche…`) prennent un quatrième paramètre

**Interfaces :**
- Consumes : `HudLayout.of`, `hudUnitFor`, `boardTopClearance` (`hud_layout.dart`) ; `HeroOrnamentLayout.medallionCenter`, `medallionRadius` ; `ManaReserve.shown` et `ManaReservePreview` (`mana_reserve.dart`).
- Produces — `hud_layout.dart` : `({double? left, double? right, double top, double maxWidth}) cardTooltipFrame({required Size screen, required bool onLeft, required double medallionEdge})` (B125 : le bord intérieur à 16·u au-delà du médaillon, le haut à `H − 360·u`, 300·u au plus).
- Produces — `typedef CardTooltipAnchor = ({bool onLeft, double medallionEdge});` **dans `hud_layout.dart`** (D26), et `CardTooltipAnchor HerosDraftGame.cardTooltipAnchor(CardComponent card)` ; `onShowTooltip` devient `void Function(String title, String description, CardType cardType, CardTooltipAnchor anchor)`.
- Produces — `CombatHud({required int act, required int level, required bool muted, required VoidCallback onPauseTap, required VoidCallback onMuteTap, required int currentMana, required int maxMana, ManaReservePreview? reservePreview, required bool canEndTurn, required VoidCallback onEndTurnTap, required bool showManaWarning, required bool showRemainingManaWarning, required int turnCount, required int drawCount, required int discardCount})`.
- Produces — ARB `drawPileLabel`, `discardPileLabel` ; `drawPile`, `discardPile` partent (§7.6).

**Trous confiés à cette tâche :** « le sceau inactif et sa confirmation » (B126, I14) ; « l'appui » de chaque élément (§7.2, I12) ; « l'infobulle d'une carte : `IgnorePointer` toujours, à côté du héros, du côté opposé à la carte » (B125, I11) ; « le HUD contre le plateau en 1009 » (M21) pour la part du placement ; le HUD hors de la `SafeArea` (D15, l'observation du tour 1c).

- [ ] **Step 1 : le test rouge.** `hud_layout_test.dart` (+1) : `l infobulle d une carte se pose a cote du heros, du cote oppose` — 1920 × 1080, `onLeft: true`, `medallionEdge: 695` → `right` 1241, `top` 720, `maxWidth` 300, `left` nul ; `onLeft: false`, `medallionEdge: 1225` → `left` 1241, `right` nul.
- [ ] **Step 2 : rougir.** `flutter test test/unit/hud_layout_test.dart` → échec de compilation.
- [ ] **Step 3 : implémenter**, en entier.

`hud_layout.dart`, ajout (le disque du sceau, seule zone d'appui du sceau, est celui de `ClipOval`, que le test jetable garde) :

```dart
/// La place de l'infobulle d'une carte (B125) : à côté du héros, du côté
/// [onLeft], son bord intérieur à 16·u au-delà du médaillon de ce côté
/// ([medallionEdge], à l'écran), son haut à `H − 360·u`, 300·u de large au
/// plus.
({double? left, double? right, double top, double maxWidth}) cardTooltipFrame({
  required Size screen,
  required bool onLeft,
  required double medallionEdge,
}) {
  final u = hudUnitFor(screen.height);
  return (
    left: onLeft ? null : medallionEdge + 16 * u,
    right: onLeft ? screen.width - (medallionEdge - 16 * u) : null,
    top: screen.height - 360 * u,
    maxWidth: 300 * u,
  );
}
```

`hud_layout.dart`, au niveau du fichier, le `typedef` que le jeu et l'infobulle partagent (D26) :

```dart
/// Où se pose l'infobulle d'une carte (B125) : du côté opposé à la carte, et
/// le bord extérieur du médaillon de ce côté, à l'écran.
typedef CardTooltipAnchor = ({bool onLeft, double medallionEdge});
```

`heros_draft_game.dart` (qui importe `hud_layout.dart` depuis la Task 5) — `onShowTooltip` (`:138`) prend l'ancre, et le jeu la calcule :

```dart
  final void Function(
    String title,
    String description,
    CardType cardType,
    CardTooltipAnchor anchor,
  ) onShowTooltip;
```

```dart
  /// L'infobulle de [card] se pose du côté opposé à elle, à gauche pour la
  /// carte du milieu, au-delà du médaillon de ce côté (B125).
  CardTooltipAnchor cardTooltipAnchor(CardComponent card) {
    final onLeft = card.originalPosition.x >= size.x / 2 - 1e-6;
    final layout = _heroLayoutRef();
    if (layout == null) return (onLeft: onLeft, medallionEdge: size.x / 2);
    final s = boardUnit.s;
    final center = boardUnit.toScreen(
      layout.medallionCenter(onLeft ? 0 : 1),
      screenWidth: size.x,
    );
    return (
      onLeft: onLeft,
      medallionEdge: onLeft
          ? center.dx - medallionRadius * s
          : center.dx + medallionRadius * s,
    );
  }
```

  (`_heroLayoutRef()` est l'aide de la Task 7, que `refreshMedallions` lit aussi.) `card_animation_system.dart:100-104` passe `game.cardTooltipAnchor(card)` en quatrième argument.

`lib/ui/widgets/hud/hud_text.dart` :

```dart
import 'package:flutter/material.dart';

/// Un texte cerné de sombre, comme les maquettes l'écrivent : le trait, puis
/// le remplissage par-dessus.
class HudText extends StatelessWidget {
  const HudText(
    this.text, {
    super.key,
    required this.size,
    required this.color,
    this.stroke = 2,
    this.weight = FontWeight.bold,
    this.align = TextAlign.center,
  });

  final String text;
  final double size;
  final Color color;
  final double stroke;
  final FontWeight weight;
  final TextAlign align;

  /// Le gris des légendes (`maquette_interfaces.py:24`, `MUTED`).
  static const Color muted = Color(0xFFA9A3B4);

  @override
  Widget build(BuildContext context) => Stack(
        children: [
          Text(
            text,
            textAlign: align,
            style: TextStyle(
              fontSize: size,
              fontWeight: weight,
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 2 * stroke
                ..color = const Color(0xFF0A080E),
            ),
          ),
          Text(
            text,
            textAlign: align,
            style: TextStyle(fontSize: size, fontWeight: weight, color: color),
          ),
        ],
      );
}

/// Pose [child] centré sur [center], sans prendre l'appui.
class HudCentered extends StatelessWidget {
  const HudCentered({super.key, required this.center, required this.child});

  final Offset center;
  final Widget child;

  @override
  Widget build(BuildContext context) => Positioned(
        left: center.dx,
        top: center.dy,
        child: IgnorePointer(
          child: FractionalTranslation(
            translation: const Offset(-0.5, -0.5),
            child: child,
          ),
        ),
      );
}
```

`combat_top_bar.dart` (réécrit ; `bandTop` est parti en Task 7) :

```dart
import 'package:flutter/material.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import '../../../game/systems/hud_layout.dart';
import '../../screens/deck_screen.dart';
import 'hud_text.dart';

/// La barre du haut compacte (spec P-05 vague 3 bis, §7.2) : l'acte et le
/// niveau en haut à gauche, et, de droite à gauche, la pause, le deck, le son,
/// icônes de 26·u sans fond ; chaque `IconButton` garde sa cible de 48.
class CombatTopBar extends StatelessWidget {
  final HudLayout layout;
  final int act;
  final int currentLevel;
  final VoidCallback onPauseTap;
  final bool muted;
  final VoidCallback onMuteTap;

  const CombatTopBar({
    super.key,
    required this.layout,
    required this.act,
    required this.currentLevel,
    required this.onPauseTap,
    required this.muted,
    required this.onMuteTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final u = layout.u;
    final icons = [
      (Icons.pause_circle_outline, Colors.white, null, onPauseTap),
      (
        Icons.style,
        Colors.amber,
        l10n.myDeck,
        () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const DeckScreen(allowMerge: false),
              ),
            ),
      ),
      (muted ? Icons.volume_off : Icons.volume_up, Colors.white, l10n.muteAll, onMuteTap),
    ];
    return Positioned.fill(
      child: Stack(
        children: [
          Positioned(
            left: layout.actLevelAnchor.dx,
            top: layout.actLevelAnchor.dy,
            child: IgnorePointer(
              child: FractionalTranslation(
                translation: const Offset(0, -0.5),
                child: HudText(
                  l10n.actLevel(act, currentLevel),
                  size: 20 * u,
                  color: const Color(0xFFFFBF40),
                  align: TextAlign.left,
                ),
              ),
            ),
          ),
          for (var k = 0; k < icons.length; k++)
            Positioned(
              left: layout.topIconCenters[k].dx - 24,
              top: layout.topIconCenters[k].dy - 24,
              child: IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(width: 48, height: 48),
                icon: Icon(icons[k].$1, color: icons[k].$2, size: 26 * u),
                tooltip: icons[k].$3,
                onPressed: icons[k].$4,
              ),
            ),
        ],
      ),
    );
  }
}
```

`mana_indicator.dart` — `final double crystalSize;` au constructeur (`this.crystalSize = 24`), et `double baseSize = crystalSize;` puis `(crystalSize * 5 / totalIcons).clamp(crystalSize / 2, crystalSize)` au lieu des 24 et 12 écrits (`:21-25`).

`lib/ui/widgets/hud/mana_orb.dart` :

```dart
import 'package:flutter/material.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import '../../../game/systems/hud_layout.dart';
import '../../../game/systems/mana_reserve.dart';
import 'hud_text.dart';
import 'mana_indicator.dart';

/// L'orbe du mana (spec P-05 vague 3 bis, §7.2, `maquette_interfaces.py:258-264`) :
/// un disque de rayon 70·u, « 2/3 », les cristaux dessous, la légende de la
/// réserve sous l'orbe (B121). Aucun appui.
class ManaOrb extends StatelessWidget {
  const ManaOrb({
    super.key,
    required this.layout,
    required this.currentMana,
    required this.maxMana,
    this.reservePreview,
  });

  final HudLayout layout;
  final int currentMana;
  final int maxMana;
  final ManaReservePreview? reservePreview;

  @override
  Widget build(BuildContext context) {
    final u = layout.u;
    final c = layout.orbCenter;
    final r = layout.orbRadius;
    final preview = reservePreview;
    final legend = preview == null || preview.banked == 0
        ? null
        : preview.capped
            ? AppLocalizations.of(context)!.manaReserveNextTurnCapped(preview.banked)
            : AppLocalizations.of(context)!.manaReserveNextTurn(preview.banked);
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: [
            Positioned(
              left: c.dx - r,
              top: c.dy - r,
              child: Container(
                width: 2 * r,
                height: 2 * r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xDC0C1428),
                  border: Border.all(color: const Color(0xFF64AAFF), width: 3 * u),
                ),
              ),
            ),
            HudCentered(
              center: c + Offset(0, -8 * u),
              child: HudText(
                '$currentMana/$maxMana',
                size: 34 * u,
                color: const Color(0xFFBEE1FF),
                stroke: 3,
              ),
            ),
            HudCentered(
              center: c + Offset(0, 30 * u),
              child: ManaIndicator(
                currentMana: currentMana,
                maxMana: maxMana,
                reserveArrows: preview?.banked ?? 0,
                crystalSize: 18 * u,
              ),
            ),
            if (legend != null)
              HudCentered(
                center: c + Offset(0, r + 14 * u),
                child: HudText(legend, size: 11 * u, color: Colors.cyanAccent),
              ),
          ],
        ),
      ),
    );
  }
}
```

`lib/ui/widgets/hud/end_turn_seal.dart` :

```dart
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import '../../../game/systems/hud_layout.dart';
import '../../../game/systems/mana_reserve.dart';
import 'hud_text.dart';

/// Le sceau de fin de tour, le compteur au-dessus, les avertissements de mana
/// au-dessus du compteur (spec P-05 vague 3 bis, §7.2, B121, B126) : le
/// symétrique de l'orbe. Inactif — tour ennemi, animation d'une carte —, il
/// est estompé, désaturé et ne prend aucun appui ; le premier clic avec du
/// mana restant montre l'avertissement, le second confirme (`GameScreen`).
/// Seul son disque prend l'appui.
class EndTurnSeal extends StatelessWidget {
  const EndTurnSeal({
    super.key,
    required this.layout,
    required this.canEndTurn,
    required this.onEndTurnTap,
    required this.showManaWarning,
    required this.showRemainingManaWarning,
    required this.turnCount,
    this.reservePreview,
  });

  final HudLayout layout;
  final bool canEndTurn;
  final VoidCallback onEndTurnTap;
  final bool showManaWarning;
  final bool showRemainingManaWarning;
  final int turnCount;
  final ManaReservePreview? reservePreview;

  static const List<double> _greyscale = [
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0, 0, 0, 1, 0,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final u = layout.u;
    final c = layout.sealCenter;
    final r = layout.sealRadius;
    final label = l10n.endTurn.toUpperCase();
    final cut = label.lastIndexOf(' ');
    final preview = reservePreview;
    final String? warning = showManaWarning
        ? l10n.manaWarning
        : showRemainingManaWarning
            ? preview == null
                ? l10n.remainingManaWarning
                : preview.capped
                    ? l10n.manaReserveFullWarning(preview.banked)
                    : l10n.manaReserveWarning(preview.banked)
            : null;
    final warningColor = showManaWarning || preview != null
        ? Colors.cyanAccent
        : Colors.amberAccent;

    Widget seal = SizedBox(
      width: 2 * (r + 6 * u),
      height: 2 * (r + 6 * u),
      child: CustomPaint(
        painter: _SealPainter(radius: r, spike: 6 * u, ring: 10 * u),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (cut > 0) HudText(label.substring(0, cut), size: 17 * u, color: const Color(0xFFFFECD2)),
              HudText(
                cut > 0 ? label.substring(cut + 1) : label,
                size: 21 * u,
                color: const Color(0xFFFFECD2),
              ),
            ],
          ),
        ),
      ),
    );
    if (!canEndTurn) {
      seal = Opacity(
        opacity: 0.5,
        child: ColorFiltered(
          colorFilter: const ColorFilter.matrix(_greyscale),
          child: seal,
        ),
      );
    }

    return Positioned.fill(
      child: Stack(
        children: [
          Positioned(
            left: c.dx - r - 6 * u,
            top: c.dy - r - 6 * u,
            child: IgnorePointer(child: seal),
          ),
          // Le disque seul prend l'appui ; les pointes se dessinent sans lui.
          Positioned(
            left: c.dx - r,
            top: c.dy - r,
            child: IgnorePointer(
              ignoring: !canEndTurn,
              child: ClipOval(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onEndTurnTap,
                  child: SizedBox(width: 2 * r, height: 2 * r),
                ),
              ),
            ),
          ),
          HudCentered(
            center: layout.turnCounterCenter,
            child: HudText(l10n.turnCount(turnCount), size: 16 * u, color: HudText.muted),
          ),
          if (warning != null)
            Positioned(
              left: c.dx - 85 * u,
              bottom: MediaQuery.sizeOf(context).height -
                  layout.turnCounterCenter.dy +
                  20 * u,
              child: IgnorePointer(
                child: Container(
                  width: 170 * u,
                  padding: EdgeInsets.all(10 * u),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E2C).withAlpha(245),
                    borderRadius: BorderRadius.circular(12 * u),
                    border: Border.all(color: warningColor.withAlpha(200), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(150),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Text(
                    warning,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12 * u,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Le sceau (`maquette_interfaces.py:249-255`) : vingt-quatre pointes, rayons
/// [radius] et [radius] + [spike] en alternance, et un cercle intérieur.
class _SealPainter extends CustomPainter {
  const _SealPainter({required this.radius, required this.spike, required this.ring});

  final double radius;
  final double spike;
  final double ring;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final path = Path();
    for (var k = 0; k < 24; k++) {
      final rr = radius + (k.isOdd ? spike : 0);
      final point = center + Offset(rr * cos(k * pi / 12), rr * sin(k * pi / 12));
      k == 0 ? path.moveTo(point.dx, point.dy) : path.lineTo(point.dx, point.dy);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = const Color(0xFF821E1E));
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0xFFDC966E),
    );
    canvas.drawCircle(
      center,
      radius - ring,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xFFDC966E),
    );
  }

  @override
  bool shouldRepaint(_SealPainter old) =>
      old.radius != radius || old.spike != spike || old.ring != ring;
}
```

`lib/ui/widgets/hud/draw_piles.dart` :

```dart
import 'package:flutter/material.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import '../../../game/systems/hud_layout.dart';
import 'hud_text.dart';

/// La pioche et la défausse, aux coins bas (spec P-05 vague 3 bis, §7.2,
/// `maquette_interfaces.py:271-280`) : quatre dos de 39 × 54·u décalés, le
/// compte dessus, le libellé dessous. Aucun appui.
class DrawPiles extends StatelessWidget {
  const DrawPiles({
    super.key,
    required this.layout,
    required this.drawCount,
    required this.discardCount,
  });

  final HudLayout layout;
  final int drawCount;
  final int discardCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: [
            ..._pile(layout.drawPileCenter, drawCount, l10n.drawPileLabel,
                flip: false),
            ..._pile(layout.discardPileCenter, discardCount,
                l10n.discardPileLabel,
                flip: true),
          ],
        ),
      ),
    );
  }

  List<Widget> _pile(Offset c, int count, String label, {required bool flip}) {
    final u = layout.u;
    final w = layout.pileSize.width;
    final h = layout.pileSize.height;
    return [
      for (var k = 3; k >= 0; k--)
        Positioned(
          left: c.dx - w / 2 + (flip ? -k : k) * 3 * u,
          top: c.dy - h / 2 - k * 3 * u,
          child: Container(
            width: w,
            height: h,
            decoration: BoxDecoration(
              color: flip ? const Color(0xFF282434) : const Color(0xFF3C281E),
              borderRadius: BorderRadius.circular(6 * u),
              border: Border.all(color: const Color(0xFFC9B070), width: 2 * u),
            ),
          ),
        ),
      HudCentered(
        center: c + Offset(0, -6 * u),
        child: HudText('$count', size: 19 * u, color: Colors.white, stroke: 3),
      ),
      HudCentered(
        center: c + Offset(0, h / 2 + 14 * u),
        child: HudText(label, size: 13 * u, color: HudText.muted),
      ),
    ];
  }
}
```

`lib/ui/widgets/hud/combat_hud.dart` :

```dart
import 'package:flutter/material.dart';
import '../../../game/systems/hud_layout.dart';
import '../../../game/systems/mana_reserve.dart';
import 'combat_top_bar.dart';
import 'draw_piles.dart';
import 'end_turn_seal.dart';
import 'mana_orb.dart';

/// L'interface de combat sans panneau (spec P-05 vague 3 bis, §7, B108) : la
/// barre du haut compacte, l'orbe, le sceau et le compteur, les avertissements,
/// les piles, chacun à sa place de la maquette × `u`. Rien d'autre ne prend
/// l'appui que les trois icônes du haut et le disque du sceau (§7.2).
class CombatHud extends StatelessWidget {
  const CombatHud({
    super.key,
    required this.act,
    required this.level,
    required this.muted,
    required this.onPauseTap,
    required this.onMuteTap,
    required this.currentMana,
    required this.maxMana,
    this.reservePreview,
    required this.canEndTurn,
    required this.onEndTurnTap,
    required this.showManaWarning,
    required this.showRemainingManaWarning,
    required this.turnCount,
    required this.drawCount,
    required this.discardCount,
  });

  final int act;
  final int level;
  final bool muted;
  final VoidCallback onPauseTap;
  final VoidCallback onMuteTap;
  final int currentMana;
  final int maxMana;
  final ManaReservePreview? reservePreview;
  final bool canEndTurn;
  final VoidCallback onEndTurnTap;
  final bool showManaWarning;
  final bool showRemainingManaWarning;
  final int turnCount;
  final int drawCount;
  final int discardCount;

  @override
  Widget build(BuildContext context) {
    final layout = HudLayout.of(MediaQuery.sizeOf(context));
    return Positioned.fill(
      child: Stack(
        children: [
          DrawPiles(layout: layout, drawCount: drawCount, discardCount: discardCount),
          ManaOrb(
            layout: layout,
            currentMana: currentMana,
            maxMana: maxMana,
            reservePreview: reservePreview,
          ),
          EndTurnSeal(
            layout: layout,
            canEndTurn: canEndTurn,
            onEndTurnTap: onEndTurnTap,
            showManaWarning: showManaWarning,
            showRemainingManaWarning: showRemainingManaWarning,
            turnCount: turnCount,
            reservePreview: reservePreview,
          ),
          CombatTopBar(
            layout: layout,
            act: act,
            currentLevel: level,
            onPauseTap: onPauseTap,
            muted: muted,
            onMuteTap: onMuteTap,
          ),
        ],
      ),
    );
  }
}
```

`combat_tooltip_overlay.dart` (réécrit : `IgnorePointer` toujours, à côté du héros, B125) :

```dart
import 'package:flutter/material.dart';
import '../../../game/systems/hud_layout.dart';

/// L'infobulle de description d'une carte en combat (spec P-05 vague 3 bis,
/// §7.4, B125) : à côté du héros, du côté opposé à la carte focalisée,
/// au-delà du médaillon de ce côté. Jamais d'appui : visible, elle prendrait
/// le toucher du héros qu'une carte sur soi attend.
class CombatTooltipOverlay extends StatelessWidget {
  final bool visible;
  final String? title;
  final String? description;
  final Color borderColor;
  final CardTooltipAnchor anchor;

  const CombatTooltipOverlay({
    super.key,
    required this.visible,
    required this.title,
    required this.description,
    required this.borderColor,
    required this.anchor,
  });

  @override
  Widget build(BuildContext context) {
    final frame = cardTooltipFrame(
      screen: MediaQuery.sizeOf(context),
      onLeft: anchor.onLeft,
      medallionEdge: anchor.medallionEdge,
    );
    return Positioned(
      left: frame.left,
      right: frame.right,
      top: frame.top,
      child: IgnorePointer(
        child: AnimatedOpacity(
          opacity: visible ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          child: Container(
            constraints: BoxConstraints(maxWidth: frame.maxWidth),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E2C).withAlpha(245),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(185),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (title ?? '').toUpperCase(),
                  style: TextStyle(
                    color: borderColor,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  description ?? '',
                  style: const TextStyle(color: Colors.white, fontSize: 12, height: 1.3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```

`game_screen.dart` — les imports de `combat_top_bar.dart`, `combat_bottom_hud.dart`, `turn_control_panel.dart`, `combat_side_panels.dart`, `charge_rules.dart` (`:14`, `:31-34`) partent, `combat_hud.dart` arrive ; `CardTooltipAnchor _tooltipAnchor = (onLeft: true, medallionEdge: 0);` rejoint les champs de l'infobulle (`:55-58`) ; `onShowTooltip: (title, description, cardType, anchor) { setState(() { …; _tooltipAnchor = anchor; _showTooltip = true; }); }` (`:330-337`) ; `screenWidth`, `isMobile`, `textScaleFactor`, `baseHudHeight`, `hudHeight`, `hudWidth` (`:559-564`) partent ; `CombatTopBar`, `CombatBottomHud`, `CombatSidePanels` et `TurnControlPanel` (`:614-677`) quittent la `SafeArea` ; à leur place, **entre le `GameWidget` (`:600-605`) et la `SafeArea` (`:607-608`)** — au-dessus du plateau, sous la bannière, l'infobulle, l'écran de mort et le tiroir de debug, et mesuré sur l'écran comme le canevas de Flame (D15) —, sous la même condition `!runState.isDead && !_showDraft` :

```dart
                      CombatHud(
                        act: runState.act,
                        level: runState.currentLevel,
                        muted: ref.watch(audioSettingsProvider).muted,
                        onPauseTap: _showPauseMenu,
                        onMuteTap: () {
                          ref.read(audioSettingsProvider.notifier).toggleMute();
                          ref.read(musicConductorProvider).refreshVolume();
                        },
                        currentMana: runState.heroStats.currentMana,
                        maxMana: runState.heroStats.maxMana,
                        reservePreview: reservePreview,
                        canEndTurn: isPlayerActionable,
                        onEndTurnTap: () => _onEndTurnTap(runState),
                        showManaWarning: _showManaWarning,
                        showRemainingManaWarning: _showRemainingManaWarning,
                        turnCount: combatState.turnCount,
                        drawCount: deckState.drawPile.length,
                        discardCount: deckState.discardPile.length,
                      ),
```

  et le corps de l'ancien `onEndTurnTap` (`:655-672`) devient la méthode `void _onEndTurnTap(RunState runState)`, à l'identique (B126) ; `CombatTooltipOverlay` (`:716-721`) reçoit `anchor: _tooltipAnchor`.

ARB — `drawPile`, `discardPile` (et leurs `@`) partent ; `app_en.arb` : `"drawPileLabel": "Draw",`, `"discardPileLabel": "Discard",` ; `app_fr.arb` : `"drawPileLabel": "Pioche",`, `"discardPileLabel": "Défausse",` ; `flutter gen-l10n`.

Retraits : `git rm` de `combat_side_panels.dart`, `combat_bottom_hud.dart`, `turn_control_panel.dart`, `player_health_bar.dart`, `test/unit/enemy_intents_panel_texts_test.dart` (ses trois tests d'`intentsPanelMaxHeight` partent avec le panneau, D8 de la partie 1). `EnemyIntentsPanel` et `StatusEffectsPanel` restent, lus par le tutoriel (Task 10).
- [ ] **Step 4 : le test jetable, non commité** — `test/widget/jetable_bascule_hud_test.dart` : `CombatHud` monté seul, au-dessus d'un `Listener` qui compte les appuis qui le traversent — ce que Flame recevrait.

```dart
// JETABLE : ni commité, ni gardé (ADR-113 : aucun test d'écran neuf).
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/hud_layout.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import 'package:roguelike_card_game/ui/widgets/hud/combat_hud.dart';

void main() {
  for (final taille in [const Size(1920, 1080), const Size(1920, 1009), const Size(1264, 681)]) {
    testWidgets('l appui traverse le HUD hors des icones et du sceau, en ${taille.width.toInt()} x ${taille.height.toInt()}', (tester) async {
      tester.view.physicalSize = taille;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var traverses = 0;
      var finsDeTour = 0;
      var pauses = 0;
      Widget ecran({required bool canEndTurn}) => MaterialApp(
            locale: const Locale('fr'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: Stack(children: [
              Positioned.fill(
                child: Listener(
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: (_) => traverses++,
                ),
              ),
              CombatHud(
                act: 1,
                level: 3,
                muted: false,
                onPauseTap: () => pauses++,
                onMuteTap: () {},
                currentMana: 2,
                maxMana: 3,
                canEndTurn: canEndTurn,
                onEndTurnTap: () => finsDeTour++,
                showManaWarning: false,
                showRemainingManaWarning: true,
                turnCount: 3,
                drawCount: 12,
                discardCount: 4,
              ),
            ]),
          );
      await tester.pumpWidget(ecran(canEndTurn: true));
      final layout = HudLayout.of(taille);
      final u = layout.u;
      final r = layout.sealRadius;
      Future<void> appui(Offset p) async {
        await tester.tapAt(p);
        await tester.pump(const Duration(milliseconds: 50));
      }

      Future<void> traverse(Offset p) async {
        final avant = traverses;
        await appui(p);
        expect(traverses, avant + 1, reason: 'traversé en $p');
      }

      // Le plateau, l'orbe, les piles, l'acte, le compteur, l'avertissement : traversés.
      for (final p in [
        Offset(taille.width / 2, 530 * u),
        Offset(taille.width / 2, 800 * u),
        layout.orbCenter,
        layout.drawPileCenter,
        layout.discardPileCenter,
        layout.actLevelAnchor + Offset(10 * u, 0),
        layout.turnCounterCenter,
        layout.turnCounterCenter + Offset(0, -40 * u),
      ]) {
        await traverse(p);
      }
      // Le disque du sceau, et juste au-delà ; en diagonale, dans le carré de
      // son appui mais hors du disque : le `ClipOval` laisse passer.
      await appui(layout.sealCenter + Offset(r - 5, 0));
      expect(finsDeTour, 1);
      await traverse(layout.sealCenter + Offset(r + 5, 0));
      await traverse(layout.sealCenter + Offset(0.8 * r, 0.8 * r));
      expect(finsDeTour, 1);
      // La pause, à droite : prise.
      await appui(layout.topIconCenters.first);
      expect(pauses, 1);

      // Le sceau inactif (B126) : estompé, il ne prend aucun appui.
      await tester.pumpWidget(ecran(canEndTurn: false));
      await traverse(layout.sealCenter);
      expect(finsDeTour, 1);
    });
  }
}
```

  (le `Listener` est sous le HUD : un appui qu'aucun widget du HUD ne prend lui arrive ; le sceau, l'icône et les widgets `IgnorePointer` y sont départagés.) `flutter test test/widget/jetable_bascule_hud_test.dart` → `+3` ; puis **supprimer le fichier**.
- [ ] **Step 5 : vérifier.** `flutter test test/unit/hud_layout_test.dart test/unit/heros_draft_game_targeting_test.dart test/unit/flame_image_prefix_test.dart` → vert ; `git grep -n -w -e CombatSidePanels -e CombatBottomHud -e TurnControlPanel -e PlayerHealthBar -e intentsPanelMaxHeight -- lib test` → une seule ligne, le commentaire `tutorial_combat_overview_widget.dart:271` (« TurnControlPanel »), que la Task 10 réécrit avec l'illustration 1 ; le doc-commentaire de `GameConstants.handSideReserve` (`game_constants.dart:42-46` aujourd'hui, `:50` après l'import de la Task 1), qui nomme `combat_side_panels.dart`, part avec la constante à la Task 9 ; `git grep -n heros_draft_game -- lib/ui/widgets/hud/combat_tooltip_overlay.dart` → rien (D26) ; `git grep -n -w -e isMobile -e textScaleFactor -e hudHeight -e hudWidth -- lib/ui/screens/game_screen.dart` → rien ; `git grep -n -e "l10n.drawPile(" -e "l10n.discardPile(" -- lib` → rien ; `git status --short` → aucun `jetable_` ; `dart analyze` → `No issues found!` ; `flutter test` → **2153** (2155 − 3 + 1).
- [ ] **Step 6 : commit.** `git add` par chemin (les `git rm`, les trois `app_localizations*.dart`) ; `feat(bestiaire): l interface sans panneau, orbe sceau piles et barre du haut`.

### Task 9: La main au repos et remontée

Pas à risque : signatures et décisions (§5.11, A14, B109, B117, B119). La main lit les poses de la partie 1 ; un seul état, `HandFrame`, sert l'arbitre du survol et la zone qui retient la main (D19, S2).

**Files :**
- Create : `lib/game/systems/hand_frame.dart`
- Modify : `lib/game/systems/layout_system.dart:12-104` ; `lib/game/systems/card_animation_system.dart:10-48` ; `lib/game/heros_draft_game.dart` (`refreshHover`, la main remontée, `onTapDown`, `inspect`, `_closeInspection`, `handlePlayerTargeting`, `handleHeroTap`) ; `lib/game/systems/state_sync_system.dart` (`_applyCombatState`, la phase) ; `lib/game/components/widgets/card_interaction_handler.dart` (l'appui, `:81`) ; `lib/game/game_constants.dart:42-46`
- Modify (test) : `test/unit/hand_geometry_test.dart:10-63` (le groupe `handAngleStep`) et un test ; `test/unit/heros_draft_game_targeting_test.dart` (un test)

**Interfaces :**
- Consumes (partie 1) : `raisedHandPoses`, `restingHandPoses`, `hoveredHandPose`, `handRaises`, `handRetains`, `pickHoveredCard`, `handCancelY`, `restingHandScale` (`hand_geometry.dart`) ; `handHalfWidth`, `hudUnitFor` (`hud_layout.dart`) ; `handCardWidth`, `handCardHeight`, `handCardScaleFor` (Task 1).
- Produces — `hand_frame.dart` (pur, importe `hand_geometry.dart`) : `class HandFrame { final List<HandCardPose> raised; final List<HandCardPose> resting; final HandCardPose? hovered; final double cardWidth; final double cardHeight; factory HandFrame.of({required int count, required double screenWidth, required double screenHeight, required double fanHalfWidth, required double hoverLift, required double hoverScale, int? hoveredIndex, List<bool>? hoverable}); int? pick(double x, double y, {required bool raisedHand}); bool raises(double x, double y); bool retains(double x, double y); }` — `cardWidth` et `cardHeight` à l'échelle 1 de la main (`handCard* × handCardScaleFor(H)`), `hovered` la pose survolée de la carte `hoveredIndex` (`hoveredHandPose(raised[i], lift: hoverLift, scale: hoverScale)` ; le jeu passe `hoverLift: 60 * hudUnit`, `hoverScale: GameConstants.cardHoverScale` — le calcul n'importe pas `GameConstants`, qui tire Flame) ; `pick` lit les poses au repos main rangée, les poses remontées main remontée, avec l'hystérésis sur `hovered` (D3 de la partie 1).
- Produces — `HerosDraftGame` : `bool get handRaised` (vrai seulement au tour du joueur, sans fiche ouverte) ; `void raiseHand()` ; `void lowerHand()` (sans effet avec une carte focalisée ou glissée) ; `HandFrame handFrame()` (la lecture que `refreshHover` et `LayoutSystem` partagent).

**Ce que la tâche fait** : `LayoutSystem.layoutHand` pose chaque carte sur la pose que `handFrame()` lui donne — rangée, `restingHandPoses`, à `handCardScale × 0,5` ; remontée, `raisedHandPoses` ; survolée, `hoveredHandPose`, ×1,2, 60·u plus haut, droite ; focalisée, la pose remontée 60 plus haut, ×1,25, inclinée (aujourd'hui, `layout_system.dart:52-54`) — ; `originalPosition` et `originalAngle` sont la pose remontée ; la réserve des côtés est `2 × handHalfWidth × u` et `GameConstants.handSideReserve` part. `CardAnimationSystem.setHoveredCard` anime la carte quittée et la carte survolée vers leur pose en 0,1 s (le déplacement, l'angle et l'échelle) au lieu de les grossir sur place. **Le médaillon sous la main** (D25) : `refreshHover`, lu sur `handFrame()`, garde la règle de la Task 7 — un médaillon n'est désigné que si `pick` ne désigne aucune carte sous le pointeur. **Le déclencheur** (B109, B117, B119) : à la souris, `refreshHover` remonte la main quand `handFrame().raises(p)`, la range quand `!retains(p)` sans carte focalisée ni glissée ; au doigt, `CardInteractionHandler.onTapDown` sur une carte de la main rangée appelle `raiseHand()` et ne focalise rien ; `HerosDraftGame.onTapDown` (le décor), `handlePlayerTargeting`, `handleHeroTap` et `tapSignature` appellent `lowerHand()`. La main est rangée au tour ennemi (`_applyCombatState`, au changement de phase, relit `layoutHand`) et sous une fiche (`inspect` et `_closeInspection` relisent `layoutHand`). Le lâcher sous `handCancelY(H)` (`card_interaction_handler.dart:81`, au lieu de `0.68`) ramène la carte en main (A14).

**Trous confiés à cette tâche :** Review Focus 5 (part main) ; « un test du câblage commun de la main (l'arbitre et la zone qui retient la main construits depuis le même état) » (§4, S2) ; `hand_geometry_test` sur la zone d'annulation descendue (partie 1 : `handCancelY`) lue par le glisser.

- [ ] **Step 1 : les tests rouges.**
  - `hand_geometry_test.dart` : le groupe `handAngleStep` lit les entrées de la Task 9 — `availableWidth: 2 * handHalfWidth * hudUnitFor(height)`, `cardWidth: handCardWidth * handCardScaleFor(height)` — et ses attendus changent avec elles (calculés le 29/11) : 1280 × 720, dix cartes, écart 0,045004 (à `1e-6`), espacement moyen 48,27 ; 1920 × 1080, dix cartes, 0,045004 (« la même part de l'écran », au lieu du plafond) ; 800 × 600 et 400 × 600, dix cartes, 0,051106 (l'échelle de la main plafonnée à 0,85 ; au-dessus de la règle d'origine, 0,04) ; sept cartes en 1280 × 720 et 1024 × 768, 0,067506 (au-dessus de 0,4 / 7) ; cinq cartes ou moins, l'écart maximal. Neuf : `HandFrame : tout point que l arbitre designe, la meme lecture le retient` — pour `count` ∈ {1, 5, 10} et `hoveredIndex` ∈ {nul, 0 … count − 1}, `HandFrame.of(...)` en 1920 × 1080, sur la grille x = 0 à 1920 et y = 600 à 1080 au pas de 4 : `pick(x, y, raisedHand: true) != null` ou `raises(x, y)` implique `retains(x, y)` ; et `pick` rend ce que `pickHoveredCard` rend sur `raised` avec `currentPose: hovered` (le même état, D19).
  - `heros_draft_game_targeting_test.dart` : `sous une fiche ou au tour ennemi, la main reste au repos` — `raiseHand()` : `handRaised` vrai ; la fiche de `e1` ouverte : faux ; fermée : vrai ; `currentPhase = TurnPhase.enemy` : faux.
- [ ] **Step 2 : rougir, implémenter, vérifier.** `flutter test test/unit/hand_geometry_test.dart test/unit/heros_draft_game_targeting_test.dart` → vert ; `git grep -n -w handSideReserve -- lib test` → rien ; `git grep -n "0\.68" -- lib/game/components/widgets/card_interaction_handler.dart` → rien (le seul autre `0.68` de `lib/`, `level_up_curtain.dart:124`, est l'alpha d'un rideau) ; `git grep -l -w -e raisedHandPoses -e restingHandPoses -e hoveredHandPose -e handRetains -e handRaises -- lib` → `hand_geometry.dart` et `hand_frame.dart` ; `git grep -l -w handCancelY -- lib` → `hand_geometry.dart` et `card_interaction_handler.dart` ; `dart analyze` → `No issues found!` ; `flutter test` → **2155** (2153 + 2).
- [ ] **Step 3 : commit.** `git add` par chemin ; `feat(bestiaire): la main au repos a moitie sous l ecran, remontee au survol ou au toucher`.

### Task 10: Le tutoriel de la scène neuve

Pas à risque (§8, B123). Les textes sont ceux de §8, mot pour mot, en français puis en anglais ; chacun remplace le passage qu'il cite, le reste de l'étape inchangé. `StatusEffectsPanel` et `EnemyIntentsPanel` partent avec leur dernier lecteur (A16, §4.5).

**Files :**
- Modify : `lib/tutorial/tutorial_data.dart:39-42`, `:47-51` (`starterDeck`), `:116-134` (`combatOverview`), `:143-144`, `:155-157` (`cards`), `:170`, `:178` (`playCard`), `:253-255`, `:259-260`, `:263-265`, `:267-269`, `:274-275`, `:279-281` (`enemies`) ; `lib/tutorial/widgets/tutorial_combat_overview_widget.dart:211-…`, `:265-…` ; `tutorial_play_card_widget.dart:36` (doc), `:192-193`, `:324-…`, `:341-342`, `:416`, `:539-540`, `:760` (le commentaire « Mid Part: Hero card », réécrit avec l'illustration) ; `lib/ui/widgets/effect_style.dart:117-123` ; `tutorial_enemy_intents_widget.dart:8`, `:23`, `:129-130`, `:139` ; `tutorial_elements_widget.dart:9`, `:472` ; ARB et les trois `app_localizations*.dart`
- Delete : `lib/ui/widgets/hud/status_effects_panel.dart`, `lib/ui/widgets/hud/enemy_intents_panel.dart`
- Modify (test) : `test/unit/effect_icon_table_test.dart:73` — la ligne `expect(effectVisualsOrNull(empty, 'damage'), isNull);` part, le test reste (`effectVisualsOf` y garde ses deux attendus, `visuals.icon` et `visuals.color`)

**Ce que la tâche fait** — les quatre visuels, en Flutter, aux couleurs du jeu, sans composant Flame : **l'illustration 1** (`tutorial_combat_overview_widget.dart`) remplace ses panneaux et sa carte d'ennemi par un schéma de la scène, peint par un `CustomPainter` — cinq silhouettes en arc, le héros, la demi-main au bas, l'orbe à gauche et le sceau à droite aux places de `HudLayout` réduites au cadre de l'illustration ; **l'illustration 2** (`tutorial_play_card_widget.dart`) dessine le héros en silhouette sur le sol de la scène au lieu de la carte « HÉROS » (`:416`), sa zone de dépôt inchangée, et son message devient celui de §8 (`:341-342`) ; **l'illustration 3** (`tutorial_enemy_intents_widget.dart:139`) pose les pastilles (`IntentPipChip`, sur `IntentPips.of`) au-dessus d'un ennemi schématique au lieu d'`EnemyIntentsPanel`, sa légende sur `IntentKind` et `IntentPips` (`:78`) inchangée ; **le schéma des languettes** (`tutorial_elements_widget.dart:472`) remplace `StatusEffectsPanel` par des languettes de 36 × 46 (la mesure de §6.2, × l'échelle de l'illustration), l'émoji en haut, la valeur dessous, sur `StatusReadout.of`, les bonus à gauche, les altérations à droite. **Les trois textes d'illustration hors de §8** (D24), en dur comme aujourd'hui : `tutorial_play_card_widget.dart:192-193` devient « Cette carte doit être jouée sur vous-même ! Touchez votre Héros. » / "This card must be played on yourself! Tap your Hero." ; `:539-540`, « Étape 2 : glissez ou touchez '$armorName' sur votre Héros. » / "Step 2: drag or tap '$armorName' onto your Hero." ; la légende `tutorial_enemy_intents_widget.dart:129-130`, au-dessus du schéma neuf, « Leur intention s'affiche au-dessus de leur barre de PV : » / "Their intent shows above their HP bar:". ARB : partent `enemyIntentsTitle` et les dix-sept clés de `StatusEffectsPanel` (`noStatusActive`, `playerEffects`, `statusArmorRegen`, `statusChargeCharged`, `statusChargeOpen`, `statusChargePoints`, `statusChargeWeakenNext`, `statusChargeWeakenNow`, `statusHpRegen`, `statusLifesteal`, `statusManaRegen`, `statusMight`, `statusMightRegen`, `statusPoison`, `statusTurns`, `statusVulnerable`, `statusWeakness`), leurs `@` compris ; `flutter gen-l10n`. `effectVisualsOrNull` (`effect_style.dart:117-123`), que seul `StatusEffectsPanel` lisait dans `lib/` (`status_effects_panel.dart:75`, `:170`), part avec lui ; son attendu de `effect_icon_table_test.dart:73` aussi.

**Trous confiés à cette tâche :** « Les clés ARB retirées : absentes par leur nom des deux fichiers, `statusMight` compris, que la boucle des lecteurs ne voit pas » (§14) ; M23.

- [ ] **Step 1 : implémenter.** Les textes, les quatre visuels, les retraits ; avant de retirer une clé, `git grep -n -w "<clé>" -- lib ':!lib/l10n'` ne rend que le panneau qui part (pour `statusMight`, `git grep -n "l10n.statusMight\|\.statusMight(" -- lib ':!lib/l10n'`, l'énum `RuleTarget.statusMight` étant un autre membre, `stat_gains.dart:104`).
- [ ] **Step 2 : vérifier.** `flutter test test/tutorial test/unit/intent_pips_test.dart` → vert, compte inchangé ; `git grep -n -e StatusEffectsPanel -e EnemyIntentsPanel -e status_effects_panel -e enemy_intents_panel -e effectVisualsOrNull -e TurnControlPanel -- lib test` → rien ; `grep -n -E '"@?(enemyIntentsTitle|noStatusActive|playerEffects|statusArmorRegen|statusChargeCharged|statusChargeOpen|statusChargePoints|statusChargeWeakenNext|statusChargeWeakenNow|statusHpRegen|statusLifesteal|statusManaRegen|statusMight|statusMightRegen|statusPoison|statusTurns|statusVulnerable|statusWeakness)"' lib/l10n/app_fr.arb lib/l10n/app_en.arb` → rien ; `git grep -n "carte Héros\|Hero card\|ce même panneau\|en bas à droite\|bottom-right\|same panel\|panneau réel\|real panel" -- lib/tutorial` → rien (le doc-commentaire `tutorial_enemy_intents_widget.dart:23` et le commentaire `tutorial_combat_overview_widget.dart:164` compris, réécrits avec leur visuel) ; `dart analyze` → `No issues found!` ; `flutter test` → **2155**.
- [ ] **Step 3 : commit.** `git add` par chemin ; `feat(bestiaire): le tutoriel de la scene neuve, ses textes et ses quatre visuels`.

### Task 11: La documentation d'`art_src/` et de `CLAUDE.md`

Pas à risque (2.8, §14). Ce que le lot rend faux, et rien d'autre.

**Files :**
- Modify : `art_src/docs/workflow_creature.md:353`, `:512` ; `art_src/docs/workflow_fond.md` (en tête) ; `art_src/tools/README.md:56`, `:109` ; `CLAUDE.md` (l'arbre de « Data-Driven Content Workflow », la couche de données, la liste des documents plats)

**Ce que la tâche écrit** : `workflow_creature.md:353` et `:512` — le sprite s'exporte en deux commandes, `--calques Créature` vers `assets/data/enemies/<id>/sprite.png`, `--calques Ombre` vers `sprite_shadow.png`, `--taille` celle du canevas (un héros : `classes/<id>/combat.png` et `combat_shadow.png`) ; plus de 128 × 192 ni de « calques visibles aplatis » (A3, A21). `tools/README.md:56` — `export_jeu.py <source> <cible> [--calques NOM …] [--rogner] [--taille LxH]` et ses cibles : les sprites et leurs ombres, la marque d'un tier (`tier_marks/tier_<n>.png`, `--calques Écusson Gemmes --rogner`), le décor de combat (`locations/<lieu>/combat.png`, 640 × 360) ; `frames/` et `window_<n>.png` partent ; `:109`, la ligne de l'index, dit « les calques choisis ou visibles, rognés sur demande ». `workflow_fond.md`, une ligne en tête : les fonds de fenêtre ne sont plus lus par le jeu depuis `0.6.3` (B101), le document reste pour l'histoire de la chaîne. `CLAUDE.md` — l'arbre : la ligne des documents plats sans `tier_frames.json` ; la ligne `frames/` devient `tier_marks/tier_<n>.png  # the tier marks, one per tier: read from the asset manifest, no JSON` ; `locations/<id>/{combat.png}` « its combat backdrop, read from the asset manifest; any non-PNG file fails the load » ; `classes/<id>/{class.json, <id>.png, combat.png, combat_shadow.png, skills/<id>.json}` ; `enemies/<id>/{enemy.json, sprite.png, sprite_shadow.png}` ; la couche de données : `tier_frame_data.dart` devient `tier_mark_data.dart`, et la phrase « the enemy frames are PNGs whose sizes and windows `tier_frames.json`, a flat document, lists » devient « `tier_mark_data.dart` reads the tier marks from the asset manifest too » ; la ligne des documents plats de l'arbre (`CLAUDE.md:76-77`, « flat: single configuration documents, not catalogues ») n'en nomme plus que quatre. Aucun passage historique n'est réécrit : la ligne de `window_import.py` (`tools/README.md:73`) et le corps de `workflow_fond.md` restent.

- [ ] **Step 1 : écrire**, puis **vérifier**, sur les seules lignes réécrites et les motifs que le lot périme : `git grep -n -e tier_frames -e "frames/tier_" -e "window_<1-3>" -- CLAUDE.md` → rien ; `sed -n '353p;512p' art_src/docs/workflow_creature.md | grep -c -e "--taille 128x192" -e "calques visibles aplatis"` → `0` ; `sed -n '56p;109p' art_src/tools/README.md | grep -c -e "frames/tier_" -e "window_" -e "calques visibles aplatis"` → `0` ; `git diff --stat` → les quatre fichiers (`CLAUDE.md`, `workflow_creature.md`, `workflow_fond.md`, `tools/README.md`) ; aucun fichier de `lib/`, `test/`, `assets/`.
- [ ] **Step 2 : commit.** `git add` par chemin ; `docs(bestiaire): l export en deux calques, la marque, l arene, et CLAUDE.md`.

### Task 12: La vérification finale

**Files :** aucun, sauf correction d'un écart trouvé ici, par un commit de correction au nom de la tâche fautive.

- [ ] **Step 1 : les commandes.** `dart analyze` → `No issues found!` ; supprimer `build/unit_test_assets`, puis `flutter test` → `+2155: All tests passed!` ; `dart run tool/sync_assets.dart --check` → code 0.
- [ ] **Step 2 : les contrôles de la spec** (§14), base `82844357` :
  - aucune règle de combat : `git diff 82844357 -- lib/game/controllers lib/game/services` → rien ;
  - aucun modèle d'état : `git diff --name-only 82844357 -- lib/models` → seulement des fichiers de `lib/models/data/` et `lib/models/enemy_instance.dart` ;
  - aucun lecteur des pièces retirées : `git grep -n -e TierFrame -e tier_frames -e windowBackground -e creatureFitOf -e placeRow -e boardScaleFor -e enemyZoneRect -e unfoldsInward -e TargetOutline -e EnemyIntentsPanel -e CombatSidePanels -e CombatBottomHud -e TurnControlPanel -e PlayerHealthBar -e signatureBandPlacement -e inspectionShift -e handSideReserve -e ChargeHalo -e StatusEffectsPanel -e bandTop -e heroRowY -e enemyHealthBarTop -e setUnfolded -- lib test` → rien ; `git grep -n -w -e isMobile -e textScaleFactor -- lib/ui/screens/game_screen.dart` → rien ;
  - chaque symbole de la partie 1 a un lecteur hors de `test/` et de son fichier — depuis la racine, en Bash : `for s in SpriteMetrics EntityZone placeOnArc depthRanks BoardUnit statusIcons inspectionFactor handHalfWidth raisedHandPoses restingHandPoses TierMarkCatalog combatSprite combatShadow hoveredHandPose handRetains handRaises handCancelY HudLayout hudUnitFor boardTopGuard EnemyStackLayout HeroOrnamentLayout arcBandHalfWidth pipRects morePillRadius medallionRadius; do [ "$(git grep -l -w "$s" -- lib | wc -l)" -ge 2 ] || echo "$s"; done` → rien (la liste de la Task 6 de la partie 1, `pipGap` lu par `pipRects` dans son propre fichier remplacé par `pipRects`, que la crête lit — D21) ;
  - chaque symbole neuf d'une tâche lu par une autre a son lecteur : la même boucle sur `SilhouetteFx FrostVeil FrostShards silhouetteLayers silhouetteRadius HealthTrail CombatHealthBar EnemyCrest HeroCrest StatusDrawer stackFor heroStackAboveCrown creatureSprites metricsOf enemyAt EntityInspection IntentTooltipRequest SignatureDetailRequest CardTooltipAnchor HudText HudCentered CombatHud HandFrame handCardScaleFor cardTooltipFrame` → rien (les symboles publics que seul leur fichier lit, pour un test — `restingCardHeight`, `intentTooltipFitsAbove` —, hors de la boucle) ;
  - chaque clé de `app_en.arb` a un lecteur : `for k in $(grep -o -E '^  "[a-zA-Z0-9_]+"' lib/l10n/app_en.arb | tr -d ' "'); do git grep -q -E "\.$k([^A-Za-z0-9_]|$)" -- lib ':!lib/l10n' || echo "$k"; done` → les neuf clés de `82844357`, `pause nextAction goldCount enemyIntents cardDescStatusPoison cardDescStatusWeakness cardDescStatusVulnerable deckMergeConfirm rarityLevel`, ni plus ni moins ;
  - les clés retirées sont absentes par leur nom : `grep -n -E '"@?(drawPile|discardPile|sheetHp|enemyIntentsTitle|noStatusActive|playerEffects|statusArmorRegen|statusChargeCharged|statusChargeOpen|statusChargePoints|statusChargeWeakenNext|statusChargeWeakenNow|statusHpRegen|statusLifesteal|statusManaRegen|statusMight|statusMightRegen|statusPoison|statusTurns|statusVulnerable|statusWeakness|tabTurns|tabChargeBonus|tabChargeWeakenNext|tabChargeWeakenNow)"' lib/l10n/app_fr.arb lib/l10n/app_en.arb` → rien ;
  - aucun test d'écran neuf : `git diff 82844357 -- test | grep -c '^+.*testWidgets(' || true` → `0` ; aucun test jetable : `git ls-files --others --exclude-standard -- test | grep jetable` → rien ;
  - `git diff 82844357 -- assets/data/patch_notes.json site` → rien ; `git diff 82844357 -- pubspec.yaml` → les lignes `assets:` de `tier_marks/` (ajoutée) et `frames/` (retirée), `version:` intact ;
  - `git status --short` → rien que `docs/.obsidian/workspace.json` ; aucun `generated_plugin*` ni `GeneratedPluginRegistrant.swift` modifié.
- [ ] **Step 3 : le jeu lancé**, une fumée, jugée nécessaire : aucun test ne peint le plateau sur un vrai moteur de rendu, et les filtres d'image d'A24 ne se voient que là. Par le skill `run` — le build web de debug (`flutter build web --debug`), servi en local et piloté dans Edge sans tête par le protocole de débogage, la méthode que la mémoire du projet tient pour cette machine (Smart App Control y bloque parfois l'exécutable Windows) : l'accueil s'affiche, puis une run de debug (onglet Run, acte 1) ouvre un combat en 1920 × 1080 ; une capture du combat montre l'arène, les ennemis en arc, leurs piles, le héros, l'orbe, le sceau, la main au repos ; la console ne porte aucune exception. Ce n'est pas un test du propriétaire : il teste la vague entière par M1 à M35.
- [ ] **Step 4 : rendre** le total de tests (2155), la sortie de chaque contrôle des Steps 1 et 2, la capture du Step 3 et son chemin.

---

## Questions nées en écrivant

**Classe T** — tranchées, consignées en D1 à D24 (« Décisions du plan »). D23 et D24, signalées P par le rédacteur, sont reclassées T par l'orchestrateur (filtre 1) : leur réponse est dans une décision acquise. D21 : *filtre 5* — la boucle des lecteurs de la partie 1 reçoit `pipRects` au lieu de `pipGap`, que seule `pipRects` lit, dans son propre fichier ; la crête lit `pipRects`.

**Classe P** — aucune.

**Classe D** — aucune.
