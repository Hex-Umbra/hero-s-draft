# Vague 5 — `0.7.5` — les Abysses : les décisions prises en continu

> La vague se fait **en continu** (P12, choix du propriétaire le 25/12/2026) : partout où la méthode s'arrêterait pour lui demander une décision, la recommandation est prise et la vague avance. Chacune porte un numéro M au [cadrage](../../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), avec la mention « prise en continu, sur recommandation ». **Le propriétaire les a validées en bloc le 26/12**, après la publication de la version ; les valeurs des trois boss, en fin de fichier, restent à trancher. Fichier de lot : [vague 5](vague_5_abysses_lourd_spec.md).

## M103 — Les huit créatures nouvelles : valeurs et intentions

> **Une exception à une décision acquise** (P9) : M93 dit que la Stèle donne de l'Armure « à tous les ennemis ». Ici, elle couvre **tous les autres**, pas elle-même.

- **Question.** M93 dit ce que chacune fait. Avec quels nombres ?
- **Retenu**, à l'acte 1 du tier (« dur. » : durée en tours) :

| Créature | Tier | PV | Crit. | Intentions |
|:---|:---:|:---:|:---:|:---|
| Méduse luisante | 1 | 22 | 5 | un allié blessé : Lueur, 5 PV au plus blessé ; sinon Piqûre 4 |
| Étoile tombée | 1 | 24 | 5 | Éclat 4 ; riposte : 1 Vulnérable, dur. 2, à 15, 25 ou 35 % (normal, élite, champion) |
| Œil errant | 2 | 22 | 10 | Regard 5, 1 Vulnérable, dur. 2 ; puis Rayon 7, à travers toute l'Armure |
| Tentacule | 2 | 26 | 10 | Étreinte 7, se soigne de la moitié des PV pris |
| Stèle éveillée | 3 | 40 | 15 | Runes : 8 d'Armure à tous les autres, sautée si elle est seule ; puis Chute 13 |
| Cultiste | 3 | 42 | 15 | Dague 6 ; sous 50 %, le masque tombe : Révélation 14 |
| Murène d'étoiles | 3 | 36 | 15 | Plongée (élan) ; puis Morsure 18 ; esquive 15 % |
| Roue d'yeux | 4 | 54 | 15 | Rayons 4 × 3 ; puis Éclat 14, 1 Faiblesse, dur. 2 |

- **Raison.** Alignées sur leurs voisines de tier déjà en jeu : 20 à 28 PV au tier 1, 18 à 30 au tier 2, 26 à 60 au tier 3, 40 à 70 au tier 4, et le même dégât moyen par tour. La Roue tire 4 et non 5 : après un Élémentaire de foudre, chacun de ses trois rayons fait 8 de plus.
- **Le Vulnérable de l'Étoile dure 2** : posé pendant le tour du héros, il perd un tour à la fin de ce tour. À 1, il ne servirait à rien.
- **Mesure.** Un banc de 300 combats par case, sur le vrai code, contre un héros de script sans relique ni soin et aux PV illimités : il compare, il ne prédit pas. PV perdus, en % de ceux du héros :

| | Abysses | Forêt | Cimetière | Donjon | Enfers |
|:---|:---:|:---:|:---:|:---:|:---:|
| Acte 5, ordinaire | 93 | 95 | 85 | 98 | 106 |
| Acte 5, élite | 898 | 990 | 942 | 2 652 | 1 035 |
| Acte 10, ordinaire | 354 | 340 | 311 | 181 | 292 |
| Acte 10, élite | 1 808 | 1 936 | 1 727 | 1 137 | 1 658 |

  Aucune valeur n'a changé. La Roue avec l'Élémentaire de foudre, à l'élite de l'acte 5, coûte 1 149 %, moins que deux Roues (1 505 %). La plus lourde est la Stèle : 157 % en moyenne quand elle est là. **L'Étoile ne sort jamais à l'élite**, qui tire toujours un tier au-dessus du plancher : ses chances de 25 et 35 % ne servent pas.
- **La Stèle ne se couvre pas** : l'effet qui existe, celui de la Veilleuse du Cerbère, exclut son lanceur, et M93 veut des effets existants. Seule, elle frappe à chaque tour.
- **Autres options.** Une Stèle qui se couvre aussi, à la lettre de M93 : une règle neuve, et une créature qui dure trop.
- **Renverser.** Des nombres dans huit fichiers.

