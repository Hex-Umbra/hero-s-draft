# Brief — Le Damné (damne, tier 1)

**État :** **En jeu depuis la vague 4 des biomes (`0.7.4`).** **livré le 22/12/2026, design et taille validés par le propriétaire** : la graine 911825 du tour 1, la peau en ivoire cireux (teinte B) et le tas de cendre abaissé par le code, à `H4` : `damne.aseprite` à 214 × 226, la créature 206 × 210. Reste, si le propriétaire le veut : la retouche à la main (étape 9).

## 1. Identité

Proposé par l'agent, validé par le propriétaire le 22/12/2026 :

- **La créature** ([M74](../../../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md)) : le Damné, une âme qui s'agrippe ; chaque coup qu'il reçoit peut poser de la Faiblesse au héros.
- **Famille :** `damne`, sa propre famille : `art_src/sprites/damne/tier_1/`, fichiers `damne_*`.
- **Tier :** 1, le vocabulaire du tier 1 sous Z-Image.
- **Lignée :** aucune.
- **Lieu :** les Enfers seuls ; contrôlé dans l'[arène sous le soleil noir](../../../decors/hell/arene/hell_arene_soleil_noir_brief.md), à la place du centre aussi, devant les âmes pâles du fond.
- **À distinguer au premier regard :** des âmes lilas du décor, de l'Âme errante (linceul blanc, elle flotte), du Zombie enragé (debout, en charge), du Forçat (chaînes, boulet) et du Diablotin (cornes, accroupi).
- **L'idée : l'enlisé** (choisi par le propriétaire) : un homme décharné pris dans la cendre jusqu'à la taille, les deux bras tendus pour s'agripper au héros. Écartés : le calciné, debout, proche du Zombie, et dont les craquelures évoquent le Feu ; le supplicié à genoux, moins menaçant. À surveiller : la parenté avec la Main rampante du Cimetière.

**Résumé validé :** un damné décharné de tier 1, aux Enfers seuls, enlisé dans la cendre jusqu'à la taille, qui s'agrippe à qui le frappe.

## 2. Corps et pose

Proposé par l'agent, validé par le propriétaire le 22/12/2026 :

- **Humanoïde :** oui, un buste ; en génération libre d'abord, sans guide.
- **Orientation :** de face, à hauteur d'yeux.
- **Morphologie :** un homme décharné, côtes et clavicules saillantes, de longs bras maigres aux grandes mains ; chauve, les joues creuses, la bouche grande ouverte dans un cri, les yeux enfoncés. Un visage d'homme, pas une tête de mort.
- **La pose :** le buste penché vers le joueur, pris jusqu'à la taille dans un tas de cendre bas et large ; aucune jambe.
- **Le geste :** les deux bras tendus en avant et écartés, mains ouvertes, doigts crochus. **Sur la figure retenue, ils sont levés au-dessus de la tête**, comme un homme qui s'enfonce : accepté par le propriétaire.
- **Taille :** `H3` (180 pixels), tas compris, dans une boîte `H3 × L5` : un buste à l'échelle d'un homme. **Porté à `H4` (210) à l'étape 7** : les bras levés et le tas prennent plus de la moitié de la hauteur.

**Résumé validé :** de face, sans guide ; un buste d'homme décharné et chauve, qui crie, penché vers le joueur, pris jusqu'à la taille dans un tas de cendre bas et large, les deux bras tendus en avant et écartés, mains ouvertes ; `H3`.

## 3. Équipement

Proposé par l'agent, validé par le propriétaire le 22/12/2026 :

- **Arme :** aucune ; ses mains nues en tiennent lieu, des ongles cassés, pas de griffes (le Diablotin en a).
- **Bouclier, casque, chaînes :** aucun.
- **Le tas de cendre :** il fait partie de la créature, au sol, avec quelques éclats d'os à demi enfouis, sans crâne entier (« skull » emporte le visage).

**Résumé validé :** aucune arme, des mains nues aux ongles cassés ; un tas de cendre pour socle, deux ou trois éclats d'os à demi enfouis. Écartée : la cendre seule, qui se fondrait dans le sol.

## 4. Tenue, couleurs, style

Proposé par l'agent, validé par le propriétaire le 22/12/2026 :

- **La tenue :** torse nu, un lambeau de toile brun sombre sur une épaule.
- **La peau :** cireuse, ivoire jauni, ombres brun chaud ; ni lilas (les âmes du décor) ni gris cendre (le Diablotin). De la cendre collée aux avant-bras et aux côtes.
- **Le visage :** la bouche et les orbites noires, de petits yeux pâles sans lueur.
- **Le tas :** gris clair et froid, plus clair que le sol brun-rouge ; les os ivoire.
- **À ne pas être :** un spectre, un squelette, un zombie en colère. C'est un homme qui souffre. Mots à tenir hors du prompt : « skull », « undead », « ghost », « zombie ».
- **Le fond de génération :** gris moyen, pour une peau claire (le Squelette).

