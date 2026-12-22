# Vague 3 — `0.7.3` — le Donjon

> Fiche de vague du [chantier des biomes](README.md). Les décisions M et les choix A sont ceux du [cadrage](../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), §3 et §4. Écrite le 18/12/2026 ; la répartition des créatures est décidée le 21/12 (M52 à M54), et ses trois boss le même jour (M55 à M61) ; la Bête en cage devient un loup-garou en quatre phases à son sprite, le même jour (M62) ; le regard des ennemis s'y ajoute, le même jour (M63). La marche à suivre pour un biome est au [README](README.md), §6.4, écrite à l'entrée du [Cimetière](vague_2_cimetiere.md) : relis sa fiche et son fichier de lot avant d'écrire celui-ci.

**Poids** : à fixer au triage. Probablement lourd : cinq mécanismes neufs (M56 à M60), dont une étape de combat qui vaut pour tout le jeu (M60), et le regard des ennemis (M63).

## Ce qu'elle livre

- **Le Donjon, à la troisième place de la boucle** (M1) : son dossier, son nom, son décor de combat.
- **Ses créatures** (M20) et **ses trois boss** (M5).
- **Le regard des ennemis** (M63), dans tous les biomes : chacun se tourne vers le héros selon sa place.

## Prérequis — avant l'ouverture

