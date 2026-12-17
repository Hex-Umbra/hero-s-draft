# Brief — Mère des araignées (araignee, boss)

**État :** **livré sur la grille fine ×1, design, taille et ombre validés par le propriétaire le 15/12/2026** (étape 7, dans l'arc, entre deux Araignées venimeuses, sur la forêt, le donjon et le cimetière), à 640 de large : la créature fait 639 × 384, l'ombre sous tout le corps (`--ombre-corps`). Figure : la graine 646412 du tour 2, l'abdomen de 458081 et les marques de 304157 greffés. Exportée dans le jeu le 17/12/2026 (`assets/data/enemies/mere_araignees/`). **Un seul sprite pour l'instant :** la phase 2 se tranchera avec ses mécaniques (le propriétaire, 15/12/2026). Reste à faire : le sprite de ses œufs, des ennemis à part.

## 1. Identité

**Proposé par l'agent et validé tel quel par le propriétaire le 15/12/2026**, d'après la demande du propriétaire (« commencer avec la mère des araignées ») et le cadrage des boss (cadrage du bestiaire, §1.35, B288 à B292) :

- **Famille :** `araignee`, la forme haute de l'Araignée venimeuse (tier 1).
- **Dossier :** `art_src/sprites/araignee/boss/`. Les boss sont hors de l'échelle 1 à 5 (B47) : le workflow ne prévoit que `tier_<n>/`.
- **Nom de la forme :** `mere_araignees` (fichiers `mere_araignees_*`).
- **Niveau de détail :** celui du tier 5, le plus riche ; le workflow n'a pas de ligne pour un boss.
- **Ce qu'elle est :** une araignée entière, géante, chargée d'œufs ; pas une femme-araignée.
- **Ce qu'elle garde de l'Araignée venimeuse :** la carapace sèche et anguleuse presque noire, les rayures pâles de l'abdomen, la grappe de huit yeux, les pattes maigres à épines (relevé sur le sprite livré, qui ne montre pas de goutte de venin).
- **Ce qui la distingue :** la masse, et les œufs.
- **Biome :** la forêt. Contrôle dans l'arc, seule au centre, sur les trois décors.
- **Sprites :** deux, un par phase : chargée d'œufs, puis les œufs éclos. Aucun sprite intermédiaire d'animation pour la `0.7.0` (le propriétaire, 15/12/2026).
- **Ce qu'elle fait en combat** (pour mémoire, rien n'est fixé) : du Poison, et l'appel de ses petits, des Araignées venimeuses.

**Amendé par le propriétaire le 15/12/2026, après le tour 1 :** les œufs ne sont plus sur son abdomen ; ils apparaîtront en combat comme des ennemis que le joueur peut attaquer. Ils demandent donc leur propre sprite et leur propre brief. La phase 2 (« les œufs éclos ») n'a plus d'objet sous cette forme : le propriétaire ne voit pas, à ce jour, comment modifier le sprite pour une phase à part ; il tranchera avec les mécaniques.

## 2. Corps et pose

**Proposé par l'agent et validé par le propriétaire le 15/12/2026 :**

- **Humanoïde :** non.
- **Morphologie :** une tête-carapace basse et large, une arête au milieu, huit yeux en grappe ; un abdomen énorme, dressé derrière elle, plus haut que tout le reste ; huit pattes longues et maigres, coudées en angles vifs, terminées en pointe ; de gros crochets courbes.
- **Orientation :** de face, à hauteur d'yeux, et non vue de dessus comme l'Araignée venimeuse.
- **Geste :** la paire de pattes avant levée haut, en menace, les crochets ouverts ; les six autres plantées, largement écartées. Le même geste aux deux phases.
- **Le compte des pattes :** quatre de chaque côté, comptées par le propriétaire.
- **Guide :** un guide en contours dès le premier tour, sans étalonnage en génération libre : l'Araignée venimeuse est sortie vue de dessus quelle que soit la phrase. Le propriétaire valide le guide avant toute génération. Le risque connu : un rendu en aplats (le Slime d'orage).
- **Taille :** hors des index, qui s'arrêtent à 390. Trois tailles sur maquette (silhouette provisoire, deux Araignées venimeuses à ses côtés) : A 390 × 249, B 520 × 332, C 640 × 409. **Retenue par le propriétaire : C**, une boîte de 640 de large (`--largeur 640`) ; la hauteur suit la figure, 440 au plus, barre de PV comprise. Ses pattes touchent celles de ses petits aux places voisines : accepté.

