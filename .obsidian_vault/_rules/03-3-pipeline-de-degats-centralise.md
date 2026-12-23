### 3.3. ⚔️ Pipeline de Dégâts Centralisé

Le calcul de tous les dégâts physiques et magiques du jeu (cartes offensives du joueur et intentions d'attaque des ennemis, plus le combat simulé du tutoriel) est unifié sous un pipeline de calcul unique représenté par le service `DamagePipeline.calculate` (`lib/game/services/damage_pipeline.dart`).

Le calcul s'exécute de façon déterministe selon les étapes successives suivantes :

0. **Esquive (Défenseur)** — vague 4 du bestiaire, fusionnée dans `main` le 2026-12-02 par la PR #66 ([ADR-127](../_adr/ADR-127-les-mecanismes-du-tier-1.md)) : `DamagePipeline.dodges(chance)`, un jet **par coup**, avant `calculate`, qui ne change pas ; la chance se lit sur le trait d'esquive du défenseur (`EnemyTraitRules.dodgeChance`, 0 sans lui), rien n'est tiré sous 1 %. Un coup esquivé n'existe pas : ni dégâts, ni coup de Foudre noté, ni critique, ni riposte, ni part du vol de vie de *Vampirique* ; sur la cible d'une carte, il ne ricoche pas, et une éclaboussure sur un esquiveur a son propre jet (B145) ; ce que la carte pose ensuite sur lui ne se pose pas (B138, le registre des coups — [`_patterns/03-4`](../_patterns/03-4-effectresolver-resolution-d-effets-de-cartes.md)). Seul le coup du héros l'appelle : le héros n'a pas de trait. Le Poison et le Feu ne passent pas par le pipeline et ne s'esquivent pas.
1. **Dégâts Initiaux** : le pipeline reçoit des dégâts **où la Puissance est déjà comptée** — il n'en ajoute aucune (`damage_pipeline.dart`, re-lu le 2026-11-27 ; l'ancienne formule « dégâts de base + Force » de cette étape était fausse). La Puissance du héros s'ajoute **par coup** dans `DamageEffectStrategy`, orientée par le type de la carte (`damageBonusFor`, part par coup `mightPerHit`) ; celle d'un ennemi est déjà dans la valeur effective de son effet `damage` (`EnemyInstance.effectiveEffect`, ci-dessous).
2. **Faiblesse (Attaquant)** : Si l'attaquant possède l'altération d'état `weakness`, les dégâts sont réduits de **25 % par point, 2 points au plus**, puis arrondis — le barème proportionnel ([`_rules/04-00`](04-00-alterations-d-etat-statuts.md) §4.4), par `DamagePipeline.weakened`, que la pose d'une marque lit aussi.
   - **2 bis. Héros gelé (Attaquant)** — vague 7, fusionnée dans `main` le 2026-11-18 par la PR #55 ([ADR-117](../_adr/ADR-117-les-charges-elementaires.md)) : si la rupture du Gel de l'attaquant est active (`ChargeRules.weakenPercent`), le résultat de l'étape 2 perd encore **50 %**, au même arrondi — sans s'additionner à la Faiblesse : 8 dégâts, 1 Faiblesse et gelé font 8 → 6 → 3. Seul le héros gelé est concerné : un ennemi gelé n'attaque pas.
3. **Jet de Coup Critique (Attaquant)** : Effectue un jet probabiliste basé sur la chance de coup critique effective (`effectiveCritChance`) de l'attaquant, **plus le bonus de critique de la carte jouée** (`critChanceBonus`, 0 par défaut : la rune *Précis* le remplit, 5 points par niveau ; les ennemis et le tutoriel passent 0 — [ADR-106](../_adr/ADR-106-fusion-egale-forge.md)). S'il réussit :
   - Les dégâts sont multipliés par le multiplicateur de critique de l'attaquant (`critMultiplier`, par défaut `1.5`).
   - Le drapeau d'état temporaire `lastActionWasCrit` est assigné à `true` sur les statistiques de l'attaquant (`EntityStats`), servant de source de vérité pour déclencher les tremblements de caméra renforcés, les flashs dorés et les animations de particules physiques sur la couche graphique Flame.
