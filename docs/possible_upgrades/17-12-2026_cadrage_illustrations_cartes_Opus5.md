# Cadrage — les illustrations des cartes dans le jeu

> **Statut** : cadrage ouvert le 17/12/2026. Le propriétaire a tranché sur maquettes, le 18/12, les quatre questions visibles : **Q3 B, Q4 B, Q5 A, Q8 B** (§4). Les autres questions l'attendent encore. Ce document n'est ni une spec ni un plan ; ils seront écrits dans le chantier qui portera l'intégration (Q11).
>
> **Ce qui est acquis vient d'ailleurs** : l'échelle de rareté, les sept cartes, leurs règles de dessin et leurs fichiers sont dans le [document de direction artistique](07-11-2026_direction_artistique_evolutive_cartes_Opus5.md), §2 (décisions 9 à 13) et §17. Ce cadrage ne les répète pas.
>
> **Les maquettes** des questions 🖼️, du 18/12 : [Q3](../presentations/2026-12-18_cadrage_illustrations_cartes/q3.png), [Q4](../presentations/2026-12-18_cadrage_illustrations_cartes/q4.png), [Q5](../presentations/2026-12-18_cadrage_illustrations_cartes/q5.png), [Q8](../presentations/2026-12-18_cadrage_illustrations_cartes/q8.png), et leur script. La carte d'aujourd'hui y est redessinée d'après le code : une approximation, aux polices et aux icônes du jeu.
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

| | Question | Options | Recommandation |
|:---:|:---|:---|:---|
| **Q1** | Où vivent les images, et comment le jeu les trouve ? | **A.** Un dossier lu dans le manifeste, sans JSON, comme les marques de tier : `assets/data/card_art/<carte>/<rareté>.png`, et `assets/data/card_art/<carte>/<classe>/<rareté>.png` pour un dessin propre à une classe. **B.** Un champ `art` dans le JSON de chaque carte, qui nomme les fichiers. | **A** : le chemin dit tout, et un nom mal écrit est une faute de chargement, comme pour les marques. Un dessin de classe passe avant le dessin commun |
| **Q2** | Quel dessin hors d'une run, sans classe de héros : dictionnaire, tutoriel ? | **A.** Celui d'une classe fixe. **B.** Le dictionnaire montre les trois versions. **C.** Aucun dessin hors run | **B** pour le dictionnaire, qui sert à découvrir les cartes ; dans le tutoriel, la classe qu'il fait jouer. La sélection du héros connaît déjà la classe affichée |
| **Q3** 🖼️ | La mise en page de la carte de combat avec une fenêtre | La fenêtre fixe (`x` de 10 à 130, `y` de 34 à 130), le titre au-dessus, le badge « Usage unique » sur le bas du dessin, les effets sous la fenêtre, le type en bas ; les médaillons de coût restent dans leur coin, sur le dessin. Les runes : **A.** les prises d'aujourd'hui, une ou deux rangées, posées sur le haut du dessin. **B.** Une seule rangée de petites prises, jusqu'à neuf, à cheval sur le bas de la fenêtre | ✅ **Tranché le 18/12 : B.** Le haut du dessin reste libre et la hauteur des runes ne change plus. Trois médaillons de coût mordent sur le bord gauche du dessin |
| **Q4** 🖼️ | Les cartes sans dessin, soit toutes les autres | **A.** Elles gardent la mise en page d'aujourd'hui. **B.** Elles prennent la nouvelle, avec une fenêtre vide (un fond uni du type de la carte) | ✅ **Tranché le 18/12 : B**, contre la recommandation A. Une seule mise en page pour toute la main : le chantier touche les 58 cartes, et la fenêtre vide remplace le repli du document de DA (§9). Ce qu'elle montre (fond uni, icône du type en filigrane comme sur la maquette) se règle dans le chantier |
| **Q5** 🖼️ | La fenêtre dans `UiCard`, au format 70:110 | **A.** La même image, la fenêtre à la largeur de la carte et réduite en hauteur. **B.** Pas de dessin dans `UiCard` | ✅ **Tranché le 18/12 : A.** Le deck, la boutique et la forge sont là où la rareté se voit le mieux. Le texte compact passe sous la fenêtre ; une carte sans dessin y prend aussi la fenêtre vide (Q4) |
| **Q6** | Des pixels nets à une échelle qui n'est jamais entière | **A.** La règle des entités : lissé hors d'une échelle entière. **B.** Agrandir l'image à l'avance au plus proche voisin, d'un facteur entier au moins égal à sa taille affichée, puis la réduire en lissé. **C.** Toujours au plus proche voisin | **B**, la piste du document de DA (§10) : des pixels presque nets à toutes les tailles. A floute presque toujours, C donne des pixels de tailles inégales. L'épique, à × 1,5 dans la fenêtre, y gagne le plus |
| **Q7** | La palette | **A.** Garder les tons validés. **B.** Ramener les images à Apollo | **A** : le propriétaire a validé ces images telles quelles, et la méthode des fonds peints (B80) admet déjà des couleurs hors Apollo |
| **Q8** 🖼️ | Le contour de la carte selon sa rareté | **A.** La bordure fine d'aujourd'hui, à la rareté de la carte. **B.** Les cadres en pixel art des maquettes du 16 et du 17/12, dans ce chantier | ✅ **Tranché le 18/12 : B**, contre la recommandation A. Le cadre touche les 58 cartes, comme Q4. Il lit la rareté de l'instance : corriger le défaut du §2 est un préalable. Reste à régler dans le chantier : les cadres des maquettes teintent aussi le fond de la carte par rareté, et effacent la couleur du type (rouge l'attaque, bleu la compétence) ; garder ou non cette couleur, et où, se tranche sur maquette, avec la mise en page de Q3 posée dans ces cadres |
| **Q9** | Le passage du `.aseprite` au jeu | Exporter les 35 PNG avec `export_jeu.py`, taille contrôlée ; les sources restent dans `docs/presentations/` ou passent dans `art_src/cartes/` | Déplacer les sources dans `art_src/cartes/`, comme les cadres et les créatures, et garder les maquettes là où elles sont |
| **Q10** | Ce qui se teste | La fonction pure (carte, classe, rareté) → chemin, avec son repli ; le catalogue et ses fautes de chargement, comme celui des marques | Les deux, comme des calculs ; aucun test d'écran (D77) |
| **Q11** | Quel chantier le porte ? | Aucun `P-xx` n'existe dans la [ROADMAP](../ROADMAP.md) | Le chantier du remaniement des cartes, en première vague : il réécrira la même mise en page, et Q4 et Q8 touchent déjà toutes les cartes. Ou un petit chantier à part, s'il doit venir avant |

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
| Les cadres de rareté noient la couleur du type (Q8 B) | La question laissée ouverte en Q8, sur maquette |
| Le dessin noie le texte en petit, surtout au repos (× 0,95 en 1080p) | Les règles de dessin de la DA (§17.3) ; à vérifier sur une vraie main |
| Le dictionnaire et le tutoriel montrent un dessin d'une autre classe que celle du joueur | Q2 |
