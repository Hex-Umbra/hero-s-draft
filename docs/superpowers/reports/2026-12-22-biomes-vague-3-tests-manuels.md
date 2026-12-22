# Vague 3 — `0.7.3` — le Donjon — tests manuels

**Branche** : `feat/v0.7.3-donjon` · **Compte rendu** : [vague 3](2026-12-22-biomes-vague-3-compte-rendu.md) · **Fichier de lot** : [lourd](../../chantiers/chantier_biomes/spec/vague_3_donjon_lourd_spec.md)
**Testé le** : 22/12/2026 · **Résultat** : validé en bloc par le propriétaire (mécaniques, boss, créatures), sans relevé étape par étape. **Reste à voir en jeu** : le nouveau décor du Donjon, dessiné par le code, une fois intégré à la branche.

**Ce que la vague change.** L'acte 3 se joue au Donjon : 14 créatures, dont quatre neuves, et trois boss neufs. Dans tous les lieux, les ennemis des côtés se tournent vers le héros. Le Feu et le Poison du héros le frappent maintenant à la fin du tour ennemi, et l'Armure qui lui reste les absorbe. Les actes 4 et 5 se jouent encore en Forêt : c'est normal.

**Par où commencer.** Le **parcours court** (15 min) suffit pour l'essentiel. Viennent ensuite le détail par boss, à ton rythme, puis [À juger](#à-juger) : la vague s'est faite sans maquette, c'est là que tes réponses comptent le plus. Mets ✅ ou ❌ dans la dernière colonne.

**Ce que personne n'a encore essayé** : le son, la version Windows, et un boss battu sans les aides du menu DEBUG. 🆕 marque une étape jamais jouée à l'écran par un agent ; ses chiffres viennent du code.

## Comment faire

**Aller au Donjon** : à l'accueil, « RUN DEBUG », puis choisis un héros. Sur la carte, ouvre la poignée violette « DEBUG » au bord gauche, onglet « Run » : écris 3 dans « Aller a l'acte (regenere la carte) », puis **Entrée**.
**Ouvrir un boss** : même onglet, « Boss de fin d'acte (sur les trois noeuds) », clique son nom. Ferme le tiroir, puis clique un des nœuds de boss.

- **Tous les champs se valident par Entrée.** Une run de debug ne sauvegarde rien et ne touche pas à ta vraie partie.
- **Pour être tranquille**, avant un boss : onglet « Heros », « PV max » 999, puis « Soin complet » en combat.
- **En combat**, onglet « Combat » : « Soin complet », « Mana plein », « Armure », un champ de PV par ennemi, « Passer le seuil », « Faire apparaitre » et, tout en bas, les charges « +1 Feu », « +1 Gel », pour chaque ennemi comme pour ton héros (« Heros : »).
- **Pour lire les chiffres exacts** : onglet « Heros », chances de critique à 0 ; et évite le passif « Régénération d'Armure » du Paladin, dont les 2 points d'Armure absorbent une partie du Feu.
- **Sur la carte**, seul un nœud de boss relié à ta position se clique.
- **La fiche d'un ennemi** : clique dessus sans carte choisie. **Une infobulle** : passe la souris sur une pastille.

**Les valeurs attendues des boss**

| | Acte 3 | Acte 8 |
|:---|:---|:---|
| **Bête en cage** | 198 PV · Charge 6 | 645 PV · Charge 9 |
| — sous 75, 50 et 25 % | 9, puis 9 × 2, puis 9 × 3 | 14, puis 14 × 2, puis 14 × 3 |
| — chaque passage dans la cage | + 3 à chaque coup | + 3 |
| **Hobgobelin pillard** | 217 PV · coup de 9 · vole 10 or, puis 20 sous 50 % | 709 PV · 14 · 10, puis 20 |
| — le sac | Larcin : + 1 par 2 pièces. Lancer : + 1 par pièce | pareil |
| **Gardien du gouffre** | 198 PV · Griffe 6, Fouet 5 | 645 PV · 9, 7 |
| — à 0, 1, 2, 3 crans | le frapper donne 1, 2, 3, 4 Feu ; le Fouet en pose 1, 1, 2, 3 | pareil |