4. **Foudre (Défenseur)** : depuis la vague 7, la charge de Foudre du défenseur ajoute son bonus à chaque coup (`ChargeRules.hitBonus`) — **+1 par point** sous le seuil, **+2 par point** une fois chargé ([`_rules/04-00`](04-00-alterations-d-etat-statuts.md) §4.5) ; elle remplace l'Électrocution, qui ajoutait sa valeur brute. Chaque coup note son bonus sur le défenseur, pour que l'écran l'affiche coup par coup.
5. **Vulnérabilité (Défenseur)** : Si le défenseur possède l'altération `vulnerable`, tous les dégâts reçus sont amplifiés de **25 % par point, 4 points au plus**, puis arrondis (§4.4 de la même fiche) — le bonus de Foudre compris.

Le pipeline reçoit le catalogue des charges (`charges:`). **Les dégâts du Feu n'y passent pas** : comme le Poison, ils se résolvent au tour du porteur, l'Armure absorbe, sans Vulnérable, critique ni Faiblesse. **La marque non plus** (vague 9 du bestiaire, [ADR-139](../_adr/ADR-139-les-degats-differes-l-elan-et-la-marque.md)) : son montant, figé à la pose, a déjà compté l'acte, la Puissance et la Faiblesse du lanceur ; à l'échéance, l'Armure puis les PV, et rien d'autre ([`_rules/02-5-1`](02-5-1-mecanismes-des-ennemis.md)).

Depuis le lot 1 de P-44 (vague 5), une carte à plusieurs coups passe chaque coup par ce pipeline, et l'absorption qui suit lit la rune *Perforant* (`takeDamage(armorPiercePercent:)`) — [`_rules/03-14`](03-14-couts-combines-croissance-et-multi-coups.md) §3.14.3.

Ce pipeline de calcul centralisé élimine toute duplication mathématique ou risque de divergence entre les dégâts infligés par le joueur et ceux portés par les ennemis.

**Après le coup** (vague 4 — [ADR-127](../_adr/ADR-127-les-mecanismes-du-tier-1.md)) :

- **La riposte** se résout dans le coup du héros (`DamageEffectStrategy._strike`), une fois les dégâts
  écrits : si le pipeline a rendu au moins 1 dégât, absorbé par l'Armure ou non (B133), si le porteur
  est encore vivant, relu après l'écriture (B135), un jet de sa chance par coup (B132) ; réussi, son
  effet — un statut ou une charge sur le héros — passe par l'interprète côté ennemi, avant l'effet
  suivant de la carte, l'écho, les passifs et les reliques. Un coup suivant de la même carte voit la
  charge posée. Elle ne porte aucun dégât : la carte se résout jusqu'au bout.
- **Le vol de vie d'un ennemi** (`lifesteal` → `self`) lit les **PV que le héros a perdus** sous le coup
  qui le précède, lus avant et après `RunController.takeDamage` — l'Armure absorbée ne compte pas, à la
  différence du vol de vie du héros, qui compte les dégâts du pipeline. La demie vers le haut (B140).

