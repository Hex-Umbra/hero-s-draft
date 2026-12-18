# Étude C — la mise en scène « sans fond ni cadre » face au chantier du bestiaire

*Étude documentaire en lecture seule, 27/11/2026. Aucune modification du dépôt. Sources : l'export de `main` à `3b97dbd7` (vague 2 fusionnée) ; le worktree `art/sprites-tier-1` (deck du 27/11, catalogue des ennemis à jour des sprites) ; `git` sur `main`, les tags et `feat/v0.6.3-langage-des-intentions` ; `gh release view v0.6.2` et `gh run list --workflow release.yml`.*

---

## 0. Ce qu'il faut savoir avant tout — trois faits qui changent la lecture du deck

1. **Le deck part d'une prémisse fausse.** Sa diapositive 2 (« Pourquoi maintenant ») dit : « La vague 2 (`0.6.2`, le visuel) n'est pas commencée : rien n'est encore codé. » C'est faux depuis le 25/11 : la vague 2 est **fusionnée** (PR #62, commit de fusion `d45ae32f`, 25/11 21:47), **taguée `v0.6.2`** (tag annoté du 26/11 19:30 sur `d45ae32f`, dans `main`), **publiée** (run `release.yml` 45876538379 vert, release GitHub publiée le 26/11 à 18:38 UTC). Les joueurs ont les cadres. Cause : la branche `art/sprites-tier-1` part de `e2a96432`, la base d'avant la vague 2 (`git merge-base main HEAD`). Son cadrage s'arrête donc à **B82** — `grep -c "B9[0-3]"` y rend 0 —, alors que celui de `main` va jusqu'à **B93**. La table des décisions amendées du deck (diapositive 23) ne cite que B66, B72, B73, B74, B77, B78, B81, B82. Il lui manque B12, B14, B40, B67, B75, B79, et toutes les décisions de B83 à B93 (§1 ci-dessous). La ligne de `docs/INDEX.md` de cette branche dit la même chose.
2. **La vague 3 est livrée sur branche.** `feat/v0.6.3-langage-des-intentions` a 18 commits d'avance sur `main` (base `3b97dbd7`). Elle est « livrée sur branche le 27/11 » au journal de la branche : 2051 → 2124 tests, note `0.6.3` écrite (`31429b12`), rien de visible pour le joueur. Elle attend le test, la PR, la fusion et le tag du propriétaire. Le même journal passe la vague 2 à « close, constatée le 27/11 ». Le redesign ne touche pas la vague 3.
3. **La production des sprites du tier 1 est en cours sur l'ancienne recette.** Sur `art/sprites-tier-1`, `catalogue_ennemis.md` compte **3/9 sprites du tier 1 livrés** : le Gobelin (✅ 25/11), le Slime (✅ 26/11) et le Kobold (✅ 27/11), tous en 128 × 192, 12 couleurs, la chaîne complète. Le catalogue de `main` en est encore à 0/9 : la branche n'est pas fusionnée. Le dossier `art_src/sprites/rat/` est non suivi, donc le Rat est en cours. **Chaque sprite produit d'ici la décision est fait sur une recette que le propriétaire juge moins bonne** (deck, diapositive 43). C'est la décision la plus urgente (§5, Q1).

---

## 1. Les décisions du cadrage touchées

Source : `docs/possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md` §1, sur `main`. Le cadrage écrit **une décision corrigée sous sa forme en vigueur** (§1, en-tête), avec une note en italique *Amendée par Bxx*. « Caduque » veut dire que l'objet de la décision disparaît du plateau.

### 1.1. L'affichage (vague 1) et la famille du Rat

| N° | Ce qu'elle dit | Effet | Pourquoi |
|:---|:---|:---:|:---|
| B6, B9, B31, B56 | Le panneau des intentions : une pastille par effet, trois colonnes, la flèche violette, le « +1 » reporté | intactes | Le panneau est un widget du HUD, que le deck ne touche pas |
| B10 | Une infobulle par intention ; l'ennemi gelé garde ses pastilles grisées | intacte | Elle est dans le panneau. **Mais** la gangue de gel posée sur la fenêtre (arbitrage A15 de la vague 2, identité visuelle §4.2.3) perd son support : à replacer (Q11) |
| B11 | La Puissance quitte le dessus de la carte | intacte | — |
| B12 | Au-dessus de la carte, la seule barre de PV, avec le voile d'armure ; amendée par B77 (largeur du gabarit) | **amendée** | La barre se pose au-dessus de la créature, entourée de la ronce de tier. Sa largeur et son point d'ancrage sont à fixer (Q7, Q8). Le voile reste |
| B13 | La fiche agrandit la carte, estompe le plateau, affiche le détail | **amendée** | Il n'y a plus de « carte » à agrandir, et l'ennemi est déjà ×2 (Q6) |
| B14 | Les languettes : bonus à gauche, altérations à droite ; déroulées au survol ; même mécanisme pour le héros ; amendée par B77 | **amendée** | Elles deviennent des icônes avec leur valeur, sans boîte, sous les pieds (diapositives 15 et 21). Le déroulé au survol n'est pas tranché (Q9) |
| B32, B33 | La Foudre en jaune ; « Gelé » écrit sous son icône | intactes sur le fond | Elles se relisent sur la ligne d'icônes |
| B15, B16 | Le voile d'armure, jauge de l'armure seule, qui se remplit à nouveau | intactes | — |
| B34, B35, B36, B37 | Le contenu de la fiche, son ouverture au tour du joueur, l'estompage du plateau seul, la phrase du tutoriel | intactes | Le panneau de la fiche ne change pas. Il reste à vérifier ce que montrent les widgets du tutoriel (`lib/tutorial/widgets/`) |
| B38 | Le panneau des effets du héros reste, à côté de ses languettes | intacte | Ses languettes deviennent des icônes sous ses pieds, comme pour les ennemis |
| B39 | Une languette qui sortirait de l'écran se déroule vers l'intérieur | **caduque ou amendée** | Selon Q9 : sans déroulé, elle n'a plus d'objet |
| B40 | La carte ouverte garde sa barre à la hauteur des autres et grandit vers le bas | **amendée ou caduque** | Selon Q6 |
| B41 | 💎 et 💖 sur la languette du héros | intacte | Elles deviennent des icônes |
| B55, B57 | L'esquive et le butin du Gobelin, chacun dans une languette à gauche | **amendées** | Une icône à gauche, sous les pieds |
| B3, B28 | La demi-place, donnée de l'ennemi ; deux rats pour une place | intactes pour la composition, **amendées à l'écran** | Elles se lisaient par « un écart plus serré » dans la rangée (B72). L'arc demande sa propre règle (Q5) |
| B7, B17 | Le Rat se lit plus petit : sprite réduit à 80 % dans son image, cadre de tier 1 entier | **amendées** | Le dessin réduit reste. Le cadre entier disparaît |
| B18 | Les rats invoqués de part et d'autre de l'alpha, plus serrés | **amendée** | À réécrire sur l'arc (Q5) |
| B21, B30 | Une meute compte pour 2 cartes sur cinq ; six cartes au plus | **amendées** | Les « cartes » deviennent des places dans l'arc. L'arc tient bien cinq ennemis, mais le sixième n'a pas de règle (deck, diapositive 22 ; Q5) |
| B19 | La réserve au-delà du plafond | intacte | — |

### 1.2. Le programme

| N° | Ce qu'elle dit | Effet | Pourquoi |
|:---|:---|:---:|:---|
| B45 | Un tier par vague ; le visuel a **sa** vague | **amendée** (options A et C) ou intacte (option B) | Une deuxième vague visuelle s'ajoute, ou le visuel se loge dans une vague de tier (§3) |
| B51 | Une vague d'ennemis ne s'ouvre qu'une fois tous ses sprites validés | intacte | La règle tient. Ce qui change, c'est ce que « validé » veut dire (B65) |
| B52 | Tout le bestiaire est redessiné, chacun des quatre ennemis d'aujourd'hui dans la vague de son tier | intacte sur le fond, **le calendrier est à revoir** | « Le style des sprites neufs » devient la nouvelle recette. Sans fenêtre, une peinture ne peut pas rester à l'écran jusqu'en vague 6 (voir B75 ; Q3) |
| B61 | Le visuel en tête : chaque sprite se valide sur son vrai fond, dans son cadre ; la demi-place et la meute se posent une seule fois sur le placement définitif ; les anciens sprites passent dans les cadres | **amendée** | Ses raisons tiennent toujours, mais le placement de la vague 2 n'était pas définitif. La règle « anciens sprites dans les cadres » tombe. C'est l'argument central de §3 |
| B62, B63, B64, B69 | Le socle seul ; la difficulté, les tiers 4 et 5, puis les boss à `0.7.0` ; les lieux après | intactes sur l'ordre | Seuls les numéros de version bougent (§3). B69 tient si les boss gardent `0.7.0` |
| B65 | Le catalogue des ennemis, et la colonne « Sprite livré » | intacte, **sa définition est à amender** | La marque ✅ y est définie comme « le sprite neuf (128 × 192) ». Les trois ✅ du tier 1 sont à revoir (Q2) |
| B43, B44, B47, B48, B53, B54, B58, B59, B60, B70, B71 | Les ennemis, leurs valeurs, les boss en tier à part, la riposte | intactes | Ce sont des mécaniques. Seule la *lecture* de la riposte, qui passait par une languette (fiche de la vague 4, prérequis 5), suit Q9. B43 est déjà dépassée par ailleurs : `ae2d76d4` range le Rat géant aux archives |

### 1.3. Le visuel (vague 2)

| N° | Ce qu'elle dit | Effet | Pourquoi |
|:---|:---|:---:|:---|
| B66 | La couture de lieu : le décor et le thème du fond de fenêtre passent par un identifiant de lieu | **amendée** | Le décor par lieu reste, et `LocationCatalog` sert toujours. Le « thème du fond de fenêtre » disparaît |
| B67 | Le fond de fenêtre est un asset séparé, trois par lieu | **caduque** | Il n'y a plus de fond de fenêtre |
| B72 | La règle d'échelle : un palier pair, la créature et son fond à la moitié ; le plateau ne rétrécit plus ; le Rat garde un cadre entier ; la fiche double | **amendée** | La créature devient la grille de référence, dessinée en ×1 (une case par pixel d'écran en 1080p, deux fois plus grande qu'aujourd'hui). « À la moitié du cadre » ne veut plus rien dire. « Le plateau ne rétrécit plus » peut rester. Le deck le dit lui-même (diapositive 43) : « la règle d'échelle (B72) serait à revoir » (Q4) |
| B73 | Une fenêtre de 64 × 96 et les canevas de cadre par tier ; un boss porte le cadre de son tier | **caduque** | Ces géométries ne servent plus. Elles sont remplacées par celles de la ronce autour de la barre. La règle « un boss porte la marque de son tier » se reporte sur la barre |
| B74 | La forêt comme lieu unique ; un décor de combat en 640 × 360 ; « les trois fonds de fenêtre de forêt restent » | **amendée** | Le décor reste. La phrase sur les fonds tombe |
| B75 | Les anciens sprites recadrés dans la fenêtre, jusqu'à leur refonte | **caduque**, ou prolongée comme repli | Le deck, diapositives 8 et 23 : les anciens sprites peints « ne peuvent pas suivre » (Q3) |
| B76 | Un décor par lieu et par écran | intacte | — |
| B77 | L'ancrage au gabarit de 88 × 120 ; la rangée alignée sur les fenêtres | **caduque** | Elle est remplacée par « la barre au-dessus de la créature, les icônes sous les pieds, l'arc » |
| B78 | Le contour de ciblage autour de la fenêtre, cyan et ambre ; le liseré blanc disparaît | **amendée** | Le contour suit la silhouette : 2 pixels, cyan, ou ambre avec halo. La disparition du liseré blanc reste |
| B79, B84 | La fiche double la carte, sa barre et ses languettes, à tout palier | **amendées ou caduques** | Selon Q6 : un ennemi déjà ×2 et doublé ne tient pas à l'écran |
| B80 | Le décor garde ses couleurs peintes ; « les créatures, les cadres et les fonds de fenêtre restent en Apollo exact » | **amendée** pour les créatures | Le deck garde « la palette de la chaîne, avec un budget plus large que 12 couleurs » (24). Est-ce encore de l'Apollo exact ? C'est à trancher (Q2). La ronce reste en Apollo |
| B81 | La gravure épineuse, l'écusson, les gemmes et leurs couleurs, la progression de tier en tier | **amendée** | Le dessin, l'écusson, les gemmes et la progression sont gardés, autour de la barre (diapositive 14 : `frame_tier.py`, avec la barre pour fenêtre) |
| B82 | Les corrections des cadres (baies, diagonale, encre, violet, cuivre) ; la pointe des épines du tier 5 sous la barre, « c'est l'ancrage de B77 » | **amendée** | Les couleurs et les corrections se reportent. La phrase qui renvoie à B77 tombe |
| B83 | Le palier selon la règle (×2 en 1440p, ×4 en 4K) | déjà remplacée par B90, **caduque** | — |
| B85 | Sous ×2, le plateau est réduit en continu et lissé | intacte sur le principe | À réécrire en termes de créature |
| B86 | La fenêtre Windows s'ouvre maximisée | intacte | — |
| B87 | Le fond de fenêtre tiré par ennemi | **caduque** | — |
| B88 | Le décor hors 16:9 | intacte | — |
| B89 | La carte ouverte décalée vers l'intérieur | **amendée ou caduque** | Selon Q6 |
| B90 | La taille des ennemis suit celle du héros, et reste nette quand elle est presque entière | **amendée** | Le principe peut rester, mais son coefficient change. Les ennemis sont ×2 face au héros : le Kobold fait plus d'une fois et demie sa hauteur (diapositive 22). Avec une créature en ×1, 1440p donne 1,33 pixel d'écran par pixel de créature, donc lissé ; la 4K donne ×2, net (Q4) |
| B91 | Les ennemis 10 % plus grands, une place de 117 pixels (gabarit et une languette) | **caduque** pour la place, **à fondre** dans Q4 pour la taille | Il n'y a plus ni gabarit ni languette |
| B92 | Les languettes réduites d'un quart | **caduque**, ou reportée sur la taille des icônes | — |
| B93 | Le haut des barres sous les icônes de la barre du haut (56 pixels logiques) | **amendée, à revérifier** | L'arc remonté met « la ronce du Kobold, au centre, presque au haut de l'écran » (diapositive 20) : ce point peut contredire B93 (Q5) |

