---
description: Helping every other enemy (biomes wave 4; M76, M85) — the allies target (armor or Might to all other living enemies, no selector, does not make its caster a support), skipUnless has_others, and the exception to B171 - an announced intent that has nobody left to help is replaced at once, only before enemies act
---

# ADR-150 — Aider Tous les Autres, et l'Aide qui n'a Plus Personne

### Statut

✅ Accepté — 2026-12-23 (P-12, les biomes ; décision du propriétaire **M76** au
[cadrage](../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), §3). **M85, l'exception
à B171, a été prise en continu, sur recommandation, et validée par le propriétaire le 2026-12-23**
([décisions](../../docs/chantiers/chantier_biomes/spec/vague_4_enfers_decisions_continu.md)). Vague 4 du
[chantier des biomes](../../docs/chantiers/chantier_biomes/README.md), livrée avec
[ADR-149](ADR-149-les-tetes-la-loi-et-les-contrats-les-boss-des-enfers-en-donnee.md).

**Complète [ADR-138](ADR-138-le-soutien-et-les-ennemis-du-tier-4.md)** (une aide sans choix de cible) **et
[ADR-124](ADR-124-le-langage-des-intentions.md)** (la cible `allies`). **Amende
[ADR-130](ADR-130-le-choix-d-intention.md)** : B171, une intention annoncée ne change plus, a une exception.
Les trois ne changent que de Statut.

### Contexte

La Veilleuse couvre les deux autres têtes, la Hurleuse les renforce. `ally` ne vise qu'un ennemi, choisi, et
fait de son lanceur un soutien, que les autres soutiens ne visent pas. Et M76 veut qu'une tête restée seule
frappe à chaque tour : par B171, celle qui avait annoncé son hurlement l'aurait poussé dans le vide.
Trancher deux têtes le même tour aurait offert un tour sans danger.

### Décision

1. **`allies` vise tous les autres ennemis vivants**, sans `select`. Deux effets : `armor` et
   `apply_status` `might`, en tête et seuls.
2. **Il ne fait pas de son lanceur un soutien** : la Hurleuse reçoit l'Armure de la Veilleuse.
3. **`skipUnless: has_others`** saute l'intention d'un cycle quand aucun autre ennemi ne vit. Admis sur une
   aide `allies` seulement.
4. **L'exception à B171** : annoncée, puis privée d'alliés **avant que les ennemis agissent**, l'intention
   est remplacée aussitôt par la suivante de son cycle. Pendant leurs actions, elle ne fait rien.
   `can_summon` et `has_target` ne changent pas.

Écartée : laisser l'intention se perdre, la lecture de B171 à la lettre.

### Preuves dans le code

| Décision | Fichier |
|:---|:---|
| 1, 2 | `lib/game/services/enemy_effects/enemy_effect_strategies.dart`, `lib/game/systems/support_rules.dart` (`othersOf`) |
| 3 | `lib/models/enemy_intent.dart` |
| 4 | `lib/game/controllers/combat_controller.dart` (`_withoutLostOthers`) |

Tests : `test/unit/allies_test.dart`.

### Conséquences

- **C'est la deuxième exception à B171**, après `cutsIntent`
  ([ADR-147](ADR-147-l-abri-le-sac-et-la-porte-les-boss-du-donjon-en-donnee.md)). Les deux ont la même borne :
  jamais une fois que les ennemis agissent.
- **Un ennemi ordinaire peut porter `allies`** dès aujourd'hui, sans code.
- **Ouvert** : une liste dont toutes les intentions sont `has_others` n'est pas refusée au chargement, alors
  que son porteur, seul, n'aurait rien à jouer.
- La règle : [`_rules/02-5-5`](../_rules/02-5-5-les-mecanismes-des-boss-des-enfers.md).
