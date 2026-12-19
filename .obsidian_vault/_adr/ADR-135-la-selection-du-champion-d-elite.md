---
description: The elite champion selection on screen (P-05 wave 7, part 2) — the engine already chose the champion and wrote its share and mark in the combat state (ADR-134); the only new rule is in the composition, the champion swapped to the middle of the entrants (index ⌊n/2⌋, B11), because explosion neighbours are read in state order; everything else is display only — a pure module, lib/game/systems/champion_reveal.dart (ChampionReveal.applies, plan, drawStartIndex, startOrder, escortView; ChampionRevealPlan with markAt, swapProgress, growProgress, scaleAt), and a Flame Effect, ChampionRevealEffect, that plays the roulette of the golden mark over the entrants, the swap from a displayed start place X drawn uniformly, the growth to ×1.15 and the escort values (the same instance read at m / 2.5) until the growth; timings and size in the champion.reveal block of encounters.json; a guard, championRevealGuardProvider, a Notifier<bool> of its own outside the combat state, raised by initializeCombat when the opening calls for the selection and lowered by the Flame sequence at every exit (end, abort, removal); a single point "the player can act", canPlayerAct (lib/game/systems/player_agency.dart), read by the screen and by the game — hand, targeting, end turn, sheet and hover tooltip are closed while it is false; a lone elite gets the crown without roulette; a dead champion is not replaced; the boss has no selection; completes ADR-134 and ADR-131
---

# ADR-135 — La Sélection du Champion d'Élite

### Statut

✅ Accepté — 2026-12-08 (P-05, le bestiaire ; décisions du propriétaire **B206, B207** au
[cadrage](../../docs/possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md), §1.21, et **B222 à
B224**, §1.22, tranchées le 08/12 sur maquettes ; avec B171 acquise ; séquence : la
[vidéo de la sélection](../../docs/presentations/2026-12-06_selection_champion_elite/)). **Vague 7 du
[chantier du bestiaire](../../docs/chantiers/chantier_bestiaire/README.md), la difficulté, livrée sur la branche
`feat/v0.6.7-difficulte` le 2026-12-08 ; fusionnée dans `main` le 2026-12-09 avec la partie 1 par la PR #77 (`0654c655`), taguée `v0.6.7` — close, constatée le 2026-12-09.** Partie 2 de la vague : décisions B1 à B19 du
[fichier de lot](../../docs/chantiers/chantier_bestiaire/spec/vague_7_difficulte_lourd_spec.md), §2.3 ;
[compte rendu](../../docs/superpowers/reports/2026-12-08-bestiaire-vague-7-compte-rendu.md), §2.3 (S17 à
S27). Leurs motifs ne se recopient pas ici. Livré avec [ADR-134](ADR-134-le-moteur-de-la-difficulte.md),
qui choisit le champion.

