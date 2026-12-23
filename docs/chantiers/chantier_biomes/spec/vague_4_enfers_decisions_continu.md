# Vague 4 — `0.7.4` — les Enfers : les décisions prises en continu

> La vague se fait **en continu** (P12, choix du propriétaire le 23/12/2026) : partout où la méthode s'arrêterait pour lui demander une décision, la recommandation est prise et la vague avance. Chacune porte un numéro M au [cadrage](../../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), avec la mention « prise en continu, sur recommandation ». **Le propriétaire les a validées en bloc le 23/12**, après la publication de la version. Fichier de lot : [vague 4](vague_4_enfers_lourd_spec.md).

## M84 — Les six créatures nouvelles : valeurs et intentions

- **Question.** M74 dit ce que chacune fait. Avec quels nombres ?
- **Retenu**, à l'acte 1 du tier (« dur. » : durée en tours) :

| Créature | Tier | PV | Crit. | Intentions |
|:---|:---:|:---:|:---:|:---|
| Diablotin | 1 | 22 | 5 | un allié à aider : +1 Puissance au plus fort, dur. 99 ; sinon Griffe 4 |
| Damné | 1 | 28 | 5 | Étreinte 3 ; riposte : 1 Faiblesse, dur. 1, à 20, 30 ou 40 % (normal, élite, champion) |
| Chien des enfers | 2 | 22 | 10 | Morsures 3 × 2 ; puis Morsure ardente 5, 1 Feu |
| Fondeur | 2 | 26 | 10 | Fonte : 10 d'Armure retirée ; puis Coulée 8 |
| Tourmenteur | 3 | 38 | 15 | Fouet 3 × 3 ; puis Supplice 9, 1 Vulnérable, dur. 2 |
| Ange déchu | 4 | 56 | 15 | Condamnation : marque 12, dur. 2 ; Ailes closes : 12 d'Armure ; Lance 12, à travers toute l'Armure |

- **Raison.** Un banc grossier, à deux ennemis à l'acte 4, contre un héros moyen (104 PV, 64 dégâts par tour). Il sert à comparer, pas à prédire. Part des PV perdus :

| Paire nouvelle | PV perdus | Paire déjà en jeu | PV perdus |
|:---|:---:|:---|:---:|
| Fondeur et Chien | 21 % | Slime de braise, deux | 31 % |
| Tourmenteur et Chien | 76 % | Orc et Archer | 69 % |
| Tourmenteur, deux | 149 % | Ogre, deux | 314 % |
| Diablotin et Ogre | 150 % | Ogre et Harpie | 201 % |
| Ange et Chien | 169 % | Élémentaire de feu et Chien | 270 % |

- **Le Diablotin donne 1 et non 2** : sa Puissance s'ajoute à chaque tour et compte trois fois sur le Fouet du Tourmenteur.
- **La paire Fondeur et Chien**, que la fiche demandait de calculer, est une des plus douces : le Chien ne pose que 2 points de Feu à l'acte 4, un tour sur deux.
- **Autres options.** +2 au Diablotin ; un Feu à chaque morsure du Chien, qui s'emballe à deux.
- **Renverser.** Des nombres dans six fichiers.

## M85 — Le Cerbère : la tête seule, la rage, et le Gel

> **Une exception à une décision acquise** (P9) : B171 dit qu'une intention annoncée ne change plus, même si son motif disparaît pendant le tour du héros. Elle est limitée à l'intention qui n'a plus personne à aider.

- **Question.** Que devient un hurlement annoncé quand les deux autres têtes tombent avant qu'il parte ?
- **Retenu.** **La tête change d'intention aussitôt** et montre sa morsure. Si les autres tombent pendant les actions ennemies, son aide ne fait rien ce tour-là. La rage donne sa Puissance à la seconde où une tête tombe, même par le Feu ou le Poison.
- **Le Gel.** Chaque tête se gèle au seuil d'un boss (6), pas d'un ennemi ordinaire (3) : elle est le boss, pas une invocation.
- **Raison.** M76 : « seule, elle frappe à chaque tour ». Le script des valeurs l'a compté ainsi.
- **Autres options.** L'intention annoncée se perd : trancher deux têtes le même tour offrirait un tour sans danger.
- **Renverser.** Une condition.

## M86 — « Innocent ! » : combien de temps

- **Question.** Le Vulnérable doit couvrir deux tours entiers du héros. Quelle durée écrire ?
- **Retenu.** **3 dans la donnée** : il perd un tour à la fin de la phase où il naît. Le joueur lit « 2 » pendant son premier tour, « 1 » pendant le second. Il ne grandit pas avec l'acte. **Deux innocences de suite ne s'ajoutent pas** : la seconde remplace ce qui reste de la première.
- **Raison.** M77 à la lettre, sans règle neuve.
- **Renverser.** Un nombre.