## M104 — Quelle carte la Tentatrice vole

- **Question.** M97 : « la dernière carte jouée, une fois dans la défausse ». D'un tour où le héros ne joue rien, que vole-t-elle ?
- **Retenu.** **Rien.** Elle ne regarde que les cartes du tour qui finit. La Trahison suivante est alors un simple coup, de la force du Baiser. Le coût compté est celui que la carte affiche, runes comprises.
- **Raison.** Ce que l'écran montre au-dessus de la défausse est ce qui sera volé : une carte d'un tour passé peut être revenue en main, et la cible changerait au moment de finir le tour.
- **Autres options.** La dernière du combat encore dans la défausse : toujours un vol, mais une cible qui saute.
- **Renverser.** Une condition.

## M105 — Une attaque séduite : ce qui compte encore

- **Question.** M97 dit que la carte refusée est « sans effet », et que le héros se frappe « à 75 % des dégâts de sa carte ». Les passifs, les reliques, les autres effets de la carte et la recharge d'une signature ?
- **Retenu.**
  - **Refusée, elle n'est pas jouée** : rien n'est payé, aucun passif ni aucune relique ne répond, le Reflet ne la verrait pas. Une signature refusée part quand même en recharge.
  - **Retournée, elle est jouée** : elle est payée, les passifs et les reliques répondent, mais **toute la carte devient le coup**. Son Armure, sa pioche ou ses statuts ne viennent pas. Les dégâts sont ceux qu'elle affiche, tous coups additionnés, une seule fois même si elle vise un groupe. Ni écho, ni remboursement de *Transfusion*. L'Armure qui absorbe ce coup nourrit *Ferveur*, comme toute autre.
- **Raison.** « Une attaque séduite ne touche jamais la Tentatrice », et le joueur peut prévoir le coup d'un regard : 75 % du nombre écrit sur sa carte. Sans la recharge, une signature refusée se rejouerait aussitôt jusqu'à passer.
- **Autres options.** Garder les effets sur soi : une carte qui blesse et protège s'annulerait presque.
- **Renverser.** Une ligne pour chacun.

## M106 — L'obole passe avant tout

- **Question.** M98 la prend « avant la réserve de *Canalisation* ». Et avant les reliques de fin de tour ?
- **Retenu.** **Avant les deux** : elle ouvre la fin du tour. L'avertissement « il te reste du mana » continue de paraître au premier appui.
- **Raison.** Un seul moment, que l'écran peut annoncer sans se tromper : le mana qu'on voit est le mana qui paie.
- **Autres options.** Après les reliques : l'une d'elles pourrait donner ou prendre le mana de l'obole.
- **Renverser.** Déplacer un appel.

## M107 — L'œil, quand on réduit les animations

- **Question.** Où vit l'animation, et que voit un joueur qui les réduit ?
- **Retenu.** **La planche dans le dossier du lieu, sa boucle dans son fichier**, pour l'écran de combat aujourd'hui et pour tout écran de lieu demain. **Qui réduit les animations voit le décor fixe**, l'œil ouvert, tel que retenu en M101.
- **Raison.** Un autre lieu n'aura qu'une image et quelques nombres à écrire. L'œil n'apprend rien au joueur : le perdre ne lui ôte rien.
- **Autres options.** Un œil qui cligne seulement.
- **Renverser.** Une ligne.

## M108 — Le repli sur la Forêt disparaît

- **Question.** A9 donnait à la Forêt la place des biomes absents. Tous existent. Retirer ce repli, ou le garder en secours ?
- **Retenu.** **Retiré.** Un biome de la boucle sans son dossier empêche désormais le jeu de charger. Avec lui tombe M39, la règle des trois créatures par tier, qui n'avait plus d'objet depuis M94.
- **Raison.** Un secours que rien ne déclenche ne se prouve pas, et il cacherait une vraie faute sous une Forêt.
- **Autres options.** Le garder, annoncé au chargement.
- **Ce que cela coûte.** Un sixième biome devra arriver entier, d'un seul coup.
- **Renverser.** Remettre deux clés et leur lecture.

## M109 — Les mots

- **Question.** Les noms des coups, et tous les textes anglais.
- **Retenu.**