**Amendé par le propriétaire le 15/12/2026, après le tour 1 :** une vue plus de face. La tête et les chélicères viennent au premier plan, l'abdomen ne dépasse plus que par le haut, derrière la carapace. À 640 de large, l'esquisse fait 427 de haut ; il reste 12 pixels sous la barre du haut, la barre de PV posée.

**La pose retenue, celle de la graine 646412 (15/12/2026) :** aucune patte levée en menace. Les huit sont posées comme chez une vraie araignée, et la paire du fond passe le plus haut. Le réalisme l'emporte sur le geste.

## 3. Équipement

**Proposé par l'agent et validé tel quel par le propriétaire le 15/12/2026 :**

- **Arme, bouclier :** aucun. Les crochets et les deux pattes levées en tiennent lieu.
- **Les œufs, phase 1 :** des grappes d'œufs ronds collées sur l'abdomen dressé, donc visibles de face au-dessus de la tête ; de tailles inégales, pris dans des nappes de soie épaisse et opaque. La tête et les pattes restent nues, pour la lecture.
- **Les œufs, phase 2 :** les mêmes grappes, crevées : coques ouvertes au creux noir, soie déchirée en lambeaux. Les petits ne sont pas peints sur elle : ils sont les ennemis à ses côtés.
- **Accessoires :** aucun. Ni toile autour d'elle, ni fil qui pend, ni proie, ni cocon : la toile est un décor, et les fils fins passent mal le masque.
- **État :** une vieille bête, la carapace épaisse, entaillée et ébréchée, les épines des pattes longues ; ni plaie ouverte, ni sang.

**Amendé par le propriétaire le 15/12/2026, après le tour 1 :** ni œufs ni soie sur elle. L'abdomen est nu : des plaques de chitine et les rayures pâles. Les deux points « Les œufs » ci-dessus ne valent plus.

## 4. Tenue, couleurs, style

**Proposé par l'agent et validé tel quel par le propriétaire le 15/12/2026 :**

- **Tenue :** aucune : la carapace de chitine, et la soie sur l'abdomen.
- **Le corps :** brun-noir charbonneux et terne, presque noir sur la carapace, reflets gris froid sur la chitine, comme l'Araignée venimeuse ; les pattes annelées de noir et de brun-gris ; les rayures os pâle de l'abdomen, là où les œufs ne le couvrent pas.
- **Les œufs :** ivoire sale, tirant sur le jaune, ombrés de brun ; la soie gris-blanc, plus froide. C'est la grande zone claire de la créature, celle qui la détache des décors sombres.
- **Les yeux :** huit, noirs et luisants, un reflet net chacun ; jamais deux gros yeux ronds, qui font mignon.
- **L'accent :** le venin vert acide, sur les crochets seulement, la seule couleur vive.
- **Fond de génération :** gris moyen : un fond clair imiterait les œufs et la soie, un fond sombre la carapace.
- **Ce qu'elle ne doit pas être :** une araignée d'Halloween, une bête mignonne ou en peluche, une mygale toute velue, une femme-araignée, un crabe ou un scorpion.

**Amendé par le propriétaire le 15/12/2026, après le tour 1 :** plus d'ivoire ni de soie. Les rayures os pâle de l'abdomen et les reflets gris froid sont ses seules zones claires.

## Le prompt en cours

**Celui du tour 3, accordé par l'agent à la pose retenue le 15/12/2026 :** la phrase des pattes ne demande plus la paire avant levée. Celui du tour 1 est embarqué dans ses images (`comfy_meta.py lire`).

