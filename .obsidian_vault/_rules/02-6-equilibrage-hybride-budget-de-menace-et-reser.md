### 2.6. La Force d'un Ennemi par Niveau, les Places, les Tiers, la Récompense et la Réserve de Vagues

*La difficulté par niveau : vague 1 du chantier des biomes —
[ADR-143](../_adr/ADR-143-la-difficulte-par-niveau.md), M10 à M36 au
[cadrage](../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md) §3. Elle remplace le m
par acte et l'ouverture des tiers par acte d'[ADR-136](../_adr/ADR-136-la-difficulte-sans-budget.md), dont
restent les places, la récompense, le nœud et les familles d'effets. Les boss :
[ADR-140](../_adr/ADR-140-les-boss.md), courbe amendée par ADR-143.*

> [!IMPORTANT]
> **Un combat ne lit pas le héros, et il n'a pas de budget.** La force d'un ennemi vient du niveau de
> l'acte, du tier tiré, de l'acte et du nœud ; ni la puissance du héros, ni son niveau, ni son deck n'y
> entrent. **Tous les nombres ci-dessous sont des données de départ d'`assets/data/encounters.json`**,
> calculées : le propriétaire les calibre avec le journal de run. La règle est la
> forme, pas le chiffre ; en cas d'écart, le fichier fait foi.

1. **Le niveau d'un acte** (M10 ; bloc `levels`). Une run avance par **boucles** de cinq actes, un biome
   par acte ([`_rules/02-1`](02-1-generation-procedurale-de-carte.md)). Le niveau est celui de la place
   dans la boucle — **1, 2, 2, 3, 3** — plus **1** par boucle accomplie. Il redescend donc d'un cran au
   début de chaque boucle, mais finit plus haut que la précédente. À ne pas confondre avec le niveau du
   héros.

2. **Le tier voulu** (M11, M14, M27, M28 ; `tierTable`, `elite`). Chaque place tire un tier, par des parts
   rangées en **décalage au niveau**, une ligne par boucle ; la dernière se répète au-delà.

   | Boucle | niveau − 1 | niveau | niveau + 1 |
   |:---|---:|---:|---:|
   | 1 (actes 1 à 5) | 75 % | 25 % | — |
   | 2 (actes 6 à 10) | 50 % | 35 % | 15 % |
   | 3 et suivantes | 40 % | 40 % | 20 % |

   La part qui tombe sous le tier 1 revient au tier 1 : l'acte 1 ne tire que du tier 1. **L'élite tire
   ensuite un tier plus haut**, toujours : celle de l'acte 1 est du tier 2.