**L'intention effective d'un ennemi** — vague 3 du bestiaire, fusionnée dans `main` le 2026-11-30 par
la PR #64 ([ADR-124](../_adr/ADR-124-le-langage-des-intentions.md)) :
`EnemyInstance.effectiveEffect` donne la valeur jouée **et** affichée de chaque effet d'une intention ;
`effectiveIntent` l'applique à chacun. Sur un effet `damage` de valeur `v`, avec `M` la Puissance
d'apparition (`stats.might`) et `M'` la Puissance de combat (`stats.effectiveMight`) :

```
multiplicateur = baseDamage > 0 ? M / baseDamage : 1
valeur         = max(M', round(v × multiplicateur) + (M' − M))
```

Tout autre effet d'une intention garde sa valeur écrite — l'Armure, la Puissance et, depuis la vague 4, la dose d'un statut ou d'une charge, le pourcentage d'un vol de vie, l'or d'un larcin ; depuis la vague 5, le retrait d'un Brise-armure (B181) et le nombre d'une invocation. Cette valeur est l'`initialDamage`
que `StrikeHeroStrategy` passe au pipeline : le joueur lit à l'écran ce qu'il subira, hors critique et
hors Vulnérable. **Le Gel n'y entre pas** depuis la vague 7 : un ennemi gelé ne fait rien, ses pastilles
sont barrées.

> [!IMPORTANT]
> **Depuis la vague 7 du bestiaire, dans `main` depuis le 2026-12-09**
> ([ADR-134](../_adr/ADR-134-le-moteur-de-la-difficulte.md), A17 à A22), **chaque effet suit sa famille**,
> lue dans la table `families` de `assets/data/encounters.json`, seule source, par type de `castable`
> (et `statusId`) et par champ. Le **m** est posé sur l'instance — la force tirée du niveau, du tier voulu et
> de l'acte, × le nœud, × le poids du champion ([ADR-143](../_adr/ADR-143-la-difficulte-par-niveau.md)) — ;
> **k** compte les crans atteints à l'acte même, au-dessus de ceux du tier naturel de l'ennemi
> ([`_rules/02-6`](02-6-equilibrage-hybride-budget-de-menace-et-reser.md) §5 et §6).
> - **La hausse d'un promu** multiplie les familles attaque et PV, en un seul arrondi, d'un facteur à
>   chacune par tier gravi ; les familles amortie et douce ne la prennent pas.
> - **Famille attaque** — arrondi(valeur × m × ratio d'attaque du nœud), au moins 1 : la valeur de
>   `damage` (B226, le playtest du 08/12). Le ratio se lit dans `attackRatios` : **1 au combat,
>   0,8 à l'élite** ; ce produit est le **coefficient d'attaque** de l'instance. Depuis la vague 8
>   ([ADR-138](../_adr/ADR-138-le-soutien-et-les-ennemis-du-tier-4.md)), aussi la Puissance donnée à un allié ; depuis la vague 9, la valeur de la marque.
> - **Famille PV** — arrondi(valeur × m), au moins 1 : la valeur de `armor`, de `break_armor` et, depuis la vague 8, du soin vers un allié (`heal` → `ally`), puis, depuis la vague 9, du soin de soi (`heal` → `self`). Une ligne de `families` porte la cible : la valeur est celle du lanceur, jamais de la cible.
> - **Famille amortie** (`damped`) — arrondi(valeur × m^exposant), au moins 1 : la valeur du Poison et du
>   Feu, riposte du Slime de braise comprise (B227, le troisième playtest du 08/12). L'exposant se lit dans
>   `damping.exponent` : **0,5**, soit √m ; à 1, la famille vaut la famille PV. Le ratio d'attaque ne s'y
>   applique pas. Une Araignée à m ≈ 8,5 (la championne de l'acte 4 du playtest, sous le budget) pose 3 Poison par
>   morsure, et non 9.
> - **Famille douce** — valeur + k : la valeur du Gel, de la Foudre et de la Puissance qu'un ennemi se donne ; la durée de la
>   Faiblesse et de la Vulnérabilité.
> - **Chez un boss et ses petits** (vague 10 — [ADR-140](../_adr/ADR-140-les-boss.md)), m est
>   (niveau + acte) / 2, sans nœud : la famille attaque vaut × m^0,5, la famille PV × m^1,5 ; les autres ne changent
>   pas. Un petit aux valeurs écrites chez le boss frappe de son `attack` au lieu de la valeur de sa fiche,
>   en un seul arrondi.
> - **Les boss du Cimetière** ([`_rules/02-5-3`](02-5-3-les-mecanismes-des-boss-du-cimetiere.md)) : `perBuried`
>   est de la famille attaque, arrondi par carte puis multiplié par les cartes de la fosse ; le seuil
>   `unearth`, les PV des os et l'Armure des côtes, de la famille PV ; le glas est un `damage`. Le Roi relevé
>   sans son épée frappe à 50 % de ses coups déjà à l'échelle, au moins 1.
> - **Ceux des Enfers** ([`_rules/02-5-5`](02-5-5-les-mecanismes-des-boss-des-enfers.md)) : `perFault` et la
>   dette d'un Contrat, famille attaque ; l'Armure donnée à `allies`, famille PV ; la rage,
>   l'innocence et les gains d'un Contrat, tels qu'écrits, son soin en % des PV max. La dette ne passe pas par le pipeline.
> - **Telle qu'écrite** : le vol de vie (un %), `steal_gold`, `summon`, `bury`, la valeur de la Faiblesse et de la
>   Vulnérabilité, la durée du Poison et celle de la marque, `hits`, `pierce`, les chances de trait.
>
> Sur un `damage` — et sur une marque, sans plancher —, la Puissance **gagnée en combat** (`M' − M`, meute comprise) s'ajoute ensuite, la
> Puissance de frappe étant déjà × le coefficient d'attaque ; le plancher du coup unique et l'absence de plancher du coup
> multiple restent (ci-dessous, `round(v × multiplicateur)` se lit désormais « la valeur de sa famille »).
> La riposte et sa charge passent par la même table ; la Puissance de meute ne suit aucune famille. Un
> point unique, `EnemyInstance.effectiveEffect` ; sans table (fixtures, tutoriel), tout reste écrit.
> **L'élan** (`wind_up`) n'a pas de valeur à lui : `effectiveIntent` lui donne la valeur effective et les
> coups de l'intention suivante, relus à chaque lecture.