**Décompte.** Le redesign rend caduques B67, B73, B75, B77, B83 (déjà remplacée), B87 et B91 pour la place. Il amende de 25 à 28 décisions, selon les réponses aux questions de la fiche (Q6) et du déroulé (Q9). Restent intactes les décisions de langage et de contenu (B1 à B5), du panneau, de la mécanique du Rat, des valeurs, et de l'ordre des vagues sauf les numéros de version. **La prochaine décision est B94**, et non B83 comme le laisserait croire le cadrage de `art/sprites-tier-1`.

---

## 2. Ce que la vague 2 a livré, et ce que le redesign en ferait

**Le diff de la vague** : `git diff --shortstat e2a96432 d45ae32f -- lib test` rend 59 fichiers, +3141 / −482. ADR-123 (`.obsidian_vault/_adr/ADR-123-le-cadre-de-tier-et-la-carte-d-ennemi-composee.md`) en est la référence.

| Livré | Le redesign | Note |
|:---|:---|:---|
| La couture de lieu : `LocationCatalog` (`lib/models/data/location_data.dart`, 119 lignes), `currentLocationProvider`, `assets/data/locations/forest/combat.png`, `decorFitFor` (`decor_fit.dart`), `LocationBackdrop` et le paramètre `decor` de `ScreenScaffold` | **réutilisée** | Les trois `window_<n>.png` obligatoires sont à retirer de la règle de chargement |
| La fenêtre Windows maximisée (B86), le décor hors 16:9 (B88), `export_jeu.py` | **réutilisés** | `export_jeu.py` prend une `--taille` : la nouvelle taille du canevas suffit |
| `boardScaleFor` (`board_scale.dart`, 96 lignes) : la taille suit le héros, nette quand elle est presque entière, avec ses plafonds | **réécrit sur le même modèle** | Son principe (B90) se garde. Le coefficient, la grille de référence et les plafonds (six places, barre, héros) changent |
| `placeRow` (`enemy_row.dart`, 97 lignes), `LayoutSystem` seul écrivain de la position | **l'architecture se garde, l'algorithme se remplace** | Un arc à la place d'une rangée, mais toujours une fonction pure. C'est l'endroit où la demi-place (vague 4) et la meute (vague 5) doivent se poser une seule fois |
| `inDrawOrder` et `topmostWhere` (`entity_hover.dart`) : la carte dessinée par-dessus reçoit le pointeur | **réutilisés** | Dans l'arc, les ennemis des bords sont dessinés par-dessus : c'est exactement ce cas |
| `enemyZoneRect` : une zone par carte, son test d'appui | **à refaire** | Silhouette ou boîte de la créature, plus la barre et les icônes |
| `TargetOutline` (`target_outline.dart`, 76 lignes), autour de la fenêtre | **remplacé** | Par un contour de la silhouette (B78 amendée) |
| `inspectionShift`, `GameConstants.inspectionScale = 2,0` (B79, B84, B89) | **selon Q6** | Si la fiche n'agrandit plus, les deux tombent |
| `EnemyCard` (496 lignes) : les calques fenêtre, créature, cadre, contour, gangue, halo, languettes, barre | **refait en grande partie** | La gangue et le halo n'ont plus de fenêtre où se poser (Q11) |
| `status_tabs.dart` (318 lignes), les languettes (B14, B39, B92) | **remplacé** | Par une ligne d'icônes sous les pieds |
| `enemy_health_bar.dart` (112 lignes) | **réutilisée** | Elle gagne la ronce de tier |
| `tier_frames.json`, `TierFrame`, `tierFrameFaults`, `assets/data/frames/tier_<n>.png` | **réaffectés ou retirés** | La table et le refus d'un tier sans marque peuvent servir aux ronces de barre ; les cinq PNG de cadre tombent |
| `pickWindowBackground` (`window_background.dart`), les trois fonds de forêt | **retirés** | Ils étaient dormants : derrière les peintures, ils ne se sont jamais vus en jeu |
| `creatureFitOf` (`creature_fit.dart`), le recadrage des peintures (B75) | **retiré, ou gardé en repli** | Selon Q3 |
| Les tests de calcul : `board_scale_test`, `enemy_row_test`, `creature_fit_test`, `window_background_test`, `tier_frames_test`, `target_outline_test` | **réécrits ou retirés** | `decor_fit_test` et `location_catalog_test` restent, ce dernier adapté |
| **L'art** : `art_src/cadres/tier_1..5.aseprite` et `frame_tier.py` | **réutilisés comme dessin** | Le deck les reprend autour de la barre (`maquette_barre.py`) |
| **L'art** : `art_src/fonds/forest/forest_window_1..3.aseprite` et `art_src/docs/workflow_fond.md` | **abandonnés** | Le deck le dit (diapositive 23) |
| **L'art** : le décor de forêt, ceux du donjon et du cimetière | **réutilisés** | Ils servent de fond au redesign |

