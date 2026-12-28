# Brief — Le Premier Héros (premier_heros, boss final du Vide)

**État :** **En jeu depuis la vague 6 des biomes (`0.7.6`).** brief complet, deux formes, validé par le propriétaire le 26/12/2026 ; **le vieil homme assis est validé par le propriétaire le 27/12/2026**, retouches comprises, à 240 pixels (`H5`) ; forme transformée : la 906028 retenue le 27/12/2026, retouchée et montée, **retouches validées par le propriétaire le 27/12/2026** à 330 pixels (`H8`), taille à rejuger avec les ailes ; ailes : **le manteau, choix du propriétaire**, matière et mouvement validés le 27/12/2026 ; **l'animation au repos** (corps, cheveux, épée) validée le 27/12/2026 ; préparation du coup : l'esquisse repeinte à 0.8 retenue le 27/12/2026, montée ; frappe : la 554714 montée ; **l'attaque à l'épée validée par le propriétaire le 27/12/2026**, sprites, rythme et effets compris ; le vieil homme soulevé et les autres scènes validés le même jour

## 1. Identité

Déjà décidé, au [cadrage](../../../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md) :

- **L'idée** (M112) : le premier à avoir tenté de sortir de la boucle, sans y parvenir. Le Recommencement, une entité absente du plateau (M115), le tient. Le vaincre fait sortir de la boucle. Pour mémoire, ce brief ne décrit que le sprite.
- **Sans classe** (M119) : il joue à tour de rôle les signatures des trois héros, Châtiment, Projectile Magique et Frappe Téméraire.
- **Il est le premier d'une suite** (M112, M114) : après lui, le boss est le dernier héros vainqueur. **M130 :** chaque classe n'a que deux sprites à elle, à genoux puis en l'air, déjà cambré (M170), à faire ; elle se transforme ensuite dans la même forme divine, au même combat.
- **Deux formes** (M125) : le vieil homme, puis l'être que le Recommencement fait de lui. « L'usé » décrit le premier.
- **Le lieu :** le Vide seul, sur [son décor](../../../decors/void/arene/void_arene_statues_brief.md), très clair.

- **Sa tête sur la carte** (M131) : le vieil homme, `premier_heros_tete.png`, tirée du sprite assis sans retouche.

Validé par le propriétaire le 26/12/2026 :

- **Famille :** `premier_heros`, dossier `boss/` ; créature nouvelle, sans autre forme.
- **La richesse :** celle du tier 5.
- **Le ton :** tragique plutôt que monstrueux.
- **À ne pas confondre avec :** le Chevalier déchu, le Chevalier spectral, le Roi exhumé, le Reflet et le Paladin.
- **Ce qui le raconte : l'usé.** Il a refait la boucle mille fois ; son équipement est rapiécé avec des restes des cinq lieux. Écartés : l'ancêtre, qui mêle les trois classes ; le presque statue, blanc sur blanc.
- **Le signe du Recommencement :** les fils de couleur de la fissure, qui le tiennent comme une marionnette ; le même signe sur les corps des classes qui lui succèdent.

## 2. Corps et pose

**Deux formes, décidées par le propriétaire le 26/12/2026** (M125). Une scène ouvre le combat : le vieil homme parle, les fils le soulèvent, la puissance passe par les fils, et il se transforme dans un flash. Trois poses de départ :

1. **Le vieux héros, assis.** L'homme usé du bloc 1. Il ne combat pas.
2. **Le vieux héros, soulevé par les fils.** Le même, les pieds dans le vide ; l'esquisse « suspendu » de la [page](../../../../docs/presentations/2026-12-26_premier_heros/index.html) en est proche.
3. **La forme transformée.** Le boss que le joueur combat.

**Ce boss est animé** (le propriétaire, 26/12/2026) : d'autres images s'ajoutent aux trois poses de départ. Liste proposée par l'agent, non contestée ; le reste (respiration, cheveux, ailes, fils, flashs) serait animé par le code :

| Forme | Moment | Images dessinées |
|:---|:---|:---|
| Vieil homme | assis, il parle | assis tête basse ; assis tête levée |
| Vieil homme | soulevé, chargé par les fils | soulevé ; cambré par la puissance |
| Transformée | au repos | la pose de départ |
| Transformée | coup d'épée (Châtiment, Frappe Téméraire) | l'élan ; la frappe |
| Transformée | sort (Projectile Magique) | les ailes jointes devant le buste, par le code |
| Transformée | étourdi pendant un tour (M117, M134) | à genoux, les fils lâches |
| Transformée | sous son bouclier (M116) | à genoux ou debout, les ailes refermées en cocon, par le code |
| Transformée | vaincue (M127) | à genoux, la pose de l'étourdissement ; les fils rompus et la poussière, par le code |

Les esquisses « tiré » et « debout » sont écartées. Les fils, les flashs et la lumière ne sont pas dans les sprites : le jeu les trace.

**Les références de la forme transformée,** deux illustrations montrées par le propriétaire le 26/12/2026 ; elles ne sont pas versées au dépôt. Elles donnent le style, pas le dessin à copier :

