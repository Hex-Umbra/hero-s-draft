# Étude B — la chaîne des sprites face au plateau sans fond ni cadre

> Étude en lecture seule, le 27/11/2026, sur la branche `art/sprites-tier-1` (worktree `roguelike_card_game-sprites-tier-1`) et sur `main`. Aucun fichier du dépôt n'a été modifié, ComfyUI n'a pas été lancé. Les mesures viennent d'un script jetable (`docs/possible_upgrades/27-11-2026_plateau_sans_cadre/maquettes/mesure_grille.py`) qui relit les cinq `.aseprite` livrés par Aseprite (dossier de travail redirigé vers le scratchpad) et met les figures sur la grille fine ×1 avec le code de `maquette_grille.py` ; **le masque y est approché par le code** (fond relié au bord, à 18 en Lab de sa médiane), pas par BiRefNet : les comptes de pixels sont justes à quelques pour cent près, les bords non.

## 0. Trois constats préalables, qui changent le cadre de la question

1. **La vague 2 est livrée, fusionnée et taguée.** Le deck du 27/11 (diapositive 2) dit « La vague 2 (`0.6.2`, le visuel) n'est pas commencée : rien n'est encore codé ». C'est faux pour `main` : la PR #62 (`feat/v0.6.2-cadres-et-decors`) est fusionnée le 25/11 à 21 h 47, le tag `v0.6.2` existe, `pubspec.yaml` de `main` est en `0.6.2+1`, et B83 à B93 ont été tranchées sur ses tests. La branche des sprites part d'avant (`merge-base` = `e2a96432`), d'où l'erreur. Le plateau sans fond ni cadre **défait donc du code livré** : `lib/game/components/entities/enemy_card.dart` (la carte en cinq calques, §5.3 de la spec), `lib/game/systems/creature_fit.dart`, `window_background.dart`, `board_scale.dart` (le palier du cadre), la rangée (`enemy_row.dart`), et les tests `creature_fit_test`, `window_background_test`, `referential_integrity_test` (qui exige un `sprite.png` de 128 × 192 ou contenant le rectangle de B75). Ce n'est plus « changer d'avis avant de coder », c'est une vague visuelle de plus.
2. **Le cadrage et le workflow divergent déjà sur la palette.** B80 (`main`, cadrage §1) dit « Les créatures, les cadres et les fonds de fenêtre restent en Apollo exact ». Le workflow des créatures a décidé la palette propre le 26/11 (12 couleurs, Ward), et le deck propose 24 : aucune décision B ne l'a encore enregistré. Toute décision sur la nouvelle recette doit amender B80 en même temps.
3. **Le code livré dessine déjà les créatures à 1,5 pixel d'écran en 1440p.** `BoardScale.creature = frame / 2` ; B91 donne `frame` = ×3 net en 1440p, donc la créature à 1,5, avec `crisp` vrai et `FilterQuality.none` : des pixels inégaux, un sur deux doublé. La règle « la créature à la moitié, sur des pixels entiers » de B72 ne tient plus depuis B91. Ce défaut existe aujourd'hui ; il devient plus visible avec une grille fine (§3).

## 1. La chaîne d'aujourd'hui, et ce que la nouvelle recette en fait

### 1.1. La chaîne actuelle (`art_src/docs/workflow_creature.md`, conduite par `.claude/skills/workflow-creature/SKILL.md`)

