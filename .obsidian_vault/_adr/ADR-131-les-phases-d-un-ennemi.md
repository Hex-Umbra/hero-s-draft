---
description: Enemy phases (P-05 wave 6) — an optional "phases" key next to the root "intents", an ordered list of later phases, each with a threshold "below" (an integer 1-99, strictly decreasing, in % of the instance's max HP), its own intent list (any mode), an icon, three bilingual text pairs (name, state, shout) and an optional sprite with its shadow; a phase falls when HP × 100 < below × max HP, once, never backwards, the deepest of several thresholds crossed at once, only on a living enemy (a killing blow does not pass); the passage is decided in one place, PhaseRules.settle, called by the overridden state setter of CombatController; the announced intent is kept and plays, the step returns to 0 on the new list, used from the next draw (B189); a phase costs one effect (+6); read on screen by a notch on the HP bars for each threshold still ahead (B188, B194), a coloured shout, a phase icon in the status row (B196), a phase line in the enemy sheet, and the phase sprite swapped in place (EnemyCard.wearSprite); what it assumes of P-09 bosses; completes ADR-124 and ADR-130
---

# ADR-131 — Les Phases d'un Ennemi

### Statut

✅ Accepté — 2026-12-05 (P-05, le bestiaire ; décisions du propriétaire **B185 à B198** au
[cadrage](../../docs/possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md), §1.18 à §1.20 —
les questions P du tier 3 tranchées le 05/12 sur maquettes, « Tout recommandé » ; avec B180 et B184
acquises). **Vague 6 du [chantier du bestiaire](../../docs/chantiers/chantier_bestiaire/README.md), le tier 3,
livrée sur la branche `feat/v0.6.6-bestiaire-tier-3` le 2026-12-05 ; testée et validée par le
propriétaire le 2026-12-05 (11 sur 11), fusionnée dans `main` le 2026-12-05 par la PR #73
(`1ccc4791`), taguée `v0.6.6` sur ce commit, CI de `main` verte — close, constatée le 2026-12-05.**
Première vague de la méthode allégée, à l'essai (README du chantier, §6), gardée le 2026-12-05 par
[ADR-133](ADR-133-la-methode-allegee-par-vagues.md) : un seul [fichier de lot](../../docs/chantiers/chantier_bestiaire/spec/vague_6_tier_3_lourd_spec.md),
lourd, au lieu d'une spec et d'un plan (décisions A1 à A22, §2.1 ; options écartées, §6) ;
[compte rendu](../../docs/superpowers/reports/2026-12-05-bestiaire-vague-6-compte-rendu.md) (S1 à S12).
Livré avec [ADR-132](ADR-132-le-coup-percant-et-les-ennemis-du-tier-3.md), dans les mêmes commits.
Leurs motifs ne se recopient pas ici.

**Complète [ADR-124](ADR-124-le-langage-des-intentions.md)** (un ennemi n'a plus une seule liste
d'intentions) **et [ADR-130](ADR-130-le-choix-d-intention.md)** (le mode se déduit par liste). L'un et
l'autre ne changent que de Statut.

**Complété le 2026-12-08 par [ADR-135](ADR-135-la-selection-du-champion-d-elite.md)** (vague 7 du chantier du bestiaire, fusionnée dans `main` le 2026-12-09 et taguée `v0.6.7`) : la taille grandie du champion suit le chemin des métriques du sprite de phase.

**Amendé le 2026-12-09 par [ADR-136](ADR-136-la-difficulte-sans-budget.md)** (lot 2 de la vague 7, fusionné dans `main` le 2026-12-09 et tagué `v0.6.7`) : le +6 qu'une phase payait au prix de base sort avec lui (B229).

**Complété le 2026-12-15 par [ADR-139](ADR-139-les-degats-differes-l-elan-et-la-marque.md)** (vague 9 du chantier du bestiaire, dans `main` depuis le 2026-12-16, fusionnée et taguée `v0.6.9`) : un élan dans une liste exige que toute phase ultérieure soit un cycle ouvrant par un coup sur le héros, sans quoi le chargement le refuse.

**Complété le 2026-12-17 par [ADR-140](ADR-140-les-boss.md)** (vague 10 du chantier du bestiaire, dans `main` depuis le 2026-12-17, fusionnée et taguée `v0.7.0`) : une phase agit quand elle commence (`onEnter`, `opening`), se compte en tours (`afterTurns`, l'éclosion) ou partage son seuil avec une sœur (`when: has_minion` / `no_minion`) ; hors d'un boss, elle peut être muette, sans icône ni textes.

**Complété le 2026-12-20 par [ADR-145](ADR-145-les-mecanismes-de-boss-portes-par-la-donnee.md)** (vague 2 du chantier des biomes) : une phase `keepStep` garde le pas du cycle au passage, au lieu de le remettre à 0.

**Complété le 2026-12-22 par [ADR-147](ADR-147-l-abri-le-sac-et-la-porte-les-boss-du-donjon-en-donnee.md)** (vague 3 du chantier des biomes) : une phase `cutsIntent` remplace l'intention annoncée par son ouverture, exception à B189.

**Complété le 2026-12-26 par [ADR-151](ADR-151-les-cartes-du-heros-retournees-les-boss-des-abysses-en-donnee.md)** (vague 5 du chantier des biomes) : une phase peut porter `share`, la part de ses valeurs, figée à l'annonce.

**Complété le 2026-12-28 par [ADR-155](ADR-155-le-boss-final-en-donnee.md)** (vague 6 du chantier des biomes) : une phase peut arrêter le coup au seuil, étourdir et appeler.

### Contexte

Deux ennemis du tier 3 changent quand ils faiblissent (B185) : l'Ogre bourrin enrage, la Gargouille
animée s'éveille et change de sprite. Rien n'existait : ni l'ennemi ni ses stats n'avaient de notion de
comportement lié aux PV restants (fiche de la vague, audit du 23/11). Le même format doit recevoir la
rage du Dragon juvénile (tier 5) et un boss à plusieurs phases (P-09), sans concept de boss arrêté. La
tâche à risque : l'intention que l'ennemi annonce doit être celle qu'il joue, même quand un coup du héros
lui fait franchir un seuil entre l'annonce et l'action.

### Décision

1. **Le format** (A1, A2). La racine `intents` reste la première phase ; une clé neuve, `phases`, liste
   ordonnée, porte les suivantes (`EnemyPhaseData`, `lib/models/data/enemy_phase_data.dart`). Une phase
   porte `below`, `intents` (le format d'aujourd'hui), `icon` (un émoji), trois paires bilingues —
   `name_fr`/`name_en` (« la rage », avant le passage), `state_fr`/`state_en` (« En rage », après),
   `shout_fr`/`shout_en` (« Rage ! ») — et, ensemble ou pas du tout, `spritePath`/`shadowPath`. **Sans
   `phases`, l'ennemi est celui d'avant** : aucun des dix-sept fichiers livrés ne migre. Refusés au
   chargement, nommés « `id`, `phases[i]` » : une liste vide, une clé inconnue, un `below` hors de 1 à 99
   ou non strictement décroissant, une phase sans intention, une paire incomplète, un seul des deux
   chemins de sprite.

2. **Le seuil** (A3, A4 ; B188, B193). `below` en % des PV max **de l'instance** (il suit l'acte et
   l'élite) ; il tombe quand `PV × 100 < below × PV max` — à 50 % pile, rien. Un indice de phase sur
   l'instance (`EnemyInstance.phaseIndex`, sérialisé) **n'avance que vers le bas et ne recule jamais**,
   même si les PV remontent ; deux seuils franchis d'un coup mènent à la plus profonde.

3. **Un seul point de décision** (A5). `PhaseRules.settle` (`lib/game/systems/phase_rules.dart`, pur)
   règle la liste des ennemis ; **le setter de `state` de `CombatController`, surchargé, l'appelle sur
   toute écriture de l'état** — le contrôleur, ses managers, les effets des cartes, le Feu, le Poison et
   le debug. Aucun écrivain ne peut laisser un ennemi dans l'ancienne phase.

4. **L'intention annoncée se joue** (A6, A8 ; **B189**). Au passage, `currentIntent` ne change pas ; seul
   le pas revient à 0 sur la liste neuve. Le tirage reste en fin de phase ennemie : l'annonce suivante est
   la première de la liste neuve, puis son cycle. Vrai pour un coup de carte comme pour le Feu ou le
   Poison en phase ennemie.

5. **Le coup mortel ne fait pas passer** (A7, A14 ; **B195**). Seul un ennemi aux PV > 0 change de
   phase. Une carte à deux coups peut faire passer au premier et tuer au second : l'état garde le passage,
   l'écran ne le montre pas (`PhaseRules.shownPhase`).

6. **Une liste de phase admet tout mode** (A9, A10). Le mode se déduit **par liste**, racine et phases,
   par les règles d'ADR-130 (`EnemyData.intentModeAt`) ; `rollIntent` lit la liste et le mode de la phase
   courante (`EnemyInstance.currentIntents`, `currentIntentMode`). Le prix, l'invocation et les parcours
   de tests lisent toutes les listes (`EnemyData.allIntents`) ; tous les `summon` d'un ennemi nomment le
   même invoqué et le même `max`. Aucun ennemi de la vague ne tire une liste de phase : le format
   l'admet, les tests le gardent.

7. **Le prix** (A11 ; B193). Une phase compte comme un effet : +6, une fois (`carriesEffect`).

8. **Le sprite de phase** (A12, A13). Écrit dans la phase ; absent, celui de la phase d'avant
   (`spriteAt`). Le registre le précharge et le mesure (`allSprites`), le contrôle des sprites l'inclut.
   À l'écran, **`EnemyCard` remplace sur place** créature, ombre et métriques (`CombatEntity.wearSprite`,
   les métriques devenues remplaçables), pieds fixes, puis l'arc se replace (B104, B184) : survol, fiche
   et animations demeurent.

9. **Ce que le joueur lit** (A14 à A21 ; **B188, B194, B196**).
   - **L'encoche** : deux traits courts et une pointe à la fraction de chaque seuil **encore devant**,
     sur la barre du plateau (`CombatHealthBar`) et celle de la fiche (`SheetHealthBar`) ; un seuil
     franchi n'est plus marqué (`PhaseRules.notchFractions`, peinte par `PhaseNotch`).
   - **Le passage**, montré dans `EnemyCard._applyInstance` avec l'impact du coup, sur un état vivant :
     le sprite de la phase s'il en a un, puis **le cri** — l'icône et `shout`, en orange `#FF6E40`, la
     couleur du Brise-armure.
   - **L'icône de phase** dans la ligne des statuts : après les traits, avant les altérations, sans
     valeur, comptée dans les trois, jamais sous « +N » ; pas de section dans la fiche.
   - **La fiche** : sous la phrase de l'intention, « Sous 50 % de ses PV, la rage : Massue 51, puis
     Frappe énorme 78. », puis, dans la phase, « 💢 En rage : … » ; options à la valeur effective,
     nommées ou au libellé de leur genre (B180), « …, à chaque tour. » pour une liste d'une intention ;
     seule la phase suivante s'annonce. Clés ARB `sheetPhaseNext`, `sheetPhaseCurrent`,
     `sheetPhaseSequence`, `sheetPhaseThen`, `sheetPhaseEveryTurn`.

10. **Les outils** (A30, A31). Le menu de debug : « Passer le seuil (N PV) », par ennemi qui a une phase
    devant lui et au moins 1 PV sous son seuil (`DebugActions.thresholdHp`, `passThreshold`), par
    `setEnemyHp`, donc par le point 3. L'éditeur de contenu : les listes fermées des intentions valent
    sous `phases[].intents[]` ; le sprite de phase est un chemin écrit, sans emplacement d'import.

11. **Ce que les boss en supposent** (A22) — supposé, non construit : un seuil par phase, deux ou trois
    phases, une liste et un sprite par phase, tirée au besoin ; plus tard, par une clé de phase
    optionnelle, un effet au passage ou des traits de phase. Le Dragon juvénile : une phase, comme
    l'Ogre. Le format ne ferme aucune porte.

### Preuves dans le code

| Décision | Fichier |
|:---|:---|
| 1, 6, 7, 8 | `lib/models/data/enemy_phase_data.dart`, `lib/models/data/enemy_data.dart` (`phases`, `allIntents`, `intentsAt`, `intentModeAt`, `spriteAt`, `allSprites`, `summonSpec`, `carriesEffect`), `lib/services/game_data_service.dart` (`resolveSummons`), `lib/models/data/game_data_registry.dart` |
| 2, 3, 4, 5 | `lib/game/systems/phase_rules.dart` (`reached`, `settle`, `shownPhase`, `notchFractions`), `lib/game/controllers/combat_controller.dart` (le setter de `state`, `rollIntent`), `lib/models/enemy_instance.dart` (`phaseIndex`, `currentIntents`, `currentIntentMode`) |
| 8, 9 | `lib/game/components/entities/combat_entity.dart` (`wearSprite`), `enemy_card.dart` (`_applyInstance`, `_wearPhaseSprite`, `_shout`), `combat_health_bar.dart`, `lib/game/systems/phase_notch.dart`, `status_readout.dart`, `ornament_layout.dart`, `lib/ui/widgets/hud/sheet_health_bar.dart`, `enemy_sheet_view.dart`, `enemy_sheet_panel.dart`, `lib/l10n/app_fr.arb`, `app_en.arb` |
| 10 | `lib/game/services/debug_actions.dart`, `lib/ui/widgets/debug/tabs/debug_combat_tab.dart`, `lib/services/content_editor/entity_descriptor.dart` |
| Données | `assets/data/enemies/ogre_bourrin/enemy.json` (💢, sans sprite), `assets/data/enemies/gargouille_animee/enemy.json` (👁️, `sprite_eveil.png` et son ombre) |

Tests : `test/unit/enemy_phase_data_test.dart` (le format, chaque refus nommé, le prix d'un Ogre de test à
89, l'invocation de phase) ; `phase_rules_test.dart` (50 % pile, deux seuils, rien ne recule, le coup
mortel, l'encoche, l'état vivant) ; `combat_controller_test.dart` (B189 sur un coup de carte et sur le
Feu, la liste neuve au tirage suivant, les écrivains réglés) ; `enemy_sheet_view_test.dart`,
`status_readout_test.dart`, `ornament_layout_test.dart` (la ligne de phase, l'icône) ;
`game_data_registry_preload_test.dart`, `referential_integrity_test.dart` (les sprites de phase) ;
`debug_actions_test.dart`, `content_editor/entity_*_test.dart` (les outils). Le filet de la vague 3,
`enemy_phase_characterization_test.dart`, sans diff. **2521 tests**, `dart analyze` propre — vérifié le
2026-12-05 sur la branche à `198e97f1`.

### Conséquences

- **Un ennemi sans `phases` est inchangé** : les dix-sept ennemis livrés avant la vague jouent et se lisent
  comme avant elle.
- **P-09 n'est pas construit, mais préparé** : un boss à phases s'écrira dans ce format ; ce qui reste à
  décider (son concept, un effet au passage, des traits de phase) se fera par une clé de phase
  optionnelle, sans migrer les fichiers.
- **Laissés tels quels** (compte rendu, S7 et S9) : A4 tenu par convention, sans maximum par id ; la
  règle du seuil écrite aussi dans le debug, reliée par un test ; la fiche lit l'état, non la phase
  montrée — quelques images de « En rage » possibles sur un ennemi tué au passage, fiche ouverte ; la
  ligne de phase sous règle répète la règle, aucun ennemi ne s'en servant.
- **Non testé par la suite** (ADR-113) : l'encoche, le cri, l'icône et le sprite éveillé à l'écran,
  confiés au cahier des tests manuels du compte rendu.