- **La première, l'être de lumière :** de face, il avance d'un pas ; un corps d'homme musclé, noir, parcouru de fissures d'or lumineuses, un éclat ouvert sur la poitrine ; de très longs cheveux blancs qui flottent ; un signe au front, des yeux de lumière sans pupille ; une tenue noire en lambeaux autour de la taille ; une grande épée de lumière, basse, dans la main droite ; derrière lui, des ailes en flammes d'or, pleines d'un ciel étoilé.
- **La seconde, l'être double :** le corps partagé en deux, une moitié blanche craquelée, une moitié noire écorchée aux griffes ; des cheveux noirs dressés, une mèche blanche ; un troisième œil ; deux ailes de plumes, l'une noire, l'autre blanche, semées d'yeux ; une main tendue ; un pagne noir et blanc en lambeaux.
- **Ce qu'elles ont en commun :** un humain au visage calme, le torse nu, un corps noir et blanc fendu de lumière, des ailes, des cheveux immenses, une tenue qui se déchire.

**L'adaptation au Vide,** proposée par l'agent ; le propriétaire choisit la lumière le 26/12/2026 et ne conteste pas le reste :

- **Le corps** de la première référence : noir, pour se détacher du décor blanc, fendu de lumière.
- **La lumière dans les cinq couleurs des lieux** (choix du propriétaire), pas en or, qui se perd sur le blanc : c'est la puissance que les fils viennent de lui donner.
- **Les ailes :** cinq grandes langues d'ombre déchirées, une par lieu, semées d'yeux comme sur la seconde référence : le Recommencement regarde à travers lui.
- **Ce qui reste du vieil homme :** ses longs cheveux blancs, et son épée rapiécée, devenue lumière.
- **La pose :** de face, il avance d'un pas, l'épée basse, le visage calme.
- **La taille :** un corps de 330 pixels, celle des héros, plus les ailes.

## 3. Équipement

Validé par le propriétaire le 26/12/2026, pour les deux formes.

**Le vieil homme,** une pièce par lieu, cousue ou ficelée sur une vieille cotte de cuir et une plaque de fer cabossée :

- **Forêt :** une épaulière d'écorce, à l'épaule droite.
- **Cimetière :** une cape taillée dans un linceul, en lambeaux.
- **Donjon :** un bout de chaîne en ceinture, et l'agrafe qui tient son épée.
- **Enfers :** une épaulière faite d'une corne, à l'épaule gauche.
- **Abysses :** une lanière de tentacule, enroulée sur l'avant-bras gauche.
- **L'arme :** une longue épée brisée, reforgée par l'agrafe. Assis, il la tient plantée devant lui, les deux mains sur la garde.

**La forme transformée :**

- **Plus d'armure :** les cinq pièces ont éclaté, et chaque aile a la couleur de l'une d'elles.
- **L'arme :** la même épée, brisée, dont les morceaux flottent, tenus par la lumière ; basse, dans la main droite.
- **Le signe au front :** une petite fissure verticale, celle du décor.
- **Ni bouclier, ni casque, ni bijou.**
- **Les ailes sur leur propre calque :** elles s'animent à part, et resservent aux trois classes quand elles deviennent le boss.

## 4. Tenue, couleurs, style

Validé par le propriétaire le 26/12/2026, pour les deux formes.

**Le vieil homme :**

- **Le visage :** creusé, marqué de cicatrices ; cheveux et barbe gris, longs, emmêlés. **Des yeux d'homme, gris et fatigués ;** ils ne deviennent blancs qu'à la transformation.
- **La tenue :** cotte de cuir craquelée, plaque de fer cabossée et rouillée, chausses rapiécées, bandes de toile aux mains, coutures et ficelles visibles.
- **Les couleurs :** brun, fer et gris sombres ; les cinq pièces gardent la couleur de leur lieu, mais ternie.

**La forme transformée :**

- **Le corps :** noir d'encre, lisse comme de la pierre polie, muscles nets ; des fissures en partent de la poitrine, chacune dans la couleur d'un lieu, et se rejoignent en un éclat blanc sur le cœur.
- **La tête :** le même homme, rajeuni, sans barbe, le visage calme ; des yeux blancs sans pupille ; de très longs cheveux blancs qui flottent, toujours devant les ailes sombres, pour ne pas se perdre sur le décor.
- **La tenue :** le reste du linceul, noir, en longs lambeaux autour de la taille ; les jambes noires, les pieds nus.
- **Les ailes :** presque noires, leur couleur seulement sur les bords et dans les yeux, comme l'encre des cinq créatures.
- **L'épée :** des éclats blancs, bordés des cinq couleurs.
- **Les couleurs des lieux** sont celles des ombres du décor ([`decor_vide.py`](../../../tools/decor_vide.py)), plus vives dans les fissures.

**À éviter :** l'or, le dessin animé japonais, l'ange, le démon à cornes, l'armure, le ciel étoilé dans les ailes, un halo peint autour du corps.

## Les prompts en cours

Validés par le propriétaire le 26/12/2026, qui veut le vieil homme d'abord. La recette de toutes les créatures : génération libre, Z-Image et elusarca à 0.8, `--libre --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --graines 6`. Un fond gris moyen, à cause des cheveux blancs.

**La forme transformée,** en 1024 × 1536 :

