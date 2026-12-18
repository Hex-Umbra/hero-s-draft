# P-05 vague 4 — le tier 1 — vérifications de la spec

Ce fichier accompagne [la spec](2026-12-01-p05-bestiaire-tier-1-design.md). L'orchestrateur le tient (ADR-108 D4). Il garde trois choses : les options écartées de chaque arbitrage, les questions posées au propriétaire, et le journal des tours de vérification. La spec, elle, ne garde que les choix.

## 1. Les options écartées

« T visible » : un arbitrage que la fiche ou une décision B confie nommément à la spec (règle de classe fixée par l'orchestrateur pour cette vague, voir O1), et que le joueur verra.

| # | Question | Classe | Options écartées | Filtre |
|:---|:---|:---:|:---|:---:|
| A1 | La place comme donnée | T | Toute fraction ; une place entière par défaut pour le Rat | 1 (B3), puis 7 |
| A2 | La composition | T | Compter les ennemis | 1 (B28) |
| A3 | Le prix du Rat | T visible | Un prix entier (23,3 : une paire coûte 46,6, au-dessus du budget de l'acte 1) ; le seul terme du tier divisé par deux (15,8) | 1 (B54, B28), puis B130 |
| A4 | Ce que « porter un effet » veut dire | T | Compter la Puissance de l'Orc ; un prix par type d'effet | 1 (B58 suit la proposition du 28/07), puis 4 et 7 |
| A5 | Le plateau | T | Six ennemis sans compter les places (six slimes possibles) ; cinq ennemis (contredit B30) | 1 (B21, B30, B19), puis 5 |
| A6 | Une intention à deux effets | T | Deux coups ; un complément seul ou en tête | 1 (B56, B54), puis 7 |
| A7 | Poser un statut ou une charge | T | Une seule ligne de table ; la Faiblesse et le Vulnérable dès maintenant | 4, puis 5 (et B46) |
| A8 | Le vol de vie | T visible (pastille) | Une clé sur le coup ; la règle du héros, qui compte les dégâts avant l'armure | 1 (B53), puis 6 |
| A9 | Le larcin | T | `spendGold` (il refuse tout quand l'or manque) ; un butin rangé dans les statuts ; un événement dans `CombatState` | 1 (B57), puis 5 |
| A10 | Le nom du système des traits | T | Renommer `TraitSystem` ; `TraitRules` | 5 |
| A11 | L'esquive dans le calcul | T | Changer le résultat de `calculate` ; la chance d'esquive dans `EntityStats` | 1 (B4), puis 8 |
| A12 | Où se résout la riposte | T | Après la carte ; admettre déjà la contre-attaque en dégâts | 1 (B132 à B135), puis 7 |
| A13 | Comment le rendu voit les traits | T | Une file d'événements dans `CombatState` ; des compteurs | 5, puis 8 |
| A14 | Le genre des compléments | T | Des genres de plus dans `IntentKind` (des libellés qu'aucun écran ne lit) | 5 |
| A15 | Les pastilles des compléments | T visible | Des icônes neuves ; lire la table depuis `lib/game` (croise les couches) | 1 (B6), puis 4 |
| A16 | La phrase à deux effets | T visible | Coller deux phrases | 6 |
| A17 | Les icônes et textes des traits et du butin | T visible | Le butin parmi les altérations | 6 |
| A18 | Les ids et les noms anglais | T visible | Des ids courts (`araignee`, `corbeau`, `kobold`) | 5 |
| A19 | Le Corbeau sans ombre | T | Rendre `shadowPath` facultatif | 7, puis 8 |
| A20 | Les traits dans la ligne des statuts | T | Les traits en plus des trois icônes | 1 (B103, B136) |
| A21 | Le menu de debug | T | Une surcharge globale des jets | 5, puis 8 |
| A22 | Le découpage | T | Un seul plan | 7 |

### Les arbitrages de l'orchestrateur

| # | Question | Classe | Choix | Options écartées | Filtre |
|:---|:---|:---:|:---|:---|:---:|
| O1 | La classe de ce que la fiche confie à la spec (icône de la riposte, B136 ; icône et couleur du larcin ; phrase d'une intention à deux effets ; noms anglais ; ids) | T | Tranché dans la spec comme un arbitrage, marqué « visible » pour le §0 du compte rendu ; toute autre question visible née en écrivant est P | Tout visible en P (la fiche et B136 délèguent nommément à la spec) | 1 |
| O3 | Les deux éclairs voisins du Slime d'orage (tour 1, K4) : une question P ? | T | B6 s'applique — la pastille à la couleur de son statut, B31 n'excepte que la Puissance ; le risque reste au test manuel M5, avec l'attaque à 6 ou plus | Une question P neuve, une icône distincte pour la Foudre posée : amenderait B6 | 1 |
| O4 | La ligne P-05 de `docs/ROADMAP.md`, que la fiche nomme pour `memory-bank-sync` (tour 1, K6) | T | La vague n'y touche pas : P-05 ne se ferme qu'à la clôture du chantier (README, ligne « la clôture » ; orchestration §3.7) | La mettre à jour à chaque vague | 1 |
| O5 | Qui met à jour les catalogues (tour 1, K8) | T | L'orchestrateur, en 3.8 : le catalogue des ennemis renvoie aux données du tier 1 ; `memory-bank-sync` ne tient pas `docs/chantiers/chantier_bestiaire/`. Le catalogue des mécanismes n'a pas de colonne « livré » : il ne change pas | Une tâche de la partie 2 ; `memory-bank-sync` | 5, 7 |
| O6 | La tolérance des sprites (tour 2, V2-1) : `_spriteFaults` sert aussi au test des héros | T | Des paramètres nommés, aux valeurs d'aujourd'hui par défaut ; seul le test des ennemis passe les tolérances (ombre vide, 11 pixels sous le sol), pour tous les ennemis | Desserrer la règle pour tous, héros compris ; des tolérances pour deux ids seulement | 4, 5 |
| O7 | Le canal des ennemis entièrement manqués (tour 2, V2-4) | T | `resolveCard` garde son `bool` ; un collecteur nommé et facultatif, que seul le contrôleur passe | Changer le type de retour (quinze assertions du chemin du héros bougeraient) | 8 |
| O2 | « D1 » du rédacteur : la Foudre qu'une riposte charge se rompt à 3 points pendant le tour du héros et sa fermeture de tour la remet à 0 | T, **reclassée de D** | Lecture tenue : la règle acquise d'ADR-117 (D4 ; D86 du brainstorm v3) s'applique telle quelle, comme B137 le fait pour le Gel ; rien n'est à amender pour écrire la vague. Signalée au propriétaire au §0 du compte rendu et par le test manuel M8 | Arrêter la vague pour une question D : aucune décision n'est à amender ; une règle propre aux ripostes : amenderait D86 | 1 |

## 2. Les questions du propriétaire

Nées en écrivant la spec, toutes visibles du joueur (classe P), appliquées à titre provisoire selon la recommandation et marquées « (provisoire) » dans la spec (§1.3). Options et recommandations : la spec, §1.3.

- **P1** — ce qu'un coup esquivé ne pose pas, pour une carte du héros (B4).
- **P2** — la durée du Poison de l'Araignée.
- **P3** — le vol de vie : son arrondi et sa lecture à l'écran.
- **P4** — un nom propre pour la morsure de l'Araignée.
- **P5** — la place des traits dans la fiche de l'ennemi.
- **P6** — la Marque du Mage sur un ennemi qui a esquivé tous les coups de la carte (née au tour 1, K1 et M1).
- **P7** — un porteur gelé garde-t-il ses traits : un slime gelé riposte-t-il, un Kobold gelé esquive-t-il (née au tour 1, K2) ?
- **P8** — l'éclaboussure de *Ricochant* quand le coup principal est esquivé (née au tour 1, M7).

Aucune question de classe D (O2).

**Posées le 01/12 sur maquettes** ([page privée](https://claude.ai/artifact/DJGgcjwWKgvcSWf8BBbW27), copie dans `docs/presentations/2026-12-01_vague_4_questions_p/`), après le tour 2 : arrêt de la vague à la spec. **Tranchées le même jour par le propriétaire** : « Tout recommandé » — B138 à B145 du cadrage (§1.13). La spec les reprend sans tour de plus : les recommandations y étaient déjà appliquées à titre provisoire, seules les marques changent.

## 3. Le journal des tours

| Tour | Mode | Bloquants | Moyens | Mineurs | Rédaction | Corrigé | Contesté et tranché |
|:---:|:---|:---:|:---:|:---:|:---:|:---|:---|
| 1 | complet, trois vérificateurs neufs en parallèle (le moteur et le code, M ; les décisions et le périmètre, K ; les données, la lecture et les tests, L), sur `331bdfcc` — **à corriger** | 0 | 4 | 18 | 5 | Par le rédacteur repris avec son contexte. Les moyens : la Marque du Mage sur un esquiveur, devenue P6 (K1 = M1) ; deux sprites livrés qui rendraient rouge le test des sprites des vrais assets, l'ombre vide du Corbeau et l'Araignée sous son sol (L1) ; une riposte qui admettrait le vol d'or (L4 = M2) ; la Puissance qui exigerait une durée (M3). Les mineurs : deux P neuves (P7, K2 ; P8, M7), les marques « (provisoire) », l'anglais des aides, les tests existants rendus rouges, l'appel `dodges(0)` mort, la riposte bornée à un effet, les signatures facultatives qui gardent le filet de la vague 3, l'aller-retour de `loot`, le plafond du debug | O2 (D1 reclassé), O3 (K4), O4 (K6), O5 (K8) |
| 2 | différentiel, vérificateur neuf, sur `359d8421` — **prête** | 0 | 0 | 4 | 6 | Au passage, par le rédacteur : la tolérance des sprites en paramètres, les héros à leur règle stricte (V2-1) ; un compte en dur de plus, `audio_catalogue_test` (V2-3) ; le collecteur des manqués à côté du `bool` (V2-4) ; trois endroits de plus à la preuve du chemin des cartes (V2-5) ; six retouches de rédaction | O6 (V2-1), O7 (V2-4) |

## 4. Pour le Review Focus du plan

La liste est à la fin de la spec, sous « Pour le Review Focus du plan » : les trous de test remontés par les tours 1 et 2 y ont été versés.
