### 3.3. ⚔️ Pipeline de Dégâts Centralisé

Le calcul de tous les dégâts physiques et magiques du jeu (cartes offensives du joueur et intentions d'attaque des ennemis, plus le combat simulé du tutoriel) est unifié sous un pipeline de calcul unique représenté par le service `DamagePipeline.calculate` (`lib/game/services/damage_pipeline.dart`).

Le calcul s'exécute de façon déterministe selon les étapes successives suivantes :

1. **Dégâts Initiaux** : le pipeline reçoit des dégâts **où la Puissance est déjà comptée** — il n'en ajoute aucune (`damage_pipeline.dart`, re-lu le 2026-11-27 ; l'ancienne formule « dégâts de base + Force » de cette étape était fausse). La Puissance du héros s'ajoute **par coup** dans `DamageEffectStrategy`, orientée par le type de la carte (`damageBonusFor`, part par coup `mightPerHit`) ; celle d'un ennemi est déjà dans la valeur effective de son effet `damage` (`EnemyInstance.effectiveEffect`, ci-dessous).
2. **Faiblesse (Attaquant)** : Si l'attaquant possède l'altération d'état `weakness`, les dégâts sont réduits de **25 % par point, 2 points au plus**, puis arrondis — le barème proportionnel ([`_rules/04-00`](04-00-alterations-d-etat-statuts.md) §4.4).
   - **2 bis. Héros gelé (Attaquant)** — vague 7, fusionnée dans `main` le 2026-11-18 par la PR #55 ([ADR-117](../_adr/ADR-117-les-charges-elementaires.md)) : si la rupture du Gel de l'attaquant est active (`ChargeRules.weakenPercent`), le résultat de l'étape 2 perd encore **50 %**, au même arrondi — sans s'additionner à la Faiblesse : 8 dégâts, 1 Faiblesse et gelé font 8 → 6 → 3. Seul le héros gelé est concerné : un ennemi gelé n'attaque pas.
3. **Jet de Coup Critique (Attaquant)** : Effectue un jet probabiliste basé sur la chance de coup critique effective (`effectiveCritChance`) de l'attaquant, **plus le bonus de critique de la carte jouée** (`critChanceBonus`, 0 par défaut : la rune *Précis* le remplit, 5 points par niveau ; les ennemis et le tutoriel passent 0 — [ADR-106](../_adr/ADR-106-fusion-egale-forge.md)). S'il réussit :
   - Les dégâts sont multipliés par le multiplicateur de critique de l'attaquant (`critMultiplier`, par défaut `1.5`).
   - Le drapeau d'état temporaire `lastActionWasCrit` est assigné à `true` sur les statistiques de l'attaquant (`EntityStats`), servant de source de vérité pour déclencher les tremblements de caméra renforcés, les flashs dorés et les animations de particules physiques sur la couche graphique Flame.
4. **Foudre (Défenseur)** : depuis la vague 7, la charge de Foudre du défenseur ajoute son bonus à chaque coup (`ChargeRules.hitBonus`) — **+1 par point** sous le seuil, **+2 par point** une fois chargé ([`_rules/04-00`](04-00-alterations-d-etat-statuts.md) §4.5) ; elle remplace l'Électrocution, qui ajoutait sa valeur brute. Chaque coup note son bonus sur le défenseur, pour que l'écran l'affiche coup par coup.
5. **Vulnérabilité (Défenseur)** : Si le défenseur possède l'altération `vulnerable`, tous les dégâts reçus sont amplifiés de **25 % par point, 4 points au plus**, puis arrondis (§4.4 de la même fiche) — le bonus de Foudre compris.

Le pipeline reçoit le catalogue des charges (`charges:`). **Les dégâts du Feu n'y passent pas** : comme le Poison, ils se résolvent au tour du porteur, l'Armure absorbe, sans Vulnérable, critique ni Faiblesse.

Depuis le lot 1 de P-44 (vague 5), une carte à plusieurs coups passe chaque coup par ce pipeline, et l'absorption qui suit lit la rune *Perforant* (`takeDamage(armorPiercePercent:)`) — [`_rules/03-14`](03-14-couts-combines-croissance-et-multi-coups.md) §3.14.3.

Ce pipeline de calcul centralisé élimine toute duplication mathématique ou risque de divergence entre les dégâts infligés par le joueur et ceux portés par les ennemis.

**L'intention effective d'un ennemi** — vague 3 du bestiaire, livrée sur la branche
`feat/v0.6.3-langage-des-intentions`, en attente du test, de la PR, de la fusion et du tag du
propriétaire ([ADR-124](../_adr/ADR-124-le-langage-des-intentions.md)) :
`EnemyInstance.effectiveEffect` donne la valeur jouée **et** affichée de chaque effet d'une intention ;
`effectiveIntent` l'applique à chacun. Sur un effet `damage` de valeur `v`, avec `M` la Puissance
d'apparition (`stats.might`) et `M'` la Puissance de combat (`stats.effectiveMight`) :

```
multiplicateur = baseDamage > 0 ? M / baseDamage : 1
valeur         = max(M', round(v × multiplicateur) + (M' − M))
```

L'Armure et la Puissance d'une intention gardent leur valeur écrite. Cette valeur est l'`initialDamage`
que `StrikeHeroStrategy` passe au pipeline : le joueur lit à l'écran ce qu'il subira, hors critique et
hors Vulnérable. **Le Gel n'y entre pas** depuis la vague 7 : un ennemi gelé ne fait rien, ses pastilles
sont barrées.
