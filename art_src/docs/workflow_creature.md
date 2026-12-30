# Produire une créature ou un personnage en pixel art

**État au 27/11/2026.** La méthode est encore en itération. **Depuis le 27/11/2026, la créature se met sur la grille fine ×1** (étapes 5 à 9) : l'ancienne chaîne, en 128 × 192, est décrite à part, en fin de document. Les commandes exactes et les prérequis sont dans le [README des outils](../tools/README.md), avec les règles communes à toutes les images. Un cas complet, de la première idée au sprite, est raconté dans [les exemples](exemples/).

**Ce workflow se lance par la commande `/workflow-creature`.** Le [skill](../../.claude/skills/workflow-creature/SKILL.md) le conduit étape par étape : il dit où s'arrêter, ce qu'on montre au propriétaire, et qui décide. Ce document, lui, dit comment faire.

## Le principe

**La créature est un sprite à part, sur fond transparent.** Le jeu la pose sur son décor : directement sur le décor de combat, si le [plateau sans cadre](../../docs/possible_upgrades/27-11-2026_plateau_sans_cadre/27-11-2026_etude_plateau_sans_cadre_Opus5.md) est retenu, ou dans un fond de fenêtre ([workflow des fonds](workflow_fond.md)) tant que le jeu garde ses cadres. Une créature ne se dessine donc qu'une fois, puis apparaît dans tous les décors.

**Tout part d'un brief, établi avec le propriétaire avant toute génération** (étape 1). On sait dès le premier tour quelle créature le générateur doit dessiner, dans quelle pose et avec quel équipement : c'est ce qui réduit le nombre de tours et de générations.

**Le brief relève d'abord le tier de la créature.** La créature suit la DA évolutive par tier, décrite dans le [document de direction artistique](../../docs/possible_upgrades/07-11-2026_direction_artistique_evolutive_cartes_Opus5.md), §16. **Le tier fixe la richesse, jamais la taille :** la qualité et surtout le détail. Le prompt suit le tier (son vocabulaire est à l'étape 3) :
- une silhouette simple et peu d'accessoires pour un tier bas ;
- la matière, une pose qui menace et de petits accessoires au tier 3, le palier du milieu ;
- une tenue riche, une pose spectaculaire et une aura pour un tier haut.

La taille de la créature à l'écran se choisit pour sa lisibilité, créature par créature.

**Le cadrage est commun à toutes les créatures :**
- **La densité :** un pixel du sprite vaut un pixel d'écran en 1080p, pour toutes les créatures (la grille fine, décision du propriétaire du 27/11/2026). La figure se génère à 1024 × 1536, puis se réduit à la hauteur voulue (étape 6). Le tier ne change pas la densité.
- **La taille se choisit sur des index :** le canevas suit la créature, et sa taille se choisit au brief, en [hauteur](tailles/hauteurs.md) et en [largeur](tailles/largeurs.md), chacune de 1 à 10, ou par un [gabarit](tailles/gabarits.md) qui les combine ; elle se juge ensuite dans l'arc (étape 7).
- **La ligne de sol :** les pieds, ou le bas de la tenue, tombent à 12 pixels du bas du canevas, et le centre au milieu de sa largeur. Ainsi, n'importe quelle créature tient sur n'importe quel décor.
- **L'ombre :** toute créature a son ombre au sol, dans son propre calque, Ombre, tout en bas (décision du propriétaire du 13/11/2026). Sur la grille fine, c'est une ellipse posée par le code (étape 6) : le masque retire le plus souvent l'ombre peinte. Le calque se masque d'un clic : le jeu peut charger le sprite avec ou sans son ombre, selon le fond.
- **Une créature n'est jamais transparente** (décision du propriétaire du 26/11/2026, sur le Slime) : rien du décor ne se voit à travers elle. Greffée sur n'importe quel fond, elle ne peut pas montrer le sien : le générateur peindrait son propre fond dans la matière, et le détourage le prendrait pour du fond. Une gelée, un spectre ou du verre se rendent opaques, et leur brillance passe par des reflets clairs.
- **Pas de liseré :** le propriétaire a abandonné le liseré de lumière le 25/11/2026, sur le Gobelin. Ce gris clair d'un pixel cernait la créature comme un détourage raté. Le calque a été retiré du Gobelin, du Squelette et de la Faucheuse, dont les versions avec liseré sont aux archives, et l'outil `creature_lisere.py` a été retiré. Une silhouette qui se perd dans son fond se règle par le design, avant la validation de l'étape 7.

## Les étapes

### 1. Établir le brief avec le propriétaire

Avant tout guide et toute génération, l'agent et le propriétaire fixent la créature par une session de questions.

**La session est une conversation, menée bloc par bloc :**
1. L'agent pose les questions d'un bloc, en un seul message.
2. Il écrit les réponses dans le brief, puis résume en quelques lignes la créature telle qu'il la comprend à ce stade.
3. On en discute jusqu'à être d'accord, et le brief suit chaque correction. Ensuite seulement, on passe au bloc suivant.
4. Après le dernier bloc, le propriétaire valide le brief complet. Le guide vient après.

**Bloc 1 — Identité**

| Question | Ce que la réponse décide |
|:---|:---|
| Quelle famille, et quel nom ? | Le dossier `<famille>/tier_<n>/` et le nom des fichiers |
| Quel tier ? | Le niveau de détail du prompt (voir le principe, plus haut) |
| Doit-elle rappeler une autre forme de sa famille ? | La cohérence de la lignée, comme les os ivoire du Squelette à la Faucheuse |
| Dans quel biome apparaît-elle ? | Les fonds de l'aperçu et du contrôle (étapes 6 et 7) |

**Par défaut, la créature est nouvelle.** On ne repart d'une créature existante que sur instruction du propriétaire. On lui demande alors ce qu'on en garde : le design, l'équipement, les couleurs.

**Bloc 2 — Corps et pose**

| Question | Ce que la réponse décide |
|:---|:---|
| Est-elle humanoïde ? | Si oui, la pose se trace en OpenPose. Sinon, on explore d'abord sans guide (étape 3) |
| Une autre orientation que de face ? | Le guide et les mots du prompt. La vue de face est la préférence par défaut : la plus pratique et la plus logique pour le jeu |
| Quel geste ? Que fait chaque main ? | La place des poignets et de l'équipement dans le guide |
| Quelle taille : un gabarit, ou une hauteur et une largeur de 1 à 10 ? | La boîte où la créature tient à l'écran, en pixels de 1080p (décisions du propriétaire du 29/11/2026, sur le Paladin) : une [hauteur](tailles/hauteurs.md) `H1` à `H10`, une [largeur](tailles/largeurs.md) `L1` à `L10`, l'une, l'autre ou les deux, ou un [gabarit](tailles/gabarits.md) qui les nomme. C'est la boîte de la mise sur la grille (étape 6), jugée ensuite dans l'arc (étape 7) ; avec un guide, sa taille. Repères du tier 1, recalés sur le Rat le 30/11/2026 (décision du propriétaire) : le Rat en `H1 × L2` (89 × 120), le Slime en `L1` (120 × 106), le Gobelin en `H3` (130 × 180), le Kobold en `H6` (219 × 270) ; le Paladin en `heros` (H8 × L5). le Squelette recalé à `H7` (175 × 300) le 02/12/2026 ; l'Orc recalé à `H8` (310 × 330) et la Faucheuse refaite à `H9` (216 × 360), faux levée comprise, le 04/12/2026 ; l'Ogre dans une boîte `H8 × L9` (257 × 330), puis la Gargouille à `H7` (201 et 214 × 300, socle compris) et le Chevalier déchu à `H8` (141 × 330), le même jour ; le Nécromancien novice à `H7` (186 × 300), puis la Sorcière des marais à `H8` (219 × 330), le 05/12/2026 ; le Chevalier spectral à `H8` (185 × 330, sans la flamme du col) et Chaman orc à `H8` (214 × 330), puis l'Élémentaire de feu à `H8` (198 × 330, sans jambes) et l'Élémentaire de givre à `H8` (239 × 330), puis l'Élémentaire de foudre à `H8` (228 × 330), puis le Docteur de la peste à `H7` (144 × 300), le 07/12/2026 ; la Liche mineure, la première du tier 5, à `H9` dans une boîte `H9 × L7` (255 × 360, bâton compris), puis le Bourreau à `H10` dans une boîte `H10 × L8` (243 × 390, hache sur l'épaule comprise), puis le Cavalier de la mort, le seul monté, à `H10` dans une boîte `H10 × L9` (231 × 390, arme d'hast tenue droite comprise), le 13/12/2026 ; enfin le Golem runique, un moine assis en lotus sur un socle flottant, validé à `H8` puis réduit par le propriétaire à `H5` (191 × 240, socle compris) : un tier 5 n'est pas forcément grand, le 14/12/2026 ; puis le Démon enchaîné, trois sprites d'une même créature, un par phase, dont la taille grandit avec elle à la demande du propriétaire : à genoux `H5` (153 × 240), debout `H6` (102 × 270), déchaîné `H8` (214 × 330), le 15/12/2026, puis debout `H7` (147 × 300) et déchaîné `H8` (216 × 330) à la reprise du 16/12/2026 |

**La morphologie se fixe au brief, sauf pour une créature que son nom décrit à lui seul** (décision du propriétaire du 25/11/2026, sur le Gobelin, qui revient sur celle du matin même). Un squelette ou une faucheuse ressemblent toujours à ce qu'ils sont : le nom suffit, et la carrure peut se laisser au générateur. Un gobelin, au contraire, n'a pas de forme arrêtée pour le modèle : sans traits écrits, il le remplit avec ce que suggère le reste du prompt, et dix tours du Gobelin sont sortis en goules et en zombies. Pour une telle créature, le bloc 2 demande la carrure et les traits du visage, et le prompt les porte dès le premier tour :
- **le sujet en tête et pondéré,** avec ses traits juste derrière, comme le Rat (`(huge rat walking on all four legs:1.4)`) : le sujet ne pèse jamais moins que le vocabulaire du tier ou qu'un objet ;
- **un tour d'étalonnage d'abord :** la créature seule, sans guide, sans équipement ni geste, jusqu'à ce qu'une image soit la bonne créature. L'équipement vient ensuite, un élément à la fois. **Il précède le guide, même pour un humanoïde** (décision du propriétaire du 27/11/2026, sur le Kobold, à la suite du Gobelin livré, sorti en génération libre sous Z-Image) : le guide OpenPose ne se trace que si la pose voulue ne sort pas ;
- **une palette qui va à la créature :** les ombres bleu nuit du Squelette vont à des os ; sur une peau vivante, elles donnent un cadavre. Une couleur vive répétée (le vert du poison, trois fois) déteint sur la peau et le fond.

**Pour une créature non humanoïde,** le bloc 2 n'a pas encore de règle générale. Voici ce que le Rat géant a fixé (décisions du propriétaire du 13/11/2026), à reprendre comme précédent :
- **L'orientation.** Un quadrupède vu de profil remplissait mal un cadre en hauteur ; il n'y a plus de cadre depuis B101, et le Rat de tier 1 a rouvert la question (plus bas, « Ce que le Rat a appris »). Le Rat est vu en plongée et avance presque de face vers le joueur. Le corps se raccourcit derrière la tête, et la silhouette tient dans le cadre. Le propriétaire avait dit « trois quarts » : on lui fait confirmer ce qu'il veut sur sa référence, parce que « three-quarter view » tourne nettement le corps.
- **La taille.** Elle se donne en part de la largeur et de la hauteur, pas de la hauteur seule : pour le Rat, environ 85 % de la largeur et 60 % de la hauteur, queue comprise.
- **Une image de référence** montrée par le propriétaire se décrit en mots dans le brief : la pose, le geste, ce qu'on garde et ce qu'on ne garde pas. Elle n'est pas versée au dépôt quand c'est l'œuvre de quelqu'un d'autre.

**Bloc 3 — Équipement**

| Question | Ce que la réponse décide |
|:---|:---|
| Quelle arme, dans quelle main, tenue comment : plantée, levée, en travers ? | Son tracé en contours dans le guide, et son mot dans la recette de calques (étape 6) |
| Un bouclier ? De quelle forme, de quelle taille, à quel bras ? | Son tracé en contours, et son mot dans la recette de calques (étape 6) |
| D'autres accessoires, comme un casque, ou explicitement aucun ? | Le prompt et les exclusions : le générateur ajoute volontiers une armure |
| Dans quel état, et de quelle facture : brut, rouillé, ouvragé ? | Les variantes de prompt à essayer sur une graine retenue |

**Bloc 4 — Tenue, couleurs, style**

| Question | Ce que la réponse décide |
|:---|:---|
| Quelle tenue, en quelle matière, dans quel état ? Y a-t-il des mots à éviter ? | Les mots du prompt. Un seul mot peut changer le personnage : pour le Squelette, « tunic » donnait un moine, et « leather » un soldat |
| Quelles couleurs dominantes, pour le corps, la tenue et les accents ? | La phrase de palette, propre à la créature |
| Qu'est-ce qu'elle ne doit surtout pas être : Halloween, chibi, trop détaillée ? | Les exclusions propres à la créature |

**Le brief s'écrit dans `<nom>_brief.md`**, dans le dossier de la créature. N'importe qui, artiste ou session d'agent, peut reprendre la créature à partir de lui, sans refaire les tours déjà faits. Il continue de vivre après la session : chaque tour de génération s'ajoute au journal, et chaque décision de design corrige le bloc qu'elle touche.

```markdown
# Brief — <Nom> (<famille>, tier <n>)

**État :** en cours | design validé le <date>

## 1. Identité
## 2. Corps et pose
## 3. Équipement
## 4. Tenue, couleurs, style
(dans chaque bloc : les réponses, puis le résumé validé)

## Le prompt en cours
Le prompt, les exclusions, le script de guide et ses réglages.

## Le journal des tours
| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|

## Après la génération
- Les corrections d'anatomie (étape 4) : ce qui a été retiré, et comment.
- Le masque (étape 5) : ce qui a été effacé de la figure avant lui.
- La grille fine (étape 6) : la hauteur, `--couleurs` et `--pieds` s'ils ne sont pas ceux par défaut, et la commande entière.
- Les calques (étape 8), s'il y en a : la recette, `<nom>_calques.json`, avec les mots retenus et ceux qui n'ont rien donné.
```

**La dernière section sert à refaire le sprite sans rien deviner.** Sans elle, les réglages choisis après la génération ne sont écrits nulle part : le Squelette a été réduit à 70 % autour d'une ancre que seul un fichier de travail retenait.

**Le journal se remplit depuis les images.** Chaque image générée embarque son prompt, ses exclusions, sa graine et ses forces : `python comfy_meta.py lire <image.png>` les affiche.

### 2. Tracer le guide

Une silhouette pleine en guide ne marche pas : le générateur copie les aplats, perd le détail et prend une forme simple pour autre chose. **Le geste se donne en OpenPose**, le bonhomme en bâtons que ControlNet Union sait lire. **L'équipement se donne en contours**, tracé à part.

1. **Écrire un script neuf, `creature_<nom>_pose.py`,** d'après les blocs 2 et 3 du brief : un script par créature, comme son brief. Il ne reprend la pose d'aucune autre créature, et ne contient que ce qui lui est propre :
   - les 18 points du corps, en fractions de l'image. **La droite et la gauche sont celles du personnage :** quand il fait face au spectateur, sa droite est à gauche de l'image ;
   - l'arme, le bouclier ou l'attribut, tracés à part en contours, à leur forme et à leur taille voulues.

   Le reste vient de `pose.py`, commun à toutes les créatures : le dessin du bonhomme, avec les couleurs standard par membre, et l'écriture des trois guides, dont l'image de départ unie.
2. **Reprendre le geste du brief.** Une créature debout et droite reste figée : pour qu'elle menace, il faut un appui large, un buste penché vers le spectateur et l'arme armée.
3. **Garder la tête dégagée :** aucun bras ni objet ne passe devant le visage.
4. **Placer les pieds sur la ligne de sol** et garder toute la silhouette, équipement compris, dans l'image, à la taille fixée par le brief.
5. **Montrer le guide au propriétaire avant toute génération,** pose et équipement superposés, et le corriger jusqu'à son accord.

**Pour une créature non humanoïde,** il n'y a pas de bonhomme OpenPose, mais **un guide en contours seuls tient la pose** (le Rat géant, 13/11/2026). Trois tours sans guide, soit 18 images, n'avaient donné ni la plongée ni le rat à quatre pattes : sur une toile en hauteur, le générateur dressait la bête pour la remplir. Le premier tour sous un guide en contours a tenu la pose sur six images sur six.
- **Le script trace la silhouette de la référence en formes simples** (ellipses et polygones, de l'arrière vers l'avant, chaque forme effaçant les contours qu'elle cache), puis écrit `_edges.png` et l'image de départ unie, sans `_pose.png` : voir `creature_rat_geant_pose.py`.
- **Le tour se lance avec `--creature --pose 0`** : un guide de force nulle n'est pas chargé, et les contours gardent leur force de 0.55.
- **Une forme tracée par ses deux bords peut se lire en double :** la queue du Rat, une bande fine, est sortie en deux queues sur deux images sur six. Le propriétaire a gardé l'idée ; ailleurs, une forme fine se trace d'un seul trait.
- **Les petits détails du guide ne pèsent pas :** la gueule ouverte et les incisives tracées sur le museau ne sont sorties sur aucune image.
### 3. Chercher le design sous le guide

On génère en mode guidé, avec le prompt tiré du brief. **Le nombre d'images par tour baisse à mesure que le design se fixe :**
- six au premier tour, sur des graines neuves ;
- trois ou quatre quand on fait varier un design validé ;
- une ou deux pour une dernière correction.

L'agent annonce le nombre avant chaque tour, montre toutes les images, et le propriétaire choisit. On change une chose à la fois, et chaque tour s'inscrit au journal du brief.

**Un tour se lance en une commande :**

`python comfy_gen.py <préfixe des guides> "<prompt>" --creature --graines 6 --exclure "<exclusions>"`

- **`--creature` pose tous les réglages du tableau.** Sans lui, `comfy_gen.py` prend ceux des fonds d'écran. Une option donnée à la main garde le dessus : `--edges 0.4`, par exemple.
- **`--graines N` tire N graines neuves.** `--seed` en accepte plusieurs, séparées par des virgules, pour rejouer des graines choisies.
- **Les images du tour sont réunies sur une planche,** chacune sous sa graine : c'est elle qu'on montre au propriétaire.

| Réglage | Valeur | Option |
|:---|:---|:---|
| Pose | 0.85, jusqu'à 80 % du débruitage | `--pose` |
| Contours de l'équipement | 0.55, jusqu'à 60 % du débruitage | `--edges` pour la force, `--edges-fin` pour la fin d'effet |
| Profondeur | 0 : pas utilisée | `--depth` |
| Denoise | 1.0 | `--denoise` |
| LoRA | 0.8 | `--lora` |
| Taille | 1024 × 1536 | `--size` |
| Échantillonnage | 30 pas, CFG 6.5, `dpmpp_2m` karras | fixé dans `comfy_gen.py` |

La fin d'effet de la pose est fixée dans `comfy_gen.py`, elle aussi ; celle des contours se règle par `--edges-fin`. À une force de 0.4, les contours gardent la place d'un objet mais pas sa forme : l'écu du Squelette n'était pas rond. **Ces réglages sont provisoires.** Une session dédiée doit les affiner, pour que la base de chaque génération reste la même et que seuls la créature et ses détails changent.

**Un essai, le 26/11/2026 : d'autres générateurs.** `comfy_gen.py --modele` en choisit trois : `sdxl` (le défaut), `illustrious` (un autre checkpoint SDXL, avec le même LoRA et le même ControlNet) et `zimage` (Z-Image Turbo : 8 pas à CFG 1, son propre ControlNet Union, pas de retouche, et le négatif ne joue pas). `--lora-z` donne à Z-Image un LoRA fait pour lui. Le banc d'essai : le prompt et les exclusions du tour É5 du Gobelin, en génération libre, sur ses six graines.
- **Z-Image Turbo suit le prompt bien mieux que SDXL :** une seule dague courte tenue basse, l'autre main en poing, le pagne déchiré, la ceinture d'os et ses fioles, que SDXL n'a jamais sorties ; ni cornes ni seconde tête. Seul, il dessine un gobelin cartoon, à la peau vert clair. Les six graines se ressemblent beaucoup : changer de graine explore peu.
- **Avec un LoRA pixel art, il devient plus sombre et plus terne,** à la peau olive. Elusarca (`elusarca-pixel-art.safetensors`, sans mot déclencheur, « pixel art » dans le prompt) est le plus proche du dark fantasy ; tarn59 (`pixel_art_style_z_image_turbo.safetensors`, déclenché par « Pixel art style. ») reste plus cartoon. Tous deux à 0.8.
- **Z-Image ne peint pas de grille :** aucune taille de pixel, de 4 à 16, ne ressort, avec ou sans LoRA (netteté entre 1 et 8). C'est ce qui a mené à la grille fine (étape 6) : la figure se réduit par moyenne, sans grille à lire.
- **Illustrious peint la grille la plus nette** (22 à 57), mais il tire le gobelin vers l'anime : silhouettes d'elfe, peau citron, ni ceinture d'os ni fioles, trois graines sur six inutilisables. Il est entraîné sur des tags : un prompt en tags n'a pas été essayé.

**Le propriétaire poursuit avec Z-Image et elusarca** (décision du 26/11/2026), **et en fait la recette de toutes les créatures** (décision du 27/11/2026, sur les essais du [plateau sans cadre](../../docs/possible_upgrades/27-11-2026_plateau_sans_cadre/27-11-2026_ennemis_sans_fond_ni_cadre_Opus5.html)) : `--libre --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8`. Sans le LoRA, le Gobelin sort en dessin vectoriel mignon, et le Kobold en aplats grossiers. Le réglage par défaut de `comfy_gen.py` reste SDXL : la recette se donne à chaque commande.

**Un premier essai, le 12/11/2026 : la taille de la toile.** Six graines du Squelette, à 1024 × 1536 puis à 832 × 1248, avec le même prompt et le même guide. Aucune des douze images n'a de membre en trop. Le bâton et l'écu au bras sortent sur trois images à la grande taille, et sur deux à la petite ; le fond est uni sur trois, puis sur quatre. La petite taille prend 48 secondes au lieu de 72. Sur cet échantillon, rien ne justifie de changer de taille.

**Le gabarit du prompt**, à compléter dans cet ordre :

> dark fantasy pixel art of a grim, menacing **[créature]**, **[vocabulaire du tier]**, **[orientation et geste]**, **[tenue, matière, état]**, **[arme ou attribut]**, full body, isolated on a solid flat uniform pale ochre background, no texture, **[phrase de palette]**, 16-bit, crisp pixels

**Les exclusions de base** (`--exclure`), à compléter selon le tier et la créature :

> halloween, cute, scenery, landscape, ground details, parchment, paper texture, grunge, textured background, vignette, gradient background, stains

- « grim, menacing » éloigne le résultat du monstre de fête foraine. **Une créature inoffensive par son brief s'en passe** (décision du propriétaire du 26/11/2026, sur le Slime, un blob sans geste) : on retire « grim, menacing », mais on garde « dark fantasy », pour rester dans le monde du jeu, et l'exclusion « cute », contre le chibi.
- Les exclusions « halloween, cute » retirent le ton enfantin.
- Les exclusions de texture gardent le fond uni, dont dépend le détourage.
- **`comfy_gen.py` ajoute les siennes tout seul,** devant celles-ci : le flou, le rendu 3D, la photo, le texte, les cadres, et « duplicate, multiple figures, cropped, cut off » pour une créature. On ne les répète pas dans `--exclure`.

**Le vocabulaire du tier**, une liste provisoire, complétée à chaque créature :

| Tier | Ajouté au prompt | Ajouté aux exclusions | Trouvé sur |
|:---|:---|:---|:---|
| 1 | (simple readable silhouette:1.3), (low detail:1.3), chunky simple shapes, flat colors, simple shading. Pas de « cartoonish » : sur une bête, il tire vers le dessin animé mignon. **Pour une créature anguleuse, « sharp angular shapes » à la place de « chunky simple shapes »** : « chunky » arrondit une bête fine jusqu'à la peluche (l'Araignée venimeuse, reprise le 02/12/2026) | highly detailed, intricate, detailed anatomy, chibi | Le Rat géant, en cours (validé comme point de départ le 13/11/2026) ; le Forçat, livré (21/12/2026), sous Z-Image avec « simple shapes » |
| 2 | (clean readable silhouette:1.2), (moderate detail:1.2), simple shapes, simple shading. Un cran au-dessus du tier 1 ; pas de « cartoonish », qui tire vers le mignon comme au tier 1 (décision du propriétaire du 29/11/2026, sous Z-Image). L'ancien vocabulaire, trouvé sous SDXL : (cartoonish stylized design:1.3), (low detail:1.2), chunky simple shapes, flat colors, simple shading | chibi, cartoonish, highly detailed, intricate | Le Squelette, recalé sur les index à `H7` (02/12/2026) ; le Rat alpha, le Zombie enragé, le Loup des ombres et le Golem d'argile, livrés (01/12/2026) ; le Voleur des cryptes et la Harpie, livrés (02/12/2026) |
| 3 | Sous Z-Image : clean readable silhouette, highly detailed, rich shading, et la matière en mots, propre à la créature (scarred skin texture, worn leather texture, chipped iron axe blades pour l'Orc) ; « clean readable silhouette » garde la lecture à la taille du sprite (décision du propriétaire du 29/11/2026, sur l'Orc). Sous SDXL : highly detailed, et la matière en mots : worn cloth texture, deep folds, frayed torn edges, highly detailed bones | cartoon, flat shading, simple shapes, mobile game, glossy | La Faucheuse (SDXL), l'Orc, en cours (29/11/2026) ; l'Orc recalé à `H8`, puis la Squelette faucheuse refaite sous Z-Image, puis l'Ogre bourrin (rough skin texture, rough bark texture, rusty iron chains), puis la Gargouille animée (rough stone texture, intricately carved stone, sharp chiselled details), puis le Chevalier déchu (worn steel texture, dented plate armour, frayed cloth), livrés (04/12/2026) ; le Nécromancien novice (coarse wool texture, frayed cloth, carved bone), puis la Sorcière des marais (tattered cloth, heavy cloth folds), livrés (05/12/2026) |
| 4 | Sous Z-Image : clean readable silhouette, highly detailed, intricate details, rich shading, et la matière en mots, comme au tier 3 (worn steel texture, cracked plate armour, flaking rust, frayed cloth pour le Chevalier spectral). **L'aura du tier haut s'écrit dans la matière de la créature, jamais en « aura » ou en « glow » autour d'elle,** qui peindrait un halo que le masque ne retire pas ; et ce qui doit bouger va au moteur (« ce que le Chevalier spectral a appris ») | cartoon, flat shading, simple shapes, mobile game, glossy, halo | Le Chevalier spectral, puis le Chaman orc (wrinkled skin texture, coarse fur texture, gnarled wood) et les Élémentaires de feu (cracked charcoal crust texture, sharp hard-edged flame shapes, forged iron) de givre (faceted ice texture, sharp ice crystals, shaggy white hoarfrost, hanging icicles) et de foudre (dark storm crystal texture, thick jagged frozen lightning bolts, forged iron), puis le Docteur de la peste (cracked waxed leather texture, stitched leather mask, tarnished brass), livrés (07/12/2026) ; le Geôlier (worn riveted iron texture, heavy wool cloth folds, tarnished brass), livré (21/12/2026) |
| 5 | Sous Z-Image : clean readable silhouette, highly detailed, intricate ornate details, rich shading, et la matière en mots, comme au tier 4 (engraved blackened iron, heavy embroidered fabric, dried parchment skin, carved bone pour la Liche mineure). **Un cran au-dessus du tier 4 par l'ornement :** « ornate » est ce que le tier 3 excluait (le Nécromancien novice) et ce que la forme haute gagne. L'aura s'écrit toujours dans la matière, jamais en « aura » ou en « glow » (décision du propriétaire du 12/12/2026) | cartoon, flat shading, simple shapes, mobile game, glossy, halo | La Liche mineure, livrée au premier tour, puis le Bourreau (worn stitched leather texture, engraved dark iron, tarnished brass, scarred skin texture) et le Cavalier de la mort (blackened steel with worn grey edges, fine gold filigree, worn leather), livrés (13/12/2026), puis le Golem runique (polished terracotta texture, engraved clay, weathered carved stone), livré (14/12/2026), puis le Démon enchaîné (tough leathery skin texture cracked at the joints, ridged horn texture, engraved blackened iron), livré (15/12/2026) |

