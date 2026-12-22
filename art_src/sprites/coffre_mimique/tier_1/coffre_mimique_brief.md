# Brief — Coffre mimique (coffre_mimique, tier 1)

**État :** **En jeu depuis la vague 3 des biomes (`0.7.3`).** **design et taille validés par le propriétaire le 21/12/2026**, version B, à 167 × 150 (`petite_bete`, `H2 × L3`)

## 1. Identité

- **L'idée**, décidée le 21/12 ([M53](../../../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md)) : un coffre au trésor vivant, qui prend son élan puis mord.
- **Famille :** `coffre_mimique`, la créature elle-même ; aucune autre forme, aucune parente à rappeler.
- **Un parent des coffres du décor, plus clair** (21/12) : l'arène du Donjon a six coffres de bois brun le long des murs. Il en a les planches et les ferrures, dans un bois plus chaud et plus clair : le joueur comprend que l'un des coffres de la salle s'est réveillé, et il se lit quand même. Écarté : un coffre bien à part, au couvercle bombé et au bois peint.
- **Tier et lieu :** tier 1, au Donjon seul.
- **Ses voisines de tier 1 au Donjon :** le Kobold éclaireur, le Gobelin, et le Forçat, à dessiner.

## 2. Corps et pose

- **Un seul sprite, toujours en monstre** (21/12). Pas d'état fermé : le jeu ne change de sprite qu'à une phase, et la barre de PV trahit de toute façon l'ennemi. Un sprite fermé pourra s'ajouter plus tard.
- **La posture : posé** (21/12), la caisse à plat sur le sol, sans pattes, le couvercle soulevé sur la gueule. L'élan et la morsure sont au moteur. Choisie sur trois croquis à la taille du jeu ; écartés : sur quatre pattes griffues, et basculé sur une arête.
- **De face** (21/12), vu légèrement de dessus pour garder du volume : la morsure vise le joueur. Écarté : de trois quarts, comme les coffres du décor.
- **La taille :** la boîte `petite_bete`, `H2 × L3` (150 × 180), celle du croquis : un peu moins haut que le Gobelin (180). Il y fait 167 de large, validé dans l'arc.

## 3. Équipement

Ni arme, ni bouclier, ni casque. Ce qui en tient lieu, validé en entier le 21/12 :

- **Les dents, son arme :** une rangée de crocs irréguliers sur chaque bord, plantés dans le bois, ivoire vieilli, peu nombreux et gros.
- **La langue :** une seule, épaisse, rouge sombre, qui pend sur la façade.
- **Les yeux :** deux, ambre, au fond de la gueule, sous le couvercle.
- **L'or, son appât :** quelques pièces entre les dents du bas et sur le bord ; ni tas, ni pièces au sol.
- **Les ferrures :** deux bandes de fer et une serrure arrachée.

## 4. Tenue, couleurs, style

- **Le bois : chêne miel** (21/12), le plus clair des bruns, choisi sur trois teintes posées dans l'arène ; il se détache des coffres du décor et reste leur parent. Écartés : gris délavé, trop près de la pierre ; roux, trop près du Kobold et de la langue. Vieux, fendu, des éclats au bord où percent les crocs.
- **Le fer :** gris sombre, piqué de rouille. **L'intérieur de la gueule :** presque noir, tirant sur le violet.
- **À éviter :** le coffre de pirate, le dessin animé mignon, un coffre neuf et brillant, des pattes ou des bras.

## Le prompt en cours

- **Prompt :** dark fantasy pixel art of a grim, menacing mimic monster, an old wooden treasure chest that is alive, seen straight from the front in a perfectly symmetrical front view, its wide flat front side directly facing the viewer with the lock plate in the center, only the front side of the chest visible, a plain rectangular chest of honey-colored oak planks sitting flat on the ground, its heavy lid raised halfway like an upper jaw, its opening a wide hungry mouth, a few big crooked aged ivory fangs growing out of the wood along the edge of the lid and along the rim of the chest, one long thick dark red tongue hanging down over the front of the chest, two small amber eyes staring from the deep black darkness under the lid, a few gold coins caught between the lower fangs, two dark iron bands spotted with rust, a broken iron lock, cracked splintered old wood, clean simple readable silhouette, low detail, sharp angular shapes, flat colors, simple shading, full body, nothing else in the image, isolated on a solid flat uniform medium grey background, no texture, muted colors, warm honey oak wood with deep brown shadows, 16-bit, crisp pixels
- **Exclusions :** halloween, cute, scenery, landscape, ground details, parchment, paper texture, grunge, textured background, vignette, gradient background, stains, highly detailed, intricate, chibi, legs, arms, pirate. Z-Image les ignore : elles restent pour mémoire.
- **Recette :** Z-Image Turbo et elusarca à 0.8, en génération libre : `python comfy_gen.py coffre_mimique "<prompt>" --libre --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --graines 6 --nom coffre_mimique_t1 --exclure "<exclusions>"`
- **Le vocabulaire du tier 1,** dans sa variante anguleuse (« sharp angular shapes ») : des planches et des crocs, que « chunky » arrondirait. **Le fond est gris moyen,** pas ocre : le chêne miel s'y confondrait.

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 (21/12) | six graines : 317900, 66862, 923008, 623371, 553587, 843907 | Le prompt du brief, en génération libre | — | Le coffre, le bois miel, la langue et les pièces sortent sur six images sur six. Mais toutes sont de trois quarts malgré « seen straight from the front », la serrure passe sur le côté, et le couvercle bâille trop haut sur quatre |
| 2 (21/12) | six graines : 659523, 369831, 835003, 833125, 547166, 735825 | L'orientation écrite juste après le sujet, la serrure au milieu, les côtés cachés | **659523**, retenue par le propriétaire | La plus proche des coffres du décor. De face sur cinq images sur six (547166 montre encore un côté) |

## Après la génération

- **L'anatomie :** une langue, deux yeux, six crocs en haut et quatre en bas, ni patte ni bras. Deux corrections par le code, sur la copie `coffre_mimique_figure.png` :
  - **l'ombre peinte** sous la caisse : le fond (110, 112, 111) remis à partir de la rangée 1214, avant le masque, qui en gardait un filet ;
  - **les yeux** (version B, retenue) : de deux points orange, dont l'un collé à un croc, à deux yeux inclinés vers le centre. Les anciens recouverts du noir de la gueule (14, 9, 13) ; les nouveaux, longs de 57 pixels sur 36, centrés en (448, 772) et (576, 772), ambre (248, 176, 40), cernés de (120, 52, 14), un reflet (255, 226, 120) et une pupille (24, 10, 10).
- **Le masque :** `python comfy_masque.py ../sprites/coffre_mimique/tier_1/coffre_mimique_figure.png ../sprites/coffre_mimique/tier_1/coffre_mimique_masque.png`, fait avant la reprise des yeux, qui ne touche pas la silhouette.
- **La grille fine :** `python creature_grille.py ../sprites/coffre_mimique/tier_1/coffre_mimique_figure.png ../sprites/coffre_mimique/tier_1/coffre_mimique_masque.png ../sprites/coffre_mimique/tier_1/coffre_mimique.aseprite --gabarit petite_bete --ombre-pied`, 24 couleurs. `--ombre-pied` parce que la caisse est posée à plat : l'ellipse ordinaire, plus étroite qu'elle, la faisait flotter.
- **Le contrôle dans l'arc, le 21/12 :** l'arène du Donjon, avec le Kobold, le Gobelin, le Voleur et le Paladin.
- **À retoucher à la main si besoin :** les pièces d'or, réduites à de petits reflets entre les crocs du bas.