3. **Le plancher et la promotion** (M15, M17, M25, M32, M34). Le **plancher** d'un acte est le tier le plus
   bas que ses combats veulent : 1 aux actes 1 à 3, 2 aux actes 4 et 5, 1 à l'acte 6, 2 aux actes 7 et 8,
   3 aux actes 9 et 10. L'élite garde le même. Un ennemi sous le plancher est **promu** : il répond au tier
   du plancher, jamais au-dessus.
   - Le **tier effectif** d'un ennemi est le plus haut de son tier et du plancher ; il faut qu'il soit
     égal au tier voulu pour être tirable.
   - Un tier voulu au-delà de l'échelle (6 et plus) prend les ennemis du **tier naturel le plus haut**.
     Quand le plancher lui-même la dépasse (dès l'acte 24), tous les ennemis répondent au tier du plancher.
   - Aucun ennemi ne sort donc jamais du jeu : il revient promu.

4. **Le tirage d'une place** (M18, M19, M36 ; `everywhere`), dans cet ordre : le **tier voulu**, parmi ceux
   qu'un ennemi tient dans les places restantes ; la **provenance**, le lieu de l'acte ou tous les biomes
   de la boucle — part « de partout » **0 %** en boucle 1, **+10 points** par boucle ; puis **l'ennemi**,
   uniforme. Si le lieu n'a personne à ce tier, tous les biomes répondent : le tier est toujours respecté.
   Qui vit où : [`_rules/02-5`](02-5-bestiaire.md).

5. **La force M** (M22, M26 ; `strength`) = **(niveau + tier voulu + acte) / 3**, chaque terme à son poids,
   jamais arrondie. Deux ennemis d'un même combat peuvent donc différer.

   | Acte | 1 | 2 | 3 | 4 | 5 | 6 | 10 | 11 | 16 | 20 | 25 |
   |:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
   | Niveau | 1 | 2 | 2 | 3 | 3 | 2 | 4 | 3 | 4 | 6 | 7 |
   | Tiers voulus au combat | 1 | 1-2 | 1-2 | 2-3 | 2-3 | 1-3 | 3-5 | 2-4 | 3-5 | 5-7 | 6-8 |
   | M, du plus bas tier | 1 | 1,67 | 2 | 3 | 3,33 | 3 | 5,67 | 5,33 | 7,67 | 10,33 | 12,67 |
   | M, du plus haut | 1 | 2 | 2,33 | 3,33 | 3,67 | 3,67 | 6,33 | 6 | 8,33 | 11 | 13,33 |

   **3 bis. Dans le Vide** ([ADR-154](../_adr/ADR-154-la-forme-de-la-run-et-sa-fin.md), M121, M159 ; bloc `finale`). Le niveau est celui de la dernière place de la
   boucle finie, **+ 2** : 5 à l'acte 6, 6 à l'acte 11. Les parts de tiers sont celles de l'acte. Seules ses cinq
   ombres sortent, chacune à tous les tiers : promue jusqu'au tier voulu, **le tier 5 au plus** ; voulue sous son
   tier d'origine, elle garde ses valeurs écrites et prend la force du tier voulu. La force, elle, ne plafonne pas.

6. **Le m d'un ennemi** = M × le **nœud** (**×1** combat, **×1,5** élite ; `nodeMultipliers`) × **1,5**
   pour le champion d'élite (`champion.weight`).
   - PV = arrondi(valeur du fichier × m × **hausse de PV**), au moins 1 (`hpBonus.ratio` 1) ; Puissance de
     frappe = arrondi(valeur × m × ratio d'attaque du nœud — **0,8 à l'élite**, B226, `attackRatios` —
     × **hausse d'attaque**), au moins 1.
   - **La hausse d'un promu** (M16, M26 ; `promotion`) : par tier gravi, PV × **1,3** et attaque × **1,45**,
     multipliés entre eux. Le Poison, le Feu et les effets à crans ne la prennent pas ; chaque effet suit sa
     famille ([`_rules/03-3`](03-3-pipeline-de-degats-centralise.md)).
   - **k**, les crans des effets doux (K2, K3 ; `softSteps`) = les crans atteints à l'acte même (actes
     **6, 11, 16, 21**) moins ceux du tier **naturel** de l'ennemi (tier − 1), au moins 0. L'élite n'a plus
     d'avance.

7. **La marque de tier** (M33, M35) montre le tier naturel plus les tiers gravis, jamais au-delà de la plus
   haute marque (5). Un invoqué, un entrant de phase et un éclos héritent de la promotion de celui d'où ils
   viennent. Un boss n'en a pas.

8. **Le nombre, en places** (B230). Un entier uniforme entre le minimum
   **1 + ⌊(acte − 1) / 3⌋** et le maximum **1 + ⌊(acte − 1) / 2⌋**, le minimum borné au maximum
   (`places.minEvery`, `maxEvery`) : actes 1 et 2, un ennemi ; acte 3, 1 ou 2 ; acte 4, 2 ; acte 7, 3 ou
   4 ; acte 10, 4 ou 5. **L'élite tire ses places comme le combat** ; un nœud de boss n'en tire aucune.
   Aucun ennemi livré ne porte de demi-place (B225) ; un invocateur ne sort que s'il reste la place de son
   **empreinte**, ses invoqués réservés : trois places pour le Rat alpha, deux pour le Nécromancien et le Geôlier. Au-delà
   de cinq places, le surplus va en réserve (point 13). **Au chargement**, les tiers doivent se suivre sans
   trou depuis le tier 1, chacun avec au moins un ennemi dont l'empreinte tient en une place (K4).

9. **Le champion d'élite** (B206, B217). Un ennemi tiré au hasard **parmi ceux qui entrent sur le
   plateau** prend le poids 1,5 et se place au milieu des entrants ; il peut rester plus faible qu'un
   ennemi d'escorte — le pari est voulu. Aux actes 1 et 2, l'élite d'un seul ennemi est un champion seul.
   Sa sélection à l'écran : [ADR-135](../_adr/ADR-135-la-selection-du-champion-d-elite.md).

10. **Le boss** (B288, B306, M29). Un seul ennemi : celui que nomme le nœud, sinon un boss du lieu tiré au
    hasard. Sa force est **(niveau + acte) / 2**, sans tier, nœud, champion ni promotion ; ses PV et son
    Armure la prennent à la puissance **1,5**, ses coups à **0,5** (bloc `boss`) —
    [`_rules/02-5-2`](02-5-2-les-boss.md).

11. **Un invoqué, l'ennemi seul** (B175, B178). Un invoqué prend le m, le k, les exposants et la promotion
    de son invocateur, et ne rapporte rien. Un ennemi seul — celui qu'ajoute le menu de debug, le Gobelin
    du tutoriel — se lit à son tier effectif, prend le m de son nœud, sans champion, et **toute la
    récompense du nœud**.

12. **L'XP et l'or : la récompense, partagée au prorata du m** (B232).
    - **La table R** de l'acte : **28, 61, 122, 176, 278** aux actes 1 à 5, puis **40 + 55 × (acte − 1)**
      (bloc `reward`) — × le nœud de la récompense, **1 / 1,5 / 2**, distinct de celui du m.
    - XP d'un ennemi = arrondi(R × nœud × **1** × m / Σm), or = arrondi(R × nœud × **0,26** × m / Σm) ;
      Σm sur tous les tirés, plateau et réserve, sans les invoqués. Le champion porte donc davantage ; **la
      hausse d'un promu ne compte pas**. Chacun s'arrondit seul.
    - Exemples : un Gobelin seul à l'acte 1, **28 XP et 7 or** ; à l'élite de l'acte 4, un champion et une
      escorte du même tier voulu se partagent 264 : 158 et 106 XP. Le reste — le ×3 du boss « XP », la
      table d'XP — : [`_rules/06-00`](06-00-economie-de-jeu.md) §6.5 et §6.6.

13. **Le plateau et la réserve (`pendingEnemies`)**.
    Le plateau porte **cinq places et six ennemis au plus** (`EncounterSystem.boardPlaces`, `boardEnemies` ; B21, B30). **Une seule règle**, `EncounterSystem.fitsOnBoard`, que lisent l'ouverture du combat et la réserve (`boardEntrants`) : un ennemi entre si la somme des places reste ≤ 5 et le compte ≤ 6.
    - **L'empreinte** (B19, B21, B30, B174) : sur le plateau, un invocateur compte `place + max × place de l'invoqué` places et `1 + max` ennemis (l'alpha : 3 places, 3 ennemis), un invoqué dont l'invocateur vit compte 0, un orphelin sa place et 1. **Un seul chef de meute à l'écran** : `fitsOnBoard` refuse un second invocateur au trait `pack` tant qu'un premier vit ; il attend en réserve, la file restant stricte. À la mort de l'alpha, son empreinte part et ses orphelins n'en reprennent qu'une part (2 places et 2 ennemis pour deux rats) : le second alpha peut entrer. Sur l'arc, rien n'est réservé : les voisins glissent quand un rat entre — et, si deux voisins se touchent, l'arc garde ses bords et ses écarts s'ajustent ; le groupe ne passe côte à côte, au centre, que si même l'arc ajusté ne tient plus (B184, [ADR-129](../_adr/ADR-129-les-mecanismes-du-tier-2.md), point 11).
    - À l'ouverture, les ennemis tirés entrent dans l'ordre tant qu'ils tiennent ; le premier qui ne tient pas et tous ceux qui le suivent vont à la réserve. Le champion d'une élite est d'abord échangé avec l'entrant du milieu (B11).
    - Après chaque nettoyage des morts, **la file avance tant que sa tête tient** sur le plateau restant, son intention tirée ; **aucun ne passe devant** (B19) : un invocateur en tête, qui attend la place de son empreinte, bloque ceux qui le suivent.
    - Le combat ne se termine par une victoire que lorsque la liste des ennemis actifs **ET** la liste de réserve sont entièrement vides — invoqués compris —, et qu'aucun ennemi n'est tombé en pièces ([`_rules/02-5-3`](02-5-3-les-mecanismes-des-boss-du-cimetiere.md)) : sa chute ne libère pas de place non plus.
    - Le menu de debug garde un plafond de six ennemis, hors des places, pour montrer l'arc plein.

> [!NOTE]
> **Ce que les difficultés d'avant faisaient, et qui a disparu** — la difficulté dynamique, le budget, le
> niveau d'ennemi et les escaliers d'acte : leurs motifs restent dans ADR-028, ADR-066, ADR-070 à ADR-072 et
> [ADR-134](../_adr/ADR-134-le-moteur-de-la-difficulte.md). **Puis, à la vague 1 des biomes** : le m par
> acte et sa pente qui doublait, les tiers ouverts tous les cinq actes, leur fondu et leur vieillissement,
> l'acte de tier et l'avance de trois actes de l'élite, les PV de boss × m² — leurs motifs restent dans
> [ADR-136](../_adr/ADR-136-la-difficulte-sans-budget.md) et [ADR-140](../_adr/ADR-140-les-boss.md).
