# P-05 vague 4 bis — la sélection du héros — vérifications de la spec

Ce fichier accompagne [la spec](2026-12-02-p05-selection-du-heros-design.md). L'orchestrateur le tient (ADR-108 D4). Il garde trois choses : les options écartées de chaque arbitrage, les questions posées au propriétaire, et le journal des tours de vérification. La spec, elle, ne garde que les choix.

## 1. Les options écartées

« T visible » : un arbitrage que la fiche confie nommément à la spec, ou la reprise d'un comportement que l'écran d'aujourd'hui montre déjà, et que le joueur verra.

| # | Question | Classe | Options écartées | Filtre |
|:---|:---|:---:|:---|:---:|
| A1 | La règle sur les fenêtres | T visible | Des colonnes à largeur fixe en pixels logiques (elles ne tiennent pas sous 1920 de large) ; plusieurs paliers de mise en page | 1 (la maquette fait foi), puis 8 |
| A2 | Le seuil des trois colonnes | T visible | Un seuil plus bas, où le texte devient illisible ; le seuil `isMobile < 600` d'aujourd'hui | 1 (la fiche : du 1280 × 720 au 4K), puis 8 |
| A3 | Les mesures que la maquette ne donne pas | T | Rétrécir les cartes ; couper ce qui déborde | 1 (B147, B150), puis 7 |
| A4 | Où vit l'état de l'écran | T | Un état local par `setState` ; un `Notifier` permanent remis à zéro à l'ouverture | 5 |
| A5 | Les transitions de l'état | T | — | 1 (B152), puis 8 |
| A6 | Le calcul de la valeur avec la Maîtrise | T | Le calculer dans le widget ; le relire dans le texte de `describeMastery` | 5 |
| A7 | L'unité de cette valeur | T visible | La tirer de `mastery.description` (texte découpé, accord faux) ; un libellé par champ en ARB (`value` est de l'Armure chez l'un, de la Puissance chez l'autre) | 4, puis 6 |
| A8 | La carte à Maîtrise de départ 0 | T visible (reprise) | « 2 → 2 » ; la valeur seule | reprise de l'écran d'aujourd'hui |
| A9 | Les libellés « quand » | T | Reprendre `relicTrigger*` tels quels (« Fin Tour ») ; les aligner sur la maquette (change des textes de reliques) | 1 (la condition de la fiche), puis 6 |
| A10 | La donnée de l'icône d'un passif | T | L'icône tirée de l'effet (`effectType` n'est pas une sorte de la table ; `feeds[0]` donne `armor` aux trois passifs du Paladin) | 4, puis 6 |
| A11 | L'icône de la pastille « quand » | T | La mettre en donnée | 5 |
| A12 | Le tableau des signatures | T visible | Un champ `icon` neuf sur la signature ; une icône par type de carte | 6, puis 8 |
| A13 | Le deck | T visible | — | 1 (B152), puis 6 |
| A14 | Ce qui part, ce qui reste | T | — | 5, puis 1 (B153) |
| A15 | Le paramètre `isMobile` de `ClassPassiveList` | T | Le supprimer (touche le code du tutoriel) | 1 (B153) |
| A16 | La version compacte de `SignatureTile` | T | La garder | 5 |
| A17 | Le médaillon de la liste | T visible | `ClassAvatar` (lit l'illustration) ; un cadrage net à ×1 | 1 (B148), puis 6 |
| A18 | L'en-tête et le fond | T | La barre dessinée de la maquette | 5 |
| A19 | Le nombre de cartes d'un lot | T | Compter les fichiers | 5 |
| A20 | Les commentaires qui nomment les écrans retirés | T | — | 5 |
| A21 | Les cartes de statistiques | T visible | — | 1 (B149) |
| A22 | La règle de stat du Berserker sous la phrase de la Puissance | T visible (reprise) | La retirer | reprise de l'écran d'aujourd'hui |
| A23 | Le découpage | T | Deux parties | 7 |

### Les arbitrages de l'orchestrateur

| # | Question | Classe | Choix | Options écartées | Filtre |
|:---|:---|:---:|:---|:---|:---:|
| O1 | Les commentaires du tutoriel qui nomment les écrans retirés (tour 1, K9, L5 signalé D, M10) | T | La vague ne touche aucun fichier de `lib/tutorial/`, commentaires compris ; le compte rendu les porte à la file avec `isMobile` (A15) | Les réécrire (lecture « B153 vise le code ») ; une question D (une option respecte B153 à la lettre : ce n'est pas un amendement) | 1 (B153) |
| O2 | Le seuil des trois colonnes (tour 1, K2, M2, L6) | P | Il passe dans P1, élargie à « fenêtre étroite, petite, et au doigt » ; provisoire : un seuil sur `k` seul, `k ≥ 0,6`, qui garde la fenêtre par défaut (`Size(1280, 720)` extérieure, `k ≈ 0,61`) en trois colonnes, le risque de lisibilité des faces de carte dit | Le garder en T (il change ce que le joueur lit sur les cartes du deck : dans le doute, P) | §5, règle de classe |
| O3 | La taille du héros en pied (tour 1, K4, M3, L7) | P | L'option « la règle de B105 telle qu'elle est » ajoutée à P5 et recommandée : la seule qui tienne « aux mêmes proportions » et suive le combat | La recommandation d'origine, ×1 net en 1440p (25 % plus petit, s'appuyait sur une lecture fausse de B105) | 1 (B105), puis 6 |
| O4 | A8, A12 (la source de l'icône des signatures) et A22, tranchées en T (tour 1, K3, K7, L8, M7, M8) | P | Passent en P8, P10 et P9, appliquées à titre provisoire | Les garder en T (visibles, ni la fiche ni une décision B ne les délèguent) | §5, règle de classe |

## 2. Les questions posées au propriétaire

Dix questions de classe P, chacune appliquée à titre provisoire selon la recommandation et marquée « (provisoire) » dans la spec (§1.3). Sept nées à l'écriture : P1 l'écran au doigt et sur fenêtre étroite, élargie au tour 1 au seuil des trois colonnes (O2) ; P2 le deck quand on change de classe ; P3 les icônes des passifs et des pastilles ; P4 les libellés des pastilles « quand », élargie au tour 1 aux onze ; P5 la taille du héros en pied ; P6 la musique de l'écran ; P7 le texte d'un emplacement vide du lot. Trois nées du tour 1 (O4) : P8 la carte de passif à Maîtrise de départ 0 ; P9 la règle de stat du Berserker sous la phrase de la Puissance ; P10 l'icône d'une signature.

## 3. Le journal des tours

| Tour | Mode | Vérificateurs | Constats (bloquant / moyen / mineur / rédaction) | Corrigé | Contesté et tranché |
|:---|:---|:---|:---|:---|:---|
| 1 | complet | trois, indépendants (K : décisions et classes ; L : code et retrait ; M : disposition et données) | bruts K 0/4/9/7, L 0/3/10/4, M 1/3/5/4 ; dédoublonnés en C1 à C24 : **1/5/11/7** — le bloquant, un `plural` à `=3` que `gen-l10n` refuse ; les moyens, le seuil des trois colonnes sous la fenêtre par défaut, `CardDraftLayout.onBack` mort, la fixture `fixturePassive` sans `icon`, la carte à Maîtrise 0 tranchée en T, la taille du héros sans l'option de B105 | par le rédacteur repris, C1 à C24 | O1 (L5, signalé D, reclassé T), O2 à O4 |
| 2 | différentiel | un, neuf | **0/2/1/4** — les moyens : la fenêtre Windows s'ouvre maximisée (B86), ce qui fausse la prémisse de P1 et M13 ; le portrait en disposition étroite sans règle d'échelle depuis que P5 recommande B105. Contrôlés par commande : le `select` de C1 accepté par `flutter gen-l10n` (projet jetable), les tailles du portrait, la liste de retrait | par le rédacteur repris, V2-1 à V2-7 | — |
| 3 | différentiel | un, neuf | **0/1/4/1** — le moyen, V3-1 (classe T) : sur un 1080p maximisé à 125 %, le héros est lissé à ×0,90, non « ×1 net, à la limite » ; le test de §15 serait rouge. Les mineurs : la lisibilité de P1 fondée sur la description de repli d'une carte sans effet (V3-2), des tailles en px logiques (V3-3), `SpriteMetrics` sans décodage (V3-4), les pieds du portrait hors de la maquette, rattachés à P5 (V3-5) ; la rédaction, trois corps de fenêtre (V3-6) | V3-2 à V3-6 au passage, par le rédacteur repris ; **V3-1 non corrigé** : arrêt (§4) | — |

| 4 | différentiel, sur la levée | un, neuf | **0/0/3/3**, « prête » — la correction de V3-1 juste partout, le test encadrant la limite ; B154 à B163 reprises sans changement de fond, chaque renvoi juste, aucune option écartée restante. Les mineurs : le « lissé à 125 % » à un pixel physique près (V4-1), M2 oublié par la correction (V4-2), le héros lissé sur le web (V4-3) ; la rédaction : deux renvois à B153 (V4-4), B154 résumée (V4-5), la musique de la carte (V4-6) | au passage, par le rédacteur repris | — |

## 4. L'arrêt du 02/12

Après le tour 3, la spec garde un constat moyen de classe T, V3-1. En autonomie `strict`, il arrête la vague (orchestration §3.3.4, §6). Il est groupé, dans un seul arrêt, avec les dix questions P de §2, posées sur maquettes.

**La correction recommandée de V3-1.** Écrire « ×0,90 lissé » au lieu de « ×1 net, à la limite » pour la fenêtre maximisée d'un 1080p à 125 %, en six endroits : §1.3 P5, la ligne 125 % de §4.1, §4.2 (le portrait), M13, §15 « La mise à l'échelle » et le Review Focus. Dans M13, attendre à 125 % « le héros lissé ». Dans le test de §15, attendre « lissé » à ×0,8997 pour 1536 × 737 au rapport 1,25, et encadrer la limite des 10 % : `t` = 0,9 donne net, 0,8997 donne lissé.

**La preuve.** `board_unit.dart:51` arrondit quand `(t - n).abs() <= boardSnapTolerance * n + boardSnapEpsilon` (0,10 et 1e-9, `:9`, `:12`). Or `t` = 737 / 1024 × 1,25 = 0,89966, et |t − 1| = 0,10034 > 0,1. Avec les métriques de Windows à 120 dpi (barre de titre 29, barre des tâches 60), `t` vaut 0,8994 : c'est aussi lissé. La règle de B105 n'est pas en cause. Seul le chiffre de la spec était faux, et un pixel physique de plus ou de moins fait basculer le résultat.

**Après la levée**, un quatrième tour différentiel sur cette correction seule.

**Levé le 02/12** par le propriétaire, dans la session de la vague : « Tout recommandé ». Cela vaut pour les dix recommandations, écrites au cadrage en B154 à B163 (§1.15), et pour la correction recommandée de V3-1. La spec les reprend : la correction de V3-1 appliquée, les marques « (provisoire) » remplacées par leur décision.
