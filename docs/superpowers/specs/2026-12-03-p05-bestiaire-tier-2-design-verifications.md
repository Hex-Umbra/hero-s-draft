# P-05 vague 5 — le tier 2 — vérifications de la spec

Ce fichier accompagne [la spec](2026-12-03-p05-bestiaire-tier-2-design.md). L'orchestrateur le tient (ADR-108 D4). Il garde trois choses : les options écartées de chaque arbitrage, les questions posées au propriétaire, et le journal des tours de vérification. La spec, elle, ne garde que les choix.

## 1. Les options écartées

« T visible » : un arbitrage qu'une décision B confie nommément à la spec (règle de classe O1), et que le joueur verra.

| # | Question | Classe | Options écartées | Filtre |
|:---|:---|:---:|:---|:---:|
| A1 | L'écriture d'une attaque en plusieurs coups | T | Une clé propre aux ennemis ; deux effets `damage` | 1 (B54, B170), 5 |
| A2 | Le plancher de dégâts d'un coup multiple | T | Garder le plancher (le Loup se lirait « 6×2 ») ; n'échelonner que le total | 1 (B170, B179) |
| A3 | Où se résolvent les coups | T | Un passage du calcul pour le total ; un découpage dans le résolveur | 1 (B54), 4 |
| A4 | Un complément après plusieurs coups | T | L'admettre, avec des règles de vol de vie et de larcin à écrire | 7 (B46) |
| A5 | La pastille de plusieurs coups | T visible | Une pastille par coup ; une pastille du total | 1 (B170) |
| A6 | Le Brise-armure dans le moteur | T | Des dégâts passés par le calcul ; par `takeDamage` | 1 (B169, B179), 4 |
| A7 | La pastille du Brise-armure | T visible | `blueAccent` (se confond avec le bouclier de la Défense) ; un « −8 » signé | 1, 6 |
| A8 | « Ignorer l'armure » et la rune `piercing` | T | Construire le perce-armure du chemin des dégâts reçus dès maintenant | 1 (B169), 7 |
| A9 | La Faiblesse et le Vulnérable sur le héros | T | Une ligne de table neuve | 4, 5 |
| A10 | Leurs couleurs de pastille | T visible | Les tons plus clairs des maquettes | 1 (B6) |
| A11 | Où vieillit un statut | T | Tout vieillir en fin de tour, Poison et régénérations compris ; un drapeau par statut | 1 (B167), 5 |
| A12 | Quand retombe l'armure d'un ennemi | T | Après le Feu ; après les statuts | 1 (B168) |
| A13 | Ce qu'on voit de la retombée | T visible | Un texte « −10 », un son et l'animation de coup | 1 (B168, « comme ») |
| A14 | L'effet d'invocation | T | Un champ propre sur l'ennemi ; des clés sur `CardEffect` | 1 (B23, B26, B27), 4 |
| A15 | La donnée de l'invoqué | T | La chercher au registre au moment de l'invocation | 5 |
| A16 | L'échelle de l'invoqué | T | Copier les ratios de l'invocateur ; aucune échelle | 1 (B26) |
| A17 | Le marqueur d'invoqué | T | Filtrer dans `RewardController` ; un drapeau dans la donnée | 1 (B25, B178) |
| A18 | La place à la composition et au plateau | T | Ne compter que les rats vivants ; une troisième valeur de place | 1 (B21, B30, B174, B19) |
| A19 | Le prix de l'invocateur | T | Multiplier le prix par l'emprise (157) | 1 (B175) |
| A20 | Où entre l'invoqué ; l'ordre de l'arc | T | Ajouter en fin de liste | 1 (B18, B174) |
| A21 | L'invoqué qui sauterait un pas | T | Un drapeau consommé à son action (bloquerait les tirages des ennemis sans intention) | 1 (B173), 4 |
| A22 | Les gardes de l'invocation | T | Changer l'intention annoncée quand elle ne peut plus invoquer | 1 (ADR-122, B171) |
| A23 | Le lien de meute | T | Un statut `might` ; un pourcentage | 1 (B176, B177), 4 |
| A24 | `chance` exigé de tout trait | T | Une fausse chance sur `pack` | 5 |
| A25 | La lecture de la meute | T visible | ⚡ parmi les bonus ; un lien tracé au sol | 1 (B177, B178, B142) |
| A26 | L'écriture d'un choix d'intention | T | Un champ de mode sur l'ennemi | 1 (B166), 4, 5 |
| A27 | La condition | T | `{"summoned_below": 2}` | 1 (B166) |
| A28 | La source du hasard | T | `Random()` dans le contrôleur | 5 |
| A29 | La ligne de règle de la fiche | T visible | Une marque de dé ou « ? » sur la pastille | 1 (B171) |
| A30 | La pastille d'invocation | T visible | — | 1 (B172) |
| A31 | Les ids et les noms anglais | T visible | Des ids qui gardent les articles (`loup_des_ombres`) | 5 |
| A32 | L'export des sprites | T | La taille de la créature comme `--taille` | 5 |
| A33 | Les douze tests qui lisent `registry.enemies.first` | T | Les épingler sur un ennemi nommé | 7, 8 |
| A34 | Le Squelette et la règle de B130 | T | Appliquer B130 (55 XP, 16 or) | 1 (B179) |
| A35 | Le Squelette repris | T | — | 1 (B48, B52, B179) |