1. **La vague 2 close.**
2. ✅ **La répartition des créatures décidée** par le propriétaire (O7) : M52 à M54, le 21/12, sur la [page de la répartition](../../presentations/2026-12-21_donjon_repartition/index.html).
3. ✅ **Le cadrage de chacun de ses trois boss** (M5) : la Bête en cage, le Hobgobelin pillard et le Gardien du gouffre (M55 à M62), valeurs calculées sur les formules de la vague 1 par [`valeurs_donjon.py`](../../presentations/2026-12-21_boss_donjon/valeurs_donjon.py).
4. **Tous les sprites** : les quatre créatures nouvelles (M53), les trois boss et leurs petits, les ombres, une tête par boss.
5. **Le décor de combat** : ✅ [la salle des piliers](../../../art_src/decors/dungeon/arene/dungeon_arene_piliers_brief.md), dessinée par le code, validée et exportée dans `assets/` le 22/12. Elle remplace [l'arène du 28/11](../../../art_src/decors/dungeon/arene/dungeon_arene_brief.md), que la vague avait d'abord posée.

| Art du Donjon | État |
|:---|:---|
| Décor | ✅ validé, à exporter |
| Créatures nouvelles | quatre (M53) ; ✅ **les quatre validées le 21/12** : **le Forçat** ([brief](../../../art_src/sprites/forcat/tier_1/forcat_brief.md)), 270, et **le Geôlier** ([brief](../../../art_src/sprites/geolier/tier_4/geolier_brief.md)), 330, qui portent le même trou de serrure ; **le Coffre mimique** ([brief](../../../art_src/sprites/coffre_mimique/tier_1/coffre_mimique_brief.md)), 150 ; **l'Archer** ([brief](../../../art_src/sprites/archer/tier_2/archer_brief.md)), 270, garde de la prison au même trou de serrure, **né Arbalétrier** : le propriétaire l'a fait archer le 21/12, le générateur ne sachant pas dessiner une arbalète |
| Boss | cadrés (M55 à M62) ; ✅ **les trois validés le 21/12, avec leurs ombres et leurs têtes** (`<nom>_tete.png`, dans leur dossier). **La Bête en cage** ([brief](../../../art_src/sprites/loup_garou/boss/loup_garou_brief.md)) : un loup-garou en quatre sprites, un par phase (l'homme 300, le début 330, la moitié 400, l'énorme 460), et sa cage dessinée par le code, deux calques par état (fermée, porte ouverte, brisée). **Le Hobgobelin pillard** ([brief](../../../art_src/sprites/gobelin/boss/hobgobelin_pillard_brief.md)) : un sprite, 420, et son sac à part, en quatre états (presque vide, à moitié, plein, crevé). **Le Gardien du gouffre** ([brief](../../../art_src/sprites/gardien_gouffre/boss/gardien_gouffre_brief.md)) : quatre sprites, un par cran, 460, et le puits qui tient lieu de porte, dix calques dont un anneau tombe à chaque seuil |

## Les questions que la vague tranche

**O7, pour le Donjon : tranchée le 21/12** (M52 à M54).

- **Les tiers dont ce biome a besoin.** Même niveau que le Cimetière, 2 : des tiers 1 et 2 en combat, 2 et 3 à l'élite. À l'acte 3, un combat peut compter deux ennemis avec les règles d'aujourd'hui (O4, vague 1) : les créatures se jugent donc aussi par paires.

| Tier | Au Donjon seul | Partagées (A10) | Nouvelles (M53) |
|:---:|:---|:---|:---|
| 1 | Kobold éclaireur | Gobelin (Forêt) | Coffre mimique, Forçat |
| 2 | — | Golem d'argile (Forêt) ; Voleur des cryptes (Forêt, Cimetière) | Archer (né Arbalétrier) |
| 3 | Chevalier déchu, Orc Furieux | Gargouille animée (Forêt, Cimetière) | — |
| 4 | Chaman orc | — | Geôlier, qui invoque des Forçats |
| 5 | — | Bourreau, Golem moine (Forêt) | — |

**14 créatures, 4, 3, 3, 2 et 2 du tier 1 au tier 5** (M54). La Forêt en garde 21 : 7, 5, 3, 3 et 3 (M39). Ni le Rat ni le Rat alpha. À l'acte 3, sur 30 000 tirages, la créature la plus fréquente fait 19 % des combats et 25 % des élites ; 36 % des combats et 58 % des élites opposent des créatures déjà vues aux actes 1 et 2.

## Le fichier de lot doit fixer

1. **La répartition** (M52), en donnée : les `locations` de dix ennemis existants.
2. **Les quatre créatures nouvelles** (M53) : valeurs, intentions, textes en français et en anglais ; pour le Geôlier, combien de Forçats il invoque, ce qui fixe les places qu'il compte à la composition.
3. **Les trois boss** (M55 à M62), et leurs mécanismes neufs, chacun une donnée qu'un ennemi ordinaire pourra porter :
   - **l'abri** de la Bête (M56) : ce qui touche une Bête intouchable (le Feu, le Poison, la marque, une carte de zone), et ce qu'affiche la cage fermée ;
   - **les quatre phases** de la Bête (M62) : un sprite et un état de cage par phase, posés au passage des seuils de 75, 50 et 25 %, la cage dessinée en deux calques autour de la créature ; la barre de PV de l'énorme, haut de 460, passe sous la barre du haut et se place à part ;
   - **le sac** du Pillard (M57) : le vol qui remplit un sac, le bonus par pièce, le lancer, l'or rendu à sa mort ;
   - **la phase qui coupe l'intention** (M58), exception à B171 et B189 : avec l'élan, la marque, une intention déjà jouée dans le tour ;
   - **la riposte par phase** du Gardien (M59) : la dose écrite par phase, non mise à l'échelle, et son ouverture sans perte de tour ;
   - **la fin du tour ennemi** (M60), qui vaut pour tout le jeu : son ordre avec la marque (M51), les reliques de début de tour, le journal de run.
4. **Le regard des ennemis** (M63) :
   - **l'orientation de chaque sprite**, en donnée, phases comprises, à valider par le propriétaire. Premier classement de l'agent, à l'œil : vers la gauche, le Voleur des cryptes, le Kobold éclaireur, le Zombie enragé, le Cavalier de la mort, le Squelette, le Squelette à la faux et le Crâne mordeur ; vers la droite, le Docteur de la peste et l'Archer, qui sinon viserait hors de l'arène ; à trancher, le Bourreau, l'Ogre et la Main rampante ; les autres de face ;
   - **ce qui suit le miroir** : l'ombre, le contour et les halos, la zone cliquable, l'étendue à gauche et à droite des pieds que lit l'arc, la pièce qui balance et son point d'attache ; ce qui ne le suit pas : les textes, les barres, les pastilles ;
   - **le moment du retournement** quand les places changent, l'échange de deux ennemis compris.
5. **Ce que la vague 2 a laissé ouvert** : lis son compte rendu.

## Pièges

Ceux de la [vague 2](vague_2_cimetiere.md) valent ici : un lieu n'entre pas sans ses boss, un dossier neuf se déclare, la Forêt s'appauvrit. S'y ajoutent :

- **Le décor est très sombre** : un sprite sombre (une gargouille, un chevalier noir) peut s'y perdre. Chaque sprite nouveau se valide **sur ce décor**, dans l'arc, avec `creature_arc.py --decor` ; et les ennemis déplacés, dessinés devant la Forêt, s'y vérifient aussi. Contrôlés le 21/12 : tous se lisent ; le Voleur, le Chevalier déchu et la Gargouille, les plus sombres, se jugent en jeu (M52).
- **D'autres décors de donjon existent** sous `art_src/decors/` : celui de `dungeon/combat/`, un carrefour de galeries, et l'ancien `anciens_320x180/dungeon/`. Ne pas les confondre avec l'arène validée.
- **Les réglages de la paire** : à ce niveau, une créature faible seule peut être dure à deux. Les valeurs se calculent pour les deux cas. À surveiller à l'acte 3 : deux Golems d'argile ou deux Archers (deux marques) à l'élite, deux Gobelins au combat.
- **Le Geôlier invoque le Forçat**, créature ordinaire du Donjon, comme le Rat alpha ses rats : l'invocateur et son invoqué vivent dans le même lieu.
- **La fin du tour ennemi (M60) affaiblit les poseurs de Poison et de Feu** de tout le jeu (l'Araignée, le Zombie, les slimes, la Sorcière, le Docteur…) contre un héros qui se défend : leurs valeurs ne changent pas, l'écart se mesure et se montre au propriétaire.
- **Le Gardien punit les coups multiples** : un deck de Berserker à plusieurs coups par carte y souffre le plus (M61). À jouer avec chaque classe.
- **Le miroir change les étendues d'un sprite, qui décident des places de l'arc** (M63) : le côté se lit sur la place, et la place sur les étendues. Le fichier de lot fixe un ordre de calcul qui ne boucle pas, sinon un ennemi proche du centre pourrait se retourner sans fin.

## À arbitrer

La répartition et les boss ont leur réponse avant l'ouverture. Toute autre question P naît du fichier de lot.

## Ne pas absorber

Comme la vague 2 : aucun autre biome, aucune variante, aucun affixe, aucun réglage général de la difficulté.

## Tâches à risque

La fin du tour ennemi (M60) : elle touche tous les combats, et se prouve par un banc jetable sur des milliers de combats (P11). La phase qui coupe l'intention (M58), qui croise des règles acquises.

## Pour `memory-bank-sync`

Un ADR pour les mécanismes des boss du Donjon, et un autre, ou le même, pour la fin du tour ennemi (M60) ; les fiches du bestiaire et des boss ; le regard des ennemis (M63), à la fiche du rendu du combat ; l'état du Donjon au README du chantier, §5.

## Ce que le joueur voit

Après le Cimetière, une grande salle de pierre éclairée aux torches, ses gardiens, ses voleurs et ses prisonniers, et trois nouveaux boss : un prisonnier qui devient loup-garou à mesure qu'on le blesse, jusqu'à briser sa cage, un hobgobelin qui te lance l'or qu'il t'a volé, et le gardien de la porte des Enfers, qui brûle qui le frappe. Et dans tous les biomes, les ennemis des côtés se tournent vers le héros.
