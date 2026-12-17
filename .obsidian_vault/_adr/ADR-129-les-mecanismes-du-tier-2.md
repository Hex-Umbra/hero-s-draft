---
description: The tier-2 mechanisms of the bestiary (P-05 wave 5) — an enemy strike may carry several hits ("hits" on a damage to the hero), each resolved on its own in StrikeHeroStrategy (pipeline, crit, Shock, takeDamage, Fervor per hit), the effective value of a multi-hit having no floor; "Armor Break" (break_armor) removes up to N armor from the hero and nothing else; Weakness and Vulnerable join Poison as statuses an enemy lays on the hero; statuses age in two families declared once (StatusFamily) — periodic ones (poison and the four regens) act and age at the start of their bearer's turn, all others age at the end of it; an enemy's armor drops to 0 at the start of its phase, silently; an enemy may summon a bestiary enemy (summon, resolved at load time into EnemyData.summon), the summoned instance marked by summonerId — no reward, no on-kill effect, counted among the living —, inserted next to its summoner, the arc following the state's order, its footprint reserved on the board and in the composition, its price added to its summoner's, its intent kept by phaseActorIds; the pack trait gives computed Might while the link lives (PackRules.refresh), and a trait no longer needs a chance; seven tier-2 enemies; after the owner's tests (B184), when two neighbours touch on the arc, the arc keeps its ends and its gaps adjust (each pair's need, plus an equal share of the rest), side by side only when even the adjusted arc no longer fits; completes ADR-127, ADR-122 and ADR-124; amends ADR-125 (point 5)
---

# ADR-129 — Les Mécanismes du Tier 2

### Statut

