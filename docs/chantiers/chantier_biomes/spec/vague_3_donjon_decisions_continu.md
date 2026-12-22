# Vague 3 — `0.7.3` — le Donjon : les décisions prises en continu

> La vague se fait **en continu** (P12, choix du propriétaire le 21/12/2026) : partout où la méthode s'arrêterait pour lui demander une décision, la recommandation est prise et la vague avance. **Le propriétaire les a validées en bloc le 22/12**, après son test de la porte de sortie. Elle porte un numéro M au [cadrage](../../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), avec la mention « prise en continu, sur recommandation ». Fichier de lot : [vague 3](vague_3_donjon_lourd_spec.md).

## M64 — L'abri : ce qu'il arrête

- **Question.** Pendant que la cage est fermée (M56), que font à la Bête le Feu, le Poison, une marque, une carte de zone ?
- **Retenu.** **Aucun dégât, d'aucune source**, de l'annonce jusqu'à la fin du tour ennemi où l'intention se joue. On peut toujours la viser. Ce que la carte pose d'autre (Vulnérable, Feu, Poison, Gel) se pose. Le ricochet d'une carte part vers les autres. Le Feu et le Poison s'écoulent comme d'habitude, sans blesser. « À l'abri » / *Sheltered* flotte sur chaque coup arrêté ; un statut 🔒 et l'infobulle de l'intention le disent avant de jouer. Une carte de zone frappe les autres normalement.
- **La Puissance des Barreaux reste à +3** à tout acte, comme M62 l'écrit et comme le script l'a mesurée ; la table générale l'aurait fait grandir.
- **Raison.** C'est M56 à la lettre (« elle ne prend aucun dégât ») et ce que le script des valeurs a compté. Une seule phrase à retenir.
- **Autres options.** Le Feu et le Poison passent les barreaux : la Bête perd son temps fort contre deux classes de decks. Les statuts attendent, gelés, la fin de l'abri : plus doux, mais une règle de plus à expliquer.
- **Renverser.** Une condition au même endroit du code ; les valeurs de la Bête seraient à remesurer.

## M65 — Le sac du Pillard

- **Question.** Comment se comptent les pièces, et où va l'or ?
- **Retenu.** L'or volé est déjà gardé par le voleur : ce compte **est** le sac. Une pièce ajoute 0,5 dégât (la demie vers le haut), 1 au lancer, sans suivre l'acte. Le total annoncé les compte, et l'infobulle dit combien elles y pèsent. Au lancer, le sac crève **après** le coup, même si l'Armure a tout pris : la moitié revient (la pièce impaire au héros). À la mort du Pillard, tout ce qui reste revient avant la récompense. Relance : lancer, Larcin, Larcin, lancer.
- **Raison.** M57 et le script, sans compteur neuf.
- **Autres options.** Un coup absorbé en entier garde le sac entier : récompense l'Armure, mais rien ne le dit au joueur.
- **Renverser.** Peu coûteux : une valeur ou une ligne.

## M66 — Une phase qui coupe l'intention : ses limites

- **Question.** Que devient une intention coupée (M58) si c'était un élan, une marque, ou si l'ennemi a déjà agi ce tour ?
- **Retenu.** L'intention coupée est perdue, quelle qu'elle soit : ni élan, ni marque. L'ouverture s'annonce à sa place dans l'instant, et se joue à la phase ennemie qui suit. **Si le seuil tombe après que les ennemis ont commencé à agir, rien n'est coupé** : l'ouverture est l'annonce suivante, comme aujourd'hui. Franchi par le Feu ou le Poison au début de la phase ennemie, il coupe, et le sac part dans cette phase.
- **Gelé**, l'ennemi perd l'ouverture, comme toute action : geler le Pillard au moment du lancer lui fait garder son sac jusqu'au lancer suivant.
- **Raison.** L'ouverture s'annonce toujours une fois, et une seule.
- **Autres options.** Ne couper que pendant le tour du joueur : le Feu et le Poison ne déclencheraient plus le lancer aussitôt, contre M58.
- **Renverser.** Une condition.

