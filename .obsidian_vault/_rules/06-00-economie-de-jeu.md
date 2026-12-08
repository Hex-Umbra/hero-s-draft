## 6. Économie de Jeu

### 6.1. Or

- **Or initial** : 50 (défini dans `InventoryController.reset(initialGold: 50)`).
- **Sources** : Victoires combat (via `completeCurrentNode` ; depuis la vague 7 du bestiaire, sur sa branche, la somme de l'or que portent les ennemis vaincus — §6.6), événements (`gain_gold` ; et, depuis la vague 3, la relique cédée au *Colporteur* — `trade_relic`, 40 or × (rang de rareté
  + 1), [`_rules/03-6`](03-6-systeme-d-evenements.md)), reliques.
- **Dépenses** : Boutique (cartes, services), événements (`spend_gold`).
- **Pertes** (vague 4 du bestiaire, sur la branche `feat/v0.6.4-bestiaire-tier-1` —
  [ADR-127](../_adr/ADR-127-les-mecanismes-du-tier-1.md)) : **le larcin du Gobelin**, 5 or par coup,
  plafonné à l'or du héros (`InventoryController.loseGold`, qui retire au plus l'or possédé et rend ce
  qu'il a retiré, quand `spendGold` refuse tout s'il manque). L'or volé est **perdu**, même à la mort
  du voleur (B57) — [`_rules/02-5`](02-5-bestiaire.md).

### 6.2. Application d'un Gain de Statistique

`PlayerStatsManager.applyHeroStatModifier()` est le point d'entrée commun — récompense de draft
comme effet d'événement. Depuis P-41 lot C partie 1, une récompense de niveau n'appelle plus ses
paramètres nommément : `applyLevelUpReward(DraftChoice)` lit la stat visée dans la donnée et
répartit par un `switch` **exhaustif** sur `RewardStat` — ajouter une stat sans l'appliquer ne
compile plus ([ADR-098](../_adr/ADR-098-recompenses-de-niveau-en-donnee-et-gabarits-a-tr.md)).

| Paramètre | `RewardStat` | Effet |
|:---|:---|:---|
| `maxPvAcc` | `maxHp` | +X PV Max ; soigne aussi le delta |
| `mightAcc` | `might` | +X Puissance permanente ; ce qu'elle renforce dépend de la classe ([ADR-097](../_adr/ADR-097-puissance-unique-orientee-par-la-classe.md)) |
| `masteryAcc` | `mastery` | +X Maîtrise, sur le paramètre que déclare le passif actif ([ADR-096](../_adr/ADR-096-passifs-partages-eligibilite-et-maitrise-hybride.md)) |
| `maxManaAcc` | `maxMana` | +X Mana Max ; augmente le plafond régénéré chaque tour |
| `luckAcc` | `luck` | +X Chance ; influence la rareté des récompenses et des reliques |
| `critChanceAcc` | `critChance` | +X % de chances de coup critique |
| `critDamageAcc` | `critDamage` | +X % de dégâts critiques ; **seule conversion** — la donnée est en points entiers, l'application divise par 100 |

Le **Miroir** ne monte aucune stat : `stat` absent, il ouvre une modale de clonage. *Transcendance*
non plus (`effect: raiseRuneCap`, vague 3) : elle ouvre la modale des plafonds de rune
([`_rules/03-8`](03-8-systeme-de-forge-forge-de-fusion.md)).

### 6.3. Valeurs des Récompenses de Montée de Niveau

> [!IMPORTANT]
> **Ces valeurs sont de la donnée, pas du code.** Elles vivent une par fichier sous
> `assets/data/level_up_rewards/<id>.json`, dans une table `values` **explicite** palier par
> palier. **Aucun multiplicateur ne survit en code** : le multiplicateur générique
> (`×1` / `×1,5` / `×2` / `×3` / `×4`) et les cascades de `if` par type ont disparu ensemble
> ([ADR-098](../_adr/ADR-098-recompenses-de-niveau-en-donnee-et-gabarits-a-tr.md)). Le tableau
> ci-dessous est la **forme lisible** des cinq fichiers tirables, pas une seconde source.