**Complète [ADR-134](ADR-134-le-moteur-de-la-difficulte.md)** (la place du champion dans l'état) **et
[ADR-131](ADR-131-les-phases-d-un-ennemi.md)** (les métriques grandies suivent le chemin du sprite de
phase). L'un et l'autre ne changent que de Statut.

**Complété le 2026-12-19 par [ADR-143](ADR-143-la-difficulte-par-niveau.md)** (vague 1 du chantier des biomes, livrée sur la branche `feat/v0.7.1-moteur-des-biomes`, en attente du test, de la PR, de la fusion et du tag du propriétaire) : avant le sacre, la vue d'escorte ôte le poids du champion et garde sa promotion.

### Contexte

B207 veut que le joueur voie le champion choisi sous ses yeux : la couronne et l'aura passent d'un
ennemi à l'autre, ralentissent, s'arrêtent ; il rejoint le milieu et grandit. Deux exigences de la
tâche à risque : la séquence ne doit ni bloquer la boucle de jeu, ni laisser le joueur agir avant que
le champion soit montré, ni changer l'intention annoncée (B171). Et l'invariant de la vague : **la
partie 2 n'écrit que l'affichage** — le moteur a déjà choisi, et un combat sans écran (tests, debug)
doit jouer pareil.

### Décision

1. **La place au milieu, dans l'état** (B4, B11 ; B207). À la composition, le champion échange sa place
   avec l'entrant d'indice ⌊n/2⌋ ; le reste de l'ordre et la réserve ne bougent pas. Seule règle de la
   partie 2 qui touche l'état, parce que les voisins d'une explosion se lisent dans l'ordre de l'état
   (`charge_rules.dart`) : un échange seulement affiché mentirait sur eux. Après l'ouverture, le
   champion suit l'arc comme tout ennemi (B19) ; mort, il n'est pas remplacé (B8).

2. **Un module pur** (`lib/game/systems/champion_reveal.dart`). `ChampionReveal.applies` (une élite qui
   a un champion sur le plateau ; jamais le boss, seul — B9) ; `plan` rend un `ChampionRevealPlan` —
   les sauts, l'arrêt, l'échange, la croissance, l'instant où la main revient — et ses lectures
   `markAt`, `swapProgress`, `growProgress`, `scaleAt` (qui porte l'adoucissement, S26) ;
   `drawStartIndex` tire la place affichée X, uniforme (B12 : la loi vue est celle du moteur, B217,
   l'état ne garde aucun indice) ; `startOrder` rend l'ordre affiché au départ, le champion en X et
   l'ennemi de X au milieu ; `escortView` donne ses valeurs d'escorte (point 4).

3. **Le déroulé, en donnée** (B6, B16 ; B223, B224). Au bloc `champion.reveal` de `encounters.json`,
   lu par l'écran seul : départ 0,8 s, neuf sauts de 0,14 à 0,5 s, 0,58 s après l'arrêt, l'échange
   1,0 s, la croissance 0,7 s jusqu'à ×1,15, la main 0,5 s après — les temps de la vidéo. Un pas qui
   ne se joue pas se retire et le déroulé raccourcit : **seul**, la couronne se pose sans roulette
   (B224) ; **déjà au milieu**, pas d'échange.

4. **Ce qui se voit** (B3, B5, B10, B13, B14, B17, B18 ; B222). La marque entière — barre de PV cerclée
   d'or, couronne 👑 à sa gauche, aura dorée au sol (`ChampionAura`, une ellipse dessinée, aucun art
   neuf) — visite les entrants de gauche à droite, en boucle, et tombe sur X. Jusqu'à la croissance,
   l'affichage lit **la même instance à m / 2,5** — le m exact d'un ennemi d'escorte du même tier —
   pour ses PV, sa Puissance et ses pastilles, sans l'écrire ; la croissance mène aux vraies valeurs.
   Le ×1,15 grandit la créature et son emprise sur l'arc ; barre, couronne et statuts gardent leur
   taille et suivent la couronne ; les métriques passent par le chemin du sprite de phase.

5. **Une séquence Flame, jamais bloquante** (B2). `ChampionRevealEffect`
   (`lib/game/components/visual_effects/champion_reveal_effect.dart`), un `Effect`, joué par
   `HerosDraftGame.beginChampionReveal`, que `StateSyncSystem` appelle quand le champion naît avec les
   autres entrants ; son départ est posé avant la première image. Les intentions sont tirées avant, à
   la composition : la séquence n'en change aucune (B171).

6. **La garde, hors de l'état du combat** (B2, B15 ; S22). `championRevealGuardProvider`
   (`lib/game/controllers/champion_reveal_guard_controller.dart`), un `Notifier<bool>` à lui :
   **`initializeCombat` la baisse puis la lève**, l'état écrit, quand `ChampionReveal.applies` le dit —
   aucune image entre l'ouverture et le premier geste ne laisse agir ; **la séquence Flame la baisse à
   chacune de ses sorties**, une fois (`onChampionRevealEnd`) : la fin du déroulé, l'arrêt (`abort`,
   combat fini ou champion parti) et le retrait du composant. Sans règles, la main revient aussitôt :
   jamais une garde levée sans sélection. Au démontage de l'écran, elle peut rester levée jusqu'à
   l'ouverture suivante, qui la baisse — sans effet, seul `GameScreen` la lit (S25). `GameScreen` en
   tient un miroir dans le jeu (`HerosDraftGame.revealGuarded`), parti de la valeur du provider (S26).

7. **Un seul point « le joueur peut agir »** (B15). `canPlayerAct`
   (`lib/game/systems/player_agency.dart`) : tour du joueur, combat en cours, garde baissée. L'écran le
   lit sur l'état du combat (`isPlayerActionable`, la fin du tour, les signatures), le jeu sur sa phase
   (`HerosDraftGame.playerCanAct`) : la main, la visée, le glisser et le focus d'une carte, la fiche et
   l'infobulle de survol se ferment pendant la sélection — qui montreraient les vraies valeurs.
   **Visible** (S23, S24) : le glisser d'une carte est aussi refusé au tour ennemi ; après une victoire,
   le sceau de fin de tour n'est plus touchable.

### Preuves dans le code

| Décision | Fichier |
|:---|:---|
| 1 | `lib/game/systems/encounter_system.dart` (`compose`), `lib/models/enemy_instance.dart` (`isChampion`) |
| 2, 3 | `lib/game/systems/champion_reveal.dart`, `assets/data/encounters.json` (`champion.reveal`), `lib/models/data/encounter_rules_data.dart` (`ChampionRevealRules`) |
| 4, 5 | `lib/game/components/visual_effects/champion_reveal_effect.dart`, `champion_aura.dart`, `lib/game/components/entities/enemy_card.dart`, `enemy_crest.dart`, `lib/game/heros_draft_game.dart` (`beginChampionReveal`, `endChampionReveal`, `enemySwap`), `lib/game/systems/state_sync_system.dart`, `arc_layout.dart`, `layout_system.dart`, `ornament_layout.dart` |
| 6, 7 | `lib/game/controllers/champion_reveal_guard_controller.dart`, `lib/game/controllers/combat_controller.dart` (`initializeCombat`), `lib/game/systems/player_agency.dart`, `lib/ui/screens/game_screen.dart`, `lib/game/components/widgets/card_interaction_handler.dart` |

Tests : `test/unit/champion_reveal_test.dart` (le déroulé, chaque pas retiré, l'ordre de départ, la vue
d'escorte, B217 — « chacun peut l'être », S21) ; `champion_reveal_guard_test.dart` (la garde levée par
l'ouverture, `canPlayerAct`, B171) ; `champion_reveal_exit_test.dart` (chaque sortie rend la main une
fois, sur un `HerosDraftGame` monté sans rendu — un test de logique, non d'écran, S26) ;
`arc_layout_test.dart`, `ornament_layout_test.dart` (la taille grandie, la pile) ;
`heros_draft_game_targeting_test.dart`. Le filet sans diff, hors de l'ordre des ennemis d'élite que B11
change (S19). **2661 tests** (2615 à l'ouverture de la partie), `dart analyze` propre — vérifié le
2026-12-08 sur la branche à `48a74855`.

### Conséquences

- **Un combat sans écran joue comme avec** : l'état porte le champion au milieu, sa part et sa marque ;
  la séquence ne fait que montrer.
- **Décision absente** (S20) : la vue d'escorte d'un `boss_` champion n'est pas traitée — aucun `boss_`
  n'est dans les données et le boss n'a pas de champion.
- **Gardés tels quels** (S27) : les imports croisés de `combat_controller` et du contrôleur de la garde
  (`ref.read` à l'appel, sans cycle de providers) ; `_ended` dans l'effet, doublé par le contrôle
  `identical` du jeu — le test garde les deux ensemble.
- **Non testé par la suite** (ADR-113) : le rythme de la roulette, l'échange, la croissance et les
  marques à l'écran, confiés au cahier des tests manuels de la vague.
