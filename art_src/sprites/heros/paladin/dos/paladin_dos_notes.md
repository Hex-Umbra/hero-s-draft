# Paladin de dos — notes d'essai

**État :** essai du 29-30/11/2026, figure retenue par le propriétaire le 30/11/2026 (graine 875394, tour 5, denoise 0.6). **Exporté dans le jeu le 02/12/2026**, à la demande du propriétaire : `paladin_dos.aseprite` donne `assets/data/classes/paladin/combat.png` (calque `Créature`) et `combat_shadow.png` (calque `Ombre`), 180 × 346 ; le combat montre le Paladin de dos. Le sprite de face reste celui des menus, exporté en `portrait.png` (champ `portraitSprite` de `class.json`). La Mage est passée de dos le 03/12/2026 ([`../../mage/dos/mage_dos_notes.md`](../../mage/dos/mage_dos_notes.md)) , le Berserker le 03/12/2026 aussi ([`../../berserker/dos/berserker_dos_notes.md`](../../berserker/dos/berserker_dos_notes.md)) : les trois héros combattent de dos. Le brief du Paladin de face, `../paladin_brief.md`, garde son « de face ».

**La question de l'essai :** la recette actuelle (Z-Image Turbo, LoRA elusarca à 0.8, grille fine ×1) sait-elle faire un héros de dos sans OpenPose ? **Oui** : par la phrase pour l'orientation, l'img2img pour garder une posture, et une esquisse peinte par le code pour ce que les mots n'obtiennent pas.

Chaque PNG généré embarque son prompt, sa graine et ses réglages : `python comfy_meta.py lire <image.png>`, depuis `art_src/tools/`.

## La chaîne de la figure retenue

| Tour | Fichier | Ce qui a été fait | Réglages |
|:---|:---|:---|:---|
| 1 | `paladin_dos_t1_s837812.png` | Le prompt du Paladin de face (sa figure brute), l'orientation seule réécrite en phrase : « seen from behind, back view, his back turned to the viewer… ». 6 graines (513127 et 5 neuves) : **6 dos sur 6**, l'épée à droite sur les six, l'écu sur une seule, 837812, retenue. La cape tombait en biais | `--libre --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8` |
| 2 | `paladin_dos_t2_v2_s837812.png` | Trois phrases de cape sur 837812 ; v2 retenue : « a long white cape fastened at both pauldrons, hanging perfectly straight and symmetrical down the middle of his back, as wide as his shoulders, its bottom edge cut straight ». La graine garde son chevalier ; la cape reste étroite et en pointe de V | idem, `--seed 837812` |
| 3 | — | img2img depuis v2, la cape réécrite seule (« pure bright white… cut straight and level ») : 3 graines à 0.65 et 0.75. **La posture tient, la cape ne change pas** : la pointe en V est dans l'image de départ | `--guide base --pose 0 --edges 0 --depth 0 --denoise 0.65 / 0.75` |
| 4 | `paladin_dos_esquisse_cape.png` → `paladin_dos_t4_s799732_d0.6.png` | **L'esquisse de la cape**, peinte par le code sur v2 (1024 × 1536) : un trapèze blanc (214, 216, 204) de (400, 318)–(624, 318) à (344, 1270)–(684, 1270), quatre plis doux, une bande sous le col, le bas en rangée d'ombre ; sous le bas, la pointe rendue au fond (75, 75, 76). Repeinte sur 3 graines à 0.5 et 0.6 : la cape suit l'esquisse sur les six. 799732 à 0.6 retenue (le dos du heaume le plus net) | img2img, `--denoise 0.6`, le prompt du tour 3 |
| 5 | `paladin_dos_esquisse_croix.png` → **`paladin_dos_figure.png`** | **L'esquisse de la croix**, peinte sur 799732 : une croix latine (118, 36, 44), le côté et le dessous dans l'ombre (74, 30, 36) ; montant x 482-542, y 560-1010 ; traverse x 408-616, y 650-710. Le prompt ajoute « a large deep crimson red cross sewn on the back of the white cape between his shoulder blades ». 3 graines à 0.5 et 0.6 ; **875394 à 0.6 retenue** (la cape la plus plissée, la garde en acier) | img2img, `--denoise 0.6` |

**Ensuite :** `comfy_masque.py` (BiRefNet) → `paladin_dos_masque.png` ; `creature_grille.py … --gabarit heros` → `paladin_dos.aseprite`, 180 × 346, la figure 172 × 330, 24 couleurs, la hauteur a décidé ; le contrôle dans l'arc, `creature_arc.py … --heros` sur le sprite à plat rogné à ses 330 rangées du haut, sans l'ombre → `paladin_dos_arc_foret.png` et `paladin_dos_arc_comparaison.png` (de face, de dos sans croix, de dos avec croix sur la forêt, le donjon et le cimetière).

## Ce qui reste ouvert

- **La croix paraît posée sur la cape**, plate, sans suivre les plis (le propriétaire, 30/11/2026). Si on la retravaille, on repart de `paladin_dos_figure.png`, sans toucher au reste.
- **Sa forme :** latine ici, pattée sur la cotte et l'écu du Paladin de face.
- **De dos, il paraît plus mince** que de face (172 pixels de large contre 230), l'écu n'étant plus devant le corps ; l'écu ne se voit que par son bord.

## Les essais écartés

- **Tours 6 et 7, la génération libre sur le prompt complet** (cape droite et croix), 9 graines puis 3 phrases sur 963461 : la croix sort peinte dans le tissu, pattée sur six images sur neuf, mais **la cape finit en pointe de V sur les douze** ; les mots n'obtiennent pas le bas droit. Le propriétaire est revenu à 875394 (30/11/2026). Ces images sont restées dans `tools/.work/comfy/` (`paladin_dos_t6_*`, `paladin_dos_t7_*`).
- **Sous Z-Image, une figure de dos prend volontiers une garde en laiton** et, sur certaines graines, une visière en façade qui la fait lire de face (999633, 523964, 634572).
