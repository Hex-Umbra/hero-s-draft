# Vague 3 bis — `0.6.3` — la mise en scène : le plateau sans fond ni cadre

> Fiche de vague du [chantier du bestiaire](README.md). Les décisions citées sont celles du [cadrage](../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md), §1, et d'abord B94 à B117 (§1.10). Écrite le 28/11, après l'« ok » du propriétaire sur ces décisions. C'est **la seconde partie de la vague 3** (B99) : même branche, même version, après le test de la [première partie](vague_3_socle.md). Sa matière est l'[étude du plateau sans fond ni cadre](../../possible_upgrades/27-11-2026_plateau_sans_cadre/27-11-2026_etude_plateau_sans_cadre_Opus5.md), ses trois rapports — dont le [rapport du code](../../possible_upgrades/27-11-2026_plateau_sans_cadre/rapports/rapport_code.md), qui en donne les huit points et l'ordre de travail — et les maquettes de sa [présentation](../../possible_upgrades/27-11-2026_plateau_sans_cadre/27-11-2026_ennemis_sans_fond_ni_cadre_Opus5.html). Les chemins et les lignes de code sont **à revérifier, pas à croire** : ils datent du 28/11, sur la branche de la vague 3 à `a65a2cdc`.

**Poids** : lourd — une spec, et un ou deux plans : le rapport du code propose un premier plan sans effet visible (les fonctions pures et la donnée), puis un second qui bascule l'écran d'un coup. Il estime le travail à 10 à 14 jours de développement, et compte environ 80 à 90 tests de géométrie à réécrire ou à supprimer, sur les quelque 2 050 de la `0.6.2` (son §0) ; la logique d'état (la fiche, le ciblage, le survol, la lecture des statuts) survit. Aucun mécanisme de combat, aucun ennemi neuf.

## Ce qu'elle livre

- **Les ennemis sur le décor** (B101) : plus de fond de fenêtre ni de cadre de tier. Le décor par lieu et sa couture restent ; le décor de la forêt devient l'arène des pins (B116).
- **L'arc** (B104) : le moteur place lui-même un à six ennemis autour du héros, d'après la largeur réelle de chaque sprite ; l'arc se resserre, puis les range côte à côte, puis les réduit à l'affichage s'ils ne tiennent pas.
- **L'échelle** (B105) : la créature à ×1 en 1080p, et ailleurs à la hauteur de l'écran, lissée.
- **La barre de PV** (B102) au-dessus du pixel opaque le plus haut, entourée de l'écusson et des gemmes du tier ; l'intention au-dessus (B108).
- **Les statuts d'un ennemi** (B103) : trois icônes entre la barre et la tête, les altérations d'abord, puis « +N », le reste au survol.
- **Le contour de ciblage sur la silhouette** (B107).
- **La fiche de l'ennemi** qui l'agrandit sur place (B106), et **la fiche du héros**, symétrique (B113).
- **L'interface du combat sans panneau** (B108) : les médaillons des signatures, l'orbe du mana, la barre et les languettes du héros, le sceau de fin de tour, les piles dans les coins ; **la main au repos à 50 %**, qui remonte au survol, ou au doigt quand le joueur touche une de ses cartes (B117), et le héros et l'arc descendus de 140 pixels (B109).
- **Les sprites de la mise en scène** (B100, B114, B115) : le Slime, le Gobelin, le Squelette et l'Orc, tous neufs ; **les trois héros**, neufs eux aussi, par la même recette.
- **Le retrait de ce que la vague 2 a construit et qui ne sert plus** : les fonds de fenêtre, les cadres en tant que cadres, le recadrage des peintures, les languettes des ennemis — pas de code mort (`CLAUDE.md`).

## Prérequis — avant l'ouverture