> dark fantasy pixel art of a grim, menacing transfigured warrior, a tall lean muscular man in his thirties whose whole body is smooth polished black stone, clean readable silhouette, highly detailed, intricate ornate details, rich shading, seen straight from the front, facing the viewer, walking slowly toward the viewer with one bare foot forward, upright and calm, five thin branching cracks spreading from the middle of his bare chest to his arms, his neck and his legs, meeting in a small jagged star-shaped split over his heart, pale white light only inside the thin cracks, the body itself dark and unlit, a calm beautiful beardless face, blank white eyes without pupils, a short thin vertical crack on his forehead, very long loose white hair floating outward on both sides of his head and shoulders, his right hand holding a long broken sword low at his side, its blade pointing down to the ground, the blade snapped into several pale white shards held in line, his left hand open and empty, long torn black burial cloth hanging in ragged strips around his waist, bare black legs and bare feet, polished obsidian texture, chiselled cracks, frayed cloth, full body, isolated on a solid flat uniform medium grey background, no texture, ink black body with cold slate grey highlights, 16-bit, crisp pixels

- **Sans les ailes :** elles se font à part, puisqu'elles ont leur calque.
- **Les fissures sortent blanches,** le code leur donne ensuite les cinq couleurs : citées ensemble dans le prompt, elles se mêleraient et déteindraient sur le corps.
- **L'épée en éclats** est le point le plus incertain ; si elle sort entière, le code la brise.

**Le vieil homme assis, en premier,** en 1152 × 1408 :

> dark fantasy pixel art of a weary old wandering hero, a tall gaunt old man, clean readable silhouette, highly detailed, intricate ornate details, rich shading, seen straight from the front, facing the viewer, sitting on a low broken block of grey stone, his back bent, his head bowed, both feet flat on the ground, both hands resting on the hilt of a long sword planted upright on the ground between his knees, the blade broken in the middle and mended with a rusty iron clamp, a hollow scarred face, tired grey human eyes looking up at the viewer, long tangled grey hair and a long tangled grey beard, a shoulder guard of rough dark green bark on his right shoulder, a shoulder guard made of a curved dark red horn on his left shoulder, a torn cape cut from a dark blue burial shroud, a rusty orange iron chain worn as a belt, a strip of purple tentacle hide with round suckers wrapped around his left forearm, a cracked brown leather coat under a dented iron breastplate, patched trousers, cloth strips around his hands, visible crude stitches and twine, cracked leather texture, rusted dented iron texture, frayed cloth, full body, isolated on a solid flat uniform medium grey background, no texture, muted dark browns and cold iron greys, 16-bit, crisp pixels

- **Il est assis sur un bloc de pierre brisée,** ajouté par l'agent : il reste au sol quand les fils le soulèvent.
- **Ses mains, son épée et ses cinq pièces** font beaucoup de choses pour un seul prompt : une ou deux manqueront sans doute au premier tour.
- **Pas de « grim, menacing » :** il ne menace pas.