- **Vocabulaire :** celui du tier 5 sous Z-Image, avec la matière en mots.
- **Prompt :** dark fantasy pixel art of a grim, menacing giant spider broodmother, an enormous old spider with four long thin legs on each side of its body, a wide low armoured carapace head with a ridge down its middle and a tight cluster of eight small glossy black eyes, seen straight from the front at the viewer's eye level, its face, its two heavy armoured jaws and its fangs in the foreground facing the viewer, the top of its huge rounded bare abdomen rising behind its head, all eight legs planted wide on the ground like a real spider, bent at sharp angles at the knees and ending in sharp points, the rear pair arching highest behind the others, two long curved fangs hanging under its head, clean readable silhouette, highly detailed, intricate ornate details, sharp angular shapes, rich shading, thick chipped and scarred chitin plates, long stiff spines along its legs, overlapping chitin plates on its abdomen, full body, nothing else in the image, isolated on a solid flat uniform medium grey background, no texture, muted colors, dull charcoal brown-black body almost black on the carapace, cold grey highlights on the chitin, legs banded in black and dull grey-brown, jagged pale bone stripes across its abdomen, acid green venom on the tips of its fangs, 16-bit, crisp pixels
- **Exclusions** (pour mémoire : sous Z-Image, le négatif ne joue pas) : halloween, cute, scenery, landscape, ground details, parchment, paper texture, grunge, textured background, vignette, gradient background, stains, cartoon, flat shading, simple shapes, mobile game, glossy, halo, plush, fluffy, furry tarantula, two big round eyes, human torso, woman, crab, scorpion, extra legs, spider web, hanging threads, prey, cocoon, eggs, silk
- **Esquisse :** `creature_mere_araignees_pose.py`, refaite après le tour 1, sur une toile en largeur (1536 × 1024). Elle écrit l'esquisse peinte (`_base.png`) et le pourtour de la silhouette seul (`_edges.png`). Le guide en contours du tour 1 n'est plus dans le script.
- **Recette**, depuis `art_src/tools/` :
  `python creature_mere_araignees_pose.py .work/mere_araignees`
  a) depuis l'esquisse peinte, sans guide : `python comfy_gen.py .work/mere_araignees "<prompt>" --creature --guide base --pose 0 --edges 0 --depth 0 --denoise 0.75 --size 1536x1024 --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --graines 3 --nom mere_araignees_t2_a --exclure "<exclusions>"`
  b) sous un guide lâche, la silhouette seule : la même commande avec `--guide guide --edges 0.35 --edges-fin 0.4 --denoise 1.0 --nom mere_araignees_t2_b`
  c) le tour 3, depuis la figure retenue copiée en `.work/mere_fig_base.png` : la commande a) sur le préfixe `.work/mere_fig`, à `--denoise 0.5` puis `0.65`, trois graines chacune
