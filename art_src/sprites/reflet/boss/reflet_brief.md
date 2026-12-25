# Brief — Le Reflet (reflet, boss des Abysses)

**État :** **En jeu depuis la vague 5 des biomes (`0.7.5`).** ✅ **livré le 25/12/2026**, trois corps à 330 pixels, trois têtes de carte et le tourbillon ; tout est validé par le propriétaire

## 1. Identité

- **L'idée**, décidée le 24/12/2026 ([M96](../../../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md)) : le reflet du héros, qui lui renvoie un geste par carte jouée au tour précédent. Pour mémoire, ce brief ne décrit que les sprites.
- **Famille :** `reflet`, un des trois boss des Abysses, sur [leur décor](../../../decors/abyss/arene/abyss_arene_autre_cote_brief.md) en noir et blanc.
- **Trois corps, un par classe :** Paladin, Mage, Berserker. Le jeu montre celui du héros joué.
- **Rien à générer :** les corps se tirent par le code des portraits de face des héros, comme sur la [maquette](../../../../docs/presentations/2026-12-24_boss_abysses/index.html) ([`encre.py`](../../../../docs/presentations/2026-12-24_boss_abysses/encre.py)), retournés comme dans un miroir.
- **Allure, décidée (M100) :** une silhouette toute blanche, sans aucun détail ; en noir, l'arme, deux yeux ronds et un tourbillon entre le buste et le ventre. Le 25/12/2026, le propriétaire y ajoute le bouclier du Paladin et le livre de la Mage.
- **Au moteur, pas dans les corps :** le tourbillon, une image à part qui tourne ; ses grains noirs et le liseré violet, des particules.
- **Sa taille :** celle du héros, 330 pixels (le propriétaire, 25/12/2026) : on affronte soi-même. Écarté : 420, un géant plutôt qu'un reflet.

## 2. Corps et pose

Validé par le propriétaire le 25/12/2026 :

- **Pose :** celle du portrait de face de chaque héros, retournée ; rien d'autre ne bouge.
- **Contours repris** depuis la maquette, par [`creature_reflet.py`](../../../tools/creature_reflet.py) : bords du corps adoucis, pixels perdus ôtés, langues de la flamme de la Mage épaissies, hache du dos du Berserker taillée à sa vraie forme.
- **Le bouclier du Paladin :** noir, comme l'épée (le propriétaire, 25/12/2026) ; il était blanc sur la maquette (M100). Écartés : blanc et détouré d'une fente, conseillé par l'agent ; fondu dans le corps.
- **La place du tourbillon,** son centre en % du portrait retourné : Paladin 53,5 et 32, décalé pour ne pas toucher le bouclier ; Mage 55,7 et 33,9 ; Berserker 50,4 et 33,9, comme sur la maquette.

## 3. Équipement

Validé par le propriétaire le 25/12/2026, qui ajoute le livre :

- **Tout ce que le héros tient est noir,** cerné d'un filet blanc d'un pixel : l'épée et le bouclier du Paladin, le bâton de la Mage, sa flamme et son livre, les deux haches du Berserker.
- **Tout le reste est du corps, donc blanc :** armure, cape, chapeau, casque à cornes, fourrure.
- **Le livre de la Mage :** entamé par sa main, un trait blanc pour la tranche, sans quoi il se lit comme une plaque.

## 4. Couleurs et ombre

Validé par le propriétaire le 25/12/2026 :

- **Deux couleurs, sans aucun dégradé :** un blanc à peine bleuté (250, 250, 254) et un noir à peine bleuté (8, 8, 12). Le violet du liseré est au moteur.
- **L'ombre :** noire et transparente, posée sous tout le corps comme celle des créatures, sur son propre calque.

## 5. Les fichiers

Tous écrits par `python creature_reflet.py ../sprites/reflet/boss`, depuis `art_src/tools/` ; on corrige le script, pas les images.

- **Les corps :** `reflet_paladin.aseprite`, `reflet_mage.aseprite`, `reflet_berserker.aseprite`, au cadre du portrait de chaque héros, deux calques, `Ombre` et `Créature`.
- **Le tourbillon :** `reflet_tourbillon.png`, 24 poses de 57 × 57 bout à bout, un demi-tour ; identique à celui de la maquette.
- **Les têtes de carte, une par classe :** le visage seul, 104 × 104, sans l'arme, qui se perd en noir sur le fond de la carte. Le liseré violet est dessiné dedans, en trois bandes, car la carte n'a pas les particules du combat (le propriétaire, 25/12/2026). Écartées : blanches seules. `reflet_<classe>_tete.png`, copiées telles quelles : ce sont `head_<classe>.png` dans le jeu.
