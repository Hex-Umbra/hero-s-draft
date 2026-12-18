# Étude — le plateau de combat sans fond ni cadre : faisabilité, apport, place dans le chantier

> **Statut** : étude du 27/11/2026, **rien n'est tranché**. Elle fait suite à la [présentation du même jour](27-11-2026_ennemis_sans_fond_ni_cadre_Opus5.html), où le propriétaire a retenu sur maquettes un plateau sans fond ni cadre et une nouvelle recette de sprites. Elle mesure ce que coûterait le passage du jeu à ce plateau et ce qu'il apporterait, puis propose où le placer dans le [chantier du bestiaire](../../chantiers/chantier_bestiaire/README.md). **Aucune décision B n'est écrite** : le [cadrage](../21-11-2026_cadrage_bestiaire_P05_Fable5.md) ne change qu'après le « ok » du propriétaire (§9).
>
> **Méthode** : trois études en lecture seule, menées en parallèle sur `main` à `3b97dbd7` (vague 2 fusionnée) : le code du combat, la chaîne des sprites, le cadrage et le chantier. Leurs points clés ont été revérifiés dans le code. Les rapports complets, avec leurs références de fichiers et de lignes, sont dans `rapports/`, à côté de cette étude et de la présentation : [code](rapports/rapport_code.md), [art](rapports/rapport_art.md), [chantier](rapports/rapport_chantier.md). Le script des mesures de l'art est [`maquettes/mesure_grille.py`](maquettes/mesure_grille.py), et celui de la superposition du HUD est [`maquettes/maquette_hud.py`](maquettes/maquette_hud.py).

---

## 0. En bref

- **C'est faisable, sans obstacle technique.** Flame sait faire tout ce qu'il faut sans shader ni bibliothèque : dessiner un sprite teinté pour le contour, la lueur et la gangue, et lire l'alpha d'une image pour le sol, la boîte et la zone d'appui.
- **Mais ce n'est plus « changer d'avis avant de coder ».**
  - **La vague 2 est fusionnée, taguée et publiée** (`v0.6.2`, le 26/11). Les joueurs ont les cadres.
  - Le plateau sans cadre remplace donc du code livré : **une vague entière**, plus lourde que la vague 2. L'étude du code l'estime à 10 à 14 jours de développement, en deux plans.
  - Il faut aussi réécrire **80 à 90 tests de géométrie**, sur environ 2 050.
- **La partie art est la moins chère, et la plus rentable.** La nouvelle recette donne quatre fois plus de pixels et deux fois plus de couleurs. Après le choix de la graine, elle demande **une ou deux validations, contre quatre à huit** aujourd'hui. Elle ne ferme aucune porte : un sprite ×1 réduit de moitié redonne un 128 × 192.
- **Les maquettes ont un angle mort : le HUD** (§3.2). Une fois le HUD du jeu superposé à l'arc :
  - la main abaissée passe sous le mana et les PV du héros ;
  - le Slime tombe sous la colonne des signatures ;
  - la Faucheuse tombe sous le bouton de fin de tour ;
  - la barre du Kobold mord sur la barre du haut.
- **La recommandation** :
  1. **Trancher la recette des sprites tout de suite**, avant le plateau. Chaque sprite fait d'ici là sur l'ancienne recette est à refaire.
  2. Placer le plateau **dans la vague 3, en seconde partie, « 3 bis »**, comme le propose le propriétaire (§6, option D). La vague 3 est livrée sur sa branche mais pas taguée : `0.6.3` peut encore recevoir la mise en scène. Aucune version suivante ne bouge.
  3. Faire **tester la première partie de la vague 3 avant d'ouvrir la seconde**, pour garder une base vérifiée identique à la `0.6.2`.

---

## 1. Ce que l'étude corrige dans la présentation

**La diapositive 2 de la présentation est fausse.** Elle dit : « la vague 2 (`0.6.2`, le visuel) n'est pas commencée : rien n'est encore codé ». En réalité :

- la vague 2 est fusionnée dans `main` par la PR #62 (`d45ae32f`, le 25/11) ;
- elle est taguée `v0.6.2` et publiée le 26/11 ;
- sa note de version, « Les Ennemis Prennent Cadre », est en ligne ;
- les décisions B83 à B93 ont été prises sur ses tests.

L'erreur vient de la branche des sprites, `art/sprites-tier-1`. Elle part de `e2a96432`, d'avant la vague 2, et son cadrage s'arrête à B82.

Il en découle deux corrections :

- **La table des décisions remises en cause est incomplète**, dans la présentation (sa diapositive des décisions) comme à sa ligne de l'INDEX. La table complète est au §5.
- **La prochaine décision du cadrage est B94**, et non B83.

---

## 2. Ce que le plateau sans cadre apporterait

### 2.1. À l'écran

- **Des ennemis deux fois plus grands, posés dans la scène.** Ils sont sur l'arc, autour du héros, sur le décor même. Ils ne sont plus vus à travers une fenêtre de carte.
- **Un bestiaire d'une seule recette.** Les cinq ennemis maquettés ont la même finesse et le même rendu, Squelette et Faucheuse compris, régénérés sous Z-Image.
- **Une Faucheuse lisible au repos sur la pierre du donjon**, pour la première fois. C'est un gain de design : sa robe bleu ardoise remplace le bleu-noir.
- **La marque du tier est gardée.** La ronce, l'écusson et les gemmes de B81 et B82 passent autour de la barre de PV, avec leur dessin et leurs couleurs.
- **Une lecture plus nette** : les statuts sont des icônes sous les pieds, et le ciblage suit la silhouette.

### 2.2. Mesuré sur les sprites

Les mesures sont prises à hauteur d'écran égale, sur la grille fine ×1 à 24 couleurs, sans nettoyage.

| Créature | Livrée aujourd'hui : pixels opaques, couleurs | Grille fine ×1 : taille, pixels opaques |
|:---|:---|:---|
| Slime | 3 569 px, 7 couleurs | 154 × 136, 14 153 px |
| Gobelin | 6 851 px, 12 couleurs | 190 × 262, 27 036 px |
| Kobold | 8 136 px, 12 couleurs | 252 × 306, 35 687 px |
| Squelette (Z-Image, graine 415857) | 3 097 px, 32 couleurs (ancien Apollo) | 127 × 218, 15 875 px |
| Faucheuse (Z-Image, graine 164670) | 6 723 px, 23 couleurs | 266 × 366, 44 598 px |

- **Quatre fois plus de pixels, deux fois plus de couleurs.** Les fioles, la gemme, les côtes et les nervures des ailes sont gardées, alors que la chaîne d'aujourd'hui les effaçait.
- **La perte de qualité vient surtout de la palette à 12 couleurs et du nettoyage, pas de la grille.** À 12 couleurs sur la même grille ×1, il reste 2,5 à 5 % de pixels isolés, contre 9 à 15 % à 24 couleurs. À ×1, un pixel isolé fait un pixel d'écran : il se lit comme une texture, pas comme une saleté.

