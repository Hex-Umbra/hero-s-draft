# Brief — Le Chien des enfers (chien_enfers, tier 2)

**État :** **En jeu depuis la vague 4 des biomes (`0.7.4`).** **livré le 22/12/2026, design et taille validés par le propriétaire** : la graine 644571 du tour 3, la gueule fermée et les extrémités noircies par le code, à `H5` : `chien_enfers.aseprite` à 223 × 256, la créature 215 × 240. Reste, si le propriétaire le veut : la retouche à la main (étape 9).

## 1. Identité

Proposé par l'agent, validé par le propriétaire le 22/12/2026 :

- **La créature** ([M74](../../../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md)) : le Chien des enfers mord deux fois, puis pose du Feu avec la morsure du tour suivant. La seule des six nouvelles à brûler.
- **Famille :** `chien_enfers`, sa propre famille : `art_src/sprites/chien_enfers/tier_2/`, fichiers `chien_enfers_*`.
- **Tier :** 2, le vocabulaire du tier 2 sous Z-Image.
- **Lignée :** aucune. Ce n'est pas un petit du Cerbère.
- **Lieu :** les Enfers seuls ; contrôlé dans l'[arène sous le soleil noir](../../../decors/hell/arene/hell_arene_soleil_noir_brief.md).
- **À distinguer au premier regard :** du Cerbère, un boss à trois têtes dont le sprite reste à faire ; du Loup des ombres (noir, élancé, debout de face) ; du Rat alpha (crête noire).
- **L'idée : le lévrier décharné** (choisi par le propriétaire) : un grand chien maigre et sans poil, la peau cendre tendue sur les côtes, de longues mâchoires, une lueur de braise au fond de la gueule. Écartés : le molosse de cendre, la carrure attendue du Cerbère ; la crinière de flammes, mal lisible sous le ciel rouge et trop proche de l'Élémentaire de feu.

**Résumé validé :** un grand lévrier infernal de tier 2, aux Enfers seuls, décharné et sans poil, cendre, une braise au fond de la gueule.

## 2. Corps et pose

Proposé par l'agent, validé par le propriétaire le 22/12/2026 :