- **À la grille :** `--largeur 640`.

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 (15/12) | 6 graines neuves : 401850, 505952, 160687, 543866, 997340, 178023 | Le premier tour, sous le guide en contours (0.55, jusqu'à 60 %), Z-Image et elusarca à 0.8, 1536 × 1024, la phase 1 | — (montré au propriétaire) | **La pose tient sur les six** : de face, l'abdomen dressé, la paire avant levée, quatre pattes de chaque côté, le fond gris uni. **Mais le tracé est recopié au trait :** l'abdomen en disque parfait, les pattes en tubes lisses, les œufs en billes posées à l'endroit exact des cercles ; un rendu en aplats, loin des autres sprites. Absents des six : la soie, les épines, les entailles, la chitine. **Un second visage sur l'abdomen** (des yeux, ou une bouche) sur les six, plus ou moins net ; le venin vert dessus sur 505952, au bout des pattes levées sur 997340. Sur cinq, la tête est claire, ivoire, et les yeux pâles se lisent comme des œufs ; 401850 seule a la tête sombre et des yeux sombres, la plus proche du brief |
| 2 (15/12) | a) depuis l'esquisse peinte, sans guide, force 0.75 : 646412, 842159, 132953 ; b) sous la silhouette seule, 0.35 jusqu'à 40 %, force 1.0 : 755480, 713934, 818889 | Le design : vue de face, sans œufs ni soie ; et la tenue de la pose, l'esquisse contre la silhouette | **646412**, au choix du propriétaire : « la plus représentative d'une vraie araignée », trait pour trait, les deux mandibules, les huit pattes aux bons endroits | **Le pixel art et la matière reviennent sur les six**, la vue de face tient, plus de second visage. **a) l'esquisse tient mieux le brief :** couleurs sourdes, quatre pattes de chaque côté. 842159 est la plus proche : la paire avant levée, les huit petits éclats d'yeux, le venin vif aux crochets ; restent les bouts de pattes arrondis et les rayures pâles presque absentes. 646412 : huit pattes justes, six yeux, une pièce brune au-dessus des mâchoires ; la paire haute est celle du fond, elle monte puis redescend derrière les autres. 132953 : quatre yeux, des palpes aussi longs que des pattes, donc dix pattes à l'œil. **b) la silhouette laisse trop inventer :** deux yeux ronds sur les trois, des pattes en plus sur 713934 et 818889 (cinq par côté au compte de l'agent), deux pattes fantômes et quatre défenses sur 755480, de l'orange sur 818889, dont les rayures d'abdomen sont pourtant les meilleures |
| 3 (15/12) | img2img depuis `mere_araignees_figure.png`, sans guide. Force 0.5 : A 363483, B 280464, C 686003 ; force 0.65 : D 458081, E 304157, F 847242 | L'image de départ, la figure corrigée ; la phrase des pattes, accordée à sa pose | Aucune : le propriétaire garde la figure, et y fait greffer l'abdomen de la D et les marques de la E | **La pose et les huit pattes tiennent sur les six : seul le visage change, et aucun ne garde les huit yeux.** A, la plus proche : quatre yeux, carapace usée, taches bleues et vertes parasites près des mâchoires. B : une petite tête séparée, des yeux sur les mâchoires. C : quatre yeux, quatre pointes au lieu de deux. D : deux gros yeux, mais un bel abdomen en plaques ; plus de venin vert aux mandibules. E : deux grappes d'yeux et des marques os pâle sur la carapace, les plus belles ; pas de petits crochets. F : une bouche aux dents vertes |

## Après la génération

- **L'anatomie (étape 4, 15/12/2026) :** huit pattes, quatre de chaque côté, confirmées par le propriétaire ; deux mandibules. Deux retouches par le code sur `mere_araignees_figure.png`, l'originale gardée en `_brute` : le bout des deux pattes du fond, une tache gris uni, peint comme celui des autres (contour, reflet, poils) ; deux petits yeux copiés sous les yeux extérieurs, pour passer de six à huit.
- **La greffe (15/12/2026) :** par le code, l'abdomen de 458081, teinté sur celui de la figure, ses zones gris clair réchauffées vers l'os (elles avaient le gris du fond) ; les marques de 304157, celles de gauche affinées et mises en miroir, repeintes en os usé. La figure d'avant est dans `art_src/archives/sprites/araignee/boss/2026-12-15_avant_greffe/`.
- **Le masque et la grille :** BiRefNet garde les poils ; deux éclats de fond bouchés entre les mâchoires. `python creature_grille.py ../sprites/araignee/boss/mere_araignees_figure.png ../sprites/araignee/boss/mere_araignees_masque.png ../sprites/araignee/boss/mere_araignees.aseprite --largeur 640` : 639 × 384, 24 couleurs, 55 pixels libres sous la barre du haut.
- **L'ombre et la validation (étape 7), le 15/12/2026 :** l'ombre de l'outil, calculée sur les pattes les plus basses, faisait une barre étroite entre les crochets, et la Mère paraissait flotter. Le propriétaire choisit une ombre large et transparente sous tout le corps : `--ombre-corps`, ajoutée à `creature_grille.py`, et la commande ci-dessus se rejoue avec elle. Il valide le design et la taille. L'export garde la transparence (essayé dans `.work/`, 647 × 400).
- **Ce qui reste à retoucher à la main, dans Aseprite, si on le veut :** les reflets multiples des yeux, à ramener à un seul éclat net chacun ; la pièce brune au-dessus des mâchoires, la zone la plus claire du visage.