### 2.3. Sur la production

| | La chaîne d'aujourd'hui | La recette ×1 |
|:---|:---|:---|
| Validations après le choix de la graine | 4 à 8 : les calques, la liste de netteté, son avant / après, le contrôle | 1 ou 2 : le contrôle dans l'arc, et les calques s'ils sont voulus |
| Changer la taille | Tout reprend au détourage, comme pour le Kobold agrandi à ×1,2 : 17 validations dans la journée | Une commande à rejouer, puis une planche |
| Les trois sprites ✅ du tier 1 | — | Ils se remettent sur la grille depuis leur figure source, sans régénérer : une validation chacun |

Le brief et les tours de design ne changent pas, et c'est là qu'est l'essentiel du temps : 16 tours pour le Gobelin, 5 pour le Kobold. **La recette ×1 raccourcit la fin de chaque sprite, pas son début.**

---

## 3. La faisabilité côté code

### 3.1. Les huit points

| Point | Ce qui change | Taille |
|:---|:---|:---:|
| 1. Le fond de fenêtre retiré | `window_background.dart`, les trois `window_<n>.png` et leur tirage tombent. Ils n'ont jamais été vus en jeu, couverts par les peintures | S |
| 2. La ronce autour de la barre | La table `TierFrame` et son contrôle changent de sens : la fenêtre devient la barre. Cinq images de barre à produire avec `frame_tier.py` | M |
| 3. Les statuts sous les pieds | `StatusTabs` (318 lignes) est remplacé par une rangée d'icônes, mise en ligne par une fonction pure. `StatusReadout` survit tel quel | M |
| 4. Le héros sans fond | Un champ neuf pour son sprite de combat, à côté de `classCard`, et trois images détourées | S-M |
| 5. La main en bas | Une constante dans Flame, plus **le déplacement du HUD du bas** (§3.2) | S + M |
| 6. Les ennemis ×2 en arc | Deux échelles : la créature et les ornements. L'arc en fonction pure à la place de `placeRow`, l'ancre au sol, l'ordre de dessin par profondeur, les plafonds de `boardScaleFor` réécrits, une dizaine d'effets et de textes à rebrancher sur la silhouette | **L** |
| 7. Le ciblage sur la silhouette | Un seul peintre de silhouette pour le contour, le halo, la gangue, l'éclat d'armure et la surbrillance du héros. L'appui se fait sur un masque alpha élargi de quelques pixels | M |
| 8. Les sprites de taille libre | `creatureFitOf` tombe. Le sol, la boîte et la silhouette se lisent sur l'image | S |

**Ce qui survit** :

- l'état de la fiche, du ciblage et du survol ;
- les intentions et leur panneau, que la vague 3 change sur le fond seulement ;
- `StatusReadout` et `hand_geometry` ;
- l'arbitrage par ordre de dessin (`inDrawOrder`, `topmostWhere`), encore plus utile dans l'arc ;
- la couture de lieu et le décor (`decorFitFor`, `LocationCatalog`) ;
- la fenêtre maximisée (B86) ;
- la cible de `boardScaleFor` et son arrondi à 10 % (B90).

**Ce qui meurt** :

- les fonds de fenêtre ;
- la géométrie fenêtre et gabarit ;
- `placeRow` et ses plafonds ;
- les languettes ;
- le contour rectangulaire ;
- le recadrage des peintures.

**Pas d'interrupteur entre l'ancien et le nouveau plateau.** `CLAUDE.md` interdit le code mort, et l'interrupteur doublerait les tests de géométrie. Le code de la vague 2 reste dans l'historique git (tag `v0.6.2`).

**La vague 3 recoupe peu cette refonte.** Elle touche quelques endroits d'`enemy_card.dart` et la phase ennemie de `heros_draft_game.dart`. La refonte doit partir du code de la vague 3 : sur sa branche, si le plateau en devient la seconde partie (option D, §6.1), ou depuis `main` après sa fusion (option A).

### 3.2. Le HUD, que les maquettes ne montrent pas