- **Humanoïde :** non, un quadrupède ; en génération libre d'abord, sans guide.
- **Orientation :** de trois quarts, le corps tourné, la tête vers le joueur ; un écart à la vue de face, pour montrer la longueur, les côtes et les mâchoires.
- **Morphologie :** haut sur pattes, la poitrine profonde, le ventre creusé, l'échine saillante, les pattes longues et sèches ; le museau long et étroit, les oreilles couchées, une queue fine comme un fouet.
- **La pose :** les quatre pattes au sol, la tête basse, à hauteur des épaules, prêt à bondir.
- **Le geste :** la gueule ouverte, les crocs découverts. **Changé par le propriétaire le 22/12/2026, après le tour 2 :** la gueule fermée, en grognement, les babines retroussées ; le chien moins de côté, la gueule un peu plus tournée vers l'avant. La braise ne se voit plus qu'entre les dents (proposé par l'agent).
- **Taille :** `H4` (210 pixels) dans une boîte `H4 × L7`, le gabarit `bete_large`. **Porté à `H5` (240) à l'étape 7** : à 210, il dépassait à peine le Diablotin.

**Résumé validé :** de trois quarts, la tête vers le joueur ; haut sur pattes, la poitrine profonde, le ventre creusé, les côtes et l'échine saillantes, la tête basse, la gueule ouverte ; `H4 × L7`. Écartée : la vue de face, une bande étroite, trop proche du Loup des ombres.

## 3. Équipement

Proposé par l'agent, validé par le propriétaire le 22/12/2026 :

- **Arme, bouclier, casque :** ne s'appliquent pas à une bête. Ses longues mâchoires en tiennent lieu ; les griffes restent courtes.
- **Accessoire :** aucun. Écarts connus : le carcan est à la Bête en cage, les chaînes au Démon enchaîné.
- **La braise :** elle est au fond de la gueule, dans la matière, sans flamme ni fumée ; un effet animé irait au moteur (le Chevalier spectral) ; le point d'ancrage dans la gueule se note à la livraison.

**Résumé validé :** une bête nue, sans collier ni chaîne ; ses longues mâchoires pour arme, un charbon rouge au fond de la gueule. Écarté : le collier de fer brisé.

## 4. Tenue, couleurs, style

Proposé par l'agent, validé par le propriétaire le 22/12/2026 :

- **Le cuir :** nu, sec, tendu sur les os, craquelé par endroits ; un blanc de cendre chaud, ombres brun-gris ; plus clair que le Diablotin.
- **Les extrémités :** le museau, les oreilles, le bas des pattes et la queue noircis, comme brûlés.
- **L'accent :** l'orange de braise, au fond de la gueule et dans les yeux, nulle part ailleurs.
- **Les crocs :** ivoire, longs.
- **À ne pas être :** un loup, un chien-squelette, un chien en flammes, un dogue. Mots à tenir hors du prompt : « wolf », « skeletal », « fire », « flames », « muscular ».
- **Le fond de génération :** gris moyen froid, pour un cuir clair.

**Résumé validé :** un cuir nu blanc de cendre chaud, le museau, les oreilles, le bas des pattes et la queue noircis comme brûlés, l'orange de braise dans la gueule et les yeux seulement. Écarté : le gris fer, trop proche du sol et du Fondeur à venir.


## Le prompt en cours

Proposé par l'agent le 22/12/2026, validé par le propriétaire le même jour. **Tour 1, six graines neuves.**

- **Recette :** Z-Image Turbo et elusarca à 0.8, génération libre, depuis `art_src/tools/` : `python comfy_gen.py .work/chien_t1 "<prompt>" --libre --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --graines 6`.
- **Vocabulaire :** celui du tier 2, avec « sharp angular shapes » à la place de « simple shapes ». La couleur chaude se dit par la matière qui la porte, un charbon, jamais par la flamme (le Slime de braise).
- **Prompt :** dark fantasy pixel art of a grim, menacing hairless hellhound, a tall gaunt greyhound-like dog with a long narrow muzzle and long jaws, seen in three-quarter front view from the viewer's eye level, its body turned toward the left of the image, its head and face turned toward the viewer, standing on all four long thin legs, its head held low at shoulder height, its jaws wide open showing long ivory fangs, a red-hot orange coal at the back of its throat, small ember-orange eyes, ears folded flat back, a deep narrow chest, a hollow tucked-up belly, ribs and spine showing under its tight bare skin, a thin whip-like tail, clean readable silhouette, moderate detail, sharp angular shapes, simple shading, full body, isolated on a solid flat uniform medium cool grey background, no texture, dry cracked bare hide of warm ash-white with brown-grey shading, its muzzle, ears, lower legs and tail charred black as if burnt, 16-bit, crisp pixels
- **Prompt de la série B du tour 2 :** dark fantasy pixel art of a grim, menacing hairless hellhound, a starved infernal beast, long, bony and high on its legs, its ribs, hip bones and jagged ridged spine jutting out under its tight bare skin, with a long narrow muzzle and long gaping jaws, seen in three-quarter front view from the viewer's eye level, its body turned toward the left of the image, its head and face turned toward the viewer, stalking forward on all four long thin legs, its neck stretched forward and its head hanging low below its shoulders, its jaws wide open showing long ivory fangs, a red-hot orange coal at the back of its throat, small ember-orange eyes, small torn pointed ears laid flat back, a deep narrow chest, a hollow tucked-up belly, a thin whip-like tail, clean readable silhouette, moderate detail, sharp angular shapes, simple shading, full body, isolated on a solid flat uniform medium cool grey background, no texture, dry cracked bare hide of warm ash-white with brown-grey shading, its muzzle, ears, lower legs and tail charred black as if burnt, 16-bit, crisp pixels (avec `--size 1536x1024`)
- **Tour 3, série A** (`--size 1280x1280`) : dark fantasy pixel art of a grim, menacing hairless hellhound, a starved infernal beast, long, bony and high on its legs, its ribs, hip bones and jagged ridged spine jutting out under its tight bare skin, with a long narrow muzzle, seen in three-quarter front view from the viewer's eye level, its chest and front legs close to the viewer and its hindquarters further back on the right, its head and face pointing directly at the viewer, both eyes visible, stalking forward on all four long thin legs, its neck stretched forward and its head hanging low below its shoulders, snarling with its jaws clenched shut, its lips curled back over its long ivory clenched teeth and fangs, its muzzle wrinkled in a growl, a faint ember-orange light between its teeth, small ember-orange eyes, small torn pointed ears laid flat back, a deep narrow chest, a hollow tucked-up belly, a thin whip-like tail, clean readable silhouette, moderate detail, sharp angular shapes, simple shading, full body, isolated on a solid flat uniform medium cool grey background, no texture, dry cracked bare hide of warm ash-white with brown-grey shading, its muzzle, ears, lower legs and tail charred black as if burnt, 16-bit, crisp pixels
- **Tour 3, série B** (même toile) : dark fantasy pixel art of a grim, menacing hairless hellhound, a starved infernal beast, long, bony and high on its legs, its ribs, hip bones and jagged ridged spine jutting out under its tight bare skin, with a long narrow muzzle, seen from the front at the viewer's eye level, facing the viewer, its head and face pointing directly at the viewer, both eyes visible, its body slightly angled so that its flank and hind legs show behind on the right, stalking forward on all four long thin legs, its neck stretched forward and its head hanging low below its shoulders, snarling with its jaws clenched shut, its lips curled back over its long ivory clenched teeth and fangs, its muzzle wrinkled in a growl, a faint ember-orange light between its teeth, small ember-orange eyes, small torn pointed ears laid flat back, a deep narrow chest, a hollow tucked-up belly, a thin whip-like tail, clean readable silhouette, moderate detail, sharp angular shapes, simple shading, full body, isolated on a solid flat uniform medium cool grey background, no texture, dry cracked bare hide of warm ash-white with brown-grey shading, its muzzle, ears, lower legs and tail charred black as if burnt, 16-bit, crisp pixels
- **Exclusions :** aucune : Z-Image les ignore.
- **Taille à la grille :** `--gabarit bete_large` (210 × 300).

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 (22/12) | six graines neuves : 688222, 226692, 861671, 214134, 703236, 642054 | Le premier tour, le prompt du brief | aucune | Quatre pattes et un corps de trois quarts sur les six, la braise tenue dans la gueule, le cuir clair. **Mais six lévriers domestiques,** sains et musclés, un cou long et dressé, des oreilles tombantes : « greyhound-like » donne le chien de race. **La tête n'est jamais basse :** la toile en hauteur le redresse. Les côtes ne sortent sur aucune, les extrémités noircies en partie sur 861671 et 642054. Une tache de braise au ventre sur 226692 ; une petite flamme sur la langue de 688222 |
| 2 (22/12) | A, le prompt du tour 1 en 1536 × 1024 : 551742, 487134, 627732 ; B, la même toile et le sujet réécrit : 504939, 27076, 220966 | A : la toile en largeur seule. B : en plus, « a starved infernal beast, long, bony and high on its legs, its ribs, hip bones and jagged ridged spine jutting out » à la place de « greyhound-like », « its neck stretched forward and its head hanging low below its shoulders », « small torn pointed ears » | aucune | **A : encore trois lévriers, tête haute :** la toile seule ne change rien. **B : trois bêtes infernales,** le cou tendu, la tête plus basse mais encore à hauteur du dos, la gueule en braise, quatre pattes justes. Les oreilles sont dressées et non couchées ; les côtes restent peu marquées ; le corps est presque de profil. 504939 : la plus maigre, craquelée, le regard creux, sans crête. 27076 : crête courte, plus musclée. 220966 : crête sur l'échine, craquelures nettes, peau plus jaune |
| 3 (22/12) | A, trois quarts marqué : 518813, 591410, 898763 ; B, presque de face : 31280, 437377, 644571 ; en 1280 × 1280 | La gueule fermée en grognement, la tête et le poitrail vers le joueur | **644571** (le propriétaire ; l'agent conseillait 31280) | **L'orientation est réglée,** les deux yeux visibles sur les six ; B regarde le joueur plus droit que A, encore un peu tournée vers la gauche. **La gueule reste ouverte sur les six,** moins qu'au tour 2 : « clenched shut » cède devant « teeth », « fangs » et « snarling ». Quatre pattes justes partout. Le plus fermé : 437377. Les extrémités noircies sortent sur 31280 et 591410. Crête sur 518813, 591410, 898763 et 31280 |

## Après la génération

- **Étape 4 :** quatre pattes, une queue, deux yeux. Par le code (`tools/creature_chien_enfers_figure.py`), sans repeinte : la mâchoire du bas remonte de 32 pixels contre les crocs du haut, une braise luit entre les dents ; un pli clair sous le ventre, qui se lisait comme un objet, passe à l'ombre ; les oreilles, le museau, le bas des pattes et la queue noircissent (`--sans-brulure` les laisse clairs).
- **Étape 5 :** masque BiRefNet propre, tiré de la figure avant les brûlures : l'ombre peinte et les étincelles du fond en sortent.
- **Étape 6 :** `--ombre-corps --appui 24`, pour quatre pattes à des profondeurs différentes : `python creature_grille.py ../sprites/chien_enfers/tier_2/chien_enfers_figure.png ../sprites/chien_enfers/tier_2/chien_enfers_masque.png ../sprites/chien_enfers/tier_2/chien_enfers.aseprite --taille-h 5 --taille-l 7 --ombre-corps --appui 24`.
- **Étape 7 :** dans l'arène des Enfers, avec le Diablotin et le Damné, au centre devant les âmes et sur le côté ; écart de clarté de 36 sur le côté. **Design et taille validés par le propriétaire le 22/12/2026**, à `H5`.
- **Pour le jeu :** la braise se voit à peine entre les dents ; la flamme de la morsure de Feu s'ancre à la gueule, vers (20, 107) sur le canevas.