## M67 — La riposte et le Fouet du Gardien

- **Question.** Le coup qui ouvre un cran prend-il l'ancienne dose ou la neuve ? Le Fouet grandit-il avec l'acte ?
- **Retenu.** **L'ancienne** : la dose que l'écran montrait quand le joueur a frappé. Le Feu du Fouet, comme celui de la riposte, est **fixe** : 1, 1, 2, 3 selon la phase.
- **Raison.** Le joueur n'est jamais puni d'un chiffre qu'il n'a pas vu, et c'est ce que le script a mesuré (M61).
- **Autres options.** La dose neuve : trois points de Feu de plus par combat, au pire.
- **Renverser.** Une ligne.

## M68 — La fin du tour ennemi : l'ordre

- **Question.** Où tombe l'étape de M60, par rapport aux marques posées sur les ennemis, aux reliques et au journal ?
- **Retenu.** Actions des ennemis ; marques posées sur les ennemis ; fermeture de la phase ; **Feu du héros, puis Poison** ; retombée de l'Armure ; début du tour, avec ses reliques et ses soins. La scène marque un temps après les dégâts, pour qu'ils se voient sur l'Armure. Les marques passent avant, parce que les dégâts du joueur passent avant les siens (M51) : une marque qui tue le dernier ennemi donne la victoire.
- **Conséquence visible.** Une relique qui donne de l'Armure au début du tour ne protège plus du Feu ni du Poison. En échange, toute l'Armure restée du tour les absorbe. *Bénédiction* ne convertit que l'Armure qui reste **après** eux.
- **Autres options.** Convertir l'Armure d'avant l'étape : elle servirait deux fois.
- **Renverser.** Coûteux : c'est l'ordre du tour.

## M69 — Les quatre créatures

- **Question.** Leurs valeurs (M53), à l'acte 1.
- **Retenu.**

| Créature | Tier | PV | Tour par tour | Critique | Repère |
|:---|:---:|:---:|:---|:---:|:---|
| Coffre mimique | 1 | 26 | s'élance, puis mord : 8 | 5 % | 4 par tour, comme un Slime, mais annoncé un tour d'avance |
| Forçat | 1 | 24 | Chaîne : 6 ; Rage : +2 de Puissance | 5 % | coups de 6, 8, 10, 12, un tour sur deux : 3 par tour au début, 6 aux tours 7 et 8 ; à tuer vite |
| Archer | 2 | 22 | marque de 8 (2 tours), puis tire : 7 | 10 % | 7,5 par tour ; la Harpie fait 6,5, le Squelette 9 |
| Geôlier | 4 | 40 | appelle un Forçat s'il n'en a pas, sinon Coup de clé : 10 | 10 % | sous ses pairs (54 PV, 12) parce que son Forçat s'y ajoute, comme le Nécromancien au tier 3 |

- **Un seul Forçat à la fois.** Deux Forçats qui montent en Puissance pendant que le Geôlier frappe dépasseraient ses pairs du tier 4 ; un seul garde la règle du Nécromancien. Il compte deux places. **Du tier 4, il ne sort pas à l'acte 3**, où l'on tire les tiers 1 à 3 : on le rencontre dès le Donjon de la deuxième boucle, ou quand il vient d'ailleurs.
- **Autres options.** Un Forçat qui frappe et se renforce dans le même tour : plus dur que son tier dès le troisième tour.
- **Renverser.** Des chiffres dans un fichier.

## M70 — Les noms, les mots et les icônes