![Le HUD du combat superposé à l'arc retenu, en 1080p](images/38_etude_hud_sur_arc.png)

*Les zones sont lues dans le code de `main` et approchées : la barre du haut, la colonne des signatures, le bouton de fin de tour, le mana et les PV du héros, les panneaux des coins. Flutter les peint, et elles prennent l'appui, par-dessus Flame.*

- **La main abaissée passe sous `CombatBottomHud`**, qui porte le mana et la barre de PV du héros.
- **Les ennemis des bords tombent sous des widgets Flutter** : le Slime, à gauche, sous la colonne des signatures ; la Faucheuse, à droite, sous le bouton de fin de tour. Ils seraient à moitié cachés et impossibles à toucher.
- **Au centre, la barre du Kobold mord sur la barre du haut.** Cela contredit B93. Au centre de l'arc, une créature ne peut pas dépasser environ 298 px de haut, et le Kobold en fait 306.

**C'est la première question à mettre en maquette** (Q8) : où vont le mana et les PV du héros, et l'arc évite-t-il les colonnes latérales ou les fait-il bouger.

**Mis en maquette le 27/11/2026**, dans les diapositives 47 à 52 de la présentation (images `39` à `42`, script `maquettes/maquette_interfaces.py`). La diapositive 47 inventorie tout ce que l'écran de combat de la vague 3 affiche. Les quatre dispositions qui suivent sont les colonnes, les coins, le bandeau et la scène. La recommandation est les coins. Le propriétaire préfère la scène et demande un mélange : la disposition 4, avec l'orbe du mana, la barre de PV et les languettes du héros de la 2. La main au repos est à 50 %, à moitié sous le bas de l'écran, et remonte à sa taille normale au survol. Le héros et l'arc descendent de 140 px. Ce mélange est mis en maquette dans les diapositives 53 et 54 (images `43` et `44`). Rien n'est encore écrit dans le cadrage.

### 3.3. Les deux blocages hors code

1. **Les quatre ennemis de `main` sont d'anciennes peintures de 1696 × 2528**, avec leur fond : le Gobelin, l'Orc, le Slime et le Squelette. Sans fenêtre, elles ne peuvent pas se poser sur le décor.
2. **Le héros n'a que son illustration peinte**, sans sprite détouré.

---

## 4. La faisabilité côté art

### 4.1. La chaîne proposée

| # | Étape | Validation du propriétaire |
|:---|:---|:---|
| 1 | Le brief en quatre blocs, inchangé. La taille s'y donne en pixels d'art, égaux aux pixels d'écran en 1080p | Une par bloc, puis le brief |
| 2 | Le guide de pose, seulement si la pose ne sort pas en génération libre | L'accord sur le guide |
| 3 | Le design : Z-Image Turbo avec elusarca à 0,8, en génération libre, par tours de graines | Le choix, à chaque tour |
| 4 | L'anatomie : compter, corriger par le code ou à la main | S'il y a une correction |
| 5 | Le masque BiRefNet, avec les miettes retirées | — |
| 6 | La grille fine ×1 : réduction BOX à la hauteur du brief, alpha au seuil de 128, palette propre, Lab au plus proche. Un outil neuf, tiré de `maquette_grille.py` | — |
| 7 | Le contrôle dans l'arc, sur la forêt, le donjon et le cimetière, en taille réelle et en gros plan | **La validation du design et de la taille.** Une taille refusée se rejoue à l'étape 6 |
| 8 | Les calques par mots, si la source éditable est voulue | L'accord sur la planche |
| 9 | La retouche dans Aseprite | Le propriétaire |

**Retirés** : le détourage par cases de 8 px, la passe de netteté, la fusion à 12 couleurs, le canevas de 128 × 192, le contrôle dans le cadre et les fonds de fenêtre, et l'outil de réduction.

**Suspendu jusqu'à un essai** : le nettoyage des pixels isolés. Ses seuils sont comptés en cases, et à ×1 ils effaceraient le détail gagné.

**La source éditable survit.** Les calques SAM se ramènent au même BOX que l'image, et seules quelques constantes sont à adapter (`CELL = 8`, `REACH`, les seuils de taches). Mais une retouche à la main porte sur quatre fois plus de pixels : elle devient de la peinture fine.

### 4.2. La densité et l'échelle

| Élément | 1080p | 1440p | 4K |
|:---|:---:|:---:|:---:|
| Décor 640 × 360 | 3 | 4 | 6 |
| Ronce et barre | 2 | 3 | 4 |
| Créature ×1 | **1, nette** | **1,33, lissée** | **2, nette** |

Une créature ×1 n'est nette au plus proche voisin qu'en 1080p et en 4K. Partout ailleurs, il faut la lisser (Q10).

Le code livré a déjà un défaut à cet endroit : en 1440p, il dessine les créatures à 1,5 pixel d'écran par pixel d'art, sans lissage (`BoardScale.creature = frame / 2`, avec un cadre à ×3 sous B91).

### 4.3. La taille et le format

- **La taille est libre, la densité unique, et l'ancre est au sol.** Le tier fixe la richesse du dessin, jamais sa taille.
- **Les limites dans l'arc, en 1080p** :
  - au centre, environ 298 px de haut ;
  - à ±32°, environ 344 px ;
  - aux bords, environ 466 px.

  Une créature haute ne peut donc pas aller au centre. Les boss demanderont une place à part.
- **Le format** : le jeu chargerait un PNG RGBA de taille libre, de quelques dizaines de Ko, contre 6,7 Mo pour une peinture aujourd'hui. Le sol et le haut du corps se lisent sur l'alpha. Un champ d'ancre dans `enemy.json` ne servirait qu'aux créatures dont l'arme dépasse, comme la faux (Q11).

### 4.4. Ce que l'art de la vague 2 devient

- **Abandonnés** :
  - les trois fonds de fenêtre de forêt, jamais vus du joueur, et leur workflow (`workflow_fond.md`) ;
  - les cinq cadres en tant que cadres ;
  - `creature_controle.py`.
- **Réutilisés** :
  - le dessin de la ronce par `frame_tier.py`, et les gemmes ;
  - les trois décors de combat, qui deviennent le seul fond des créatures.

### 4.5. Les risques

1. **Les traits fins** : la hampe du Kobold fait 1 à 2 px. La parade est une mesure d'épaisseur minimale dans l'outil de grille, puis un épaississement (Q15).
2. **Les créatures sombres sur les décors sombres**, comme le Loup des ombres ou la Liche. Le contrôle doit se faire sur les trois décors.
3. **La cohérence de 33 palettes propres**, qu'aucun garde-fou ne tient. La parade est une planche du bestiaire entier à chaque livraison.
4. **Les prompts SDXL sous Z-Image** : leurs poids et leurs exclusions ne jouent pas (CFG 1).
5. **La provenance du LoRA elusarca n'est pas consignée** : ni son URL, ni sa version, ni son empreinte. Toute la DA du bestiaire en dépendrait (Q5).

---

## 5. Les décisions du cadrage touchées

Le décompte est fait sur le cadrage de `main` (B1 à B93). Le détail, décision par décision, est dans le [rapport du chantier](rapports/rapport_chantier.md), §1.

| Effet | Décisions |
|:---|:---|
| **Caduques** | B67 (les fonds de fenêtre), B73 (la fenêtre de 64 × 96 et les canevas de cadre), B75 (les peintures recadrées), B77 (l'ancrage au gabarit), B83 (déjà remplacée), B87 (le tirage du fond), et B91 pour la place de 117 pixels |
| **Amendées** | L'affichage : B12, B13, B14, B39, B40, B55, B57. Le Rat et la meute à l'écran : B7, B17, B18, B21, B28, B30. Le visuel : B66, B72, B74, B78, B79, B80, B81, B82, B84, B85, B89, B90, B92, B93. Le programme : B45, B52 (son calendrier), B61, B65 (la définition d'un ✅) |
| **Intactes** | Le langage des intentions et le contenu (B1 à B5), le panneau des intentions (B6, B9, B10, B31, B56), le voile d'armure (B15, B16), le contenu de la fiche (B34 à B37), les valeurs et les mécanismes (B43, B44, B47, B48, B53, B54, B58 à B60, B70, B71), l'ordre des vagues (B62 à B64, B69), B76, B86, B88 |

Il faut aussi accorder `art_src/docs/workflow_creature.md` à la recette décidée.

---

## 6. La place dans le chantier

**La contrainte.** Le README du chantier attribue toutes les versions de `0.6.1` à `0.7.0` : une vague, une version, sans numéro libre. Les raisons de B61 pour mettre le visuel en tête tiennent toujours :

- chaque sprite se valide sur son vrai fond ;
- la demi-place et la meute s'écrivent une seule fois, sur le placement définitif ;
- chaque vague d'ennemis se teste sur l'aspect final.

Le placement de la vague 2 n'était donc pas définitif.

| Option | Pour | Contre |
|:---|:---|:---|
| **A. Une vague « 3 bis », la mise en scène, en `0.6.4`.** Les tiers passent de `0.6.5` à `0.6.10`, et les boss gardent `0.7.0` | Les trois raisons de B61 tiennent. La demi-place (vague 4) et la meute (vague 5) se posent une seule fois, sur l'arc. Les sprites du tier 1 se valident dans le vrai jeu. Le visuel garde sa vague (B45). « 3 bis » évite de renommer les fiches. Il y a un précédent : ADR-110 avait ajouté une vague en gardant le jalon | Une version de plus avant les ennemis neufs. Les tableaux et les fiches 4 à 9 sont à renuméroter. Il faut régler les peintures (Q7) |
| B. La première partie de la vague 4 | Aucune version ne bouge | Elle contredit B45. La vague 4, déjà lourde, passe à trois parties. **La porte de B51 devient circulaire** : les sprites devraient être validés sur un aspect qui n'existe qu'à l'intérieur de la vague |
| C. Après `0.7.0`, avec les lieux | Aucun numéro ne bouge | La plus chère : 33 sprites produits sur l'ancienne recette, puis refaits. La demi-place, les six places et la meute écrites sur la rangée, puis réécrites sur l'arc. Exactement ce que B61 voulait éviter |

Pour l'option A, `0.6.10` passe la vérification de version (`verify_version.sh` accepte `x.y.z`), et le site choisit une version par son canal, pas par un tri. `release.yml` et le nom du dossier de déploiement restent à contrôler.

### 6.1. L'option D, proposée par le propriétaire : le plateau dans la vague 3

La vague 3 est **livrée sur sa branche mais pas taguée**. Sur `feat/v0.6.3-langage-des-intentions`, au 27/11 :

- 18 commits d'avance sur `main` ;
- 2051 → 2124 tests ;
- sa note `0.6.3`, « Les Fondations du Bestiaire », est écrite ;
- elle attend le test, la PR, la fusion et le tag du propriétaire.

Tant qu'aucun tag n'est posé, la `0.6.3` peut recevoir une seconde partie, la mise en scène (le « 3 bis »), sur la même branche et sous la même version.

| | |
|:---|:---|
| **Pour** | **Aucune version ne bouge** : `0.6.4` à `0.7.0`, les fiches 4 à 9, les deux catalogues et le tableau du README gardent leurs numéros. C'est la moins chère des options en documents. Les trois raisons de B61 tiennent, comme pour l'option A : le plateau passe avant la demi-place, les six places et la meute. La refonte part directement du code de la vague 3, qui touche `enemy_card.dart` et `heros_draft_game.dart`, au lieu d'attendre sa fusion. La `0.6.3`, invisible en combat telle qu'elle est, prend un contenu visible |
| **Contre** | **Elle amende B62** : « le jeu y reste identique, elle n'ajoute aucun ennemi et **ne demande aucun sprite** ». Les prérequis du plateau deviennent ceux de la `0.6.3` : le Slime, le Gobelin et le Squelette neufs, l'Orc détouré (Q7), les trois héros détourés, les cinq ronces. **Le tag de la `0.6.3` attend donc l'art et la partie la plus lourde du code**, et 18 commits restent hors de `main` pendant ce temps. Le test du propriétaire couvrirait d'un coup un changement invisible et le plus gros changement visible du programme. Et la note `0.6.3` est à réécrire : elle n'est pas publiée, donc elle peut l'être, par le skill `patch-notes-writer` |
| **Les conditions** | 1. **Tester la première partie avant d'ouvrir la seconde** : ses tests manuels sont écrits, et l'invariant « le jeu est identique à la `0.6.2` » se vérifie au mieux sur une base que rien d'autre ne touche. Une régression trouvée après la refonte serait difficile à attribuer. 2. **La seconde partie suit le cycle complet** (spec, plan, implémentation, compte rendu), dans une session neuve qui reprend la branche : le README §0 prévoit qu'« une branche existante est une reprise ». 3. **Sa fiche est neuve**, `vague_3bis_mise_en_scene.md`, liée depuis la ligne de la vague 3 ; la fiche du socle garde sa partie. 4. **La branche garde son nom**, même s'il ne dit plus tout : une autre session y travaille |

**La recommandation : l'option D**, avec ses quatre conditions. Elle garde tout ce que l'option A apportait sans renuméroter le programme. Son seul vrai coût, un tag de la `0.6.3` plus tardif, est sans conséquence pour les joueurs : en alpha, la `0.6.2` reste en ligne jusque-là. L'option A reste le repli si le propriétaire préfère publier le socle seul tout de suite.

L'ordre devient :

1. le test de la première partie de la vague 3 ;
2. la seconde partie, la mise en scène, sur la même branche ;
3. le tag de la `0.6.3` ;
4. la vague 4, dès que ses neuf sprites sont ✅ sur l'arc.

Les sprites du tier 1 se produisent pendant que la mise en scène se code, comme pendant les vagues 2 et 3.

---

## 7. Ce qui presse

1. **La recette des sprites se tranche indépendamment du plateau** (Q1 à Q5). Un sprite ×1 se pose sur le décor, ou se réduit à 128 × 192 pour un cadre : cette décision ne ferme aucune option, et elle arrête la perte sur le chemin critique.
2. **D'ici là, mieux vaut suspendre la production sur l'ancienne recette.** Le dossier `art_src/sprites/rat/`, non suivi, laisse penser que le Rat est en cours.
3. **Les décisions s'écrivent sur la branche de la vague 3**, qui porte le cadrage à jour (B1 à B93) et portera le code. La branche `art/sprites-tier-1` ignore B83 à B93 : y écrire B94 créerait une collision de numéros. Elle est à mettre à jour sur `main` avant sa propre fusion (un seul conflit, dans `art_src/docs/workflow_creature.md`).

---

## 8. Les questions au propriétaire

La classe suit l'orchestration §5 : **D** amende une décision acquise, **P** se voit du joueur. Les questions P se posent sur maquettes avant d'être tranchées.

### 8.1. La recette des sprites — à trancher d'abord

| # | Question | Classe | Recommandation |
|:---|:---|:---:|:---|
| Q1 | Adopter tout de suite la recette : Z-Image Turbo, elusarca à 0,8, grille fine ×1, taille libre, ancre au sol | D (B65, workflow) | **Oui**, pour les six sprites restants du tier 1 et la suite |
| Q2 | Le budget de couleurs : 24, ou 12, et l'amendement de B80, qui dit encore « Apollo exact » pour les créatures | D (B80) | **24**, la valeur sur laquelle le propriétaire a jugé. La ronce reste en Apollo |
| Q3 | Les étapes gardées après la grille | D (workflow) | **Aucun nettoyage par défaut**, un essai avant / après s'il le faut ; **la passe de netteté retirée** ; **les calques optionnels**, après la validation du design et de la taille |
| Q4 | Les trois ✅ du tier 1 (le Gobelin, le Slime, le Kobold) | D (B65) | **Remis sur la grille depuis leur figure source**, le Kobold depuis son originale archivée, avant son agrandissement. Une validation chacun |
| Q5 | Consigner la provenance du LoRA elusarca : son URL, sa version, sa licence et son empreinte, avec une copie hors du dossier de ComfyUI | — | **Oui**, avant d'en faire le socle des 33 sprites |

**Les réponses du propriétaire, le 27/11** : Q1 à Q4 **selon la recommandation**. La recette s'adopte tout de suite, pour les six sprites restants du tier 1 et toute la suite, indépendamment du plateau. Le budget est de 24 couleurs. Après la grille, aucun nettoyage ni passe de netteté, et les calques en option, après la validation du design et de la taille. Le Gobelin, le Slime et le Kobold repassent en 🟡 et se remettent sur la grille depuis leur figure source. Elles deviendront des décisions B avec celles du plateau, sur la branche de la vague 3 ; d'ici là, elles s'appliquent au workflow des créatures. **Appliquées le même jour :** le workflow des créatures est réécrit (étapes 5 à 9, avec `creature_grille.py` et `creature_arc.py`), et le Gobelin, le Slime et le Kobold, remis sur la grille fine depuis leur figure source, sont validés par le propriétaire dans l'arc, le Kobold gardé à 306 pixels.

**Q5, ce qui est relevé** : le fichier est `elusarca-pixel-art.safetensors`, dans `ComfyUI-Shared/models/loras/` de Comfy Desktop. Il pèse 170 128 232 octets, son SHA-256 est `e714a8aef58a26933644a1976077a317c0b5ca41fd9b48ffe882ed3377029ce5`, et il est daté du 26/11/2026. Ses métadonnées disent qu'il a été entraîné par ai-toolkit 0.7.8 (ostris), sans nommer de source. **Sa source, donnée par le propriétaire et vérifiée le 28/11** : le dépôt Hugging Face `reverentelusarca/elusarca-pixel-art-style-lora-zimage-turbo`, sous licence Apache 2.0, comme Z-Image Turbo. Le dépôt ne contient que ce fichier, et l'empreinte qu'il publie est celle du fichier local. Le fichier y a été déposé le 31/12/2025, au commit `e6c94820` : l'adresse figée sur ce commit est notée dans le [README des outils](../../../art_src/tools/README.md). Apache 2.0 permet l'usage commercial ; elle ne demande de garder la licence et la mention de l'auteur que si le LoRA lui-même est redistribué, ce que le jeu ne fait pas. **Reste la copie de sauvegarde**, hors du dossier de ComfyUI, à un endroit choisi par le propriétaire.

### 8.2. Le plateau

| # | Question | Classe | Recommandation |
|:---|:---|:---:|:---|
| Q6 | Où placer le plateau dans le programme, et sous quels numéros | D (B45, B61, B62) | **L'option D**, proposée par le propriétaire : la seconde partie de la vague 3, en `0.6.3`, après le test de la première ; aucune version ne bouge. Repli : l'option A |
| Q7 | Les ennemis encore peints | D (B52, B75) | **Le Slime, le Gobelin et le Squelette en sprites neufs pour la mise en scène** ; **l'Orc détouré par masque**, en transitoire, jusqu'à sa refonte au tier 3 |
| Q8 | Le HUD : où vont le mana et les PV du héros, et comment l'arc évite les signatures et le bouton de fin de tour | P | **Les PV du héros au-dessus de sa tête**, comme les ennemis ; le mana à côté de la main. L'arc tenu entre les colonnes latérales. **À mettre en maquette** |
| Q9 | L'arc de un à six ennemis : la demi-place du Rat, la meute, les créatures hautes, la barre du haut (B93) | P (B18, B21, B28, B30, B93) | **Des places calculées sur les largeurs et les hauteurs réelles**, les créatures hautes aux bords, deux rats sur une place resserrée. À maquetter à six |
| Q10 | L'échelle de la créature hors 1080p et 4K | D (B72, B90, B91) | **Lissée** à 1,33 en 1440p, plutôt qu'un palier entier qui rapetisserait les ennemis face au héros |
| Q11 | Où se pose la barre, et sur quoi s'ancre le sol | P | **Lus sur l'alpha** de l'image ; **un point d'ancrage dans `enemy.json`** seulement pour une arme qui dépasse (la faux), l'arme passant derrière la barre |
| Q12 | La fiche ouverte agrandit-elle encore l'ennemi | D (B13, B40, B79, B84, B89) | **Non** : le plateau estompé, le contour ambre et le panneau suffisent. Une Faucheuse doublée ferait 732 px |
| Q13 | Le détail des statuts au survol, et ce qui arrive au-delà de six icônes | P (B14, B39, B92) | **La ligne se déroule au survol** (le nom, la valeur, la durée), et passe sur deux lignes centrées au-delà d'une ligne |
| Q14 | Le héros sans fond | P | **L'illustration de chaque classe détourée**, à sa taille d'aujourd'hui. Un vrai sprite de héros aura son propre cadrage, plus tard |
| Q15 | Les traits fins et les créatures sombres | P | **Une épaisseur minimale de 2 px** pour les armes et les membres, signalée par l'outil. **Pas de liseré permanent** : les effets passent par la silhouette, et une règle de décor garde une bande claire derrière l'arc |

**Les réponses du propriétaire à Q9, Q11 et Q13 (27/11/2026), mises en maquette** dans les diapositives 55 à 59 (images `45` à `51`, script `maquettes/maquette_placement.py`) :

- **Q9** : le moteur place lui-même les ennemis du combat, d'après la largeur réelle de leurs sprites. Six ennemis d'aujourd'hui tiennent sur l'arc à ×1. Pour six des plus grands, qui débordent de 4 %, il faut choisir entre réduire (à 0,962) et échelonner (un sur deux recule, à sa taille). L'échelonnement est recommandé.
- **Q11** : la barre se pose au-dessus du pixel opaque le plus haut du sprite.
- **Q13** : trois statuts, puis une pastille « +N » en bas à droite, et les autres apparaissent en dessous au survol. Restent à confirmer : les malus d'abord, l'appui long sur écran tactile, la même règle pour le héros.

**Le retour du propriétaire, mis en maquette** dans les diapositives 60 à 62 (images `52` à `56`, script `maquettes/maquette_statuts.py`) :

- **Q9** : la réduction est acceptée si elle se fait en jeu, à l'affichage, au facteur qu'il faut pour les ennemis du combat. Le fichier du sprite garde sa taille ×1.
- **Q11** : la ronce est retirée autour de la barre, parce qu'elle cache le sprite. La barre garde ses gemmes et leur écusson.
- **Q13** : quatre places sont comparées pour les statuts. La place recommandée est entre la barre et la tête.
- **Le choix du propriétaire (27/11) pour Q13** : les statuts vont entre la barre et la tête, et la barre monte d'une ligne d'icônes.

**Les questions de règles, réponses du propriétaire (27/11/2026)** :

- **Q6** : la vague 3 bis, en `0.6.3`, l'option D avec ses quatre conditions.
- **Q7** : le Slime et le Gobelin neufs, qui sont déjà ✅. Le Squelette refait avec la nouvelle recette. L'Orc détouré par masque, en transitoire, jusqu'à sa refonte au tier 3. Comme la ronce est retirée (Q11), les cinq ronces ne sont plus un prérequis de la 3 bis.
- **Q10** : l'échelle est lissée hors 1080p : 1,33 en 1440p, 2 en 4K.
- **Q12** : la fiche ouverte **agrandit l'ennemi**, contre la recommandation. Le facteur est mis en maquette dans les diapositives 63 et 64 (images `57` à `63`, script `maquettes/maquette_fiche.py`) : ×1,5, ×2 plafonné, ou 480 px pour tous. Le propriétaire retient **×2, plafonné à la place disponible** (28/11) : chaque ennemi double, et celui qui ne tient pas est ramené juste sous les icônes du haut (la Faucheuse à ×1,71). Les mêmes maquettes resserrent l'arc avant de regrouper les ennemis quand un bord déborde.

**Q14 et Q15, mises en maquette (28/11/2026)**, en attente de la réponse du propriétaire :

- **Q14**, diapositives 65 et 66 (images `64` à `66`, script `maquettes/maquette_heros.py`, les détourages `mage_detoure.png` et `berserker_detoure.png`). BiRefNet garde une tour du château derrière le Paladin et le Mage, et le rocher sous le Berserker : SAM3 les retire, et le détourage se contrôle à l'œil. Les trois classes gardent l'échelle de leur illustration : 268, 275 et 322 px, la hache levée du Berserker comprise. La recommandation change : **l'illustration détourée, mise sur la grille fine ×1**, la recette des ennemis, plutôt que lissée. Le lissé reste le repli.
- **Q15**, diapositives 67 et 68 (images `67` et `68`, script `maquettes/maquette_traits.py`). **Le risque des traits fins ne se vérifie pas sur la grille fine** : les pixels d'un pixel de large sont des pointes (3 à 44 par créature), et la hampe du Kobold fait 6 à 7 px. La recommandation change : pas de règle d'épaisseur minimale, le compte de `creature_grille.py` suffit comme alerte. Pour les créatures sombres (simulées par la Faucheuse assombrie), elle tient : **pas de liseré permanent**, une règle de décor qui garde des valeurs claires derrière l'arc. La forêt et le cimetière passent ; **le donjon est à reprendre**, son arche noire étant juste derrière le centre.

**Les réponses du propriétaire à Q14 et Q15 (28/11/2026)** :

- **Q14** : les héros seront retravaillés comme les sprites des ennemis, par la même recette. Le détourage d'aujourd'hui est un transitoire : ses défauts ne comptent pas.
- **Q15, les traits fins** : selon la recommandation, pas de règle d'épaisseur minimale.
- **Q15, les créatures sombres** : aucun liseré ni contour clair, à 100 % (le liseré de lumière est déjà retiré du workflow des créatures depuis le 25/11). **Tous les décors de combat sont à reprendre** avec les nouveaux modèles, pour que les ennemis ne donnent plus l'impression de flotter. Ils suivront tous **une perspective commune**, donnée d'abord par un gabarit : où se tiennent le héros et les ennemis, et où passe l'horizon.

**Le gabarit de perspective, mis en maquette (28/11/2026)** dans les diapositives 69 à 71 (images `69` à `73`, script `maquettes/maquette_perspective.py`). **Le propriétaire retient l'horizon à y = 180** (28/11), selon la recommandation :

- **Le diagnostic** : l'horizon des trois décors actuels passe sous les pieds des ennemis du fond de l'arc (600 dans la forêt, 648 au cimetière, 510 dans le donjon, pour des pieds de 530 à 700). Ces ennemis se tiennent sur le lointain : c'est le flottement.
- **Le gabarit** lit l'arc comme un cercle posé au sol, vu par une caméra droite, le héros sur le même sol. La hauteur de l'horizon fixe le reste. Deux hauteurs sont comparées : **y = 180**, dans l'écran (ouverture de 60°), et **y = −400**, au-dessus (34°). Les ennemis gardent ×1 ; en vraie perspective, celui du centre ferait ×0,46 ou ×0,69.
- **La recommandation : l'horizon à y = 180**, soit y = 60 sur la grille du décor, avec ses règles : le sol libre et plat dans la zone des pieds et à la place du héros ; les objets debout derrière l'arc ou sur les côtés, à l'échelle de leur profondeur ; un plan de décor qui part du gabarit.

### 8.3. Ce qui est retenu sur maquettes et s'écrirait tel quel

*Écrit le 27/11, avant les réponses : la ronce autour de la barre et l'arc remonté sont dépassés par B102 et B109 (§8.5).*

- La main en bas.
- Le héros à sa taille.
- L'arc remonté : +20 px au centre, +36 aux bords.
- La ronce, l'écusson et les gemmes autour de la barre.
- Le ciblage sur la silhouette.
- La Faucheuse dans son attaque en élan.

### 8.4. Ce qui reviendrait à la vague (classe T)

Ces choix sont laissés à son orchestrateur :

- l'appui sur un masque alpha élargi ;
- l'ordre de dessin par profondeur ;
- les sursauts et la mort depuis les pieds ;
- les fonctions pures d'abord, dans un premier plan sans effet visible ;
- pas d'interrupteur.

### 8.5. Les décisions à écrire, B94 et suivantes — la proposition soumise au « ok »

**Rédigée le 28/11/2026, d'après les réponses du propriétaire à Q1 à Q15 et au gabarit de perspective. Rien n'est écrit dans le cadrage.** Après le « ok », elles s'écrivent dans une section §1.10 du cadrage, sur la branche de la vague 3, au format des autres. Chaque décision amendée y est réécrite sous sa forme en vigueur, avec la note *Amendée par Bxx* (§9). Les numéros sont provisoires, jusqu'à l'écriture.

**La recette des sprites**

| N° | Décision | Source | Date |
|:---|:---|:---:|:---|
| **B94** | *Amende le workflow des créatures et la définition d'un ✅ (B65).* **Un sprite se génère sous Z-Image Turbo avec le LoRA elusarca à 0,8, puis se pose sur la grille fine ×1** : un pixel d'art pour un pixel d'écran en 1080p, à la taille libre de la créature, son sol à 12 pixels du bas du canevas, son ombre dans un calque à part. La recette vaut pour tous les sprites restants et pour la suite, indépendamment du plateau. | Q1 | 27/11 |
| **B95** | *Amende B80 pour les créatures.* **Chaque créature a sa palette propre de 24 couleurs**, tirée d'elle-même : elle n'est plus en Apollo exact. La phrase de palette du prompt la garde dans les tons d'Apollo. L'écusson et les gemmes de la barre restent en Apollo. | Q2 | 27/11 |
| **B96** | *Amende le workflow des créatures.* **Après la grille, il n'y a ni nettoyage, ni passe de netteté, ni liseré.** Les calques sont optionnels, après la validation du design et de la taille. **Aucune épaisseur minimale n'est imposée** : le compte des traits d'un pixel que donne l'outil de grille sert d'alerte, et un vrai trait d'un pixel se reprend à la main. | Q3, Q15 | 27/11, 28/11 |
| **B97** | *Amende B65.* **Un sprite est ✅ quand il est sur la grille fine et que le propriétaire l'a validé dans l'arc**, sur les décors de son lieu. Le Gobelin, le Slime et le Kobold, remis sur la grille depuis leur figure source, sont ✅ depuis le 27/11. | Q4 | 27/11 |
| **B98** | **La provenance du LoRA elusarca est consignée avant qu'il porte le bestiaire** : son adresse de téléchargement, sa version, sa licence, son empreinte, et une copie rangée hors du dossier de ComfyUI. | Q5 | 27/11 |

**La place dans le programme**

| N° | Décision | Source | Date |
|:---|:---|:---:|:---|
| **B99** | *Amende B62 ; amende B45 et B61.* **La mise en scène est la seconde partie de la vague 3, sous la version `0.6.3`**, sur la même branche, après le test de la première partie. Elle suit le cycle complet (spec, plan, implémentation, compte rendu), dans sa fiche `vague_3bis_mise_en_scene.md`. La vague 3 demande donc des sprites. Aucune autre version ne bouge. | Q6 | 27/11 |
| **B100** | *Amende B52 pour son calendrier, et B75.* **Les ennemis de la mise en scène** : le Slime et le Gobelin neufs, le Squelette refait sur la nouvelle recette, et l'Orc détouré par masque, en transitoire jusqu'à sa refonte au tier 3. | Q7 | 27/11 |

**Le plateau**

| N° | Décision | Source | Date |
|:---|:---|:---:|:---|
| **B101** | *Rend caduques B67, B73, B75, B77 et B87 ; amende B66, B74, B81 et B82.* **Les ennemis se posent directement sur le décor de combat, sans fond de fenêtre ni cadre de tier.** Le décor par lieu et `LocationCatalog` restent. Les fonds de fenêtre, les canevas de cadre, les peintures recadrées, l'ancrage au gabarit et le tirage du fond disparaissent. Le dessin de la ronce n'est plus affiché ; l'écusson et les gemmes du tier passent sur la barre (B102). | étude | 27/11 |
| **B102** | *Amende B12, B81 et B82.* **La barre de PV se pose au-dessus du pixel opaque le plus haut du sprite, centrée sur ses pieds, sans ronce** : seuls l'écusson et les gemmes de son tier l'entourent. Le voile d'armure reste. L'intention se pose au-dessus de la barre. `enemy.json` n'a pas de point d'ancrage : une arme qui dépasse, comme la faux, compte dans le haut du sprite. | Q11 | 27/11 |
| **B103** | *Amende B14, B55, B57 et B92 ; rend caduque B39.* **Les statuts d'un ennemi : trois icônes avec leur valeur, entre sa barre et sa tête**, la barre remontée d'une ligne d'icônes. Les altérations passent avant les bonus. Au-delà de trois, une pastille « +N » en bas à droite ; au survol, les autres apparaissent en dessous. Au doigt, il n'y a pas de survol : un simple toucher sur l'ennemi ouvre sa fiche, qui montre tous ses statuts (B13). L'esquive et le butin du Gobelin sont des icônes parmi les autres. | Q13 | 27/11, 28/11 |
| **B104** | *Amende à l'écran B18, B21, B28 et B30 ; amende B91 pour la place, et B93.* **Le moteur place lui-même les ennemis sur l'arc, d'après la largeur réelle de chaque sprite** (son alpha). L'arc a son centre en x = 960, 760 pixels de demi-largeur et 300 de hauteur ; les pieds y vont de y = 530 au centre à y = 700 aux bords. Jusqu'à cinq ennemis, les places sont à 32° l'une de l'autre ; à six, à 128 / (n − 1). Si un bord sort de la bande de x = 190 à 1730, l'arc se resserre degré par degré, jusqu'à 12°. Si deux voisins se touchent, ils sont rangés côte à côte à 24 pixels l'un de l'autre, le groupe centré. S'ils ne tiennent toujours pas, ils sont réduits ensemble, à l'affichage, au facteur qu'il faut ; le fichier du sprite garde sa taille ×1. Les règles de composition (la demi-place, la meute, six au plus, la réserve) ne changent pas. | Q9 | 27/11 |
| **B105** | *Amende B72, B85 et B90 ; rend caduques B83 et B91 pour la taille.* **La créature est à ×1 en 1080p ; sur les autres écrans, elle suit la hauteur de l'écran, lissée** : ×1,33 en 1440p, ×2 en 4K, net. B86 (la fenêtre maximisée) et B88 (le décor hors 16:9) ne changent pas. | Q10 | 27/11 |
| **B106** | *Amende B13, B40, B79, B84 et B89.* **À l'ouverture de sa fiche, l'ennemi s'agrandit sur place**, ancré à ses pieds, avec son contour ambre, sous un voile qui estompe la scène. Il double ; s'il ne tient pas, il est ramené à la hauteur libre sous les icônes du haut. Sa barre, son intention et ses statuts passent dans le panneau de la fiche, posé du côté où il y a la place. Le contenu de la fiche ne change pas (B34 à B37). | Q12 | 28/11 |
| **B107** | *Amende B78.* **Le contour de ciblage suit la silhouette** : 2 pixels, cyan pour une cible possible, ambre avec un halo pour la cible choisie ou la fiche ouverte. Le liseré blanc reste absent. | maquettes | 27/11 |

**L'interface du combat et le héros**

| N° | Décision | Source | Date |
|:---|:---|:---:|:---|
| **B108** | *Rend caduque B9 ; amende B6 (et B38, par B113).* **L'interface du combat est le mélange retenu sur maquette** (diapositives 53 et 54), sans aucun panneau. Les signatures sont des médaillons de part et d'autre du héros. L'intention de chaque ennemi se lit au-dessus de sa barre. La pioche et la défausse sont dans les coins du bas, et les icônes du haut sont compactes. L'orbe du mana est en bas à gauche. La barre de PV du héros, sans cadre, est au-dessus de sa tête, et ses statuts sont en languettes contre ses flancs, les bonus à gauche, les altérations à droite. Le sceau de fin de tour est le symétrique de l'orbe par rapport au centre de l'écran : il ne dépend pas de la main. Le compteur de tours est au-dessus du sceau. B6, B10, B31 et B56 valent pour les pastilles au-dessus des ennemis. | Q8 | 27/11 |
| **B109** | *Complète B108.* **La main au repos est à 50 %, à moitié sous le bas de l'écran ; quand la souris la survole, toute la main reprend sa taille et sa disposition normales.** Le héros et l'arc descendent de 140 pixels : les pieds du héros sont en y = 940. | Q8 | 27/11 |
| **B110** | **Les héros seront refaits par la recette des ennemis** (B94), **après la mise en scène.** Pour la mise en scène, l'illustration de chaque classe, détourée, sert de transitoire. | Q14 | 28/11 |
| **B113** | *Amende B38.* **Le détail du héros est sa fiche, symétrique de celle des ennemis** (B13, B106). Un simple toucher ou un clic sur le héros l'ouvre, aux mêmes conditions : au tour du joueur, quand aucune carte ni signature n'attend de cible. Le voile estompe la scène ; le héros s'agrandit sur place, ancré à ses pieds, avec son contour ambre, ×2 ramené à la hauteur libre s'il ne tient pas. Son panneau montre ses PV, son armure, sa Puissance, ses altérations puis ses bonus (le nom, la valeur, la durée), et l'état de ses signatures. Un toucher ailleurs la referme. Le panneau des effets du héros disparaît. | B38 | 28/11 |

**Les décors de combat**

| N° | Décision | Source | Date |
|:---|:---|:---:|:---|
| **B111** | *Amende B74 et le workflow des décors.* **Tous les décors de combat suivent un même gabarit de perspective.** L'arc se lit comme un cercle posé au sol, vu par une caméra droite, le héros sur le même sol. L'horizon est à y = 180 (y = 60 sur la grille du décor), et le point de fuite est au centre de l'écran. Le sol est libre et plat dans la zone des pieds et à la place du héros. Les objets debout se posent derrière l'arc ou sur les côtés, à l'échelle de leur profondeur. Le plan de chaque décor part du gabarit. Les ennemis gardent leur taille ×1 : c'est une convention de scène. | gabarit | 28/11 |
| **B112** | *Amende B74.* **Les trois décors de combat (la forêt, le cimetière, le donjon) sont refaits** sur le gabarit, avec les nouveaux modèles, pour que les ennemis ne flottent plus. Ils se contrôlent avec les sprites de la grille fine, sans liseré ni contour clair. | Q15 | 28/11 |

**Les réponses du propriétaire aux points ouverts (28/11/2026)** :

- **Q9** : confirmé. La réduction se fait à l'affichage, dans le moteur ; le fichier du sprite n'est pas touché (B104).
- **Q13** : les altérations passent avant les bonus ; au doigt, un simple toucher ouvre la fiche (B103).
- **B110** : les héros seront refaits après la mise en scène.
- **Les créatures sombres** : rien pour le moment, ni liseré ni règle de décor. La question se reposera quand une créature plus sombre que les autres sera produite.
- **B38** : le panneau des effets du héros disparaissait avec les autres, alors qu'au doigt il était le seul détail du héros. Quatre affichages sont mis en maquette dans les diapositives 72 à 74 (images `74` à `78`, script `maquettes/maquette_detail_heros.py`) : la fiche du héros, les languettes qui se déroulent, une infobulle par icône, le tiroir des effets. **Le propriétaire retient la fiche du héros**, selon la recommandation (B113).

**Le propriétaire a donné son « ok » sur la liste B94 à B113, le 28/11/2026.** Elle s'écrit dans le cadrage comme le dit le §9.

**Aucun point ne reste ouvert dans la liste.** Seule la copie de sauvegarde du LoRA (Q5) reste à ranger, à un endroit que le propriétaire choisira plus tard ; elle ne retient pas l'écriture des décisions.

---

## 9. Comment ce sera consigné, après le « ok »

**Sans attendre de réponse**, sont déjà faits :

- cette étude, la présentation et les trois rapports, rangés ensemble dans ce répertoire, `docs/possible_upgrades/27-11-2026_plateau_sans_cadre/` ;
- deux diapositives ajoutées à la présentation : l'erratum de sa diapositive 2, et le HUD sur l'arc ;
- la ligne de la présentation dans l'INDEX, corrigée, et celle de cette étude, ajoutée.

**Après le « ok » du propriétaire**, dans cet ordre, avec l'option D, **sur la branche de la vague 3**, une fois sa première partie testée :

1. **Le cadrage** :
   - une section §1.10 avec B94 et la suite, chacune marquée *Amende Bxx* ou *Rend caduque Bxx*, dont l'amendement de B62 (la vague 3 reçoit la mise en scène et demande des sprites) ;
   - les décisions amendées réécrites sous leur forme en vigueur ;
   - la ligne de §1.8 sur l'ordre des vagues ;
   - l'en-tête ;
   - les points restés ouverts en §2.
2. **Le README du chantier** : la seconde partie de la vague 3 dans les tableaux §1 et §4, sous la même version ; un « pourquoi » en §2 ; les états transitoires en §3 (les peintures, l'Orc détouré) ; le chemin critique en §5, où les sprites de la mise en scène passent avant ceux du tier 1.
3. **La fiche neuve `vague_3bis_mise_en_scene.md`**, au gabarit des autres, liée depuis la ligne de la vague 3. Elle reprend le §3 et les ordres de travail du [rapport du code](rapports/rapport_code.md), §6. La fiche du socle, `vague_3_socle.md`, gagne une ligne qui y renvoie.
4. **Les fiches 4 à 9** : le prérequis 1 de la vague 4 (« validés sur l'arc et la ronce »), la demi-place et la meute « sur l'arc ». Leurs versions ne bougent pas.
5. **Le catalogue des ennemis** : la définition d'un ✅.
6. **L'art** : `workflow_creature.md`, le skill `/workflow-creature`, `art_src/tools/README.md` (avec la provenance du LoRA), et `workflow_fond.md` rangé aux archives.
7. **À la fin de la seconde partie** : la note `0.6.3` réécrite par le skill `patch-notes-writer`, qui n'est pas publiée tant que le tag n'est pas posé ; puis `memory-bank-sync` pour l'ADR, la ligne P-05 de la ROADMAP et le suivi.

Avec l'option A, les mêmes étapes portent sur une vague `0.6.4`, et toutes les versions suivantes avancent d'un cran.

**Ce qui ne se touche pas** : la note de version `0.6.2`, qui est publiée ; la spec, le plan et le compte rendu de la vague 2 ; ceux de la première partie de la vague 3, qui restent son histoire.
