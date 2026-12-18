# F3 finalisée : le cercle du feu refait (17/12/2026)

Les héros assis et les flammes sont ceux de la page précédente ([`../2026-12-17_menu_accueil_feu_central/generation.md`](../2026-12-17_menu_accueil_feu_central/generation.md)), validés par le propriétaire le 17/12. Seul le cercle du feu est neuf : le premier (graine 872051) était vu presque de dessus, une ellipse de rapport 0,77, quand les héros sont vus de côté.

Même recette : `art_src/tools/comfy_gen.py`, Z-Image Turbo, LoRA elusarca à 0.8, 1024 × 1024, détourage par `comfy_masque.py`, grille fine ×1 par `creature_grille.py --largeur 270 --sans-ombre` (268 × 138 pixels, 24 couleurs). `preparer_images.py` copie le résultat dans `img/`.

**Le prompt**, commun aux deux essais : `dark fantasy pixel art of a campfire ring seen from a low side angle at the eye level of a seated person, the ring of rough grey stones appears as a wide flat ellipse on the ground, big stones in front and smaller stones behind, a few charred wooden logs leaning together in a small tipi in the middle, glowing orange embers at their base, no flames, isolated on a solid flat uniform medium grey background, no texture, 16-bit, crisp pixels`

| Essai | Commande | Graines | Résultat |
|:--|:--|:--|:--|
| Guidé par l'esquisse | `comfy_gen.py .work/feu_bas "<prompt>" --guide base --denoise 0.8 --depth 0 --edges 0.45 --pose 0 --sujet --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --size 1024x1024 --graines 4 --nom feu_bas_guide`, l'esquisse écrite par `feu_esquisse.py .work/feu_bas` (ellipse de rapport 0,30) | 330961, 781979, 381181, 782449 | La perspective juste, mais le dessin de l'esquisse recopié : des galets lisses, sans grain. Écarté |
| Prompt seul | `comfy_gen.py feu_bas_libre "<prompt>" --libre --sujet --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --size 1024x1024 --graines 4` | 760864, 178427, 332932, 682239 | **332932 retenue** : vue basse, ellipse de rapport voisin de 0,37, grosses pierres devant, tipi de bûches et braises. 682239 a peint un personnage assis sur une pierre |