| Récompense | `stat` | Commun | Peu commun | Rare | Épique | Légendaire |
|:---|:---|---:|---:|---:|---:|---:|
| Vitalité | `maxHp` | 5 | 8 | 10 | 15 | 20 |
| Aiguisage | `might` | 2 | 3 | 4 | 6 | 8 |
| Affinité | `mastery` | 1 | 2 | 3 | 5 | 7 |
| Précision | `critChance` | 1 | 2 | 3 | 4 | 5 |
| Férocité | `critDamage` | +10 % | +20 % | +30 % | +40 % | +50 % |

Ces cinq-là portent `pool: draft` : les **trois emplacements** du draft les tirent uniformément,
chacun à une rareté jetée séparément, et ne sortent **jamais** en mythique. **Ils étaient six
jusqu'au lot E3 de P-43** (vague 3, fusionnée dans `main` le 2026-10-04 —
[ADR-107](../_adr/ADR-107-trouvaille-et-progression.md)) : *Sagesse* est passée mythique (D11).

**Une récompense peut se retirer du tirage**, depuis le lot C partie 2 : le champ `requires`
(`RewardRequirement`) est un prédicat lu par `generateChoices` avant le tirage, et non une
propriété d'une récompense en particulier. Deux exigences existent :
- **`passiveMastery`**, que déclare l'**Affinité** : elle n'est pas proposée si le passif actif ne
  déclare pas de bloc `mastery`, ni s'il n'y a **pas de passif du tout** — dans les deux cas la
  récompense serait inerte. La table effective tombe alors de cinq à quatre types. **Les neuf
  passifs livrés déclarent tous une Maîtrise : aucune run réelle n'est concernée à ce jour**
  ([ADR-099](../_adr/ADR-099-choix-du-passif-et-conditionnement-des-recompenses.md)) ;
- **`raisableRune`** (vague 3), que déclare *Transcendance* : elle n'est tirée que si
  une rune du deck est à son plafond effectif, ni sans plafond ni `binary` — l'écran de draft le
  calcule par `ForgeRuneRules.raisableCaps` et le passe à `generateChoices(hasRaisableRune:)`.

