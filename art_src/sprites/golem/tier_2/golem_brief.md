# Brief — Golem d'argile (golem, tier 2)

**État :** **livré sur la grille fine ×1, design et taille validés par le propriétaire le 01/12/2026** (étape 7, dans l'arc, au centre, sur la forêt, le donjon et le cimetière), à `H6 × L6` : la créature fait 192 × 270. Figure : la graine 889983 du tour 1, debout, de face, le visage et le glyphe tels que sortis. Reste, si le propriétaire le veut : les calques (étape 8) et la retouche à la main (étape 9) — un corps de mottes plutôt que de lutteur, un visage moins humain.

## 1. Identité

Proposé par l'agent le 01/12/2026, d'après la demande, le catalogue des ennemis (§3) et la fiche de la vague 5 :

- **Famille :** `golem`, une créature sans autre forme, sa propre famille à son nom : `art_src/sprites/golem/tier_2/`. La famille de jeu (B2) reste « à nommer » au catalogue.
- **Nom de la forme :** `golem` (fichiers `golem_*`), sans le complément, comme `loup` et `zombie`.
- **Tier :** 2, le vocabulaire du tier 2 du workflow.
- **Lignée :** une créature neuve, qui ne rappelle aucune autre forme. Le tier 3 aura une autre créature animée qui gagne de l'Armure, la Gargouille animée, de pierre (catalogue §4) : l'argile du golem doit s'en distinguer.
- **Biome :** la forêt, le seul lieu pour le moment. Le contrôle se fait dans l'arc, sur la forêt, le donjon et le cimetière (étape 7).
- **Ce qu'il fait en combat** (catalogue, pour mémoire) : il se couvre d'Armure, puis frappe un coup lourd ; c'est le premier ennemi qui gagne de l'Armure. Une masse lente et solide. Ce brief ne décrit que le sprite.
- **Quel golem** (le propriétaire, 01/12/2026) : **une masse grossière pétrie à la main**, comme modelée dans la boue d'une rive, les traces de doigts dans l'argile ; ni statue de terre cuite, ni glaise qui coule.

**Résumé validé (01/12/2026)** — le propriétaire a répondu sur le golem sans corriger le reste : un golem de tier 2, créature neuve, sa propre famille (`golem/tier_2/`, fichiers `golem_*`), dans la forêt ; une masse d'argile grossière pétrie à la main, à distinguer de la Gargouille de pierre du tier 3.

## 2. Corps et pose

Proposé par l'agent le 01/12/2026, en attente du propriétaire :

- **Humanoïde :** oui, grossièrement : deux bras, deux jambes, une tête. Le guide OpenPose ne se trace que si la pose voulue ne sort pas en génération libre.
- **Morphologie :** « golem » ne dit pas au générateur de quoi il a l'air. Proposé : **une masse trapue et lourde**, un torse énorme et des épaules en boules, de courtes jambes épaisses comme des troncs, de longs bras pesants qui pendent jusqu'aux genoux et finissent en gros poings ; une petite tête enfoncée entre les épaules, sans cou ; un visage à peine modelé : deux trous pour les yeux, une fente pour la bouche. Le corps fait de mottes inégales, collées les unes aux autres, avec des empreintes de doigts. **Aucun mot d'anatomie humaine** (le Rat alpha : « muscular » et « shoulders » ont donné un culturiste) : « lumpy », « massive », « thick », « clumps ».
- **Orientation :** de face, tourné vers le héros.
- **Geste :** **planté, prêt à encaisser** : les pieds écartés et bien posés, les bras lourds pendants le long du corps, les poings serrés. Le propriétaire a retenu trois fois le geste le plus retenu d'une planche.
- **Taille :** proposé **`H6 × L6`, une boîte de 270 × 270 pixels** : la hauteur du Zombie, mais deux fois plus large ; sous le gabarit `humanoide_massif` (`H7 × L7`) de l'Orc, qui est de tier 3. À juger dans l'arc (étape 7).
- **Le premier tour :** l'étalonnage, en génération libre sous Z-Image et elusarca, le golem seul, de face, debout, sans le geste.

**Résumé validé (01/12/2026), tel que proposé :** un humanoïde grossier, sans guide au départ ; une masse trapue et lourde, torse énorme, épaules en boules, courtes jambes épaisses, longs bras pesants jusqu'aux genoux finissant en gros poings, petite tête enfoncée sans cou, un visage à peine modelé (deux trous pour les yeux, une fente pour la bouche), le corps en mottes inégales aux empreintes de doigts ; aucun mot d'anatomie humaine ; de face ; planté, prêt à encaisser, pieds écartés, bras pendants, poings serrés ; dans une boîte `H6 × L6` (270 × 270) ; un premier tour d'étalonnage sans le geste.

## 3. Équipement

Proposé par l'agent le 01/12/2026, en attente du propriétaire :

- **Arme, bouclier :** aucun : ses poings en tiennent lieu, deux masses d'argile.
- **L'Armure, à l'image :** proposé, **des cailloux de rivière enfoncés dans l'argile** des épaules, des avant-bras et du torse, comme une carapace grossière : c'est ce qui le couvre quand il « se renforce », et cela le rattache à la rive où il a été pétri. Ni plaques de métal, ni armure de chevalier.
- **La marque qui l'anime :** proposé, **un seul signe gravé** dans l'argile du front, un glyphe simple tracé du doigt, creux, sans lueur (les yeux ne luisent pas non plus, bloc 2).
- **Accessoires :** **explicitement aucun** : ni arme, ni chaîne, ni casque, ni vêtement. « weapon, sword, shield, metal armor, helmet, chains, clothes » va aux exclusions.
- **État, facture :** une argile qui sèche : craquelée par endroits sur les bras et le torse, quelques racines fines et une touffe d'herbe prises dans la masse, restes de la rive ; un cran de détail au-dessus du tier 1, dans la matière.

**Résumé validé (01/12/2026), tel que proposé :** ni arme ni bouclier, ses poings en tiennent lieu ; des cailloux de rivière enfoncés dans l'argile des épaules, des avant-bras et du torse, sa carapace d'Armure ; un glyphe simple gravé au doigt dans le front, creux, sans lueur ; aucun accessoire (« weapon, sword, shield, metal armor, helmet, chains, clothes » aux exclusions) ; une argile qui sèche, craquelée par endroits, quelques racines fines et une touffe d'herbe prises dans la masse.

## 4. Tenue, couleurs, style

Proposé par l'agent le 01/12/2026, en attente du propriétaire :

- **Tenue :** aucune : l'argile et ses cailloux en tiennent lieu.
- **Couleurs du corps** (la phrase de palette, qui ne colore que le corps) : **une argile brun-ocre chaud**, plus claire et beige là où elle sèche et se craquelle, plus sombre et brun-rouge dans les creux et les empreintes ; les cailloux gris-bleu et gris pâle, le contraste froid de la masse ; les racines brun sombre ; l'herbe d'un vert olive terne, en une seule touffe. **Pas de gris pour l'argile :** le gris est la pierre de la Gargouille, au tier 3.
- **Un risque à surveiller :** le brun-ocre est aussi celui du sentier de la forêt ; c'est l'étape 7 qui dira si la masse s'y détache.
- **Les yeux et le glyphe :** deux trous sombres, presque noirs, sans lueur ; le glyphe en creux, brun sombre.
- **Le fond du générateur :** gris pâle : un ocre pâle serait trop proche de l'argile pour le détourage.
- **Ce qu'il ne doit surtout pas être :** mignon ni de dessin animé (ni chibi) ; une statue lisse ou une terre cuite vernie ; un golem de pierre grise ou de lave ; un robot ; un ogre ou un troll de chair ; une boue qui coule ; ni yeux ni runes lumineux. Aux exclusions : « cute, cartoon, chibi, polished statue, glossy terracotta, grey stone golem, lava, robot, ogre, troll, dripping mud, slime, glowing eyes, glowing runes ».

**Résumé validé (01/12/2026), tel que proposé :** pas de tenue ; une argile brun-ocre chaud, beige où elle sèche et craque, brun-rouge dans les creux et les empreintes ; cailloux gris-bleu et gris pâle, seul contraste froid ; racines brun sombre, une touffe d'herbe olive terne ; pas de gris pour l'argile ; yeux en trous presque noirs, glyphe en creux brun sombre, sans lueur ; généré sur gris pâle ; ni mignon, ni statue lisse, ni pierre grise, ni lave, ni robot, ni ogre, ni boue qui coule, ni lueur.

## Le prompt en cours

Proposé par l'agent le 01/12/2026, **validé avec le brief complet par le propriétaire le 01/12/2026**. **Tour 1, l'étalonnage** : le golem seul, de face, debout, sans le geste (workflow, étape 1). La carrure et la matière sont écrites dans le sujet, en tête, sans mot d'anatomie humaine. Le vocabulaire est celui du tier 2 ; sous Z-Image, la pondération est retirée et le négatif ne joue pas : les exclusions restent écrites pour mémoire.

- **Prompt :** dark fantasy pixel art of a grim, menacing hulking clay golem, a squat massive figure crudely kneaded by hand from river clay, an enormous lumpy torso, round boulder-like shoulders, short thick legs like tree stumps, long heavy arms hanging down to its knees and ending in big clumsy fists, a small head sunk between its shoulders with no neck, a barely shaped face with two hollow dark eye holes and a slit for a mouth, its body made of uneven clumps of clay pressed together with visible fingerprints, a simple glyph carved by a finger into its forehead, seen from the front, standing and facing the viewer, clean readable silhouette, moderate detail, simple shapes, simple shading, grey-blue and pale grey river pebbles pressed into the clay of its shoulders, forearms and chest like a crude shell, the clay cracked in places where it dries, a few thin roots and one tuft of grass caught in the clay, full body, isolated on a solid flat uniform pale grey background, no texture, muted colors, warm ochre-brown clay, paler beige where it dries and cracks, darker reddish brown in the hollows and fingerprints, dark brown roots, dull olive grass, 16-bit, crisp pixels
- **Exclusions :** halloween, cute, scenery, landscape, ground details, parchment, paper texture, grunge, textured background, vignette, gradient background, stains, chibi, cartoonish, highly detailed, intricate, cartoon, polished statue, glossy terracotta, grey stone golem, lava, robot, ogre, troll, dripping mud, slime, glowing eyes, glowing runes, weapon, sword, shield, metal armor, helmet, chains, clothes
- **Recette :** Z-Image Turbo et elusarca à 0.8, génération libre, 6 graines neuves, depuis `art_src/tools/` :
  `python comfy_gen.py golem_t1 "<prompt>" --libre --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --graines 6 --exclure "<exclusions>"`
- **Guide :** aucun. Si la pose ne sort pas, un guide OpenPose (workflow, étape 2), après accord.
- **Taille à la grille :** `--taille-h 6 --taille-l 6` (270 × 270).

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 (01/12) | 6 graines neuves : 218226, 62516, 872489, 38713, 771288, 889983 | L'étalonnage : le golem seul, debout, de face, en génération libre, Z-Image et elusarca à 0.8, le prompt du brief | **889983**, retenue par le propriétaire ; **puis gardée telle quelle**, visage et glyphe compris, après le tour 2 (le propriétaire, 01/12/2026) : copiée en `golem_figure_brute.png` et `golem_figure.png` | Six golems d'argile de face, debout, aucun membre en trop, aucune arme ; les cailloux sortent sur les six, surtout en épaulières de galets, et sur tout le corps sur 771288, la carapace la plus lisible. Mais : **des visages d'ogre**, humains, sourcils froncés, nez et bouche, sur les six — « barely shaped face with two hollow dark eye holes » n'a pas porté ; des corps de lutteur ventru, pectoraux et ventre, les jambes moins courtes que voulu. Le glyphe au front sort sur 38713, 771288 et 889983 ; des racines sombres en traînées sur 38713 et 889983 ; des craquelures nettes sur 218226. L'herbe sort au sol, en touffes autour des pieds, et non dans l'argile. L'argile va de l'orange terre cuite (62516) au gris-brun (872489, qui approche le gris de la Gargouille) ; 38713, 771288 et 889983 ont le brun-ocre du brief. 771288 a une bande grise à la taille, comme un pagne. Fond gris uni, grège sur 62516 ; une ombre peinte sous la plupart |
| 2 (01/12) | 3 variantes sur 889983 (`--seed 889983 --nom golem_t2_v1`…), planches `.work/comfy/golem_t2_planche_s889983.png` et `golem_t2_tetes_s889983.png`, faites à part | Le visage seul : v1 « a featureless lump of clay for a head, with only two deep finger holes for eyes and a rough slit for a mouth, no nose, no eyebrows » à la place du visage du brief ; v2 « its head a crude ball of clay pressed by thumbs, two dark thumb holes for eyes, no nose » ; v3 la phrase de v1 en tête, juste après le sujet | — : le propriétaire garde le tour 1 | La graine garde le corps, la pose, les galets et les racines sur les trois. Le visage change peu : les yeux deviennent des trous noirs ronds sur les trois, mais un nez, des joues et une bouche boudeuse restent — « no nose » ne retire pas le nez, comme le visage de l'Araignée ; v3, en tête, donne les plus grands trous et un air triste, avec des oreilles. **Le glyphe du front a disparu sur les trois** : la phrase du visage l'a chassé. Les épaulières de galets sont plus grandes et plus régulières sur v1 et v2. L'herbe reste au sol, l'ombre peinte aussi |

## Après la génération

- **Le visage gardé** (le propriétaire, 01/12/2026) : les mots du tour 2 n'ont pas fait du visage une motte (le nez reste) et ont chassé le glyphe ; le propriétaire garde le visage du tour 1, des trous noirs pour les yeux, un nez en deux fentes, une bouche en fente, le glyphe au front. Le bloc 2 (« un visage à peine modelé ») ne vaut plus qu'à moitié pour cette figure ; le geste « planté, prêt à encaisser » est celui de la figure, debout, poings serrés.
- **L'anatomie (étape 4), le 01/12/2026 :** deux bras, deux poings, deux jambes, deux pieds, une tête ; aucun membre en trop, aucune arme. Une ombre peinte et deux touffes d'herbe au sol, de part et d'autre des pieds. Ce que la figure n'a pas du brief : la touffe d'herbe prise dans l'argile (elle pousse au sol), un corps de mottes plutôt que de lutteur ventru, des jambes plus courtes. Rien à corriger sur la figure.
- **Le masque (étape 5), le 01/12/2026 :** `python comfy_masque.py ../sprites/golem/tier_2/golem_figure.png ../sprites/golem/tier_2/golem_masque.png`. BiRefNet a retiré l'ombre et la touffe de gauche, mais gardé des brins de celle de droite, détachés des pieds. **Corrigé sur le masque, par le code :** seule la plus grande région du masque est gardée ; les cinq autres, 2 421 pixels (les brins d'herbe, x 794 à 901, y 1288 à 1380, et deux points de 11 et 1 pixels au bord des oreilles), passent à 0. Le masque de BiRefNet d'origine reste dans `.work/golem_masque_birefnet.png`.
- **La grille fine (étape 6), le 01/12/2026 :** `python creature_grille.py ../sprites/golem/tier_2/golem_figure.png ../sprites/golem/tier_2/golem_masque.png ../sprites/golem/tier_2/golem.aseprite --taille-h 6 --taille-l 6`, `--couleurs` et `--pieds` par défaut. Le sprite fait 200 × 286, la créature 192 × 270, 24 couleurs, aucun pixel en trait d'un pixel ; la hauteur a décidé.
- **Le contrôle dans l'arc (étape 7), le 01/12/2026 :** `python creature_arc.py .work/golem_arc 0=../sprites/gobelin/tier_1/gobelin.aseprite 1=../sprites/zombie/tier_2/zombie.aseprite 2=../sprites/golem/tier_2/golem.aseprite 3=../sprites/loup/tier_2/loup.aseprite 4=../sprites/rat/tier_2/rat_alpha.aseprite --heros .work/heros_paladin.png`. À la place 2, la tête est à 169 pixels sous la barre du haut.
