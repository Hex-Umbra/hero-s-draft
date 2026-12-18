---
description: The fixes from the owner's manual tests of the staging (P-05 bestiary, wave 3 bis, 30/11, 46 of 46 passed) — a hand card has one pose writer, CardComponent.animateToPose, which cancels its own previous pose effects even while they are still pending addition, because Flame only lists an added effect in children on the next tick and two relative MoveEffect.to / ScaleEffect.to started in the same frame add up (the hovered card overshot when the hand rose and vanished below the screen at a negative scale when it lowered); the resting hand grows from 0.5 to 0.8 of a hand card (B128 amends B109), its fan being the raised fan at that scale (radius 1.5 H r, centre H + 1.5 H r); the board crispness rule no longer reads the drawn resting hand but its own margin, a quarter of a hand card (BoardUnit.heroShadowClearance), so the B105 table is unchanged and the middle resting card covers the hero's feet on short windows; amends ADR-125 points 6 and 10
---

# ADR-126 — Les Retouches des Tests de la Mise en Scène

### Statut

✅ Accepté — 2026-11-30 (P-05, le bestiaire ; décision du propriétaire **B128** au
[cadrage](../../docs/possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md), §1.11, qui amende
B109). Nées des [tests manuels de la vague 3 bis](../../docs/superpowers/reports/2026-11-29-bestiaire-vague-3bis-tests-manuels.md),
joués le 30/11 (46 ✅ sur 46, défauts 1 et 2), sur la branche `feat/v0.6.3-langage-des-intentions` :
`dec0dfac`, `dde6be09`, note de version `4015d9df`. En attente de la PR, de la fusion et du tag du
propriétaire, avec la vague 3 entière. **Amende
[ADR-125](ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)**, ses points 6 et 10.

**Fusionné dans `main` le 2026-11-30 par la PR #64** (commit de fusion `6a4e8ee1`), avec la vague 3 entière, et tagué sur ce commit le même jour ; CI de `main` verte sur `1eabd370` et release verte — constaté le 2026-12-01 à la porte d'entrée de la vague 4 ([README du chantier](../../docs/chantiers/chantier_bestiaire/README.md), §4).

### Contexte

Au premier test de la main (T11), le propriétaire voit une carte survolée rester levée, trop grande,
puis disparaître quand la main se range. Un test monté le reproduit : la carte finit sous l'écran à
l'échelle −0,09. Quand la souris quitte la main, `lowerHand` → `layoutHand` ajoute ses effets de pose à
chaque carte, puis le `refreshHover` imbriqué fait `setHoveredCard(null)`, qui retirait les effets de
l'ancienne carte survolée **par `children`** — or Flame n'y range un effet ajouté qu'à la frame suivante.
Les deux `MoveEffect.to` et `ScaleEffect.to`, relatifs à leur départ, s'additionnaient ; à la remontée,
la carte survolée dépassait de même sa pose de 82 px. Au même test, le propriétaire trouve la main au
repos trop petite, et choisit ×0,8 sur quatre maquettes.

### Décision

1. **Un seul écrivain de la pose d'une carte en main.** `CardComponent.animateToPose`
   (`lib/game/components/card_component.dart`) pose la place, l'angle et l'échelle, et retire d'abord
   les effets de la pose précédente qu'il garde lui-même (`_poseEffects`), **montés ou encore en attente
   d'ajout** — `removeFromParent` retire de la file un enfant en attente —, puis ceux de `children`.
   `LayoutSystem.layoutHand` et `CardAnimationSystem` (survol, focalisation) passent par lui ou par
   `clearEffects`, qui l'annule aussi.

2. **La main au repos à ×0,8, l'écart à la même échelle (B128).** `restingHandScale` = 0,8
   (`hand_geometry.dart`) ; `restingHandPoses` est l'éventail remonté à cette échelle : rayon
   `1,5 H · r`, centre `(W/2, H + 1,5 H · r)` — à 0,5, le cercle d'avant (0,75 H, 1,75 H). La carte du
   milieu reste centrée sur le bord bas : 93 px visibles en 1080p au lieu de 58.

3. **La netteté du plateau garde sa propre marge.** `BoardUnit.of` ne lit plus la main dessinée : l'ombre
   du héros, posée à `n`, doit garder `heroShadowClearance` — le quart d'une carte en main, ce que
   dépassait la main à 0,5 — au-dessus du bord bas. La table de B105 ne bouge pas (limite à 998 px,
   985 lissé, 1009 net) ; **la carte du milieu au repos passe devant les pieds du héros** sur les
   fenêtres de 998 à 1033 px de haut (22 px en 1009, 32 px à 998), ce que B128 accepte.

### Preuves dans le code

- `test/unit/hand_pose_animation_test.dart` (neuf) : un jeu monté, la souris qui quitte la carte
  survolée et la main qui remonte sous elle — chaque carte finit à sa pose ; rouge avant le point 1.
- `test/unit/hand_geometry_test.dart` : l'éventail au repos à 0,8 et son écart à l'échelle de
  l'éventail remonté ; `test/unit/board_unit_test.dart` : la marge de l'ombre, et la main agrandie qui
  ne lisse pas le plateau en 1009.
- `lib/game/systems/layout_system.dart`, `lib/game/systems/card_animation_system.dart`,
  `lib/game/systems/board_unit.dart`. Le schéma du tutoriel lit la même constante et suit (T41).

### Conséquences

- ✅ Une pose demandée deux fois dans la même frame ne s'additionne plus, quel qu'en soit l'appelant.
- ⚠️ Les autres effets d'une carte (jeu, annulation, tremblement) se retirent encore par `children` :
  même angle mort si deux d'entre eux partaient dans la même frame — aucun cas vu aux tests.
- ⚠️ Sur une fenêtre basse, la main au repos couvre les pieds et l'ombre du héros.
- Le bug du point 1 n'a jamais existé dans une version publiée : la note `0.6.3` ne l'annonce pas.
