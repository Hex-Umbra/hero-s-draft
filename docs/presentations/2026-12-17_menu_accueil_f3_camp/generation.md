# F3, le camp replacé : le Paladin de profil (17/12/2026)

La Mage, le Berserker et les flammes viennent de [`../2026-12-17_menu_accueil_feu_central/generation.md`](../2026-12-17_menu_accueil_feu_central/generation.md), et le cercle du feu de [`../2026-12-17_menu_accueil_f3/generation.md`](../2026-12-17_menu_accueil_f3/generation.md). Seul le Paladin est neuf : le propriétaire l'a demandé « vraiment de côté, comme la Mage » (17/12).

Même recette : `art_src/tools/comfy_gen.py --libre --sujet --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --size 1024x1024 --graines 6`, détourage par `comfy_masque.py`, retournement en miroir (figure et masque), grille fine ×1 par `creature_grille.py --hauteur 215 --sans-ombre` (245 × 215 pixels, 24 couleurs).

| Tour | Préfixe | Graines | Retenue | Ce qui change |
|:--|:--|:--|:--|:--|
| 1 | `assis3_paladin` | 474065, 408657, 660021, 990537, 752491, 971190 | aucune | Profil strict demandé vers la droite, « only his left side visible », avec la grande croix rouge sur la poitrine : les six restent de trois quarts. La croix à montrer retourne le torse vers le spectateur |
| 2 | `assis4_paladin` | 876594, 333127, 187705, 657483, 41566, 762510 | **333127**, retournée en miroir | Tourné vers la gauche, comme la Mage (« side view in profile facing left »), et seulement « the edge of a deep crimson red cross on its side » : les six sont de profil, la croix passe sur la cape |

**Le prompt du tour 2 :** `dark fantasy pixel art of a stoic crusader knight sitting alone on a low wooden log, side view in profile facing left, his whole body and his helm turned to the left edge of the image, we see him from his right side, a sturdy broad-shouldered man in full polished steel plate armor, a closed great helm with a visor slit seen from the side, a long white surcoat with the edge of a deep crimson red cross on its side, a long white cape falling down his back behind him to the ground on the right, the wooden log seen lengthwise under him, leaning forward with his forearms on his knees and his empty gauntleted hands loosely joined in front of his knees, calm tired idle pose, the only object in the image, full body, isolated on a solid flat uniform medium grey background, no texture, warm orange light falling on his front, 16-bit, crisp pixels`

## Le placement

Fait par le code de la page, pas par la génération : le sol du feu est une ellipse de centre (320, 71) en pixels de la grille fine, de rayons 255 et 80 (à peu près le rapport du cercle de pierres). Chaque héros a un angle : 180° pour le Paladin, 0° pour la Mage, 90° pour le Berserker. Sa taille diminue de 12 % au fond de l'ellipse.