**Résumé validé :** une peau cireuse, ivoire jauni, de la cendre aux avant-bras et aux côtes, un lambeau brun sombre sur une épaule, un tas de cendre gris clair ; un homme qui souffre. Écarté : le blanc de cendre, trop proche des âmes du décor.


## Le prompt en cours

Proposé par l'agent le 22/12/2026, validé par le propriétaire le même jour. **Tour 1, six graines neuves.**

- **Recette :** Z-Image Turbo et elusarca à 0.8, génération libre, depuis `art_src/tools/` : `python comfy_gen.py .work/damne_t1 "<prompt>" --libre --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --graines 6`.
- **Vocabulaire :** celui du tier 1, avec « sharp angular shapes » à la place de « chunky simple shapes ». L'absence de jambes se dit par ce qui les remplace (l'Élémentaire de feu) ; le visage, sans le mot « bone » à côté (le Nécromancien).
- **Prompt :** dark fantasy pixel art of a grim, menacing damned man buried up to his waist in a wide low mound of ash, only his bare upper body rising out of the ash, a starved emaciated man with a completely bald head, a gaunt human face with hollow cheeks and sunken pale eyes, his mouth wide open in a scream, seen from the front at the viewer's eye level, facing the viewer, his torso leaning forward toward the viewer, both of his long thin arms lifted and stretched out in front of him and apart, his two big open hands held out at chest height with the fingers spread and hooked, trying to grab the viewer, broken fingernails, ribs and collarbones showing under his skin, a torn strip of dark brown cloth over one shoulder, below the waist only the mound of light cold grey ash spreading flat on the ground, a few broken ivory rib bones half buried in the ash, simple readable silhouette, low detail, sharp angular shapes, flat colors, simple shading, full body, isolated on a solid flat uniform medium grey background, no texture, waxy yellowed ivory skin with warm brown shading, grey ash caked on his forearms, 16-bit, crisp pixels
- **Exclusions :** aucune : Z-Image les ignore.
- **Taille à la grille :** `--taille-h 3 --taille-l 5` (180 × 240).

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 (22/12) | six graines neuves : 911825, 879636, 711136, 524344, 956468, 137613 | Le premier tour, le prompt du brief | **911825** (le propriétaire), les bras levés acceptés | Six bustes d'homme chauve qui crient, pris dans un tas, sans jambes, cinq doigts partout. **Les bras se lèvent au-dessus de la tête** au lieu de se tendre vers le joueur, sur les six. **Le tas sort haut et verdâtre**, avec des traits d'eau au sol sur 879636 et 711136. La peau tire vers l'ocre ; rose sur 956468. Les plus maigres : 911825 et 711136 ; carrures d'athlète sur 879636 et 524344. Une ceinture noire visible sur 879636, 956468 et 137613. Deux os en sourire sur 711136 |

## Après la génération

- **Étape 4 :** anatomie juste, cinq doigts à chaque main. Par le code (`tools/creature_damne_figure.py`) : la peau ocre vers l'ivoire cireux (`--force`, A 0, B 0.55, C 1), le tas verdâtre en cendre gris chaud, abaissé à 70 % de sa hauteur (`--tas 0.7`), les os gardés. Le masque s'abaisse avec lui. **Le propriétaire garde B** : `python creature_damne_figure.py ../sprites/damne/tier_1/damne_figure_brute.png ../sprites/damne/tier_1/damne_masque_brut.png ../sprites/damne/tier_1/damne_figure.png ../sprites/damne/tier_1/damne_masque.png --force 0.55 --tas 0.7`. La cendre des avant-bras n'est pas sortie ; on s'en passe.
- **Étape 5 :** masque BiRefNet propre du premier coup, `damne_masque_brut.png` ; `damne_masque.png` est celui de la figure retouchée.
- **Étape 6 :** `--ombre-pied`, pour un tas posé à plat : `python creature_grille.py ../sprites/damne/tier_1/damne_figure.png ../sprites/damne/tier_1/damne_masque.png ../sprites/damne/tier_1/damne.aseprite --taille-h 4 --taille-l 7 --ombre-pied`.
- **Étape 7 :** dans l'arène des Enfers, avec le Diablotin et le Gobelin, et au centre devant les âmes, dont sa peau chaude le sépare ; écart de clarté de 26 au centre. **Design et taille validés par le propriétaire le 22/12/2026**, à `H4` (l'agent conseillait `H5`, 240 pixels).