Quatre récompenses portent `pool: mythic` depuis la vague 3 (deux avant elle) : elles
n'ont pas de courbe, sortent à ce seul palier et sont ajoutées aux trois par un **jet indépendant
chacune** (0,5 %, plus `luck × 0,15`, D62) — **Sagesse** (`maxMana`, `values.mythic: 1`), le
**Trèfle à 4 feuilles** (`luck: 1`), le **Miroir** (`effect: cloneCard`, clone d'une carte) et
***Transcendance*** (`effect: raiseRuneCap`, `requires: raisableRune`). Rangées 1 à 9 par
`displayOrder` avec les tirables ; la fiche des probabilités de la carte du monde nomme les
mythiques depuis la donnée (`luckLevelRewardSubtitle`), dans cet ordre.

> [!IMPORTANT]
> **L'Affinité a sa propre courbe, plus raide que les autres** (rebaptisée depuis la Forge
> d'Acier par [ADR-096](../_adr/ADR-096-passifs-partages-eligibilite-et-maitrise-hybride.md),
> chantier P-49 ; valeurs inchangées). La Maîtrise qu'elle donne renforce le paramètre que
> déclare le passif actif — à chaque tour pour le Paladin, à chaque Compétence jouée pour le
> Mage, à chaque tranche de PV manquants pour le Berserker (désormais multiplicatif, voir
> l'ADR) — donc elle compose bien plus fort que les autres récompenses. C'est aussi la seule
> case qui avait cassé : sa cascade de `if` n'avait pas de palier légendaire et retombait sur
> `1`, la valeur d'un commun. Corrigé en `0.4.9`, quand elle s'appelait encore Forge d'Acier —
> et le régime de valeur qui l'avait permis n'existe plus.

> [!NOTE]
> **Le plateau de Sagesse a disparu avec ses paliers.** Peu commun et rare y rendaient la même
> chose (2), recopiée telle quelle du multiplicateur et laissée à P-16 ; mythique depuis le lot E3,
> *Sagesse* n'a plus qu'une valeur, +1 Mana max.

Les 25 cases de ce tableau sont verrouillées par `test/unit/level_up_reward_values_test.dart`,
devenu un test **sur la donnée**, qui vérifie en outre que chaque récompense progresse strictement
avec la rareté — l'invariant que l'Affinité (alors Forge d'Acier) violait, et dont plus aucune
récompense n'est dispensée depuis le départ de *Sagesse*. La forme des fichiers est garantie par
`level_up_rewards_catalog_test.dart` et `level_up_reward_data_test.dart`.

**Les chances de rareté d'un emplacement** se lisent en un seul endroit,
`LevelUpRewardService.slotRarityChances(luck)` (vague 3) : la distribution de
`rollRarity(luck, isLevelReward: false)` — 2 / 6 / 16 / 24 % de la légendaire à la peu commune,
plus Chance × 0,5 / 1,5 / 3 / 4, la commune le reste —, que lisent le tirage et la fiche des
probabilités. La copie de la fiche, qui affichait 0,5 / 4,5 / 15 / 20, a disparu avec
`calculateDraftProbabilities`, et la section « Draft standard de récompenses » avec elle.

### 6.4. La trouvaille — une carte après chaque combat

*Vague 3, fusionnée dans `main` le 2026-10-04 —
[ADR-107](../_adr/ADR-107-trouvaille-et-progression.md) (D1, D31, D57).*

| Nœud | Règle (`GameConstants.cardDrops`) | Relique qui la module |
|:---|:---|:---|
| Combat normal | 1 carte garantie | *Sacoche du glaneur* (rare) : +1 carte garantie par exemplaire (`RunState.extraCombatCards`) |
| Élite | 1 garantie, puis un jet à 25 % pour une seconde | *Registre des primes* (rare) : +25 points sur ce jet par exemplaire (`RunState.eliteCardChanceBonus`) |
| Boss, et tout autre type | aucune — le boss garde sa récompense | — |

- **Le tirage** : `CardDrops.roll`, une fonction pure — les cartes garanties, puis un jet par
  chance, l'arrêt au premier raté. La *Sacoche* ne touche jamais l'élite, ni le *Registre* le
  combat normal.
- **Les cartes** : tirées uniformément, avec remise, parmi celles qu'un joueur peut recevoir —
  `CardData.isOfferable`, le prédicat d'offre unique d'ADR-101, sans paramètre depuis la branche de
  la vague 4 ([ADR-109](../_adr/ADR-109-signatures-hors-du-deck.md)) ; les signatures, hors de
  `registry.cards`, n'y sont pas —, au passif actif depuis la vague 5 ([ADR-112](../_adr/ADR-112-forme-c-un-lot-de-cartes-par-passif.md)) : les 9 neutres et le lot du passif de la run (re-compté le 2026-11-18, vague 8 sur sa branche) ; **toujours communes, donc sans rune** ; ajoutées au deck sans refus par
  `collectGoldAndXp`, une notification « 🃏 Carte trouvée : … » par carte. Pool vide : aucune
  carte, sans repli.
- **La carte bonus du boss « XP » a disparu** : la trouvaille lit le prédicat à sa place ; le boss
  « XP » monte une rune ([`_rules/02-1`](02-1-generation-procedurale-de-carte.md)).

### 6.5. L'expérience — le prix d'un niveau par acte

*Vague 3 — [ADR-107](../_adr/ADR-107-trouvaille-et-progression.md) (D24, D58, D67).*

Le prix d'un niveau ne dépend plus du niveau mais de **l'acte courant**, lu dans
`assets/data/xp_curve.json`. La courbe géométrique `100 × 1,5^(n−1)` a disparu. Le palier est
**dérivé** à chaque lecture, jamais stocké : un niveau se paie au prix de l'acte où il se termine.
L'XP du boss se compte avant le changement d'acte, au prix de son acte. Le surplus d'XP est conservé ;
chaque niveau ajoute un draft en attente (`pendingDrafts`).

**Depuis la vague 7 du bestiaire, sur la branche `feat/v0.6.7-difficulte`**
([ADR-134](../_adr/ADR-134-le-moteur-de-la-difficulte.md), A27 ; B211 ;
[ADR-136](../_adr/ADR-136-la-difficulte-sans-budget.md), B232), la table est **recalculée sur la
récompense d'un combat** : le palier de l'acte a vaut 115 × R(a) / 28 aux 5 près, R(a) la récompense
d'un combat normal, qui reprend les valeurs de l'ancien budget
([`_rules/02-6`](02-6-equilibrage-hybride-budget-de-menace-et-reser.md) §8) — **115 · 250 · 500 · 725 ·
1140 · 1295 · 1520 · 1745 · 1970 · 2195 · 2425 · 2650 · 2875 · 3100 · 3325** —, de quoi gagner environ
deux niveaux par acte (2,12 mesuré au lot 1). **Au-delà de l'acte 15**, le palier suit la récompense,
3 325 × R(a) / R(15) (3 551 à l'acte 16, 4 680 à l'acte 21), au lieu de répéter la dernière valeur. La
table ne recule plus d'un acte à l'autre. Celle d'avant (115 · 200 · 310 · 480 · 590 · 775 · 955 · 1100
· 1040 · 1185 · 1370 · 1370 · 1300 · 1375 · 1015) reste dans ADR-107.

### 6.6. L'XP et l'or d'un combat — la récompense de l'acte

*Vague 7 du bestiaire, sur la branche `feat/v0.6.7-difficulte` —
[ADR-134](../_adr/ADR-134-le-moteur-de-la-difficulte.md) (A23 à A26 ; B211, qui remplace B130 ; B220),
puis [ADR-136](../_adr/ADR-136-la-difficulte-sans-budget.md) (B232, qui remplace l'XP sur le budget).*

- **Un combat rapporte la récompense de son acte**, × son nœud, partagée entre ses ennemis au prorata de
  leur m — la table, le partage et leurs valeurs :
  [`_rules/02-6`](02-6-equilibrage-hybride-budget-de-menace-et-reser.md) §8. Chaque ennemi porte sa part
  d'XP et d'or, posée à la composition et rendue à sa mort (`RewardController.handleVictory` les somme) ;
  les taux vivent au bloc `reward` de `assets/data/encounters.json`, valeurs de départ.
- L'élite paie 1,5 fois et le boss 2 fois un combat normal ; le ×3 du boss « XP » reste, sur l'XP et sur
  l'or. Le multiplicateur de niveau d'avant (+10 % par niveau d'ennemi) a disparu.
- **Un invoqué ne rapporte rien** (B178) et n'entre pas dans le partage.
- Les champs `xp` et `gold` ont quitté les fichiers d'ennemis ; le chargement les refuse. Un Gobelin seul
  au combat normal de l'acte 1 prend toute la récompense : **28 XP**, que lit le tutoriel.
- Or par acte sur des chemins au hasard, avant / après le lot 1 : acte 1 80 / 63 ; acte 5 554 / 630 ;
  acte 10 1 121 / 1 212 ; acte 21 850 / 2 583 (le lot 1, Q5) ; le lot 2 garde la somme d'un combat. Les prix de la boutique restent fixes par rareté.

Structure du catalogue — [`_rules/07-00`](07-00-architecture-des-donnees.md).