**Depuis la vague 5 du bestiaire** (dans `main` depuis le 2026-12-04 —
[ADR-129](../_adr/ADR-129-les-mecanismes-du-tier-2.md)), la formule ci-dessus **ne vaut plus que pour
un coup unique**, et elle gagne la Puissance de meute, `aura` (`EnemyInstance.auraMight`, 0 hors meute) :

```
coup unique    : valeur = max(M' + aura, round(v × multiplicateur) + (M' − M) + aura)
coup multiple  : chaque coup = round(v × multiplicateur) + (M' − M) + aura      — sans plancher (A2)
```

Le plancher ferait d'un coup de 3 d'un Loup à 6 de base un coup de 6, et « 3×2 » deviendrait « 6×2 ».
**`StrikeHeroStrategy` passe alors chaque coup au pipeline, un par un**, tant que le héros vit : par coup,
`DamagePipeline.calculate` (Faiblesse de l'ennemi, critique tiré, Foudre et Vulnérable du héros),
`ChargeRules.noteHit`, `RunController.takeDamage` (l'armure, puis *Ferveur*) ; les PV perdus
s'additionnent dans `EnemyStrike.hpLost`. Le pipeline ne reçoit donc plus une valeur unique par
intention, mais une par coup. **Le Brise-armure ne passe pas par le pipeline** : ni critique, ni
Faiblesse, ni Vulnérable, ni `takeDamage` ([`_rules/03-2`](03-2-gestion-de-l-armure.md)).
**Depuis la vague 6** ([ADR-132](../_adr/ADR-132-le-coup-percant-et-les-ennemis-du-tier-3.md)),
un coup perçant (`pierce`) suit le même chemin ; seule l'absorption change : `takeDamage` reçoit
`armorPiercePercent`, comme pour la rune *Perforant* ([`_rules/03-2`](03-2-gestion-de-l-armure.md)).