**Exclusions,** pour mémoire (elles ne jouent pas sous Z-Image) : gold, halo, aura, anime, angel, demon, horns on head, armour (forme transformée), shield, helmet, starry sky, scenery.

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| Vieil homme, 1 (26/12) | six graines neuves : 804703, 831369, 627598, 202747, 615688, 251352 | l'étalonnage, le prompt du brief | **202747**, le choix du propriétaire | Six sur six assis de face, l'épée plantée, les mains justes, sans membre en trop. **Partout :** la corne monte derrière l'épaule de l'écorce au lieu de couvrir l'autre ; la chaîne barre la poitrine au lieu de ceindre la taille ; la cape est entière, pas en lambeaux ; l'homme est robuste, pas décharné ; l'épée est tachée ou fendue, jamais réparée par une agrafe. 251352 : les yeux las, l'écorce la plus vraie |
| Forme transformée, 1 (27/12) | six graines neuves : 233802, 593132, 173971, 906028, 493720, 25524 | l'étalonnage, le prompt du brief, en 1024 × 1536 | **906028**, le choix du propriétaire | Six sur six debout de face, en marche, corps de pierre noire, cheveux blancs, éclat au cœur, pieds nus, deux bras et deux jambes. **Partout :** l'épée est entière ou seulement entaillée, jamais en éclats flottants (593132 s'en approche). Le pommeau se détache du poignet sur 233802, 173971 et 25524 ; le manche dépasse trop de la main sur 593132 ; la poignée est juste sur 906028 et 493720 |
| Attaque, essai écarté (27/12) | préparation : 324199, 495467, 902368 ; frappe : 188091, 248660 | l'esquisse devait servir de départ, mais `--libre` l'a fait ignorer | aucune | Un autre corps, des couleurs en bâtonnets sur la poitrine |
| Attaque, 1 (27/12) | préparation : 392348, 772417, 88036 ; frappe : 554714, 180298, 617287 | depuis `premier_heros_transforme_figure_brute.png` seule, sans couleurs ni esquisse (demande du propriétaire) : `--guide base`, denoise 0.9, le prompt d'origine dont seuls les mots de la pose changent | en attente | Six sur six le même personnage. **Partout :** à la préparation, l'épée est à l'horizontale malgré le prompt ; à la frappe, le corps est plus massif ; la lame est entière |
| Préparation, 2 (27/12) | graine 392348 seule : esquisse repeinte à 0.5, 0.65 et 0.8 ; en libre à 0.9, trois formulations | l'épée dressée. Par [`creature_premier_heros_preparation.py`](../../../tools/creature_premier_heros_preparation.py), l'avant-bras incliné et le poing droit ; en libre, l'image d'origine réduite à 70 % au bas de la toile | **esquisse à 0.8**, le choix du propriétaire | Dressée quatre fois sur six : les trois esquisses, et en libre la formulation « elbow bent outward, forearm leaning in above his head, upright fist closed around a vertical grip, crossguard horizontal just above the fingers, pommel under the fist ». Le salut vers le ciel et le coup de haut en bas recouchent l'épée : **c'est la main qu'il faut décrire, pas le geste** |
| À genoux, 1 (27/12) | 418263, 739051, 265984, chacune à 0.65 et à 0.8 | l'esquisse de [`creature_premier_heros_etourdi.py`](../../../tools/creature_premier_heros_etourdi.py) `--guide`, sans couleurs, repeinte en 1024 × 1024 | **739051 à 0.8**, le choix du propriétaire | Six sur six à genoux de face, tête basse, l'épée plantée, deux bras. **À 0.65,** la carrure du repos est gardée ; **à 0.8,** le corps devient massif. 418263 : un trait au sommet du crâne, puis un trou à la place du visage. 265984 : une fissure rouge, des genoux en boules. 739051 : à 0.65, la plus proche du boss debout ; à 0.8, les plus beaux genoux, le corps plus massif accepté par le propriétaire |
| Soulevé, 1 (27/12) | 43073, 739066, 702649, chacune à 0.65 et à 0.8 | l'esquisse de [`creature_premier_heros_souleve.py`](../../../tools/creature_premier_heros_souleve.py) `--guide`, en couleurs, sans cornes, l'épée entière gardée, repeinte en 1152 × 1472 | **702649 à 0.8**, le choix du propriétaire | Six sur six la pose, deux bras, l'épée en main. **Partout :** l'écorce devient tissu ou courge ; les pieds semblent posés plutôt que pendants. 43073 : yeux vides à 0.65, bleus à 0.8. 739066 : les deux yeux diffèrent. 702649 : cheveux courts à 0.65 ; à 0.8 le plus las, yeux jaunâtres, un trou dans l'épaulière |
| Cambré, 1 (27/12) | 564058, 544480, 270144, chacune à 0.65 et à 0.8 | l'esquisse de [`creature_premier_heros_souleve.py`](../../../tools/creature_premier_heros_souleve.py) `--guide`, en couleurs, sans cornes, ni épée brisée ni fissures, repeinte en 1344 × 1472 | **564058 à 0.8**, le choix du propriétaire | Six sur six la pose, la tête renversée, les yeux blancs. **À 0.65,** la cape reste en aplats ; **à 0.8,** elle se déchire. **Partout :** plus musclé que décharné. 564058 : yeux ronds, pieds nus à 0.8. 544480 : museau à 0.65 ; à 0.8 sans barbe, ventre rond. 270144 : taches sur les joues à 0.65 |

## Après la génération

**Le vieil homme assis,** fichiers `premier_heros_assis*` :

- **L'anatomie :** juste, rien à corriger ; deux mains, l'une sur l'autre, sur la poignée.
- **Les retouches,** par [`creature_premier_heros_assis.py`](../../../tools/creature_premier_heros_assis.py), validées par le propriétaire le 27/12/2026 : une cassure et une agrafe rouillée sur la lame ; l'écorce, le tentacule et les cornes ravivés, parce que la réduction leur ôtait leur couleur, même à 48 couleurs demandées. Essayé et écarté : déchirer la cape par le code, qui la découpait comme aux ciseaux.
- **Le masque :** celui de BiRefNet, tel quel ; les pierres en font partie.
- **La grille, taille validée :** `creature_grille.py premier_heros_assis_figure.png premier_heros_assis_masque.png premier_heros_assis.aseprite --taille-h 5 --couleurs 32` : 228 × 240. Essayé aussi à `H6` : 256 × 270.
- **Les écarts au brief, acceptés :** deux cornes au lieu d'une ; la chaîne en travers de la poitrine ; une lanière de tentacule à chaque bras ; la cape entière ; un homme moins maigre que voulu ; plusieurs pierres au lieu d'un bloc.
- **Reste à faire pour la scène :** séparer les pierres du corps, puisqu'elles restent au sol quand il est soulevé.

**La forme transformée,** fichiers `premier_heros_transforme*` :

- **L'anatomie :** juste, rien à corriger.
- **Les retouches,** par [`creature_premier_heros_transforme.py`](../../../tools/creature_premier_heros_transforme.py), validées par le propriétaire le 27/12/2026 : les fissures redessinées sur leur tracé, plus larges et effilées, en cinq couleurs qui se rejoignent en un éclat blanc ; la petite fissure du front, blanche ; la lame remplacée par cinq éclats, un par lieu ; la garde et la poignée sans leur bronze ni leur violet ; l'arrière des cheveux éclairci, parce que le modèle y avait mis le gris du fond. Essayé et écarté : des fissures de largeur égale (des tubes), des traits isolés au bras et aux tibias (des autocollants), des éclats plus écartés (l'épée ne se lisait plus).
- **Le masque :** celui de BiRefNet (`_masque_brut.png`), puis sans les mèches trop fines, qui sortaient en pointillés, et avec les éclats (`_masque.png`).
- **La grille :** `creature_grille.py premier_heros_transforme_figure.png premier_heros_transforme_masque.png premier_heros_transforme.aseprite --taille-h 8 --couleurs 32 --ombre-corps` : 159 × 330.
- **Les ailes,** par [`creature_premier_heros_ailes.py`](../../../tools/creature_premier_heros_ailes.py), dessinées à la taille du jeu : trois esquisses (éventail, manteau, brisées) ; **le manteau au repos, choix du propriétaire (27/12/2026)**. L'image au repos est `premier_heros_ailes.png`, une toile de 680 × 560 dont le point (340, 280) se pose sur le dos, au point (78, 80) du sprite. `--boucle` écrit le mouvement : quarante images d'un dixième de seconde, un balancement de 2 à 5 degrés, la pointe en retard, un clignement par œil. À décider : la forme des ailes quand il est étourdi.
- **L'animation au repos,** par [`creature_premier_heros_repos.py`](../../../tools/creature_premier_heros_repos.py), validée par le propriétaire le 27/12/2026 : le sprite se sépare en ombre, cheveux, éclats et corps, déplacés par cases entières. La poitrine se soulève de deux pixels, les cheveux ondulent de cinq au plus, chaque éclat flotte de deux, et deux ondes par boucle suivent les fissures. Le pagne et les jambes ne bougent pas.
- **L'attaque à l'épée : un sprite pour la préparation, un pour la frappe** (demande du propriétaire, 27/12/2026), générés sans l'esquisse. **L'esquisse,** par [`creature_premier_heros_frappe.py`](../../../tools/creature_premier_heros_frappe.py), en attente du propriétaire : la figure découpée en pièces qui tournent autour de leurs articulations. Deux poses à repeindre, l'élan (épée droite au-dessus de la tête, coude ouvert, ailes en éventail) et la frappe (buste plongé, épée droit devant, éclats lancés vers le héros), et une image de passage. **Le geste reste dans l'axe du boss** : la première version, qui balayait à droite et levait le bras par le côté, a été écartée par le propriétaire le 27/12/2026. Le geste dure 1,6 seconde, dont 0,65 d'élan ; la frappe tombe en deux images, avec une courte secousse.
- **La préparation,** fichiers `premier_heros_preparation*`, validée par le propriétaire le 27/12/2026 :
  - **L'anatomie :** juste, rien à corriger.
  - **Les retouches,** par [`creature_premier_heros_preparation_figure.py`](../../../tools/creature_premier_heros_preparation_figure.py) : les cinq fissures et l'éclat du cœur, comme au repos ; **l'épée de tranche** (demande du propriétaire, 27/12/2026 : ni à la préparation ni à la frappe elle ne reste face à la caméra), cinq éclats fins et la garde vue par le bout ; les yeux ravivés ; dix mèches dessinées derrière lui, parce que le modèle avait clairsemé les cheveux. Essayé et écarté : refermer les vides entre les mèches (des escaliers), des mèches larges et lisses (des plumes).
  - **La grille :** `creature_grille.py premier_heros_preparation_figure.png premier_heros_preparation_masque.png premier_heros_preparation.aseprite --hauteur 523 --palette premier_heros_transforme.aseprite --ombre-corps` : 208 × 523, épée comprise ; le corps garde ses 330 pixels. La palette est celle du repos : la sienne perdait le bleu et le vert.
  - **Dans l'arène :** la pointe de l'épée arrive à huit pixels du haut de l'écran. Les ailes partent du cœur, en éventail.