| | Français | Anglais |
|:---|:---|:---|
| Le lieu | Les Abysses | The Abyss |
| Créatures | Méduse luisante, Étoile tombée, Œil errant, Tentacule, Stèle éveillée, Cultiste, Murène d'étoiles, Roue d'yeux | Glowing Jellyfish, Fallen Star, Wandering Eye, Tentacle, Awakened Stele, Cultist, Star Moray, Wheel of Eyes |
| Méduse, Étoile | Lueur, Piqûre ; Éclat | Glow, Sting ; Flare |
| Œil, Tentacule | Regard, Rayon ; Étreinte | Gaze, Ray ; Grasp |
| Stèle | Runes, Chute | Runes, Topple |
| Cultiste | Dague ; Révélation | Dagger ; Revelation |
| Sous 50 % (🎭) | la révélation, état « Démasqué » ; « Le masque tombe ! » | the unmasking, "Unmasked" ; "The mask falls!" |
| Murène, Roue | Plongée, Morsure ; Rayons, Éclat | Dive, Bite ; Rays, Burst |
| Reflet | Reflet ; « … il t'observe » ; « Il retient » | Reflection ; "… it watches you" ; "It remembers" |
| Ses paliers (✨) | le miroir clair, état « Miroir clair » ; « Le miroir s'éclaircit ! » ; puis le miroir parfait, état « Miroir parfait » ; « Le miroir est parfait ! » | the clear mirror, "Clear mirror" ; "The mirror clears!" ; the perfect mirror, "Perfect mirror" ; "The mirror is perfect!" |
| Tentatrice | Baiser, Trahison ; « vole une carte », « joue Éclat » ; « Séduction » | Temptress : Kiss, Betrayal ; "steals a card", "plays Shard" ; "Seduction" |
| Ses cris | « Le héros refuse d'attaquer ! » ; « Le héros se frappe ! » | "The hero refuses to attack!" ; "The hero strikes themselves!" |
| Ses paliers (💋) | l'envoûtement, état « Envoûtante » ; « Elle t'envoûte ! » ; puis la passion, état « Irrésistible » ; « Tu ne peux plus lui résister ! » | the enchantment, "Enchanting" ; "She enchants you!" ; the passion, "Irresistible" ; "You can no longer resist her!" |
| Passeur | Rame, L'autre rive ; « l'autre rive dans 4 tours », « l'autre rive à ce tour », « la barque est retenue » | Ferryman : Oar, The Far Shore ; "the far shore in 4 turns", "the far shore this turn", "the boat is held" |
| L'obole | « l'obole est prête » ; « Tu paies l'obole » | "the toll is ready" ; "You pay the toll" |
| Ses paliers (🌊) | le courant, état « Le courant porte » ; « Le courant l'emporte ! » ; puis les rapides, état « Les rapides » ; « La rive t'appelle ! » | the current, "The current carries it" ; "The current takes hold!" ; the rapids, "The rapids" ; "The shore calls you!" |

- **Raison.** Les mots de la maquette quand elle en a ; pour les autres, le registre des boss précédents.
- **Renverser.** Du texte.

## Les valeurs des trois boss, mesurées — à trancher par le propriétaire

Aucune valeur n'a changé : M99 les réserve au test du propriétaire (« jamais jouées : le test du propriétaire peut les amender »). Ce ne sont donc pas des décisions, mais des nombres pour la prendre.

45 héros de script (trois classes, trois passifs, cinq runs), à PV pleins, contre les quinze boss. PV perdus, actes 5 et 10 :

| Boss | Acte 5 | Acte 10 |
|:---|:---:|:---:|
| Forêt | 51 % | 27 % |
| Cimetière | 26 % | 19 % |
| Donjon | 23 % | 12 % |
| Enfers | 16 % | 9 % |
| **Reflet** | **9 %** | **1 %** |
| **Tentatrice** | 17 % | 24 % |
| **Passeur** | **5 %** | **3 %** |

- **Le Reflet et le Passeur sont plus doux que les autres boss** ; la Tentatrice est à sa place, dure pour le Berserker (39 %).
- **L'obole joue son rôle** : toujours payer coûte 8 % des PV à l'acte 5, ne jamais payer 12 %.
- **Limite.** Le script lit parfaitement les intentions : un vrai joueur perdra sans doute plus contre ces deux-là. La comparaison entre boss est solide, les pourcentages le sont moins.
- **Des nombres déjà essayés**, si le test les trouve trop doux : Passeur, rame de 5 à 8 et rive de 22 à 30 : 13 et 6 % ; Reflet, coup de 4 à 7 et PV de 48 à 56 : 19 et 9 %.