### Les arbitrages de l'orchestrateur

| # | Question | Classe | Choix | Options écartées | Filtre |
|:---|:---|:---:|:---|:---|:---:|
| O1 | La classe de ce qu'une décision B confie à la spec (icônes, couleurs et textes que §1.16 laisse à la spec ; noms anglais ; ids) | T | Tranché dans la spec comme un arbitrage, marqué « visible » pour le §0 du compte rendu ; toute autre question visible née en écrivant est P — la règle de la vague 4 | Tout visible en P | 1 |
| O2 | *Ferveur*, dont la Puissance « pendant 2 tours » gagnée en phase ennemie passe d'un tour utile à deux sous B167 — une conséquence que la page des prérequis ne nommait pas | T | **Lecture tenue** : B167 s'applique à la lettre ; signalé au propriétaire au §0 du compte rendu et par un test manuel | Garder *Ferveur* à un tour (amenderait B167 : question D) ; une question P neuve (B167 tranche déjà la règle) | 1 |
| O4 | L'affichage de plusieurs coups (tour 1, L1 = M1, moyen), la ruée et le son du Brise-armure, la retombée muette de l'armure (K1, L9) : des choix visibles qu'aucune décision ne confie à la spec | T → **P4** | Une question P neuve, « la mise en scène des coups neufs », appliquée à titre provisoire selon la recommandation : une ruée et un texte agrégé, le critique lu comme pour une carte à plusieurs coups du héros ; le Brise-armure en ruée et son d'attaque, le « −8 » bleu ; la retombée muette | Un texte par coup (un journal comme `chargeHits`, une reprise de la mise en scène) ; les laisser en T | 6, 7 |
| O5 | La règle de la fiche et les noms des intentions (tour 1, L6 = K2) : B166 et B179 écrivent des noms (« Morsures », « Croc »…), la maquette acceptée de Q3e les montrait, B171 cite « moins de deux rats » | P (P1) | P1 reprise sur ces preuves, sa recommandation repesée ; l'écart à B171 dit dans P1 ; B141 n'est plus rangée parmi les décisions acquises | Garder P1 telle quelle | 1 |
| O3 | La ligne P-05 de `docs/ROADMAP.md` et les catalogues, que la fiche nomme pour `memory-bank-sync` | T | La ROADMAP ne bouge pas, P-05 se ferme à la clôture ; les catalogues sont mis à jour par l'orchestrateur en 3.8 (O4 et O5 de la vague 4) | Les confier au skill ou à une tâche | 1, 5 |

## 2. Les questions du propriétaire