**Le Feu sur le héros** : 1 point fait 2 dégâts, 2 points en font 4, **3 points en font 12**.

---

## Parcours court — 15 minutes

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **C1** | Va à l'acte 3 | « Le Donjon » s'annonce en grand. Le titre dit « Le Donjon — Acte 3 » | |
| **C2** | Entre dans un combat, puis « Faire apparaitre » jusqu'à cinq ennemis, dont **Kobold éclaireur** et **Archer** | La cave voûtée en fond. De chaque côté, Kobold et Archer regardent vers le héros. Les ennemis dessinés de face ne se retournent pas | |
| **C3** | Ouvre la **Bête en cage**, frappe-la au premier tour | La cage est fermée, un 🔒 le dit. « À l'abri » : aucun dégât. Finis ton tour : elle gagne 3 de Puissance | |
| **C4** | Au tour 2 | La cage est ouverte, elle annonce 9 et prend les dégâts | |
| **C5** | « Passer le seuil » trois fois, en laissant l'écran bouger entre chaque | « Quelque chose s'éveille en lui ! », « La cage cède ! », « La bête est lâchée ! ». Elle grandit à chaque fois ; dès la deuxième, la cage est brisée à ses pieds et ne la protège plus | |
| **C6** | Ouvre le **Hobgobelin pillard**, note ton or, finis trois tours | Tu perds 10 or par tour. Il annonce 9, puis 14, puis 19, et son sac grossit | |
| **C7** | « Passer le seuil » | « Attrape ça ! » : son annonce est remplacée aussitôt par le Lancer du sac, à 39 pour 30 pièces | |
| **C8** | Finis ton tour | Le sac vole jusqu'à toi, l'écran tremble, « +15 or ». Le sac crevé reste au sol un instant | |
| **C9** | Ouvre le **Gardien du gouffre**, frappe-le deux fois avec deux attaques à un seul coup, sans prendre d'Armure, finis ton tour | 2 Feu sur toi. Sa Griffe fait 6 ; **ensuite**, le Feu fait 4 | |
| **C10** | Refais-le avec « Armure » à 30 | 6 puis 4 pris sur l'Armure, aucun PV perdu ; l'Armure ne retombe qu'après | |

---

## La Bête en cage, à l'acte 3

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **B1** | Premier tour : fais apparaître un Coffre mimique, pose « +1 Feu » trois fois sur la Bête, finis ton tour | Le Feu disparaît sans la blesser : elle garde 198 PV. Il explose quand même sur le Coffre, comme partout ailleurs : 14 dégâts | |
| **B2** | Premier tour : ajoute un ennemi, joue une carte de zone | L'autre prend les dégâts, pas elle | |
| **B3** | Sans la faire descendre sous 75 %, finis quatre tours | Barreaux, Charge, Charge, Barreaux, Charge : elle annonce 9 aux tours 2 et 3, puis 12 au tour 5 | |
| **B4** | Ouvre sa fiche dans chaque phase | La phase en cours, et ce que fera la suivante | |

## Le Hobgobelin pillard, à l'acte 3

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **H1** | Après le premier lancer, finis trois tours | Larcin 9 et 20 or volés, deux fois, puis le Lancer | |
| **H2** | Tue-le avec un sac non vide | Tout l'or du sac revient avant la récompense, qui s'y ajoute (63 or) | |
| **H3** | Laisse-le voler, mets ton « Armure » à 100 au moment du lancer | L'Armure prend tout ; le sac crève quand même et la moitié revient | |
| **H4** | Passe son seuil, puis pose « +1 Gel » six fois | Il ne lance rien ce tour-là et garde son sac | |
| **H5** 🆕 | Ton or à 0 (onglet « Run », « Or »), dès le premier tour, puis passe le seuil et finis ton tour | Il frappe à 9, sans sac qui vole | |

## Le Gardien du gouffre, à l'acte 3

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **G1** | « Passer le seuil » trois fois | « La porte s'entrouvre ! », « La porte cède ! », « Les Enfers s'ouvrent ! ». Un anneau du puits tombe et les flammes montent à chaque cran | |
| **G2** | À trois crans, frappe-le une fois, « Armure » à 0, un tour où il annonce Griffe | 4 Feu sur toi : après ses 6 dégâts, 14 de plus | |
| **G3** | Mets ses PV à 150, puis frappe-le une fois pour passer sous 148 | Le coup qui ouvre le cran ne donne que 1 Feu, la dose d'avant ; le suivant en donne 2 | |