**La phrase de palette ne colore que le corps et ses ombres, jamais la tenue.** Des couleurs citées sans dire sur quoi les poser habillent la créature : « teal greys » a donné au Squelette un haillon sarcelle pendant six tours, malgré l'exclusion des capes. Celle du Squelette : « muted cold colors, old ivory bones with cold slate blue shading and deep navy blue shadows, sparse warm rust accents ». La couleur de la tenue s'écrit avec la tenue, d'après le bloc 4 du brief.

**La pondération `(mots:1.3)`** donne plus de poids à un passage du prompt, dans la syntaxe de ComfyUI ; de 1.2 à 1.4 suffisent. Elle fait venir un élément que le générateur oublie, comme l'équipement du Squelette. **Le piège :** elle renforce aussi chaque adjectif du passage, et « large » a rendu les écus géants. La taille d'un objet se règle par le guide, jamais par un adjectif. **Sous Z-Image, la pondération ne joue pas :** `comfy_gen.py` retire les poids du prompt (`plain`), parce que son encodeur lit des phrases ; seuls comptent l'ordre et la tournure. Le Squelette l'a montré (29/11/2026) : « (… holding a rusty sword …:1.4) » n'a rendu qu'une lame grise tachée ; la rouille n'est venue qu'écrite en phrase, « the blade covered in orange rust and flaking corrosion ».

**Le geste et l'orientation du brief s'écrivent aussi en mots,** par exemple « front view, facing the viewer » ou « wide stance, leaning forward toward the viewer ». **On n'exclut jamais une orientation ni une pose :** une créature peut prendre n'importe quelle pose, et c'est le guide qui la tient. **L'exception, sans guide** (décision du propriétaire du 13/11/2026) : pour une créature non humanoïde, rien ne tient la pose. On peut alors exclure les poses que le générateur met à la place de celle du brief. Le Rat géant sortait dressé sur ses pattes arrière, comme un ours-garou, sur cinq images sur six : « standing, upright, bipedal ». On commence par pondérer la pose voulue dans le prompt, et l'exclusion ne vient qu'ensuite. Les prompts du Squelette et de la Faucheuse datent d'avant cette règle : ils excluent encore « profile, side view » ou « front view, standing still ». On ne les recopie pas tels quels.

**La façon de tenir une arme ou de se tenir ne s'obtient pas par le texte.** Le prompt place les objets, pas le geste : c'est le rôle du guide. On ajoute aux exclusions les objets que le générateur substitue volontiers à l'arme voulue (un bâton à la place d'une arme à long manche, par exemple), et « multiple weapons, extra blades » s'il en ajoute.

**Si le fond n'est pas uni, le code l'aplatit,** avec `fond_uni.py`. Le générateur peine à tenir un fond uni, et insister dans le prompt déforme le reste : l'écu du Squelette s'est allongé. L'outil traite un fond d'un ou deux tons, comme un fond ocre posé sur un sol bleu.

**Si le fond est taché, le modèle de détourage prend le relais.** `python comfy_masque.py <figure.png> <masque.png>` demande à ComfyUI le masque de la créature (BiRefNet), et `creature_detour.py --masque` le prend à la place du détourage par le code. Essayé le 13/11/2026 sur quatre fonds que le générateur n'avait pas tenus :
- **des taches en nuage :** le code laisse des éclats de fond autour de la créature, même après `fond_uni.py` ; le modèle la détoure proprement ;
- **un sol d'un autre ton :** `fond_uni.py` et le modèle réussissent tous les deux ;
- **un halo,** un grand disque clair derrière la créature : ni l'un ni l'autre ne le retire. On change de graine.

Le modèle retire le plus souvent l'ombre peinte au sol, que le code garde.

**Une graine ne se garde qu'une fois un design validé,** pour en voir d'autres possibilités par petites modifications. Ce choix n'est pas encore la validation finale de l'étape 7. Jusque-là, chaque tour repart de graines neuves : le guide porte la composition, et le prompt s'affine avec le brief. Une graine gardée trop tôt fige sa composition avec ses défauts : relancée avec un prompt modifié, elle la garde au point d'ignorer « facing the viewer ». Avec une autre taille de toile, elle ne garde rien.

**Deux façons de faire varier un design validé :**
- **Plusieurs prompts sur sa graine,** chacun changeant une chose : six bâtons et écus de styles différents, pour le Squelette. `comfy_gen.py` nomme ses images par préfixe, graine et denoise : `--nom` donne à chaque prompt son propre nom d'image, sinon elles s'écrasent.
- **L'img2img :** l'image retenue devient l'image de départ. On la copie en `<préfixe>_base.png`, à côté des guides de pose et de contours, puis on génère avec `--creature --guide base`, un denoise de 0.6 à 0.7 et des graines neuves. La composition reste, les détails changent.

**Sans guide, pour un brief ouvert ou une créature non humanoïde.** On commence par explorer en génération libre (`--libre --creature` : 1024 × 1536, avec le LoRA à 0.8), avec le même gabarit et le même nombre d'images par tour. On part général, le type de créature et le ton, puis on précise à chaque tour ce qu'on a aimé. Pour une créature humanoïde aussi, le guide ne se trace que si la pose voulue ne sort pas (étape 1) : le Gobelin et le Kobold sont sortis sans guide, sous Z-Image. Pour une créature non humanoïde, on trace son guide en contours dès que la pose voulue ne sort pas, ou dès qu'une référence la fixe (étape 2) : la génération libre trouve l'espèce et les couleurs, rarement la posture.

**L'équipement, ce que le Gobelin a appris** (25/11/2026) :
- **Un objet tenu se lie au sujet, dans la même parenthèse pondérée :** `(small feral goblin holding a short steel dagger:1.4)`. Posée à part, en fin de prompt, la dague n'est venue sur aucune des trente images du premier essai ; liée au sujet, elle vient sur les six.
- **Un mot d'archétype apporte son costume.** « goblin rogue » donne la dague, mais aussi la tunique, le baudrier et les bottes du voleur ; les exclure ne fait que les réduire. « feral goblin » garde la dague et rend le torse nu et le pagne. On choisit le mot d'archétype pour ce qu'il habille, pas seulement pour ce qu'il tient.
- **Le générateur rend une lame plus longue que demandé** (« short dagger » sort en épée courte) : on la raccourcit ensuite par le code.
- **Une retouche de zone qui est surtout du fond efface ce qui est fin :** l'avant-bras qui devait tenir la dague, la pointe d'une lame. Le générateur y remet du fond. Les petits détails (un poison sur une pointe, une goutte, une ébréchure, une corne à retirer) se posent par le code, sur une copie, et ne repassent pas par une retouche, même légère : à 0.4, elle les défait encore.
- **Une figure de face se retourne en miroir** pour mettre l'arme dans la main que veut le brief : rien d'autre ne change.

**Ce que le Squelette a appris** (29/11/2026) :
- **Une couleur se règle par le code quand le reste est bon.** Le propriétaire a gardé la rouille de la v2, mais plus terne, plus brune qu'orange. Une nouvelle tournure du prompt aurait bougé d'autres détails (les autres variantes de la même graine avaient changé les genoux et les tibias) : la rouille a été ternie par le code, sur une copie, dans une boîte autour de l'épée, la main exclue, par la teinte et la saturation (l'orange glisse vers un brun à 22°, sa saturation et sa clarté baissées), à trois forces montrées au propriétaire. Le réglage retenu s'écrit au brief, dans « Après la génération ».
- **Une créature claire se génère sur un fond gris moyen,** pas sur l'ocre pâle du gabarit, que des os ivoire risquent d'imiter au détourage. Le fond gris a tenu sur les six images du premier tour, et BiRefNet l'a retiré proprement.

**Ce que l'Orc a appris** (29/11/2026) :
- **Sous Z-Image, le sens d'une arme s'écrit en phrase.** « battle-ready guard stance » a rendu six orcs debout, les haches dressées de chaque côté ; « holding both axes low at his sides with the axe heads pointing down toward the ground » les a baissées sur quatre images sur six. La phrase oriente l'arme, pas le corps : la pose est restée droite et symétrique. Le paragraphe plus haut, qui renvoie le geste au guide, date de SDXL.
- **Un trait trop grand se réduit sur la même graine, par une phrase qui le compare.** « two small short tusks » a rendu des défenses deux fois plus courtes ; « small tusks no longer than his teeth » a aussi ouvert la bouche en grimace, dents serrées, et c'est cette variante que le propriétaire a retenue. Changer la taille d'un trait du visage peut changer l'expression : on le montre en variantes.
- **Un petit accent de couleur peut perdre sa teinte à la grille.** Réduits à 24 couleurs, les yeux rouges de l'Orc virent au brun-orange : quelques pixels pèsent peu dans le choix de la palette. Si l'accent compte, il se reprend à la main (étape 9).

**Ce que le Paladin a appris** (29/11/2026), le premier héros :
- **Une référence de style du propriétaire se décrit en mots au brief,** pièce par pièce, et chaque pièce se confirme au bloc qui la touche. Le Paladin est sorti de face, en croisé, l'épée et l'écu du bon côté, sur six images sur six dès le premier tour.
- **Une cape écrite blanche traîne au sol.** Les trois tournures du tour 3 l'ont évasée de chaque côté des pieds ; elle élargit l'appui. Une cape aux mollets s'écrit si la traîne gêne.
- **Sans or, l'ornement ne vient que sur l'écu.** Les bordures dorées de la référence dessinaient l'armure ; en acier seul, « engraved », « etched » et « filigree » ne gravent que l'écu.
- **Le héros se juge à sa propre taille :** `creature_arc.py --heros` pose un PNG du héros, sans ombre, rogné à sa silhouette, à un pixel d'écran par pixel. Le Paladin, refusé à 268 pixels parce qu'il paraissait plus petit que l'Orc, a été retenu à 330, `H8`, sur une planche de quatre hauteurs : c'est de ce choix que sont nés les index des tailles.

**Ce que la Mage a appris** (29/11/2026), le deuxième héros :
- **Un personnage féminin sort décolleté sous Z-Image, quoi que dise le prompt.** « closed at the chest » n'a rien fermé : quatre images sur six du premier tour, puis toutes les variantes, gardaient un décolleté, et le propriétaire a retenu l'une d'elles. Un col fermé s'écrit par la pièce qui le ferme (« a high-necked closed leather bodice »), à essayer sur une graine retenue ; sinon, c'est une retouche à la main.
- **Changer une pièce peut en changer une autre.** La phrase du chapeau pointu, au tour 2, a aussi remplacé la jupe courte et les cuisses nues de 866258 par un pantalon et des bottes : on regarde toute l'image, pas seulement la pièce visée.
- **Des variantes d'une image retenue s'obtiennent en img2img sous Z-Image :** l'image copiée en `.work/<préfixe>_base.png`, puis `python comfy_gen.py .work/<préfixe> "<son prompt>" --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --guide base --pose 0 --edges 0 --depth 0 --denoise 0.65 --graines 6 --nom <nom>`. À 0.65, la pose, le bâton, la cape et le grimoire restent sur les douze images ; les cheveux, le corsage, les lèvres et l'éclat de la flamme changent.
- **Deux images finalistes se départagent dans l'arc, sans régénérer :** chacune passe par le masque, la grille au gabarit et le contrôle, dans `.work/`, et le propriétaire choisit sur scène. C'est ainsi que la Mage B a été retenue, pour sa flamme qui ressort sur les trois décors.
- **Un bâton haut et fin ne fait plus qu'un ou deux pixels de large** à 330 pixels : 74 pixels en trait d'un pixel sur la Mage, contre 8 sur le Paladin. Il se lit encore, mais c'est le premier trait à surveiller.

**Ce que le Berserker a appris** (29/11/2026), le troisième héros :
- **Sous Z-Image, une arme sur l'épaule va du côté que le générateur choisit.** La grande hache est sortie sur l'épaule droite du personnage sur les vingt-quatre images des trois premiers tours, alors que le brief la voulait à gauche. Les tours suivants ont écrit les armes de ce côté-là exprès, et la figure retenue a été retournée en miroir (étape 3, « Une figure de face se retourne en miroir »).
- **Une hache tenue basse pend volontiers de la ceinture.** « held low in his right hand » n'a mis la petite hache au poing que sur trois images sur six ; ailleurs, elle était au sol, ou pendue en diagonale à la ceinture, le poing vide à côté. Une phrase qui serre le poing et fait pendre l'arme (« gripping a short hand axe in his clenched left fist, the short axe hanging straight down along his left thigh ») l'a tenue sur les trois tournures d'une graine retenue, mais sur trois graines neuves sur neuf seulement. Le guide en contours, l'esquisse proposée par le propriétaire, reste la suite si les mots ne suffisent pas.
- **Une référence trapue tire vers le nain,** même avec « tall » : quatre graines neuves sur neuf sont sorties courtes sur pattes.
- **L'img2img à 0.65 garde encore la composition** (quatrième tour), et le propriétaire a retenu la variante au visage le moins féroce de la planche : on montre toute la planche, sans trier.
- **Le roux de la barbe et le rouge du pantalon restent distincts à 24 couleurs,** l'un corail, l'autre brun : la crainte du bloc 4 ne s'est pas vérifiée.

**Ce que les héros de dos ont appris** (30/11 au 03/12/2026), le Paladin, la Mage et le Berserker vus de dos pour le combat ([notes de la Mage](../sprites/heros/mage/dos/mage_dos_notes.md), [du Berserker](../sprites/heros/berserker/dos/berserker_dos_notes.md)) :
- **L'orientation se dit en phrase, et elle tient :** « seen from behind, back view, his back turned to the viewer, facing away from the viewer toward the distance, the back of his head and helmet toward the viewer » a donné six dos sur six au premier tour, pour les trois héros. Les côtés des armes s'écrivent par l'image (« on the right side of the image »), pas par la main seule.
- **De dos, le générateur réinvente ce que la face ne montre pas :** une capuche à la place d'un haut col, une bandoulière, une cape aux mollets. On compare le dos retenu à la face, côte à côte, pièce par pièce, avant d'aller plus loin ; le propriétaire choisit les écarts à corriger.
- **L'img2img change les détails, pas la pose ni la silhouette :** à 0.65 puis 0.75, ni la capuche de la Mage, ni le bras pendant du Berserker n'ont bougé, ni la bandoulière n'est partie. **Une esquisse peinte par le code puis repeinte à 0.6** l'a fait sur les trois graines à chaque fois : le haut col et la cape jusqu'au sol de la Mage, le bras levé du Berserker, le poing serré sur le manche. À 0.5, la jointure de l'esquisse reste.
- **Une pièce qui doit ressembler à la face se greffe depuis la face :** le bâton de la Mage, découpé par le masque de la figure de face, retourné en miroir et mis à l'échelle, puis la main de dos remise par-dessus ; le tronçon que la main de face cachait se comble avec le fût voisin, raccordé en biais.
- **Une couleur posée par le code se pose franche :** la peinture de guerre du Berserker, mêlée à un peu de peau, se confondait à 24 couleurs avec les ombres brunes des muscles, qui viraient au rouge sur tout le dos. Un rouge pur, plus cramoisi, a gardé les ombres brunes. On vérifie toute retouche de couleur sur le sprite à la grille, pas sur la figure.
- **Ce qui passe sur la nuque se lit de dos :** un manche porté derrière la tête, caché par les cheveux, semble passer devant le visage ; il se prolonge par-dessus, avec une ombre portée.

**Ce que le Rat a appris** (30/11/2026), le premier quadrupède sur la grille fine :
- **Sous Z-Image, un quadrupède sort de trois quarts profil** sans qu'on le demande : « three-quarter front view from slightly above, facing the viewer » a rendu six rats tournés vers la gauche. **Une phrase d'orientation, juste après le sujet, l'a mis de face sur les six :** « seen from the front and slightly above, the rat walks straight toward the viewer with its head and face pointing directly at the viewer, its body foreshortened behind its head ». Aucun guide n'a été nécessaire, à la différence du Rat géant sous SDXL.
- **Vue de face en plongée, une queue posée au sol derrière la bête se dessine au-dessus d'elle :** c'est la perspective, pas un oubli du générateur. Trois tournures (« trailing low along the ground », « lying flat on the ground », « dragging on the ground ») l'ont laissée dressée, et deux sur trois l'ont doublée. Elle compte dans la hauteur : sur le Rat, près de la moitié. Une queue enroulée devant, au sol près des pattes, est la piste pour une silhouette plus basse ; elle n'a pas été essayée.
- **Une carrure maigre ne vient pas par les adjectifs :** « lean wiry, hunched arched back » n'a rien changé ; écrite dans le sujet, en tête (« skinny gaunt sewer rat … with a thin bony body, a sharply arched spine and a narrow head »), elle n'a porté que sur deux images sur six. Le propriétaire a retenu un rat rond.
- **La plus petite créature fixe l'échelle de son tier.** Le Rat à `H1` paraissait une souris à côté des sprites faits avant les index ; le propriétaire a gardé `H1` et recalé les voisins sur lui, depuis leurs figures, sans régénérer : rejouer l'étape 6 à plusieurs tailles et comparer des jeux entiers dans l'arc suffit. Un ennemi de demi-place se contrôle en paire : deux sprites côte à côte, le second en miroir, réunis en un PNG à une seule place de `creature_arc.py`.

**Ce que le Slime de givre a appris** (30/11/2026), le premier slime élémentaire :
- **Une silhouette de famille se reprend en mots, sans l'image** (B44) : la goutte, la base en lobes, les deux yeux sans bouche du Slime, écrits en tête du prompt, ont donné six slimes de la famille. Mais, comme au Slime, quatre sur six sont sortis plus hauts que larges : la forme basse ne tient qu'une graine sur six, et se garde dès qu'elle sort.
- **Un bord de glace s'écrit comme un objet posé au sol :** « with a thin rim of ice » n'a rien donné ; « frozen at their edges into a thin ring of ice around it » a posé un anneau de glace autour du pied, sur la même graine. **BiRefNet le garde avec la créature,** sans tache du fond : il tient lieu d'ombre peinte. Il prend la largeur de la boîte, et le corps s'y réduit d'environ un tiers ; le propriétaire l'a gardé ainsi, à `L1`.
- **Un fond ocre pâle va à une créature blanche et bleue :** le détourage n'a rien laissé du fond.

**Ce que le Slime de braise a appris** (01/12/2026), le deuxième slime élémentaire :
- **Une croûte « qui couvre » le dos devient une coque :** « its rounded top and back covered in a dark charred crust » a donné, cinq fois sur six, une coque de roche autour d'un visage creusé : une pierre qui abrite un feu, plus une gelée. « its glossy jelly showing everywhere, with only a few thin patches of crust on its rounded top » a ramené la gelée sur trois graines sur six. Une matière posée sur une créature s'écrit en plaques, la créature visible partout ailleurs.
- **Sous Z-Image, nommer le feu l'allume, même pour l'exclure :** « glowing » sur les charbons et les braises a peint du feu dans le bas du corps, et « no fire inside it » a donné des flammes franches. Ce qui a éteint le corps, sur la même graine, c'est de dire où est la lumière : « the light only in the thin cracks of the crust, the body itself dark and unlit ». Une couleur chaude se décrit par la matière qui la porte, jamais par la flamme.
- **Un anneau de charbons tient lieu d'ombre peinte, comme l'anneau de glace :** BiRefNet le garde, avec ses cendres et quelques cailloux détachés ; il prend la largeur de `L1`, et le corps s'y réduit. Un fond gris pâle froid va à une créature rouge et noire : le halo clair du générateur ne laisse rien au masque.

