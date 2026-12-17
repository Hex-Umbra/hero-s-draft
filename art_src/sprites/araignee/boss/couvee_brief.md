# La Couvée — brief

**État :** **livrée sur la grille fine ×1, design, tailles et ombre validés par le propriétaire le 16/12/2026** (étape 7, dans l'arc, autour de la Mère). Trois sprites, l'ombre large et transparente (`--ombre-corps`) : `couvee_3`, 126 × 77 ; `couvee_4`, 149 × 91 ; `couvee_5`, 174 × 94. Exportés dans le jeu le 17/12/2026 (`assets/data/enemies/couvee/`). **Reste à trancher, avec les mécanismes de la Mère :** ce qui choisit la version.

Les œufs de la [Mère des araignées](mere_araignees_brief.md), des ennemis à part que le joueur peut attaquer (le propriétaire, 15/12/2026).

## 1. Identité

**Proposé par l'agent et validé tel quel par le propriétaire le 15/12/2026 :**

- **Ce que c'est :** une couvée, un amas de 3 à 5 œufs d'araignée tenus par de la soie, posé au sol. Un amas est un ennemi : il a sa barre de PV et se cible seul. La Mère peut en poser plusieurs.
- **Famille, dossier, nom :** `araignee`, `araignee/boss/`, `couvee`.
- **Niveau de détail :** celui de la Mère, qu'elle côtoie toujours.
- **Ce qui la relie à la Mère :** la même soie sale, la même froideur, et les petites qui en sortent, les Araignées venimeuses.
- **Ce qui la distingue du Slime,** l'autre petite forme ronde du jeu : plusieurs œufs de tailles inégales, mats, opaques, pris dans la soie ; rien de mou, de luisant ni de vivant en surface.
- **Son rôle, pour le dessin seulement :** immobile, elle n'attaque pas, elle menace d'éclore. Le mécanisme (quand, combien, ce qui en sort) se tranche avec ceux de la Mère.
- **Trois sprites,** la couvée intacte à 3, 4 et 5 œufs : au bloc 2, le propriétaire a demandé moins d'œufs et plusieurs versions (15/12/2026). Le bloc 1 n'en prévoyait qu'un.

## 2. Corps et pose

**Amendé par le propriétaire le 16/12/2026, après le tour 1 :** des œufs d'araignée, pas de poule. Ce sont des **sacs de soie ronds**, enroulés de fils ; « ovales » et « coquille », ici et au bloc 3, ne valent plus.

**Décidé par le propriétaire le 15/12/2026 :** moins d'œufs que les sept à neuf proposés d'abord ; plusieurs versions, entre 3 et 5 œufs.

**Proposé par l'agent et validé tel quel par le propriétaire le même jour :**

- **Trois versions :** 3, 4 et 5 œufs, dans des arrangements différents, pas le même tas auquel on ajoute un œuf.
- **Les œufs gardent la même échelle d'une version à l'autre :** la couvée s'élargit avec leur nombre. Ils sont ovales, opaques, de tailles inégales, penchés, à la coquille mate et un peu piquée.
- **La soie :** une nappe épaisse à la base, qui colle les œufs au sol, et quelques voiles tendus d'un œuf à l'autre.
- **Vue :** de face, à hauteur du regard, comme la Mère. Ni visage, ni patte, ni œil.
- **Pose :** immobile, posée au sol. Aucun œuf fendu ni ouvert.
- **Tailles** (largeur × hauteur de l'esquisse, planche `.work/couvee_versions.png`) : 126 × 102 à 3 œufs, 150 × 104 à 4, 174 × 107 à 5. Repères : le Slime fait 120 × 106, l'Araignée venimeuse 179 × 182.

**À trancher avec les mécanismes de la Mère :** ce qui choisit la version (le hasard, ou un sens de jeu, comme le nombre d'araignées qui en sortent). Le jeu sait changer le sprite d'un ennemi par phase, pas encore en tirer un parmi plusieurs.

## 3. Équipement

**Proposé par l'agent et validé tel quel par le propriétaire le 15/12/2026 :**

- **Arme, bouclier, accessoires :** aucun. La question ne s'applique pas à des œufs ; la soie en tient lieu.
- **La soie :** des nappes épaisses et opaques, en bandes larges, qui couvrent le bas des œufs et passent en travers d'un ou deux d'entre eux. Pas de fils fins : ils se perdent au masque et à la réduction.
- **L'état des œufs :** intacts, la coquille ternie et tachée, un peu bosselée, jamais lisse ni propre. Ni fissure, ni trou : un œuf fendu dirait que l'éclosion a commencé.
- **Rien de vivant de visible :** ni petite araignée sur le tas, ni patte qui dépasse, ni ombre à travers la coquille.
- **Rien autour :** ni toile tendue, ni proie emballée, ni os, ni feuilles mortes.

**Changé avec le brief complet, et validé par le propriétaire le 15/12/2026 :** plus de bandes en travers des œufs ; sur l'esquisse, elles en faisaient des œufs de Pâques. La soie devient une seule toile, accrochée au bas des œufs par des pointes et creusée entre elles.

## 4. Tenue, couleurs, style

**Amendé par le propriétaire le 16/12/2026, au tour 2 :** la teinte grise de la graine 250869 remplace l'ivoire sale.

**Proposé par l'agent et validé par le propriétaire le 15/12/2026, avec la teinte A :**

- **La teinte des œufs,** sur la planche `.work/couvee_teintes.png`, dans la forêt : **A, ivoire sale, retenue** ; B, gris-vert livide, et C, brun sombre, écartées. Ombrés de brun et tachés.
- **La soie :** gris-blanc froid et terne, plus grise que les œufs, jamais blanc pur.
- **Les creux entre les œufs :** presque noirs, le brun-noir de la Mère.
- **Accent :** aucun. Le venin vert acide reste à la Mère.
- **Fond de génération :** gris moyen, comme la Mère ; la soie doit rester plus claire que lui, pour que le masque la garde.
- **Ombre :** celle de l'outil, sous la nappe.
- **Ce qu'elle ne doit pas être :** des œufs de poule dans un nid, des œufs de Pâques, un tas de cailloux ou de boulets, un cocon unique, un champignon, un slime.

## Le prompt en cours

**Proposé par l'agent et validé par le propriétaire le 15/12/2026.** Le même pour les trois versions, au nombre d'œufs près.

- **Vocabulaire :** celui de la Mère, avec la matière en mots.
- **Prompt :** dark fantasy pixel art of a grim, menacing clutch of giant spider egg sacs, exactly {N} big round egg sacs of uneven sizes pressed against each other in a low pile, half sunk in a thick ragged mass of old dirty spider silk on the ground, seen straight from the front at the viewer's eye level, each sac a round ball tightly wrapped in countless layers of dirty silk strands, fibrous, matted and stained, deep almost black gaps between them, clean readable silhouette, highly detailed, intricate details, rich shading, nothing else in the image, isolated on a solid flat uniform medium grey background, no texture, muted colors, dirty ivory grey sacs stained with dull brown, cold pale grey silk, 16-bit, crisp pixels
- **{N} :** three, four, five.
- **Exclusions** (pour mémoire : sous Z-Image, le négatif ne joue pas) : halloween, easter eggs, chicken eggs, bird nest, straw, twigs, cute, cartoon, flat shading, simple shapes, mobile game, glossy, slime, jelly, glowing, cracked egg, hatching, spider, legs, eyes, face, web threads, stones, mushrooms, scenery, landscape, ground details, grass, textured background, vignette, gradient background, halo
- **Esquisses :** `creature_couvee_pose.py`, trois images de 1536 × 1024, une par version, les œufs à la même échelle.
- **Recette**, depuis `art_src/tools/` :
  `python creature_couvee_pose.py .work/couvee`
  puis, pour N = 3, 4 et 5 : `python comfy_gen.py .work/couvee<N> "<prompt>" --creature --guide base --pose 0 --edges 0 --depth 0 --denoise 0.75 --size 1536x1024 --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --graines 2 --nom couvee_t1_<N> --exclure "<exclusions>"`
- **À la grille :** `--largeur 126`, `150` et `174`, à 3, 4 et 5 œufs.

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 (15/12) | Deux graines par version, depuis l'esquisse peinte, sans guide, force 0.75. 3 œufs : A 508166, B 528963 ; 4 œufs : C 853886, D 766393 ; 5 œufs : E 829958, F 990093 | Le premier tour | Aucune ; le propriétaire garde **la toile de la F** : « la plus parlante, elle ressemble à une vraie toile » ; les œufs « ressemblent trop à des œufs de poule et pas forcément à des œufs d'araignée » | **Le nombre d'œufs, leur place, la vue et la teinte sont justes sur les six.** **Mais la matière manque :** les coquilles sont lisses, en dégradé propre, des œufs de poule ou des pommes de terre ; ni bosses ni vraies taches. La soie sort en drap ou en nappe de table repassée, propre, sans déchirure, au lieu d'une toile ; C en chapiteau plissé. Une ombre peinte au sol sur E et F. Des taches au gris du fond sur les œufs de D, qui se liraient comme des trous. D et F ont la soie la plus usée ; E, la composition la plus nette. L'agent n'en retiendrait aucune telle quelle |
| 2 (16/12) | Version à 5 œufs seule, deux graines par sorte, sans guide, force 0.7. Sacs de soie : A 250869, B 679825 ; membrane veinée : C 577450, D 412033 ; translucide, une petite araignée en ombre dedans : E 214362, F 189068 | L'image de départ : la toile de la F du tour 1, et des œufs repeints par le code, **ronds** et non plus ovales, en trois sortes ; la phrase des œufs suit chaque sorte | **250869 (A), au choix du propriétaire le 16/12/2026, « avec sa teinte grise » :** la version à 5 œufs, `couvee_5_figure.png`. Les œufs sont donc des sacs de soie ronds, et non plus des ovales ivoire à coquille (blocs 2 et 4 amendés) | **Plus rien d'un œuf de poule : ronds, ils se lisent comme une ponte d'araignée.** **A et B, les plus justes :** des boules enroulées de fils, une toile effilochée, aucune ombre peinte ; A plus sale et plus irrégulière, B plus serrée, qui tire vers la pelote de laine ; la teinte sort plus grise que l'ivoire du bloc 4. C : des cratères, des lunes. D : des veines en fissures et des taches en trous, donc des œufs qui semblent cassés. E : des araignées dans des lucarnes, lisibles en grand, des taches à la taille du jeu ; contraire au bloc 3. F : des spirales, des coquilles d'escargot. Contrôle à 174 de large en forêt, détouré à la louche : A et B se lisent le mieux |
| 3 (16/12) | Deux graines par version, sans guide, force 0.55. 3 œufs : A 328628, B 733949 ; 4 œufs : C 447660, D 383653 | L'image de départ : les trois œufs entiers et la toile de la version à 5 retenue, réarrangés par le code dans les dispositions du bloc 2, les œufs à la même échelle | **328628 (A) et 383653 (D), corrigées**, au choix du propriétaire le 16/12/2026 | **Le style tient, les œufs restent à la même taille d'une version à l'autre.** A : de beaux fils sur les œufs, mais une toile en éclaboussures. B : la toile la mieux tendue, des œufs presque nus, qui tirent vers la pierre. C : des fils qui flottent hors de la silhouette, deux petits œufs en trop, un trou noir. D : des fils et une saleté proches de la version à 5 ; des brins couleur paille dans la toile. **Corrigées par le code :** les œufs de A et de D posés sur la toile de la version à 5, pour que les trois soient de la même famille |

## Après la génération

- **L'anatomie (étape 4, 16/12/2026) :** 3, 4 et 5 œufs, rien en trop. Retouches par le code, les originales gardées en `_figure_brute.png` : à 3 et 4 œufs, la toile de la version à 5 sous les œufs (validé par le propriétaire), puis un contour sombre autour des œufs, comme sur la version à 5 ; à 5 œufs, un débris brun de la toile repeint en soie.
- **Le masque (étape 5) :** BiRefNet a gardé les œufs et retiré toute la toile des versions à 3 et 4 œufs, d'un gris trop proche du fond. Leur masque vient donc de la composition, dont le code connaît le contour exact. Celui de la version à 5 est de BiRefNet, moins un reste d'ombre peinte à droite.
- **La grille (étape 6) :** la même réduction pour les trois, d'où trois largeurs. Pour N, L = 3, 126 ; 4, 150 ; 5, 174 : `python creature_grille.py ../sprites/araignee/boss/couvee_<N>_figure.png ../sprites/araignee/boss/couvee_<N>_masque.png ../sprites/araignee/boss/couvee_<N>.aseprite --largeur <L> --ombre-corps`. 24 couleurs : moins hautes que l'esquisse du bloc 2, parce que des boules s'empilent plus bas que des ovales.
- **L'ombre, validée par le propriétaire le 16/12/2026 :** celle de la Mère, large et transparente (`--ombre-corps`). L'ombre ordinaire laisse un vide sous la toile, qui paraît flotter.
- **La toile reprise (16/12/2026) :** le propriétaire refuse les versions à 3 et 4 œufs, « la toile en dessous ne couvre pas correctement les œufs, ou alors ce sont les œufs qui sont mal placés ». Les deux étaient vrais : la composition posait les œufs trop haut, et la toile derrière eux. Repris par le code, sans régénérer : les œufs de 28 pixels de figure plus bas, la toile de la version à 5 déformée colonne par colonne pour que ses pointes s'accrochent aux œufs, et posée devant eux ; son bord au sol reste tel quel. 126 × 77 et 149 × 91.
- **La validation (étape 7), le 16/12/2026 :** les trois, la toile reprise. Les versions refusées sont dans `art_src/archives/sprites/araignee/boss/2026-12-16_toile_refusee/`. Les masques des versions à 3 et 4 œufs viennent de la composition reprise. Cette composition s'est faite par des scripts jetables : les figures et leurs masques sont la source, d'où la grille se rejoue.
- **Ce qui reste à retoucher à la main, dans Aseprite, si on le veut :** rien d'obligatoire ; la toile monte un peu plus haut sur les œufs à 3 et 4 qu'à 5.