## M87 — Signer, refuser, payer

- **Question.** Signer compte-t-il comme jouer une carte ? Quand viennent le mana et la dette ?
- **Retenu.** **Signer n'est pas jouer une carte** : aucune relique, aucun passif, aucun compte de cartes ne répond. **Le mana vient aussitôt**, puis au début de chaque tour. **La dette prend dès la fin du tour où l'on signe**, après le Feu et le Poison.
- **Raison.** M78 : « l'avantage vient aussitôt », « à la fin de chaque tour ennemi », « ni Attaque ni Compétence ».
- **Autres options.** Compter la signature comme une carte : un déclencheur gratuit pour les reliques, que les valeurs de M79 n'ont pas compté.
- **Renverser.** Une ligne pour chacun.

## M88 — Le Contrat dans la main, et ses images

- **Question.** Comment le Contrat se tient-il dans la main ? D'où viennent ses images ?
- **Retenu.** Il est **la dernière carte de l'éventail**, se joue comme une carte sans cible, et dit au survol ce que gagne le Marchand s'il est refusé (la proposition de M83). Non signé, il repart vers le Marchand à la fin du tour. Ses images, carte et feuilles suspendues, **sortent telles quelles des générateurs des maquettes validées**, sans texte.
- **Raison.** Ce que le propriétaire a validé est ce qu'il verra, au pixel près.
- **Autres options.** Redessiner les feuilles par le code du jeu : le même dessin écrit deux fois.
- **Renverser.** Remplacer des images ; la place dans la main est une ligne.

## M89 — Les mots

- **Question.** Les noms des coups du Marchand, et tous les textes anglais.
- **Retenu.**

| | Français | Anglais |
|:---|:---|:---|
| Le lieu | Les Enfers | The Hells |
| Créatures | Diablotin, Damné, Chien des enfers, Fondeur, Tourmenteur, Ange déchu | Imp, Damned Soul, Hellhound, Smelter, Tormentor, Fallen Angel |
| Diablotin, Damné | Encouragement, Griffe ; Étreinte | Goading, Claw ; Grasp |
| Chien, Fondeur | Morsures, Morsure ardente ; Fonte, Coulée | Bites, Burning Bite ; Meltdown, Molten Pour |
| Tourmenteur | Fouet, Supplice | Whip, Torment |
| Ange déchu | Condamnation, Ailes closes, Lance | Condemnation, Folded Wings, Spear |
| Cerbère | Mordeuse, Veilleuse, Hurleuse | Cerberus : Biter, Watcher, Howler |
| Ses coups | Morsure, Mâchoires ; Morsure, Veille ; Hurlement, Morsure | Bite, Crushing Jaws ; Bite, Vigil ; Howl, Bite |
| Sa rage | « Les têtes enragent ! » | "The heads rage!" |
| Juge des damnés | Maillet, Sentence ; « Interdit : Attaques », « Innocent ! » | Judge of the Damned : Gavel, Sentence ; "Forbidden: Attacks", "Innocent!" |
| Sous 50 % (⚖️) | la main lourde, état « Main lourde » ; « Chaque faute pèse double ! » | the heavy hand, "Heavy hand" ; "Every fault weighs double!" |
| Marchand d'âmes | **Coup de plume**, **Recouvrement** ; « Il signe à votre place ! » | Soul Merchant : Quill Jab, Debt Collection ; "Signed in your place!" |
| Sous 50 % (💰) | la braderie, état « Il brade » ; « Tout doit partir ! » | the clearance, "Clearance" ; "Everything must go!" |
| Contrats | de force, de mana, de sang ; « −7 PV par tour » ; « Signé par lui », « Signés par lui » | Contract of Might, of Mana, of Blood ; "−7 HP per turn" ; "Signed by it" |

- **Raison.** Les mots de la maquette quand elle en a ; pour les autres, le registre des boss précédents.
- **Renverser.** Du texte.

## M90 — Les Enfers aux actes 6 et suivants

- **Question.** Les valeurs de M79 sont calculées pour l'acte 4. Faut-il les régler aussi pour l'acte 9 ?
- **Retenu.** **Non.** Elles suivent les courbes communes ; le compte rendu donne la mesure de l'acte 9.
- **Raison.** « Aucun réglage général de la difficulté » (fiche, « Ne pas absorber »).
- **Renverser.** Une vague d'équilibrage.
