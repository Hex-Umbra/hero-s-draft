# Vague 2 — `0.6.2` — le visuel : cadres de tier et décors

> Fiche de vague du [chantier du bestiaire](README.md). Les décisions citées sont celles du [cadrage](../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md), §1. Écrite le 22/11, et placée en tête du programme le même jour (B61) : le visuel passe avant le tier 1, pour que chaque sprite neuf se valide sur son vrai fond et que les vagues d'ennemis se construisent sur le placement définitif. Les chemins et les lignes de code sont **à revérifier, pas à croire**. Complétée le 23/11, après l'audit du chantier : la couture de lieu (B66), le fond de fenêtre séparé (B67), puis la règle d'échelle, les géométries des cadres et le lieu (B72 à B74), tranchés sur les maquettes de l'[audit](https://claude.ai/artifact/GqvVVedFnU9ZBSYQL1ME2P), diapositives 24 à 31 ; enfin les anciens sprites, le décor des autres écrans et l'ancrage de la vague 1 (B75 à B79), sur ses diapositives 34 à 48.

**Poids** : lourd — une spec, un plan. Aucun mécanisme de combat, aucun ennemi neuf ; mais l'échelle du plateau et le placement changent tout ce qui s'ancre à une carte d'ennemi.

## Ce qu'elle livre

- **Le cadre de tier** de chaque ennemi : la fenêtre de 64 × 96 est la même pour tous, le cadre grossit avec le tier, et la menace se lit avant l'illustration. **Le code reçoit les cinq tiers**, aux géométries de B73 : 88 × 120, 96 × 128, 104 × 136, 112 × 144 et 120 × 152, soit 12, 16, 20, 24 et 28 pixels de bordure. **Les cinq cadres sont dessinés** (B81) : une gravure épineuse ajourée, qui part de deux coins opposés et envahit le cadre de tier en tier ; la vague les exporte tous, et seul celui des boss attend les boss.
- **La règle d'échelle** (B72) : le cadre à un palier pair choisi par l'écran, la créature et son fond à la moitié ; un plateau qui ne rétrécit plus en continu ; la fiche ouverte qui double la carte.
- **Le fond de fenêtre** derrière la créature : un asset séparé du cadre, trois variations par lieu, choisi par le jeu (B67 ; [DA évolutive](../../possible_upgrades/07-11-2026_direction_artistique_evolutive_cartes_Opus5.md), §16.3 ; [workflow des fonds](../../../art_src/docs/workflow_fond.md), §2). B67 amende l'identité visuelle §4.3, qui dessinait le fond dans le cadre.
- **Le décor de combat** : un décor de forêt neuf, en 640 × 360 (B74), à la place de `assets/images/bg_dungeon.png` — un JPEG sous une extension `.png` (identité visuelle, §3.3).
- **La couture de lieu** (B66, B76) : le décor et le thème du fond de fenêtre ne sont pas des constantes, ils passent par **un identifiant de lieu**, à valeur unique tant que les biomes (P-12) n'existent pas — la forêt (B74) ; les assets se rangent par lieu. **Un décor se désigne par le lieu et par l'écran** ; un écran sans image garde son fond d'aujourd'hui, et seul le combat en reçoit une dans cette vague. Elle prépare les biomes et les décors des autres écrans, elle ne les construit pas.
- **La vague 1 sur les cadres** (B77 à B79) : la barre de PV et les languettes ancrées à un gabarit de 88 × 120, centré sur la fenêtre, le même sur les cinq cadres ; la rangée alignée sur les fenêtres ; le contour de ciblage autour de la fenêtre ; la fiche ouverte qui double la carte, sa barre et ses languettes.
- **La clôture de P-08** dans la ROADMAP : le cadre en PNG par tier, tranché par l'identité visuelle du 18/09, est construit.

Les quatre ennemis d'aujourd'hui gardent leur sprite : des peintures de 1696 × 2528, au rapport 2:3 de la fenêtre — **des cartes entières, avec leur cadre peint**, et non des créatures détourées. Ils entrent dans les cadres **recadrés sur leur illustration** (B75), jusqu'à leur refonte dans la vague de leur tier (B52) : le Slime et le Gobelin en vague 4, le Squelette en vague 5, l'Orc en vague 6.

## Prérequis — avant l'ouverture

1. **Les assets, tous validés** :
   - ✅ **les cadres redessinés** (B73, B81, B82) : **validés le 25/11** par le propriétaire, tels quels. Produits le 24/11 pour les cinq tiers, corrigés le 25/11 après une analyse visuelle (B82), `art_src/cadres/tier_1.aseprite` à `tier_5.aseprite`, aux canevas de B73, par `art_src/tools/frame_tier.py`, d'après la maquette retenue ; un calque par objet (filet, ronce, pousses, fleurons, baies, écusson, gemmes), la fenêtre transparente. Ils suivent la contrainte de B77 : la marque du tier tient dans les 12 pixels au-dessus de la fenêtre. L'ancien cadre plein du tier 2 est archivé (`art_src/archives/cadres/`) ;
   - ✅ **les fonds de fenêtre** : les trois de forêt, en 128 × 192 (`art_src/fonds/forest/forest_window_1.aseprite` à `forest_window_3.aseprite`), **validés le 25/11** par le propriétaire ;
   - ✅ **le décor de combat de forêt, en 640 × 360** (B74), en couleurs peintes (B80) : **validé le 24/11**, rangé dans `art_src/decors/forest/combat/`. Sa méthode ([workflow des décors](../../../art_src/docs/workflow_decor.md), essais 5 et 6) : un plan en aplats d'après la place de l'interface, une image d'ensemble, puis l'image entière repeinte en 5120 × 2880, sans tuiles. C'est une image à plat, sans calque par objet, et elle n'est pas encore retouchée.
2. **Les réponses du propriétaire** (classe P) :
   - ✅ **la règle d'échelle** : B72 ;
   - ✅ **les géométries des cadres** : B73, celle des boss attendant leur cadrage ;
   - ✅ **le lieu unique** : la forêt, B74 ;
   - ✅ **les anciens sprites dans la fenêtre** : recadrés sur leur illustration, B75 — tranché sur les cadres provisoires et le décor du campement ; les cadres redessinés et le décor neuf se valident comme assets, au prérequis 1 ;
   - ✅ **le décor des autres écrans** : prévu par la couture, le combat seul habillé dans cette vague, B76 ;
   - ✅ **la vague 1 sur les cadres** : l'ancrage à la fenêtre, B77 ; le contour de ciblage, B78 ; la fiche ouverte, B79.

   Plus aucune question du propriétaire n'est ouverte, et ses assets sont tous validés : **les prérequis de la vague sont remplis depuis le 25/11**.

   *Ajouté le 25/11, à la spec* : six questions nées en l'écrivant ont arrêté la vague, et le propriétaire les a tranchées le même jour — le palier selon la règle, ×2 en 1440p et ×4 en 4K (B83), la fiche qui double à tout palier (B84), le plateau réduit et lissé sous le 1080p (B85), **la fenêtre Windows ouverte maximisée, qui entre dans la vague** (B86), le fond tiré par ennemi (B87), le décor hors 16:9 (B88), la carte ouverte décalée vers l'intérieur (B89). Puis, après son test de la vague livrée sur branche, où les ennemis paraissaient trop petits sur un écran de 2880 × 1800 à 200 % : la taille des ennemis suit celle du héros, nette quand elle est presque entière (B90, qui amende B72 et B83).

## Porte d'entrée

La vague 1 fusionnée dans `main` par la PR #57 (commit de fusion `32e2ad46`) et taguée `v0.6.1` le 22/11 ; la porte de l'orchestration §3.1 vérifie par `gh` que la CI de `main` et le run `release.yml` du tag sont verts, puis passe la vague 1 à « close » au journal ([README](README.md) §4) et dans la mémoire. La branche part de `main`. Les trois écarts de la vague 1 (cadrage §4) ne s'appliquent plus.

## Fichiers

`p05-cadres-et-decors` pour la spec et le plan ; `bestiaire-vague-2` pour le compte rendu et les tests manuels.

## À lire

L'identité visuelle §3 à §5 et §7 à §8 ; la DA évolutive §16 ; `art_src/docs/workflow_creature.md`, `workflow_fond.md` et `workflow_decor.md` ; `art_src/tools/README.md` (`frame_tier.py`, `creature_controle.py`) ; `lib/game/components/entities/enemy_card.dart`, `combat_entity.dart`, `health_bar.dart` ; `lib/game/systems/layout_system.dart` (`repositionEnemies` : la largeur d'un ennemi y est une constante, `visualWidthPerEnemy`) ; `lib/game/heros_draft_game.dart` (le décor, sa priorité) ; ADR-121 (l'interface des ennemis) ; le cadrage §1.3 (B17, B21, B30 : la demi-place, la meute, les six cartes, que les vagues 4 et 5 poseront sur ce placement).

## La spec doit fixer

1. **Le compositing** : le décor, puis le fond de fenêtre, la créature et le cadre ; l'offset de fenêtre de chaque cadre comme donnée, pour les cinq tiers (B73) ; un cadre qui n'est plus un rectangle plein — ses transparences laissent voir le décor, et rien ne suppose une bordure opaque.
2. **L'échelle** (B72) : le choix du palier pair selon l'écran, la créature et son fond à la moitié, le filtrage sans lissage ; ce qui remplace le facteur d'échelle continu de l'écran, le rétrécissement du plateau, le boss à 1,25 et la fiche à 1,25 ; ce que devient un écran plus petit que 1080p ; la fiche ouverte au palier pair suivant, qui double la carte, sa barre et ses languettes (B79), sa barre à la même hauteur (B40), son panneau à sa taille d'interface ; le décor de 640 × 360 à 3, 4 ou 6 pixels d'écran par pixel, et son cadrage quand l'écran n'est pas en 16:9.
3. **Le placement** : des largeurs de carte qui varient avec le tier, la somme des largeurs réelles à la place de la constante ; **la rangée alignée sur les fenêtres** (B77), et la place d'une carte comptée sur le plus large du cadre et du gabarit avec ses languettes. **Il s'écrit comme une fonction pure**, hors du composant de rendu, qui reçoit une largeur et un écart par carte : c'est ce qui le rend testable, et ce qui laisse la demi-place du Rat et les six cartes du plateau (vague 4, B30), puis la meute qui compte pour deux cartes (vague 5, B21), s'y poser sans le reprendre. Le Rat y garde une carte de tier 1 entière, avec un écart plus serré (B72).
4. **Les anciens sprites dans la fenêtre** (B75) : une carte peinte de 1696 × 2528 recadrée sur son illustration — un seul rectangle pour les quatre, à écrire une fois —, puis réduite à la fenêtre ; son filtrage, lissé, qui la sépare d'un sprite neuf ; un état transitoire, que chaque vague de tier efface, et un recadrage qui part avec le dernier ancien sprite.
5. **La vague 1 sur les cadres** (B77, B78) : le gabarit de 88 × 120 centré sur la fenêtre comme donnée unique ; la barre et son voile au-dessus du gabarit, à sa largeur ; les languettes contre ses côtés, leur déroulé vers l'intérieur (B39) relu sur ce placement ; le contour de ciblage autour de la fenêtre, cyan et ambre, et le liseré blanc qui disparaît ; ce que deviennent la zone de toucher et de survol et le rectangle de la fiche, lus aujourd'hui sur la carte (identité visuelle §4.2).
6. **Le lieu** (B66, B74, B76) : l'identifiant de lieu comme donnée, ce qu'il désigne (un décor par écran, un thème de fond de fenêtre), où il se lit, et sa valeur unique, la forêt ; les assets rangés par lieu ; le repli d'un écran sans décor sur son fond d'aujourd'hui.
7. **Le fond de fenêtre** (B67) : parmi les trois variations du lieu, qui le choisit, et quand (par combat, par ennemi).
8. **Le décor** : le remplacement de `bg_dungeon.png`, son format (PNG seulement, identité visuelle §3.3) — aujourd'hui l'image est étirée à la taille de l'écran.
9. **Un cadre absent** : les cinq sont dessinés (B81), si bien qu'aucun tier n'en manque ; le test qui refuse au chargement un tier sans cadre garde son sens pour un tier ajouté plus tard. **Un boss porte le cadre de son tier**, au même palier que les autres (B73).
10. **L'export** : le chemin d'un `.aseprite` de `art_src/` vers l'asset du jeu, pour un sprite, un cadre et un fond.
11. **Les tests** (ADR-113) : le calcul du palier et du placement ; tout ce qui se voit va au fichier de tests manuels.

## Pièges relevés à l'audit du 23/11

Lus dans le code et dans `art_src/`, sans exécution : à revérifier.

- **Tout ce qui se lit sur un ennemi s'ancre à une carte de taille fixe** : la barre, les languettes, la zone de survol, le rectangle de la fiche et les halos se déduisent de la taille de la carte, figée à 100 × 140. Passer à une taille par tier est du paramétrage, à condition que le placement soit la fonction pure du point 2.
- **Deux largeurs concurrentes** dans `repositionEnemies` : l'une pour le test de rétrécissement, l'autre pour l'espacement.
- **Tout le placement est en échelle continue** aujourd'hui — le facteur d'échelle de l'écran, le rétrécissement du plateau, le boss à 1,25, la fiche à 1,25 : c'est ce que B72 remplace, et le plus gros du travail de cette vague.
- **Aucun filtrage n'est fixé** pour les sprites dans le rendu.
- **Le cadre provisoire du tier 2 embarquait un calque de fond de fenêtre** opaque, alors que le fond est un asset séparé (B67) : les cadres redessinés du 24/11 n'en ont pas, leur fenêtre est transparente.
- **L'ancrage au cadre ne tient pas le plateau plein** : avec ses deux languettes, une carte ancrée au bord de son cadre prend de 292 à 356 pixels en 1080p, et six cartes débordent dès le tier 2. Ancrée au gabarit (B77), elle en prend 292 à tout tier. Mesuré sur les maquettes, pas en jeu.
- **Trois grilles sur un écran** : en 1080p, un pixel de décor fait 3 pixels d'écran, un pixel de cadre 2, un pixel de créature 1. C'est voulu (B72, B74) ; les maquettes du prérequis 2 le montrent sur les vrais assets.

## À arbitrer

Les questions P ont leur réponse dans les prérequis ; une mesure que les maquettes ne donnent pas et qui suit l'échelle existante est de classe T.

## Ne pas absorber

La demi-place et les six cartes (vague 4), la meute (vague 5) : le placement les prévoit, il ne les construit pas ; le cadre des boss ; aucun sprite refait ; le système de biomes (P-12) — ni pool d'ennemis par lieu, ni second lieu : la couture de lieu le prépare, elle ne le construit pas ; le décor du repos et des autres écrans, le fond plein des options du repos (B76) ; le médaillon d'élite (identité visuelle §5.1, P-14) ; la carte du héros ; le juice et les animations (P-06, P-07) ; aucun mécanisme de combat, aucun ennemi neuf.

## Tâche à risque

**Le placement et la vague 1** : des cartes de tailles différentes changent tout ce qui s'ancre à une carte d'ennemi — la barre, les languettes, la fiche, le ciblage, le survol.

## Pour `memory-bank-sync`

Un ADR pour le cadre de tier et le compositing ; les fiches `_patterns` du rendu des entités et du HUD que le diff périme ; la ligne P-08 de `docs/ROADMAP.md`, qui se clôt, et la ligne P-05.

## Ce que le joueur voit

Les ennemis d'aujourd'hui, chacun dans un cadre qui dit son tier, sa créature sur un fond, dans une salle de combat redessinée.