- **La frappe,** fichiers `premier_heros_frappe*`, validée par le propriétaire le 27/12/2026 :
  - **L'image :** la graine 554714, montée sur le conseil de Claude, validée avec l'attaque. Sa carrure plus massive est acceptée (27/12/2026).
  - **L'anatomie :** juste, rien à corriger.
  - **Les retouches,** par [`creature_premier_heros_frappe_figure.py`](../../../tools/creature_premier_heros_frappe_figure.py) : la large lame de face effacée et le pagne refermé dessous ; l'épée pointée vers le joueur (demande du propriétaire, 27/12/2026 : pas parallèle à la caméra), petite à la garde, grosse à la pointe, ses deux biseaux visibles ; les cinq fissures ; les cheveux, d'un gris vert, rendus neutres.
  - **La grille :** `--hauteur 311 --pieds 301`, la même palette : 206 × 311, la pointe de la lame passant sous les pieds.
- **L'attaque,** par [`creature_premier_heros_attaque.py`](../../../tools/creature_premier_heros_attaque.py) : le repos, la préparation tenue 0,6 seconde pendant que les ailes s'ouvrent, une étoile à la pointe pour annoncer le coup (demande du propriétaire, 27/12/2026 : allumée dès que l'épée est en haut, elle scintille, puis, juste avant la frappe, éclate au milieu de l'écran et en touche les quatre bords, le temps d'une image d'impact de 50 ms, le décor passé à l'encre), puis la frappe d'un trait. Effets demandés par le propriétaire (27/12/2026) : cinq lames d'ombre, une par lieu, validées par le propriétaire le 27/12/2026 : noires, bordées de leur couleur, un œil dans la garde comme sur les ailes, et chacune sa forme (les ronces de la Forêt, la flèche du Cimetière, le couperet du Donjon, la flamme des Enfers, le crochet des Abysses). Elles naissent pendant que l'épée du boss monte et flottent autour du héros, pointées sur lui ; leur chute ne se voit pas : l'image d'impact les efface, des fils de mouvement partent de chaque lame, à sa couleur, et filent vers le héros (ils ne viennent plus du boss, demande du propriétaire), et au flash elles sont plantées dans le héros, puis éclatent. Un premier dessin, cinq épées claires, est écarté : elles ressemblaient à des jouets ; un flash d'une seule image (50 ms) ; une secousse de 22 pixels qui s'éteint en sept images ; des traits de vitesse, un anneau au sol et des éclats.
  - **Le rythme : le Lourd, choisi par le propriétaire (27/12/2026)** parmi quatre, mesurés avant l'animation de la montée :

    | Rythme | Préparation | Frappe | Ce qui le distingue |
    |:---|:---|:---|:---|
    | Actuel | 590 ms | 790 ms | |
    | Sec | 340 ms | 580 ms | le coup part presque sans prévenir |
    | Lourd | 1060 ms | 1220 ms | l'image se fige 140 ms au choc |
    | Suspendu | 1020 ms | 910 ms | immobile 550 ms après l'éclat, juste avant le coup |

  - **La montée de l'épée,** demandée puis validée par le propriétaire (27/12/2026), par [`creature_premier_heros_montee.py`](../../../tools/creature_premier_heros_montee.py) : huit images entre le repos et la préparation, 245 ms (430 ms d'abord, trop lent pour le propriétaire). Le bras peint tourne d'un bloc autour de l'épaule, celui du repos jusqu'à mi-course, puis celui de la préparation : aucune main n'est redessinée. Le corps se tasse avant, l'épée dépasse sa place puis y revient, et cinq fils suivent la lame. L'attaque dure alors 1,15 s de préparation et 1,22 s de frappe.