**Ce que le Slime d'orage a appris** (01/12/2026), le troisième slime élémentaire, refait une fois de zéro :
- **« storm cloud » appelle toujours un nuage détaché, même sous un guide :** dix-huit images sur dix-huit, guidées ou non, ont posé un nuage au-dessus du slime, ou un anneau qui lui donnait une forme de gâteau à étages. Ce qui a marché, c'est de retirer le mot et de mettre l'orage dans la matière : « its glossy dark violet-indigo jelly holding darker swirls rolling under its surface like a stormy sky ». Un élément qui se lit comme un objet à part s'écrit comme la matière de la créature.
- **Un guide en contours donne un rendu en aplats :** sous lui, la gelée a perdu ses reflets et pris un trait de contour, distinct des trois autres slimes, faits en génération libre. Une créature qui rejoint une famille se fait comme elle ; le guide ne se trace que si la génération libre ne sort pas la forme.
- **La forme d'un détail ne change pas par les mots sur une graine gardée :** trois variantes de 755136 sur le dessin des veines (« jagged zigzag veins with sharp angles », « forked zigzag lines branching », « broken zigzag lines with sharp corners ») ont gardé leurs courbes. Le seed fixe le dessin ; les mots y changent la matière et les couleurs. Une forme qu'on veut autre se cherche sur d'autres graines, ou se retouche.
- **Une flaque peinte claire disparaît au masque :** BiRefNet l'a prise pour du fond, à la différence des anneaux de glace et de charbons, plus sombres et plus nets. L'ombre des pieds (`--pieds`) en tient lieu.
- **La taille se prend sur la mesure que la famille partage :** à `L1`, ce slime plus haut que large faisait 120 × 137, le plus haut des quatre. Le Slime, le givre et la braise font tous 120 de haut ; à `H1`, il fait 105 × 120 et rejoint la famille. Pour une créature qui s'ajoute à une famille, on compare d'abord la hauteur ou la largeur commune, puis on choisit l'index sur elle.

**Ce que l'Araignée venimeuse a appris** (01/12/2026), la première créature à huit pattes :
- **« from the front and slightly above » met une araignée à plat, vue de dessus :** six images sur six, l'abdomen au-dessus de la tête, les pattes en étoile, comme un spécimen épinglé. « seen from the front at the viewer's eye level, the spider crouches low to the ground facing the viewer, its head, eyes and fangs toward the viewer, its round abdomen rising behind its head » a mis la tête devant l'abdomen, tournée vers le spectateur ; la vue reste un peu plongeante.
- **Le compte des pattes est un tirage, et c'est le propriétaire qui le fait.** « eight legs », écrit en total, a donné une paire en trop aux tours 2 et 3 (cinq pattes de chaque côté sur la graine gardée) ; écrit par côté (« four long legs on each side of its body », « four on the left and four on the right »), une seule graine sur six en avait huit. L'agent en comptait huit sur trois images, même en gros plan : des pattes qui se croisent ne se comptent pas à l'œil sur une planche. Pour une créature à beaucoup de membres, le propriétaire compte, et l'on garde la graine qui a le bon compte ; le reste se corrige sur elle.
- **Sur une graine gardée, un motif de surface change par les mots, un visage non.** Les chevrons de l'abdomen ont pris trois formes sur trois tournures, mais toute l'araignée a bougé avec eux ; le visage, deux yeux ronds et un groin, est resté sur trois tournures (« no nose, no mouth, no face »…). Il a été corrigé à la main sur une copie de la figure (étape 4) : recouvert de la couleur de la tête, puis huit yeux peints en ellipses par PIL. Réduits au cinquième par la grille, des ronds lisses deviennent des points nets.
- **Une ombre sous la rangée la plus basse fait flotter une bête vue en plongée :** ses pattes finissent à plusieurs hauteurs (108, 125 et 147 pour l'Araignée), et seule la paire avant touche l'ombre. `--pieds` la remonte entre les pattes, mais de 11 pixels au plus, `MARGE` moins un : la créature ne peut pas descendre plus bas sous la ligne de sol. Une vue de face à hauteur d'yeux, les pieds sur une même ligne, éviterait la question.

**Ce que le Corbeau charognard a appris** (01/12/2026), le premier oiseau, et la première créature en vol :
- **Un oiseau sort de profil, comme un quadrupède :** « turned three-quarters toward the viewer, its head and its eye facing the viewer » a donné six corbeaux de profil ou de trois quarts profil. La pose de face est venue avec le vol : « seen from the front at the viewer's eye level, the crow hovers just above the ground facing the viewer, its chest and head toward the viewer, its two wings spread wide open to the left and to the right as if flapping » a mis quatre corbeaux sur six de face, les ailes ouvertes et symétriques. Pour un oiseau de face, les ailes ouvertes sont la pose naturelle.
- **Ailes levées, la hauteur décide :** des ailes ouvertes vers le haut font l'oiseau presque aussi haut que large (156 × 150 à `H2`) ; la largeur prévue (`L3`, `L4`) ne bornait rien. On mesure la figure avant de choisir laquelle des deux tailles l'emporte.
- **Une créature en vol n'a pas d'ombre détachée :** `creature_grille.py` pose l'ombre sous la rangée la plus basse, ici le bout de la queue, où l'oiseau paraît debout sur elle ; ou nulle part. Le propriétaire a retenu `--sans-ombre`, qui se lit comme un vol bas. Une ombre posée plus bas que la créature demanderait une option neuve de l'outil.
- **Les « reflets » sortent en tirets :** « a faint dark blue-green sheen » a donné, sur une variante, des traits blanc et bleu-vert vif isolés, qui seraient devenus des pixels parasites ; ils se nettoient sur une copie de la figure (étape 4), par la couleur médiane autour. Un noir mat se lit, sur le donjon et le cimetière, par le bord des plumes et par l'accent clair des yeux.

**Ce que le Rat alpha a appris** (01/12/2026), la première créature de tier 2 sur la grille fine, et la forme haute d'une famille :
- **Sous Z-Image, une carrure de bête ne s'écrit pas avec des mots d'anatomie humaine.** « muscular », « broad shoulders » et « head held high on a thick muscular neck » ont donné, sur six images sur six, une musculature de culturiste : un torse de gorille derrière une tête de rat, un homme-rat debout, des bras de gorille. « a real animal with a rat's body low to the ground on four short legs » a ramené le rat rond que Z-Image dessine par défaut, sans cou, comme le Rat. Trois tours n'ont pas trouvé l'entre-deux ; le propriétaire a gardé le rat rond de la famille, et l'alpha s'en distingue par sa crête, sa taille et son rictus.
- **Une forme haute se distingue par un trait de silhouette, posé sur une graine gardée.** « a mane of bristling dark fur on its nape and upper back » ne sortait pas sur un rat rond ; sur la graine retenue, « a crest of long spiky black fur bristling up from the top of its head down its back, like raised hackles » a dressé une crête de piques sans rien changer d'autre. C'est elle qui sépare le chef des Rats, dans l'arc, au premier coup d'œil.
- **Sur une graine gardée, un grand geste change la composition, un petit non.** « its head raised high and its mouth wide open, squealing a call to its pack » a assis le rat sur son arrière-train, avec des crocs de carnassier ; « its jaws gaping open in a loud screech » l'a élargi ; « its mouth open in a snarl » n'a ouvert que la gueule. Le propriétaire a retenu le rictus.
- **Des cicatrices écrites ne sortent pas, ou sortent en taches :** une graine sur dix-huit les a peintes, et sur une variante elles ont semé des taches orange sur tout le corps. Réduite au cinquième par la grille, une cicatrice doit faire au moins 15 pixels de large dans la figure pour se lire encore. Le propriétaire s'en est passé ; à défaut, elle se pose par le code, sur une copie (étape 4).
- **Une forme haute se contrôle avec sa famille autour d'elle :** le Rat, l'alpha et le Rat en miroir, à 8 pixels l'un de l'autre, pieds alignés, réunis en un PNG à une seule place de `creature_arc.py`, comme la paire du Rat. À `H3`, une fois et demie le Rat, l'alpha se lit comme le chef ; seul au fond de l'arc, il a la hauteur du Gobelin.
- **Un pelage noir est juste sur le donjon :** il ne s'y tient que par ses reflets bleutés et le bord de sa crête. La forêt et le cimetière le portent sans peine.

**Ce que le Zombie enragé a appris** (01/12/2026), le premier mort-vivant de chair :
- **« zombie » se décrit presque seul sous Z-Image :** les six images du premier tour sont des zombies en pied, de face, sans membre en trop ni arme. Mais « wiry sinewy body » a dessiné des abdominaux d'athlète sur quatre, et trois visages sont sortis en tête de mort, nez rongé : un mort-vivant de chair côtoie le Squelette, et son visage se surveille dès le premier tour.
- **Une couleur d'accent peut venir de la graine, pas du prompt.** Les yeux sont devenus jaunes quand la charge a changé la composition, puis le sont restés sur les trois variantes suivantes, malgré « milky white eyes without pupils ». Le propriétaire les a gardés ; le prompt en cours dit désormais le jaune (« ce que le Kobold a appris »).
- **Une seule couleur vive, écrite une fois et posée sur un seul objet, ne déteint pas :** « dark murky green slime oozing from the corners of its mouth » a mis la bave verte du Poison sans verdir ni la peau ni le fond, sur les trois tournures. C'est l'envers de la mise en garde du gabarit : le vert du poison écrit trois fois.
- **Deux fois sur deux au tier 2, le propriétaire a retenu le geste le plus retenu d'une planche** : le rictus du Rat alpha, le zombie « prêt à charger » plutôt qu'en pleine course. La pleine course avait changé le pantalon en pagne. Une planche de gestes se fait du plus ample au plus retenu, sur la même graine.

**Ce que le Loup des ombres a appris** (01/12/2026), le premier quadrupède debout de face :
- **La tournure de l'Araignée vaut pour un quadrupède :** « seen from the front at the viewer's eye level, the wolf stands on all four legs facing the viewer, its head and face pointing directly at the viewer » a mis six loups de face, à hauteur d'yeux, dès le premier tour ; aucun chien, aucun loup-garou, alors qu'un loup est le cas d'école du chien qui s'invite. Les six graines se ressemblaient beaucoup.
- **Sur une graine gardée, une pose qui change la hauteur du corps double la créature au lieu de l'abaisser :** « crouches low on its front legs, ready to spring » a posé une seconde tête de loup sous la première, entre les pattes avant ; les deux variantes debout ont gardé la composition. Une pose basse se cherche sur des graines neuves, ou sous un guide. Le propriétaire a gardé l'image du tour 1, sans geste.
- **Debout et de face, un quadrupède élancé est deux fois et demie plus haut que large :** la hauteur décide toujours, et la largeur du brief ne borne rien. À `H4`, le loup ne faisait que 83 pixels de large et paraissait plus frêle que le Rat alpha ; le propriétaire l'a validé à `H5`, sur une planche qui comparait les deux hauteurs dans l'arc, sans régénérer.
- **Un masque peut garder un filet du fond dans une fente étroite** (entre deux pattes) : il se retire sur le masque, par le code, dans un petit rectangle et par le ton du fond seul, et le masque de BiRefNet d'origine se garde dans `.work/`. La figure ne change pas.
- **Un noir se perd sur le cimetière plus que sur le donjon :** les reflets gris-bleu écrits au prompt tiennent le donjon ; le sol bleu nuit du cimetière les avale, et seuls les yeux ambre et le bord des oreilles détachent le loup.

**Ce que le Golem d'argile a appris** (01/12/2026), la première créature de matière :
- **« golem » donne un corps d'ogre sous Z-Image :** six lutteurs ventrus aux visages humains, sourcils froncés, nez et bouche, malgré « a barely shaped face with two hollow dark eye holes and a slit for a mouth » et sans aucun mot d'anatomie humaine. La matière, elle, sort bien dès le premier tour : les galets enfoncés, les craquelures, les racines, le glyphe au front.
- **Sur une graine gardée, une phrase sur une zone en chasse les autres détails de la même zone :** les trois tournures du visage ont creusé les yeux en trous noirs, mais gardé le nez (« no nose » ne le retire pas, comme le visage de l'Araignée) et effacé le glyphe du front sur les trois. Le propriétaire a gardé l'image du tour 1.
- **Un petit objet écrit « pris dans » la créature pousse au sol :** « one tuft of grass caught in the clay » a mis des touffes d'herbe autour des pieds, sur la plupart des images. BiRefNet en garde des brins détachés ; **le masque se nettoie en ne gardant que sa plus grande région d'un seul tenant**, par le code, le masque d'origine gardé dans `.work/`. C'est sûr tant que la créature est d'une seule pièce : une aile ou une arme détachée y passerait aussi.
- **Une couleur chaude se détache des trois décors,** même du sentier brun de la forêt, dont l'argile ne diffère que par la clarté : la crainte du bloc 4 ne s'est pas vérifiée.

**Ce que le Voleur des cryptes a appris** (02/12/2026), neuf tours et un brief refait :
- **Une référence du propriétaire refait le brief, bloc par bloc.** Après quatre tours, le propriétaire a donné une illustration : le pilleur de tombes est devenu un bandit des ombres. L'agent décrit ce qu'elle montre, et chaque bloc se reprend avec sa porte. La référence donne l'allure ; elle n'entre pas dans la génération et ne se copie pas. Une épingle Pinterest s'ouvre dans le navigateur intégré derrière la fenêtre de connexion : l'adresse de l'image se lit dans la page.
- **Les détails d'une figure aimée passent dans les mots.** Décrire pièce par pièce ce que montre une graine (sa tenue, sa ceinture, ses brassards) les fait revenir sur six graines neuves sur six, puis neuf sur neuf. C'est le moyen de changer de graine sans perdre un design.
- **De trois quarts, sans guide :** « three-quarter view facing left » a tourné six graines sur six au tour 5, mais cinq sur neuf seulement quand le prompt s'est allongé. Le propriétaire l'a choisi pour cet ennemi, contre la vue de face par défaut.
- **La longueur d'une lame :** liée au sujet, une dague devient épée (tour 2) ; écrite après la tenue, elle reste dague, la plupart du temps. Même là, deux tournures sur trois l'ont encore allongée (tour 9).
- **Une prise inversée ne s'obtient pas par les mots.** « reverse grip », « upside down, fist above the guard », « icepick grip » : sur une graine gardée, la main ne change pas (tour 7). Sur neuf graines neuves, une seule la réussit (tour 8). **Deux armes doublent le risque d'une main fausse ;** le propriétaire l'a réglé par le design : une seule arme, l'autre main vide (tour 9).
- **« empty » ne vide pas un fourreau :** le générateur y range une lame, sur toutes les images.
- **La repeinte d'une zone ne se mêle pas à une figure Z-Image.** Z-Image ne fait pas de retouche, et SDXL peint des pixels bien plus gros : la main repeinte sortait floue et en pavés, sur trois graines sur trois. Une petite correction se fait au pixel sur le sprite. Pour retirer un objet, on recopie la matière voisine le long de sa direction (142 pixels pour une poignée). Le propriétaire a préféré de nouvelles graines.
- **Une créature noire se tient par un cran plus clair :** le pantalon gris-violet a gardé les jambes lisibles sur le donjon, où une version toute noire se perdait.

**Ce que la Harpie a appris** (02/12/2026), la harpie du mythe, six tours :
- **Le corps se décrit, le mot ne suffit pas.** « harpy from greek myth », suivi aussitôt d'un corps d'oiseau de proie emplumé jusqu'au cou et d'une tête de vieille femme, a donné la harpie du mythe sur six graines sur six dès l'étalonnage : ni buste, ni bras, ni femme ailée.
- **Tout mot sur le nez en fait un bec.** « hooked », puis « crooked », « long », « big » : un bec sur toutes les images, petit ou entier. « a human nose and thin human lips » ôte le bec, mais la graine gardée fait du visage un crâne, le nez en trou sombre (tours 3 à 5) ; « sunken eyes » y pousse. Seules des graines neuves ont donné de vrais nez humains, deux sur six. Le propriétaire a retenu une graine au petit bec, et refusé le nez repeint au pixel : le bec va avec la créature du mythe.
- **Sur une graine gardée, changer les ailes change le visage,** sur trois variantes sur trois : le geste et le visage ne se règlent pas séparément sur la même graine.
- **« half spread open and raised » a fait pousser une tête d'oiseau au sommet de chaque aile** ; « spread wide open and raised high » les dresse en V au-dessus d'elle. Le propriétaire a choisi des ailes levées.
- **Des ailes levées rendent la créature plus haute que large :** le bloc 2 attendait l'inverse ; c'est la hauteur qui a décidé dans la boîte `H4 × L5`.
- **À 24 couleurs, deux tons clairs voisins se fondent :** les cheveux gris cendre sont passés dans le crème de la collerette.

**Ce que la reprise du Squelette a appris** (02/12/2026), depuis sa figure, sans régénérer :
- **Une arme levée compte dans la hauteur.** À `H6`, la boîte du Zombie et du Voleur, l'épée levée prend le haut des 270 pixels : le crâne n'arrive qu'à hauteur de leur tête, et le corps maigre paraît plus menu. Un cran au-dessus, `H7`, l'a mis à égalité ; le propriétaire l'a validé ainsi. Une créature qui lève son arme se juge à son crâne, pas au bout de sa lame.

**Ce que la Squelette faucheuse a appris** (04/12/2026), refaite sous Z-Image, la première forme de tier 3 d'une famille :
- **Sous Z-Image, la phrase d'une arme la place, pas le geste.** « raising a huge scythe high above its head with both bony hands, ready to swing » a rendu six faux tenues debout comme un bâton ; « with both arms raised above its head, both bony hands gripping the shaft together, the huge scythe swung back over its shoulder » les a levées sur six images, mais à l'horizontale au-dessus de la tête, comme une haltère, la pose droite et symétrique. Une faux armée pour faucher n'est sortie sur aucune des douze.
- **Un guide OpenPose sous Z-Image fait perdre le pixel art.** La pose (0.85) et la faux en contours (0.55) ont tenu le geste sur six images sur six, mais toutes sont sorties en peinture floue et fumeuse, la robe dissoute en fumée, le fond en halo, malgré elusarca à 0.8 : c'est le premier guide OpenPose essayé sous Z-Image pour une créature, et il ne va pas à la recette telle quelle. Deux pistes, non essayées : des guides plus lâches, ou l'image guidée reprise en img2img sans guide (« ce que les héros de dos ont appris »). Le propriétaire a préféré une figure du premier tour, et changé le geste du brief.
- **Une faux levée compte dans la hauteur plus qu'une épée :** à `H8`, sa lame prenait le haut, et le crâne n'arrivait qu'à environ 255 pixels des pieds, à peine plus haut que le Squelette (`H7`). Le propriétaire l'a validée à `H9`.
- **Un accent de deux petits points ne passe pas les 24 couleurs :** la lueur bleue des orbites, nette sur la figure, sort sombre sur le sprite, comme les yeux rouges de l'Orc. Il se reprend à la main (étape 9).
- **Une robe noir charbon se fond dans le donjon et le cimetière ;** les os ivoire et la lame claire tiennent la silhouette. Le propriétaire l'a choisie ainsi, et validée.

**Ce que l'Ogre bourrin a appris** (04/12/2026), le premier ogre, et la première forme d'une famille neuve de tier 3 :
- **« resting a huge uprooted tree trunk on its shoulder » couche le tronc en joug.** Sur les six images du premier tour, une bûche sciée posée en travers des deux épaules, derrière la tête, plus large que le corps, sans racines et sans main pour la tenir. **Le tronc dressé sort, lui, sur six images sur six,** écrit en position plus qu'en geste : « leaning on a huge uprooted tree trunk standing upright beside it, the trunk planted vertically on the ground with its tangle of roots spread at the bottom, as tall as its shoulder, one hand resting on top of the trunk, its other hand clenched into a fist ». « as tall as its shoulder » n'a tenu que sur deux : sur les quatre autres, le tronc dépasse la tête.
- **« two jutting fangs » donne des défenses d'orc,** sortant de la mâchoire du bas, sur presque toutes les douze images des deux premiers tours : sur un ogre, le mot attire l'orc. « small fangs no longer than his teeth » les ramène à des crocs ; « no tusks » les enlève, mais ajoute une moustache et une grimace comiques.
- **Sous Z-Image, une phrase du visage changée sur une graine gardée peut changer la composition.** Le Kobold gardait sa créature d'un prompt à l'autre ; sur l'Ogre aussi, mais en changeant les seuls crocs, les trois variantes ont descendu le tronc à hauteur de poitrine et posé l'avant-bras à plat dessus, au lieu de la main qui serrait le haut. Il faut regarder la pose entière de chaque variante, pas seulement le trait changé.
- **« pale bluish-grey skin » sort gris, à peine bleuté,** sur les quinze images des trois tours ; il suffit à séparer l'Ogre du vert de l'Orc, de l'argile du Golem et du gris violacé du Zombie dans l'arc. Le propriétaire l'a gardé ainsi.
- **Un tronc brun sombre se fond un peu dans le donjon,** comme la robe noire de la Faucheuse ; la peau claire porte la silhouette.

**Ce que la Gargouille animée a appris** (04/12/2026), la première créature à deux sprites, de pierre puis éveillée :
- **« gargoyle » a une forme arrêtée chez Z-Image :** cornes de bélier, ailes de chauve-souris, une queue, accroupie sur un socle, sur six images sur six dès le premier tour. Le « glyphe gravé au front » sort en croix (simple ou double), sur presque toutes.
- **Deux sprites d'une même créature : on cherche d'abord la forme la plus difficile, puis l'autre sur sa graine.** La forme éveillée, cherchée sur la graine de la pierre, a gardé la créature mais pas la qualité voulue ; le propriétaire a relancé l'éveillée sur six graines neuves, puis **refait la pierre sur la graine retenue** : même tête, mêmes cornes, même croix. Une phrase de pose changée sur une graine garde la créature, mais pas le cadrage (la pierre sortait plus grande, de trois quarts).
- **« perfectly symmetrical front view, facing straight toward the viewer »** a remis de face une créature sortie de trois quarts, sur la même graine, et posé les deux mains sur les genoux ; « a square pedestal of smooth carved ashlar blocks with a moulded rim » a donné un socle taillé au lieu de blocs bruts.
- **« clawed hands reaching forward » n'est sorti sur aucune des huit images de la forme éveillée :** les mains restent basses. Le propriétaire l'a gardée ainsi.
- **Une queue peut sortir des deux côtés à la fois :** un second bout, en crochet, effacé à l'étape 4 sur le fond, avant le masque ; un éclat blanc de la figure (un trou dans l'aile), recouvert de la couleur de l'aile. Les deux corrections se font d'une seule couleur unie : copier les pixels voisins raye la surface.
- **Deux figures de même hauteur dans l'image vont à la même échelle avec la même boîte :** la pierre accroupie sur un haut socle et l'éveillée dressée sur un socle brisé font toutes deux 1285 pixels. Un socle compte dans la hauteur : à `H7`, il en prend près d'un tiers, et la créature paraît plus petite que l'Ogre.
- **Une lueur de deux yeux passe les 24 couleurs si elle est grande et vive :** l'orange de braise de l'éveillée tient, là où la lueur bleue des orbites de la Faucheuse se perdait.

**Ce que le Chevalier déchu a appris** (04/12/2026), le premier chevalier, le reflet sombre d'un héros :
- **Un geste immobile sort du premier coup :** « standing planted with both gauntleted hands resting on the crossguard of a huge two-handed greatsword whose point is driven into the ground » a donné le geste sur six images sur six, quand une faux levée n'était sortie sur aucune (la Faucheuse). Sous Z-Image, une pose de garde ou d'attente se choisit avant une pose d'action.
- **Z-Image dessine une épée nette quels que soient les mots :** « black, chipped and jagged », puis « a serrated black blade with broken notches along its edges », ont laissé la lame droite et lisse sur huit images sur huit, à peine plus sombre. Une lame dentelée se reprend à la main.
- **Changer la phrase de l'arme sur une graine gardée n'a changé que l'arme,** sur deux graines : à la différence des crocs de l'Ogre, l'arme est un objet à part, pas un trait de la tête.
- **« taller and broader than a man » ne donne pas un colosse :** les six chevaliers sortent de la stature d'un homme en armure. À la même hauteur que le Paladin, il en a la carrure ; le propriétaire l'a validé ainsi.
- **Le reflet d'un héros se lit par la posture et le blason partagés,** la couleur inversée : le Chevalier déchu face au Paladin. Une armure noire se fond dans le donjon, comme la robe de la Faucheuse ; les arêtes claires tiennent la silhouette.

**Ce que le Nécromancien novice a appris** (05/12/2026), le premier humain ennemi sans armure, le premier invocateur :
- **« bone » sur un visage fait un squelette.** « a pale mask carved from bone », puis « a smooth featureless bone mask … worn over a human face, thin human hands », ont donné une tête de mort sur douze images sur douze, avec des mains et des pieds d'os : avec le crâne tenu, le collier de phalanges et « necromancer », le mot « bone » emporte toute la figure. **Un visage humain décrit sans le mot** (« his gaunt pale human face visible under the deep hood, a thin young man with hollow cheeks… ») l'a ramené sur cinq images sur six. Sur une créature entourée d'os, le visage s'écrit sans eux.
- **Une flamme « rising from beneath his palm », la main « palm facing the ground », sort le plus souvent dans une paume tournée vers le haut** : la paume vers le sol n'est sortie que sur cinq images sur dix-huit, en trois tours ; Z-Image pose la flamme sur la main. Le propriétaire a gardé la paume vers le haut.
- **Une robe rouge sombre se lit sur les trois décors,** même dans le donjon, là où le noir de la Faucheuse et du Chevalier se fondait : une couleur saturée sombre tient mieux qu'un noir.
- **Un invocateur se contrôle dans l'arc entre ce qu'il invoque :** deux Squelettes aux places voisines, pour juger la taille et la couleur ensemble.

**Ce que la Sorcière des marais a appris** (05/12/2026), une humaine face à une héroïne qui lui ressemble :
- **Sous Z-Image, la place d'un accessoire suit la place de sa phrase dans le prompt.** « a black raven perched on her shoulder », écrit après les fioles, a posé le corbeau sur la main ou l'avant-bras du givre sur quatre images sur six ; la même phrase avancée juste après le chapeau l'a posé sur le bord du chapeau, et « perched on her right shoulder, its claws gripping her shoulder, its head beside her face » sur l'épaule. Pour placer un familier, on déplace sa phrase à côté de la partie où on le veut, ou on la décrit à son contact.
- **Sur une graine retenue, le visage se change par ses seuls mots, sans bouger la silhouette.** Trois tournures du visage sur 982996 ont gardé la pose, le chapeau, le corbeau et les deux flammes ; « young » et « a cold mysterious smile » ont fait le visage plus joli que le propriétaire voulait, et « smooth pale porcelain skin » a remplacé la peau grise qui tirait sur le vert.
- **Deux lueurs de deux couleurs, une dans chaque main, sortent sans guide :** le poison vert et le givre bleu sont venus symétriques sur les six images du premier tour, chacune au-dessus de sa paume.
- **« sexy, cleavage » et « purple, violet, silver band » aux exclusions ne jouent pas,** sous Z-Image, où le négatif est sans effet (CFG 1) : le décolleté sur quatre images sur six, une bande violette au chapeau sur trois, dont la retenue. Ils restent à la retouche ; un mot positif qui les remplace (« a high-necked dress », « a plain hat band ») est à essayer à la prochaine créature qui en souffre.
- **Une robe vert sombre tient dans la forêt et le cimetière, moins dans le donjon,** comme le noir ; ce sont les lueurs et la peau claire qui la portent là. Une créature sombre gagne à porter une lueur ou une peau claire.

**Ce que le Chevalier spectral a appris** (07/12/2026), la première créature de tier 4, un chevalier sans tête :
- **Sous Z-Image, « headless » ne retire pas la tête :** « headless undead knight », « no head on his shoulders » et « the empty collar » ont laissé un heaume sur les épaules sur six images sur six, et le heaume demandé sous le bras est sorti en double sur trois. **Dire ce qu'il y a à la place de la tête l'a retirée sur six images sur six :** « his plate armour ends in an open empty neck ring above his shoulders with nothing inside it, only a tall column of pale violet flame rising where his head should be », le heaume écrit au bras (« his left arm holding his own severed closed helmet tucked against his hip »), sans « great helm ». C'est la règle du positif, celle de Z-Image dont le négatif ne joue pas, appliquée à une partie du corps qui manque. Une flamme à la place de la tête dessine parfois une tête de mort (deux images sur six).
- **Les effets animés vont au moteur, pas au sprite** (décision du propriétaire du 07/12/2026). Un effet qui doit bouger (une flamme, des volutes, une lueur qui pulse) ne se peint pas dans le sprite : le jeu le pose et l'anime par-dessus. Le sprite se livre sans lui, et le brief donne **le point d'ancrage de l'effet**, en pixels du sprite. Une flamme peinte se retire par le code, sur une copie de la figure (étape 4) : au-dessus de la créature, le fond et le masque reprennent la place ; ce que la flamme cachait (le bord arrière du col) se redessine en formes simples, que la grille réduit au cinquième.
- **Sur une graine gardée, une phrase d'effet peut se poser ailleurs que voulu :** la flamme le long de la lame a fait pousser une seconde épée ; le bas de la cape qui brûle a embrasé le heaume tenu ; les flammes des épaulières, seules, sont sorties à leur place.
- **Une flamme ou un attribut qui monte au-dessus de la tête compte dans la hauteur,** comme une arme levée : avec la colonne de flamme, `H9` mettait le corps à la taille du Chevalier déchu à `H8` ; sans elle, `H7`. Le propriétaire l'a validé à `H8`, la forme haute un peu plus grande que le déchu.

**Ce que le Chaman orc a appris** (07/12/2026), un vieil orc décharné qui tend la paume vers ses alliés :
- **Sous Z-Image, une main pend par défaut ; elle s'ouvre quand le bras est placé en phrase.** « his left arm stretched out to his side at waist height with the palm open and the fingers spread » a laissé la main pendre, les doigts crochus, sur six images sur six. « his left arm lifted and stretched out sideways away from his body, his open left hand held out at chest height with the palm turned up and the fingers spread » l'a ouverte sur six images sur six : le bras levé, écarté du corps, et la main à une hauteur que la pose ne donne pas d'elle-même.
- **La vieillesse s'écrit par ses signes, et elle sort :** « frail old », « hunched », « thin bony arms and legs », « sagging wrinkled skin », « ribs showing » ont fait douze vieillards voûtés sur douze, sans un orc massif, alors que Z-Image dessine l'orc musclé.
- **« skull » emporte le visage, encore :** un crâne de loup en coiffe a fait deux têtes de mort sur six au premier tour, comme au Nécromancien ; aucune au second. **Et « boar skull » sort cornu,** en crâne de bœuf, de bélier ou de bouc, douze images sur douze : un crâne précis se retouche à la main, ou se décrit par ses formes.
- **La couleur de peau varie d'une graine à l'autre** sur un même prompt : brune, jaune pâle ou vert gris. Le propriétaire a gardé une graine brune pour sa pose et son visage ; la peau se retouche à la main.

**Ce que l'Élémentaire de feu a appris** (07/12/2026), la base des trois Élémentaires, un géant sans jambes :
- **Un élément se peint en formes pleines :** « solid hard-edged tongues of fire … in crisp opaque shapes » et « sharp hard-edged flame shapes » ont donné des flammes opaques aux bords francs sur six images sur six, sans flou ni fumée ; le masque les a gardées au premier passage. Le mouvement est au moteur.
- **Un corps sans jambes se décrit par ce qui les remplace :** « below the waist his body narrows into a twisting column of solid fire tongues that touches the ground, no legs » a fait la colonne sur deux images sur six, les jambes sur trois ; aucun génie, « genie » et « djinn » tenus hors du prompt.
- **Une tête sans visage, encore la règle du positif :** « featureless head » a fait une tête de mort, « no teeth » des dents ; « his head a smooth egg-shaped dome of cracked charcoal crust with a blank face and no mouth, only two narrow solid pale yellow eye slits » a fait la tête lisse.
- **Sur une graine gardée, changer une partie garde la créature, changer tout le corps la change :** la tête puis le collier ont changé sans rien bouger d'autre ; la phrase de la matière du corps entier a rendu les jambes sur les trois images, et « plates » en a fait une armure.
- **L'ordre des phrases place les attaches :** les fers et leurs chaînes écrits avant le collier, les chaînes ont pendu rompues des poignets, au lieu de relier les fers à une ceinture que le prompt ne demandait pas.
- **Une partie se refait par une esquisse repeinte, puis se greffe :** le bas de la colonne, une bande rouge plate et un crochet, repeint par le code en bandes de flammes puis repassé à 0.6 sur trois graines ; le propriétaire a choisi la colonne d'une graine neuve, recollée sous le haut du corps retenu, sur la bande où se tient la colonne. Le même cadrage et le même fond rendent la jointure invisible ; le haut reste au pixel près.

**Ce que l'Élémentaire de givre a appris** (07/12/2026), un yéti de givre, d'une silhouette à lui :
- **L'img2img garde la palette de l'image de départ :** la figure du feu repassée avec le prompt du givre a gardé ses flammes orange à 0.75 ; à 0.85, la colonne est devenue des éclats de glace, mais beige et bronze. La forme de la matière change avant sa couleur. Pour changer un élément en img2img, l'image de départ se recolore d'abord par le code (l'essai a été préparé, puis abandonné pour une silhouette neuve).
- **Des frères d'une même famille peuvent avoir chacun sa silhouette** (le propriétaire, 07/12/2026) : la famille se lit par un attribut commun (l'entrave), un trait commun (la tête lisse) et la couleur de la charge. Quatre silhouettes à trois graines chacune, sur une planche, ont fait le choix.
- **Une matière se rend par des mots de matière, pas par la couleur :** le premier corps du yéti, bleu pâle aux craquelures, se lisait comme de la pierre ; « jagged blue glacier ice in sharp faceted plates and crystals », « a shaggy coat of long white hoarfrost spikes like frozen fur », « icicles hanging » l'ont fait de glace et de givre sur neuf images sur neuf.
- **Un nom de créature emporte son visage :** « yeti » a fait une face de gorille sur douze images, la phrase de la tête lisse écrite ou non ; la tête écrite dans le sujet et le visage décrit en masque (« his face a flat polished mask of ice ») l'ont ramenée à un masque, avec une barbe de givre. « like a gorilla » au tour 2 en avait déjà fait une sur trois.

**Ce que l'Élémentaire de foudre a appris** (07/12/2026), le prisonnier de l'orage, une femme de cristal qui flotte :
- **« lean » et la flottaison appellent un corps de femme :** la poitrine et la taille fine sont sorties sur les trois graines de l'idée, sans un mot pour les demander. Le propriétaire l'a gardé ; pour l'éviter, il faut décrire le torse voulu.
- **Un éclair « figé » sort en cristal :** « frozen lightning bolts » a fait des ailes et une couronne de pierre. Des ailes qui se lisent en foudre s'écrivent en éclairs, sans « frozen » : « two wings made of many jagged forked lightning bolts ». Des éclairs « autour du corps » sortent en un seul éclair vers le sol, ou en auréole.
- **Sous Z-Image, « wide » ni « thick » n'élargissent un trait ; « bands » l'élargit, mais en dessin régulier,** un harnais plutôt qu'un éclair.
- **Deux changements mêlés sur une graine bougent ce qu'on n'a pas touché :** les ailes de a3 et les effets de e3, réunis, ont rompu les chaînes et viré les ailes au bronze. On change une chose, puis on greffe.
- **L'img2img n'ajoute pas un élément absent, même à 0.7 :** il se peint en esquisse, se repeint à 0.5, puis se greffe, comme la colonne du feu. **Un éclair se dessine en zigzag anguleux,** segments et angles irréguliers, le trait épais qui s'affine : le déplacement du point milieu, qui fait de beaux éclairs en photo, fait des racines en pixel art, ou des fils trop fins pour la grille.
- **Une lueur douce ne passe pas le masque :** l'anneau de foudre, un halo, a été lu comme du fond. Il va au moteur, avec son ancre et son rayon.
- **Une créature qui flotte se lit plus petite à hauteur égale :** le vide sous elle compte dans sa hauteur, pas dans sa masse. Les éclairs du sol ont rempli la boîte et l'ont remise à la taille de ses frères, sans changer de hauteur.

**Ce que l'Aberration difforme a appris** (07/12/2026), abandonnée au tour 4 :
- **Une créature sans archétype se détache du bestiaire :** le propriétaire l'a retirée du tier 4 parce qu'elle ne ressemblait à rien des autres ennemis. Une créature neuve se choisit parmi des figures de dark fantasy qu'on reconnaît (le Docteur de la peste l'a remplacée).
- **Le nombre de membres suit la graine, pas la phrase :** sur une graine à trois bras, « four arms » ne l'a changé sur aucune variante ; de zéro, « four-armed » dans le sujet n'a donné quatre bras qu'une fois sur six. Un membre de plus se greffe : la figure réduite pour lui faire de la place, le membre dupliqué, puis repeint à 0.5.
- **Une arme « soudée au bras » sort tenue en main,** sur les seize images des quatre tours.

