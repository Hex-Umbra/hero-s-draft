# F3, la pose du Paladin : quatre poses au sol (17/12/2026)

La Mage, le Berserker, les flammes et le cercle du feu viennent des pages précédentes ([`../2026-12-17_menu_accueil_feu_central/generation.md`](../2026-12-17_menu_accueil_feu_central/generation.md), [`../2026-12-17_menu_accueil_f3/generation.md`](../2026-12-17_menu_accueil_f3/generation.md)). Le Paladin de profil de [`../2026-12-17_menu_accueil_f3_camp/generation.md`](../2026-12-17_menu_accueil_f3_camp/generation.md) convient au propriétaire, mais pas sa bûche ni sa façon d'être assis (17/12) : quatre poses au sol, sans siège.

Même recette : `art_src/tools/comfy_gen.py --libre --sujet --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --size 1024x1024 --graines 4`, détourage par `comfy_masque.py`, retournement en miroir (figure et masque), grille fine ×1 par `creature_grille.py --hauteur H --sans-ombre` (24 couleurs). La hauteur garde le casque à la taille du Paladin précédent.

| Pose | Préfixe | Graines | Retenue | Hauteur | Ce qu'on voit |
|:--|:--|:--|:--|:--|:--|
| P1 agenouillé | `pose_genou` | 347530, 151100, 753009, 207718 | **207718** | 220 px | les quatre de profil ; 151100 garde un fourreau au côté |
| P2 en tailleur | `pose_tailleur` | 130894, 457942, 742653, 322226 | **457942** | 190 px | 130894 et 322226 se tournent de trois quarts |
| P3 un genou relevé | `pose_genou_leve` | 551790, 254629, 298597, 198483 | **298597** | 175 px | 254629 et 198483 remettent une bûche, 551790 tient un bâton ; casque plus doré |
| P4 adossé sur les mains | `pose_allonge` | 844515, 959999, 624176, 584395 | **624176** | 165 px | 959999 et 584395 ajoutent une épée ; le torse reste de trois quarts |

**Le début commun :** `dark fantasy pixel art of a stoic crusader knight`, puis la pose (ci-dessous), puis `side view in profile facing left, his whole body and his helm turned to the left edge of the image, we see him from his right side, a sturdy broad-shouldered man in full polished steel plate armor, a closed great helm with a visor slit seen from the side, a long white surcoat with the edge of a deep crimson red cross on its side, a long white cape spread on the ground behind him`.

**La fin commune :** `calm tired idle pose, no seat, no log, no rock, no weapon, the only object in the image, full body, isolated on a solid flat uniform medium grey background, no texture, warm orange light falling on his front, 16-bit, crisp pixels`.

**Les poses :**
- P1 : `kneeling alone on one knee directly on the bare ground` … `his right knee down on the ground and his left foot planted forward with the knee raised, his left forearm resting on his raised knee, his other hand resting on his thigh, head slightly bowed`
- P2 : `sitting alone cross-legged directly on the bare ground` … `his armored legs crossed in front of him flat on the ground, his gauntleted hands resting on his knees, his back slightly rounded`
- P3 : `sitting alone directly on the bare ground` … `one leg stretched out flat in front of him, the other knee drawn up, his forearm resting on the raised knee and his hand hanging loose, his other hand flat on the ground beside him`
- P4 : `sitting alone directly on the bare ground and leaning back` … `both legs stretched out in front of him toward the left, crossed at the ankles, leaning back on his straight arms with both gauntleted hands flat on the ground behind his hips, relaxed`

## Le placement

Celui du camp replacé, avec une règle de plus : sur les côtés, la figure s'arrête à 8 pixels des pierres, pour qu'une jambe tendue (P2 à P4) ne marche pas dans le feu. La Mage se décale de quelques pixels vers la droite pour la même raison.
