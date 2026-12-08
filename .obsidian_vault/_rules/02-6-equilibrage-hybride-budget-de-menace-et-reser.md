### 2.6. Le Budget d'un Combat, son Partage et la Réserve de Vagues

*Vague 7 du bestiaire, livrée sur la branche `feat/v0.6.7-difficulte`, en attente du test, de la PR, de
la fusion et du tag du propriétaire — [ADR-134](../_adr/ADR-134-le-moteur-de-la-difficulte.md) ; elle
remplace la difficulté dynamique d'[ADR-028](../_adr/ADR-028-equilibrage-hybride-de-la-difficulte-et-systeme-de.md),
le `CombatRating`, l'escalier d'acte et les plafonds par acte (ADR-066, ADR-070 à ADR-072). Décisions :
le [fichier de lot](../../docs/chantier_bestiaire/spec/vague_7_difficulte_lourd_spec.md), A1 à A38.*

> [!IMPORTANT]
> **Un combat ne lit plus le héros.** Son budget ne dépend que de l'acte et du nœud ; ni la puissance du
> héros, ni son niveau, ni son deck n'y entrent. Un ennemi n'a plus de niveau. **Toutes les valeurs
> ci-dessous vivent dans `assets/data/encounters.json`** et sont des valeurs de départ, que le
> propriétaire calibre en jeu avec le journal de run (B215).

1. **Le budget** (B199, B201) :
   - combat normal, actes 1 à 5 : **28, 61, 122, 176, 278** — la menace d'avant la vague, gardée ;
     à partir de l'acte 6 : **40 + 55 × (acte − 1)** (315 à l'acte 6, 535 à l'acte 10, 1 140 à l'acte 21) ;
   - le nœud multiplie tout le budget : **×1** combat, **×1,5** élite, **×2** boss.

2. **Le nombre, en places** (B202, B3/B28). Un entier uniforme entre ⌈max/3⌉ et
   **max = 1 + ⌊budget normal / 100⌋** — 1, 1, 2, 2, 3, 4 places aux actes 1 à 6. L'élite tire sur le budget
   **normal** de son acte. Un ennemi d'une demi-place complèterait sa place d'un second — aucun ennemi livré
   n'en porte depuis que le Rat tient une place entière (B225) ; un ennemi de deux places
   (un invocateur et ses invoqués réservés, son **empreinte**) ne sort que s'il en reste deux.