**Ce que le Docteur de la peste a appris** (07/12/2026), l'humain masqué qui remplace l'Aberration :
- **Un archétype connu sort sur toutes les graines :** manteau, chapeau, masque à bec, canne et encensoir sur les six images du premier tour ; le choix s'est fait sur l'air, pas sur la lecture. « gaunt », « thin » et « slightly hunched » sortent peu : des carrures ordinaires, droites.
- **« with small glass vials and a worn leather satchel » pose les deux côte à côte :** les fioles derrière la sacoche, sans en sortir, sur les six. « an open worn leather satchel of small glass vials » les met dedans : l'objet qui contient s'écrit en premier, le contenu en complément.
- **Une phrase plus longue sur une graine retenue déplace la pose,** même quand elle ne parle que d'un accessoire : le corps a tourné de trois quarts et l'encensoir a changé de main. **Une phrase de même longueur garde la pose, mais peut changer un autre objet :** l'encensoir est devenu un bol. On ne garde alors que l'objet corrigé, greffé sur la figure retenue.
- **Une greffe sur une grande surface sombre et unie se voit à son fondu :** un rectangle fondu sur 6 pixels a laissé une bande claire sur le manteau et un flou sur la manchette. Un masque qui contourne l'élément voisin, fondu sur 1,5 pixel, n'en laisse aucune.
- **Un humain sans armure se lit grand à `H8` parmi les masses du tier 4 :** le plus étroit du tier (158 de large), le propriétaire l'a pris à `H7`, comme le Nécromancien novice.

**Ce que la Liche mineure a appris** (13/12/2026), la première créature de tier 5, livrée au premier tour :
- **Une référence décrite en mots suffit à la pose :** la pose d'une image du propriétaire, écrite au bloc 2 (le bâton planté d'une main, l'autre bras tendu de côté), est sortie sur six images sur six en génération libre, sans guide, et sans rien de son équipement ni de ses couleurs, qui restaient ceux du brief.
- **« intricate ornate details » enrichit sans déteindre :** l'or terni écrit trois fois (la broderie, la couronne, la lanterne) est resté aux bordures, à la couronne et à la lanterne sur les six, sans dorer la robe. Le vert écrit deux fois (les yeux, la flamme) n'est allé que là.
- **Une lueur se tient dans un objet fermé :** « an iron cage in which a spectral green soul flame burns » a peint la flamme dans la lanterne ; un halo a débordé sur deux images sur six, et aucun sur la graine retenue, dont le masque a gardé la lanterne entière sans voile.
- **La tournure du Chaman ouvre la main deux fois sur six seulement, sur une figure en robe :** « its left arm lifted and stretched out sideways away from its body, … held out at chest height with the palm open and the skeletal fingers spread » a fait trois mains aux doigts pincés et une main tendue plus bas. « skeletal fingers » tire vers une main de squelette qui pince ; à essayer sans lui.
- **« skull face with dried parchment skin stretched over yellowed bone » fait une tête de mort nue,** sur les six : la peau ne vient pas ; elle se retouche à la main.
- **Une robe en traîne fait sortir des griffes à l'ourlet :** des os et des griffes au bas de la robe, loin des pieds, sur deux images sur six, dont la graine retenue. Ils se retirent par le code (étape 4) : sous la ligne du bas de la robe, tout redevient du fond ; au-dessus, leurs pixels clairs prennent l'ombre de la robe.
- **Une créature qui tient un bâton planté se juge presque à sa hauteur entière :** le bâton ne dépasse la couronne que de quelques pixels ; à `H9`, la liche arrive au niveau du Chevalier spectral à `H8`, une tête au-dessus du Nécromancien novice à `H7`, et le propriétaire l'a gardée ainsi.

**Ce que le Bourreau a appris** (13/12/2026), un géant d'homme masqué, qui remplace le Béhémoth de guerre (B270) :
- **« executioner » et un capuchon percé de trous font une tête de mort :** « a close-fitting rounded black leather executioner's hood shaped to his skull, with two eye holes showing hard human eyes in shadow » a laissé le visage à découvert, et ce visage était un crâne sur cinq images sur six. **Dire ce qui couvre le visage, et jusqu'où, l'a fait :** « his head and his whole face entirely covered by a smooth black leather hood mask, the black leather stretched tight over his face from the top of his head down to his chin, with only two small eye holes cut in the leather where his human eyes show » a mis le masque sur six images sur six, sans un crâne. Aucune cagoule conique en douze images : la forme arrondie, écrite en positif, a suffi.
- **« executioner's axe » sort souvent à double fer :** un fer double ou un fer à chaque bout du manche sur quatre images sur douze, malgré « a single … blade ». Le choix de la graine l'écarte.
- **Sur une graine gardée, une phrase de même longueur garde la créature ; une phrase plus longue la change** (le Docteur de la peste) : « cold pale grey human eyes » a changé les yeux seuls ; « standing tall on long powerful legs » a bougé le ventre et le masque, sans allonger les jambes. Et un adjectif ne grandit pas un objet (le Kobold) : « as wide as his shoulders » n'a pas élargi le fer.
- **Un poing peut sortir à quatre doigts :** relevé par le propriétaire sur la graine retenue, le pouce et trois doigts. **Il se refait en img2img de la figure entière, puis se greffe seul :** à 0.55 puis 0.6, la pose, la hache et la tenue restent sur les douze images, et le poing change ; le propriétaire choisit le poing sur une planche des six, agrandis. Le masque de la greffe prend tout ce qui n'est pas du fond, sur l'une ou l'autre image, dans la zone du poing sous le brassard, dilaté de 3 pixels et fondu sur 1,5 ; la jointure ne se voit pas. « the back of his hand turned toward the viewer » n'a pas tourné le poing : il reste vu de face.
- **Une arme posée sur l'épaule compte dans la hauteur, comme une arme levée :** le fer dépasse la cagoule de 60 pixels ; à `H9`, le corps du Bourreau paraissait plus petit que celui de l'Ogre bourrin à `H8`. **Le propriétaire l'a porté à `H10`,** la hauteur de `colosse`, sans sa largeur : un ennemi de tier 5 n'est pas plus petit qu'une brute de tier 3.

**Ce que le Seigneur cornu a appris** (16/12/2026), le troisième boss, un seul tour et deux greffes :
- **Une esquisse peinte et irrégulière a donné le boss en un tour :** des membres en branches torsadées, les deux côtés différents, chaque objet dessiné à sa place. Les six images ont gardé la pose, l'anatomie et les offrandes ; elles ne différaient que par la matière.
- **La force se choisit selon ce qu'on attend :** à 0.5, le corps de bois est resté lisse ; à 0.6, l'écorce est venue, sans perdre la pose. Le Roi des slimes, à 0.6, perdait son regard : plus la créature est détaillée dans l'esquisse, plus elle supporte la force.
- **Les images d'une même esquisse se greffent entre elles sans raccord :** les mêmes objets tombent au même endroit. Retenir la meilleure matière, puis prendre ailleurs le regard et les petits objets ratés, évite un tour.
- **Des yeux ronds dans un crâne ont l'air surpris :** des orbites anguleuses, dont le bord descend vers le museau, donnent la colère.
- **Une ramure compte dans la hauteur, comme une arme levée :** elle prend un quart du sprite, et le corps paraît petit. **La taille d'un boss se juge à côté des autres boss,** pas seulement dans l'arc ; le Seigneur, à 430, paraissait un ennemi ordinaire entre la Mère et le Roi.
- **`creature_arc.py` ne dit pas la taille que le jeu affichera :** il compte 36 pixels au-dessus de la tête, la barre de PV seule ; le jeu en réserve 159 (statuts, barre, marque du tier, pastilles d'intention) et réduit tout le groupe quand une créature dépasse (`lib/game/systems/arc_layout.dart`). À la place du centre, en 1080p, une créature s'affiche à 315 pixels de haut au plus. Un sprite plus grand que cette borne se contrôle avec les règles du jeu, les ornements du héros compris : la pose validée sur l'arc seul, 60 pixels plus bas, passait sous la barre de vie du héros. Pour un boss, dont la barre ira en haut de l'écran, la borne est de 464 pixels (B292).

**Ce que le Roi des slimes a appris** (16/12/2026), le deuxième boss, deux tours et trois corrections par le code :
- **Les pistes se jugent sur des montages faits avec les sprites livrés,** recolorés et déformés par le code, posés dans l'arc : le propriétaire a tranché la répartition des couleurs, la silhouette, le regard, la place de la couronne et la teinte avant la première image.
- **Une gelée avec deux yeux devient un visage de peau,** et un objet sous les yeux devient une bouche : au tour 1, des paupières plissées, des cernes, « disdainful look », « eyelids », « dome head » et « belly » ont donné des ogres sur six images. Ce qui a marché : deux ovales coupés par un trait droit, hauts et écartés ; « smooth and featureless », « nothing else on its smooth front » ; l'objet petit, bas, sur le côté et basculé.
- **La gelée se dit par la lumière, dans l'esquisse comme dans le prompt :** de grands reflets nets, des bulles prises dedans, un bord qui retombe en vagues. Des coulures en colonnes se lisent comme des pattes.
- **Plus l'esquisse est juste, plus la force baisse :** à 0.5, le regard a tenu sur trois images sur trois ; à 0.6, il est parti sur les trois ; à 0.75, le corps s'est défait en tas de pierres.
- **Un motif répété dans l'esquisse ressort répété dans l'image :** cinq craquelures copiées, cinq copies sur presque toutes les graines. Le réseau se dessine irrégulier dès l'esquisse.

**Ce que la Couvée a appris** (16/12/2026), les œufs de la Mère, trois sprites d'un même ennemi, trois tours :
- **« egg » donne un œuf de poule :** « giant spider eggs », « leathery », « lumpy », « stained », sur une esquisse d'ovales, six coquilles lisses sur six. La forme a tranché, pas les mots : des **boules**, et « round egg sacs, tightly wrapped in countless layers of dirty silk strands ».
- **Essayer trois matières en un tour,** deux graines chacune, sur une seule version, avant de décliner : le choix du propriétaire a été immédiat. Les veines sortent en fissures, les taches en trous ou en cratères, et une petite araignée vue à travers la membrane devient une tache à la taille du jeu.
- **Les versions d'une même créature se composent à partir de la version retenue :** ses œufs et sa toile, réarrangés par le code, puis repeints à 0.55. La matière et l'échelle tiennent ; les parties fines (la toile) dérivent, et se regreffent depuis la version retenue.
- **Ce qui porte une créature passe devant elle,** et remonte sur elle : une toile posée derrière les œufs fait une flaque sous des œufs qui flottent. C'est ce que le propriétaire a refusé à l'étape 7 ; à regarder dès la composition.
- **BiRefNet retire une soie grise sur le fond gris :** la toile de deux versions sur trois. Quand la figure est composée par le code, son masque vient de la composition.

**Ce que la Mère des araignées a appris** (15/12/2026), le premier boss, trois tours et une greffe :
- **Une araignée de face s'obtient par une esquisse peinte,** pas par les mots ni par des contours. Une esquisse en aplats tracée par le code (pattes, carapace, yeux, crochets, aux couleurs du brief), repeinte en img2img sans guide (`--guide base --edges 0 --depth 0 --denoise 0.75`), a donné la vue de face, les huit pattes et la matière sur trois images sur trois.
- **Un guide en contours détaillé est recopié au trait :** à `--edges 0.55 --edges-fin 0.6`, des œufs en billes, un abdomen en disque, un rendu plat, et un second visage sur l'abdomen, sur six images sur six. Allégé à la seule silhouette (0.35, 0.4), il rend la matière, mais laisse inventer des pattes et deux yeux ronds.
- **Repartir de la figure retenue ne change que le visage :** à 0.5 comme à 0.65, la pose et les pattes tiennent sur six images sur six, et le nombre d'yeux se perd à chaque fois. Les images restent alignées : on peut greffer par le code un morceau de l'une sur l'autre (l'abdomen, des marques), avant le masque.
- **Une zone au gris du fond se lit comme un trou,** même si le masque la garde : la réchauffer ou l'assombrir sur la figure.

