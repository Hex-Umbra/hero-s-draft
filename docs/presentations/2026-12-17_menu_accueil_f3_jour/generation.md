# F3, la scène de jour : les héros debout (17/12/2026)

La scène de nuit (le décor, le cercle du feu, les flammes, les héros assis) vient des pages précédentes ; voir [`../2026-12-17_menu_accueil_f3_pose/generation.md`](../2026-12-17_menu_accueil_f3_pose/generation.md) et les pages qu'il cite. Le propriétaire demande une scène de jour où les héros sont « debout en train de se préparer à aller au combat » (17/12).

Même recette : `art_src/tools/comfy_gen.py --libre --sujet --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --size 1024x1024 --graines 4`, détourage par `comfy_masque.py`, grille fine ×1 par `creature_grille.py --hauteur H --sans-ombre` (24 couleurs). Le Paladin est généré tourné vers la gauche puis retourné en miroir ; la Mage est générée tournée vers la gauche, vers le feu ; le Berserker de face. Les armes suivent les sprites de combat (`assets/data/classes/<id>/combat.png`) : l'épée et le bouclier du Paladin, le bâton à flamme violette de la Mage, la grande hache et la hachette du Berserker.

**La fin commune :** `the only object in the image, full body from head to feet, isolated on a solid flat uniform medium grey background, no texture, soft cool morning daylight from the upper left, 16-bit, crisp pixels`.

| Héros | Tour | Préfixe | Graines | Retenue | Hauteur | Ce qu'on voit |
|:--|:--|:--|:--|:--|:--|:--|
| Paladin | 1 | `jour_paladin` | 415546, 553604, 261388, 707335 | aucune | | debout, armé, sans geste ; aucun ne serre la sangle du bouclier |
| Paladin | 2 | `jour2_paladin` | 964239, 310817, 362459, 304805 | **362459**, en miroir | 290 px | tire son épée pour vérifier la lame, la tête penchée vers elle |
| Mage | 1 | `jour_mage` | 123866, 996464, 207825, 385875 | aucune | | le décolleté revient sur trois graines |
| Mage | 2 | `jour2_mage` | 256267, 302290, 624117, 781962 | **302290** | 290 px | aucune n'allume la flamme du bout des doigts ; le bâton est déjà allumé |
| Berserker | 1 | `jour_berserker` | 916657, 409875, 807872, 751265 | aucune | | la hache posée au sol, sans geste |
| Berserker | 2 | `jour2_berserker` | 665536, 522296, 960653, 396659 | **522296** | 320 px | hisse la hache sur l'épaule, comme son sprite de combat |

**Les prompts du tour 2 :**
- **Paladin :** `dark fantasy pixel art of a stoic crusader knight standing alone, side view in profile facing left, his whole body and his helm turned to the left edge of the image, a sturdy broad-shouldered man in full polished steel plate armor, a closed great helm with a visor slit seen from the side, a long white surcoat with the edge of a deep crimson red cross on its side, a long white cape down his back, a pale steel kite shield slung on his back, pulling his longsword halfway out of the sheath at his hip with one hand to inspect the bright blade, his other hand holding the scabbard, head bowed toward the blade, getting ready for battle`
- **Mage :** `dark fantasy pixel art of a stoic female battle mage standing alone, side view in profile facing left, her whole body and face turned to the left edge of the image, an athletic slender woman, a tall pointed wide-brimmed dark charcoal hat, a long hooded black and deep purple cloak closed high at the neck, dark leather trousers and tall leather boots, a small leather spellbook at her belt, holding upright in one hand a tall gnarled dark wooden staff, her other hand raised to its tip and lighting a small violet magic flame on it with her fingertips, getting ready for battle`
- **Berserker :** `dark fantasy pixel art of a huge barbarian berserker standing alone facing the viewer, front view, a massive muscular man, a horned steel helmet, a long braided red beard, bare chest with red war paint stripes, a heavy fur mantle on his shoulders, dark leather kilt and belt, dark trousers and fur-lined boots, a small hand axe at his belt, heaving a big double-bladed great axe up onto his shoulder with both hands, getting ready for battle`

Au tour 1, « getting ready to depart » et un geste décrit en fin de phrase (serrer une sangle, ranger un grimoire) donnent des héros qui posent. Le tour 2 met un seul geste, lisible de loin, au cœur du prompt.

## La scène

Faite par la page, sans génération : le décor de la forêt sans le filtre de nuit, un voile chaud et des rayons en CSS, le feu sans flammes ni lueur, et sept bouffées de fumée en CSS qui montent du cercle. Les héros gardent leur place et la règle des 8 pixels ; le camp est à 1,35 au lieu de 1,5 pour que les têtes restent sous le titre.
