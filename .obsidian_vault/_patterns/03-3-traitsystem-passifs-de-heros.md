### 3.3. `TraitSystem` — Passifs de Héros

Depuis P-49 ([ADR-096](../_adr/ADR-096-passifs-partages-eligibilite-et-maitrise-hybride.md), qui
remplace la D4 d'ADR-086), `TraitSystem` n'a plus qu'une méthode : un répartiteur, sur le modèle
Strategy d'[ADR-061](../_adr/ADR-061-strategy-pattern-pour-la-resolution-des-effets-de.md).

**`TraitSystem.dispatch(RunController run, PassiveEvent event)`** (`lib/game/systems/trait_system.dart`) :
1. Lit `run.currentState.activePassive` — rien si `null` (aucun passif actif).
2. Compare le `trigger` déclaré par le passif à celui de `event` — rien s'ils diffèrent. C'est ce qui
   rend le trigger réellement data-driven : un passif suit son `trigger` déclaré, plus une cascade
   `if/else` qui ne le testait qu'à certains endroits.
3. Applique la Maîtrise au passif : `passive.withMastery(run.currentState.heroStats.effectiveMastery)`
   (`PassiveData.withMastery`, `lib/models/data/passive_data.dart`) — augmente le paramètre que
   désigne le bloc `mastery` du passif (`field`, `perPoint`), ou le rend tel quel sans `mastery`.
   **Le bloc gagne `floor`** depuis la vague 3 ([ADR-107](../_adr/ADR-107-trouvaille-et-progression.md),
   A23, qui complète ADR-096) : le paramètre visé vaut `max(floor, base + perPoint × points)` —
   *Flux de Mana* à `floor: 2`. `PassiveMastery.fromJson` refuse un `floor` sur un `perPoint` qui
   n'est pas négatif, `PassiveData.fromJson` un `floor` au-dessus de la valeur de base. Le texte de
   la Maîtrise passe de `PassiveMastery.describe(points)`, supprimé, à
   **`PassiveData.describeMastery(locale, {from, to})`** : `{amount}` y vaut l'écart **effectif** du
   paramètre entre deux nombres de points, plancher compris, et `null` quand rien ne change. Ses
   lecteurs : la fiche des stats, la carte de passif de la sélection du héros quand la Maîtrise de
   départ ne change pas la valeur (`passiveMasteryLine`, B161), le bloc des passifs du tutoriel
   (`ClassPassiveList`) et
   `LevelUpRewardData.describe`, la carte d'*Affinité*, qui reçoit la Maîtrise effective
   (`currentMastery`, requis — comme sur `DraftChoiceLabels.getChoiceDescription`).
4. Délègue à la stratégie de l'`effectType` du passif augmenté.

**Ce que la sélection du héros lit du passif** (vague 4 bis du bestiaire, sur la branche
`feat/v0.6.4-bestiaire-tier-1`, [ADR-128](../_adr/ADR-128-l-ecran-de-selection-du-heros.md)) :
**`PassiveData.masteryValues(points)`** rend le paramètre visé, de base et maîtrisé, plancher compris
— « 2 → 3 Armure » —, `null` sans bloc `mastery` ; **`icon`**, exigé, et **`mastery.unit_fr` /
`unit_en`**, exigés dans le bloc, sont de la donnée (A7, A10), recopiés par `withMastery`. Le choix
entre la flèche et la phrase de `describeMastery` est `passiveMasteryLine`
(`lib/game/systems/passive_card_texts.dart`), à côté du libellé du déclencheur, `passiveTriggerLabel`.

**Le registre `PassiveStrategies.byEffectType`** (`lib/game/systems/passives/passive_strategies.dart`)
est une `Map<String, PassiveStrategy>` **constante** — table de code, pas un état :

| `effectType` | Stratégie | Logique |
|:---|:---|:---|
| `gain_armor` | `GainArmorPassive` | Accorde `value` d'armure |
| `fervor` | `FervorPassive` | `value` Puissance pendant `duration`, si l'armure a réellement absorbé |
| `blessing` | `BlessingPassive` | `(armure survivante ~/ threshold) × value` PV — `threshold` lu en donnée (5) depuis la vague 3, à la place de la constante `_armorPerTranche` ; rien sous 1 (A24) |
| `rage` | `RagePassive` | `value × (1 + PV manquants ~/ 10)` Puissance pour `duration` |
| `bloodthirst` | `BloodthirstPassive` | Arme le Vol de vie `duration` tours, valeur croissant par quart de PV manquants |
| `frenzy` | `FrenzyPassive` | `value` Puissance pour `duration` et `draw` cartes, **par ennemi abattu** — la pioche bornée par `RunState.maxHandSize` depuis la vague 3 |
| `mana_reserve` | `ManaReservePassive` | *Canalisation* (D30, vague 6, fusionnée dans `main` le 2026-11-15 — [ADR-116](../_adr/ADR-116-canalisation-une-banque-de-mana.md)) : écrit `ManaReserve.preview(passive, heroStats).banked` par `RunController.setManaReserve` — le mana non dépensé, plafonné à `maxMana + value` ; la clé est `ManaReserve.effectType`. Remplace `channeling` / `ChannelingPassive` (`mana non dépensé × value` armure), supprimés |
| `mage_mark` | `MageMarkPassive` | Sur `onDamagingCardPlayed` (vague 8) : rend `event.enemyId` Vulnérable `duration` tours, une fois par tour. Sans `enemyId` (carte de groupe), rien ; une cible absente **ou à `currentPv <= 0`** — l'ennemi tué est encore dans `enemies` avant `cleanDeadEnemies` — ne consomme pas le compteur (A3 (c), A4 (ii), [ADR-118](../_adr/ADR-118-la-tranche-3-carte-de-degats-marque-et-source-de-vie.md)) ; **depuis la vague 4 du bestiaire** (sur la branche `feat/v0.6.4-bestiaire-tier-1`, [ADR-127](../_adr/ADR-127-les-mecanismes-du-tier-1.md)), une cible dans `event.dodgedEnemyIds` — qui a esquivé tous les coups de la carte — non plus : rien n'est posé, la carte de dégâts suivante marque (B143) |
| `mana_flux` | `ManaFluxPassive` | `value` Mana toutes les `threshold` Compétences du combat — le seuil arrive Maîtrise appliquée, plancher compris ; le plancher codé `threshold < 1 ? 1 : …`, inerte, a disparu depuis la vague 3 |

La Puissance que posent *Ferveur*, *Rage* et *Frénésie* passe par une fabrique locale qui lui donne
la source `passive:<id du passif>` : elle fusionne avec elle-même d'un déclenchement à l'autre,
jamais avec la Puissance d'une carte ou d'une relique ([ADR-104](../_adr/ADR-104-un-statut-par-source-et-ratio-de-conversion.md),
[`_rules/04-00`](../_rules/04-00-alterations-d-etat-statuts.md) §4.3).

**Ce qu'un passif reçoit.** `PassiveEvent(RelicTrigger trigger, {CardInstance? card, String? enemyId,
int? absorbedDamage, int? survivingArmor, Set<String> dodgedEnemyIds = const {}})` — toujours `const`-constructible. Les trois charges utiles
ajoutées par P-41 lot B existent parce qu'un passif ne peut pas les recalculer :
`absorbedDamage` (ce que l'armure a réellement encaissé), `survivingArmor` (l'armure **capturée avant**
la remise à zéro de début de tour — le dispatch, lui, n'a pas bougé, sinon tout passif `startOfTurn`
donnant de l'armure aurait disparu du calcul), et `enemyId`, passé **uniquement** quand la carte vise
un ennemi unique. `dodgedEnemyIds` (vague 4, sur sa branche) : les ennemis que la carte jouée a
entièrement manqués, l'écho compris, que `EffectResolver.resolveCard` verse dans le collecteur du
contrôleur ; vide pour tout événement qui n'est pas une carte jouée.

> [!NOTE]
> **Deux « traits », deux mondes.** `TraitSystem` répartit les **passifs du héros** ; les **traits
> d'un ennemi** (esquive, riposte — `EnemyTrait`, `lib/models/enemy_trait.dart`) ont leurs règles dans
> `EnemyTraitRules` (`lib/game/systems/enemy_trait_rules.dart`) et ne passent jamais par ici (A10 de
> la spec du tier 1 : le renommer sortait du lot).

**Ce qu'un passif compte.** Un compteur (« la 1ʳᵉ Attaque du tour », « toutes les N Compétences »)
est un **statut caché du héros** `<id>_count` — `PassiveCounters` / `CounterScope` — de durée 1 pour
le tour, 99 pour le combat. C'est l'idiome déjà en place pour les charges de reliques
(`shuriken_charge`, `pen_nib_charge`, `incense_charge`) : les statuts sont décrémentés à chaque début
de tour et vidés en fin de combat, donc **la portée vient de la durée** et aucun état nouveau n'est à
sérialiser.

> [!IMPORTANT]
> **Un passif choisit son déclencheur par sa donnée, pas par son code.** Les points de dispatch
> couvrent le type de carte jouée (`onAttackPlayed`, `onSkillPlayed`, `onPowerPlayed`), la carte de
> dégâts (`onDamagingCardPlayed`, vague 8 : `EffectiveCard.dealsDamage`, un effet `damage` propre ou
> ajouté, sans lire ni la cible ni les dégâts infligés), la mort d'un
> ennemi (`onEnemyKilled`, une fois **par ennemi**) et les dégâts encaissés (`onDamageTaken`). Une
> stratégie ne re-teste jamais son propre trigger : `dispatch` l'a déjà fait. Sur la branche de la
> vague 4, **une signature jouée passe par les mêmes points de dispatch qu'une carte de son
> type** ([ADR-109](../_adr/ADR-109-signatures-hors-du-deck.md)) : *Soif de Sang* s'arme sur *Châtiment*, *Flux de Mana* compte les deux
> signatures du Mage ; *Marque du Mage* ne voyait plus *Projectile Magique*, devenu Compétence, et le
> revoit depuis la vague 8 par `onDamagingCardPlayed` — hors *Nova*, de groupe.

> [!NOTE]
> **Une seule lecture hors du répartiteur applique la Maîtrise comme lui** : `ManaReserve.forRun(run)`
> (`lib/game/systems/mana_reserve.dart`), l'aperçu de la réserve que lit l'écran, appelle
> `activePassive.withMastery(effectiveMastery)` puis le même `preview` que la stratégie — un test
> vérifie qu'il rend ce que la fin du tour écrit.

Chaque stratégie implémente `PassiveStrategy.resolve(PassiveData passive, PassiveEvent event, RunController run)`
(`lib/game/systems/passives/passive_strategy.dart`) et lit `passive.value` **déjà augmenté** par
`dispatch` — elle ne lit jamais `effectiveMastery` elle-même. Chaque gain d'armure passe par
`RunController.grant(StatGain(GainResource.armor, n, GainSource.passive))`, comme avant P-49 ;
`StatGains` n'a plus de règle spéciale pour cette source ([`_rules/03-2`](../_rules/03-2-gestion-de-l-armure.md)).
Un `effectType` absent de la table **ne fait rien** — jamais d'exception en plein combat —
et `referential_integrity_test` refuse qu'un passif livré soit dans ce cas.

**Éligibilité et rang** : chaque passif déclare ses `classes` (absent = toutes) ; le point d'accès
unique `availablePassivesFor(HeroData, GameDataRegistry)` (`lib/game/systems/passive_availability.dart`)
est la seule fonction qui les lit, triés par **`(displayOrder, id)`**. **Depuis la vague 5** (vague 5, fusionnée dans `main` le 2026-11-09
— [ADR-112](../_adr/ADR-112-forme-c-un-lot-de-cartes-par-passif.md)), « disponible » vaut
**éligible et pourvu d'un lot** : au moins une carte de `registry.cards` porte l'id du passif dans
`passive` ; la règle se lit sur le registre, jamais sur une liste, et un dossier `cards/<passif>/`
neuf ouvre son passif sans code — ainsi les lots de la tranche 2 ont rouvert *Ferveur*, *Soif de
Sang* et *Canalisation* (vague 6). P-13 y ajoutera le déblocage, sans toucher aux lecteurs. Ses deux lecteurs ne le
consomment plus de la même façon depuis le **lot C partie 2** de P-41 : l'écran de sélection —
`HeroSelection` depuis la vague 4 bis du bestiaire, qui coche le premier et montre les autres en
cartes côte à côte — affiche **toute** la liste et laisse le joueur choisir — jamais un `take(3)`, le compte de
trois étant celui d'aujourd'hui et non une règle —, tandis que le **tutoriel**, depuis le lot D, pose le
premier comme défaut (`TutorialEngine.chooseHero`) et laisse le joueur en choisir un autre. Le
rang reste explicite : c'est lui qui fixe l'ordre d'affichage et le choix par défaut, là où l'ordre
alphabétique déciderait sinon
([ADR-099](../_adr/ADR-099-choix-du-passif-et-conditionnement-des-recompenses.md)).

> [!NOTE]
> Un dixième passif se pose en **un seul fichier JSON** s'il réutilise un `effectType` existant ; il
> lui faut en plus une stratégie et une ligne dans `byEffectType` seulement s'il apporte une formule
> neuve. Le trigger, toutes les valeurs, le rang d'affichage, la cible de Maîtrise et les six chaînes
> localisées sont, eux, **toujours** de la donnée pure.
