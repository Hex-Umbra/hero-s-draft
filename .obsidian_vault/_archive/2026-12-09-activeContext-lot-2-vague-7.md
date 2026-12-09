# Rotation de `activeContext.md` — 2026-12-09 — lot 2 de la vague 7

Sortis de `../_memory_bank/activeContext.md` le **2026-12-09**, à la **livraison sur branche du lot 2 de la
vague 7 du bestiaire** (P-05, la difficulté sans budget, B229 à B233 : `feat/v0.6.7-difficulte`, en
attente du test, de la PR, de la fusion et du tag du propriétaire —
[ADR-136](../_adr/ADR-136-la-difficulte-sans-budget.md)). La FIFO à trois livraisons fait sortir la plus
ancienne :

- **la livraison n° 3, la vague 6 du bestiaire** (le tier 3), close depuis le 2026-12-05 (PR #73, tag
  `v0.6.6`) — ses ADR, [ADR-131](../_adr/ADR-131-les-phases-d-un-ennemi.md) et
  [ADR-132](../_adr/ADR-132-le-coup-percant-et-les-ennemis-du-tier-3.md), la gardent ;
- **la réserve « Ce que la vague 6 laisse ouvert »**, que ses ADR gardent.

Textes conservés tels quels.

---

## La réserve « Ce que la vague 6 laisse ouvert »

- **Ce que la vague 6 laisse ouvert**, consigné dans [ADR-131](../_adr/ADR-131-les-phases-d-un-ennemi.md)
  et [ADR-132](../_adr/ADR-132-le-coup-percant-et-les-ennemis-du-tier-3.md) (Conséquences) et au
  [compte rendu](../../docs/superpowers/reports/2026-12-05-bestiaire-vague-6-compte-rendu.md) §2.2, §2.3
  et §4 : **le prix de l'Orc** — 81,9 à B193, 75,9 au code (L1), B193 corrigée au cadrage
  le 05/12 ; **gardés tels quels** (S9) — A4 tenu par convention, la règle du seuil écrite aussi
  dans le debug, l'icône d'une pastille perçante portée sans être dessinée, la ligne de phase sous
  règle qui répète la règle ; **bornés à la vague 6** — « pas de {invoqué} » sans élision (S6), aucun coup
  perçant suivi d'un complément (S4) ; **au cahier manuel** — l'encoche, le cri, l'icône et le sprite
  éveillé, la fiche ouverte au passage, le coup double qui franchit puis tue (rien ne se montre), le
  canevas de l'Orc passé à 318 × 346 (S12) ; quelques images de « En rage » sur un ennemi tué au
  passage, fiche ouverte (S7). `enemy_intents_panel.dart`, cité par la fiche, n'existe plus (B108).

## La livraison n° 3

3. **Bestiaire, vague 6 — le tier 3** (2026-12-05, branche `feat/v0.6.6-bestiaire-tier-3`, ouverture
   `061f935e` sur `main` à `439abf53` ; fichier de lot `17b59721` → `dfefadba`, arrêt levé `f9cd557a`,
   partie 1 `af633dcb` → `efb9e1cc`, tâches de la partie 2 `e949767b`, partie 2 `26cb9df0` → `67d664f7`,
   compte rendu `e63cbc0f` et `482f19e6`, note de version `198e97f1` — testée et validée par le
   propriétaire le 05/12 (11 sur 11), **fusionnée dans `main` le 05/12 par la PR #73 (`1ccc4791`),
   taguée `v0.6.6` — close, constatée le 05/12**) — **la rage et l'éveil.** **Les phases** (B185, B188, B189,
   B193 à B196) : une clé `phases` à côté de la racine `intents`, chaque phase son seuil `below`, sa
   liste (tout mode), son icône, trois paires de textes, un sprite au besoin ; le seuil
   `PV × 100 < below × PV max`, une fois, sans recul, jamais sur un coup mortel ; **un seul point de
   décision**, `PhaseRules.settle` dans le setter de `state` de `CombatController` ; **l'intention
   annoncée se joue**, la liste neuve au tirage suivant ; une phase paie +6 ; l'encoche des seuils
   devant, le cri orange, l'icône de phase après les traits, la ligne de phase dans la fiche, le sprite
   remplacé sur place (`wearSprite`) ; « Passer le seuil » au debug, les listes de l'éditeur sous
   `phases[]`. **Le coup perçant** (`pierce`, B169, B197) : la part ignorée de l'armure ne protège ni
   ne s'use, *Ferveur* nourrie de la seule armure consommée, +6, une pastille « Attaque perçante » à
   icône propre (`PierceGlyph`). **La règle à `max` 1** : « Invoque s'il n'a pas de Squelette ;
   sinon, Trait d'ombre 7. » (B190), le Squelette et ses pluriels. **Six ennemis neufs** —
   `squelette_faucheuse`, `necromancien_novice`, `chevalier_dechu`, `sorciere_marais`, `ogre_bourrin`,
   `gargouille_animee` — et l'Orc gardé, son sprite réexporté ; huit sprites. Un arrêt à la relecture
   sur cinq questions P, levé le même jour (B194 à B198) ; un tour de vérification, 0/2/5/3 ; neuf
   tâches, revue par tâche aux tâches 2 et 5 seules. **2521 tests** (2465 à l'ouverture, 2516 après la
   partie 1), `dart analyze` propre, **23 ennemis** (**vérifié le 2026-12-05**, sur la branche à
   `198e97f1`) — [ADR-131](../_adr/ADR-131-les-phases-d-un-ennemi.md), qui complète ADR-124 et
   ADR-130, et [ADR-132](../_adr/ADR-132-le-coup-percant-et-les-ennemis-du-tier-3.md), qui complète
   ADR-124, ADR-129 et ADR-130. *Sa release `v0.6.6`, verte et publiée, et la CI de `main` verte sur
   `9d4fd554`, constatées le 07/12 à la porte d'entrée de la vague 7.*