- **Le sort (Projectile Magique), validé par le propriétaire le 27/12/2026,** par [`creature_premier_heros_sort.py`](../../../tools/creature_premier_heros_sort.py) :
  - **La pose :** le corps garde celle du repos ; ce sont les ailes qui préparent le sort (demande du propriétaire, 27/12/2026). Aucune image à peindre. Une première esquisse, main tendue, est écartée.
  - **Les ailes :** elles s'ouvrent, puis se replient, leur bord déchiré tourné vers l'extérieur ; leurs pointes passent devant le corps et se rejoignent devant le buste.
  - **L'effet,** bâti comme l'attaque à l'épée : une boule de flammes aux cinq couleurs grossit entre les pointes, un trou d'encre fendu de lumière au cœur ; elle file vers le héros, cinq brins enroulés derrière elle ; un seul instant ensuite (demande du propriétaire) : elle le touche, elle explose et un œil immense s'ouvre derrière l'explosion, deux images de 45 ms, à la place du flash blanc ; puis les flammes se déchirent en couronne et s'éteignent. La boule est validée par le propriétaire le 27/12/2026.
  - **La durée :** 1,06 s de charge, 0,64 s de coup.
- **L'étourdissement (M117) : validé par le propriétaire le 27/12/2026, sprite et animation,** par [`creature_premier_heros_etourdi.py`](../../../tools/creature_premier_heros_etourdi.py) :
  - **La pose :** à genoux, face au joueur, la tête basse et les cheveux devant le visage, une main sur la garde de l'épée plantée, l'autre bras pendant. Le buste, les bras et l'épée viennent de la figure du repos ; la tête, les cuisses et les genoux étaient dessinés par le code, puis l'ensemble a été repeint.
  - **Le sprite,** fichiers `premier_heros_genou*` : anatomie juste, rien à corriger. Retouches par [`creature_premier_heros_genou_figure.py`](../../../tools/creature_premier_heros_genou_figure.py) : l'épée en cinq éclats, plantée ; les fissures éteintes ; les cheveux neutres ; la pierre assombrie, trop grise. Grille : `--hauteur 214 --couleurs 32 --ombre-corps`, 164 × 214, **avec sa propre palette** : celle du repos ravivait les fissures.
  - **Éteint :** les fissures et les éclats de l'épée perdent leur éclat, le cœur ne brûle plus.
  - **Les ailes :** effondrées au sol de chaque côté, pâlies, les yeux fermés.
  - **L'effet :** les cinq fils du Recommencement, tendus de ses membres à la fissure, aspirent ses couleurs pendant qu'il vacille ; ils se relâchent, il plie, ses genoux frappent le sol (poussière et secousse) ; puis il respire à peine, en boucle.
  - **La durée :** 1,2 s de chute, 1,8 s par respiration.
- **Le bouclier (M116) : validé par le propriétaire le 27/12/2026, le cocon et son ouverture autour des attaques,** par [`creature_premier_heros_bouclier.py`](../../../tools/creature_premier_heros_bouclier.py) :
  - **L'idée,** du propriétaire (27/12/2026) : ses ailes l'entourent comme un cocon. Aucune image à peindre. Une première esquisse, cinq boucliers en ronde, est écartée.
  - **Le cocon :** les cinq ailes se croisent devant lui et le cachent en entier, le Donjon au milieu, la Forêt et les Enfers par-dessus, le Cimetière et les Abysses en bas ; leurs yeux restent ouverts au dehors.
  - **L'effet :** les fils se retendent, noués au sommet ; les ailes s'ouvrent large, puis claquent. Le cocon respire. Un coup l'écrase un instant : éclat, étincelles et onde aux cinq couleurs, secousse. Il se rouvre à la mort du dernier invoqué.
  - **Deux poses :** à genoux pendant l'étourdissement ; debout si un invoqué vit encore ensuite.
  - **La durée :** 0,5 s pour se fermer, 0,33 s pour s'ouvrir.
  - **Ses attaques sous le bouclier** (choix du propriétaire, 27/12/2026) : debout, le cocon s'ouvre le temps de l'attaque et se referme aussitôt, 0,28 s puis 0,19 s ; le boss reste intouchable. L'épée et le sort validés sont repris image pour image.