**Pour les joueurs.** `v0.6.2` est publiée. Sa note est la première entrée de `assets/data/patch_notes.json` sur `main`, « Les Ennemis Prennent Cadre », datée du 2026-11-25. Elle annonce le cadre de ronce et les gemmes, la forêt, le recadrage des illustrations, la taille qui suit l'écran, le contour autour de l'illustration, la fiche doublée et le plein écran fenêtré. **Elle ne se retouche pas** : elle est taguée, et le skill `patch-notes-writer` ne réécrit jamais une version publiée. Le redesign aura sa propre entrée, dans sa version. Les joueurs verront les cadres pendant deux ou trois versions puis les perdront : en alpha, c'est acceptable, mais la note du redesign devra le dire en clair (« les ennemis quittent leur cadre… »).

**À corriger au passage.** La ligne P-05 de `docs/ROADMAP.md` (« tag à poser ») et le statut d'ADR-123 (« tag `v0.6.2` à poser ») sont périmés sur `main` : le tag existe depuis le 26/11. La branche de la vague 3 le corrige dans son journal, et sa passe `memory-bank-sync` le fera ailleurs.

---

## 3. L'impact sur le programme, et où placer le redesign

### 3.1. Les contraintes

- **B51 et le chemin critique** (README §5) : une vague d'ennemis ne s'ouvre qu'avec tous ses sprites. La vague 4 en demande neuf (3 ✅ sur la branche des sprites). Son **prérequis 1** dit : les sprites « se valident sur le cadre du tier 1 et les fonds de la vague 2 (B61) » (`vague_4_tier_1.md`). **Ce prérequis devient faux** avec le redesign : il n'y a plus de cadre ni de fond. Un sprite validé aujourd'hui l'est sur un aspect qui va disparaître.
- **Les versions** : une vague, une version. La table du README §1 va de `0.6.1` à `0.7.0`, sans numéro libre entre deux vagues. L'orchestration §6 arrête une vague dont « un numéro de version est à décaler » : décaler est une décision du propriétaire, à numéroter comme l'ont été B61, B62 et B69 (cadrage §1.8). **Précédent** : D76 et ADR-110 ont ajouté une vague au chantier précédent en gardant le jalon `0.6.0`. Ils avaient un numéro libre (`0.5.9`) ; ici il n'y en a pas.
- **Les raisons de B61** (README §2) : (a) chaque sprite neuf se valide sur son vrai fond ; (b) la demi-place et la meute s'écrivent une seule fois, sur le placement définitif ; (c) chaque vague d'ennemis se teste sur l'aspect final.
- **Les peintures** (README §3) : le Squelette reste peint jusqu'en `0.6.4`, l'Orc jusqu'en `0.6.5` (numéros d'aujourd'hui), et sans fenêtre elles ne s'affichent pas (B75).