✅ Accepté — 2026-12-04 (P-05, le bestiaire ; décisions du propriétaire **B164 à B179** au
[cadrage](../../docs/possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md), §1.16, tranchées le
03/12 sur les prérequis du tier 2, et **B180 à B183**, §1.17, tranchées le 04/12 sur maquettes —
« Tout recommandé » ; avec B2, B18 à B30, B46, B48, B52 à B54, B58, B129, B130, B136, B142 acquises).
**Vague 5 du [chantier du bestiaire](../../docs/chantier_bestiaire/README.md), le tier 2, livrée sur la
branche `feat/v0.6.5-bestiaire-tier-2` le 2026-12-04 ; testée et validée par le propriétaire le
2026-12-04 (12 sur 12 ; un défaut en T3, corrigé par B184, puis T3 et T12 rejoués), fusionnée dans
`main` le 2026-12-04 par la PR #67 (commit de fusion `68ab6834`), taguée `v0.6.5` sur ce commit, CI de
`main` et release vertes — close, constatée le 2026-12-04 dans une session de clôture à part.**
Les trois choix laissés au propriétaire sont gardés tels quels : *Ferveur* garde ses deux tours (B167
telle quelle), le Squelette garde 50 XP et 15 or (A34), les couleurs de la Faiblesse et du Brise-armure
restent (A7, A10).
[Spec](../../docs/superpowers/specs/2026-12-03-p05-bestiaire-tier-2-design.md) (arbitrages A1 à A35,
deux tours, un arrêt sur quatre questions P levé le même jour ; son §11 dit ce que la mémoire reçoit) ;
plans [partie 1](../../docs/superpowers/plans/2026-12-04-p05-bestiaire-tier-2-partie-1.md) (D1 à D17,
trois tours) et [partie 2](../../docs/superpowers/plans/2026-12-04-p05-bestiaire-tier-2-partie-2.md)
(D1 à D10, deux tours) ; [compte rendu](../../docs/superpowers/reports/2026-12-04-bestiaire-vague-5-compte-rendu.md),
ouvert (§2 : les arbitrages, O1 à O8 de l'orchestrateur, S1 à S12). Partie 1 `492ef761`..`5e1fb99a`
(plan `cc83fa6f`), partie 2 `d0d68b5a`..`b9750cf4` (plan `0e3a0d94`), sur l'ouverture `e6c06af2` ;
note de version `94e30405`. Leurs motifs ne se recopient pas ici. **Complété en place le 2026-12-04,
à la session de correction de la vague** (la vague n'étant pas taguée) : **B184**, tranchée par le
propriétaire aux tests (§1.17, `f7581ecc`), devient le point 11 — code `8cbecc8f`, tests `46a06eea`,
note de version reprise `e012969c`, sans changement de version.

**Complète [ADR-127](ADR-127-les-mecanismes-du-tier-1.md)** : les traits (un trait sans chance, `pack`),
la place et le plateau (l'empreinte d'un invocateur, un seul chef de meute), le prix (celui des
invoqués ajouté), deux `damage` toujours refusés mais un `damage` à plusieurs coups admis.
**Complète [ADR-122](ADR-122-un-combat-fini-ne-rouvre-aucun-tour.md)** : les invariants de
l'invocation — aucune invocation, aucun tirage ni aucune entrée après la fin du combat.
**Complète [ADR-124](ADR-124-le-langage-des-intentions.md)** : la table `castable` gagne `break_armor`
et `summon`, et la ligne des statuts posés sur le héros s'étend. Le choix d'intention, qui complète
aussi ADR-124, a son propre ADR, [ADR-130](ADR-130-le-choix-d-intention.md).
**Amende [ADR-125](ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)**, son point 5 (B184
amende B104) : deux voisins qui se touchent ne rangent plus tout le groupe côte à côte. Chacun de ces
ADR ne change que de Statut.

**Complété le 2026-12-05 par [ADR-132](ADR-132-le-coup-percant-et-les-ennemis-du-tier-3.md)** (livré
sur la branche `feat/v0.6.6-bestiaire-tier-3`, en attente du test, de la PR, de la fusion et du tag du
propriétaire) : deux de ses bornes se lèvent — ignorer l'armure (`pierce`, le Chevalier déchu) et le
plateau d'un invocateur sans meute (le Nécromancien, admis sans règle neuve).

**Amendé le 2026-12-08 par [ADR-134](ADR-134-le-moteur-de-la-difficulte.md)** (vague 7 du chantier du bestiaire, fusionnée dans `main` le 2026-12-09 et taguée `v0.6.7`) : le prix de l'invocateur avec ses invoqués (B175) reste, dans le prix de base ; l'XP et l'or tirés de ce prix (B130) cèdent à la part du budget (B211) ; un invoqué prend le m, le k et la table de son invocateur.

**Amendé le 2026-12-09 par [ADR-136](ADR-136-la-difficulte-sans-budget.md)** (lot 2 de la vague 7, fusionné dans `main` le 2026-12-09 et tagué `v0.6.7`) : le prix de l'invocateur avec ses invoqués (B175) sort avec le prix de base (B229) — un invoqué prend le m de son invocateur sans qu'aucun prix ne le paie ; il ne rapporte toujours rien.

**Amendé le 2026-12-15 par [ADR-139](ADR-139-les-degats-differes-l-elan-et-la-marque.md)** (vague 9 du chantier du bestiaire, dans `main` depuis le 2026-12-16, fusionnée et taguée `v0.6.9`) : trois familles de statuts au lieu de deux (B167) — la marque ouvre celle des échéances, que `tickStatuses` ne décompte pas.

**Complété le 2026-12-17 par [ADR-140](ADR-140-les-boss.md)** (vague 10 du chantier du bestiaire, livrée sur la branche `feat/v0.7.0-boss`, en attente du test, de la PR, de la fusion et du tag du propriétaire) : un ennemi entre aussi en combat par une phase (`onEnter`), par le même chemin qu'un invoqué — six ennemis au plus, marqué, il agit à la phase suivante ; les petits d'un boss n'héritent plus de son drapeau.

### Contexte

Le tier 2 du catalogue demande ce que le moteur du tier 1 refusait encore : un ennemi qui frappe
plusieurs fois, qui brise l'armure, qui affaiblit ou rend vulnérable le héros, qui se cuirasse, et un
chef de meute qui appelle ses rats et les rend plus forts. Deux règles d'aujourd'hui faisaient
obstacle : un statut vieillissait au début du tour de son porteur, si bien qu'une Faiblesse d'un tour
posée en phase ennemie expirait avant d'agir ; l'armure d'un ennemi ne retombait jamais. Et la liste des
ennemis n'avait qu'un écrivain par moment — l'ouverture, les morts, la réserve — quand l'invocation en
ajoute un au milieu de la phase ennemie.

### Décision

1. **Plusieurs coups** (B54, B170 ; A1 à A5). `hits` s'admet sur un `damage` → `hero`, entier ≥ 1, la
   clé des cartes. `StrikeHeroStrategy` boucle tant que le héros vit : par coup, `DamagePipeline.calculate`
   (Faiblesse, critique tiré, Vulnérable), `ChargeRules.noteHit`, `RunController.takeDamage` (l'armure,
   puis *Ferveur*) ; `EnemyStrike.hpLost` additionne. **La valeur effective d'un coup multiple n'a pas de
   plancher** : `arrondi(v × M / dégâts de base) + (M' − M) + aura` par coup ; le coup unique garde
   `max(M' + aura, …)`. Aucun complément ne suit un coup multiple, refusé au chargement (A4). La pastille
   lit « 3×2 », l'icône et la couleur du palier du total (`IntentKind.ofDamage` sur `valeur × coups`).
   À l'écran, une ruée et un texte agrégé, en critique si le dernier coup l'est (B183).

2. **Le Brise-armure** (B169, B181 ; A6 à A8). Une ligne neuve de la table, `break_armor` → `hero`, en
   tête, payante, genre `IntentKind.breakArmor`. `BreakArmorStrategy` retire `min(N, armure)` par
   `updateHeroStats`, et rien d'autre : ni pipeline, ni critique, ni `takeDamage`, ni *Ferveur*, ni
   `noteHit`. **Sa valeur est celle du fichier à tout acte** (B181). `EnemyActionCue.of` la range parmi
   les coups : ruée, son d'attaque, « −8 » bleu au bouclier tiré du diff (B183). Pastille
   `remove_moderator` en `0xFFFF6E40`, valeur nue. **Ignorer l'armure n'est pas construit** : la rune
   `piercing` et le chemin des dégâts reçus par le héros ne changent pas (les chevaliers).

3. **Faiblesse et Vulnérable sur le héros** (A9, A10). La ligne `apply_status` → `hero` des statuts
   admet `{poison, weakness, vulnerable}`, durée exigée, payante — même lecteur (`IntentFollow.afflict`),
   même stratégie. Pastilles à l'icône et à la couleur du statut (`effect_icons.json`). La riposte, qui
   dérive de cette ligne, les admet aussi ; aucun ennemi ne s'en sert.

4. **La durée d'un statut, en deux familles** (B167 ; A11). `StatusFamily` (`lib/models/status_effect.dart`),
   déclarée une fois : **périodiques** (`poison`, `might_regen`, `armor_regen`, `mana_regen`, `hp_regen`),
   qui agissent et vieillissent au début du tour de leur porteur ; **durables**, tous les autres, qui
   vieillissent à la fin de son tour. `EntityStats.tickStatuses(chargeIds, family:)` vieillit l'une ou
   l'autre ; les charges restent exemptées. Le héros vieillit ses durables dans
   `_closePhase(endsPlayerTurn: true)` (dans `startEnemyTurn`), les ennemis dans
   `_closePhase(endsPlayerTurn: false)` (dans `endEnemyTurn`, avant le tirage). La Puissance que crée
   `might_regen` naît à 2 tours, non plus 3 : elle garde sa durée d'aujourd'hui.

5. **L'armure d'un ennemi retombe** (B168, B183 ; A12, A13). À 0 au début de sa phase, dans
   l'écriture même de `startEnemyTurn` qui ouvre la phase, avant la fermeture du tour du héros et la
   première vague du Feu : le Feu et le Poison trouvent l'ennemi découvert. **Muette** : `_playEnemyPhase`
   arme `suppressArmorChangeAnimation` sur chaque `EnemyCard` qui en a, comme le héros ; le voile (B15)
   disparaît à zéro.

6. **L'invocation : l'effet et sa résolution** (B23, B26, B27 ; A14, A15). `summon` → `self`, en tête,
   payant, genre `IntentKind.summon` : `enemyId`, `value` invoqués par lancer, `max` vivants au plus,
   tous les `summon` d'un ennemi au même `enemyId` et au même `max`. `enemyId` et `max` vivent sur
   `EnemyEffect`, non sur `CardEffect`. **Au chargement**, `resolveSummons`
   (`lib/services/game_data_service.dart`) relie chaque invocation à l'`EnemyData` qu'elle nomme et pose
   sur l'invocateur `EnemyData.summon`, un `SummonLink` qu'aucun fichier n'écrit — `summon` est refusé à
   la racine d'un `enemy.json` ; un id inconnu, un invoqué qui invoque, un porteur de `pack` qui
   n'invoque pas, un invoqué qui porte `pack` lèvent une faute par `loader.fault`.

7. **L'invoqué** (B25, B173, B178, B182 ; A16, A17, A20, A21). `SummonStrategy` passe par
   `CombatController.summon`, **le seul écrivain d'un invoqué** : il relit le lanceur et, si les gardes
   le permettent (combat en cours, lanceur vivant, moins de `max` invoqués vivants, moins de six ennemis
   sur le plateau — que `can_summon` lit aussi), crée l'invoqué par `scaledEnemy`, à l'**échelle du combat**
   que `CombatState` garde dès `initializeCombat` (`CombatScale`). **Le marqueur est
   `EnemyInstance.summonerId`** : `cleanDeadEnemies` ne l'ajoute pas à `defeatedEnemies` et n'appelle pas
   `onEnemyKilled` — ni XP, ni or, ni *Frénésie*, ni relique « à chaque ennemi abattu », l'exclusion faite
   à la source — ; il reste dans `state.enemies` et retient la victoire. Il entre **contre son
   invocateur, du côté où celui-ci a le moins d'invoqués, à droite à égalité** (B182,
   `besideSummoner`). **L'arc suit
   l'ordre de l'état** : `StateSyncSystem` réordonne `game.enemyCards` par `arcOrder`
   (`lib/game/systems/arc_layout.dart`) avant de replacer l'arc, les cartes en mort différée gardant
   leur place relative ; le voisinage du Feu devient celui que le joueur voit. Il entre avec le premier
   pas de son cycle et **n'agit pas dans la phase où il entre** : les acteurs de la phase s'écrivent au
   premier pas d'`enemyActions` dans `CombatState.phaseActorIds`, et `endEnemyTurn` ne tire que pour eux,
   puis l'efface (nul : tous tirent). Le rappel Flame `onEnemyKilled`, sans appelant, est retiré.

8. **L'empreinte et le prix** (B19, B21, B30, B174, B175 ; A18, A19). `EncounterSystem.footprint` :
   un invocateur compte `place + max × place de l'invoqué` places et `1 + max` ennemis (l'alpha : 2
   places, 3 ennemis) ; un invoqué dont l'invocateur vit compte 0 ; un orphelin, sa place et 1.
   `fitsOnBoard` refuse en outre **un second chef de meute** — un invocateur au trait `pack` — tant
   qu'un premier vit : il attend en réserve, la file restant stricte. L'ouverture, la réserve et la
   composition lisent cette seule règle. **Le prix** : `calculateCombatRating` rend
   `prix propre + max × prix de l'invoqué`, aux mêmes multiplicateurs, le +6 payé une fois sur le prix
   propre — l'alpha 78,5 à l'acte 1, niveau 1.

9. **La meute** (B22, B24, B176, B177 ; A23 à A25). L'alpha porte `{ "type": "pack", "value": 1 }` ;
   l'invoqué reçoit le trait de son invocateur (`EnemyData.withTraits`), un rat libre ne l'a pas.
   **`PackRules.refresh`** (`lib/game/systems/pack_rules.dart`, calcul pur) écrit sur chaque instance
   trois champs calculés : `auraMight` (l'invocateur, `value × invoqués vivants` ; l'invoqué, `value`
   si son invocateur vit, 0 sinon), `livingSummons` et `packRole` (chef, membre, orphelin ; nul hors
   meute). Chaque écrivain de la liste le relance : l'ouverture, les morts et la réserve, l'invocation,
   `DebugActions.spawnEnemy` et `setTraitChance`. `effectiveEffect` ajoute `auraMight` au bonus de
   combat ; `EnemyInstance.effectiveMight` le lit pour la fiche. **Un trait ne porte plus forcément une
   chance** : `ChanceTrait` (esquive, riposte) à part, `PackTrait` porte `value` ; le debug ne force que
   les traits à chance et garde le `pack` reçu. À l'écran : 🐾 « +N » en vert en tête des statuts, une
   section « Traits » qui dit la règle, et pour un invoqué, dans la fiche seule, « 🔗 Invoqué »
   (`StatusReadout.ofSummoned`). L'aura de soutien (#12 hors `pack`) n'est pas construite.

10. **Les données** (B48, B52, B164, B165, B179 ; A31, A34, A35). Dix-sept ennemis : six neufs au tier 2 —
    `rat_alpha`, `zombie_enrage`, `loup_ombres`, `voleur_cryptes`, `golem_argile`, `harpie` — et le
    Squelette repris (sprite neuf, « Attaque 8 + Faiblesse 1 (1 tour) », 50 XP et 15 or gardés hors de
    B130, comme l'Orc) ; le Rat gagne ses deux clés de pluriel ([ADR-130](ADR-130-le-choix-d-intention.md)).
    Sept sprites exportés ; un test neuf leur applique le contrôle strict des sprites, sans la tolérance
    des ennemis.

11. **L'arc ajusté** (B184, qui amende B104 ; tranchée aux tests du propriétaire, après la livraison).
    Constat : un rat invoqué par l'alpha faisait passer tout le groupe côte à côte, au centre de l'écran.
    Désormais, à chaque pas de l'arc de `placeOnArc`, **si deux voisins se touchent, l'arc garde ses
    bords et ses écarts s'ajustent** : les deux places extrêmes restent celles du pas, chaque paire reçoit
    l'écart que ses silhouettes demandent (`right + left + arcGap`, 24 px réf entre elles) et la place
    qui reste se partage à parts égales entre les paires ; les pieds restent sur l'ellipse
    (`_footOnEllipse`, que `_sideBySide` partage). Un bord qui sort de la bande resserre l'arc degré par
    degré, comme avant. **Le côte à côte, le groupe centré, ne vient que si même l'arc ajusté ne tient
    plus** (la place restante négative), puis le facteur commun `k`. Quand l'arc tient tel quel, rien ne
    change.

### Preuves dans le code

| Décision | Fichier |
|:---|:---|
| 1, 2, 3, 6 | `lib/models/enemy_intent.dart` (`hits`, `break_armor`, `summon`, la ligne des statuts, `IntentKind.breakArmor`, `summon`), `lib/game/services/enemy_effects/enemy_effect_strategies.dart` (`StrikeHeroStrategy`, `BreakArmorStrategy`, `SummonStrategy`), `lib/models/enemy_action.dart` |
| 1, 9 | `lib/models/enemy_instance.dart` (`effectiveEffect`, `summonerId`, `auraMight`, `livingSummons`, `packRole`, `effectiveMight`) |
| 4 | `lib/models/status_effect.dart` (`StatusFamily`), `lib/models/entity_stats.dart` (`tickStatuses`), `lib/game/controllers/combat/status_effect_processor.dart`, `turn_phase_manager.dart` (`_closePhase`) |
| 5 | `lib/game/controllers/combat/turn_phase_manager.dart` (`startEnemyTurn`), `lib/game/heros_draft_game.dart` (`_playEnemyPhase`), `lib/game/components/entities/enemy_card.dart` |
| 6 | `lib/models/data/enemy_data.dart` (`SummonLink`, `summon`, `summonSpec`, `withSummon`), `lib/services/game_data_service.dart` (`resolveSummons`) |
| 7 | `lib/game/controllers/combat_controller.dart` (`summon`, `besideSummoner`, `scaledEnemy`, `cleanDeadEnemies`), `lib/models/combat_state.dart` (`CombatScale`, `phaseActorIds`), `lib/game/systems/arc_layout.dart` (`arcOrder`), `state_sync_system.dart` |
| 8 | `lib/game/systems/encounter_system.dart` (`footprint`, `fitsOnBoard`, `calculateCombatRating`) |
| 9 | `lib/models/enemy_trait.dart` (`ChanceTrait`, `PackTrait`), `lib/game/systems/pack_rules.dart`, `status_readout.dart` (`ofTraits` sur l'instance, `ofSummoned`), `lib/ui/widgets/hud/enemy_sheet_view.dart`, `lib/game/services/debug_actions.dart` |
| 10 | `assets/data/enemies/<id>/`, `test/unit/referential_integrity_test.dart` |
| 11 | `lib/game/systems/arc_layout.dart` (`placeOnArc`, `_footOnEllipse`), `test/unit/arc_layout_test.dart` |

Tests : `test/unit/status_family_test.dart`, `summon_test.dart` (avec `summon_fixtures.dart`) et
`pack_rules_test.dart` (nouveaux) ; `enemy_intent_test.dart` (les refus, les parcours de la table) ;
`enemy_effect_resolver_test.dart` (le coup multiple, le Brise-armure) ; `combat_controller_test.dart`,
`combat_state_test.dart`, `test/encounter_system_test.dart` (l'empreinte, le prix, B130 sur les
dix-sept), `arc_layout_test.dart`, `debug_actions_test.dart` ; le filet de la vague 3
(`enemy_phase_characterization_test.dart`) ré-enregistré, chaque ligne expliquée par B167 ou par le
Squelette repris. **2461 tests** (2337 à l'ouverture, 2455 après la partie 1), `dart analyze` propre,
**17 ennemis** — vérifié le 2026-12-04 sur la branche à `94e30405`. Après la correction B184 (point 11,
`arc_layout_test.dart` : le partage égal, aussi avec des besoins différents, et la limite de l'arc
ajusté) : **2465 tests**, `dart analyze` propre — vérifié le 2026-12-04 à `e012969c`.

### Conséquences

- **Deux changements d'équilibre hors du tier 2**, tous deux par B167 : les quatre cartes qui posent la
  Faiblesse sur un ennemi (`edict`, `rebuke`, `summons`, `smite`) l'affaiblissent une action de plus ;
  **la Puissance de *Ferveur* sert deux tours**, comme son texte le dit, au lieu d'un (O2 : la garder à
  un tour amenderait B167). `might_regen` sur un ennemi cesse d'être sans effet ; aucun n'en porte.
- **Les sept invariants de l'invocation** (spec §5.4) sont gardés par `summon_test.dart` : un combat
  fini ne rouvre rien, la victoire attend le dernier invoqué, jamais plus de six ennemis ni plus de `max`
  invoqués, aucun pas sauté, aucun invoqué ne rapporte, l'ordre de Flame est celui de l'état, la file
  reste stricte.
- **Bornés à `0.6.5`** : la règle du plateau d'un invocateur sans meute (le Nécromancien, tier 3) ; un
  complément après un coup multiple ; l'aura de soutien et viser un allié (#12, #13, vagues 6 et 8) ;
  le « +1 » de B56 ; un texte par coup d'un coup multiple ; ignorer l'armure (les chevaliers) ; l'échelle
  des valeurs hors dégâts et le prix d'une invocation à la difficulté (B64, vague 7).
- **Laissés pour plus tard** (compte rendu §4) : `temporaryMight()` en quatre copies dans les tests ;
  l'ensemble `{damage, break_armor}` écrit deux fois (`enemy_action.dart`, `intent_texts.dart`) ; des
  `!` qui reposent sur le seul invariant du chargement ; un porteur de `pack` libre lu « orphelin » ;
  l'import circulaire `encounter_system` ↔ `pack_rules` ; `rollIntentForEnemy` sans appelant, code mort
  antérieur à la vague. `registry.enemies.first` reste l'Araignée (A33).
- **Méthode** : le rouge avant le code, montré aux neuf tâches de la partie 1.
- `docs/ROADMAP.md` ne change pas : P-05 se ferme à la clôture du chantier (O3). Les catalogues du
  chantier sont tenus par l'orchestrateur.
