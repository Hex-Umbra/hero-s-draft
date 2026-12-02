### 2.6. Équilibrage Hybride, Budget de Menace et Réserve de Vagues

Pour offrir un défi adapté aux choix stratégiques du joueur tout en évitant la trivialisation ou le blocage, le jeu utilise un système d'équilibrage hybride :

1. **Mécanique de Difficulté Dynamique (DDA Hybride)** :
   La difficulté ajuste la composition des combats selon un budget de menace calculé en comparant la puissance réelle du joueur avec celle théoriquement attendue :
   - **Puissance Réelle du Joueur (`PlayerPower`)** : Évaluée en agrégeant ses PV max, sa Puissance permanente (`might` — [ADR-097](../_adr/ADR-097-puissance-unique-orientee-par-la-classe.md)), son mana maximum, son nombre de reliques, et **la qualité de son deck principal — la somme des rangs de fusion de ses cartes**, et non plus leur nombre :
     $$\text{PlayerPower} = \text{maxHP} + (\text{might} \times 10) + (\text{maxMana} \times 15) + (\text{relicsCount} \times 5) + (2 \times \Sigma\,\text{fusionRank})$$
     `DeckState.fusionRankSum` somme `card.rarity.fusionRank` sur le master deck — 0 pour une commune, puis 1 à 4 de la peu commune à la légendaire ; `EncounterSystem.calculateBudget` le reçoit en `deckFusionRanks`. Des cartes trouvées, toujours communes, ne rendent donc plus les combats plus durs ; leurs fusions, oui. Depuis le lot E3 de P-43 (D47, D59 — vague 3, fusionnée dans `main` le 2026-10-04, [ADR-107](../_adr/ADR-107-trouvaille-et-progression.md)), à la place de `playerCardsCount × 2`.
   - **Puissance Attendue (`ExpectedPower`)** : Modèle de progression théorique basé sur le niveau du joueur et l'acte en cours :
     $$\text{ExpectedPower} = 145 + [(\text{playerLevel} - 1) \times 15] + [(\text{act} - 1) \times 20]$$
   - **Ajustement Amorti (`PowerModifier`)** : Un ratio de puissance amorti à $0.5$ pour éviter les sauts brusques de difficulté :
     $$\text{PowerRatio} = \frac{\text{PlayerPower}}{\text{ExpectedPower}}$$
     $$\text{PowerModifier} = 1.0 + (\text{PowerRatio} - 1.0) \times 0.5$$

2. **Budget de Menace du Combat (`FinalBudget`)** :
   Le budget théorique de base (`BaseBudget`) augmente avec le niveau du joueur et l'acte :
   $$\text{BaseBudget} = 40 + [(\text{playerLevel} - 1) \times 10] + [(\text{act} - 1) \times 25]$$
   Le budget final alloué au combat combine le budget de base, le modificateur de puissance dynamique, le multiplicateur lié au type de nœud, et un bonus fixe de $+10.0$ par acte au-delà de l'acte 1 pour permettre la génération de groupes d'ennemis plus fournis :
   $$\text{FinalBudget} = (\text{BaseBudget} \times \text{PowerModifier} \times \text{NodeMultiplier}) + [(\text{act} - 1) \times 10.0]$$
   *(Avec `NodeMultiplier` = 1.0 pour un combat normal, 1.5 pour un combat élite, et 2.0 pour un boss)*

3. **Système de Score de Menace (`CombatRating`)** :
   Chaque ennemi est doté d'une valeur de menace dynamique reflétant sa puissance réelle après application des multiplicateurs de scaling (niveau, acte, modificateur de nœud). Pour favoriser le surnombre (plus d'ennemis simultanés) et éviter qu'un unique ennemi sac à PV ne consomme tout le budget, le poids des PV bruts a été divisé par 4 et celui des dégâts a été doublé. **Depuis la vague 4 du bestiaire** (livrée sur la branche `feat/v0.6.4-bestiaire-tier-1`, en attente du test, de la PR, de la fusion et du tag du propriétaire — [ADR-127](../_adr/ADR-127-les-mecanismes-du-tier-1.md)), un ennemi qui **porte un effet** paie **+6**, une fois et à prix fixe, qui ne suit pas l'acte (B58), et le tout se multiplie par sa **place** (A3) :
   $$\text{CombatRating} = \left[(\text{tier} \times 15.0) + \frac{\text{HP\_Scalé}}{4.0} + (\text{Dégâts\_Scalés} \times 2.0) \times \left(1.0 + \frac{\text{critChance}}{100.0}\right) + 6 \cdot [\text{porte un effet}]\right] \times \text{place}$$
   « Porter un effet » (`EnemyData.carriesEffect`, lu une fois) : un trait, ou un effet d'intention admis par une ligne à prix de la table — un statut ou une charge posés sur le héros, le vol de vie, le larcin ([`_rules/02-5`](02-5-bestiaire.md)) ; l'Armure et la Puissance de l'Orc ne paient rien. Un slime élémentaire, qui pose une charge et riposte, paie 6. Les ennemis d'avant gardent leur prix, sauf le Gobelin (+6, son larcin) ; le Rat, à demi-place, coûte 11,65 à l'acte 1, niveau 1, deux rats 23,3.

4. **Composition en places** (vague 4, sur sa branche) :
   Le générateur choisit des candidats aléatoires dont la `CombatRating` est inférieure ou égale au budget restant **et dont la place tient dans les places restantes**, et déduit l'une et l'autre jusqu'à ce que plus aucun ennemi ne rentre. Le plafond de l'acte (`getMaxEnemiesForNormalCombat`, `…ForElite`, `…ForBoss`, [ADR-071](../_adr/ADR-071-plafonnement-du-nombre-d-ennemis-par-acte-resoluti.md)) garde ses valeurs, **lues comme un nombre de places** : à l'acte 1, un combat normal a une place — un Rat tiré en premier ne laisse place qu'à un second Rat (B28). Un fallback garantit au moins un ennemi si le budget est trop faible : le moins cher, un Rat si le pool en a un.

5. **Le plateau et la réserve (`pendingEnemies`)** :
   Le plateau porte **cinq places et six ennemis au plus** (`EncounterSystem.boardPlaces`, `boardEnemies` ; B21, B30) — vague 4, sur sa branche ; avant elle, cinq ennemis. **Une seule règle**, `EncounterSystem.fitsOnBoard`, que lisent l'ouverture du combat et la réserve (`boardEntrants`) : un ennemi entre si la somme des places reste ≤ 5 et le compte ≤ 6.
   - À l'ouverture, les ennemis tirés entrent dans l'ordre tant qu'ils tiennent ; le premier qui ne tient pas et tous ceux qui le suivent vont à la réserve.
   - Après chaque nettoyage des morts, **la file avance tant que sa tête tient** sur le plateau restant, son intention tirée ; **aucun ne passe devant** (B19) : un ennemi d'une place en tête bloque les rats qui le suivent. Deux rats peuvent remplacer un ennemi d'une place mort ; un ennemi d'une place peut attendre la mort d'un second rat. Pour des ennemis d'une place, la règle rend celle d'avant.
   - Le combat ne se termine par une victoire que lorsque la liste des ennemis actifs **ET** la liste de réserve sont entièrement vides.
   - Le menu de debug garde un plafond de six ennemis, hors des places, pour montrer l'arc plein.
