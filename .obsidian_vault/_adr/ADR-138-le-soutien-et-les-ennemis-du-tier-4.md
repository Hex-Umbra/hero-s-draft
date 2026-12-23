---
description: Enemy support and the tier-4 enemies (P-05 wave 8) — a third intent-effect target, "ally", that requires a data selector ("select": rule most_wounded | strongest, optional minLost) read by a neutral TargetSelector; an ally is another living enemy on the board that is not itself a support; two new castable rows, heal → ally (new HealAllyStrategy, capped at max HP) and apply_status might → ally, each alone in its intent; their families in encounters.json (heal: hp, might given to an ally: attack; might given to oneself stays soft); the target is chosen when the intent is announced (rollIntent writes EnemyInstance.intentTargetId) and re-designated without its threshold at every state write (SupportRules.settle in the state setter); the condition has_target; up to three effects per intent (the second and third two distinct timed statuses on the hero); the intent kind heal (pink heart), the "+N" grey count pip, the support mark right of the target's health bar, the sentences naming the target; the editor knows select.rule; six tier-4 enemies in data (fire, frost and lightning elementals, spectral knight, orc shaman, plague doctor), 29 enemies; completes ADR-124, ADR-127, ADR-130 and ADR-136
---

# ADR-138 — Le Soutien et les Ennemis du Tier 4

### Statut

✅ Accepté — 2026-12-12 (P-05, le bestiaire ; décisions du propriétaire **B237 à B244** et **B248**
au [cadrage](../../docs/possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md), §1.25 et §1.26,
**B266 à B268**, §1.31, « Tout recommandé »). **Vague 8 du
[chantier du bestiaire](../../docs/chantiers/chantier_bestiaire/README.md), le tier 4, dans `main`
depuis le 2026-12-13, fusionnée et taguée `v0.6.8`** ; sa clôture est à l'[historique des releases](../_memory_bank/progress.md#4-historique-des-releases-10-dernières).
[Fichier de lot](../../docs/chantiers/chantier_bestiaire/spec/vague_8_tier_4_lourd_spec.md) (A1 à A27, §2.1 et
§2.2 ; B1 à B13, §2.3 ; options écartées, §6) ;
[compte rendu](../../docs/superpowers/reports/2026-12-12-bestiaire-vague-8-compte-rendu.md) (§2.2,
§2.3, §4). Leurs motifs ne se recopient pas ici.

**Complète [ADR-124](ADR-124-le-langage-des-intentions.md)** (une troisième cible, `ally`),
**[ADR-127](ADR-127-les-mecanismes-du-tier-1.md)** (trois effets par intention au lieu de deux),
**[ADR-130](ADR-130-le-choix-d-intention.md)** (une seconde condition, `has_target`) **et
[ADR-136](ADR-136-la-difficulte-sans-budget.md)** (deux lignes de familles). Tous quatre ne changent
que de Statut.

**Complété le 2026-12-15 par [ADR-139](ADR-139-les-degats-differes-l-elan-et-la-marque.md)** (vague 9 du chantier du bestiaire, dans `main` depuis le 2026-12-16, fusionnée et taguée `v0.6.9`) : le soin vise aussi son lanceur (B279), et sa stratégie s'appelle désormais `HealStrategy` ; se soigner ne fait pas d'un ennemi un soutien.

**Complété le 2026-12-17 par [ADR-140](ADR-140-les-boss.md)** (vague 10 du chantier du bestiaire, dans `main` depuis le 2026-12-17, fusionnée et taguée `v0.7.0`) : `devour` vise aussi un allié (`strongest`), mais parmi les seuls petits de son porteur ; il n'en fait pas un soutien.

**Complété le 2026-12-23 par [ADR-150](ADR-150-aider-tous-les-autres.md)** (vague 4 du chantier des biomes) : `allies` aide tous les autres ennemis à la fois, sans sélecteur, et ne fait pas de son lanceur un soutien.

### Contexte

Le Chaman orc soigne et renforce ses alliés (B239) : la première interaction d'un ennemi avec un autre,
que le langage des intentions ne savait pas écrire — un effet ne visait que le héros ou son lanceur. Le
Docteur de la peste pose deux altérations sur un même coup (B243, B244), au-delà des deux effets
d'ADR-127. Le tier 4, ouvert en donnée depuis la vague 7 (acte 16, 13 en élite), attendait ses six
ennemis, dont les sprites étaient livrés (PR #82).

### Décision

1. **La cible `ally` et son sélecteur** (A1 à A3 ; B239). Une troisième valeur de
   `EnemyEffectTarget`, qui **exige** une clé `select` — refusée sur toute autre cible :
   `{"rule": "most_wounded" | "strongest", "minLost": n}`. Le sélecteur est un modèle neutre,
   `TargetSelector` (`lib/models/data/target_selector.dart`), qui classe des `EnemyInstance`.
   `most_wounded` : la plus grande part de PV perdue, `minLost` (1 à 99, en % des PV max) facultatif ;
   `strongest` : le plus gros coup effectif (`damage` × `hits`, Puissance comprise) de la liste courante
   du candidat, `minLost` refusé. À égalité, le plus à gauche. **Un allié** est un autre ennemi du
   plateau, jamais de la réserve, à PV > 0, **qui n'est pas un soutien** (A9) : deux soigneurs ne
   tiennent pas un combat sans fin.

2. **Ce qu'un effet vers un allié peut être** (A4, A11 ; B241). Deux lignes de `castable`, en tête et
   seules dans leur intention : `heal` → `ally`, une stratégie neuve (`HealAllyStrategy`, PV + valeur,
   bornés aux PV max, rien sans cible ni sur une cible à 0 PV) ; `apply_status` `might` → `ally`
   (`ApplyStatusStrategy`, source = le lanceur, une entrée distincte de la Puissance propre de la cible).
   Un soin ne fait reculer aucune phase.

3. **Les familles** (A5, A6, A12 ; B241). Une ligne de `families` porte la cible : le soin suit la
   famille **PV**, la Puissance donnée la famille **attaque** ; celle qu'un ennemi se donne reste douce.
   La valeur est celle du lanceur (son m, son ratio de nœud, champion compris), jamais celle de la cible.

4. **Quand la cible se lit** (A7, A10, A13 ; B239, B171). **À l'annonce** : `rollIntent` écrit
   `EnemyInstance.intentTargetId` pour une intention qui porte un effet `ally`, nulle sinon. **À chaque
   écriture de l'état**, `SupportRules.settle` (`lib/game/systems/support_rules.dart`, appelé par le
   setter de `state` après `PhaseRules.settle`) redésigne la cible d'un soutien si elle est absente, à
   0 PV ou nulle, par la même règle **sans son seuil** — l'intention annoncée se joue même si son motif
   a disparu. Sans aucun allié, l'action est dépensée et l'effet se perd. `intentTargetId` ne se
   sauvegarde pas : un combat ne l'est jamais.