3. **Le tier d'une place, par la courbe de vie** (B200, B203 — qui remplace la cadence de B60 —, B216).
   Pour chaque place, un tier est tiré selon son poids, parmi les tiers qui ont un ennemi qui tient dans les
   places restantes, puis un ennemi de ce tier, uniforme.
   - **Les seuils** : un tier s'ouvre à l'acte **6, 11, 16, 21** (tiers 2 à 5), le budget de son seuil se
     lisant sur la courbe du point 1 (315, 590, 865, 1 140).
   - **Le poids** = fondu × max(plancher, 0,9^max(0, âge − 8)) ; le **fondu** monte de 0 à 1 entre 80 et
     120 % du budget du seuil, le tier 1 sans fondu ; l'**âge** compte les actes depuis l'ouverture du
     tier, lu à l'**acte équivalent** du nœud — celui où le budget normal égale le sien, fractionnaire
     (l'élite de l'acte 10 vieillit à l'acte 14,86) ; le **plancher** vaut **0,25**. Un tier garde son plein
     poids huit actes, puis perd 10 % par acte.
   - À l'acte 21, la projection : 9 / 16 / 26 / 33 / 16 % des places aux tiers 1 à 5.
   - Les tiers 4 et 5 ont leurs seuils en donnée, pas encore leurs poids de part : un ennemi d'un tier sans
     poids est refusé au chargement.

4. **Le prix de base** (B205, B54, B58, B175), calculé une fois sur le fichier de l'ennemi :
   $$\text{prix} = \left[\frac{\text{PV}}{4} + 5 \times \text{plus gros coup} \times \left(1 + \frac{\text{crit}}{100}\right) + 6 \cdot [\text{porte un effet}]\right] \times \text{place} + \text{max} \times \text{prix de l'invoqué}$$
   Le plus gros coup : la plus grosse valeur d'un seul coup sur toutes les listes d'intentions, phases
   comprises. « Porter un effet » (`EnemyData.carriesEffect`, +6 une fois) : un trait, un effet à prix
   posé sur le héros (statut, charge, vol de vie, larcin), une phase, un coup perçant, une invocation ;
   l'Armure et la Puissance ne paient rien ([`_rules/02-5`](02-5-bestiaire.md)). Mesuré : Rat 17,75 (B225 ; 8,875 à demi-place),
   Gobelin 40,5, Rat alpha 80,5 avec ses deux Rats (trois places réservées), Nécromancien 117,5 avec son
   Squelette, Ogre 136. La place multiplie le prix : une demi-place payait moitié prix et recevait donc,
   par sa part, deux fois la menace payée — le défaut que le playtest du 08/12 a montré sur le Rat.
   Conséquence acceptée de B225 : d'une place, le Rat entre au tirage du boss (B218), jusqu'aux boss
   écrits de la `0.7.0`.

5. **Le partage** (B204). Le budget se partage entre les ennemis tirés :
   - poids = prix de base × poids du tier (**1 / 1,25 / 1,5** aux tiers 1 à 3) × **2,5** pour le champion ;
   - part = budget × poids / Σ poids ; **m = part / prix de base** ;
   - PV = arrondi(valeur du fichier × (1 + **0,7** × (m − 1))), au moins 1 — les PV ne prennent que 0,7
     du bonus de m (B228, `hpBonus.ratio`) ; Puissance de frappe = arrondi(valeur du fichier ×
     m × **ratio d'attaque du nœud**), au moins 1 — 1 au combat et au boss, **0,8 à l'élite** (B226,
     `attackRatios`) ; ses effets suivent leur famille, les dégâts ce même coefficient d'attaque, le
     Poison et le Feu √m (B227), les autres statuts et les charges m entier ou k ([`_rules/03-3`](03-3-pipeline-de-degats-centralise.md)). Un
     invoqué prend le coefficient d'attaque et le ratio de PV de son invocateur, la vue d'escorte le divise par 2,5.
   - **Le champion d'élite** (B206, B217) : un ennemi tiré au hasard **parmi ceux qui entrent sur le
     plateau** prend le poids ×2,5 et se place au milieu des entrants ; un Rat couronné peut rester plus
     faible qu'un Squelette d'escorte — le pari est voulu. Sa sélection à l'écran :
     [ADR-135](../_adr/ADR-135-la-selection-du-champion-d-elite.md).
   - **Le boss** (B208, B218) : un seul ennemi, tout le budget du boss, ses tiers par la courbe à ce
     budget, d'une place au moins (jamais un Rat seul). Un ennemi `boss_` garde ses stats écrites.
   - **Un invoqué** prend le m et le k de son invocateur et ne rapporte rien (B178) ; l'ennemi qu'ajoute
     le menu de debug prend la part d'un ennemi seul au budget du nœud.
   - Un ennemi seul prend tout le budget : c'est voulu, et une valeur à juger au calibrage.

6. **L'XP et l'or suivent le budget** (B211, qui remplace B130) : l'XP et l'or d'un ennemi valent
   arrondi(part × taux), **1 XP et 0,26 or par point de budget**, posés à la composition et rendus à sa
   mort ; l'élite et le boss paient plus par leur budget. Détail : [`_rules/06-00`](06-00-economie-de-jeu.md).

7. **Le plateau et la réserve (`pendingEnemies`)** — inchangés par la vague 7 :
   Le plateau porte **cinq places et six ennemis au plus** (`EncounterSystem.boardPlaces`, `boardEnemies` ; B21, B30) — vague 4 ; avant elle, cinq ennemis. **Une seule règle**, `EncounterSystem.fitsOnBoard`, que lisent l'ouverture du combat et la réserve (`boardEntrants`) : un ennemi entre si la somme des places reste ≤ 5 et le compte ≤ 6.
   - **L'empreinte** (vague 5 — B19, B21, B30, B174) : sur le plateau, un invocateur compte `place + max × place de l'invoqué` places et `1 + max` ennemis (l'alpha : 2 places, 3 ennemis), un invoqué dont l'invocateur vit compte 0, un orphelin sa place et 1. **Un seul chef de meute à l'écran** : `fitsOnBoard` refuse un second invocateur au trait `pack` tant qu'un premier vit ; il attend en réserve, la file restant stricte. À la mort de l'alpha, son empreinte part et ses orphelins n'en reprennent qu'une part (1 place et 2 ennemis pour deux rats) : le second alpha peut entrer. Sur l'arc, rien n'est réservé : les voisins glissent quand un rat entre — et, si deux voisins se touchent, l'arc garde ses bords et ses écarts s'ajustent ; le groupe ne passe côte à côte, au centre, que si même l'arc ajusté ne tient plus (B184, [ADR-129](../_adr/ADR-129-les-mecanismes-du-tier-2.md), point 11).
   - À l'ouverture, les ennemis tirés entrent dans l'ordre tant qu'ils tiennent ; le premier qui ne tient pas et tous ceux qui le suivent vont à la réserve. Depuis la vague 7, le champion d'une élite est d'abord échangé avec l'entrant du milieu (B11).
   - Après chaque nettoyage des morts, **la file avance tant que sa tête tient** sur le plateau restant, son intention tirée ; **aucun ne passe devant** (B19) : un ennemi d'une place en tête bloque les rats qui le suivent. Deux rats peuvent remplacer un ennemi d'une place mort ; un ennemi d'une place peut attendre la mort d'un second rat. Pour des ennemis d'une place, la règle rend celle d'avant.
   - Le combat ne se termine par une victoire que lorsque la liste des ennemis actifs **ET** la liste de réserve sont entièrement vides — invoqués compris, depuis la vague 5.
   - Le menu de debug garde un plafond de six ennemis, hors des places, pour montrer l'arc plein.

> [!NOTE]
> **Ce que la difficulté d'avant faisait, et qui a disparu** — la `PlayerPower` mesurée contre une
> `ExpectedPower`, le rapport amorti à 0,5, le terme de deck (2 × Σ rangs de fusion), le budget
> `40 + 10 × (niveau − 1) + 25 × (acte − 1)` et ses +10 par acte, le niveau d'ennemi, les facteurs d'acte
> ×1,35 et ×1,25 tous les deux actes, l'élite ×1,5 et le boss ×3 sur les stats, le tier débloqué tous les
> cinq actes, les plafonds d'ennemis par acte : leurs motifs restent dans ADR-028, ADR-066 et ADR-070 à
> ADR-072, désormais remplacés.