- **Le réveil, fin de l'étourdissement (M117) : validé par le propriétaire le 27/12/2026,** par [`creature_premier_heros_reveil.py`](../../../tools/creature_premier_heros_reveil.py) :
  - **L'idée :** ce n'est pas lui qui se relève, c'est le Recommencement qui le remet debout. Aucune image à peindre.
  - **La lumière :** elle redescend par les fils ; Forêt, Cimetière, Donjon, Enfers, Abysses rallument chacun leurs fissures, leur éclat d'épée et leur aile, puis le cœur s'embrase.
  - **Le geste :** tiré en l'air comme une marionnette, suspendu 0,8 s (allongé à la demande du propriétaire), il se balance ; puis les fils le reposent lentement, en 0,8 s (demande du propriétaire), les ailes et la lumière s'abaissant avec lui ; onde aux cinq couleurs et un peu de poussière quand ses pieds touchent le sol, sans secousse.
  - **Le côté divin** (demande du propriétaire, 27/12/2026) : pendant la suspension, les ailes se tendent vers le haut et les côtés, comme celles d'un séraphin ; l'arène s'assombrit, des rayons pâles tournent lentement, un nimbe aux cinq couleurs s'ouvre derrière la tête. Seulement à découvert : sous le cocon, les ailes restent fermées.
  - **Deux cas :** à découvert si ses invoqués sont morts ; sinon le cocon se dresse tout entier, sans s'ouvrir.
  - **La durée :** 3,3 s à découvert, de la tension des fils à l'arrêt ; 2,9 s sous le cocon.

**La transformation (M125) : esquisse des deux poses validée par le propriétaire le 27/12/2026,** par [`creature_premier_heros_souleve.py`](../../../tools/creature_premier_heros_souleve.py) :

- **Le déroulé,** proposé par l'agent, accepté par le propriétaire le 27/12/2026 : l'éveil (les fils se tendent, il lève la tête) ; le soulèvement (ses pierres restent au sol) ; la charge (les flashs descendent par les fils, il se cambre) ; le dernier flash, en image d'impact, et la forme transformée ailes vers le ciel ; la descente lente du réveil.
- **Soulevé :** il pend, inerte ; la tête tombe de côté, l'épée au bout de la main droite.
- **Cambré :** le buste en avant, les bras tirés en arrière ; la cotte éclate sur la poitrine nue, les cinq fissures s'ouvrent, les yeux deviennent blancs ; les cornes se détachent, l'épée se brise à l'agrafe.
- **D'où viennent les formes :** tête, épaules, bras, jambières, bottes, cornes et épée découpés dans la figure assise ; torse, cuisses et cape dessinés à plat, la repeinte leur donnera leur matière.
- **Les deux sprites : validés par le propriétaire le 27/12/2026,** fichiers `premier_heros_souleve*` et `premier_heros_cambre*`, par [`creature_premier_heros_souleve_figure.py`](../../../tools/creature_premier_heros_souleve_figure.py), à l'échelle du vieil homme assis : corps de 140 × 287 et de 253 × 275 pixels, 32 couleurs. Anatomie juste sur les deux ; masques de BiRefNet, sauf les restes de fond de la cape du cambré.
  - **Soulevé :** les yeux gris au lieu de jaunes, le trou de l'épaulière bouché, l'écorce et l'agrafe de la figure assise. Calques : Corne gauche, Créature, Corne droite.
  - **Cambré :** la ceinture rouillée au lieu de l'or. Calques : Créature, Fissures, Corne droite, Corne gauche, Épée brisée. Les pieds sont nus, comme ceux de la forme transformée ; les bottes doivent donc disparaître entre les deux poses, sous un flash.
  - **Pas de calque Ombre :** il flotte, la scène dessine l'ombre au sol.
  - **Un fil par membre** (demande du propriétaire, 27/12/2026), dans le sens des ailes et des branches de l'étoile du cœur : vert à l'épaule gauche de l'écran, rouge à l'épaule droite, bleu à la jambe gauche, violet à la jambe droite, orange à la tête. Ils se branchent **par l'arrière**, toujours derrière lui, jambes comprises, **fins et tout droits** une fois branchés (demande du propriétaire). Essayés et écartés : enroulés autour des membres, en arc, épais comme des tentacules.
  - **La saisie** (demande du propriétaire), validée le 27/12/2026, par [`creature_premier_heros_fils.py`](../../../tools/creature_premier_heros_fils.py), 6,6 s : il est assis ; les cinq fils sortent du trou à 0,5 s et ondulent comme des tentacules, par leur seul mouvement ; à partir de 2,3 s, un toutes les 0,62 s, chacun recule, frappe et se branche : vert, rouge, bleu, violet, orange. À chaque choc, une étoile courte derrière lui, la couleur sur le membre, le buste tiré, une petite secousse. Puis la lumière descend par les cinq.
  - **La suite de la scène**, validée par le propriétaire le 27/12/2026, par [`creature_premier_heros_transformation.py`](../../../tools/creature_premier_heros_transformation.py), 10,1 s après la saisie : il relève la tête, ses yeux blanchissent ; les fils l'arrachent à ses pierres, qui s'éboulent ; cinq décharges, dans l'ordre de la saisie, ouvrent chacune la fissure de leur couleur, la première le cambre ; les cinq fils se déchargent ensemble ; l'image d'impact de l'attaque le transforme et pulvérise les pierres ; suspendu puis reposé comme au réveil. Les rochers cachés sous lui sont dessinés par le code.