1. ✅ **Le test de la première partie par le propriétaire** (B99, première condition de l'option D) : fait le 28/11, ses 24 tests validés ; l'invariant « le jeu est identique à la `0.6.2` » se vérifie sur une base que rien d'autre ne touche.
2. ✅ **Les sprites, tous validés dans l'arc** (B97, B100), sur la grille fine ×1 (B94) :
   - ✅ le Slime et le Gobelin, validés le 27/11 ;
   - ✅ le Squelette, refait entièrement neuf par `/workflow-creature` et validé dans l'arc le 29/11, à 270 pixels ([son brief](../../../art_src/sprites/squelette/tier_2/squelette_brief.md)) ; son export dans `assets/data/enemies/squelette/` reste à faire, avec la vague ;
   - ✅ l'Orc, un sprite neuf par `/workflow-creature` (B114), sans détourage de sa peinture, validé dans l'arc le 29/11, tel quel, à 290 pixels ([son brief](../../../art_src/sprites/orc/tier_3/orc_brief.md)) ; ses yeux, que la grille a fait virer au brun-orange, sont à remettre au rouge à la main ; son export dans `assets/data/enemies/orc/` reste à faire, avec la vague.
3. ✅ **Les trois héros neufs** (B115) : le Paladin, le Mage et le Berserker, des sprites par `/workflow-creature` sur la recette des ennemis, validés dans l'arc :
   - ✅ le Paladin, un croisé en plaques, cotte blanche à croix rouge, validé dans l'arc le 29/11, tel quel, à 330 pixels de haut, au gabarit `heros` (H8 × L5) ([son brief](../../../art_src/sprites/heros/paladin/paladin_brief.md)) ; refusé d'abord à 268 pixels, la hauteur du héros des maquettes, parce qu'il y paraissait plus petit que l'Orc. Le jeu doit donc le poser à 330 pixels, à un pixel d'écran par pixel d'art (point 9) ;
   - ✅ le Mage, un personnage féminin, une mage de combat en violet profond et noir, le bâton à flamme violette, validée dans l'arc le 29/11, telle quelle, à 330 pixels de haut, au gabarit `heros` ([son brief](../../../art_src/sprites/heros/mage/mage_brief.md)) ;
   - ✅ le Berserker, un colosse du Nord torse nu sous un mantelet de fourrure, la barbe rousse, deux haches, validé dans l'arc le 29/11, tel quel, à 330 pixels de haut, au gabarit `heros` ([son brief](../../../art_src/sprites/heros/berserker/berserker_brief.md)).

   Les détourages de maquette (`docs/possible_upgrades/27-11-2026_plateau_sans_cadre/maquettes/`) ne servent plus qu'au contrôle dans l'arc, jusqu'à leur arrivée.
4. ✅ **Le décor de combat de forêt refait sur le gabarit de perspective** (B111, B112, B116) : l'horizon à y = 60 sur la grille du décor, le sol libre et plat dans la zone des pieds et à la place du héros. Le gabarit est un outil des plans de décor depuis le 28/11 (`art_src/tools/decor_gabarit.py`, [workflow des décors](../../../art_src/docs/workflow_decor.md)). **Le décor du jeu est l'arène des pins** (B116), retenue par le propriétaire le 28/11 ([son brief](../../../art_src/decors/forest/arene/forest_arene_brief.md), `forest_arene_pins_detail.aseprite`, graine 793668) ; son export dans `assets/data/locations/forest/combat.png` reste à faire, avec la vague. Le décor au sentier en S (`art_src/decors/forest/combat/`), retenu le même jour avant les arènes, n'entre pas dans le jeu ; l'automne et les champignons attendent les lieux. La forêt est le seul lieu du jeu (B74) ; le cimetière et le donjon, refaits eux aussi, ne sont pas un prérequis de la vague.
5. ✅ **L'art réuni sur une branche que la vague peut lire** : `art/sprites-tier-1` a reçu `main` le 28/11 (le conflit attendu, dans `art_src/docs/workflow_creature.md`, résolu), puis a été fusionnée dans la branche de la vague le 28/11 et de nouveau le 29/11, avec le Squelette, l'Orc, le Paladin, la Mage puis le Berserker : le propriétaire a choisi la fusion. Chaque sprite livré ensuite sur la branche de l'art y arrive par une nouvelle fusion.
6. ✅ **Les réponses du propriétaire** : toutes données, B94 à B117, puis B118 à B127 sur la spec (§1.11). Seule la copie de sauvegarde du LoRA reste à ranger (B98), sans retenir la vague.

## Porte d'entrée

Il n'y a pas de fusion à constater : la branche existe, et c'est une reprise (README §0). La porte vérifie le prérequis 1 — le test de la première partie, dit par le propriétaire —, puis les prérequis 2 à 6. La première partie reste telle qu'elle a été livrée : son compte rendu et ses tests manuels sont son histoire.

## Fichiers

`p05-mise-en-scene` pour la spec et le ou les plans ; `bestiaire-vague-3bis` pour le compte rendu et les tests manuels.

## À lire

- **Les décisions** : le cadrage §1.10, puis chaque décision qu'elle amende, sous sa forme en vigueur ; l'étude, §3 (le HUD), §4 (l'art) et §8 (les questions et les réponses) ; le rapport du code en entier.
- **L'ennemi à l'écran** : `lib/game/components/entities/enemy_card.dart`, `combat_entity.dart`, `health_bar.dart`, `status_tabs.dart` ; `lib/game/systems/creature_fit.dart`, `window_background.dart`, `enemy_row.dart`, `board_scale.dart`, `armor_veil.dart`, `entity_hover.dart` ; `lib/models/data/tier_frame_data.dart`, `location_data.dart`.
- **Le héros** : `lib/game/components/entities/hero_card.dart`.
- **Le placement et la main** : `lib/game/systems/layout_system.dart`, `hand_geometry.dart` ; `lib/game/game_constants.dart` (dont `enemyRowTopClearance`, B93) ; `lib/game/heros_draft_game.dart`.
- **Le HUD Flutter** : `lib/ui/widgets/hud/` — `combat_bottom_hud.dart`, `combat_side_panels.dart`, `combat_top_bar.dart`, `enemy_intents_panel.dart`, `intent_pips.dart`, `enemy_sheet_panel.dart`, `enemy_sheet_view.dart`, `status_effects_panel.dart`, `signature_bar.dart`, `mana_indicator.dart`, `player_health_bar.dart`, `turn_control_panel.dart`, `combat_tooltip_overlay.dart`.
- **Le tutoriel** : `lib/tutorial/widgets/`, qui montre aujourd'hui le panneau des intentions et la fiche (B37).
- **L'art** : `art_src/docs/workflow_creature.md` (la grille fine, B94 à B96), `art_src/tools/README.md`, `art_src/cadres/` (l'écusson et les gemmes de chaque tier).
- **La doc** : la fiche de la [vague 2](vague_2_visuel.md) et son ADR, ADR-121 (l'interface des ennemis) ; les fiches `_patterns` du rendu des entités et du HUD.

## La spec doit fixer

1. **Les métriques d'un sprite**, lues sur son alpha : sa boîte, son sol (12 pixels au-dessus du bas du canevas, B94), son pixel opaque le plus haut ; le masque qui prend l'appui et le survol ; **l'ombre**, dans son calque à part (B94) — si elle passe dans l'asset du jeu, et comment le contour et le masque l'excluent. Ce sont des fonctions pures. **Les accesseurs qui remplacent le gabarit** : le sommet, le centre du corps et le sol, auxquels se rebranchent tout ce qui s'ancrait à la carte — les textes flottants, les particules, la boule et l'éclair du Feu, l'entaille du coup, le point que visent les cartes lancées ; le rapport du code en compte une dizaine de sites (point 6.6).
2. **Le placement sur l'arc** (B104), en fonction pure : de un à six ennemis, les places à 32° ou à 128 / (n − 1), le resserrement degré par degré, le rangement côte à côte, la réduction à l'affichage ; l'ordre de dessin par profondeur. **La demi-place du Rat (vague 4) et la meute (vague 5) doivent pouvoir s'y poser sans le reprendre** : un rat se place par sa largeur, comme ses voisins.
3. **L'échelle** (B105) : ce qui remplace le palier de B90 et B91 ; le filtrage, net en 1080p et en 4K, lissé à ×1,33 ; **l'échelle des ornements** — la barre, l'écusson et les gemmes, les icônes de statut, les textes —, que B105 ne fixe pas et que le rapport du code propose de garder distincte de celle de la créature ; ce que deviennent B85 (sous le 1080p), B86 et B88, qui ne changent pas.
4. **La barre** (B102) : sa place au-dessus du haut du sprite, l'écusson et les gemmes du tier exportés depuis `art_src/cadres/`, le voile d'armure (B15, B16), l'intention au-dessus ; ce que devient la contrainte de B93. **Qui dessine l'intention** : ses pastilles sont aujourd'hui des widgets Flutter (`intent_pips.dart`, dans le panneau qui disparaît) ; posées au-dessus d'un ennemi, elles deviennent un composant Flame ou une couche Flutter qui suit sa place, sans mêler les couches (`CLAUDE.md`) ; et ce que devient l'infobulle de chaque intention (B10).
5. **Les statuts** (B103) : les trois icônes, leur ordre, la pastille « +N », ce qui s'ouvre au survol, le toucher qui ouvre la fiche ; les charges sous leur seuil (« 2/3 », B14) et l'ennemi gelé (B33), relus sur ces icônes.
6. **Les deux fiches** (B106, B113) : les conditions du toucher et du clic (B13, B35), l'agrandissement ×2 ramené à la hauteur libre, l'ancrage aux pieds, le voile, la place du panneau, son contenu ; ce qui la ferme ; ce qu'elle devient si l'ennemi meurt ou si le tour change. Le panneau des effets du héros disparaît (B38, amendée).
7. **Le ciblage et les effets sur la silhouette** (B107) : le contour cyan ou ambre et son halo, l'appui sur le masque élargi ; **un seul peintre de silhouette** pour tout ce qui se dessine aujourd'hui sur la fenêtre ou la carte : la gangue de gel (`FrostShell`), le halo de la Foudre chargée (`ChargeHalo`), le flash d'un coup sur l'armure, la surbrillance du héros ciblé par lui-même (rapport du code, point 7).
8. **L'interface** (B108, B109) : la place de chaque élément du HUD en 1080p et sa règle sur les autres écrans ; le retrait du panneau des intentions et de celui des effets ; la main au repos, au survol de la souris et au toucher d'une carte (B117) — et ce qui la fait redescendre ; le héros et l'arc descendus de 140 pixels ; ce que l'interface Flutter couvre encore de l'arc.
9. **Le héros** (B115) : le sprite neuf de chaque classe, à un pixel d'écran par pixel d'art comme les ennemis, sa place et ses pieds sur le sol ; ses languettes contre ses flancs. **Le sprite de combat est une donnée neuve, à côté de `classCard`** : l'illustration de classe reste celle des écrans de sélection et de stats et de l'éditeur ; le champ neuf passe par `class.json`, `HeroData`, le préchargement et le descripteur de l'éditeur de contenu (rapport du code, point 4).
10. **La donnée et les assets** : le retrait des fonds de fenêtre et des cadres (B101) et de leur donnée ; les sprites neufs des ennemis à la place de leurs peintures, et ceux des héros à côté de leur illustration de classe (point 9) ; l'arène des pins à la place du décor de forêt (B116) ; l'export d'un `.aseprite` vers l'asset du jeu ; `enemy.json` sans point d'ancrage (B102).
11. **Le tutoriel** : ce qu'il montre et qui change, maintenant qu'il n'y a plus de panneau des intentions.
12. **Les tests** — les calculs, les données et les contrôleurs seulement (ADR-113) : les métriques, le placement, l'échelle. Tout ce qui se voit va au fichier de tests manuels.

## Pièges relevés à l'étude du 27/11

Lus dans le code et sur les maquettes, sans exécution : à revérifier.

- **Toute la géométrie d'un ennemi change de repère** : la barre, les statuts, le survol, la fiche, le ciblage et les halos se déduisent aujourd'hui d'une carte. La vague 2 les a écrits en fonctions pures, ce qui rend la réécriture localisée ; elle reste étendue.
- **Le HUD est peint par Flutter, par-dessus Flame, et il prend l'appui** : sur la disposition d'aujourd'hui, les ennemis des bords tombaient sous des widgets. Le mélange retenu (B108) les en sort, sur les maquettes ; à revérifier sur le jeu lancé, à six ennemis.
- **Les créatures hautes au centre de l'arc** : au centre, une créature ne dépasse pas environ 298 pixels de haut sans toucher la barre du haut. La réduction à l'affichage règle le cas ; la Faucheuse, la plus haute, n'est pas de cette vague.
- **Le héros plus grand que sur les maquettes** : elles le posaient à 268 pixels, il est validé à 330 (prérequis 3). Ses pieds restant en y = 940 (B109), sa tête monte à 610 : la place entre la main au repos, la barre et les languettes du héros, et l'ennemi du centre de l'arc est à recontrôler sur ces mesures, pas sur celles des maquettes.
- **Le code mort de la vague 2** : les fonds de fenêtre, les cadres, le recadrage des peintures (`creature_fit.dart`) et les languettes des ennemis (`status_tabs.dart`) partent avec cette vague, sans rester derrière un interrupteur.

## À arbitrer

Les questions P ont leur réponse dans B94 à B127 et dans les maquettes. Sont de classe T, laissés à l'orchestrateur (étude, §8.4) : l'appui sur un masque élargi, l'ordre de dessin par profondeur, les sursauts et la mort depuis les pieds, les fonctions pures d'abord dans un premier plan sans effet visible, pas d'interrupteur. Une mesure que les maquettes ne donnent pas, et qui suit leur échelle, est de classe T. Une question P neuve s'écrit et se signale, sans se trancher.

## Ne pas absorber

La demi-place et les six ennemis du tier 1 (vague 4), la meute (vague 5) : le placement les prévoit, il ne les construit pas. Aucun ennemi neuf, ni le Kobold ni la Faucheuse ; aucun mécanisme de combat ; aucune reprise du langage des intentions (la première partie). Le cimetière et le donjon dans le jeu (les lieux, après `0.7.0`) ; le décor du repos et des autres écrans (B76) ; une règle pour les créatures sombres, qui attend la première ; le cadre des boss ; aucun équilibrage.

## Tâche à risque

**Le placement et les deux fiches** : l'arc, l'agrandissement sur place et l'appui au masque changent tout ce qui se touche sur le plateau. Et **l'interface Flutter**, qui bascule d'un coup.

## Pour `memory-bank-sync`

Un ADR pour la mise en scène, qui remplace la part du compositing et du placement de l'ADR de la vague 2 ; les fiches `_patterns` du rendu des entités et du HUD que le diff périme ; dans `docs/ROADMAP.md`, la ligne P-05, et la ligne P-08 (le cadre en PNG par tier), dont le cadre ne s'affiche plus.

## Ce que le joueur voit

Les ennemis posés sur le décor, en arc autour du héros, chacun avec la marque de son tier sur sa barre et ses statuts au-dessus de la tête ; une interface sans panneau, dont la main se range au bas de l'écran et remonte quand la souris la survole ou qu'un doigt touche une de ses cartes ; un ennemi qui grandit quand on ouvre sa fiche, et une fiche pour le héros.
