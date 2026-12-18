# Cadrage — les illustrations des cartes dans le jeu

> **Statut** : cadrage ouvert le 17/12/2026, **clos le 18/12/2026**. Le propriétaire a tranché sur maquettes, le 18/12, les questions visibles : **Q3 B, Q4 B, Q5 A, Q8 B, Q12 B** (§4), puis **Q13 G2** (l'affichage des coûts), **Q14 C** (les chatons), **Q15** (le texte du type retiré) et **Q16 U2** (le coin brûlé), puis **Q17 N2** (le nom en bas). Le même jour, il a validé les recommandations des autres questions (Q1, Q2, Q6, Q7, Q9, Q10) et porté l'intégration par **un petit chantier à part, P-57** (Q11). La carte qui en résulte est décrite au §4, « La face retenue ». Ce document n'est ni une spec ni un plan ; ils seront écrits dans P-57.
>
> **Ce qui est acquis vient d'ailleurs** : l'échelle de rareté, les sept cartes, leurs règles de dessin et leurs fichiers sont dans le [document de direction artistique](07-11-2026_direction_artistique_evolutive_cartes_Opus5.md), §2 (décisions 9 à 13) et §17. Ce cadrage ne les répète pas.
>
> **Les maquettes** des questions 🖼️, du 18/12 : [Q3](../presentations/2026-12-18_cadrage_illustrations_cartes/q3.png), [Q4](../presentations/2026-12-18_cadrage_illustrations_cartes/q4.png), [Q5](../presentations/2026-12-18_cadrage_illustrations_cartes/q5.png), [Q8](../presentations/2026-12-18_cadrage_illustrations_cartes/q8.png), et leur script. La carte d'aujourd'hui y est redessinée d'après le code : une approximation, aux polices et aux icônes du jeu. Les [icônes](../presentations/2026-12-18_icones_et_cadres/icones.png) et les [cadres](../presentations/2026-12-18_icones_et_cadres/cadres.png) retenus (Q8, Q12), du même jour.
>
> **Croise** : [Rareté et fusion](../../.obsidian_vault/_rules/02-4-progression-de-rarete-dynamique-et-fusion-int.md) · [Identité visuelle pixel art](18-09-2026_identite_visuelle_pixel_art_Opus5.md) §3.1 (échelle entière)

---

## 1. Le but

Afficher en partie les illustrations validées des sept cartes de base (*Frappe* et *Défense* de chaque classe, *Concentration*), à leur rareté, partout où la carte se montre. Les autres cartes n'ont pas de dessin et n'en auront pas avant la fin du remaniement du catalogue.

## 2. Ce que le code fait aujourd'hui

Mesures du 17/12/2026 sur `main` (`8f887e53`).

| Constat | Où | Conséquence |
|:---|:---|:---|
| **Aucune illustration de carte** n'est chargée, et aucune image de carte n'est sous `assets/` | — | Tout est à créer : les fichiers, leur catalogue, leur affichage |
| La carte de combat fait 140 × 196 unités | [`hand_geometry.dart:105`](../../lib/game/systems/hand_geometry.dart#L105) | La fenêtre de 120 × 96 du document de DA tient en largeur |
| Sa mise en page **empile** de haut en bas : le titre à `y = 10`, un filet, les prises de rune, le badge « Usage unique », puis la description ou les effets, centrés mais jamais au-dessus du badge ; le type est fixé à `y = 175` | [`card_text_renderer.dart:351`](../../lib/game/components/widgets/card_text_renderer.dart#L351), `centerBlockTop` | **Rien n'a de place fixe** : une fenêtre d'image demande de réécrire cette mise en page |
| Les médaillons de coût sont dans le coin haut gauche, en `(6, 6)`, puis un par coût en PV ou en Armure, 26 unités plus bas | même fichier | Ils recouvriront le coin haut gauche de la fenêtre |
| **La bordure de la carte de combat prend la rareté écrite dans le JSON**, commune pour les 58 cartes, et non celle gagnée par fusion ; sa bulle d'aide aussi. `UiCard`, elle, prend la bonne | [`card_component.dart:147`](../../lib/game/components/card_component.dart#L147), `getRarityColor` ; [`card_renderer.dart`](../../lib/game/components/widgets/card_renderer.dart) | **En combat, une légendaire a aujourd'hui la bordure d'une commune.** Un défaut à part, à corriger quel que soit Q8 |
| L'échelle de la carte en main : `h / 800`, bornée à 0,85 et 2,5, × 0,88 ; puis × 0,8 au repos, × 1,2 au survol, × 1,25 focalisée | `hand_geometry.dart`, `game_constants.dart` | En 1080p, 1,188 main levée, 0,95 au repos, 1,43 survolée : **jamais une échelle entière** |
| La règle de netteté des entités : net (`FilterQuality.none`) seulement si l'échelle physique est entière, sinon lissé (`medium`) | [`combat_entity.dart:374`](../../lib/game/components/entities/combat_entity.dart#L374), `BoardUnit.crispAt` | Appliquée telle quelle aux cartes, elle lisserait presque toujours leurs pixels |
| `UiCard`, la carte de Flutter, est au format 70:110, et sert dans 12 fichiers d'écran : deck, boutique, dictionnaire, forge, repos, choix de carte du boss, sélection du héros, tutoriel | [`ui_card.dart:119`](../../lib/ui/widgets/ui_card.dart#L119) | Un second rendu, plus étroit, où la fenêtre 5:4 doit aussi tenir |
| `strike_basic` et `defend_basic` sont **une seule carte** pour les trois classes ; `concentration` aussi | `assets/data/cards/` | Le dessin dépend de la carte, de la rareté **et de la classe du héros** |
| La classe du héros est connue pendant une run, par `RunState.heroClassId` | [`run_controller.dart:39`](../../lib/game/controllers/run_controller.dart#L39) | Hors run (dictionnaire, tutoriel), il n'y a pas de classe (Q2) |
| La rareté d'une carte jouée est `CardInstance.rarity`, et `CardRarity.fusionRank` va de 0 à 4 | [`card_data.dart:32`](../../lib/models/data/card_data.dart#L32) | L'indice du palier est déjà là |
| **Un précédent** : les marques de tier sont des images trouvées dans le manifeste d'assets par leur seul chemin, sans JSON, avec leurs fautes remontées au chargement | [`tier_mark_data.dart`](../../lib/models/data/tier_mark_data.dart) | Le modèle à suivre pour les illustrations (Q1) |
| **Un outil d'export** du `.aseprite` vers le PNG du jeu existe, avec contrôle de la taille | [`art_src/tools/export_jeu.py`](../../art_src/tools/export_jeu.py) | Les 35 PNG sortent des sources validées par une commande |

## 3. Le volume

35 images : 7 dessins × 5 raretés. La plus grande fait 120 × 96 pixels, soit 45 Ko une fois décodée : **moins de 1 Mo pour les 35**. Les charger toutes au démarrage ne pose aucun problème de mémoire, à la différence de ce que craignait le document de DA (§10) pour des images de 504 × 384.

## 4. Les questions

Les questions marquées 🖼️ changent ce que voit le joueur : elles se tranchent sur les maquettes du 18/12, liées en tête.

| | Question | Options | Recommandation et décision |
|:---:|:---|:---|:---|
| **Q1** | Où vivent les images, et comment le jeu les trouve ? | **A.** Un dossier lu dans le manifeste, sans JSON, comme les marques de tier : `assets/data/card_art/<carte>/<rareté>.png`, et `assets/data/card_art/<carte>/<classe>/<rareté>.png` pour un dessin propre à une classe. **B.** Un champ `art` dans le JSON de chaque carte, qui nomme les fichiers. | **Validée le 18/12.** **A** : le chemin dit tout, et un nom mal écrit est une faute de chargement, comme pour les marques. Un dessin de classe passe avant le dessin commun |
| **Q2** | Quel dessin hors d'une run, sans classe de héros : dictionnaire, tutoriel ? | **A.** Celui d'une classe fixe. **B.** Le dictionnaire montre les trois versions. **C.** Aucun dessin hors run | **Validée le 18/12.** **B** pour le dictionnaire, qui sert à découvrir les cartes ; dans le tutoriel, la classe qu'il fait jouer. La sélection du héros connaît déjà la classe affichée |
| **Q3** 🖼️ | La mise en page de la carte de combat avec une fenêtre | La fenêtre fixe (`x` de 10 à 130, `y` de 34 à 130), le titre au-dessus, le badge « Usage unique » sur le bas du dessin, les effets sous la fenêtre, le type en bas ; les médaillons de coût restent dans leur coin, sur le dessin. Les runes : **A.** les prises d'aujourd'hui, une ou deux rangées, posées sur le haut du dessin. **B.** Une seule rangée de petites prises, jusqu'à neuf, à cheval sur le bas de la fenêtre | ✅ **Tranché le 18/12 : B.** Le haut du dessin reste libre et la hauteur des runes ne change plus. Trois médaillons de coût mordent sur le bord gauche du dessin |
| **Q4** 🖼️ | Les cartes sans dessin, soit toutes les autres | **A.** Elles gardent la mise en page d'aujourd'hui. **B.** Elles prennent la nouvelle, avec une fenêtre vide (un fond uni du type de la carte) | ✅ **Tranché le 18/12 : B**, contre la recommandation A. Une seule mise en page pour toute la main : le chantier touche les 58 cartes, et la fenêtre vide remplace le repli du document de DA (§9). Ce qu'elle montre (fond uni, icône du type en filigrane comme sur la maquette) se règle dans le chantier |
| **Q5** 🖼️ | La fenêtre dans `UiCard`, au format 70:110 | **A.** La même image, la fenêtre à la largeur de la carte et réduite en hauteur. **B.** Pas de dessin dans `UiCard` | ✅ **Tranché le 18/12 : A.** Le deck, la boutique et la forge sont là où la rareté se voit le mieux. Le texte compact passe sous la fenêtre ; une carte sans dessin y prend aussi la fenêtre vide (Q4) |
| **Q6** | Des pixels nets à une échelle qui n'est jamais entière | **A.** La règle des entités : lissé hors d'une échelle entière. **B.** Agrandir l'image à l'avance au plus proche voisin, d'un facteur entier au moins égal à sa taille affichée, puis la réduire en lissé. **C.** Toujours au plus proche voisin | **Validée le 18/12.** **B**, la piste du document de DA (§10) : des pixels presque nets à toutes les tailles. A floute presque toujours, C donne des pixels de tailles inégales. L'épique, à × 1,5 dans la fenêtre, y gagne le plus |
| **Q7** | La palette | **A.** Garder les tons validés. **B.** Ramener les images à Apollo | **Validée le 18/12.** **A** : le propriétaire a validé ces images telles quelles, et la méthode des fonds peints (B80) admet déjà des couleurs hors Apollo |
| **Q8** 🖼️ | Le contour de la carte selon sa rareté | **A.** La bordure fine d'aujourd'hui, à la rareté de la carte. **B.** Les cadres en pixel art des maquettes du 16 et du 17/12, dans ce chantier | ✅ **Tranché le 18/12 : B**, contre la recommandation A. Le cadre touche les 58 cartes, comme Q4. Il lit la rareté de l'instance : corriger le défaut du §2 est un préalable. Les cadres retenus, le 18/12 sur [planche](../presentations/2026-12-18_icones_et_cadres/cadres.png), remplacent ceux des maquettes du 17/12 : en pixels de 2 unités, ils montent dans les matières des dessins (bois, fer rouillé, acier, argent et or, or et lumière) ; une gemme porte la couleur de la rareté, aucune sur la commune ; le corps garde la couleur du type ; la fenêtre et le médaillon de coût sont bordés de la même matière. Au survol, la carte garde une différence visible : un halo de la couleur de la rareté, et quelques faisceaux de lumière qui font le tour du cadre sur la grille de ses pixels ([planche](../presentations/2026-12-18_icones_et_cadres/halo.png), piste C de la [planche du survol](../presentations/2026-12-18_icones_et_cadres/survol.png)) ; leur nombre et leur vitesse se règlent à l'intégration |
| **Q9** | Le passage du `.aseprite` au jeu | Exporter les 35 PNG avec `export_jeu.py`, taille contrôlée ; les sources restent dans `docs/presentations/` ou passent dans `art_src/cartes/` | **Validée le 18/12.** Déplacer les sources dans `art_src/cartes/`, comme les cadres et les créatures, et garder les maquettes là où elles sont |
| **Q10** | Ce qui se teste | La fonction pure (carte, classe, rareté) → chemin, avec son repli ; le catalogue et ses fautes de chargement, comme celui des marques | **Validée le 18/12.** Les deux, comme des calculs ; aucun test d'écran (D77) |
| **Q12** 🖼️ | Les icônes des effets, aujourd'hui des icônes Material teintées (`effect_icons.json`) | **A.** Les garder. **B.** Des icônes en pixel art | ✅ **Tranché le 18/12 : B**, sur [planche](../presentations/2026-12-18_icones_et_cadres/icones.png). Une grille de 12 × 12 contour compris, un pixel d'icône valant 2 unités comme celui du cadre ; une silhouette par icône, l'ombre et le contour tirés d'une seule règle (lumière en haut à gauche, contour sombre de la couleur de l'effet) ; le code couleur d'aujourd'hui gardé. Ces icônes servent aussi aux intentions ennemies et aux statuts des combattants. Les 16 runes sont une pierre gravée de 16 × 16, que le moteur réduit à 12 unités ([planche](../presentations/2026-12-18_icones_et_cadres/runes.png)). Sur [pistes](../presentations/2026-12-18_icones_et_cadres/variantes.png), le 18/12 : **Armure par tour A** (deux boucliers), **Puissance C** (trois chevrons qui montent ; aujourd'hui elle a presque le même éclair que le Choc), **Critique C** (une grande étoile et une petite), **Résonant A** (des ondes), **Économe A** (la gemme et un plus), **Ricochant A** (un rebond). En [deuxième tour](../presentations/2026-12-18_icones_et_cadres/retouches.png) : **Tous les ennemis F** (une volée de trois flèches ; aucune piste du premier tour ne convenait), **Allégé A3** (le diamant contre le bord gauche, une flèche plus longue), **Perforant C1** (le bouclier fendu en zigzag), **Spectral B3** (un crâne qui finit en traîne de fantôme). Les 17 icônes et les 16 runes sont toutes choisies : [planche](../presentations/2026-12-18_icones_et_cadres/retenus.png) ; le propriétaire a validé l'ensemble le 18/12. Les médaillons de coût passent à Q13 |
| **Q13** 🖼️ | Où et comment afficher ce que la carte coûte en mana, en PV et en Armure | **A.** En grappe : le mana dans le coin, PV et Armure plus petits accrochés à lui. **B.** Une plaque dans le bandeau du titre, une pépite et son chiffre par coût. **C.** Le mana à gauche, ce que la carte sacrifie à droite. **D.** En rangée, à cheval sur le bas du cadre. **E.** Des pépites sans chiffre, une par point, le long du bord gauche. Puis, à la demande du propriétaire, D et E réunis en haut de la carte, pour rester visibles main rangée : **F.** pépites en rangée au centre du haut ; **G.** la même rangée depuis le coin gauche ; **H.** en équerre, le mana le long du haut, PV ou Armure le long du bord gauche | **Tranchée le 18/12 : G avec les icônes (G2).** Une icône de la ressource par point de coût (le cristal de mana, la goutte de PV, le bouclier d'Armure, à la taille des runes), en rangée à cheval sur le haut du cadre depuis le coin gauche ; un coût nul n'affiche rien. Choisie sur [maquettes](../presentations/2026-12-18_affichage_couts/index.html), comparées aux médaillons empilés du coin proposés le même jour. Les quatre cartes du jeu qui coûtent des PV ou de l'Armure (Sang versé, Pacte de sang, Percée, Éclat de bouclier) n'en coûtent jamais qu'un des deux ; le pire cas des maquettes cumule les trois. La main au repos (`restingHandPoses`) ne montre que la moitié haute des cartes, chacune cachant la droite de la précédente : le coin haut gauche est la seule part toujours visible ([main au repos](../presentations/2026-12-18_affichage_couts/mains.png)) |
| **Q14** 🖼️ | Le haut du cadre qui accueille la rangée d'icônes de coût (G2) | **A.** Une rainure creusée dans le haut du cadre depuis le coin, le titre descend d'un cran. **B.** Un onglet de la matière du cadre levé au-dessus du coin, qui porte les icônes dans un creux. **C.** Chaque icône sertie dans un chaton, comme les gemmes | **Tranchée le 18/12 : C.** Chaque icône de coût sertie dans un chaton de la matière du cadre, les chatons en chaîne à cheval sur le haut depuis le coin gauche ; le titre descend d'un cran. Choisie sur [maquettes](../presentations/2026-12-18_haut_du_cadre_usage_unique/index.html) ([retenu](../presentations/2026-12-18_haut_du_cadre_usage_unique/retenu.png)) |
| **Q15** 🖼️ | Le texte du type de carte (« Attaque », « Compétence ») | Le retirer ; le fond garde sa couleur de type | **Tranchée le 18/12 par le propriétaire** : le texte est retiré, sans maquette alternative |
| **Q16** 🖼️ | Marquer l'usage unique autrement que par le bandeau rouge sur l'illustration | **U1.** Une icône de plus au bout de la rangée des coûts : une carte qui part en braises. **U2.** Le coin haut droit brûlé. **U3.** Un sceau de cire sur le coin de l'illustration. **U4.** Un cadre fêlé | **Tranchée le 18/12 : U2.** Le coin haut droit de la carte brûlé, bord charbonneux et braises ; le bandeau disparaît. Main rangée, le coin est caché par la voisine dès que la main se serre. Aucune carte du jeu n'est à la fois à usage unique et chère en icônes, mais une rangée de sept chatons atteindrait le coin brûlé : à régler à l'intégration |
| **Q17** 🖼️ | Le nom de la carte, qui prend trop de place dans le bandeau du haut | **N1.** Plus de nom sur la carte : il apparaît au survol, dans un cartouche au-dessus d'elle. **N2.** Le nom en bas, dans un cartouche de la matière du cadre à cheval sur le bas. Dans les deux cas, la fenêtre remonte à la place du bandeau, à la même taille | **Tranchée le 18/12 : N2.** Le nom en bas, dans un cartouche de la matière du cadre à la mesure du nom, à cheval sur le bas ; la fenêtre remonte de 8 pixels de cadre à la place du bandeau, à la même taille. Choisie sur [maquettes](../presentations/2026-12-18_nom_des_cartes/index.html). Main au repos, le nom ne se voit pas ; main levée, le cartouche tombe au ras du bas de l'écran, coupé sur les cartes des bords : à régler à l'intégration (remonter la main levée de quelques pixels) |
| **Q11** | Quel chantier le porte ? | Aucun `P-xx` n'existe dans la [ROADMAP](../ROADMAP.md) | **Tranchée le 18/12 : un petit chantier à part, P-57** ([ROADMAP](../ROADMAP.md)), qui vient avant le remaniement des cartes. La recommandation était sa première vague, ou un petit chantier à part s'il devait venir avant |

### La face retenue

Les décisions s'additionnent ; les plus récentes l'emportent sur les plus anciennes. Le titre en haut et le badge « Usage unique » de Q3, la descente du titre de Q14 et les médaillons de coût de Q8 sont remplacés par Q15 à Q17. De haut en bas, en unités de la carte de combat (140 × 196) :

| Partie | Ce qui est retenu | Décision |
|:---|:---|:---|
| Le cadre | Un cadre en pixel art par rareté, à la rareté de l'instance ; une gemme de la couleur de la rareté au milieu du haut, aucune sur la commune ; le corps garde la couleur du type | Q8 |
| Les coûts | Une icône de ressource par point de coût, chacune dans un chaton de la matière du cadre, en chaîne à cheval sur le haut depuis le coin gauche ; un coût nul n'affiche rien | Q13, Q14 |
| L'usage unique | Le coin haut droit brûlé | Q16 |
| La fenêtre | Remontée à la place de l'ancien bandeau du titre, à la même taille : `x` de 10 à 130, `y` de 18 à 114 ; une fenêtre vide pour les cartes sans dessin | Q3, Q4, Q17 |
| Les runes | Une rangée de petites prises, jusqu'à neuf, à cheval sur le bas de la fenêtre | Q3 |
| Les effets | Sous la fenêtre, en icônes de 12 × 12 | Q12 |
| Le type | Aucun texte | Q15 |
| Le nom | En bas, dans un cartouche de la matière du cadre à la mesure du nom, à cheval sur le bas | Q17 |
| Le survol | Un halo de la couleur de la rareté et des faisceaux qui font le tour du cadre | Q8 |

**Laissé à P-57**, sans autre décision du propriétaire attendue d'ici là :
- ce que montre la fenêtre vide (Q4) ;
- le nombre et la vitesse des faisceaux (Q8) ;
- une rangée de sept chatons qui atteindrait le coin brûlé (Q16) ;
- le cartouche du nom coupé en bas de l'écran, main levée (Q17) ;
- la même face dans `UiCard`, au format 70:110 (Q5) : les maquettes n'ont dessiné que la carte de combat.

## 5. Hors du périmètre

- **Les autres cartes** : aucun dessin avant la fin du remaniement du catalogue (DA, §2, décision 10).
- **L'animation de la *Frappe*** : le geste du héros en combat, que le dessin de l'arme accompagne, est un autre sujet.
- **La révélation à la fusion** (DA, §7.4 et Q6) : montrer la carte qui change de dessin au moment de la fusion. Elle ne demande que les images de ce chantier, et peut venir après.
- **Les reliques, les ennemis et les autres domaines** de la DA évolutive (DA, §10).

## 6. Les risques

| Risque | Parade |
|:---|:---|
| La nouvelle mise en page casse une carte chargée : neuf runes, coûts en PV et en Armure, longue description | Le pire cas dans les maquettes de Q3, puis dans le cahier de tests manuels du chantier |
| Cinquante et une fenêtres vides font une main terne, tant que seules sept cartes ont un dessin (Q4 B) | Juger la fenêtre vide en main réelle ; son contenu reste ouvert dans le chantier |
| Le dessin noie le texte en petit, surtout au repos (× 0,95 en 1080p) | Les règles de dessin de la DA (§17.3) ; à vérifier sur une vraie main |
| Le dictionnaire et le tutoriel montrent un dessin d'une autre classe que celle du joueur | Q2 |