| Étape | Ce qu'elle fait | Porte du propriétaire | Outil |
|:---|:---|:---|:---|
| 1. Brief | Quatre blocs de questions (identité, corps et pose, équipement, tenue et couleurs), écrits dans `<nom>_brief.md` | **Une par bloc**, puis la validation du brief | — |
| 2. Guide | OpenPose + contours de l'équipement ; depuis le 27/11, seulement si la pose ne sort pas en génération libre | **L'accord sur le guide** | `creature_<nom>_pose.py`, `pose.py` |
| 3. Design | Tours de 6, puis 3-4, puis 1-2 images ; depuis le 26/11, Z-Image Turbo + elusarca 0.8 en génération libre ; variation sur une graine | **Le choix, à chaque tour** | `comfy_gen.py --libre --creature --modele zimage --lora-z elusarca-pixel-art.safetensors` |
| 4. Anatomie | Compter membres et armes, corriger par le code ou par la retouche SDXL (`--retouche` n'est pas branché sur Z-Image : `comfy_gen.py:308`) | L'accord sur la figure corrigée, s'il y a correction | `comfy_gen.py --retouche`, scripts `.work/` |
| 5. Détourage | Cases de 8 px comparées au fond local, trous bouchés, pieds sur y = 183 ; ou masque BiRefNet + `--miettes` | — (l'agent contrôle `_detouree.png`) | `creature_detour.py`, `comfy_masque.py` |
| 6a. Grille + calques | Grille fixe de 8 px (`--grille-fixe`) lue au **cœur** de chaque case (marge 0,25), palette propre 24 → **fusion de Ward à 12**, pixels isolés repris, points clairs retirés, petites taches fondues ; calques par mots SAM3, chacun complété sous ceux qui le couvrent ; ombre en premier calque | **L'accord sur la planche des calques** | `creature_mots_layers.py`, `creature_layers.py` |
| 6b. Passe de netteté | Repérage des candidats, tri à l'œil, retouches case par case dans `<nom>_retouches.json` | **L'accord sur la liste**, puis **l'accord sur l'avant / après** | `creature_retouche.py reperer / appliquer` |
| 7. Contrôle en situation | La créature sur trois fonds de fenêtre, dans le cadre de son tier, à côté des autres | **La validation du design** | `creature_controle.py`, `frame_tier.py` |
| (7 bis) Réduire / agrandir | Facteur choisi sur maquette, puis tout reprend à l'étape 5 : détourage, calques, corrections, passe de netteté | Le facteur, puis toutes les portes de 5 à 7 | `creature_reduire.py` |
| 8. Retouche Aseprite | Fragments mal rangés, bords | — (au propriétaire) | Aseprite |

**Format de sortie :** `<nom>.aseprite` indexé, **128 × 192**, généré à 1024 × 1536 (×8), ligne de sol y = 183, calque Ombre en bas, palette propre de 12 couleurs (8 pour le Slime), plus un aperçu `<nom>_foret.aseprite` sur un fond de fenêtre. Le jeu l'affiche dans une fenêtre de 64 × 96 pixels de cadre (B73), à `frame / 2`, soit 1 pixel d'écran par pixel de sprite en 1080p. Le liseré de lumière est abandonné depuis le 25/11.

**Ce que coûte une créature, mesuré sur le Kobold (27/11, `kobold_brief.md`) :** 5 portes de brief, 5 tours de design, l'accord sur les calques, une correction de forme de la hampe (4 cases), une passe de netteté (17 retouches, 26 cases, 2 portes), le contrôle, puis **l'agrandissement à ×1,2 qui refait tout** : détourage, calques, corrections rejouées, 39 nouveaux candidats, 28 retouches et 44 cases, 2 nouvelles portes, nouveau contrôle. Environ 17 portes dans la journée, dont 8 après le choix de la graine. Le Gobelin : 16 tours (SDXL puis Z-Image), 3 retouches / 26 cases. Le Slime : 1 tour, réduit à 70 %, 5 retouches / 7 cases.

### 1.2. Ce qui « perd de la qualité » : mesuré

| Créature | Livré (128 × 192) : corps, pixels opaques, couleurs, pixels isolés | Grille fine ×1, 24 couleurs (sans nettoyage) | Facteur figure → art |
|:---|:---|:---|:---|
| Slime | 78 × 68, 3 569 px, 7 coul., 0,6 % | **154 × 136**, 14 153 px, 24 coul., 9,2 % | 4,0 |
| Gobelin | 97 × 131, 6 851 px, 12 coul., 2,8 % | **190 × 262**, 27 036 px, 24 coul., 9,5 % | 4,1 |
| Kobold | 126 × 153, 8 136 px, 12 coul., 0,9 % | **252 × 306**, 35 687 px, 24 coul., 14,6 % | 4,0 |
| Squelette (Z-Image 415857, maquette) | 63 × 109, 3 097 px, 32 coul. (ancien Apollo), 23,5 % | **127 × 218**, 15 875 px, 24 coul., 19,3 % | 6,2 |
| Faucheuse (Z-Image 164670, maquette) | 99 × 183, 6 723 px, 23 coul., 9,0 % | **266 × 366**, 44 598 px, 24 coul., 12,7 % | 3,5 |

- **Quatre fois plus de pixels** à hauteur d'écran égale (le Gobelin passe de 6 851 à 27 036), et **deux fois plus de couleurs**. La moyenne BOX laisse 3 700 à 17 400 couleurs distinctes avant la palette : elle conserve le modelé que la lecture « au cœur de la case » de 8 px et la fusion à 12 écrasaient.
- Le deck (diapositive 28) l'avait vu : « ce qui appauvrissait le livré, c'est surtout la palette de 12 couleurs et le nettoyage, pas la grille ». À 12 couleurs sur la grille ×1, les pixels isolés tombent de 9-15 % à 2,5-5 % sans aucun nettoyage : **la palette fait l'essentiel du « bruit »**, et à ×1 un pixel isolé est un pixel d'écran, qui se lit comme une texture, pas comme une saleté.
- **Le facteur figure → art est de 3,5 à 6,2** : un pixel d'art moyenne 12 à 38 pixels générés. C'est proche de la finesse réelle de Z-Image à 1024 × 1536 ; il n'y a pas de marge pour aller plus fin, et une créature plus haute que ~400 px d'art (facteur < 3) commencerait à manquer de détail sur une toile de 1536 de haut (§3.4).

Les planches de contrôle de ces mesures (livré ×2 et ×1 à 24 couleurs, côte à côte, et un PNG par créature) sont restées dans le scratchpad de la session, non versionnées ; `mesure_grille.py` les refait.

### 1.3. Ce que la nouvelle recette garde, change ou retire

| Élément | Sort | Pourquoi |
|:---|:---|:---|
| Brief en 4 blocs | **Gardé**, un champ change : la taille se donne en **pixels d'art = pixels d'écran en 1080p** (ex. 260 px de haut), plus en part de 192 | Le cadre fixe disparaît |
| Guide OpenPose / contours | **Gardé en secours**, comme depuis le 27/11 | La Faucheuse en attaque d'élan vient du prompt, sans guide |
| Génération Z-Image + elusarca 0.8, tours de graines, variation sur graine | **Gardé tel quel** | C'est la conclusion du propriétaire |
| Correction d'anatomie | **Gardée**, mais sans retouche Z-Image (non branchée) : par le code, ou à la main sur la grille finale | — |
| Détourage par cases de 8 px (`creature_detour.py`) | **Retiré** au profit de BiRefNet (`comfy_masque.py`) + `--miettes` | Z-Image n'a pas de grille ; le masque se réduit en BOX avec seuil 128, comme l'image |
| Cadrage 128 × 192, ligne de sol 183 | **Changé** : taille libre, ligne de sol à une marge fixe sous les pieds (§4) | Plus de fenêtre |
| Grille fixe 8 px, lecture au cœur | **Changée** : réduction BOX à la hauteur cible, alpha seuil 128 (`maquette_grille.py`) | C'est ce qui garde le détail |
| Palette propre, médiane 24 + accents, Lab nearest | **Gardée** ; la fusion de Ward **s'arrête à 24** (ou un budget à trancher) au lieu de 12 ; la cible « 4 couleurs × 3 clartés » du 26/11 est **à abandonner ou à revoir** | À ×1, 12 et 24 se distinguent à peine (deck, diap. 29) ; c'est un choix du propriétaire |
| Pixels isolés, points clairs, petites taches (`clean_isolated`, `remove_specks`, `absorb_blobs`) | **Suspendus** jusqu'à un essai : leurs seuils sont en cases (16, 3, 2 cases) et valent 4 fois moins de surface à ×1 ; ils risquent d'effacer le détail gagné | Le deck a jugé le résultat *sans* nettoyage |
| Calques SAM3 par mots | **Gardés, en option** (§2) | La source éditable |
| Passe de netteté (`creature_retouche.py`) | **Retirée par défaut** | 80 candidats à 128 × 192 deviendraient plusieurs centaines à ×1 ; à 1 px d'écran, ce qu'elle retirait ne se voit plus |
| Liseré | Reste abandonné ; la lisibilité sur décor sombre passe par le design et par le ciblage sur la silhouette (§7) | — |
| Réduire / agrandir (`creature_reduire.py`) | **Retiré** : la taille devient un paramètre de la mise sur la grille, rejouée en une commande | Supprime la reprise complète qu'a coûtée le Kobold |
| Contrôle en situation (`creature_controle.py`, cadre + fonds de fenêtre) | **Remplacé** par un contrôle en arc sur les trois décors de combat (à tirer de `maquette_arc.py` / `maquette_toutes.py`) | Plus de cadre |
| Retouche Aseprite | Gardée, au propriétaire | — |

### 1.4. La chaîne proposée, avec ses portes

| # | Étape | L'agent seul | Porte |
|:---|:---|:---|:---|
| 1 | Brief (4 blocs) ; taille en px d'art à 1080p | écrit le brief | **une par bloc + validation** (inchangé) |
| 2 | Guide, seulement si la pose ne sort pas | trace | **accord sur le guide** |
| 3 | Design, Z-Image + elusarca 0.8, libre ; 1024 × 1536, ou une toile plus large pour une créature large | lance, regarde, journal | **choix à chaque tour** |
| 4 | Anatomie | compte, corrige sur copie | accord s'il y a correction |
| 5 | Masque BiRefNet + miettes | contrôle le détourage | — |
| 6 | Grille fine ×1 : BOX à la hauteur du brief, alpha 128, palette propre (budget à trancher), Lab nearest, ombre en calque, pieds sur la ligne de sol | une commande (outil neuf tiré de `maquette_grille.py`) ; mesure les traits fins (§7.1) | — |
| 7 | Contrôle en arc, sur forêt, donjon et cimetière, en 1080p taille réelle + gros plan ×2 ; trois questions : lisible au repos sur chaque décor ? traits fins tenus ? taille juste dans l'arc ? | fait la planche | **validation du design et de la taille** ; une taille refusée se rejoue à l'étape 6, sans rien d'autre |
| 8 | Calques par mots (si la source éditable est voulue) | cherche les mots, écrit la recette | **accord sur la planche des calques** |
| 9 | Retouche à la main (dont épaississement d'un trait fin si demandé) | — | au propriétaire |

**Après la graine : 2 portes (contrôle, calques), contre 6 à 8 aujourd'hui**, et un changement de taille ne coûte plus qu'une commande et une planche. Mettre le contrôle *avant* les calques évite de refaire les calques si la taille change.

## 2. La source éditable : un sprite ×1 peut-il rester en calques ?

**Oui, techniquement.** `creature_mots_layers.py` raisonne en cases, pas en pixels de 8 : ses masques SAM sont calculés sur la figure (`word_cells`), puis ramenés aux cases ; il suffit de les ramener au **même BOX que l'image** (seuil 128) au lieu de `/ CELL`. Les masques SAM, à 3,5-6 px de figure par pixel d'art, seront même *plus* précis qu'à 8 px. `aseprite_io.check_independent` et l'aller-retour Aseprite ne dépendent pas de la taille. Un `.aseprite` indexé de 24 couleurs tient sans peine (limite 255).

**Ce qu'il faut adapter :** `CELL = 8` est en dur dans `creature_detour.py:32` et importé par `creature_layers.py:49` (dont `run()` exige `cadree = silhouette × 8`) ; `REACH = 8` (complétion sous un calque couvrant) devrait doubler à 16 pour la même distance à l'écran ; les seuils de taille de tache (16, 3, 2 cases), quadrupler en surface ; `cast_shadow` / `footprint_shadow` pensés sur la ligne 183.

**Ce qui se garde :** l'indexation sur une palette qu'on retouche couleur par couleur ; les calques objets complets (masquer l'arme montre le corps) ; l'ombre en calque à part, que le jeu peut masquer.

**Ce qui se perd :**
- **La retouche « case par case » change de nature.** 27 000 à 45 000 pixels au lieu de 3 000 à 8 000 : une même zone demande quatre fois plus de clics, et un pixel retouché vaut un pixel d'écran en 1080p, à peine visible. La retouche à la main devient de la peinture fine, plus du pixel art à gros grain. Les `_retouches.json` existants ne se rejouent pas (toutes les cases changent, comme après l'agrandissement du Kobold).
- **La complétion sous les calques invente quatre fois plus de pixels cachés** (la jambe sous le pagne) : plus de surface où l'algorithme peut se tromper, à vérifier sur la planche.
- **L'aller-retour aplati = calques** reste exact ; c'est seulement l'économie de la main qui baisse.

**Recommandation :** garder les calques, mais comme étape optionnelle *après* la validation du design et de la taille (porte 8). La valeur « éditable » est surtout de pouvoir masquer l'arme ou l'ombre et recolorer une palette ; elle survit à ×1.

## 3. La densité de pixels

### 3.1. Ce qui cohabiterait à l'écran

| Élément | 1080p | 1440p | 4K | 2880 × 1800 (Chrome, 200 %) | 1280 × 720 |
|:---|:---|:---|:---|:---|:---|
| Décor 640 × 360 (B74, B88 : couvre, jamais lissé) | 3 | 4 | 6 | 5 (cadré, rogné) | 2 |
| Ronce / barre / gemmes, au palier du cadre (B91) | 2 | 3 | 4 | 3,31 lissé | 1,42 lissé |
| Créature d'aujourd'hui (frame / 2) | 1 | **1,5, non lissé** | 2 | 1,65 lissé | 0,71 lissé |
| Créature ×1, si elle suit le décor (décor / 3) | 1 | 1,33 | 2 | 1,67 | 0,67 |

- **Les deux seuls écrans où une créature ×1 est nette au plus proche voisin : 1080p (×1) et 4K (×2).** En 1440p et sur l'écran du propriétaire (2880 × 1800), elle est fractionnaire.
- À 1,33-1,5 **au plus proche voisin**, une grille d'un pixel est le pire cas : un trait de 1 px devient tantôt 1, tantôt 2 px, et la hampe du Kobold « bégaie ». **Lissée** (`FilterQuality.medium`, comme B85), elle s'adoucit légèrement : le deck a jugé le « brut lissé » riche mais pas pixel art, à 1 px de densité ; à 1,33 le flou est d'un demi-pixel d'écran, probablement acceptable.
- En 1280 × 720 et dans la fenêtre restaurée, la créature passe **sous** 1 : elle se réduit, et le détail gagné disparaît en partie. C'est le statu quo de B85 (lissé, « la netteté n'y est pas recherchée »).

### 3.2. Ce que deviendrait la règle B90/B91

B90/B91 arrondissent à un entier quand la cible est à 10 % près. Pour une grille ×1, la règle à écrire serait : **l'échelle de la créature = celle du décor / 3** (ou celle du cadre / 2, à trancher), arrondie à l'entier à 10 % près, sinon lissée. Concrètement : net en 1080p et 4K, lissé ailleurs. La variante « palier entier coûte que coûte » (×1 en 1440p) rendrait les ennemis 25 % plus petits face au héros et au décor qu'en 1080p, ce que B90 a justement corrigé. **L'agent recommande : lissé hors 1080p / 4K**, à confirmer par le propriétaire sur une capture 1440p et sur son 2880 × 1800.

Écart de densité 3 : 2 : 1 (décor, ronce, créature) en 1080p : le deck dit « l'œil l'accepte en forêt, à confirmer sur d'autres décors ». C'est le même rapport sur tous les écrans si la créature suit le décor ; c'est l'argument pour lier la créature au décor plutôt qu'au palier du cadre.

### 3.3. Taille fixe par tier, ou taille libre ?

**Taille libre, densité unique, ancre au sol.** La densité (1 px d'art = 1 px d'écran en 1080p) est la même pour tout le bestiaire : c'est ce qui donne « un seul bestiaire » (deck, diap. 41). La taille de chaque créature se choisit à la porte 7, comme aujourd'hui (« Le tier fixe la richesse, jamais la taille », workflow §Le principe). Une taille fixe par tier forcerait le Slime (136 px) et la Faucheuse (366 px) dans la même boîte, et rendrait au Rat le problème de B17/B72.

### 3.4. Les limites de taille, mesurées sur l'arc de `maquette_arc.py`

Les pieds tombent en y = 390 (centre), 436 (±32°), 558 (±64°) ; la barre se pose 36 px au-dessus du corps (13 × U + 10) et doit rester sous 56 px (B93). D'où, en 1080p :

| Place | Hauteur max du corps | Largeur disponible (entre centres voisins) |
|:---|:---|:---|
| Centre (le plus loin) | **≈ 298 px** — le Kobold, 306, déborde déjà (« touche presque le haut », diap. 20) | ≈ 400 px |
| ±32° | ≈ 344 px | 280 à 400 px |
| ±64° (bords) | ≈ 466 px | ≈ 280 px vers l'intérieur, l'écran vers l'extérieur |

- Les cinq ennemis testés tiennent : 136 à 366 px de haut, **127 à 266 px de large** (la Faucheuse et sa faux, 266, dépasse déjà la largeur de l'ancien canevas ×2 de 256).
- **La place dépend de la hauteur** : une créature haute ne peut pas aller au centre. Il faut une règle de placement (les hautes aux bords), et elle croise la règle des six ennemis et plus (deck, diap. 22).
- **Côté génération**, au-delà de ~400 px de haut le facteur figure → art passe sous 3 sur une toile de 1536 : un tier 5 ou un boss plus grand demande une toile plus haute (Z-Image accepte d'autres tailles ; non essayé ici) ou accepte moins de détail. **Les boss** (aucun concept, B47) ne tiennent pas dans l'arc à cette densité au-delà de ~466 px : il leur faudra une place à part (centre reculé, arc ouvert), à cadrer avec eux.
- **Le Rat à demi-place** (B17, B72, catalogue #3) devient simple côté art : on le dessine à sa hauteur réelle (≈ moitié d'un Gobelin, ~130 px), sans réduction dans l'image. Côté jeu, la demi-place doit entrer dans la règle de l'arc.

## 4. Le format que le jeu chargerait

**Aujourd'hui sur `main`** : `assets/data/enemies/<id>/sprite.png`, déclaré par `spritePath` dans `enemy.json` ; les quatre sont des peintures RGBA de 1696 × 2528 (1694 pour le Squelette). La spec de la vague 2 (`docs/superpowers/specs/2026-11-25-p05-cadres-et-decors-design.md`, §5.4, §10.2, A12) prévoit pour un sprite neuf : `sprites/<famille>/tier_<n>/<nom>.aseprite` → `sprite.png` **de 128 × 192 exactement**, calques visibles (Ombre comprise), reconnu à sa taille par `creatureFitOf` (pas de champ dans `enemy.json`), et gardé par `referential_integrity_test`.

**Avec la grille ×1 :**
- **Un PNG RGBA de taille libre**, ~150 × 140 à ~270 × 380 avec la marge d'ombre : quelques dizaines de Ko, plus petit que les peintures d'aujourd'hui (6,7 à 6,8 Mo chacune, mesuré sur `main`). Rien à craindre en poids.
- **`creatureFitOf` casse** : une image qui n'est ni 128 × 192 ni une peinture est « étirée à la fenêtre » (§5.4) : le Gobelin de 190 × 262 serait écrasé dans 64 × 96. Le test d'intégrité refuserait le fichier. Les deux changent avec la vague qui fait le plateau.
- **L'ancre** : l'agent recommande, dans l'esprit d'A12 (« la règle se lit sur l'image »), **une convention plutôt qu'un champ** : la ligne de sol à une marge fixe du bas du canevas (par exemple 18 px, le double des 9 d'aujourd'hui, pour loger l'ombre), le centre horizontal au milieu du canevas, et le haut du corps lu sur l'alpha (comme `maquette_arc.py`, qui pose la barre sur `body.getbbox()`). Un champ `spriteAnchor` dans `enemy.json` ne deviendrait utile que pour une créature asymétrique (une faux qui dépasse d'un côté) : la barre « au-dessus du corps, l'arme derrière » (deck, diap. 43) demanderait alors soit un champ, soit un calque Arme exporté à part. **Le calque Ombre** pourrait aussi sortir dans un second PNG si le jeu doit la masquer selon le décor (workflow, « Le cadrage est commun ») : à trancher.
- **Le modèle `enemy_data.dart`** ne change que si un champ d'ancre est retenu ; sinon, aucun schéma JSON ne bouge.

## 5. Les 33 sprites : où on en est, et ce qu'ils deviennent

| Créature | État (catalogue de la branche) | Source réutilisable | Sous la recette ×1 |
|:---|:---|:---|:---|
| Slime (t1) | ✅ 26/11 | `slime_figure_brute.png` = la base réduite à 70 % (graine 617365) ; la pleine taille aux archives (`archives/sprites/slimes/tier_1/2026-11-26_pleine_taille/`) | **Remise sur la grille seulement**, depuis la pleine taille : masque + grille + contrôle |
| Gobelin (t1) | ✅ 25/11 (le Z-Image validé le 26/11) | `gobelin_figure.png`, graine 44909 | **Remise sur la grille seulement** |
| Kobold (t1) | ✅ 27/11 | `kobold_figure_brute.png` est la base **agrandie ×1,2** (déjà interpolée, aile coupée) ; l'originale de la graine 743595 est aux archives (`2026-11-27_avant_agrandissement/`) | **Remise sur la grille depuis l'originale**, à 306 px ou moins (elle déborde au centre, §3.4) ; décision sur la hampe |
| Squelette (t2) | 🟡 en itération (SDXL) | prompt dans les métadonnées ; six graines Z-Image essayées (261130 … 179175), choisies « pour la maquette seulement » | **Un tour de design** dans le workflow, puis grille |
| Faucheuse (t3) | 🟡 validation non tracée (SDXL, pose imposée) | six graines Z-Image (777028 … 110928) ; garde son attaque en élan (propriétaire, 27/11) | **Un tour de design**, puis grille |
| 28 autres | ❌ (dont 6 au tier 1 : Rat, trois slimes élémentaires, Araignée, Corbeau ; le Rat alpha repart de zéro en `rat/tier_2/`) | — | Chaîne neuve complète |

`art_src/sprites/rat/` (non suivi) n'est pas compté.

**Coût par sprite, en portes du propriétaire :**
- **Ancienne chaîne, après le choix de la graine : 4 à 8 portes** (calques, liste et avant / après de la netteté, contrôle ; et le double si la taille change, comme le Kobold).
- **Nouvelle chaîne, après le choix de la graine : 1 porte (contrôle et taille) + 1 optionnelle (calques).**
- **Les trois tier 1 livrés : ~1 porte chacun**, aucune génération (BiRefNet seul tourne). Leur travail de calques et de netteté est perdu (archivable), pas leur design.
- Le brief et les tours de design ne changent pas : c'est là qu'est l'essentiel du temps (16 tours pour le Gobelin, 5 pour le Kobold, 1 pour le Slime).

**Effet sur le chemin critique (B51 : une vague ne s'ouvre qu'avec tous ses sprites) :**
- La vague 4 (`0.6.4`, tier 1) attend 9 sprites : 3 à remettre sur la grille, 6 à produire. La recette ×1 raccourcit chaque production d'environ la moitié de ses portes, et supprime la boucle « agrandir = tout refaire ».
- **Mais le plateau sans cadre ajoute une condition** : les anciens sprites peints (B75) ne peuvent pas s'afficher sans fenêtre. En `0.6.4`, le Squelette (t2) et l'Orc (t3, ❌, rien de produit) seraient encore des peintures. Il faut soit **avancer le Squelette et l'Orc** au tier 1 (2 sprites de plus avant `0.6.4`), soit un mode mixte (cadre gardé pour les anciens), soit détourer les peintures au BiRefNet comme le paladin du deck (`maquettes/paladin_detoure.png`) en état transitoire. À trancher.
- **Les sprites ×1 restent compatibles avec le plateau à cadre** : un ×1 réduit de moitié (BOX + palette) redonne un 128 × 192 de la densité d'aujourd'hui (le Kobold ×1, 252 × 306, redonne 126 × 153, sa taille livrée). **Passer la recette à ×1 maintenant ne ferme aucune porte**, quel que soit le choix du plateau ; l'inverse n'est pas vrai.

## 6. L'art de la vague 2 : ce qui devient inutile, ce qui se reprend

**Inutile :**
- Les **trois fonds de fenêtre de forêt** (`art_src/fonds/forest/forest_window_{1,2,3}.aseprite` → `assets/data/locations/forest/window_*.png`), leur tirage (B87, `window_background.dart`), et le **workflow des fonds** (`art_src/docs/workflow_fond.md`). Ils étaient déjà « dormants » (spec de la vague 2, table des états transitoires : la peinture opaque d'un ancien sprite les couvre jusqu'à la vague 4) : **le joueur ne les a jamais vus**.
- Les **cinq cadres comme cadres** (`art_src/cadres/tier_*.aseprite` → `assets/data/frames/tier_*.png`, 88 × 120 à 120 × 152), le gabarit de B77, le contour autour de la fenêtre de B78, les géométries de B73.
- Le contrôle `creature_controle.py` (cadre + fonds) et les aperçus `<nom>_foret.aseprite` sur fond de fenêtre.

**Réutilisable :**
- **Le dessin de la ronce** : `art_src/tools/frame_tier.py` sait déjà tracer la ronce avec la barre pour fenêtre (`maquettes/maquette_barre.py`, diap. 14-17). Les décisions B81 (progression par tier, écusson, gemmes vertes à blanches) et B82 (cuivre `ad7757`, rampe d'encre, violet `df84a5`) passent telles quelles à la barre.
- **Les trois décors de combat 640 × 360** (forêt, donjon, cimetière), entièrement : ils deviennent *le* fond des créatures, ce qui renforce leur rôle de lisibilité (la bande derrière l'arc doit rester claire, deck diap. 8).
- La couture de lieu (B66, B76) et le cadrage du décor (B88).
- La règle d'arrondi à 10 % (B90), en changeant ce qu'elle arrondit (§3.2).

## 7. Les risques

1. **Les traits fins.** La hampe du Kobold fait 1 à 2 px à ×1 (deck, diap. 34) ; la chaîne l'avait élargie à 4 cases, soit 4 px d'écran aujourd'hui. Risque réel sur décor sombre et en 1280 × 720 (×0,67 : un trait de 1 px devient un demi-pixel). Parades : une **mesure automatique d'épaisseur minimale** dans l'outil de grille (signaler tout trait d'une couleur de moins de 2 px sur plus de N rangées), puis épaississement par le code sur copie (la règle « une largeur choisie en cases reste en cases » existe) ou à la main. À trancher : une règle « 2 px minimum » pour armes et membres.
2. **Créatures sombres sur décors sombres.** La Faucheuse de Z-Image se lit pour la première fois sur le donjon (deck, diap. 42), grâce à une robe bleu ardoise : c'est un gain de design, pas de grille. Le risque reste pour les créatures sombres à venir (Loup des ombres, Chevalier spectral, Liche, Cavalier de la mort). Le liseré est abandonné (25/11) ; les parades restantes : la phrase de palette du brief (une clarté minimale de la silhouette), une règle de dessin des décors (zone claire derrière l'arc), le ciblage sur la silhouette (qui ne règle que l'état ciblé). Le contrôle de la porte 7 doit se faire **sur les trois décors**, pas seulement la forêt.
3. **La cohérence sur 33 sprites.** Le même modèle, le même LoRA, la même densité et la même mise sur la grille donnent une parenté forte (deck, diap. 41). Mais **chaque créature a sa palette propre** : rien ne garantit que 33 palettes de 24 couleurs vont ensemble (saturation, température). Parade possible : un contrôle de « bestiaire » en planche, tous les sprites livrés côte à côte sur chaque décor, à chaque livraison ; éventuellement une borne de saturation. La taille libre demande aussi une **échelle relative** tenue (un Rat, un Gobelin, un Orc, un Ogre) : une table des hauteurs par créature dans le catalogue l'éviterait.
4. **La dérive des prompts.** Les prompts vivent dans les métadonnées des figures (`comfy_meta.py lire`) et dans les briefs. Z-Image ignore les poids `(mots:1.4)` et le négatif (CFG 1) : les prompts SDXL du Squelette et de la Faucheuse « tels quels » contiennent des poids et des exclusions sans effet. Une graine Z-Image explore peu (les six se ressemblent) et garde sa créature d'un prompt à l'autre (leçon du Kobold) : bon pour varier, mauvais pour explorer. Le vocabulaire de tier du workflow (étape 3) est écrit pour SDXL ; il est à réétalonner sous Z-Image.
5. **Le LoRA elusarca : licence et disponibilité.** Il est référencé dans `art_src/tools/README.md` (prérequis : `elusarca-pixel-art.safetensors` dans `loras/`, « licence Apache 2.0 »), passé en argument `--lora-z` à `comfy_gen.py` (non codé en dur), et cité dans `workflow_creature.md` et les trois briefs livrés. **Aucune source (URL), aucun auteur vérifiable, aucune empreinte (SHA-256) n'est consignée**, et le fichier n'a pas été trouvé dans les chemins usuels de ComfyUI pendant l'étude (non cherché plus loin). Toute la DA du bestiaire en dépendrait : si le fichier disparaît de son hébergeur ou change de version, les 33 sprites ne se refont plus. À faire : noter l'URL, la version, la licence lue et l'empreinte dans le README ; garder une copie hors du dossier ComfyUI ; rejouer une figure après chaque mise à jour (`comfy_meta.py rejouer`, déjà prévu).
6. **Le Rat à demi-taille** : sans difficulté côté art (§3.4) ; côté jeu, sa demi-place dans l'arc est à concevoir.
7. **La retouche Z-Image non branchée** (`comfy_gen.py:308`) : une anatomie fautive se corrige par le code ou à la main, ou en changeant de graine. Sous la recette ×1, la correction à la main sur 4 fois plus de pixels coûte plus.
8. **Le placement selon la hauteur** : une créature haute ne va pas au centre de l'arc (§3.4) ; sans règle, un tier 4-5 imposant casse la barre du haut.

## 8. Conclusion

**Faisable : oui, et la partie art est la moins chère du changement.** La mise sur la grille ×1 existe déjà en 60 lignes (`maquette_grille.py`) ; la génération ne change pas ; les calques s'adaptent en changeant la façon de ramener les masques aux cases et quelques constantes. Les trois tier 1 livrés se remettent sur la grille sans régénérer. Le coût lourd est ailleurs : **défaire et refaire le plateau de la vague 2, déjà livrée en `0.6.2`** (carte composée, fenêtre, cadres, fonds, rangée, test d'intégrité), et inventer l'arc, sa règle de placement et celle des six ennemis.

**Ce que ça apporte, mesuré :**
- 4 fois plus de pixels à hauteur égale (Gobelin 6 851 → 27 036 ; Faucheuse 6 723 → 44 598), 2 fois plus de couleurs (12 → 24), le modelé gardé (3 700 à 17 400 couleurs moyennées avant palette) : les fioles, la gemme, les côtes, les nervures des ailes que la chaîne effaçait.
- Moins de portes : 1 à 2 après la graine, contre 4 à 8, et la taille devient un paramètre au lieu d'une reprise complète.
- Un bestiaire d'une seule recette (Squelette et Faucheuse sous Z-Image), une Faucheuse lisible sur le donjon.
- La recette ×1 garde le plateau à cadre possible (un ×1 réduit de moitié redonne le 128 × 192).

**Ce que ça coûte :**
- Côté art : un outil de grille fine, l'adaptation de `creature_mots_layers.py`, un contrôle en arc, la réécriture de `workflow_creature.md` (étapes 5 à 7, réduire / agrandir) et du skill ; la perte du travail de calques et de netteté des trois livrés ; une retouche à la main plus lente.
- Côté décisions : B72, B73, B77, B78, B80, B81-B82 (déplacées), B87, B90-B91 (rattachement de l'échelle) à amender ; le workflow des fonds à archiver.
- Côté jeu : une vague visuelle de plus, qui remplace du code livré.

**Les questions que seul le propriétaire peut trancher :**
1. Le plateau sans cadre, alors que la vague 2 est livrée : nouvelle vague visuelle (où dans la suite `0.6.3` → `0.6.4` ?), ou après le tier 1 ?
2. Adopter la recette ×1 **dès maintenant** pour les 6 sprites restants du tier 1, indépendamment du plateau (recommandé par l'agent : elle ne ferme aucune option) ?
3. Le budget de couleurs : 24, 12 (à ×1 la différence se voit à peine), ou un autre ; et l'abandon de la cible « 4 × 3 » ; puis l'amendement de B80 (Apollo exact), déjà dépassé.
4. Le nettoyage après la grille : aucun (ce que le propriétaire a jugé), ou les seules reprises des pixels isolés, sur un essai avant / après ?
5. Les calques : toujours, en option, ou jamais pour les créatures simples (Slime) ?
6. L'échelle hors 1080p / 4K : lissée à 1,33-1,5 (recommandé), ou un palier entier qui change la taille relative ? Liée au décor (/3) ou au cadre (/2) ?
7. Une règle d'épaisseur minimale des traits fins (2 px ?) et qui l'applique (le code ou la main).
8. Les anciens sprites peints en `0.6.4` : avancer le Squelette et l'Orc, mode mixte, ou peintures détourées en transitoire ?
9. Les graines du Squelette et de la Faucheuse sous Z-Image, par un tour de design du workflow.
10. L'ancre : convention lue sur l'image (recommandé) ou champ dans `enemy.json` ; l'ombre exportée avec le sprite ou à part ; la barre au-dessus du corps, l'arme derrière.
11. La place des créatures hautes dans l'arc, la règle à six ennemis et la demi-place du Rat ; la place des boss.
12. Consigner la provenance et l'empreinte du LoRA elusarca avant d'en faire le socle des 33 sprites.

## Chemins cités

- Méthode et conduite : `art_src/docs/workflow_creature.md`, `art_src/docs/workflow_fond.md`, `art_src/tools/README.md`, `.claude/skills/workflow-creature/SKILL.md`
- Outils : `art_src/tools/creature_detour.py` (CELL = 8, l. 32), `creature_layers.py` (constantes l. 53-68, `snap`, `run`), `creature_mots_layers.py`, `creature_retouche.py`, `creature_controle.py`, `creature_reduire.py`, `comfy_gen.py` (Z-Image, l. 297-347), `comfy_masque.py`, `frame_tier.py`, `aseprite_io.py`
- Sprites : `art_src/sprites/{slimes,gobelin,kobold}/tier_1/`, `art_src/sprites/squelette/tier_{2,3}/`, archives `art_src/archives/sprites/`
- Exploration : `docs/possible_upgrades/27-11-2026_plateau_sans_cadre/27-11-2026_ennemis_sans_fond_ni_cadre_Opus5.html`, `docs/possible_upgrades/27-11-2026_plateau_sans_cadre/maquettes/` (`maquette_grille.py`, `maquette_arc.py`, `maquette_barre.py`, `maquette_toutes.py`)
- Décisions et vague 2 (sur `main`) : `docs/possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md` (B51, B52, B72-B93), `docs/superpowers/specs/2026-11-25-p05-cadres-et-decors-design.md` (§5.3, §5.4, §10.2, A12), `docs/chantiers/chantier_bestiaire/catalogue_ennemis.md` (la branche est plus récente que `main` : 3/33 livrés), `docs/chantiers/chantier_bestiaire/README.md`
- Code livré concerné (sur `main`) : `lib/game/components/entities/enemy_card.dart`, `lib/game/systems/board_scale.dart`, `creature_fit.dart`, `window_background.dart`, `test/unit/referential_integrity_test.dart`, `assets/data/frames/`, `assets/data/locations/forest/`
- Mesures de cette étude : `docs/possible_upgrades/27-11-2026_plateau_sans_cadre/maquettes/mesure_grille.py`
