### 2.6. Le m d'un Ennemi par Acte, les Places, les Tiers, la Récompense et la Réserve de Vagues

*Vague 7 du bestiaire, dans `main` depuis le 2026-12-09 — [ADR-134](../_adr/ADR-134-le-moteur-de-la-difficulte.md) (lot 1),
remplacé pour son moteur par [ADR-136](../_adr/ADR-136-la-difficulte-sans-budget.md) (lot 2, B229 à
B233). Elle remplace la difficulté dynamique d'[ADR-028](../_adr/ADR-028-equilibrage-hybride-de-la-difficulte-et-systeme-de.md),
le `CombatRating`, l'escalier d'acte et les plafonds par acte (ADR-066, ADR-070 à ADR-072). Décisions :
les fichiers de lot [1](../../docs/chantier_bestiaire/spec/vague_7_difficulte_lourd_spec.md) (A1 à A38)
et [2](../../docs/chantier_bestiaire/spec/vague_7_difficulte_lot_2_moyen_spec.md) (C1 à C19). **Le boss
a sa courbe depuis la vague 10**, sur la branche `feat/v0.7.0-boss`, en attente du test, de la PR, de la
fusion et du tag du propriétaire ([ADR-140](../_adr/ADR-140-les-boss.md)).*

> [!IMPORTANT]
> **Un combat ne lit plus le héros, et il n'a plus de budget.** La force d'un ennemi — son **m** — vient
> de l'acte et du nœud ; ni la puissance du héros, ni son niveau, ni son deck n'y entrent. Un ennemi n'a
> plus de niveau. **Toutes les valeurs ci-dessous vivent dans `assets/data/encounters.json`** et sont des
> valeurs de départ, que le propriétaire calibre en jeu avec le journal de run (B215).

1. **Le m de l'acte** (B229 ; C1, C2) : m(1) = **1**, puis m(a) = m(a − 1) + pente(a), la pente valant
   **0,2** et **doublant** (facteur **2**) à chaque acte d'ouverture d'un tier (**6, 11, 16, 21**) — une
   seule liste, celle des tiers. Au-delà du dernier acte d'ouverture, la pente reste la dernière ; m n'est
   jamais arrondi (bloc `coefficient`).