Nées en écrivant la spec, visibles du joueur (classe P), appliquées à titre provisoire selon la recommandation et marquées « (provisoire) » dans la spec (§1.3). Options et recommandations : la spec, §1.3.

- **P1** — les noms des intentions (Morsures, Croc…) et le texte de la règle de la fiche (repris au tour 1, O5 : recommandé, la clé de nom lue par la seule règle, ce que la maquette acceptée de Q3e montrait).
- **P2** — l'échelle du Brise-armure selon l'acte.
- **P3** — le côté du premier rat invoqué.
- **P4** — la mise en scène des coups neufs : plusieurs coups, le Brise-armure, la retombée de l'armure d'un ennemi (née au tour 1, O4).

Aucune question de classe D.

**Posées le 04/12 sur maquettes** ([page privée](https://claude.ai/artifact/SkFoCtWKGxWKeHg18dC33Z), copie dans `docs/presentations/2026-12-04_vague_5_questions_p/`), après le tour 2 : arrêt de la vague à la spec. Les maquettes ont corrigé un chiffre de la spec (P2 : à l'acte 10, la Dague du Voleur frappe 15 au niveau 1, 21 au niveau 10, et non « 9 ou 10 ») et relevé que l'option (c) de P3 n'a pas de côté quand l'alpha est au centre de l'arc. **Tranchées le même jour par le propriétaire** : « Tout recommandé » — B180 à B183 du cadrage (§1.17). La spec les reprend sans tour de plus : les recommandations y étaient déjà appliquées à titre provisoire, seules les marques changent.

## 3. Le journal des tours

| Tour | Mode | Bloquants | Moyens | Mineurs | Rédaction | Corrigé | Contesté et tranché |
|:---:|:---|:---:|:---:|:---:|:---:|:---|:---|
| 1 | complet, trois vérificateurs neufs en parallèle (le moteur et le code, M ; les décisions et le périmètre, K ; les données, la lecture et les tests, L), sur `e6c06af2` — **à corriger** (M, L), « prête » (K) | 0 | 2 | 15 | 4 | Par le rédacteur repris avec son contexte. Les moyens : plusieurs coups promis « un texte par coup », que Flame fond en un seul état par image (L1 = M1) ; des tests existants rendus rouges sans être nommés, le filet de la vague 3 et les gardes d'`enemy_intent_test` (L2). Les mineurs : la règle des sprites des ennemis (L3) ; le compte des invoqués lu sur l'instance (L4) ; l'entrée « Invoqué » de la fiche (L5) ; les valeurs de la règle de la fiche (L7 = M5) ; le debug qui ôterait la meute (L8 = M3) ; la règle de la fiche et les noms d'intention (L6 = K2) ; trois choix de mise en scène tranchés en T (K1, L9) ; `_rules/03-3` et l'ADR des mécanismes (K3) ; l'aura livrée sous sa seule forme `pack` (K4) ; deux règles sans lecteur en `0.6.5` (K5) ; un seul lieu (K6) ; les cartes en mort différée (M2) ; `can_summon` et la garde des six (M4) ; l'éditeur (M6) ; `summon` refusé aux fichiers (M7) | O4 (L1, M1, K1, L9 : une P4 neuve), O5 (L6, K2 : P1 reprise sur ses preuves) |
| 2 | différentiel, vérificateur neuf, sur la spec corrigée (1076 lignes) — **prête** | 0 | 0 | 4 | 4 | Au passage, par le rédacteur (1095 lignes) : la règle du second chef de meute écrite une fois (V2-1) ; une option de rechange pour le Brise-armure dans P4 (V2-2) ; pas de repli sur le nom singulier, une faute au chargement (V2-3) ; le contrôle strict des sprites sans le renvoi au test des héros (V2-4), et le §4.8 aligné ; quatre références et renvois (V2-5 à V2-8) ; six points versés au Review Focus | — |

## 4. Pour le Review Focus du plan

La liste est à la fin de la spec, sous « Pour le Review Focus du plan ».