**Ce que le Démon enchaîné a appris** (15/12/2026), trois sprites, un par phase, neuf tours sur une seule graine :
- **Les sprites de phase se tirent tous de la graine retenue pour la forme la plus difficile,** en ne changeant que la phrase du geste puis celle des chaînes : à genoux, debout, puis déchaîné, la créature reste la même sur les trois (graine 435275). La forme à genoux sort plus massive et plus serrée dans le cadre que la forme debout, même graine, même prompt.
- **« demon » impose sa forme :** des cornes en croissant et des pieds à griffes sur toutes les images, malgré « two long straight tapered horns » et « cloven hooves » ; le propriétaire les a gardés.
- **Ajouter des chaînes en mots n'apporte presque rien,** et **des chaînes tendues vers des anneaux scellés au sol ne sortent pas en mots :** trois tournures, aucune ancrée. Elles se dessinent en esquisse par le code (anneaux et maillons de 54 pixels, tirés des hanches et des épaules), se repeignent à 0.5 sur la graine retenue, puis se greffent : seuls les pixels qui diffèrent entre l'esquisse et la figure, dilatés de 11 pixels, passent de la repeinture à la figure (voir la colonne de l'Élémentaire de feu).
- **« broken chains » ne libère pas le corps :** sur la forme déchaînée, une chaîne en guirlande d'un bras à l'autre et un cadenas fermé sur trois images sur trois. Il a fallu dire où les chaînes ne sont plus (« his chest and belly free of chains ») et où elles vont (pendues des épaules jusqu'aux ancrages arrachés, le cadenas brisé au sol) : une tournure sur trois l'a donné.
- **La taille de phases se choisit par phase, pas à tête égale :** à tête égale (l'écart des cornes), la forme à genoux montait presque à la hauteur de la forme debout ; le propriétaire a préféré une taille qui grandit à chaque phase, `H5`, `H6` puis `H8`, qui raconte le démon qui se relève puis se libère.
- **Entre deux phases, c'est la masse qui se compare, pas la hauteur** (la reprise du 16/12/2026) : debout à 270 pixels, le démon maigre faisait 18 % de pixels opaques de moins qu'à genoux à 240, et les épaules moins larges ; le propriétaire le voyait plus petit. On compte les pixels opaques et la largeur d'épaules de chaque phase avant de valider. **Sur la graine gardée, la phrase du corps change la carrure sans changer la créature** (« a towering powerful demon much taller than a man, with very broad shoulders, a thick neck, a wide heavy chest, massive muscular arms ») ; la phrase de la posture seule n'a presque rien changé.
- **Près du sommet de l'arc, le jeu borne la hauteur :** au-dessus d'environ 320 pixels, agrandir un sprite ne le grandit plus à l'écran et réduit ses voisins ; c'est la largeur qui donne alors la masse. Le déchaîné, essayé à 360 pixels, s'affichait à 327 comme à 330, et réduisait tous les ennemis à 91 % au lieu de 99 %.

**Une créature dans un objet qui change d'état se fait en deux** (décision du propriétaire du 21/12/2026, sur la Bête en cage) : la créature se génère seule, et l'objet qui l'entoure, une cage de fer, se dessine par le code à la taille du jeu, un calque par état (fermée, porte ouverte, brisée). Générés ensemble, les barreaux se mêleraient au corps : on ne retrouverait ni la créature entière dessous, ni des états superposables au pixel près. C'est la règle des cartes du Fossoyeur, posées chacune sur son calque, poussée jusqu'à l'objet entier.

**Ce que la Bête en cage a appris** (21/12/2026), un loup-garou en quatre sprites, un par phase, sur une seule graine, et sa cage dessinée par le code :
- **Une créature qui ne sort pas se change, elle ne s'acharne pas :** le warg colossal prenait des épaules de gorille à chaque tour ; le propriétaire l'a remplacé par un loup-garou au bout de deux tours. « muscular » donne ces épaules à un quadrupède, et le retirer change toute la composition.
- **La graine tient l'être d'une phase à l'autre, même de l'homme à la bête :** l'énorme trouvé d'abord (la méthode du Démon enchaîné), l'homme, le début et la moitié sont sortis sur sa graine du premier tour, reconnaissables au même carcan riveté. La masse se compare en pixels opaques après la grille : 20 719, 30 344, 46 213, 79 712, elle ne rétrécit jamais.
- **Un collier s'écrit en fer large et riveté :** « a small iron collar sunk into the fur » a donné un cordon et un pendentif ; « a wide heavy rusty iron collar riveted shut around its thick neck » a donné le carcan. Un mot de plus dans la phrase de l'équipement change aussi le corps (plus sombre, plus luisant) : on garde une seule tournure qui marche, et on ne la rallonge plus.
- **Ce que Z-Image ne sait pas faire se finit par le code, sur une copie :** ni le poil qui perce la peau (il en fait des manchons, une pèlerine, des plaies), ni un bras plus gros que l'autre, ni une chaîne cassée. Le poil : des mèches peintes par le code, repeintes à 0.5 sur trois graines neuves, seule la zone greffée ; la chaîne : les maillons effacés par un masque de couleur dans deux zones tracées, le trou rempli de proche en proche depuis ses bords, puis repeint à 0.5 et greffé de même. Les pieds de loup, sortis sur une autre image de la même graine, se greffent par un rectangle fondu : même cadrage, la jointure ne se voit pas.
- **Une couleur se corrige à luminance égale sur une rampe prise à la figure :** le poil repeint, kaki, paraissait vert contre la peau rose ; ses pixels ont pris la couleur des cheveux et de la barbe à luminance égale. Un filtre par teinte n'en trouvait que 1 105 sur 14 196 : le « vert » n'en était pas un, c'est le voisinage qui le faisait voir.
- **La cage se dessine en deux calques par état,** l'arrière derrière la créature, l'avant devant, sur un canevas commun haut de la borne des boss, le sol à 12 pixels comme les sprites : chaque phase se compose avec son état sans retouche (`creature_loup_garou_cage.py`). Le propriétaire l'a gardée à 300 × 400, à la mesure de l'homme : la taille du brief venait du warg.
- **Un boss à 460 dépasse la barre du haut au centre de l'arc :** la barre de PV de l'énorme passerait 33 pixels sous celle de l'écran. Le propriétaire l'a gardé à 460 ; c'est à la vague d'intégration de placer sa barre.

**Ce que le Gardien du gouffre a appris** (21/12/2026), un géant de cendre au fouet de flammes, quatre niveaux de feu sur une seule figure, et son puits dessiné par le code :
- **Un fouet de feu ne sort pas par les mots.** « a long whip of fire », « a long fiery whip », « a long burning whip » : une corde de cuir trois fois sur trois, et toute la figure changée (trois quarts, un pas en avant, un autre masque). Il s'esquisse par le code, se repeint à 0.5, et **seul le fouet est greffé** : le corps validé reste au pixel près.
- **Une main qui tient se cherche en génération libre, puis se greffe sans repeinture.** Repeinte à 0.5 avec son manche, elle s'est défaite trois fois sur trois ; « ringed handle » a donné un anneau de pneu. Une image refusée pour le reste avait un vrai poing serré : posé au poignet, ses teintes accordées par moyenne et écart-type, il a suffi. Avant de jeter un tour, on regarde ses mains.
- **On vérifie qu'un objet est tenu en agrandissant la main :** les doigts passent-ils devant le manche, et dépasse-t-il des deux côtés ? En entier, un manche glissé entre le pouce et les doigts paraît tenu ; c'est le propriétaire qui l'a vu.
- **Une phrase de même place et de même longueur garde le corps, une phrase d'action le change :** « ending in huge open hands with the fingers spread wide like talons, five very long curved pale ivory claws on each hand » a gardé la pose et donné les griffes ; « reaching toward the viewer » et « raised to waist height » ont refait la figure.
- **Un objet lumineux se juge dans son arène avant d'être repeint :** le fouet au sol, voulu par le brief, se perdait dans le feu du puits ouvert. Trois formes en esquisse, posées dans l'arène, l'ont montré sans une seule génération ; il a été dressé, devant la pierre sombre.
- **Des états qui ne diffèrent que par la lumière se font sur la grille, pas par la génération :** les pixels de feu, triés par leur teinte, prennent la rampe de leur cran (`creature_gardien_gouffre_feu.py`). Même silhouette et même corps au pixel près : le jeu passe de l'un à l'autre sans saut.
- **Une créature au long accessoire se centre sur ses pieds :** le jeu pose un sprite par le milieu de son canevas ; `creature_grille.py` centre la créature et son fouet ensemble, et le corps partait à droite. Le canevas s'élargit du côté court.
- **« N pixels sous la barre du haut » ne vaut pas pour un boss :** `creature_arc.py` suppose une barre de PV au-dessus de la tête, alors que celle d'un boss est en haut de l'écran (`lib/game/systems/boss_bar_layout.dart`, de 28 à 56, 10 pixels gardés au-dessus de la tête). La seule borne est celle des 464 pixels (B292) ; cela vaut aussi pour l'énorme de la Bête en cage, ci-dessus.

**Ce que le Hobgobelin pillard a appris** (21/12/2026), une figure sur une graine, et son sac d'or à part en quatre états :
- **Changer la phrase d'une pièce d'équipement change aussi le visage.** Sur la graine gardée, le hachoir puis l'épaulière ont refait la tête à chaque tour. Le cadrage, lui, ne bouge presque pas : on choisit chaque partie dans l'image où elle est la meilleure, et on greffe (le visage du tour 2 sur le corps du tour 4, un polygone du haut du nez au menton, fondu sur 2,5 pixels, la teinte ramenée à celle du front). Une greffe qui commence sous le nez laisse voir l'ancien.
- **« long hooked nose » donne une trompe ;** « a broad crooked nose with a bent bridge » a donné le nez cassé voulu.
- **Z-Image dessine toujours une lame neuve :** ébréchée, dentelée, en mots, elle sort lisse. Les entailles se découpent par le code dans la figure, larges de 20 à 30 pixels, pour survivre à la réduction.
- **Une teinte choisie sur maquette se tient par le code :** la peau demandée rouille sortait prune. Teinte, saturation et clarté poussées ensemble vers la cible, en trois forces montrées au propriétaire, sans toucher aux pixels très clairs (les dents) ni à ceux déjà saturés (l'intérieur des oreilles).
- **Un poing vide sort en anneau, et c'est commode :** un objet généré à part passe derrière la main, son col se voit dans l'anneau, et il paraît tenu sans retouche.
- **Un objet souple qui change d'état : le code donne la forme, ComfyUI la matière.** Le fer de la cage se dessinait en entier par le code ; une toile, non. L'esquisse est au cadrage de la figure (un pixel pour un pixel), donc l'objet tombe à sa place et à sa taille sans réglage. À 0,45, la toile garde les facettes de l'esquisse, comme une roche ; **à 0,6, elle devient un tissu et la forme tient ;** à 0,75, le sac est redessiné, le col hors du poing. Même graine et même force d'un état à l'autre, puis **une seule palette pour tous les états :** c'est le même sac qui se remplit (`creature_pillard_sac.py`).
- **Un bord sombre dans l'esquisse devient une ombre portée :** ComfyUI l'a peinte derrière deux sacs. Elle s'ôte depuis le fond, en laissant à l'objet un contour de 5 pixels.
- **Un damier fin se remplace avant la réduction :** la pièce recousue sortait en carreaux de 4 pixels, qui scintilleraient à la taille du jeu.
- **Un pied en retrait décentre l'ombre :** l'outil ne cherchait les pieds que sur les 4 dernières rangées. `--appui 14` les trouve tous les deux.
- **Deux commandes à ne pas lancer en même temps :** `creature_arc.py`, sur plusieurs tailles, partage un fichier de travail et montre la même partout ; et ComfyUI, quand deux sessions s'en servent : on attend que sa file soit vide avant chaque tour, on ne l'interrompt jamais.

**Ce que le Forçat a appris** (21/12/2026), un bagnard au crâne rasé, une figure du premier tour et ses détails posés par le code :
- **Un homme torse nu sort en athlète sous Z-Image,** même sans « muscular » : « wiry sinewy » a donné six culturistes sur six. Sur la graine gardée, « starved … hollow belly » puis « scrawny rawboned … slender narrow frame » l'ont aminci, mais **la phrase du corps a déplacé l'équipement** : le boulet a changé de pied et doublé, la chaîne du poing s'y est accrochée. Le propriétaire a gardé l'image du tour 1, pour ses chaînes cohérentes : une chaîne et un boulet bien placés valent plus qu'une carrure juste.
- **« a chain wrapped around his fist » ne s'enroule jamais :** elle pend du fer du poignet, sur les six. Et un boulet à une cheville fait venir une chaîne entre les deux, cinq fois sur six.
- **Une marque ou une cicatrice se pose par le code,** en blocs de 4 pixels, teintée par la lumière de la peau dessous (`creature_forcat_figure.py`) : en aplat, elle fait autocollant. Une marque fait au moins 90 pixels de haut dans la figure pour rester un signe à la taille du jeu.
- **Un signe rouge au milieu de la poitrine se lit comme une cravate** à la taille du jeu ; sur le pectoral, il redevient une marque. On juge un signe dans l'arène, pas sur la figure.
- **Une teinte de peau se choisit dans l'arène, en trois forces :** « tanned sun-browned skin » sort rosée. La peau claire rappelait le Bourreau, la brune se confondait avec les caisses du décor.
- **Du fer noir se perd sur le sol noir du donjon :** la chaîne et les fers, éclaircis par le code (de moitié environ), se lisent maillon par maillon ; le boulet, une masse, n'en avait pas besoin.

**Ce que le Geôlier a appris** (21/12/2026), un gardien au heaume percé d'un trou de serrure, une figure du premier tour :
- **Une tête faite d'un objet sort du premier coup, sur les six,** quand elle se dit en un volume, une seule ouverture, et ce qui la remplit : « heavy riveted iron cylinder helm with a flat top, the front … one smooth iron plate with a single large keyhole ». Aucune fente de chevalier, sans avoir à la refuser. Le sommet plat, lui, sort le plus souvent en dôme.
- **Une clé tenue comme une hallebarde sort l'anneau en haut** quatre fois sur six, contre le prompt, et le modèle ajoute alors, trois fois sur quatre, un second panneton à l'anneau ; quand il met les dents en haut, il oublie l'anneau et ajoute une garde d'épée. L'anneau en haut se lit mieux : c'est ainsi qu'on l'écrit.
- **Un fer ouvert au bout d'une chaîne ne sort jamais :** des maillons, sur les six. Il se pose par le code, à la place du dernier maillon, un ton sous la chaîne : clair, il attire l'œil avant le visage. « three chains » en donne deux, cinq fois sur six.
- **Un trou à remplir de lumière garde un bord très sombre :** la braise posée jusqu'au laiton fondait la forme de la serrure à la taille du jeu ; un liseré rouge presque noir de 4 pixels de figure la rend.
- **Un même signe relie l'invocateur à ses invoqués :** le trou de serrure, visage de l'un, marque des autres. Ils se jugent ensemble dans l'arène, l'invocateur au milieu, puis avec les voisins du lieu.

**Ce que le Coffre mimique a appris** (21/12/2026), un coffre qui mord, deux tours en génération libre :
- **Un objet se met de face par la phrase d'orientation, juste après le sujet,** comme un quadrupède : au tour 1, six coffres de trois quarts ; « seen straight from the front in a perfectly symmetrical front view, its wide flat front side directly facing the viewer », placé juste après le sujet, en a mis cinq sur six de face.
- **Une créature se pense contre son décor :** l'arène du Donjon a déjà des coffres de bois sombre. Le mimique est en chêne miel, plus clair, choisi sur des croquis posés dans l'arène avant toute génération : la posture et la couleur se règlent là, sans un tour.
- **Des yeux peints s'éteignent à la réduction :** deux fentes ambrées lisibles sur la figure n'étaient plus qu'un point sur la grille. Ils se redessinent par le code sur la figure, plus grands (57 × 36 pixels), avant la grille.
- **Une boîte posée à plat veut `--ombre-pied` :** l'ombre ordinaire, prise sous l'appui, était plus étroite que le coffre.
- **BiRefNet garde l'ombre peinte d'un objet posé :** une bande sous le coffre. On l'efface de la figure, en fond uni, puis on refait le masque.

**Ce que le Diablotin a appris** (22/12/2026), un petit démon accroupi, une figure du premier tour :
- **« imp » donne le petit démon sans les ailes ni le croissant de « demon »,** sur les six. « swept back » ne couche pas les cornes : elles montent toujours.
- **Un accroupi une main au sol, l'autre levée ouverte, sort sans guide,** sur cinq images sur six.
- **Un anneau « hanging from one horn » va à l'oreille ou au cou,** jamais à la corne.
- **« pale ash-grey skin » sort brune** quatre fois sur six sur un fond ocre ; la teinte se ramène par le code, en trois forces jugées dans l'arène.
- **Une main plantée plus bas que les pieds prend toute l'ombre :** `--ombre-corps --appui 20` la met sous les trois appuis.

**Ce que le Marchand d'âmes a appris** (23/12/2026), un boss à quatre bras dans une longue robe :
- **Quatre bras sortent en génération libre deux fois sur six,** en décrivant chaque paire par son geste ; deux bras partagent alors une manche. Les autres images en ont deux ou trois.
- **« leaning » et « holds out » ne sortent pas de face :** le corps reste droit, le contrat contre lui.
- **« sharply pointed hood » ne sort que deux fois sur six.** Dressée par le code derrière le galon, puis fondue à 0.45, la pointe laisse le masque intact.
- **« hiding the feet » laisse des chaussures** deux fois sur six ; les colonnes de la robe, prolongées jusqu'au sol, les couvrent.

**Ce que le Juge des damnés a appris** (23/12/2026), un boss assis sur un trône :
- **Un homme assis sort jambes croisées, le dos droit, les mains aux accoudoirs,** sur six images sur six, quoi que dise le prompt : une jambe repliée sur l'assise demande un guide.
- **Un petit objet « posé sur » un accoudoir flotte ou se déforme.** Retiré puis redessiné en grand par le code, contre le trône, il se repeint à 0.45, et l'on ne reprend de la repeinte que sa zone.
- **Changer les pièces change la palette, donc le corps :** la médiane, sans les couleurs d'une pièce retirée, a jauni des cheveux déjà validés. Une palette validée se fixe dans le script.
- **Un accent trop petit se perd dans la médiane :** le violet des yeux s'impose à la palette.
- **Une tête sur un fond clair jure avec les autres sur la carte :** elle se détache du décor, et un liseré clair d'un pixel rend les cornes noires lisibles sur le fond sombre du rond.
- **Une pièce de règle n'est pas forcément un objet du sprite :** la balance, dessinée en trois états puis retirée, est au moteur. Le demander avant de la dessiner.

**Ce que le Cerbère a appris** (23/12/2026), un boss à trois têtes qui se retirent, dessiné par le code puis repeint :
- **Une bête à plusieurs têtes ne sort pas en génération libre :** deux poitrails et des pattes en trop quatre fois sur six, et jamais la tête du milieu de face, gueule fermée. Dessinée en volume par le code (`creature_cerbere.py`) puis repeinte à 0.55, elle garde sa pose, ses têtes et ses quatre pattes sur trois images sur trois.
- **Une tête de face veut un corps de face :** le montage d'une tête de face sur un corps de trois quarts, même bien fondu, a été refusé.
- **Dessiner par le code donne les pièces :** le même rendu sans les têtes, calé sur les pattes, tombe juste sous la figure repeinte. Il se repeint à 0.45, et l'on n'en garde que ce que les têtes cachent : têtes posées, on retrouve la figure.
- **Les images d'une même esquisse se superposent :** le poitrail de l'une se greffe sur l'autre sans retouche de forme ; une repeinte à 0.3 fond les raccords, mais recolore des joints : on n'en garde que la zone touchée.
- **Des ombres translucides sur plusieurs calques ne se recouvrent pas :** sinon, l'arrondi d'Aseprite diffère de celui du code, et le contrôle de l'aller-retour refuse le sprite.
- **`creature_arc.py` se lance une fois à la fois :** deux lancements ensemble écrivent les mêmes fichiers de travail.
- **Une tête de carte montre un seul visage :** dans un rond de 84 pixels, trois têtes serrées sont confuses.

**Ce que l'Ange déchu a appris** (22/12/2026), un guerrier ailé en armure, le corps d'une image et les ailes d'une autre :
- **Deux images d'un même tour se combinent par le code,** quand leurs corps se superposent : le corps se découpe par un polygone, les ailes de l'autre passent dessous. Les plumes que cachait l'autre corps se prennent à l'aile d'en face, retournée. Aucune repeinte n'a été utile.
- **« wings spread wide and raised » ne lève les ailes qu'une fois sur six ;** ailleurs, elles s'arrondissent et retombent, ouvertes.
- **« pointing at the viewer », le bras baissé, donne un doigt vers le sol ;** la main, elle, est propre.
- **Un halo se dessine par le code,** en cases de quatre pixels, et se juge à la taille du combat : un anneau trop ouvert se lit comme des cornes, un anneau fendu en cinq comme un anneau entier.
- **Des ailes déployées font monter la taille d'un cran :** elles et la lance comptent dans la hauteur, et le corps rapetisse d'autant.

**Ce que le Tourmenteur a appris** (22/12/2026), un aveugle au fouet à lanières, une figure du premier tour et le bras d'une autre :
- **Un fouet à lanières sort par les mots,** quand on dit « a scourge, its six long black leather lashes [...] hanging straight down to the ground » : tenu et posé au sol sur cinq figures de six. « whip », lui, donne une corde (le Gardien du gouffre).
- **Une main ratée se remplace par celle d'une autre image du même tour :** même pose, même échelle. Le membre se copie depuis l'articulation, sa peau prend les tons de la figure clarté par clarté, une repeinte à 0.45 fond la jointure, et l'on n'en garde que le membre.
- **« hooks set in his shoulders » donne des tiges plantées droit.**
- **Un cuir noir se lit sur le sol des Enfers ;** éclairci en brun-gris, il s'y perd.

**Ce que le Fondeur a appris** (22/12/2026), un ouvrier trapu et sa louche, une figure du premier tour :
- **Une toile carrée (1280 × 1280) garde trapu un corps trapu,** et laisse la place d'un long outil en travers.
- **Un long outil tenu à deux mains en travers du corps sort bien,** mais son bout chargé se détache ou se double une fois sur deux : la louche est juste sur trois figures de six.
- **« a cast iron mask shaped as a grimacing face », sans « demon », ne donne pas de cornes ;** « his bald head bare above the mask » en fait un masque, pas un casque.
- **Un métal « molten » dans son récipient ne met pas le feu au corps.**
- **Un reflet chaud trop fort sur une peau grise fait de la chair :** 0.3 suffit.

**Ce que le Chien des enfers a appris** (22/12/2026), une bête maigre de trois quarts, trois tours :
- **Un nom de race donne le chien de race :** « greyhound-like » a sorti six lévriers sains. « a starved infernal beast, long, bony and high on its legs, its ribs, hip bones and jagged ridged spine jutting out » donne la bête.
- **Une toile en largeur ne baisse pas la tête à elle seule ;** la phrase du cou l'a fait en partie : « its neck stretched forward and its head hanging low below its shoulders ».
- **De trois quarts mais tourné vers le joueur :** la formule du Loup, plus « both eyes visible » et « its body slightly angled so that its flank and hind legs show behind on the right », en 1280 × 1280.
- **Une gueule fermée ne sort pas avec des crocs dans le prompt,** même « jaws clenched shut ». Elle se ferme par le code : la mâchoire du bas remonte telle quelle contre les dents du haut, sans repeinte.
- **Tirer le masque avant de noircir les pattes,** pour que l'ombre peinte reste distincte d'elles.

**Ce que le Damné a appris** (22/12/2026), un homme enlisé dans la cendre, une figure du premier tour :
- **Un corps enlisé sort du premier coup, sans jambes, sur les six,** écrit deux fois en positif : « buried up to his waist in a wide low mound of ash », puis « below the waist only the mound ».
- **« arms stretched out in front of him, trying to grab the viewer » lève les bras au-dessus de la tête,** sur les six : un bras vers le spectateur ne sort pas par les mots.
- **« broken bones half buried », loin du visage, n'en a pas fait une tête de mort.**
- **Un tas « low » sort haut :** il s'abaisse par le code, figure et masque ensemble, à 70 %, sans que l'écrasement se voie à la grille.
- **Une cendre d'un gris pur, claire, fait papier d'aluminium** sur un sol brun-rouge ; un gris chaud, un ton plus sombre, fait la cendre.

**Ce que la Méduse luisante a appris** (24/12/2026), une méduse d'après une image du propriétaire, une figure du premier tour :
- **Une image décrite en mots donne la pose et la répartition des couleurs sur les six,** quand chaque couleur est dite avec sa place (« cobalt blue along its top edge, … warm orange at its heart just above the rim »).
- **« ruffled ribbon arms » et « frilly arms » donnent des rubans lisses,** sur les six ; « low detail, simple shapes, simple shading » donne aussi des aplats de dessin vectoriel.
- **Une créature tout en longueur devient minuscule à hauteur égale :** à 180 pixels, elle n'en fait que 73 de large. On montre trois tailles dans l'arène.
- **La couleur la plus sombre d'une palette vive n'est pas une ombre :** ici, un violet franc. L'ombre se donne à la main, presque noire.

**Ce que l'Étoile tombée a appris** (24/12/2026), une roche en étoile, une figure du premier tour :
- **« five-pointed star » emporte la pointe cassée :** « the upper right point snapped off in a flat broken stump » ne l'a cassée sur aucune des six. Une forme géométrique sort entière et régulière ; ce qui l'abîme se pose par le code.
- **« dead fallen star », avec la matière, l'appui au sol et « the only light » au cœur, ne ramène ni ciel, ni halo, ni comète.**
- **Deux créatures du même tier se jugent côte à côte, en largeur aussi :** à 150 pixels, l'étoile, aussi large que haute, écrasait la Méduse, plus haute mais deux fois plus étroite.

**Ce que l'Œil errant a appris** (25/12/2026), un œil porté par des tentacules, une figure repeinte au quatrième tour :
- **« lowered halfway in a cold hostile squint » ne ferme pas une paupière :** l'œil reste grand ouvert, surpris, sur presque toutes les graines de trois tours. **Le regard se redessine par le code sur la figure retenue** (paupière en V qui coupe l'iris, fente noire, aucun reflet, crocs, cornes), puis se repeint en img2img : il a tenu sur les six images, à 0.45 comme à 0.6, sans que la pose bouge.
- **À 0.45, l'esquisse garde ses aplats ; à 0.6, elle se fond dans la matière.** On montre les deux : le propriétaire a retenu une 0.45.
- **La pupille en fente se perd quand le prompt s'allonge :** elle devient un trou de serrure. Elle se redessine de même.
- **Des tentacules « growing from the sides, coiling outward » décorent ; « crawling forward on them like an octopus walking on the sea floor, body held up high above the ground » les fait porter le corps,** sur les six.

**Ce que le Tentacule a appris** (25/12/2026), un corps sans tête ni membre, sorti d'un anneau d'eau :
- **« one curved pale horn hook in its center » ne met pas de crochet dans une ventouse :** sur les six graines, au mieux une rangée de dents sous le bout. **Les pièces répétées se dessinent par le code sur la figure retenue,** une par ventouse, dans le sens de la courbe, puis se repeignent en img2img : elles ont tenu sur les six, à 0.45 comme à 0.6.
- **À 0.6, la repeinte invente sur les grands aplats :** taches noires, ligne de petits ronds, ventouse abîmée. À 0.45, la peau d'origine reste ; c'est là que le propriétaire a choisi.
- **Une griffe sur chaque ventouse, du bout à la base, fait une rangée de doigts :** celles du bas restent nues.
- **Un bout effilé et recourbé devient vite une tête** (un œil, un bec, des dents) : à chercher sur chaque graine, et à effacer dans l'esquisse.
- **Un anneau d'eau peint avec la figure la pose sans ombre** (`--sans-ombre`). Le masque garde le gris du fond entre les vagues : il se repeint en gris-bleu sombre, et le bord se ramène à une ellipse.
- **Une créature mince se prend plus haute que son brief :** `H5` au lieu de `H4`, pour une largeur qui reste sous celle de l'Œil errant.

**Ce que la Stèle éveillée a appris** (25/12/2026), un objet dressé sur des jambes, sans tête ni bras :
- **« no head, no face, no arms, the slab itself is the whole body » suffit** à garder un objet sans visage, sur les six graines, sans « golem » dans le prompt.
- **La spirale et le croissant sortent presque toujours justes ; le double chevron, une fois sur six.** Un signe précis se dessine par le code.
- **Un signe gravé se dore sans repeinte :** on remplace les bruns du creux par deux ors, en gardant ses traits noirs et clairs. Pour effacer un vieux signe, une teinte de pierre prise à gauche et à droite sur chaque ligne ne laisse pas de rectangle visible, à l'inverse d'un aplat.
- **« one foot lifted in mid-step » ne sort sur aucune graine :** la dalle penchée porte seule le mouvement.

**Ce que le Cultiste a appris** (25/12/2026), la deuxième créature à deux sprites, masquée puis révélée :
- **La même graine, la phrase de pose et celle du visage changées, garde l'homme** : même robe, même capuche, même couleur, même hauteur, sur les quatre images. La forme la plus difficile d'abord, comme pour la Gargouille.
- **Un masque à un seul œil : « smooth egg-shaped porcelain mask, completely blank except for one single large black eye symbol painted in its center ».** « an eye symbol engraved in the middle, no eye holes » donne deux yeux percés.
- **Un masque tombé au sol sort en crâne, sur les six :** il se redessine par le code. Brisé par le milieu, il se lit comme une coquille d'œuf ; **un grand morceau qui garde le signe entier, et un éclat**, se lit tout de suite.
- **Un objet présent sur les deux sprites se dessine avec la même forme** (ici l'œil fendu) : c'est lui qui relie les deux.
- **La bascule se dit par la silhouette,** fermée puis ouverte : un trou noir sous une capuche se voit peu de loin.
- **« hunched forward, head bowed » n'a pas voûté une figure en prière :** elle reste droite, et va donc à la même taille que l'autre.
- **Une flaque noire peinte touche le trait noir de l'ourlet :** on garde la matière claire, on l'élargit d'un trait, puis on rebouche les creux.

**Ce que la Murène d'étoiles a appris** (25/12/2026), un long corps sans membre, six tours :
- **La menace vient de la pose avant le visage.** Dressée et gueule fermée, elle a l'air triste ou d'attendre, sur les six ; « its huge head held low near the ground and thrust forward toward the viewer, the back arched high above and behind the head, ready to pounce » la rend dangereuse d'un coup.
- **« coiled in one loose loop » fait un pneu fermé, sans queue ; « winding behind the head in big S curves » fait un vrai corps,** avec son bout de queue.
- **« giant moray eel sea monster » seul donne un serpent au ventre annelé.** « a real moray eel fish, smooth wet scaleless skin, blunt fish head » donne la murène.
- **La gueule fermée et la tête basse ne sortent pas ensemble :** elle s'entrouvre sur les six. Une bouche « downturned » donne un air triste, pas fâché.
- **Fermer une gueule béante par le code, puis repeindre, ne marche pas :** la tête tourne au reptile et au masque. Trop de surface à inventer ; mieux vaut un tour neuf.
- **Un corps sombre ne s'éclaircit pas par une courbe :** l'écart avec le décor ne monte pas et la rouille vire au violet.

**Ce que le Passeur a appris** (25/12/2026), un torse soudé à une barque :
- **Pour ôter des jambes, dire ce qui occupe leur place, pas qu'il n'y en a pas.** « no legs » les laisse sur les six images, un tronc de bois aussi ; « a dense mass of thick roots rises from inside the boat and becomes his belly », avec un corps « sunk waist-deep into the hull », les enlève des six.
- **Un objet long passe devant un autre si l'on dit ce qu'il cache :** « it crosses in front of the planks of the hull and hides a strip of them ». C'est encore rare, une image sur six ; « outside the boat » seul ne donne rien.
- **Un corps posé dans un objet paraît petit :** à hauteur égale, la barque en prend la moitié. Viser le haut de la fourchette.

**Ce que la Tentatrice a appris** (25/12/2026), une grande dame en robe, aux tentacules :
- **« a few small tentacles » en donne deux à quatre ; « about ten », avec leur place (à gauche, à droite, devant), leur forme et leurs longueurs inégales, en donne huit à douze,** et la robe s'ouvre sur elles.
- **« crown of black coral » donne des bois de cerf,** « fins instead of ears » des oreilles d'elfe, « fin veils » un châle : le modèle ramène l'inconnu au connu. Ici, les tentacules ont suffi à faire la créature des profondeurs.
- **Pour une image envoyée par le propriétaire,** mesurer ses couleurs et dire ce qu'on prend et ce qu'on laisse.
- **Les mèches d'un trait et les pièces flottantes** s'ôtent au masque, avant la grille.
- **Un boss debout tient au centre jusqu'à 435 pixels environ :** au-delà, sa barre de PV passe sous la barre du haut ; `creature_arc.py` le dit.

**Ce que le Reflet a appris** (25/12/2026), une silhouette tirée des portraits, sans génération :
- **En aplat, seul le contour parle :** un bouclier ou un livre fondu dans le corps disparaît, et le personnage avec lui. Ce que le héros tient passe en noir ; un trait clair (la tranche du livre) suffit à le nommer.
- **Un filet blanc d'un pixel** autour du noir le détache d'un décor sombre.
- **La tête de carte perd ses armes noires,** invisibles sur le fond de la carte, et porte dans l'image l'aura que le moteur dessine en combat.

**Ce que la Roue d'yeux a appris** (25/12/2026), un ange sans corps, fait d'anneaux et d'ailes :
- **« two pairs of wings » donne une seule paire, sur les six ;** « exactly four wings: two big upper wings raised…, two smaller lower wings below them pointing down, clearly separated by a gap » en donne quatre, sur les six.
- **Un objet composé se décrit pièce par pièce,** une phrase chacune : combien, quelle forme, où, ce qu'elle porte et ce qu'elle ne touche pas. L'anneau principal est alors sorti juste sur les six.
- **Réunir deux images par les mots marche** quand on décrit ce que l'œil y voit (« fanned like blades », « curving inward like scythes »), sans montage.
- **« thick solid gold hoops, interlocked like a gyroscope » donne de vrais anneaux ; « like an atom » donne des arcs fins, ou deux barres en croix.**
- **Le propriétaire ne veut pas de pièces copiées par le code** là où le modèle peut les dessiner : on demande d'abord au prompt.

**Ce que l'Archer a appris** (21/12/2026), né Arbalétrier, devenu archer après neuf tours :
- **Z-Image ne sait pas dessiner une arbalète,** ni par les mots ni par une esquisse. « crossbow », avec « stock » et « trigger », donne un fusil ; décrite en T, un arc tenu à l'horizontale comme une barre ; plantée au sol, un arc de bois cinq fois sur six. Une esquisse de la prise, d'après une image du propriétaire, a tenu la forme à 0,5 et 0,6, mais en aplats lisses ; à 0,7 et 0,75, la matière est venue et l'arme s'est défaite (un fusil à deux canons, un arc). **Après trois tours sans l'objet voulu, on propose au propriétaire de changer d'objet :** l'arc et sa flèche encochée sont sortis au premier tour, cinq images sur six, les mains justes, sans une retouche.
- **Une arme dessinée par le code sur une figure posée pour autre chose donne une prise fausse :** les bras tenaient une barre ; l'arbalète et la main greffées se lisaient, mais la manche s'étirait et la tenue n'était pas naturelle. La repeinture entière à 0,5 a fondu la matière sans corriger la pose. **L'objet tenu et les mains doivent venir de la génération, ensemble.**
- **Une esquisse en aplats nets se repeint en dessin vectoriel :** corps en boîte, traits cernés, aucune matière, à 0,5 comme à 0,6. Elle se peint irrégulière et ombrée, comme celles des boss ; sinon il faut monter à 0,7, où l'objet fragile se perd.
- **« keyhole badge » donne une clé ou une fente ;** « a small iron shield badge with a black keyhole » a sorti l'écusson au trou de serrure sur toutes les images.
- **Deux créatures d'une même élite se contrôlent côte à côte dans l'arène,** aux places 1 et 3 : l'Archer en paire tient sans se gêner.

**Ce que le Golem runique a appris** (14/12/2026), sept tours et trois créatures avant le golem moine :
- **Une créature en pièces détachées ne sort pas par les mots.** D'après une référence (un golem qui flotte, les bras en blocs séparés par du vide), « floating detached », « clear empty gaps of background between them », « held together by nothing », « no joints and no elbows » : quinze images sur quinze aux bras d'un seul tenant (tours 2 à 4), dont trois tournures sur une graine gardée. Ce vide-là se creuse à la main, ou se cherche sous guide.
- **« a thick round stone ring » donne un cerceau,** la sphère au milieu, sur six images sur six ; « a massive solid rounded stone shell like a thick carved boulder » l'a remplacé par un torse plein sur cinq sur six. Un mot de forme se prend au pied de la lettre.
- **Sur une graine gardée, changer la phrase d'une zone peut redessiner une autre zone :** la phrase des bras a changé les épaulières en cornes en trois arches arrondies, sans détacher les bras (voir aussi le Golem d'argile).
- **Une figure assise qui « lévite » sort sur un socle :** un disque de roche ou une étoffe pendante sous les jambes, sur quinze images sur dix-huit (tours 5 à 7), et sur toutes dès que les boules sont entrées dans le prompt. Il s'efface à la main (la coupe arrondie aux genoux, un contour, une bande d'ombre), ou se garde : le propriétaire l'a gardé.
- **Un « golem » moine sort en moine de chair couleur terre cuite :** nez, bouche, oreilles sur dix-sept images sur dix-huit (tours 5 à 7), malgré « a barely shaped face… no mouth ». Les jointures aux poignets et aux coudes, sur une graine, disent le golem ; le propriétaire a gardé le reste : « on parle d'un golem et non d'un humain ».
- **Un petit objet lumineux tenu ou flottant peut aller au moteur :** les boules, générées pour la composition, puis effacées de la figure (le fond local remis dans un disque autour de chaque boule, en épargnant les doigts) ; le sprite garde les paumes vides, et le brief note deux ancres en pixels du sprite livré. Six petites lueurs à 24 couleurs auraient été le risque connu.
- **Une créature qui flotte se pose sans ombre,** comme le Corbeau en vol : avec l'ombre, l'ellipse s'accrochait sous la pointe du socle. La lévitation ne se lit pas d'elle-même dans l'arc, la pointe posée sur la ligne : c'est au moteur de la faire flotter.
- **Une terre cuite ocre-rouge se génère sur un fond gris moyen,** pas sur l'ocre pâle du gabarit, où elle se confondrait. Le masque BiRefNet a été propre du premier coup.

**Ce que le Cavalier de la mort a appris** (13/12/2026), le seul ennemi monté, un cavalier et sa monture en un sprite :
- **Une créature montée sort en génération libre, sans guide :** « seen in three-quarter front view from the viewer's eye level, the horse standing still on all four hooves, its body turned toward the left of the image, its head lowered and its face turned toward the viewer » a donné la pose sur dix-huit images sur dix-huit, en trois tours ; aucun cheval cabré, aucun profil. Une jambe grise transparente derrière la monture sur trois images sur dix-huit ; aucun membre en trop.
- **Une référence donnée après le premier tour s'arbitre trait par trait :** la pose, l'arme, la monture, les couleurs, une question chacun au propriétaire ; les traits retenus s'écrivent avec nos mots dans le brief, et l'image ne sert jamais de source. Le prompt refait a tenu au premier tour qui l'a suivi.
- **Une matière claire écrite sur une bête noire déteint sur tout le corps :** « torn black hide and dirty ivory bone showing on its legs » a semé des plaques beiges sur la barde et le corps des six images du tour 2. La même phrase, de même longueur, en matière sombre (« black hide and dark steel greaves ») les a retirées sur la graine gardée et sur les cinq neuves, sans bouger la composition.
- **Un chanfrein en tête de dragon ne sort pas :** treize montures sur treize ont une tête de cheval, avec un chanfrein plat ou une plaque au front. Il se peint à la main, ou se cherche sous guide.
- **Un sigle « glowing faint cold blue » sur un objet orné d'or peut sortir d'or, sans lueur :** la lueur bleue va aux yeux et à une gemme, pas toujours au sigle. Le propriétaire a retenu la graine la plus ornée, au sigle d'or : il se retouche.
- **« its butt resting by the stirrup » ne tient pas une hampe en l'air :** le talon touche le sol, près de la jambe arrière, sur la plupart des images.
- **Une arme tenue droite compte dans la hauteur, comme la hache du Bourreau :** elle dépasse les cornes d'environ 50 pixels ; à `H9`, la monture et le cavalier paraissaient moins massifs que le Bourreau à `H10`. **Le propriétaire l'a porté à `H10`,** dans une boîte `H10 × L9`.
- **Archiver une grille avant de la refaire, puis vérifier :** `git mv -k` saute un fichier non suivi sans message, et la grille suivante l'écrase. Un `mv`, puis un `ls` du dossier d'archives, avant de relancer `creature_grille.py` ; une grille écrasée se refait à l'identique par la même commande.

**Ce que la reprise de l'Araignée venimeuse a appris** (02/12/2026), refaite depuis les mots parce qu'elle était trop mignonne :
- **« chunky simple shapes » arrondit une bête fine jusqu'à la peluche.** Le vocabulaire du tier 1 a fait de l'araignée du 01/12 une boule velue aux pattes en chaussons. Le corps décrit sec (une carapace dure et plate à arête, un abdomen ovale pointu vers l'arrière, des pattes maigres coudées en angles vifs, terminées en pointe, hérissées d'épines) et « sharp angular shapes » à la place de « chunky simple shapes » ont enlevé l'air mignon sur les douze images de deux tours. La variante s'écrit au tableau du vocabulaire, pour une créature anguleuse.
- **Sous Z-Image, une araignée sort vue de dessus, quelle que soit la phrase de vue.** « seen from the front at the viewer's eye level » puis « seen from the front at ground level, low camera angle, the spider rears up on its back legs, its front legs raised high toward the viewer, its abdomen hidden behind its raised body » : douze images sur douze en plan, l'abdomen en haut, et la paire avant levée sur aucune. Une posture de menace, sur une araignée, demande le guide en contours ; le propriétaire a gardé la vue de dessus.
- **Les deux yeux ronds reviennent sur une araignée sombre aussi,** et c'est eux qui la font mignonne : comme le 01/12, ils ont été repeints à l'étape 4, recouverts de la couleur de la tête dans une ellipse qui garde le noir de la carapace, puis huit yeux en ellipses. Une couleur de tête unie laisse un aplat plus lisse que le reste ; réduit au cinquième, il ne se voit plus, mais les reflets des yeux non plus.
- **L'ombre bute deux fois sur `MARGE` :** vue de dessus, la longue paire avant descend 46 pixels sous la paire des côtés ; `--pieds 170`, le plus haut permis, laisse l'ombre à 35 pixels sous elle. Le propriétaire l'a validée ainsi, plutôt que de changer l'outil.

**La variation sur une graine, ce que le Kobold a appris** (27/11/2026) :
- **Sous Z-Image, une graine garde sa créature d'un prompt à l'autre.** Retenue en génération libre, la graine 743595 a gardé la même tête, le même ventre, le même pagne et la même queue sur trois tours où l'on a changé la pose, puis la lance, puis les ailes : trois prompts par tour, sur cette seule graine (`--seed 743595 --nom <préfixe>_v1`…).
- **Le prompt suit chaque décision du propriétaire, dès qu'elle est prise.** Le propriétaire avait gardé les ailes que la graine lui donnait, mais le prompt disait encore « no wings » : la graine l'ignorait tant que la composition ne bougeait pas, puis l'a suivi dès que la lance l'a changée, et les ailes sont parties sur les trois images. Un trait gardé s'écrit en positif (« bat-like wings »), et ce qui le nie sort du prompt et des exclusions.
- **« short » ne pèse pas plus sur une lance que sur une dague :** « a short wooden spear » sort plus haute que le kobold.

**Ce que la Ronce a appris (26/12/2026), pour les créatures du Vide :**

- **L'esquisse du code sert à choisir, pas à générer.** Elle règle avec le propriétaire la matière, la silhouette et la taille avant le brief ; il a ensuite refusé qu'elle soit repeinte, et le prompt seul a donné six images plus riches.
- **« Almost pure black » tire la couleur du lieu vers le gris.** La teinte se reprend par le code, sur la figure, sans toucher au dessin : `python creature_vide.py teinte <nom> <figure brute> <figure>`.
- **Des épines « large, widely spaced » sortent quand même fines et serrées,** sur les six images.
- **L'ombre peinte au sol revient à chaque image** malgré « isolated » : elle s'efface du masque, puis `--ombre-flaque` pose la vraie.

**Ce que la Pleureuse a appris (26/12/2026) :**

- **« softly rounded over the top of her head » a donné un voile rond sur les six images,** sans une seule cagoule pointue.
- **« a row of gothic pointed arches embroidered along the hem » sort sur l'ourlet une fois sur trois,** en socle de pierre une fois sur trois, et pas du tout le reste du temps.
- **Une figure aux grands aplats se teinte plus sombre :** `--force 0.72`, sinon le corps sort en couleur et non en encre.
- **Un bas étalé demande `--ombre-flaque --appui 34` :** la flaque devient un ovale à plat sous tout l'appui. Sans `--appui`, les pans flottent.
- **Le nettoyage du fond par sa couleur perce une peau claire :** les mains, couleur chair, étaient proches du fond ocre ; la zone des mains s'exclut du nettoyage.

**Ce que le Heaume vide a appris (26/12/2026) :**

- **Une armure aux pièces séparées ne sort pas au prompt :** zéro sur six, malgré « separate armor pieces floating apart » et « wide empty gaps ». Le générateur relie toujours. On prend la meilleure armure entière et on l'éclate à la découpe (`creature_heaume_vide_decoupe.py`, avec l'accord du propriétaire) ; des plaques aux bords francs s'y prêtent.
- **Une figure grise aux aplats clairs se teinte à `--force 0.42` ;** à 0.8, le fer sort orange vif.
- **« worn forged iron, dents, rivets » sème des mouchetures blanches,** qui se confondent avec le blanc du regard : elles s'effacent avant la teinte.
- **Des arêtes orange demandent un fond gris pâle,** et non ocre.

**Ce que le Cornu a appris (26/12/2026) :**

- **« a mane of tall torn black flames with dark red edges » donne une crinière de flammes sans feu orange ni halo,** six fois sur six.
- **« two huge closed fists planted on the ground » sort des pattes griffues à plat,** six fois sur six : la bête l'emporte sur les poings.
- **Un crâne demandé « dark red » sort ivoire :** la teinte le ramène au rouge sombre, à `--force 0.36`.
- **« blank flat white eye sockets » ne sort plein que deux fois sur six ;** deux triangles blancs, posés sur la figure avant la teinte, suffisent.
- **Quatre pattes à des hauteurs différentes demandent `--ombre-flaque --appui 20`,** sinon celles de derrière flottent.

**Ce que le Noyé a appris (26/12/2026) :**

- **Un nombre se dit une seule fois :** « four huge tentacles », puis « two thick tentacles » et « two thinner tentacles », en donnent souvent cinq ou six.
- **Un corps suspendu ne sort pas au prompt :** les pieds descendent aussi bas que les porteurs, six fois sur six. La découpe allonge les porteurs sous la hanche (`creature_noye_decoupe.py`, 22 %), sans rien redessiner.
- **« bloated » donne un corps musclé et sec,** six fois sur six.
- **De petits glaçons disparaissent à la grille :** un détail qui dit un pouvoir se demande gros, ou se pose à la main.
- **Les restes de fond pris dans des mèches se retirent du masque par zones,** au plus près : une zone trop large troue la peau et le tissu de même clarté.

**Ce que le Paladin oublié a appris** (29/12/2026), un héros déjà connu dans deux autres poses, à genoux puis cambré en l'air :

- **La taille d'une nouvelle pose se prend sur le même personnage debout,** jamais sur la créature dont on reprend la pose. Le cambré avait reçu les 275 pixels du Premier Héros ; le Paladin en fait 330 debout, et il paraissait rétrécir en quittant le sol. Le buste était juste, tout le manque était dans les jambes.
- **L'esquisse se montre à côté du personnage debout et de ses autres poses, à la même échelle, avant toute génération.** Seule, ou seulement dans le décor, l'erreur de taille n'a pas été vue : elle a coûté un tour et un sprite.
- **Une pose qui hésite se choisit sur des mannequins :** trois poses simples, à la bonne taille, côte à côte, ont suffi au propriétaire pour trancher. De face, un dos cambré se voit peu ; c'est la tête renversée qui le porte.
- **Une esquisse repeinte sous Z-Image garde la tête renversée à 0.65, mais laisse le tissu en aplats ; à 0.8, le tissu devient vrai, mais la tête se redresse.** Vrai sur deux tours, à une graine près. Comme toutes les images partent de la même esquisse, le corps de l'une et la tête de l'autre s'alignent à deux pixels près : on les assemble par le code, avec le devant du col.
- **Un objet lâché se tire du sprite d'avant, sans génération :** découpé dans la figure brute, ses parties cachées dessinées, puis tourné et écrasé (0.42) pour être à plat. Une ombre de créature le fait flotter : un filet de deux pixels contre lui le pose.

**Ce que la Mage oubliée a appris** (29/12/2026), la même demande que le Paladin, pour un personnage à visage découvert et à cape :

- **Une pose déjà réussie en esquisse se tente aussi en génération libre.** Six images repeintes de l'esquisse et six libres, la tenue du personnage debout décrite pièce par pièce : les douze avaient la pose et la tête renversée. L'esquisse tenait mieux les couleurs, mais imposait la forme raide de sa cape ; les libres étaient plus vivantes, et le propriétaire en a retenu une.
- **Les couleurs d'une image libre se ramènent par le code à celles de la première pose :** une teinte et une saturation par pièce, les clartés gardées, sur les masques SAM3 de chaque mot. La cape grise, le corsage violet et les galons dorés n'ont pas demandé un second tour.
- **La figure corrigée se regarde à la taille du jeu avant de se montrer.** Des yeux blancs nets en grand se perdaient dans les joues claires une fois sur la grille : le visage est assombri et les orbites creusées pour que le blanc soit seul.
- **Les cheveux de moins de 5 pixels se retirent du masque avant la grille,** sinon elle les casse en points isolés.
- **Un objet rond lâché, un bâton, se tourne sans s'écraser ;** l'écrasement de 0.42 est pour un objet plat, comme une épée. Un chapeau vu d'un peu haut se pose sur son bord en le redressant.

**Ce que le Berserker oublié a appris** (30/12/2026), le premier sprite livré d'après des images faites hors de ComfyUI :

- **Quand Z-Image rate la même chose tour après tour, une image d'un autre modèle entre dans la chaîne à l'étape 5.** Après sept tours, les haches et les petits détails restaient faux ; deux images de Nano Banana, apportées par le propriétaire, ont suffi. Le masque, la grille et le contrôle dans le décor ne changent pas.
- **Deux images faites séparément ne montrent pas tout à fait le même homme :** le casque, la carrure et le pantalon diffèrent d'une pose à l'autre. Le propriétaire l'a accepté.
- **Le prompt d'une image faite ailleurs se note au brief le jour même :** ceux-ci sont perdus pour la chaîne.

### 4. Vérifier l'anatomie, et corriger

**Compter les membres, les mains et les armes.** Le générateur en ajoute volontiers un. Il laisse aussi une trace de ce qu'on retire : une manche vide, une moitié de main.

On corrige sur l'image source, en gardant toujours l'originale à côté (`<nom>_figure_brute.png`) :
- **Pour une petite forme posée sur un fond propre,** recopier la bande propre juste à côté. Si cette bande est penchée, compenser son décalage.
- **Pour retirer un pan entier :**
  1. Retailler la forme **par le code** : tracer le nouveau bord, et remettre du fond au-delà.
  2. Laisser ComfyUI ne retoucher **qu'une bande étroite le long de ce bord**, en mode retouche (`comfy_gen.py --retouche`), avec un denoise d'environ 0.55. On lui donne l'image sous le nom `<préfixe>_assemblage.png`, et le masque, blanc sur la bande, sous `<préfixe>_bande.png`. Faire trois graines et choisir.
- **À ne pas faire : donner à ComfyUI toute la zone à repeindre, sans guide de repeinte.** Il reconstruit la forme d'origine, en suivant ce qu'il voit autour.
- **Une piste plus courte, à confirmer : la repeinte guidée.** `comfy_gen.py <préfixe> "<prompt>" --creature --retouche --repaint 1.0 --zone X0,Y0,X1,Y1` repeint un rectangle entier, à débruitage complet. Le ControlNet reçoit l'image, noire dans la zone, et accorde la zone à ce qui l'entoure. Le prompt décrit ce qui doit s'y trouver, et les exclusions ce qu'on retire. Essayé le 13/11/2026 sur le troisième bras de la Faucheuse, bras et manche d'un seul coup, sur la figure brute : deux graines sur trois les retirent en gardant le manche de la faux, la troisième casse le manche. Sans le guide, sur les mêmes graines, la manche revenait à chaque fois. Le propriétaire n'a pas encore jugé ces images.

Après chaque correction, on revérifie l'anatomie sur l'image entière.

### 5. Détourer par le masque

`python comfy_masque.py <nom>_figure.png <nom>_masque.png` demande à ComfyUI le masque de la créature (BiRefNet), blanc sur la créature. Le masque se range avec la créature : il sert à rejouer l'étape 6.

- **Une figure de Z-Image n'a pas de grille peinte :** le détourage par cases de 8 pixels (`creature_detour.py`) ne s'y applique pas.
- **Le masque retire le plus souvent l'ombre peinte au sol.** Ce qui en reste, collé aux pieds, s'efface de la figure avant le masque, comme pour l'ancienne chaîne ; l'ombre du sprite est posée par le code (étape 6).
- **Un halo,** un grand disque clair derrière la créature, n'est pas retiré : on change de graine.

**À contrôler :** le masque, posé sur la figure. Aucune tache du fond ne doit y rester, et aucune partie fine ne doit manquer (doigts, arme, lambeaux).

### 6. Mettre sur la grille fine

`python creature_grille.py <nom>_figure.png <nom>_masque.png <nom>.aseprite --gabarit <code>` ou `--taille-h N --taille-l N`

**La grille fine** (décision du propriétaire du 27/11/2026, sur les maquettes du [plateau sans cadre](../../docs/possible_upgrades/27-11-2026_plateau_sans_cadre/27-11-2026_etude_plateau_sans_cadre_Opus5.md)) : **un pixel du sprite vaut un pixel d'écran en 1080p.** La figure est rognée sur son masque, puis réduite à `H` pixels de haut :
- **chaque pixel prend la moyenne des pixels de la créature qu'il couvre,** sans le fond : le fond ne déteint pas sur le bord ;
- **l'alpha est tranché à 128 :** un pixel couvert à moitié par la créature en fait partie ;
- **la palette est la palette propre de la créature, à 24 couleurs** (`--couleurs`) : la médiane, puis les accents gardés, comme dans l'ancienne chaîne, mais sans la fusion à 12. Chaque pixel prend la plus proche en Lab, sans trame.

**Aucun nettoyage, aucune passe de netteté** (décision du propriétaire du 27/11/2026). À un pixel d'écran, un pixel isolé se lit comme une texture, pas comme une saleté. C'est la palette à 12 couleurs et le nettoyage, plus que la grille, qui appauvrissaient les sprites de l'ancienne chaîne : à hauteur égale, la grille fine leur donne quatre fois plus de pixels et deux fois plus de couleurs (le Gobelin passe de 6 851 à 27 036 pixels).

**La taille se choisit, la densité est unique.** La figure est réduite jusqu'à tenir dans sa boîte, choisie au brief et jugée à l'étape 7, sans être déformée : la plus contraignante des deux mesures décide, et l'outil dit laquelle. `--gabarit <code>` lit la boîte dans l'[index des gabarits](tailles/gabarits.md) ; `--taille-h N` et `--taille-l N` la donnent librement, ensemble ou seules, dans les index des [hauteurs](tailles/hauteurs.md) et des [largeurs](tailles/largeurs.md) : `H8` fait 330 pixels de 1080p. `--hauteur H` et `--largeur L`, en pixels, servent un cas hors de l'échelle, que le propriétaire décide. Changer la taille ne demande que de rejouer cette commande.

**Le sprite a deux calques :** Ombre, une ellipse aplatie de la couleur la plus sombre de la palette, un peu plus large que l'appui, sous les pieds ; puis Créature. **Le sol est à 12 pixels du bas du canevas,** et le centre au milieu de sa largeur : c'est ainsi que le jeu pose la créature. Les pieds sont la rangée la plus basse de la silhouette ; `--pieds R` les donne quand une arme ou une queue descend plus bas qu'eux. `--sans-ombre` laisse le calque vide, pour une créature qui ne touche pas le sol, ou dont la robe traîne par terre (la Liche mineure, le 16/12/2026). **L'ellipse de l'outil ne suit que la rangée la plus basse :** elle se redessine sur l'empreinte entière quand les appuis sont à plusieurs hauteurs (les quatre sabots du Cavalier) ou quand un accessoire planté devant descend plus bas que le corps (les anneaux du Démon à genoux, qui paraissait flotter).

L'outil affiche la taille du sprite, ses couleurs et le nombre de pixels en trait d'un pixel de large : un trait fin (la hampe d'une lance) peut se perdre à cette densité.

**Trois autres ombres, pour les cas à part :** `--ombre-corps` pose une ombre large et transparente sous tout le corps (décision du propriétaire du 15/12/2026, sur la Mère des araignées) : pour une grande bête dont les pattes se posent à des hauteurs différentes, que l'ombre ordinaire fait flotter. `--ombre-pied` pose une ombre qui suit le bord du pied, dense puis transparente (décision du propriétaire du 16/12/2026, sur le Roi des slimes) : pour un corps posé à plat, dont le pied large recouvre les deux autres. `--ombre-flaque` pose une flaque opaque et déchirée, à filaments (décision du propriétaire du 26/12/2026, sur la Ronce) : pour les cinq créatures du Vide, des ombres encore collées au sol.

### 7. Contrôler dans l'arc, puis faire valider le design et la taille

`python creature_arc.py .work/<nom>_arc <place>=<nom>.aseprite [<place>=<voisin>.aseprite ...] --heros <héros détouré.png>`

La créature est posée **dans l'arc du plateau retenu sur maquette**, à un pixel d'écran par pixel d'art, sur les trois décors de combat (forêt, donjon, cimetière), avec ses voisines et le héros. `<place>` va de 0 à 4, de gauche à droite : 2 est le centre, le plus loin. L'outil écrit un écran entier par décor, puis une planche des gros plans, chaque créature agrandie deux fois sur chaque décor. Il dit aussi la place qui reste entre la tête et la barre du haut, une fois la barre de PV posée (B93).

Trois questions :
- La silhouette se lit-elle au repos, sur chaque décor ?
- Les traits fins tiennent-ils ?
- La taille est-elle juste, face au héros et à ses voisines ?

**La hauteur comprend l'arme levée :** `--hauteur` mesure la silhouette entière. Le Squelette, à 270 pixels avec son épée au-dessus de la tête, en garde basse, ne fait qu'environ 230 pixels du crâne aux pieds, et paraît plus petit que le Gobelin (262) ou le héros (268). Le propriétaire l'a validé tel quel (29/11/2026) ; à l'étape 6, on dit l'écart au propriétaire s'il y a une arme levée.

**Une taille refusée se rejoue à l'étape 6,** avec une autre taille, puis ce contrôle. Pour choisir, on peut rejouer la grille dans `.work/` à plusieurs tailles et montrer une planche qui les compare sur le même décor, comme pour le Paladin : rien d'autre n'est à refaire. **Le propriétaire tranche ; c'est la validation du design.**

### 8. Les calques, en option

Après la validation du design et de la taille, et seulement si la source éditable est voulue (décision du propriétaire du 27/11/2026) : les calques par mots de l'ancienne étape 6, `<nom>_calques.json`. **L'outil des calques ne lit pas encore la grille fine :** `creature_mots_layers.py` travaille en cases de 8 pixels (`CELL`, `REACH`, les seuils de taches). Il s'adaptera quand un sprite en demandera.

### 9. Retoucher dans Aseprite

On reprend à la main ce que la grille a perdu. Une retouche porte sur quatre fois plus de pixels que dans l'ancienne chaîne : c'est de la peinture fine.

## L'ancienne chaîne : 128 × 192, jusqu'au 27/11/2026

**Elle est remplacée par les étapes 5 à 9 ci-dessus** (décision du propriétaire du 27/11/2026). Elle reste décrite ici parce que les sprites livrés avant cette date en sortent (le Squelette, la Faucheuse, et les versions 128 × 192 du Gobelin, du Slime et du Kobold, aux archives), et parce que ses calques par mots (ancienne étape 6) sont ceux de la nouvelle étape 8, une fois l'outil adapté. Le canevas y était fixe, 128 × 192, généré huit fois plus grand ; la palette fondue à 12 couleurs, nettoyée, puis retouchée case par case ; le contrôle se faisait dans le cadre du tier, sur les fonds de fenêtre.

### Ancienne étape 5 — Détourer et poser dans le cadre

`python creature_detour.py <figure.png> <préfixe>`. La créature est détourée seule : aucun fond n'entre dans son sprite.
- **Le détourage se fait case par case**, sur les cases de 8 pixels du LoRA. Chaque case est comparée au fond local, mesuré autour d'elle.
- **Les petits trous fermés sont bouchés.** Un grand espace fermé par la créature reste du fond, comme l'intérieur d'une anse ou l'espace entre un bras et le corps.
- **Une case dont le cœur a pour couleur dominante le fond reste du fond** (décision du propriétaire du 26/11/2026), même si la moitié de ses pixels s'en écarte, et même au milieu d'un petit trou à boucher. Un trou d'une ou deux cases se bouche toujours : un grain clair peint sur la jambe du Gobelin y laissait un trou transparent. Ce sont les fentes étroites, d'une case, entre un bras et le torse, et le bord des contours sombres : l'étape 6 les lisait dans le gris du fond, en bandes grises le long du corps. Le fond se compare à celui de la case, mesuré autour d'elle, et à celui de toute l'image : près de la créature, le fond mesuré se teinte de ses couleurs. Sur le Gobelin de Z-Image (elusarca 44909), 87 cases sortent de la silhouette, et la forêt se voit entre le bras et le torse. Sur les figures déjà livrées, qui ne sont pas refaites, la règle en retirerait 24 au Gobelin, 47 à la Faucheuse et 102 au Squelette : le long du bâton, entre les côtes, au bord de la robe, et quelques cases claires au bord de son ombre peinte.
- **Les pieds vont sur la ligne de sol**, par cases entières. Sans ombre peinte, l'outil prend le bas de la silhouette pour les pieds et la place tout seul.
- **`--ombre-peinte`** sert quand le générateur a peint l'ombre au sol avec la créature : le bas de la silhouette est alors l'ombre, pas les pieds. L'outil affiche la largeur des dernières rangées. On y lit la rangée des pieds, là où la silhouette s'élargit en ombre, et on relance avec `--pieds R`. La Faucheuse : `--ombre-peinte --pieds 185`.
- **Une ombre peinte qui remonte au-dessus de la ligne de sol,** autour des pieds, s'efface de la figure avant le détourage (décision du propriétaire du 25/11/2026, sur le Gobelin). Sinon, le mot du corps la prend aux calques : celle du Gobelin restait presque toute au Corps, l'Ombre n'en gardant que la frange sous le sol. Son gris sans teinte, plus sombre que le fond et plus clair que les contours, redevient le fond de sa rangée ; on détoure ensuite sans `--ombre-peinte`, et le code pose sa propre bande d'ombre (étape 6).
- **`--masque <masque.png>`** remplace le détourage par le code par le masque de `comfy_masque.py`, pour un fond taché (étape 3). Ce masque retire l'ombre peinte, mais en laisse des restes collés à la créature : **`--miettes`** les retire, en reconnaissant le ton du fond, assombri (27 cases sur le Rat géant).
- **Une figure générée sur une toile plus petite que le cadre** est posée telle quelle, sans redimensionnement, centrée et les pieds au sol.

Trois fichiers sortent : la figure cadrée (`<préfixe>_cadree.png`), sa silhouette (`<préfixe>_silhouette.png`, une case par pixel du sprite) et la créature sur un fond vif (`<préfixe>_detouree.png`).

**Une question ouverte, le raccord au sol.** Le bas d'une créature doit paraître posé sur le sol de n'importe quel biome, et chaque fond doit pouvoir accueillir n'importe quelle créature. Ce raccord touche les deux à la fois, comme la position où poser la créature sur chaque fond. Il sera travaillé avec le workflow des fonds et des biomes.

**À contrôler :** `<préfixe>_detouree.png`. Il ne doit rester aucune tache du fond uni, et aucune partie fine ne doit manquer (doigts, arme, lambeaux).

### Ancienne étape 6 — Ramener sur la grille et séparer en calques

`python creature_mots_layers.py <préfixe> <nom>.aseprite --recette <nom>_calques.json --apercu <fond.aseprite> <nom>_<biome>.aseprite`. On obtient :
- **le sprite seul**, sur fond transparent : c'est le livrable. Il entre dans le jeu en deux commandes de `export_jeu.py` : `--calques Créature` vers `../../assets/data/enemies/<id>/sprite.png`, puis `--calques Ombre` vers `sprite_shadow.png`, chacune avec `--taille` celle du canevas (un héros : `assets/data/classes/<id>/combat.png` et `combat_shadow.png`). Le liseré est abandonné depuis le 25/11/2026 ;
- **un aperçu**, la créature posée sur un fond de fenêtre de son biome, pour la retoucher en situation. Tant qu'un biome n'a pas ses fonds, on prend ceux de la forêt ;
- **la planche des calques** (`<préfixe>_calques.png`), chaque calque seul sur un fond vif.

**Les pixels isolés proches de leurs voisines sont repris** (décision du propriétaire du 26/11/2026), avec la palette propre. Un pixel qu'aucune voisine directe ne partage prend la couleur la plus fréquente de ses huit voisines de la créature, si elle en a au moins trois et qu'elle lui est proche, à moins de 22 en Lab. Deux passages. Un détail franc reste : un œil, un reflet, une tache claire peinte par le générateur. Sur le Gobelin de Z-Image, avec la règle de l'étape 5, les pixels isolés passent de 15 % à 6 % de la créature. **Les points clairs sont retirés** (décision du propriétaire du 26/11/2026) : une tache d'une couleur, de 2 cases au plus, plus claire de 15 que toutes ses voisines, prend la couleur la plus fréquente autour d'elle. Ce sont les petits reflets que Z-Image sème sur une peau, que la reprise des pixels isolés gardait, trop contrastés. Un croc, plus grand, reste. Sur le Gobelin de Z-Image, à 12 couleurs : 33 points retirés, et les pixels isolés passent de 6 % à 3 %. Les deux jaunes des yeux se fondent en un, et la gemme garde un seul sarcelle.

**Les petites taches se fondent dans la surface qui les entoure** (décision du propriétaire du 26/11/2026, sur six zones qu'il a entourées sur le Gobelin de Z-Image). Une tache d'une couleur, entourée pour 60 % au moins par une seule autre, prend celle-ci : une nuance (moins de 20 en Lab) jusqu'à 16 cases, un reflet qui raye la peau ; une tache contrastée jusqu'à 3 cases, un point sombre ou un grain gris. Le générateur sème ces grains sur une peau, et à la taille du sprite ils ne dessinent rien. Ce que la règle épargne :
- **les accents**, les couleurs à plus de 25 de toutes les autres (les yeux, les crocs) : une tache ne s'y fond pas, et ils ne se fondent pas, sauf une case seule de leur couleur, comme un grain d'acier sur la peau ;
- **le contour :** un trait au bord de la silhouette, plus sombre de 10 que ce qui l'entoure.

Sur le Gobelin : 91 taches fondues ; la main, le poing, la jambe et le coude entourés sont nets. **Deux zones restent pour la retouche à la main :**
- **le reflet du ventre**, une raie claire de 21 cases : il a la taille des deux reflets des arcades (23 et 31 cases), qui dessinent le visage, et une règle de taille ne les sépare pas ;
- **la paupière droite**, où deux sombres de même clarté, le brun (68, 51, 35) et l'olive (58, 57, 10), alternent dans le même trait : aucune des deux n'entoure l'autre. À 11 couleurs, ce sont les deux bruns qui se fondent, pas ces deux-là.

Le propriétaire les a fait retoucher case par case, sur une copie (26/11/2026) : la raie du ventre reprend la peau, et la paupière tout entière le brun, avec la case brune seule du haut de l'iris rendue au jaune. 26 cases. C'est l'origine de la passe de netteté, en fin d'étape.

**La grille se lit sur la créature elle-même.** L'outil affiche sa netteté, et s'arrête sous 3. **Une image de Z-Image se lit en grille fixe** (`--grille-fixe`, décision du propriétaire du 26/11/2026) : Z-Image imite le pixel art sans le poser sur une grille, et l'outil découpe alors la figure cadrée en cases de 8 pixels, calées sur le cadre, sans chercher de grille peinte. L'option reste explicite : sans elle, une image SDXL dont la grille s'est perdue est toujours refusée. Essayé le 26/11/2026 sur la graine 44909 d'elusarca, avec la recette du Gobelin : les quatre calques se découpent, et l'aller-retour dans Aseprite est identique. Les calques suivent la règle commune : chaque calque est un objet complet, complété sous ceux qui le couvrent.

**Chaque créature a sa palette propre** (décision du propriétaire du 26/11/2026). L'outil la tire de l'image source : 24 couleurs principales, par la médiane des couleurs de ses cases, puis jusqu'à 8 accents pour les petites taches vives que la médiane écrase (les yeux), chacun pour une tache d'au moins 3 cases que les couleurs principales rendent à plus de 12 en Lab. **Puis la palette se réduit à 12 couleurs** (décision du propriétaire du 26/11/2026, `--couleurs` pour une autre valeur) : la médiane laisse des tons presque en double, quatre peaux moyennes à moins de 2 l'une de l'autre sur le Gobelin, qui ne font que du bruit. Les couleurs se fondent deux à deux, en moyenne pondérée par leurs cases, en commençant par la paire qui coûte le moins : son écart au carré, pesé par la taille des deux (méthode de Ward). Deux tons en double se fondent d'abord ; deux grandes surfaces distinctes restent séparées, même proches. Fondre simplement les deux plus proches avait mêlé les os de la ceinture à la peau, à 15 l'un de l'autre. Deux couleurs à plus de 25 ne se fondent jamais : un accent garde la sienne, et la palette peut dépasser 12. Chaque case prend la plus proche de ces couleurs, sans trame. Le `.aseprite` reste indexé, sur cette palette : elle se retouche couleur par couleur. L'aperçu ajoute à sa suite les couleurs du décor.

**La cible : 4 couleurs de base, à 3 clartés chacune** (décision du propriétaire du 26/11/2026, sur le Slime, pour toutes les créatures à partir de lui). Une couleur de base qui n'a pas besoin de trois clartés en prend moins, et une créature qui n'a pas besoin de quatre couleurs de base en prend moins : la palette peut compter moins de 12 couleurs. **L'outil ne range pas encore la palette en 4 × 3 :** la fusion de Ward s'arrête à 12, sans former de familles. Sur l'essai du Gobelin de Z-Image, ses 12 couleurs se groupaient à peu près en 4 olives, 4 bruns, 2 gris, un sarcelle et le jaune des yeux. On regarde à l'étape 6 si la fusion tient la cible, et l'outil gagne un mode 4 × 3 seulement si elle ne la tient pas (choix du propriétaire, 26/11/2026).

**Pourquoi pas Apollo :** il n'a ni olive ni vert-jaune terne. Sur le Gobelin de Z-Image (elusarca 44909), la peau olive à 112° de teinte partait vers ses verts à 126°, 134° et 145°. Le Gobelin devenait plus vif de 40 %, et 37 % de ses cases changeaient de teinte de plus de 35° ou de clarté de plus de 18 : un grain de trame sur la peau, des points brun-rouge, des oreilles beige rosé au lieu de brun olive. Avec sa palette propre (32 couleurs), l'écart moyen à la source tombe de 21 à 2,6, et sa vivacité reste celle de la source.

**`--apollo` garde l'ancienne mise sur Apollo,** celle des créatures livrées avant le 26/11/2026 : elle les redonne à l'identique. Ce qui suit la décrit.

**Avec `--apollo`, une couleur vive se range par sa teinte, sans changer de clarté.** Chaque case prend la couleur d'Apollo la plus proche. Pour une couleur vive, la teinte compte plus que la clarté : un ivoire dans l'ombre ne vire pas au gris bleuté. Le Gobelin a montré la limite de cette règle :
- Apollo n'a pas d'olive. La peau olive est donc partie vers les deux crèmes les plus pâles de la palette, et son ombre est devenue plus claire que sa lumière.
- Depuis le 25/11/2026, une couleur vive se compare à l'angle de sa teinte, et sa clarté ne peut s'écarter de plus de 15 sans compter en entier. Le code est dans `bg_import._distance`.
- Rejouée sur la figure du Gobelin, la règle rend une peau dans les verts d'Apollo, de l'ombre au reflet.
- Elle ne change presque rien ailleurs : 8 cases de la Faucheuse, l'ocre de la tenue et du bouclier du Squelette un ton plus sombre, et environ 3 % des cases des fonds de fenêtre de la forêt, dont les bruns tirent un peu plus vers le roux.
- Les fichiers déjà livrés ne sont pas refaits.

**La planche des calques se regarde aussi pour ses couleurs, pas seulement pour son découpage.** Une peau qui sort pâle se signale au propriétaire avant la validation du design : ensuite, c'est tout le corps qu'il faut reprendre.

**Le premier calque est toujours l'ombre.** Le propriétaire l'a décidé le 13/11/2026, sur [maquettes](../../docs/presentations/2026-11-13_ombre_au_sol_creatures_maquettes.pptx) :
- **peinte par le générateur,** sous la ligne de sol, elle est gardée telle quelle. Celle de la Faucheuse porte le bas de sa robe : la retirer couperait la robe sur une ligne droite ;
- **sinon, le code en pose une :** une bande pleine, de la couleur la plus sombre de la palette, en ellipse aplatie sous ce qui repose au sol. L'arme ne compte pas : elle peut descendre plus bas que les pieds.

L'outil refuse une recette qui ne livre pas ce calque.

**Les calques se découpent par des mots.** Le modèle SAM3 isole dans l'image ce qu'un mot anglais désigne : « scythe », « robe », « shield ». La créature ne déclare donc que ses calques et leurs mots, dans `<nom>_calques.json`, rangé avec elle. Il n'y a aucun seuil de couleur à régler, et la même recette sert à toute forme de créature. Celle du Squelette :

```json
{
  "calques": ["Ombre", "Robe", "Bouclier", "Arme", "Os"],
  "mots": {"Arme": ["staff"], "Bouclier": ["shield"], "Robe": ["clothes"], "Os": ["skeleton"]},
  "sous_le_sol": ["Arme"]
}
```

- **`calques` :** du bas vers le haut. Le premier est toujours l'ombre. Ce qui passe devant va au-dessus : les os après l'arme, parce que la main serre le manche.
- **`mots` :** pour chaque calque, les mots qui le désignent. **L'ordre compte :** chaque calque réclame ses cases à son tour, et une case déjà prise ne change plus de main. On va du plus sûr au plus large. « skeleton » désigne aussi la tenue : il passe après « clothes », et ne garde que les os.
- **`sous_le_sol` :** les calques qui ont le droit de descendre sous la ligne de sol, comme une arme plantée. Tout le reste, sous la ligne de sol, est l'ombre peinte. Ces calques ne comptent pas non plus pour placer l'ombre du code.
- **`passe_sous`,** facultatif : `{"Corps": ["Tête"]}`, pour un objet qui passe en entier sous un autre. Un calque n'est complété, par défaut, que sous ce qu'il encadre de près, à moins de 8 cases : assez pour une main sur un manche, pas pour le corps d'une bête sous sa tête.
- **`ombre_sous`,** facultatif : `["Corps"]`, pour une créature vue de dessus, dont tout le corps touche le sol. Sans ombre peinte, le code pose alors l'ombre sous l'empreinte entière de ces calques, décalée de trois cases vers le bas, et non en bande sous les pieds.
- **`miettes`,** facultatif : `{"Corps": "Tête"}`. Les morceaux détachés du premier calque vont au second : les moustaches du Rat géant, que « rat » désigne et pas « head ». **Il ne sert pas quand un calque qui couvre coupe le premier en morceaux :** sur le Kobold, le Pagne coupe le Corps en deux, le buste et les jambes, et `{"Corps": "Ailes"}` a donné aux Ailes les jambes et la queue avec les quatre griffes visées. Ces cases restent alors à la passe de netteté ou à la retouche.

**Les mots se cherchent sur une planche, avant d'écrire la recette :**

`python comfy_masque.py <préfixe>_cadree.png <planche.png> --mots scythe robe skeleton hand`

La planche montre ce que chaque mot isole, en quatre secondes par mot. Un mot ne rend pas toujours ce qu'on attend :
- **« bones » ne rend que le crâne.** Les os s'obtiennent par « skeleton », réclamé après la tenue.
- **« shadow » n'est pas fiable :** sur la Faucheuse, il désigne la lame de la faux. L'ombre se prend donc sous la ligne de sol, jamais par un mot.
- **Un pluriel n'est pas un singulier :** sur la Faucheuse, « hand » rend une main et « hands » l'autre. On donne les deux.
- **Un détail peut n'avoir aucun mot :** les chiffons des genoux du Squelette restent avec les os. C'est une retouche de l'étape 8.
- **Une paire peut ne rendre qu'une moitié :** sur le Kobold, « wings », « wing », « bat wing » et « left wing » ne rendent qu'une aile, « right wing » l'autre ; « bat wings » et « dragon wings » rendent les deux. On essaie le nom de la paire avec son espèce.

**Ce que fait l'outil des mots qu'on lui donne :**
- **Une case qu'aucun mot ne réclame suit ses voisines.** L'outil affiche combien de cases les mots ont réclamées : 93 % pour le Squelette, 98 % pour la Faucheuse.
- **Chaque calque est complété sous ceux qui le couvrent,** là où il les encadre : masquer la main laisse voir le manche, masquer les os la tenue.
- **Un mot qui ne désigne rien arrête l'outil,** qui le nomme.

**Pourquoi les mots,** depuis le 13/11/2026. La recette d'avant triait les cases par leur couleur et leur forme, avec des seuils réglés pour chaque créature. Sur les deux créatures existantes, les mots rendent des objets entiers là où elle rendait des pointillés : les os du Squelette passent de 482 cases éparses à 933 d'un seul tenant. Le propriétaire a jugé ce découpage bien meilleur.

**Sans ComfyUI, une recette par le code reste possible.** `creature_squelette_layers.py` trie le Squelette et la Faucheuse par la couleur et la forme, avec `--manche` et `--bouclier`. Elle ne sert qu'à une créature en tenue, avec des os et une arme à manche. Écrire une telle recette pour une autre forme demande du code. Deux principes s'y appliquent :
- **Une couleur ne suffit pas.** Sur la grille, des matières différentes tombent sur les mêmes gris. On combine la couleur avec la forme : une droite pour un manche, une tache reliée à l'arme pour une lame.
- **En cas de doute, regarder l'image source.** Elle garde des nuances que la grille a fondues ensemble.

**À contrôler :** la planche des calques. Il ne doit y avoir aucun morceau d'un objet rangé dans le calque d'un autre, et aucun objet coupé en deux.

**Une correction de forme demandée sur la planche se fait par le code, sur une copie,** puis passe par la même porte : sur le Kobold, la hampe redessinée en ligne droite, en paliers réguliers, sur 4 cases de large, et les cases isolées du Corps reprises. **Elle ne se rejoue pas par la recette,** qui ne touche que le découpage : si l'étape 6 est rejouée, on rejoue le script de correction sur sa sortie, puis les retouches. Le script reste dans `.work/`, jetable : le brief garde sa règle, de quoi le réécrire.

**Puis la passe de netteté** (décision du propriétaire du 26/11/2026) : l'agent cherche à l'œil les détails que les règles de la mise sur la grille ont laissés, et les retouche case par case. Le but est un sprite avec moins de détails et aucun pixel posé au hasard. Les règles fondent les grains, les points et les petites taches. Il reste ce qu'une règle ne trie pas sans casser un détail voulu : sur le Gobelin, le reflet du ventre avait la taille des reflets des arcades, qui dessinent le visage.

1. **Repérer.** `python creature_retouche.py reperer <nom>.aseprite .work/<nom>_reperes.png --brouillon .work/<nom>_brouillon.json` numérote les candidats sur une planche, à côté du sprite net, avec un repère toutes les 8 cases. Il y en a trois sortes :
   - **un trait :** une tache de 2 à 40 cases, entourée pour moitié au moins par une seule couleur, nettement plus claire ou plus sombre qu'elle. C'est un reflet sur une surface unie ou une ombre en miettes ;
   - **deux tons :** une petite tache collée à une couleur de même clarté, d'une autre teinte. C'est un trait qui hésite entre deux sombres, comme la paupière brune et olive du Gobelin ;
   - **dans un accent :** une case d'une autre couleur qui mord dans un œil ou un croc.
2. **Trier à l'œil.** L'outil propose large : 80 candidats sur le Gobelin, dont la plupart dessinent quelque chose. On regarde le sprite agrandi, zone par zone : le visage, les mains, le ventre, les jambes, l'équipement. **Ce qui dessine reste :** l'arcade, le pli du nez, le contour, la ceinture, le bord d'une paupière. **Ce qui ne dessine rien à la taille du sprite part :** un reflet sur une surface unie, un trait qui hésite entre deux couleurs, une case qui entame un œil. L'agent ajoute ce que l'outil n'a pas trouvé.
3. **Faire valider la liste.** L'agent montre au propriétaire la planche des repères et les zones qu'il retient, chacune avec la couleur qu'elle prendra. **Le propriétaire tranche.** Il peut aussi entourer lui-même des zones sur une capture : on part alors de ses cercles.
4. **Écrire les retouches** dans `<nom>_retouches.json`, rangé avec la créature. On prend dans le brouillon les candidats validés, et on leur donne un nom de zone :
   ```json
   {"retouches": [
    {"zone": "reflet du ventre", "de": [164, 166, 111], "vers": [129, 135, 78], "cases": [[68, 116], [68, 117]]}
   ]}
   ```
   `vers` est toujours une couleur du sprite : la retouche ne change pas la palette.

   **La couleur d'arrivée se choisit case par case, en regardant les surfaces autour** (décision du propriétaire du 26/11/2026, sur le Slime). La couleur que l'outil propose est celle qui entoure la tache en majorité : elle ne tient pas compte de la forme. Sur le Slime, la première planche avant / après a été refusée, alors que les zones étaient les bonnes : deux cases sombres sous le contour du sommet, passées au noir, épaississaient le contour, alors que la gelée claire de dessous était la bonne couleur ; un trait noir posé à la frontière entre deux tons de vert, passé au vert le plus sombre, laissait une tache plus sombre que ses deux voisins. On lit donc les couleurs autour de chaque case. Une case sur une frontière prend le ton du côté où elle tombe, pour que la frontière continue la ligne qu'elle suit au-dessus et au-dessous. Une zone peut ainsi se scinder en plusieurs retouches, une par couleur d'arrivée : « côté clair », « côté sombre ».
5. **Appliquer sur une copie :** `python creature_retouche.py appliquer <nom>.aseprite <nom>_retouches.json .work/<nom>_retouche.aseprite .work/<nom>_avant_apres.png --apercu <nom>_<biome>.aseprite .work/<nom>_retouche_<biome>.aseprite`. La planche montre chaque zone agrandie, avant et après, puis la créature entière sur son fond. **L'accord du propriétaire sur cette planche est une porte.**
6. **Une fois l'accord donné,** on archive d'abord le sprite et l'aperçu d'avant la retouche (décision du propriétaire du 26/11/2026), selon la règle du [README des outils](../tools/README.md) : dans `art_src/archives/<famille>/tier_<n>/<date>_avant_retouche/`, sous leurs noms d'origine. Puis on rejoue la même commande, avec pour entrées les fichiers archivés et pour sorties le sprite et l'aperçu du dossier de la créature.

**Une case qui n'a plus la couleur attendue arrête l'outil.** Les retouches portent sur le sprite que la recette de calques vient d'écrire. Si l'étape 6 est rejouée, la recette réécrit le sprite, puis on réapplique les retouches. Si ses couleurs ont changé, on refait le repérage.

Sur le Gobelin de Z-Image : 3 retouches parmi les 80 candidats, pour 26 cases. Ce sont la paupière droite, une case de l'iris et le reflet du ventre. L'outil redonne au pixel près la retouche validée à la main.

### Ancienne étape 7 — Contrôler en situation, puis faire valider le design

Greffer le sprite sur les trois fonds de son biome, puis le poser dans le cadre de son tier, sur l'écran de combat, à côté des créatures des autres tiers. La planche se fait en une commande :

`python creature_controle.py <sprite.aseprite> <tier> <planche.png> --voisins <autres sprites>`

- **Les fonds sont ceux de la forêt** par défaut ; `--fonds` en nomme d'autres.
- **Le cadre est tracé par `frame_tier.py`.** Sa fenêtre fait 64 × 96, la moitié du sprite : il est agrandi deux fois pour l'accueillir.
- **La planche ne montre pas l'écran de combat entier :** le cadre y tient lieu de l'écran.

Trois questions :
- La silhouette se détache-t-elle de chaque fond ?
- Les pieds tombent-ils sur le sol ?
- Le tier se lit-il, par le détail ?

Tant que le propriétaire ne l'a pas validé, on revient aux étapes précédentes. **Si la créature paraît trop grande devant son fond,** on la réduit (voir [Réduire une créature validée](#réduire-une-créature-validée)).

**La taille du brief se juge ici, pas avant :** la génération libre sous Z-Image sort des figures de 60 à 90 % de la hauteur. Le Kobold, voulu à 50 %, sorti à 70 %, a été jugé trop petit sur son fond et agrandi à 120 % (le propriétaire, 27/11/2026). **Si la créature paraît trop petite,** on l'agrandit (voir [Agrandir une créature validée](#agrandir-une-créature-validée)).

### Ancienne étape 8 — Retoucher dans Aseprite

On reprend à la main les fragments mal rangés, les bords et les détails que la grille a perdus.

### Réduire une créature validée

Une créature validée peut paraître trop grande devant son fond. **On ne la régénère pas avec un guide plus petit :** le générateur déborde de son guide (la Faucheuse occupe 95 % de la hauteur pour un guide de 62 %), et il remplit la place libérée avec ce qu'il veut, comme un second squelette. On réduit la figure retenue, puis on la fait repeindre légèrement :

1. **Réduire la figure et ses guides** autour du milieu des pieds, qui ne bouge pas :
   `python creature_reduire.py reduire <figure.png> <préfixe des guides> <préfixe de sortie> <facteur> --ancre X,Y`
2. **La faire repeindre** par `comfy_gen.py`, sur sa graine et avec son prompt, en `--creature --guide base` et à un denoise de 0.35. La repeinte rend au pixel art sa grille.
3. **Vérifier que la grille est retombée** sur 8 pixels : `python creature_reduire.py grille <image repeinte>`. L'outil affiche la netteté de la grille, en largeur et en hauteur. **Elle revient affaiblie :** pour le Squelette, à 70 % et 0.35, elle vaut 7,4 et 3,8, pour un minimum de 3, quand la Faucheuse, générée directement, atteint 30. À 80 % et 0.35, elle n'était pas retombée. Entre deux facteurs qui plaisent autant, on garde le plus net.

On essaie plusieurs facteurs, et le propriétaire choisit. L'image retenue devient la figure brute, et la version pleine taille va aux archives. La suite reprend à l'étape 4.

**Une figure de Z-Image, ou générée sans guide, se réduit sans repeinte** (décision du propriétaire du 26/11/2026, sur le Slime, à 70 %). Z-Image ne peint pas de grille, et l'étape 6 la lit en grille fixe : la repeinte n'a rien à rendre. Essayée à 0.35, elle troublait un peu la gelée et semait des points sombres à 60 %, et à la taille du sprite elle redonnait presque au pixel près la figure réduite seule. Une créature sans guide n'a ni pose ni contours : `creature_reduire.py` n'écrit alors que la base, qui devient la figure brute. Elle n'embarque pas de réglages : son brief nomme la génération d'où elle vient. **La réduction défait la passe de netteté :** toutes les cases ont changé, et le repérage se refait sur le sprite réduit. Sur le Slime, la réduction a pointé le bas des deux yeux et ouvert le contour en haut à gauche, sur deux cases brunes du fond.

### Agrandir une créature validée

Une créature validée peut aussi paraître trop petite devant son fond (le Kobold, 27/11/2026). **On l'agrandit comme on la réduit, sans régénérer :** `creature_reduire.py reduire` prend un facteur au-dessus de 1, autour du milieu des pieds, qui ne bouge pas.

1. **Choisir le facteur sur une maquette :** le sprite agrandi case par case, pieds fixes, sur un fond de son biome, à plusieurs facteurs, avec la part de la hauteur et de la largeur qu'il prend. **La largeur est la limite :** le sprite ne s'élargit pas, et ce qui dépasse est coupé au bord. Le Kobold : à ×1.1, 76 % de la hauteur et rien de coupé ; à ×1.2, 83 %, le bout d'une aile coupé ; à ×1.3, les ailes, la lance et la queue coupées. **Le propriétaire tranche :** ×1.2.
2. **Agrandir les deux figures,** la brute et la corrigée, avec le même facteur et la même ancre : la correction de la figure (une ombre peinte effacée) n'a pas à être refaite. Les bases écrites remplacent `<nom>_figure_brute.png` et `<nom>_figure.png` ; les versions d'avant vont aux archives, avec le sprite, l'aperçu et les retouches. Une figure de Z-Image ne se repeint pas, comme pour la réduction.
3. **Reprendre à l'étape 5 :** le détourage, puis les calques par la même recette, avec leur porte. Les corrections de forme se rejouent, leurs coordonnées agrandies et leurs couleurs reprises dans la nouvelle palette, qui bouge de quelques unités. **Une largeur choisie en cases reste en cases :** la hampe du Kobold garde ses 4 cases, et s'affine donc un peu devant le corps. La passe de netteté est entièrement à refaire : sur le Kobold, 39 candidats, dont 16 retenus. Puis le contrôle en situation.

## Le dossier d'une créature

**Les créatures sont rangées par famille, puis par tier :** `art_src/sprites/<famille>/tier_<n>/`. Une famille regroupe les formes d'une même créature d'un tier à l'autre : la Faucheuse est le Squelette de tier 3, dans `squelette/tier_3/`. **La famille est la créature elle-même, jamais un groupe de créatures** comme « vermine » ou « bêtes » : le Rat est dans `rat/` (décision du propriétaire du 13/11/2026). **Une créature sans autre forme est sa propre famille,** à son nom : `corbeau/tier_1/`, `kobold/tier_1/` (décision du propriétaire du 25/11/2026) — la plupart des familles n'auront qu'un tier. **Une famille qui prévoit plusieurs formes peut porter son nom au pluriel :** `slimes/`, pour le Slime et les trois slimes élémentaires, tous de tier 1 et rangés ensemble dans `slimes/tier_1/` (décision du propriétaire du 26/11/2026). Ce n'est pas un groupe de créatures : ce sont les formes d'une même créature. **Les héros sont rangés à part, sans tier :** `art_src/sprites/heros/<classe>/`, un dossier par classe (`heros/paladin/`), décision du propriétaire du 29/11/2026, sur le Paladin. C'est la seule exception à la règle de la famille : les trois héros forment un trio, et aucun n'a d'autre forme. Ils prennent le vocabulaire du tier 3, celui du sprite le plus vu du jeu. **Un boss va dans le dossier `boss/` de sa famille,** à la place du tier : `araignee/boss/` (15/12/2026). Les fichiers portent le nom de la forme, `<nom>` (`squelette`, `squelette_faucheuse`) :

| Fichier | Rôle |
|:---|:---|
| `<nom>_brief.md` | Le brief : les réponses du propriétaire, le prompt en cours et le journal des tours |
| `<nom>.aseprite` | Le sprite, sur fond transparent : le livrable, exporté par `export_jeu.py` en deux PNG, `assets/data/enemies/<id>/sprite.png` (calque Créature) et `sprite_shadow.png` (calque Ombre). Ses calques : Ombre, puis Créature, ou ceux de sa recette de calques (étape 8) |
| `<nom>_masque.png` | Le masque de la figure par BiRefNet (étape 5), d'où la grille fine se rejoue |
| `<nom>_calques.json` | S'il y a des calques : leur ordre, et les mots qui désignent chacun (étape 8) |
| `<nom>_retouches.json`, `<nom>_<biome>.aseprite` | Ancienne chaîne seulement : les retouches de la passe de netteté, et l'aperçu sur un fond de fenêtre. Ils vont aux archives avec la version 128 × 192 qu'ils accompagnent |
| `<nom>_figure_brute.png` | La dernière génération, intacte : celle d'où la figure est tirée. Quand la figure vient d'une réduction ou d'une variation, c'est l'image repeinte ; les générations d'avant vont aux archives. Elle embarque ses réglages (`comfy_meta.py lire`) |
| `<nom>_figure.png` | L'image corrigée, d'où le sprite est tiré |
| `<nom>_pose.png`, `<nom>_edges.png` | Les guides de génération, la pose et l'équipement en contours, sous les noms que les outils leur donnent : `<dossier>/<nom>` sert tel quel de préfixe à `creature_reduire.py`. L'image de départ unie (`_guide.png`) n'est pas gardée : le script de pose la réécrit |

Le script de pose, un par créature, va dans `art_src/tools/creature_<nom>_pose.py`, à côté de `pose.py` qu'il importe. La recette de calques est un fichier de la créature, pas un script : `creature_mots_layers.py` la lit. Les fichiers de travail restent dans `art_src/tools/.work/`, que git ignore.

**On ne supprime rien :** une version remplacée ou un essai abandonné va dans les archives (voir les règles communes du [README des outils](../tools/README.md)).
