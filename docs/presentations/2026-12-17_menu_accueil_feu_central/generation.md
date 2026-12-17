# Le feu au milieu : les images générées (17/12/2026)

Images d'exploration pour les maquettes de l'écran d'accueil, **pas des sprites livrés**. Générées par `art_src/tools/comfy_gen.py`, en génération libre sous Z-Image Turbo et le LoRA elusarca à 0.8 (la recette des sprites, B94), en 1024 × 1024 (768 × 1024 pour les flammes). Chaque figure retenue a été détourée par `comfy_masque.py` (BiRefNet), puis mise sur la grille fine ×1 par `creature_grille.py --hauteur H --sans-ombre` : 24 couleurs, une case par pixel d'écran en 1080p. `preparer_images.py` copie le résultat dans `img/`.

Options communes : `--libre --sujet --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --size 1024x1024 --graines 4`.

| Élément | Tour | Graines | Retenue | Hauteur sur la grille | Remarque |
|:--|:--|:--|:--|:--|:--|
| Paladin assis | 1 (`assis_paladin`) | 568512, 410464, 933544, 203340 | aucune | | « resting by a campfire » fait peindre un feu à côté de lui |
| Paladin assis | 2 (`assis2_paladin`) | 605832, 680948, 527596, 210137 | **680948** | 215 px | sur une bûche, de profil vers la droite, la tête basse |
| Mage assise | 1 (`assis_mage`) | 580229, 878991, 390088, 856332 | aucune | | même feu en trop |
| Mage assise | 2 (`assis2_mage`) | 138879, 770649, 82749, 661815 | **82749** | 175 px | en tailleur, de profil vers la gauche, lit un grimoire ; le décolleté revient, comme au 29/11 |
| Berserker assis | 1 (`assis_berserker`) | 926267, 486788, 657931, 664181 | aucune | | même feu en trop ; la corne à boire ressemble à une masse |
| Berserker assis | 2 (`assis2_berserker`) | 531631, 217114, 254111, 146060 | **217114** | 235 px | de face, sur un rocher, les mains sur les genoux, rien en main |
| Cercle du feu | 1 (`assis_feu`) | 806356, 231665, 819113, 872051 | **872051** | 185 px | pierres et bûches croisées, des braises, une petite flamme |
| Flammes | 1 (`assis_flammes`) | 650359, 242447, 330294, 199894, 248115, 827632 | les cinq premières | 150 px | sur fond noir, montrées en mode « screen » ; leurs bûches sont coupées ; elles alternent à 8 images par seconde |

## Les prompts du tour 2

Suffixe commun : `the only object in the image, full body, isolated on a solid flat uniform medium grey background, no texture, warm orange light falling on his front, 16-bit, crisp pixels` (« her front » pour la Mage).

- **Paladin :** `dark fantasy pixel art of a stoic crusader knight sitting alone on a low wooden log, side view in profile facing right, his whole body and his helm turned to the right edge of the image, a sturdy broad-shouldered man in full polished steel plate armor, a closed great helm with a visor slit, a long white surcoat with a large deep crimson red cross, a long white cape falling behind him onto the ground, leaning forward with his forearms on his knees and his empty gauntleted hands loosely joined, calm tired idle pose`
- **Mage :** `dark fantasy pixel art of a stoic female battle mage sitting alone cross-legged on the ground, side view in profile facing left, her whole body and face turned to the left edge of the image, an athletic slender woman, a tall pointed wide-brimmed deep purple hat with a tarnished silver band, a long deep purple and black coat with a high collar closed at the chest, dark leather trousers and tall leather boots, a small open spellbook on her lap, both hands holding its pages as she reads, calm focused idle pose`
- **Berserker :** `dark fantasy pixel art of a tall massive muscular berserker sitting alone on the ground, front view facing the viewer, his legs crossed, bare-chested with battle scars, a big braided red beard and long red hair, an open iron helmet with two horns, a coarse grey fur mantle over his shoulders, faded blood red wool trousers, fur-trimmed leather boots, holding a drinking horn in his right hand against his chest, his left hand resting on his knee, a broad relaxed grin, calm idle pose`
- **Cercle du feu :** `dark fantasy pixel art of a small campfire seen from slightly above, a ring of rough grey stones around a pile of crossed charred wooden logs, glowing orange embers and small low flames between the logs, a few sparks, isolated on a solid flat uniform medium grey background, no texture, 16-bit, crisp pixels`
- **Flammes :** `pixel art of the flames of a campfire alone, a tall bright cluster of licking orange and yellow fire tongues with a white hot core, rising upward from the bottom center of the image, a few small glowing sparks above, nothing else, isolated on a pure solid black background, 16-bit, crisp pixels` (768 × 1024, 6 graines)

Au tour 1, les trois héros avaient « resting by a campfire at night » dans le prompt : le générateur a peint un feu à côté de chacun. Le tour 2 retire le mot et dit « alone », « the only object in the image ».
