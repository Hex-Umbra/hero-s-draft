# Brief — Zombie enragé (zombie, tier 2)

**État :** **livré sur la grille fine ×1, design et taille validés par le propriétaire le 01/12/2026** (étape 7, dans l'arc, au centre, sur la forêt, le donjon et le cimetière), au gabarit `humanoide_moyen` (`H6 × L4`) : la créature fait 180 × 270. Figure : la variante d2 de la graine 519759 (tour 3), prêt à charger, la coulée de bave verte, les yeux jaunes. Reste, si le propriétaire le veut : les calques (étape 8) et la retouche à la main (étape 9) — le torse plus sculpté que décharné, la corde à la taille absente.

## 1. Identité

Proposé par l'agent le 01/12/2026, d'après la demande, le catalogue des ennemis (§3) et la fiche de la vague 5 :

- **Famille :** `zombie`, une créature sans autre forme, sa propre famille à son nom (workflow, « Le dossier d'une créature ») : `art_src/sprites/zombie/tier_2/`. La famille de jeu (B2) reste « à nommer » au catalogue : ce n'est pas l'affaire du sprite.
- **Nom de la forme :** `zombie` (fichiers `zombie_*`), sans l'adjectif, comme `corbeau` pour le Corbeau charognard et `araignee` pour l'Araignée venimeuse.
- **Tier :** 2, le vocabulaire du tier 2 du workflow, comme le Rat alpha.
- **Lignée :** une créature neuve, qui ne rappelle aucune autre forme. Elle côtoie un autre mort-vivant de tier 2, le Squelette, dont elle doit se distinguer.
- **Biome :** la forêt, le seul lieu pour le moment. Le contrôle se fait dans l'arc, sur la forêt, le donjon et le cimetière (étape 7).
- **Ce qu'il fait en combat** (catalogue, pour mémoire) : un cycle à deux coups, et chaque coup pose du Poison. « Enragé » le distingue du mort-vivant lent qui traîne les pieds. Ce brief ne décrit que le sprite.
- **« Enragé »** (le propriétaire, 01/12/2026) : **un cadavre qui charge**, vif et furieux, pas un mort lent.

**Résumé validé (01/12/2026)** — le propriétaire a répondu sur « enragé » sans corriger le reste : un zombie de tier 2, créature neuve, sa propre famille (`zombie/tier_2/`, fichiers `zombie_*`), dans la forêt ; un cadavre qui charge, à distinguer du Squelette, l'autre mort-vivant du tier.

## 2. Corps et pose

Proposé par l'agent le 01/12/2026, en attente du propriétaire :

- **Humanoïde :** oui. Le guide OpenPose ne se trace que si la pose voulue ne sort pas en génération libre (le Gobelin et le Kobold sont sortis sans guide).
- **Morphologie :** « zombie » se décrit presque à lui seul — le Gobelin, sans traits écrits, est sorti dix fois en goule ou en zombie. Mais « enragé » demande une carrure : proposé, **le cadavre d'un homme, décharné et nerveux**, tout en tendons, les membres longs, les côtes visibles sous la peau tendue ; un visage creusé, des yeux laiteux, la mâchoire ouverte sur des dents jaunes, des mèches de cheveux. Ni gonflé, ni pourri jusqu'à l'os : c'est ce qui le sépare du Squelette.
- **Orientation :** de face, tourné vers le héros.
- **Geste :** il charge le spectateur : le buste jeté en avant, une jambe devant l'autre en pleine foulée, les deux bras tendus vers l'avant et un peu écartés, les mains en griffes, la gueule ouverte sur un cri. **La tête reste dégagée :** aucun bras devant le visage. Au moins un pied sur la ligne de sol.
- **Taille :** proposé **le gabarit `humanoide_moyen`, `H6 × L4`, une boîte de 270 × 210 pixels** : un homme, plus petit que le héros (`H8`, 330), à la hauteur du Kobold (`H6`), et le buste penché le fait paraître plus bas. À juger dans l'arc (étape 7).
- **Le premier tour :** l'étalonnage, en génération libre sous Z-Image et elusarca, le zombie seul, de face, sans le geste de la charge ; la charge vient au tour suivant, une chose à la fois.

**Résumé validé (01/12/2026), tel que proposé :** un humanoïde, sans guide au départ ; le cadavre d'un homme, décharné et nerveux, tout en tendons, membres longs, côtes visibles sous la peau tendue, visage creusé, yeux laiteux, mâchoire ouverte sur des dents jaunes, des mèches de cheveux ; ni gonflé ni pourri jusqu'à l'os ; de face ; il charge : buste jeté en avant, en pleine foulée, bras tendus en avant et un peu écartés, mains en griffes, gueule ouverte sur un cri, la tête dégagée ; gabarit `humanoide_moyen` (`H6 × L4`, 270 × 210) ; un premier tour d'étalonnage sans la charge.

## 3. Équipement

Proposé par l'agent le 01/12/2026, en attente du propriétaire :

- **Arme, bouclier :** aucun : il charge mains nues. **Ce qui en tient lieu :** ses mains en griffes, les ongles longs, noirs et cassés ; ses dents.
- **Le Poison, à l'image :** proposé, **un seul signe**, un filet de bave vert sombre qui coule de la gueule. Le workflow met en garde : un vert vif répété (le poison, trois fois) déteint sur la peau et le fond. Le vert ne s'écrit donc qu'une fois, sombre, et seulement sur la bave ; les griffes restent noires.
- **Accessoires :** **explicitement aucun** : ni arme, ni chaîne, ni bijou, ni casque. Le générateur arme volontiers un mort-vivant : « weapon, sword, axe, shield, helmet, chains » va aux exclusions.
- **État, facture :** un mort récent plutôt qu'ancien : la peau grise tendue et déchirée par endroits sur les avant-bras et les côtes, sans os à nu ni organes ; un cran de détail au-dessus du tier 1, sans gore.

**Résumé validé (01/12/2026), tel que proposé :** ni arme ni bouclier ; les mains en griffes, aux ongles longs, noirs et cassés, et les dents en tiennent lieu ; un seul signe du Poison, un filet de bave vert sombre qui coule de la gueule, le vert écrit une seule fois ; aucun accessoire (« weapon, sword, axe, shield, helmet, chains » aux exclusions) ; un mort récent, la peau grise tendue et déchirée par endroits sur les avant-bras et les côtes, sans os à nu ni organes, sans gore.

## 4. Tenue, couleurs, style

Proposé par l'agent le 01/12/2026, en attente du propriétaire :

- **Tenue :** des haillons de paysan : un pantalon de toile brun sombre, déchiré aux genoux et effiloché au bas, tenu par une corde ; le torse nu, qui montre les côtes ; pieds nus. La couleur de la tenue s'écrit avec la tenue, pas dans la phrase de palette.
- **Couleurs du corps** (la phrase de palette, qui ne colore que le corps) : une peau gris cendre, froide, ombrée de bleu-violet terne, comme un cadavre ; les déchirures de la peau plus sombres, brun-violet ; les ongles noirs. **Pas de vert sur la peau** : le seul vert est la bave, au bloc 3.
- **Accents :** les yeux laiteux, d'un blanc bleuté sans pupille — **amendé le 01/12/2026 par le propriétaire, au tour 3 : les yeux jaunes que la graine 519759 donne depuis la charge sont gardés**, ils marquent la rage ; les dents jaunies ; la bave vert sombre.
- **Le fond du générateur :** l'ocre pâle du gabarit : une peau grise sur un fond gris se détourerait mal.
- **Ce qu'il ne doit surtout pas être :** mignon ni de dessin animé (ni chibi, ni Halloween) ; ni squelette (pas d'os à nu, pas d'ivoire : c'est la place du Squelette) ; ni gore (pas de sang, pas de boyaux) ; ni gonflé, ni momie, ni goule à quatre pattes ; ni vert de peau. Aux exclusions : « halloween, cute, cartoon, chibi, skeleton, exposed bones, gore, blood, guts, bloated, mummy, bandages, green skin ».

**Résumé validé (01/12/2026), tel que proposé :** des haillons de paysan, pantalon de toile brun sombre déchiré et tenu par une corde, torse et pieds nus ; une peau gris cendre ombrée de bleu-violet terne, les déchirures brun-violet, les ongles noirs, aucun vert sur la peau ; yeux laiteux blanc bleuté sans pupille, dents jaunies, bave vert sombre ; généré sur ocre pâle ; ni mignon, ni squelette, ni gore, ni gonflé, ni momie, ni goule, ni vert de peau.

## Le prompt en cours

Proposé par l'agent le 01/12/2026, **validé avec le brief complet par le propriétaire le 01/12/2026**. **Tour 1, l'étalonnage** : le zombie seul, de face, debout, sans la charge ni la bave (workflow, étape 1) ; la charge vient au tour 2, la bave au tour 3, une chose à la fois. La carrure et le visage sont écrits dans le sujet, en tête. Le vocabulaire est celui du tier 2 ; sous Z-Image, la pondération est retirée et le négatif ne joue pas : les exclusions restent écrites pour mémoire.

- **Prompt :** dark fantasy pixel art of a grim, menacing gaunt zombie, the fresh corpse of a man with a wiry sinewy body, long thin limbs and ribs showing under taut grey skin, a sunken hollow face with round glowing yellow eyes, an open jaw with yellowed teeth and a few lank strands of hair, seen from the front, standing and facing the viewer with its face toward the viewer, clean readable silhouette, moderate detail, simple shapes, simple shading, its skin torn open in places on the forearms and ribs, long broken black fingernails, bare chest and bare feet, wearing only ragged dark brown peasant trousers torn at the knees and frayed at the hem, tied with a rope, full body, isolated on a solid flat uniform pale ochre background, no texture, muted cold colors, ash grey corpse skin with dull blue-violet shading, darker purplish brown tears in the skin, 16-bit, crisp pixels
- **Exclusions :** halloween, cute, scenery, landscape, ground details, parchment, paper texture, grunge, textured background, vignette, gradient background, stains, chibi, cartoonish, highly detailed, intricate, cartoon, skeleton, exposed bones, gore, blood, guts, bloated, mummy, bandages, green skin, weapon, sword, axe, shield, helmet, chains
- **Recette :** Z-Image Turbo et elusarca à 0.8, génération libre, 6 graines neuves, depuis `art_src/tools/` :
  `python comfy_gen.py zombie_t1 "<prompt>" --libre --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --graines 6 --exclure "<exclusions>"`
- **Guide :** aucun. Si la charge ne sort pas, un guide OpenPose (workflow, étape 2), après accord.
- **Taille à la grille :** `--gabarit humanoide_moyen` (`H6 × L4`, 270 × 210).

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 (01/12) | 6 graines neuves : 193451, 2331, 171920, 636892, 878068, 519759 | L'étalonnage : le zombie seul, debout, de face, en génération libre, Z-Image et elusarca à 0.8, le prompt du brief | **519759**, retenue par le propriétaire | Six zombies de face, en pied, debout, torse nu, côtes visibles, pantalon sombre déchiré aux genoux ; aucun membre en trop, aucune arme. Mais : des abdominaux dessinés sur quatre (2331, 636892, 878068, 519759) — « sinewy » tire vers l'athlète ; trois visages en tête de mort, nez rongé, dents à nu (171920, 636892, 878068), qui empiètent sur le Squelette ; 193451 et 171920 les plus décharnés. La peau gris-bleu ardoise, teintée de sarcelle sur 171920 ; les yeux blancs et ronds, jaunâtres sur 171920. La corde à la taille seulement sur 2331, qui a aussi de longs cheveux noirs. Fond ocre sur trois, brun rosé sur 193451, mauve sur 878068, grège sur 2331 ; une ombre peinte sous cinq |
| 2 (01/12) | 3 variantes sur 519759 (`--seed 519759 --nom zombie_t2_c1`…), planche `.work/comfy/zombie_t2_planche_s519759.png` faite à part | La charge seule, à trois intensités, à la place de « standing and facing the viewer with its face toward the viewer » : c1 « charges straight at the viewer in a full sprint, its torso thrown forward, one leg striding in front of the other, both arms stretched forward and slightly apart with clawed hands reaching toward the viewer, its mouth wide open in a scream, its face clear of its arms », c2 « lunges toward the viewer, leaning forward with its arms raised and reaching out to both sides, its clawed fingers spread, its mouth open in a scream », c3 « leans forward toward the viewer in a wide crouching stance, ready to charge, its clawed hands held out low at its sides, its mouth open in a snarl » | **519759 c3, prêt à charger**, retenue par le propriétaire | La graine garde le zombie (tête, peau, carrure) ; le geste change la composition sur les trois. c1 : il court vers le spectateur, un genou levé, les bras écartés en griffes, la gueule hurlante, les yeux laiteux : la charge se lit, de face ; le pantalon tourne au pagne en lambeaux. c2 : l'élan, tourné de trois quarts vers la gauche, les bras tendus de chaque côté, de longues griffes noires très lisibles ; les yeux jaunes, plus laiteux. c3 : de face, accroupi jambes écartées, les bras longs pendants comme un singe, le pantalon gardé, les yeux jaunes ; une ombre peinte. Aucun membre en trop ; les abdominaux restent marqués sur c3, moins sur c1 et c2. Fond ocre uni sur les trois |
| 3 (01/12) | 3 variantes sur 519759, avec la charge c3 (`--nom zombie_t3_d1`…), planches `.work/comfy/zombie_t3_planche_s519759.png` et `zombie_t3_tetes_s519759.png` (les têtes), faites à part | La bave seule, ajoutée après « its mouth open in a snarl » : d1 « a thin trickle of dark green drool dripping from its open mouth down its chin », d2 « dark murky green slime oozing from the corners of its mouth », d3 « a long string of dark green poisonous saliva hanging from its lower jaw » | **519759 d2, la coulée**, retenue par le propriétaire, **les yeux jaunes gardés** : copiée en `zombie_figure_brute.png` et `zombie_figure.png` | La graine garde la pose et le corps de c3 sur les trois ; la bave sort sur les trois, vert olive sombre, et le vert ne déteint ni sur la peau ni sur le fond. d1 : un filet court, du coin de la bouche au menton. d2 : une coulée épaisse sous la lèvre, deux gouttes qui pendent : la plus lisible. d3 : un long fil qui descend jusqu'à la ceinture, fin, à surveiller à la grille. Les yeux restent jaunes sur les trois, malgré « milky white eyes » ; l'ombre peinte reste. La peau tire un peu plus vers le gris-vert sur d3 |

## Après la génération

- **Le prompt suit la décision du propriétaire** (workflow, « ce que le Kobold a appris ») : « milky white eyes without pupils » devient « round glowing yellow eyes » dans le prompt en cours, pour qui rejouerait la figure. Le prompt en cours reste celui du tour 1 ; la figure retenue ajoute la charge c3 et la bave d2 du journal.
- **L'anatomie (étape 4), le 01/12/2026 :** deux bras, deux mains en griffes aux ongles noirs, deux jambes, deux pieds, une tête ; aucun membre en trop, aucune arme. Une ombre peinte sous les pieds, que le masque doit retirer. Un petit bloc gris sous les dents du bas, au départ de la bave : il se lit comme une dent, gardé. Ce que le brief voulait et que la figure n'a pas : les yeux laiteux (remplacés par le jaune, choix du propriétaire), la corde à la taille ; le torse reste plus sculpté que décharné. Rien à corriger.
- **Le masque (étape 5), le 01/12/2026 :** `python comfy_masque.py ../sprites/zombie/tier_2/zombie_figure.png ../sprites/zombie/tier_2/zombie_masque.png`. Rien effacé de la figure avant lui : il a retiré toute l'ombre peinte, et gardé les griffes, la bave et les lambeaux du pantalon.
- **La grille fine (étape 6), le 01/12/2026 :** `python creature_grille.py ../sprites/zombie/tier_2/zombie_figure.png ../sprites/zombie/tier_2/zombie_masque.png ../sprites/zombie/tier_2/zombie.aseprite --gabarit humanoide_moyen`, `--couleurs` et `--pieds` par défaut. Le sprite fait 188 × 286, la créature 180 × 270, 24 couleurs, 40 pixels en trait d'un pixel ; la hauteur a décidé.
- **Le contrôle dans l'arc (étape 7), le 01/12/2026 :** `python creature_arc.py .work/zombie_arc 0=../sprites/slimes/tier_1/slime.aseprite 1=../sprites/gobelin/tier_1/gobelin.aseprite 2=../sprites/zombie/tier_2/zombie.aseprite 3=../sprites/rat/tier_2/rat_alpha.aseprite 4=../sprites/kobold/tier_1/kobold.aseprite --heros .work/heros_paladin.png` (le héros exporté pour le Rat alpha). À la place 2, la tête est à 169 pixels sous la barre du haut.