### 3.2. Trois façons d'insérer le redesign

**Option A — une vague « 3 bis », la mise en scène, entre le socle et le tier 1 ; elle prend `0.6.4`, et les suivantes avancent d'un cran.**
Tier 1 en `0.6.5`, tier 2 en `0.6.6`, tier 3 en `0.6.7`, difficulté en `0.6.8`, tier 4 en `0.6.9`, tier 5 en `0.6.10`, et les boss gardent `0.7.0` (B61, B69, précédent d'ADR-110). `0.6.10` est accepté par `verify_version.sh` (motif `^[0-9]+\.[0-9]+\.[0-9]+$`), et `site/_site/js/model.js` choisit la version par son canal, pas par un tri. Le nom de dossier du déploiement et `release.yml` restent à contrôler. Une variante pousse les boss en `0.7.1`, mais elle amende le jalon de B61 et B69.
- **Pour** : les trois raisons de B61 tiennent mieux qu'aujourd'hui. Les neuf sprites du tier 1 se valident dans le vrai jeu, sur l'arc et sous la ronce. La demi-place et les six places (vague 4), puis la meute (vague 5), se posent une seule fois, sur l'arc. Le visuel garde sa vague à part (B45), et le test du propriétaire ne mélange pas aspect et mécaniques. La vague 3 n'en a pas besoin et ne l'attend pas. « 3 bis » évite de renommer huit fiches et leurs liens : seules les versions bougent.
- **Contre** : une version de plus avant les ennemis neufs, sur le chemin critique. Six fiches, la table du README, ses états transitoires et deux catalogues à renuméroter. La vague 3 bis doit régler le cas des peintures (Q3) : elle a besoin du Slime, du Gobelin et du Squelette neufs, et d'un repli ou d'un sprite pour l'Orc.

**Option B — le redesign devient la première partie de la vague 4 (tier 1, `0.6.4`).**
- **Pour** : aucune version ne bouge, et une session d'orchestration de moins.
- **Contre** : il contredit B45 (le visuel a sa vague) et la raison (c) de B61. La vague 4 est déjà « lourde, deux parties » ; elle passerait à trois, en mêlant le rendu, la demi-place, la riposte et le larcin. **La porte B51 devient circulaire** : les sprites devraient être validés sur un aspect qui n'existe qu'à l'intérieur de la vague, donc sur maquettes seulement. Le test du propriétaire mélange l'aspect et les mécaniques ; un défaut d'aspect retient sept ennemis neufs. Le problème des peintures arrive au même moment.

**Option C — après `0.7.0`, avec les lieux (P-12).**
- **Pour** : aucun numéro ne bouge, et la vague 4 s'ouvre dès ses neuf sprites. Toutes les peintures auront disparu en `0.6.6` (B52), donc B75 ne pose plus de question. Les lieux reprennent de toute façon les décors.
- **Contre** : c'est l'option la plus chère. Les 33 sprites hors boss se produisent sur la recette que le propriétaire juge perdante (128 × 192, 12 couleurs), puis se refont. La demi-place, les six places et la meute s'écrivent sur `placeRow`, puis se réécrivent sur l'arc : c'est exactement ce que B61 voulait éviter. Les biomes devraient produire trois fonds de fenêtre par lieu (README §2), que le redesign supprime. Enfin, toute la série `0.6.x` se teste sur un aspect provisoire, à l'inverse de la raison (c).

**Une variante utile quelle que soit l'option : séparer la recette des sprites du plateau.** La nouvelle recette (Z-Image Turbo, LoRA elusarca à 0,8, grille fine ×1, 24 couleurs, canevas affranchi de la fenêtre) peut être décidée **tout de suite**, avant de décider du plateau. Les sprites produits à partir de là sont alors justes dans les deux mondes : ils se posent sur le décor, ou se recadrent dans une fenêtre en repli. C'est ce qui arrête la perte sur le chemin critique (§0, point 3).

### 3.3. La recommandation

**L'option A, « 3 bis » en `0.6.4`, les boss gardant `0.7.0` (donc un tier 5 en `0.6.10`), précédée d'une décision immédiate sur la recette des sprites.** C'est la seule option qui garde les trois raisons de B61 : la demi-place et la meute posées une seule fois, chaque sprite validé sur son aspect final, chaque vague d'ennemis testée sur cet aspect. C'est aussi la seule qui ne fait pas produire 30 sprites à refaire. Son coût, une version de plus et des renumérotations de documents, est ponctuel. Pendant ce temps, le chemin critique ne s'allonge pas, à condition que la recette soit tranchée d'abord : les sprites du tier 1 continuent de se produire pendant que la vague 3 bis se code, comme ils l'ont fait pendant les vagues 2 et 3. L'ordre devient : la vague 3 fusionnée et taguée, puis la vague 3 bis, puis la vague 4 dès que ses neuf sprites sont ✅ sur l'arc.

---

## 4. Comment la méthode veut que ce changement soit consigné

**La règle du propriétaire** : ne jamais éditer le cadrage avant son « ok ». **La règle des maquettes** : ajouter des diapositives pour une option neuve, ne jamais retoucher celles qui existent.

**Avant toute édition : mettre la branche à jour.** `art/sprites-tier-1` ignore B83 à B93, et trois branches touchent les mêmes fichiers : `main`, `feat/v0.6.3-…` (README et INDEX) et `art/sprites-tier-1` (catalogue des ennemis, `vague_5_tier_2.md`, INDEX, deck). Les décisions doivent s'écrire sur une branche de documentation partie de `main`, une fois la vague 3 fusionnée. Sinon, il faut fusionner `main` dans la branche des sprites d'abord. Écrire B83 sur une base qui l'ignore créerait une collision de numéros.

### 4.1. Ce qui peut se faire tout de suite (aucune décision)

1. **L'étude**, dans `docs/possible_upgrades/27-11-2026_plateau_sans_cadre/27-11-2026_ennemis_sans_fond_ni_cadre_Opus5.html`, par **diapositives ajoutées** :
   - un erratum de la diapositive 2 (la vague 2 est fusionnée, taguée et publiée) ;
   - une table complète des décisions touchées (§1), qui remplace la diapositive 23 sans la modifier ;
   - les questions du §5, chacune avec ses options en maquette et la recommandation (classes P et D, à la taille réelle de l'écran, comme pour B83 à B93).

   Ou bien une page de questions séparée, comme celle de la vague 2 (<https://claude.ai/artifact/5fcccZZGtE1xJVW9eLtAAq>).
2. **La ligne du deck dans `docs/INDEX.md`** : sa liste de décisions touchées est à corriger (« B66, B72 à B74, B77, B78, B81 et B82 » est incomplète).

### 4.2. Ce qui attend la réponse du propriétaire

Les questions se posent sur maquettes. Le propriétaire répond ; sur la partie programme (Q12, Q13), il donne son « ok » explicite.

### 4.3. Après le « ok », dans cet ordre

1. **Le cadrage**, `docs/possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md` :
   - une section **§1.10** (par exemple « La mise en scène du <date> ») avec **B94 et suivantes**, chacune marquée *Amende Bxx* ou *Rend caduque Bxx* ;
   - dans §1.2, §1.3, §1.7 et §1.9, chaque décision amendée réécrite sous sa forme en vigueur avec sa note *Amendée par B9x*, à la manière de B12 et B77 ;
   - une ligne dans **§1.8**, l'histoire de l'ordre des vagues : « 3 bis en `0.6.4`, les tiers de `0.6.5` à `0.6.10`, les boss en `0.7.0` » ;
   - l'en-tête Statut (dates et plage de décisions) ;
   - le lien vers le deck à côté de ceux de l'audit et de la vague 2 ;
   - dans **§2**, les points ouverts qui restent (par exemple la taille du héros, s'il est reporté) ;
   - la phrase du README « B1 à B89 », déjà périmée, à corriger aussi.
2. **Le README du chantier**, `docs/chantiers/chantier_bestiaire/README.md` : l'en-tête ; §1, la ligne 3 bis, les versions et les branches renumérotées (`feat/v0.6.4-mise-en-scene`, `feat/v0.6.5-bestiaire-tier-1`, et ainsi de suite) ; §2, une puce « Pourquoi la mise en scène avant le tier 1 » ; §3, les états transitoires (les peintures, les fonds de fenêtre retirés, les numéros) ; §4, une ligne de journal « à faire — attend la vague 3 et ses prérequis » et les numéros des suivantes ; §5, le chemin critique (« se valident sur l'arc et la ronce de la vague 3 bis »).
3. **La fiche neuve**, `docs/chantiers/chantier_bestiaire/vague_3bis_mise_en_scene.md`, au gabarit des fiches : poids, ce qu'elle livre, prérequis (assets ; sprites des ennemis d'aujourd'hui ; héros détourés ; réponses P), porte d'entrée sur `v0.6.3`, fichiers (`p05-mise-en-scene`, `bestiaire-vague-3bis`), à lire, ce que la spec doit fixer, pièges, ne pas absorber, tâche à risque (l'arc, avec le placement et le pointeur), pour `memory-bank-sync`, ce que le joueur voit.
4. **Les fiches existantes** : `vague_4_tier_1.md` (version, porte d'entrée sur `v0.6.4`, prérequis 1 réécrit, lecture de la riposte, la demi-place « sur l'arc »), `vague_5_tier_2.md` (version, la meute sur l'arc), `vague_6` à `vague_9` (versions ; « le cadre du tier 4 / 5 » devient « la ronce de barre »), `vague_2_visuel.md` (une ligne en tête : « remplacée en partie par B9x »).
5. **Les catalogues** : `catalogue_ennemis.md` (§1, colonne Version ; définition de ✅, plus « 128 × 192 » ; les trois ✅ du tier 1 repassés en 🟡 ou gardés, selon Q2) et `catalogue_mecanismes.md` (la légende de la colonne « Vague », ligne 9, qui écrit les versions).
6. **`docs/INDEX.md`** : la ligne du cadrage (la date neuve), celle du chantier (la fiche 3 bis), celle du deck (« tranché par B94 à B9x »).
7. **L'art**, après ses propres questions : `art_src/docs/workflow_creature.md` (la résolution, aujourd'hui « toujours 128 × 192, générée 8 fois plus grande » ; la grille ; la palette ; le LoRA ; l'aperçu « sur un fond de fenêtre » ; la phrase sur `frame_tier.py` et la fenêtre de 64 × 96), `.claude/skills/workflow-creature/SKILL.md` si l'ordre des étapes change, `art_src/docs/workflow_fond.md` marqué abandonné ou rangé aux archives, `art_src/tools/README.md`.
8. **Le vault, par `memory-bank-sync` et jamais à la main** : un ADR de programme sur le modèle d'ADR-110, « Une vague de plus : la mise en scène en 3 bis », sans code. Puis, à la fin de la vague 3 bis, un ADR qui amende ADR-123 (et ADR-121 sur les languettes et la fiche) : ces deux ADR ne changent que de Statut. S'y ajoutent `activeContext.md` et `decisionLog.md`.
9. **`docs/ROADMAP.md`** : seulement le paragraphe « Reste à faire » de P-05, qui décrit l'ordre, et le « tag à poser » périmé. P-08 reste clos : son livrable est construit, puis remplacé.
10. **Le suivi**, `docs/suivi_vagues_chantier/bestiaire.md` : la ligne Avancement (« sur 11 ») et la phrase « un cadre qui dit leur rang ». La section de la 3 bis s'écrira par la vague elle-même.

**Ce qui ne se touche pas** : la note `0.6.2` (publiée), la spec, le plan et le compte rendu de la vague 2 (histoire), ADR-123 hors de son Statut, le journal de la vague 3 sur sa branche.

---

## 5. Les questions au propriétaire

La classe suit l'orchestration §5 : **D** amende une décision acquise, **P** se voit du joueur. « Rec. » est la recommandation.

| # | Question | Classe | Options | Rec. |
|:---|:---|:---:|:---|:---|
| **Q1** | La recette des sprites : la valider tout de suite, avant le plateau ? | D (B80, B65 ; `workflow_creature.md`) | (a) oui : Z-Image Turbo et elusarca à 0,8, grille fine ×1, palette de la chaîne à 24 couleurs, canevas sans fenêtre ; (b) attendre la décision sur le plateau ; (c) garder 128 × 192 | **(a)**, et suspendre d'ici là le Rat en cours. Chaque jour sur l'ancienne recette produit un sprite à refaire |
| **Q2** | Les trois ✅ du tier 1 (Gobelin, Slime, Kobold) | D (B65) | (a) repassés en 🟡, puis refaits par la nouvelle recette depuis leur graine et leur figure source, peu coûteux (deck, diapositives 30, 35, 41) ; (b) gardés en 128 × 192 et agrandis ×2 | **(a)**. Le propriétaire juge la grille ×2 floue. Il faut aussi fixer **le canevas** (fixe, environ 256 × 384, avec une ligne de sol en donnée, ou variable) et **les étapes de chaîne gardées** (calques, passe de netteté, nettoyage des pixels isolés) : rec. canevas fixe avec ancre au sol, calques et nettoyage gardés, netteté à l'essai |
| **Q3** | Les ennemis d'aujourd'hui encore peints (Squelette jusqu'au tier 2, Orc jusqu'au tier 3) | D (B52, B75) | (a) avancer leur refonte dans la 3 bis : le Slime et le Gobelin sont prêts, le Squelette régénéré est maquetté, l'Orc est à produire ; (b) garder un repli fenêtre et cadre pour un ancien sprite, donc le code de la vague 2 en état transitoire ; (c) détourer leur peinture, comme le paladin (`comfy_masque.py`), peinte et lissée jusqu'à leur refonte | **(a) pour le Slime, le Gobelin et le Squelette, (c) pour l'Orc**. B52 garde sa vague pour la mécanique, et le plateau n'a qu'un seul monde |
| **Q4** | La règle d'échelle de la créature | D (B72, B90, B91) | (a) la créature en ×1 par pixel d'écran pour 1080 pixels physiques, suivant le héros et arrondie à l'entier à 10 % près (B90) : nette en 1080p et en 4K, lissée en 1440p (1,33) ; (b) paliers entiers seulement (1440p reste ×1, plus petit) | **(a)**, qui garde la raison de B90 (la taille face au héros). La ronce reste sur sa grille ×2 et le décor sur ×3, ce que le propriétaire a accepté « en forêt » (diapositive 43, à confirmer sur les autres décors) |
| **Q5** | L'arc : six ennemis, la paire de rats, la meute, la barre du haut | P (B21, B30, B18, B93) | (a) un arc resserré à six, les bords dessinés par-dessus (le pointeur suit l'ordre de dessin, déjà codé) ; (b) deux rangs ; (c) l'arc réduit à six | **(a)**. Une paire de rats occupe une place, plus serrée ; la meute deux places ; la contrainte B93 revérifiée en 1280 × 720 |
| **Q6** | La fiche de l'ennemi, sans carte à agrandir | D (B13, B40, B79, B84, B89) | (a) plus d'agrandissement : le halo ambre, le plateau estompé (B36) et le panneau ; (b) un agrandissement modéré et lissé ; (c) un portrait agrandi dans le panneau | **(a)**. B40, B79, B84 et B89 deviennent caduques et le code de l'agrandissement tombe |
| **Q7** | Où se pose la barre : au-dessus du sommet de la créature ou du corps (la faux de la Faucheuse) | P | (a) un point d'ancrage en donnée par sprite (le haut du corps), l'arme passant derrière la barre ; (b) le haut de la boîte englobante | **(a)**. Le deck le soulève, diapositive 43 |
| **Q8** | La largeur et la taille de la ronce de barre par tier ; les boss | P (B73, B81, B82) | (a) les cinq ronces de `maquette_barre.py`, la largeur de barre fixe par tier, un boss portant la ronce de son tier ; (b) une largeur qui suit la créature | **(a)**, la règle de B73 transposée |
| **Q9** | Les icônes sous les pieds : le survol, le débordement | P (B14, B39, B92) | (a) au survol de la créature, la ligne se déroule (nom, valeur, durée) ; au doigt, la fiche ; au-delà d'une ligne, deux lignes centrées ; (b) les icônes seules, avec une infobulle par icône ; (c) les icônes seules, le détail dans la fiche uniquement | **(a)**, qui garde l'information que B14 promettait à la souris. La taille des icônes reprend B92 |
| **Q10** | Le héros sans fond | P | (a) dans la 3 bis, les trois illustrations de classe (berserker, mage, paladin) détourées, à la taille d'aujourd'hui (268 px), avec une ombre ; (b) un sprite de héros en pixel art par classe, dans la 3 bis ; (c) le héros reste une carte | **(a)**. Le sprite de héros et son échelle ont leur propre cadrage, plus tard : le mettre dans la 3 bis allongerait le chemin critique |
| **Q11** | La gangue de gel, le halo et le liseré de repos sur un décor sombre | P | (a) la gangue et le halo deviennent des contours de silhouette, sans liseré permanent, plus une règle de décor (une bande plus claire derrière l'arc, contrôlée par `decor_controle.py`) ; (b) un liseré permanent (l'étape abandonnée par `5daa4b38`) | **(a)** : la nouvelle recette rend déjà la Faucheuse lisible au repos dans le donjon (diapositive 42) |
| **Q12** | Où placer le redesign | D (B45, B61) | A : « 3 bis » en `0.6.4` ; B : dans la vague 4 ; C : après `0.7.0` (§3.2) | **A** |
| **Q13** | Les numéros de version | D (B61, B69 ; README §1) | (a) le tier 5 en `0.6.10`, les boss gardent `0.7.0` ; (b) tout avance d'un cran, les boss en `0.7.1` | **(a)**, comme le précédent d'ADR-110 qui gardait le jalon. `release.yml` et le nom de dossier du site sont à vérifier pour `0.6.10` |
| **Q14** | La main en bas, le héros à sa taille, l'arc remonté (+20 px au centre, +36 px aux bords) | P | Retenus sur maquette (diapositives 18 à 21) | Les écrire tels quels |

**Les décisions à écrire après le « ok »** (B94 et suivantes) : la recette (Q1, Q2), le plateau sans fond ni cadre et sa lecture (Q5 à Q11, Q14), l'échelle (Q4), les peintures (Q3), puis la place dans le programme et les versions (Q12, Q13). Toutes sont posées en une fois, sur maquettes, comme B83 à B93.