## La fin du tour ennemi, dans tous les lieux

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **F1** 🆕 | Acte 1 : fais apparaître une **Araignée venimeuse**, prends son Poison, garde de l'Armure à la fin du tour | L'Armure absorbe le Poison avant de retomber | |
| **F2** | Un tour où aucun ennemi ne va frapper (la Bête en cage au premier tour) : « PV » à 1, « Armure » à 0, « Heros : +1 Feu », finis ton tour | Le Feu te tue à la fin du tour ennemi : « Vous êtes mort », sans nouveau tour | |

## Les quatre créatures neuves, à l'acte 3

| N° | Ennemi | Tu dois voir | |
|:--|:---|:---|:--:|
| **N1** | **Coffre mimique** | 52 PV. S'élance un tour, mord à 16 le suivant | |
| **N2** | **Forçat** | 48 PV. Frappe à 12, puis Rage : + 2 de Puissance. Il frappe donc à 12, 14, 16… | |
| **N3** | **Archer** | 51 PV. Te marque (19 dégâts, deux tours plus tard), puis tire à 16 | |
| **N4** 🆕 | **Geôlier** | 120 PV. Appelle un Forçat s'il n'en a pas, sinon frappe à 30. Du tier 4, il ne vient pas seul à l'acte 3 : « Faire apparaitre » | |

*Un coup critique fait monter les dégâts.*

## Le regard, l'écran, le son

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **R1** | En **Forêt**, puis au **Cimetière** (🆕, jamais joué), un combat à trois ennemis ou plus : Zombie enragé, Squelette, Main rampante, Docteur de la peste | Ceux des côtés regardent vers le héros ; textes, barres et icônes restent à l'endroit | |
| **R2** | Tue un ennemi du bord pour que les places changent | Celui qui change de côté se retourne d'un coup | |
| **R3** 🆕 | Une élite du Donjon à l'acte 8 | Le champion se place, chacun regarde du bon côté | |
| **R4** 🆕 | Les trois boss, sans tricher, avec chaque héros | Rien de bloqué ; note si c'est trop dur ou trop facile | |
| **R5** 🆕 | Le son allumé | Le jeu sonne comme avant ; aucun son neuf | |
| **R6** 🆕 | La version Windows : C1 à C10 | Pareil que dans le navigateur | |
| **R7** 🆕 | L'acte 3 en anglais | « The Dungeon — Act 3 » ; Caged Beast, Hobgoblin Raider, Chasm Warden ; aucun mot français hors du menu DEBUG | |

## À juger

1. **Les neuf décisions M64 à M72**, prises sans toi : [le fichier](../../chantiers/chantier_biomes/spec/vague_3_donjon_decisions_continu.md) les explique :
2. La **difficulté** des trois boss, jouée pour de vrai :
3. La cage et le puits **avancent avec le boss** quand il s'élance, et rapetissent avec lui à sa mort :
4. Le vol du sac : l'arc, la vitesse, la force de la secousse :
5. Le bandeau « TOUR ENNEMI » couvre le départ du sac :
6. Les flammes du puits, quand un anneau tombe :
7. La fiche du boss s'ouvre par-dessus la cage ou le sac :
8. Un coup multiple contre la cage fait monter plusieurs « À l'abri » du même endroit :
9. Un ennemi se retourne d'un coup, sans geste, quand un voisin meurt :
10. Trois ennemis changent leur arme de main en se retournant :

## À ne pas noter comme un défaut

- Les actes 4 et 5 en Forêt.
- Les ennemis de face, le Bourreau et l'Ogre compris, ne se retournent jamais.
- Une relique qui donne de l'Armure au début du tour ne protège plus du Feu ni du Poison : ils sont déjà passés.
- « Gagner le combat » ne rend pas l'or du sac : c'est un raccourci de debug.

## Défauts trouvés

| # | Test | Ce qui a été vu | Gravité ressentie | Corrigé par |
|:-:|:--|:---|:---|:---|
| | | | | |