2. **Le m d'un ennemi** (B229, B233 ; C3) = m de l'acte × le **nœud** (**×1** combat, **×1,5** élite ;
   `nodeMultipliers`) × **1,5** pour le champion d'élite (`champion.weight`, depuis le 2026-12-10, `735518c5` ;
   2 depuis B234, 2,5 avant). Un boss et ses petits prennent le m de l'acte, sans nœud (point 6).
   - PV = arrondi(valeur du fichier × m), au moins 1 — `hpBonus.ratio` vaut **1** depuis B235 (le
     coefficient reste 1 + ratio × (m − 1) ; à 0,7, B228, les PV ne prenaient que 0,7 du bonus de m) ;
     les PV de base du tier 1 sont à +50 % (B234) ; Puissance de frappe = arrondi(valeur du fichier × m ×
     **ratio d'attaque du nœud**), au moins 1 — 1 au combat, **0,8 à l'élite** (B226,
     `attackRatios`) ; ses effets suivent leur famille ([`_rules/03-3`](03-3-pipeline-de-degats-centralise.md)).

   | Acte | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 10 | 11 | 16 | 21 | 25 |
   |:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
   | m (combat) | 1,0 | 1,2 | 1,4 | 1,6 | 1,8 | 2,2 | 2,6 | 3,8 | 4,6 | 9,4 | 19,0 | 31,8 |
   | élite | 1,5 | 1,8 | 2,1 | 2,4 | 2,7 | 3,3 | 3,9 | 5,7 | 6,9 | 14,1 | 28,5 | 47,7 |
   | champion | 2,25 | 2,7 | 3,15 | 3,6 | 4,05 | 4,95 | 5,85 | 8,55 | 10,35 | 21,15 | 42,75 | 71,55 |

3. **Le nombre, en places** (B230 ; C5). Un entier uniforme entre le minimum
   **1 + ⌊(acte − 1) / 3⌋** et le maximum **1 + ⌊(acte − 1) / 2⌋**, le minimum borné au maximum
   (`places.minEvery`, `maxEvery`) : actes 1 et 2, un ennemi ; acte 3, 1 ou 2 ; acte 4, 2 ; acte 7, 3 ou
   4 ; acte 10, 4 ou 5. **L'élite tire ses places comme le combat** ; un nœud de boss n'en tire aucune. Aucun ennemi
   livré ne porte de demi-place depuis que le Rat tient une place entière (B225) ; un ennemi de deux places
   (un invocateur et ses invoqués réservés, son **empreinte**) ne sort que s'il en reste deux. Au-delà de
   cinq places, le surplus va en réserve (point 8).

4. **Le tier d'une place, à l'acte de tier du nœud** (B231, B203 — qui remplace la cadence de B60 —,
   B208, B210, B216 ; C6 à C9). Pour chaque place, un tier est tiré selon son poids, parmi les tiers qui
   ont un ennemi qui tient dans les places restantes, puis un ennemi de ce tier, uniforme. Pas de repli :
   le tier 1 pèse toujours.
   - **L'acte de tier** d'un nœud = son acte + **0** au combat, **+3** à l'élite
     (`tiers.nodeActOffsets`) : l'élite voit ses tiers trois actes en avance. Le fondu,
     l'âge et k s'y lisent tous trois.
   - **Les ouvertures** : un tier s'ouvre à l'acte **6, 11, 16, 21** (tiers 2 à 5).
   - **Le poids** = fondu × max(plancher, 0,9^max(0, âge − 8)) ; le **fondu** vaut 0 un acte avant
     l'ouverture, la moitié à l'ouverture, plein un acte après (`fadeActs` 1), le tier 1 sans fondu ;
     l'**âge** compte les actes entiers depuis l'ouverture ; le **plancher** vaut **0,25**. Un tier garde
     son plein poids huit actes, puis perd 10 % par acte.
   - À l'acte 21 du combat (et à l'élite de l'acte 18), la projection : 9 / 16 / 26 / 33 / 16 % des
     places aux tiers 1 à 5. L'élite de l'acte 3 tire déjà le tier 2 à mi-poids.
   - **k**, les crans de tier ouvert = (le nombre de tiers ouverts à l'acte de tier − le tier de
     l'ennemi), au moins 0, × `openStep` (1) : le premier +1 d'un ennemi du tier 1 vient à l'acte 6 au
     combat, à l'acte 3 à l'élite.
   - Un ennemi dont le tier n'a pas d'acte d'ouverture est refusé au chargement.

5. **Le champion d'élite** (B206, B217). Un ennemi tiré au hasard **parmi ceux qui entrent sur le
   plateau** prend le m × 1,5 (`champion.weight`) et se place au milieu des entrants ; un Rat couronné peut rester plus faible
   qu'un Squelette d'escorte — le pari est voulu. Aux actes 1 et 2, l'élite d'un seul ennemi est un
   champion seul. Sa sélection à l'écran : [ADR-135](../_adr/ADR-135-la-selection-du-champion-d-elite.md).

6. **Le boss** (B288, B306, B307). Un seul ennemi : celui que nomme le nœud, sinon un boss du lieu tiré
   au hasard. Son m est celui de l'acte, sans nœud ; ses PV et son Armure prennent **m^2**, ses coups
   **m^0,5** (`boss.hpExponent`, `boss.attackExponent`), sans bonus de PV ni ratio d'attaque ; k compte
   les tiers ouverts au-delà du premier, à l'acte même. Ses petits suivent les mêmes m, exposants et k —
   [`_rules/02-5-2`](02-5-2-les-boss.md).

7. **Un invoqué, l'ennemi seul** (B175, B178 ; C17). Un invoqué prend le m, le k et la table de son
   invocateur — les exposants aussi, chez un boss — et ne rapporte rien ; personne ne le paie. Un ennemi seul — celui qu'ajoute le menu de debug,
   le Gobelin du tutoriel — prend le m de son nœud, sans champion, et **toute la récompense du nœud**.

8. **L'XP et l'or : la récompense, partagée au prorata du m** (B232, qui remplace l'XP sur le budget ;
   C11 à C13).
   - **La table R** de l'acte : **28, 61, 122, 176, 278** aux actes 1 à 5, puis **40 + 55 × (acte − 1)**
     (315 à l'acte 6, 535 à l'acte 10, 1 140 à l'acte 21) — les valeurs de l'ancien budget, gardées pour
     le réglage d'environ deux niveaux par acte (bloc `reward`).
   - × le nœud de la récompense, **1 / 1,5 / 2**, un bloc distinct de celui du m (`reward.nodeMultipliers`) ;
   - XP d'un ennemi = arrondi(R × nœud × **1** × m / Σm), or = arrondi(R × nœud × **0,26** × m / Σm) ;
     Σm sur tous les tirés, plateau et réserve, sans les invoqués. Le champion porte donc davantage.
     Chacun s'arrondit seul.
   - Exemples : un Gobelin seul à l'acte 1, **28 XP et 7 or** ; à l'élite de l'acte 4, un champion
     (m 3,6) et une escorte (m 2,4) se partagent 264 : 158 et 106 XP. Le reste — le ×3 du boss « XP »,
     la table d'XP — : [`_rules/06-00`](06-00-economie-de-jeu.md) §6.5 et §6.6.

9. **Le plateau et la réserve (`pendingEnemies`)** — inchangés par la vague 7 :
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
> ADR-072, désormais remplacés. **Puis, au lot 2 de la vague 7** : le budget par acte et par nœud, le
> nombre de places tiré sur ce budget, l'acte équivalent, le prix de base d'un ennemi et le prix d'un effet
> (+6), les poids de tier (1 / 1,25 / 1,5) et le partage du budget — leurs motifs restent dans
> [ADR-134](../_adr/ADR-134-le-moteur-de-la-difficulte.md), remplacé pour son moteur par ADR-136.