5. **La condition `has_target`** (A8). Tient si le sélecteur de l'effet `ally` trouve une cible, seuil
   compris ; refusée sur une intention sans effet `ally`, et mêlée à `can_summon` dans une même liste.

6. **Trois effets** (A15 ; B243, B244). `EnemyIntent.maxEffects` vaut 3 : le deuxième et le troisième
   sont deux `apply_status` → héros à durée, de statuts distincts ; le reste est refusé.

7. **Ce que le joueur lit** (A17 à A24, A27 ; **B240, B266 à B268**). Un genre neuf,
   `IntentKind.heal` (cœur rose, « Soin : +113 ») ; le renfort à la pastille de Puissance d'aujourd'hui ;
   **la marque** — un médaillon à droite de la barre de PV de la cible, à la couleur de la pastille,
   grise si le soutien est gelé, un par soutien, cachée pendant la sélection du champion
   (`IntentPips.supportMarks`, `EnemyStackLayout.supportMark`, `SupportMarkPainter`) ; **la pastille
   « +N »** grise, sans icône, après deux pastilles ; l'infobulle et la fiche nomment la cible par son
   nom nu, et la fiche dit la règle du soutien. Aucun effet animé (B248).

8. **Les outils** (A25, A26). L'éditeur suit `select.rule` ; le debug n'a rien de neuf.

9. **Les six ennemis du tier 4** (B1 à B13 ; B237, B238, B242, B243). Élémentaires de feu, de givre et
   de foudre, Chevalier spectral (`pierce` 100), Chaman orc (soin `most_wounded` à 25 %, Puissance
   `strongest`, Coup de bâton), Docteur de la peste (le Miasme à trois effets) ; une place chacun,
   `baseDamage` égal au plus petit coup unique. 29 ennemis.

### Preuves dans le code

- `lib/models/data/target_selector.dart`, `lib/game/systems/support_rules.dart` (nouveaux).
- `lib/models/enemy_intent.dart` (`maxEffects`, `EnemyEffectTarget.ally`, `IntentCondition.hasTarget`,
  les deux lignes de `castable`) ; `lib/models/enemy_instance.dart` (`intentTargetId`, la famille lue
  avec la cible).
- `lib/game/controllers/combat_controller.dart` (le setter de `state`, `rollIntent`) ;
  `lib/game/services/enemy_effects/enemy_effect_strategies.dart` (`HealAllyStrategy`).
- `lib/models/data/encounter_rules_data.dart`, `assets/data/encounters.json` (deux lignes `ally`).
- `lib/game/systems/intent_texts.dart`, `lib/game/systems/ornament_layout.dart`,
  `lib/game/components/entities/enemy_crest.dart`, `lib/game/components/widgets/ornament_paint.dart`,
  `lib/ui/widgets/hud/enemy_sheet_view.dart`.
- Les six dossiers sous `assets/data/enemies/` ; tests : `test/unit/support_rules_test.dart`,
  `test/unit/enemy_intent_test.dart`, `test/unit/combat_controller_test.dart`,
  `test/encounter_system_test.dart` (le tier 4 livré se tire dès son ouverture).

### Conséquences

- Le sélecteur est neutre : une carte ou un ennemi qui viserait « le plus blessé » des ennemis du
  héros le réutilisera. `random` n'est pas construit.
- Les PV d'un soutien ne remontent jamais : ce que le héros lui ôte est acquis.
- **Laissés ouverts** (compte rendu §2.2 et §4) : le seuil `minLost` ne décide rien hors `has_target`
  (à refuser en donnée le jour d'un soutien non conditionnel) ; le médaillon peut toucher son voisin à
  cinq ennemis (au cahier des tests manuels) ; un soin d'ennemi n'entre pas au journal de run, comme le
  vol de vie ; une Puissance de 99 tours vieillit à 98 (`tickStatuses`, antérieur, à la file de
  `docs/ROADMAP.md`).
- Toutes les valeurs des six sont de départ (B215), à calibrer avec le journal.
