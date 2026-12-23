---
description: How an enemy chooses its intent (P-05 wave 5) — two optional intent keys, "weight" (an integer ≥ 1) and "when" (a named condition), from which the mode is deduced (IntentMode: cycle by default, weighted when every intent carries a weight, conditional when every intent but the last carries a when), any mix refused at load time; one condition, can_summon, read on the enemies' board at draw time; the weighted draw reads a Riverpod die, intentRandomProvider, seeded by tests; an announced intent never changes; the enemy sheet states the rule under the intent's sentence, each option at the instance's effective value, options named by an optional bilingual intent name (name_fr / name_en) read by that rule alone, the summoned enemy named by its root plural keys (name_plural_fr / name_plural_en), required by the registry for a can_summon summon; completes ADR-124
---

# ADR-130 — Le Choix d'Intention

### Statut

✅ Accepté — 2026-12-04 (P-05, le bestiaire ; décisions du propriétaire **B166**, **B171** et **B180**
au [cadrage](../../docs/possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md), §1.16 et §1.17 —
« Tout recommandé » ; avec B68, B70 et B141, qu'elles tranchent ou bornent). **Vague 5 du
[chantier du bestiaire](../../docs/chantiers/chantier_bestiaire/README.md), le tier 2, livrée sur la branche
`feat/v0.6.5-bestiaire-tier-2` le 2026-12-04 ; testée et validée par le propriétaire le 2026-12-04,
fusionnée dans `main` le 2026-12-04 par la PR #67 (`68ab6834`), taguée `v0.6.5` sur ce commit, CI de
`main` et release vertes — close, constatée le 2026-12-04.** [Spec](../../docs/superpowers/specs/2026-12-03-p05-bestiaire-tier-2-design.md)
(arbitrages A26 à A29, §4.3, §5.6, §6.4 ; P1 tranchée par B180) ;
[plan de la partie 1](../../docs/superpowers/plans/2026-12-04-p05-bestiaire-tier-2-partie-1.md) (D13 à
D16) ; [compte rendu](../../docs/superpowers/reports/2026-12-04-bestiaire-vague-5-compte-rendu.md) (S3,
S5, S6). Livré avec les mécanismes du tier 2, [ADR-129](ADR-129-les-mecanismes-du-tier-2.md), dans les
mêmes commits. Leurs motifs ne se recopient pas ici.

**Complète [ADR-124](ADR-124-le-langage-des-intentions.md)** : le format d'une intention n'admettait
qu'`effects`, et le cycle fixe était le seul mode — la branche de tirage au hasard qu'ADR-124 avait
supprimée revient, pondérée et déclarée. ADR-124 ne change que de Statut.

**Complété le 2026-12-05 par [ADR-131](ADR-131-les-phases-d-un-ennemi.md) et
[ADR-132](ADR-132-le-coup-percant-et-les-ennemis-du-tier-3.md)** (livrés sur la branche
`feat/v0.6.6-bestiaire-tier-3`, en attente du test, de la PR, de la fusion et du tag du propriétaire) :
le mode se déduit par liste, racine et phases (`intentModeAt`, ADR-131) ; la règle à `max` 1 a sa
phrase, « Invoque s'il n'a pas de Squelette ; sinon, … », et le Squelette ses pluriels (ADR-132) — le
test qui fige « fewer than one rats » reste, sur la clé générale, qu'un invocateur à `max` 1 ne lit
plus.

**Complété le 2026-12-12 par [ADR-138](ADR-138-le-soutien-et-les-ennemis-du-tier-4.md)** (vague 8 du chantier du bestiaire, dans `main` depuis le 2026-12-13, fusionnée et taguée `v0.6.8`) : une seconde condition, `has_target`, tient si le sélecteur de l'effet `ally` trouve une cible.

**Amendé le 2026-12-15 par [ADR-139](ADR-139-les-degats-differes-l-elan-et-la-marque.md)** (vague 9 du chantier du bestiaire, dans `main` depuis le 2026-12-16, fusionnée et taguée `v0.6.9`) : le nom d'une intention est le titre de son infobulle quand elle n'est qu'un élan (B286), par exception à B180 ; partout ailleurs, il reste à la fiche.

**Complété le 2026-12-17 par [ADR-140](ADR-140-les-boss.md)** (vague 10 du chantier du bestiaire, dans `main` depuis le 2026-12-17, fusionnée et taguée `v0.7.0`) : `skipUnless: can_summon` saute une intention d'un cycle quand elle ne peut rien — le cycle et la condition se mêlent dans une même liste.

**Amendé le 2026-12-23 par [ADR-150](ADR-150-aider-tous-les-autres.md)** (vague 4 du chantier des biomes) : `skipUnless: has_others` ; et une exception à B171 — annoncée, une aide à tous les autres qui n'a plus personne à aider est remplacée aussitôt, tant que les ennemis n'ont pas agi.

### Contexte

Deux ennemis du tier 2 ne jouent pas un cycle fixe (B166) : le Rat alpha invoque tant qu'il a moins de
deux rats, sinon il mord ; le Loup des ombres mord deux fois ou frappe d'un croc, au hasard. Le joueur
doit lire l'intention annoncée comme toute autre, et comprendre la règle sans qu'elle s'affiche sur la
pastille (B171). La maquette acceptée de cette règle nommait les intentions (« Morsures », « Croc ») et
le pluriel de l'invoqué (« deux rats ») : rien dans le format ne le permettait (P1, B180).

### Décision

1. **Deux clés d'intention, et le mode se déduit** (B166 ; A26). Une intention admet `effects`, et
   désormais `weight` (un entier ≥ 1) ou `when` (une condition nommée). `EnemyData.intentMode` rend
   `IntentMode` : **`weighted`** si toutes portent `weight`, **`conditional`** si toutes sauf la dernière
   portent `when`, **`cycle`** si aucune ne porte rien — le défaut, inchangé pour tout ennemi existant.
   Refusés au chargement : un `weight` sur une partie seulement, `when` sur la dernière, `weight` et `when`
   sur un même ennemi, une condition inconnue.

2. **Une condition, `can_summon`** (B166, A27). `IntentCondition.canSummon` tient si l'intention contient
   un `summon`, que l'ennemi a moins de `max` invoqués vivants et que le plateau compte moins de six
   ennemis — deux états des ennemis, **jamais celui du héros**. Le refus : `can_summon` sur une intention
   sans `summon`. Le nombre n'est pas réécrit dans la condition : il est celui de l'invocation.

3. **Le tirage** (A28 ; D13, D14). `CombatController.rollIntent(enemy, board:)` : en cycle,
   `intents[intentStep]` puis le pas suivant ; pondéré, **un seul jet** sous la somme des poids,
   l'intention dont l'intervalle cumulé dans l'ordre du fichier le contient, le pas inchangé ; sous
   condition, la première dont la condition tient sur le plateau, sinon la dernière. **Le dé est
   `intentRandomProvider`**, un `Provider<Random>` que les tests remplacent par une graine, sur le
   précédent de `deckRandomProvider`. **Le plateau du tirage est celui où l'ennemi arrive** : à
   l'ouverture, les entrants ; à l'entrée depuis la réserve, `[...restants, ...entrants]`, lui compris
   (S3) ; à l'invocation et au debug (`spawnEnemy`, S5), le plateau d'arrivée ; à la fin de la phase
   ennemie, l'état courant. Un alpha entré sur un plateau de six n'annonce donc pas une invocation sans
   effet.

4. **Une intention annoncée ne change plus** (B171). Elle se lance telle qu'annoncée, même si son motif
   a disparu pendant le tour du héros : une invocation sans place ne fait rien (les gardes d'ADR-129).

5. **Ce que le joueur lit** (B171, B180 ; A29). La pastille, l'infobulle et la phrase sont celles de
   toute intention, **sans marque**. **La fiche dit la règle**, une ligne sous la phrase de l'intention,
   chaque option à la **valeur effective de l'instance** (`effectiveEffect`, meute comprise) :
   « Choisit au hasard : Morsures 3×2 (2 chances sur 3) ou Croc 9 (1 sur 3). » ;
   « Invoque tant qu'il a moins de deux rats ; sinon, Morsure 6. » — « Morsure 8 » avec deux rats.
   Clés ARB `sheetIntentRuleWeighted`, `intentRuleOptionFirst`, `intentRuleOption`, `intentRuleOr`,
   `sheetIntentRuleConditional` ; le nombre en lettres par un `select` ICU sur une chaîne (« un »,
   « deux », « trois », sinon le chiffre), `flutter gen-l10n` refusant `=3` dans un `plural` (S6).

6. **Les clés de nom** (B180, P1). `name_fr` et `name_en` sur une intention, optionnelles, ensemble ou
   pas du tout, non vides (`EnemyIntent.nameOf`), **lues par la seule règle de la fiche** : une option
   nommée se lit « nom valeur », une option sans nom par le libellé de son genre. Seules les intentions
   qu'une règle cite les portent — celles du Loup (« Morsures » · *Bites*, « Croc » · *Fang*) et la
   morsure de l'alpha (« Morsure » · *Bite*). **Le pluriel de l'invoqué** : `name_plural_fr` et
   `name_plural_en` à la racine d'un `enemy.json`, optionnelles et ensemble, sans repli sur le singulier ;
   le registre (`resolveSummons`) lève une faute quand l'invoqué d'une intention `can_summon` ne les porte
   pas. Le Rat seul les écrit (« rats » · *rats*). « Brise-armure » et « Invocation » sont des genres, non
   des noms.

### Preuves dans le code

| Décision | Fichier |
|:---|:---|
| 1, 2, 6 | `lib/models/enemy_intent.dart` (`weight`, `when`, `IntentCondition`, `IntentMode`, `nameFr`, `nameEn`, `nameOf`), `lib/models/data/enemy_data.dart` (`intentMode`, `_checkIntentMode`, `namePluralFr`, `namePluralEn`) |
| 2, 3 | `lib/game/controllers/combat_controller.dart` (`rollIntent`, `_drawn`, `_holds`, `intentRandomProvider`), `lib/game/systems/pack_rules.dart` (`canSummon`, `hasRoomToSummon`), `lib/game/services/debug_actions.dart` (`spawnEnemy`) |
| 5 | `lib/ui/widgets/hud/enemy_sheet_view.dart`, `lib/game/systems/intent_texts.dart`, `lib/l10n/app_fr.arb`, `app_en.arb` |
| 6 | `lib/services/game_data_service.dart` (`resolveSummons`), `assets/data/enemies/loup_ombres/`, `rat_alpha/`, `rat/` |

Tests : `test/unit/enemy_intent_test.dart` (les clés admises et refusées, messages compris) ;
`combat_controller_test.dart` (le tirage pondéré sur graine, fréquences et suite exacte ; la condition à
l'ouverture, à l'entrée, en fin de phase, après une mort ; le cycle inchangé) ; `enemy_sheet_view_test.dart`
et `intent_texts_test.dart` (la règle, ses noms, ses valeurs effectives) ; `summon_test.dart` (la faute
du pluriel, levée par `resolveSummons`). Compte et analyse : ceux d'ADR-129.

### Conséquences

- **Le cycle fixe reste le cas par défaut** : aucun des onze ennemis d'avant n'écrit `weight` ni `when`,
  leur comportement est celui de `0.6.4`.
- **Une condition neuve** demande sa clé dans `IntentCondition`, sa branche dans `_holds`, et sa phrase
  de règle ; ne lire que l'état des ennemis reste la règle (B166).
- **Bornés à `0.6.5`** : le nom d'une intention dans la pastille, l'infobulle ou la phrase (P1 (b), non
  retenue) ; « un {summoned} » vaut pour les invoqués du programme connus, Rat et Squelette, tous deux
  masculins ; l'anglais de l'invocation pour `value` > 1 et la règle à trois options, écrits mais
  invisibles (O6).
- **Laissés pour plus tard** (compte rendu §4) : les `!` sur `weight` et le `firstWhere` sans repli, qui
  reposent sur le seul invariant du chargement ; le test de la règle conditionnelle qui fige « fewer than
  one rats », aucun invocateur n'ayant `max` 1.