**La fin du combat (M127), validée par le propriétaire le 27/12/2026,** par [`creature_premier_heros_fin.py`](../../../tools/creature_premier_heros_fin.py), 12,4 s. Demande du propriétaire, 27/12/2026 : c'est la forme transformée qui finit à genoux, elle parle, puis elle disparaît en fumée vers la diagonale haut droite de l'écran, comme le claquement de doigts de Thanos.

- **La chute :** le dernier coup, puis la pose à genoux de l'étourdissement ; aucun sprite nouveau. Les fils cassent un par un, violet, rouge, orange, bleu, vert, et chaque lieu s'éteint avec le sien.
- **Le dialogue :** la bulle du film n'est qu'un emplacement ; le texte est plus bas, et son affichage est fixé par M129 ([maquette](../../../../docs/presentations/2026-12-27_dialogues_du_boss/index.html)). Dans le jeu, la poussière attend la fin du texte.
- **La poussière :** il devient cendre et se détache des bords vers le cœur ; les grains gardent quelques éclats des cinq couleurs ; la fumée est faite de volutes à trois paliers francs. L'étoile du cœur part la dernière.
- **Écarté :** le vieil homme libéré, assis sur ses talons, resté à l'esquisse.

**Les fils, dans toutes les scènes, validés par le propriétaire le 27/12/2026 :** ils tiennent la forme transformée comme le vieil homme, le vert et le rouge aux épaules, le bleu et le violet aux jambes, l'orange à la tête, derrière lui. Leurs attaches sont dans `ATTACHES`, de [`creature_premier_heros_etourdi.py`](../../../tools/creature_premier_heros_etourdi.py), pour l'étourdissement, le bouclier, le réveil, la transformation et la fin. Seul le cocon fermé les rassemble, à son sommet.

**Les dialogues (M128),** une ligne par bulle. Le premier combat reprend le texte du propriétaire, orthographe relue.

Premier combat : l'oubli (texte corrigé par le propriétaire, 27/12/2026) :

| Français | English |
|:---|:---|
| N'avance plus… Je dois t'arrêter… | Come no further… I must stop you… |
| Mais… qu'est-ce que je défends ? | But… what am I defending? |
| Après plus de mille boucles, il ne reste rien de moi. | After more than a thousand loops, nothing is left of me. |
| Il m'a tout pris : mes souvenirs, ma voix… mon corps… | It took everything: my memories, my voice… my body… |
| Écoute-moi bien. | Listen to me well. |
| Ma défaite sera ta perte. | My defeat will be your undoing. |
| Oui… Voilà pourquoi je dois t'arrêter. | Yes… That is why I must stop you. |

Premier retour, après une défaite contre lui :

| Français | English |
|:---|:---|
| Ton visage… Tu es déjà tombé ici. (Mage : tombée) | Your face… You have fallen here before. |
| Et tu reviens. Comme je revenais. | And you come back. As I used to. |
| C'est ainsi qu'il nous garde. Il nous laisse espérer. | That is how it keeps us. It lets us hope. |
| Cette fois, reste à terre. | This time, stay down. |

Retours suivants : « Le secret », seul retenu pour l'instant par le propriétaire (27/12/2026). « Le gardien » reste en réserve.

Le gardien, en réserve :

| Français | English |
|:---|:---|
| Encore toi. | You again. |
| J'ai vaincu tout ce que tu as vaincu. Mille fois. | I have beaten all that you have beaten. A thousand times. |
| Il n'y a rien derrière moi. Seulement lui. | There is nothing behind me. Only it. |
| Si tu dois tomber, que ce soit de ma main, pas de la sienne. | If you must fall, let it be by my hand, not by its own. |

Le secret, retenu (la première phrase est du propriétaire) :

| Français | English |
|:---|:---|
| Non… Personne d'autre n'aurait dû trouver cet endroit. | No… No one else should have found this place. |
| Attends. Ces pas… Je les connais. | Wait. Those steps… I know them. |
| C'est lui qui te ramène. À chaque fois. | It is the one bringing you back. Every time. |
| Alors il est déjà trop tard pour nous deux. | Then it is already too late for us both. |

Après un abandon (M138), c'est-à-dire un départ en plein combat puis un retour par « Continuer » ; validé par le propriétaire le 27/12/2026 :

| Français | English |
|:---|:---|
| Tu étais là… puis plus rien. | You were here… then nothing. |
| Tu as fui avant la fin. Moi, je n'ai jamais pu. | You fled before the end. I never could. |
| Alors pourquoi revenir ? | Then why come back? |
| Cette fois, personne ne partira. | This time, no one leaves. |

Vaincu, à genoux :

| Français | English |
|:---|:---|
| Les fils… Je ne les sens plus. | The threads… I cannot feel them anymore. |
| Mon nom. Je m'en souviens. | My name. I remember it. |
| Je m'appelle Umb… | My name is Umb… |