- **Question.** Ce que le joueur lit.
- **Retenu.** Sans article, comme tous les ennemis. Coffre mimique / *Mimic Chest* (Gueule ouverte / *Gaping Maw*, Morsure / *Bite*) ; Forçat / *Convict* (Coup de chaîne / *Chain Lash*, Rage / *Rage*) ; Archer / *Archer* (Viser / *Take Aim*, Flèche / *Arrow*) ; Geôlier / *Jailer* (Lever d'écrou / *Release*, Coup de clé / *Key Blow*) ; au pluriel, Forçats / *Convicts*.

| Boss | Ses coups | Ses phases : icône, état, cri |
|:---|:---|:---|
| Bête en cage / *Caged Beast* | Barreaux / *Bars* ; Charge / *Charge* | 🌕 « Transformation » / *Changing*, « Quelque chose s'éveille en lui ! » / *Something wakes within him!* · ⛓️ « Cage brisée » / *Broken cage*, « La cage cède ! » / *The cage gives way!* · 🐺 « Énorme » / *Enormous*, « La bête est lâchée ! » / *The beast is loose!* |
| Hobgobelin pillard / *Hobgoblin Raider* | Larcin / *Larceny* ; Lancer du sac / *Sack Throw* | 💰 « Vol double » / *Double theft*, « Attrape ça ! » / *Catch this!* |
| Gardien du gouffre / *Chasm Warden* | Griffe / *Claw* ; Fouet de flammes / *Flame Whip* | 🔥 « Porte : 1, 2, 3 crans » / *Gate: 1 notch, 2 notches, 3 notches*, « La porte s'entrouvre ! » / *The gate cracks open!* · « La porte cède ! » / *The gate gives way!* · « Les Enfers s'ouvrent ! » / *Hell opens!* |

- **Le nom de chaque phase**, dans la fiche avant qu'elle n'arrive : la transformation / *the change*, la cage brisée / *the broken cage*, la bête énorme / *the enormous beast* ; le vol double / *the double theft* ; le premier, le deuxième, le troisième cran / *the first, second, third notch*.
- **Renverser.** Des mots dans un fichier.

## M71 — Le regard : l'orientation de chaque sprite

- **Question.** M63 : qui regarde où, et à quel moment l'ennemi se retourne-t-il ?
- **Retenu.** **À gauche** : Voleur des cryptes, Kobold éclaireur, Zombie enragé, Cavalier de la mort, Squelette, Squelette à la faux, Crâne mordeur, **Main rampante** (ses doigts avancent vers la gauche). **À droite** : Docteur de la peste, Archer. **De face**, donc jamais retournés : tous les autres, dont **le Bourreau** (sa cagoule regarde le joueur, seule la hache part de côté) et **l'Ogre** (son corps est de face, sa tête à peine tournée), leurs phases comprises, les nouveaux sprites du Donjon et tous les boss.
- **Le côté** se lit dans l'ordre des ennemis, pas en pixels : la première moitié est à gauche, la seconde à droite, celui du milieu au centre ; dans un combat de boss, chacun est d'un côté du boss. L'ennemi se retourne d'un coup, à l'instant où les places changent ; pendant l'échange du champion, au milieu du trajet. Le miroir emporte l'ombre, les contours, les halos, la zone de toucher et les pièces du sprite ; ni les textes, ni les barres, ni les icônes.
- **Autres options.** Retourner aussi le Bourreau et l'Ogre : le miroir ne changerait que la hache ou le tronc.
- **Renverser.** Un mot par fichier d'ennemi.

## M72 — La cage, le sac et le puits à l'écran

- **Question.** Sans maquette, comment se posent ces pièces dessinées à part ?
- **Retenu.** Aux places que les fiches des sprites donnent. **La cage** : fermée tant que la Bête est à l'abri, ouverte sinon, brisée à ses pieds dès 50 %. **Le sac**, dans le poing : presque vide, à moitié dès 10 pièces, plein dès 30 ; plus de sac juste après un lancer. **Le lancer** : le sac plein vole du Pillard au héros en tournant, l'écran tremble à l'impact, le sac crevé reste au sol entre eux 1,5 s puis s'efface, et « +N or » monte sur le héros. Sac vide : un élan ordinaire. **Le puits** : derrière le Gardien, un anneau tombe à chaque cran et les flammes montent. Les pièces ne comptent ni dans la largeur sur l'arc, ni dans le contour ; toucher la cage touche la Bête.
- **Renverser.** Des ancres et des seuils, en donnée.
