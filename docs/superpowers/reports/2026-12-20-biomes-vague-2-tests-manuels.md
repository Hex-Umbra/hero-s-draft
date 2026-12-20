# Vague 2 — `0.7.2` — le Cimetière — tests manuels

**Branche** : `feat/v0.7.2-cimetiere` · **Compte rendu** : [vague 2](2026-12-20-biomes-vague-2-compte-rendu.md) · **Fichier de lot** : [lourd — S1, S2, S3, S5, S7](../../chantiers/chantier_biomes/spec/vague_2_cimetiere_lourd_spec.md)
**Testé le** : … · **Résultat** : … ✅ · … ❌ · … non testés

**Ce que la vague change.** L'acte 2 se joue au Cimetière : décor de nuit, trois créatures neuves, trois boss neufs. La Forêt a un nouveau décor. La carte nomme le lieu et l'annonce à l'ouverture de l'acte. Les actes 3, 4 et 5 se jouent encore en Forêt : c'est normal.

**Par où commencer.** Le **parcours court** (15 min) suffit pour l'essentiel. Le détail par boss vient après, à ton rythme ; puis [À juger](#à-juger), une ligne par point. Mets ✅ ou ❌ dans la dernière colonne.

**Ce que personne n'a encore essayé** : le son, la version Windows, et un boss battu sans les aides du menu DEBUG. Dans les tableaux, 🆕 marque une étape jamais jouée par un agent.

## Comment faire

**Aller à un acte** : à l'accueil, « RUN DEBUG », puis choisis un héros. Sur la carte, ouvre la poignée violette « DEBUG » au bord gauche, onglet « Run » : écris le numéro dans « Aller a l'acte (regenere la carte) », puis **Entrée**.
**Ouvrir un boss** (ceux du Cimetière demandent l'acte 2) : même onglet, « Boss de fin d'acte (sur les trois noeuds) », clique son nom. Ferme le tiroir, puis clique un des nœuds de boss.

- **Tous les champs se valident par Entrée.** Une run de debug ne sauvegarde rien et ne touche pas à ta vraie partie.
- **Pour être tranquille**, avant un boss : onglet « Heros », « PV max » 999, puis « Soin complet » en combat ; onglet « Run », « Cartes par tour » 10 et « Main max » 10 ; onglet « Deck », sous « Ajouter une carte », ajoute dix « Balayage » (1 mana, 3 dégâts à tous). Clique sans te presser et compte-les : les bandeaux « Carte ajoutee » couvrent le bouton.
- **En combat**, onglet « Combat » : « Soin complet », « Mana (max N) » à mettre à 99, « Mana plein », un champ de PV par ennemi, « Passer le seuil », et les charges « +1 Feu », « +1 Gel ».
- **La fiche d'un ennemi** : clique dessus sans carte choisie. **Une infobulle** : passe la souris sur une pastille.

**Les valeurs attendues.** Un boss frappe plus fort à chaque acte. *Pelletée / Coup de pelle*, par exemple, sont ses deux coups, dans l'ordre. Le Coup de pelle garde ce nom dans la fiche du boss ; la pastille qui l'annonce, elle, dit « Attaque Dévastatrice ». Les noms des coups du Roi, Taille et Estoc, ne s'affichent nulle part : lis « Attaque Dévastatrice » (« Attaque » sans l'épée) et « Attaque perçante ».

| | Acte 2 | Acte 6 |
|:---|:---|:---|
| **Fossoyeur** | 184 PV · Pelletée 6, Coup de pelle 20 · déterrer : 34 | 520 PV · 8, 28 · déterrer : 96 |
| — sous 50 %, par carte enterrée | + 7 : 27, 34, 41 | + 10 : 38, 48, 58 |
| **Sonneur de glas** | 170 PV · Clochettes 3 × 2, Bourdon 7 · glas 25 | 480 PV · 4 × 2, 10 · glas 36 |
| **Roi exhumé** | 119 PV · Taille 20, Estoc 8 (ignore l'Armure) · os : 23 PV | 336 PV · 28, 12 · os : 64 PV |
| — relevé, selon les os brisés | 60 PV, ou 30 sans le crâne · 11 d'Armure par tour | 168 PV, ou 84 · 32 d'Armure |

---

## Parcours court — 15 minutes

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **C1** | « RUN DEBUG », un héros, et regarde la carte | « La Forêt » s'affiche en grand, environ trois secondes, puis disparaît. Le titre dit « La Forêt — Acte 1 » | |
| **C2** | Entre dans le premier combat | Le décor neuf : une pinède au matin, claire. Héros, ennemis et textes se lisent bien | |
| **C3** | « Gagner le combat ». Ouvre un boss (onglet « Run »), entre, « Gagner le combat », prends ta récompense | L'acte 2 s'ouvre : « Le Cimetière » s'annonce une seule fois, **après** la récompense et, s'il y en a un, le choix de niveau, jamais dessous. Titre : « Le Cimetière — Acte 2 » | |
| **C4** | Joue deux ou trois combats de l'acte 2 | L'abbaye en ruine, la nuit. Un seul ennemi par combat, toujours du Cimetière : Main rampante, Âme errante, Crâne mordeur, Corbeau charognard ou Rat ; parfois Squelette, Voleur des cryptes ou Zombie enragé | |
| **C5** | Ouvre le **Fossoyeur**, passe le premier tour sans rien jouer | Une carte de ta main porte une pelle. À la fin du tour, 6 dégâts, « Enterrée ! », et elle est dans la fosse | |
| **C6** | Au tour suivant, mets ses PV à 140, puis joue une carte | « Déterrée ! » : la carte revient dans ta main | |
| **C7** | Ouvre le **Sonneur de glas**, mana à 99, joue dix cartes | Le compte monte à chaque carte et rougit à 9/10. À la dixième : « Le glas sonne ! −25 PV », aussitôt, en plein tour. Si tu as de l'Armure, elle en absorbe une part et le chiffre baisse | |
| **C8** | Ouvre le **Roi exhumé**, mets ses PV à 1, frappe-le | Il se brise en trois os : crâne, côtes, épée. **Le combat n'est pas gagné** | |
| **C9** | Mets les PV de chaque os à 1, et brise-les un par un, avec des attaques à une seule cible | Un cri par os, puis « Le Roi est vaincu », un court silence, et la récompense | |
| **C10** | Recommence, sans toucher aux os, et finis trois fois ton tour | Le sablier dit 2, puis 2, puis 1. Puis « Le Roi se relève ! » : 60 PV et 11 d'Armure | |

---

## Le lieu et son annonce

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **L1** | Pendant l'annonce, fais glisser la carte, clique un nœud | L'annonce ne gêne rien : la carte bouge, le nœud s'ouvre | |
| **L2** | **Une vraie partie**, pas une run de debug (elle remplace ta partie en cours). Attends la fin de l'annonce, ferme le jeu, relance, « Continuer » | Ta partie reprend ; « La Forêt » **ne s'annonce pas** une seconde fois | |
| **L3** | Encore une partie neuve. Dès l'annonce passée, retourne à l'accueil par le menu pause, puis clique « JOUER » | « Continuer » est là. « JOUER » demande confirmation avant d'effacer ta partie ; « Annuler » la garde. N'attends pas de musique : le jeu n'en a pas encore | |
| **L4** | En debug, va à l'acte 3 | « La Forêt — Acte 3 » : les lieux pas encore faits se jouent en Forêt | |
| **L5** | En debug, va à l'acte 6, clique « graveyard » sous « Biome de l'acte », et fais plusieurs combats | « Le Cimetière — Acte 6 ». Surtout ses créatures ; une venue d'ailleurs de temps en temps, c'est voulu | |
| **L6** | Acte 2, entre dans une **élite** | Un seul champion. Trois fois sur quatre : Squelette (99 PV), Voleur des cryptes (90) ou Zombie enragé (117). Sinon, la Gargouille animée (231) ou le Squelette faucheuse (179) | |
| **L7** | Ouvre un repos, une boutique, un événement de l'acte 2 | Leur fond habituel, pas le Cimetière | |

## Les trois créatures neuves, à l'acte 2

| N° | Ennemi | Tu dois voir | |
|:--|:---|:---|:--:|
| **N1** | **Main rampante** | 40 PV. Frappe à 5 et pose 1 Faiblesse, puis frappe à 7 | |
| **N2** | **Âme errante** | 33 PV. Frappe à 5 en ignorant l'Armure, à chaque tour | |
| **N3** | **Crâne mordeur** | 33 PV. Mord deux fois à 3, à chaque tour | |

*Sur un coup critique, plus rare, les dégâts montent. S'il ne vient pas, ajoute-le par « Faire apparaitre », onglet « Combat ».*

## Le Fossoyeur, à l'acte 2

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **F1** | Regarde la main dès le premier tour, puis joue la carte marquée | La pelle est là d'entrée. La carte jouée, la marque est perdue : le boss dit « Aucune carte marquée. » et n'enterre rien | |
| **F2** | Laisse-le enterrer trois cartes (un tour sur deux) | Trois trous pleins. Ensuite : « La fosse est pleine : il ne fait que frapper. », et plus aucune marque | |
| **F3** | Ne joue aucune carte. Finis le tour 1 : une carte est enterrée. Au tour 2, il annonce 20 : « Passer le seuil (91 PV) ». Finis les tours 2 et 3, puis ouvre sa fiche au tour 4 | Tour 2 : « La terre pèse plus lourd ! », mais le coup déjà annoncé reste à 20. Tour 4, deux cartes enterrées : il annonce 34, « Dont 7 par carte enterrée. » | |
| **F4** | Sous la fosse, lis la jauge pendant que tu frappes | « N / 34 ce tour ». Pleine, elle rend une carte, une seule par tour ; elle repart de 0 au tour suivant | |
| **F5** | Pose-lui « +1 Gel » six fois, un tour où une carte est marquée | Il gèle : la pelle devient grise, et rien n'est enterré | |
| **F6** | Paladin (« Châtiment ») ou Berserker (« Frappe Téméraire »). **Sur la carte**, « Cartes par tour » et « Main max » à 5, les dix « Balayage » dans le deck. Au tour 2, une carte enterrée, main pleine : mets ses PV à 140, lance la signature | « Déterrée ! », mais ta main est pleine : la carte va dans la défausse | |
| **F7** | Une carte enterrée, pose « +1 Feu » trois fois, finis ton tour | Le Feu le blesse pendant son tour, mais **ne rend aucune carte** : seuls tes coups comptent | |
| **F8** | Deux cartes enterrées, mets-le à 0 PV. Après la récompense, ouvre « Mon deck » | Le combat est gagné, et toutes tes cartes sont là, les enterrées aussi | |

## Le Sonneur de glas, à l'acte 2

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **S1** | Joue quatre cartes, finis ton tour, joue-en une | Le compte n'est pas retombé : 4, puis 5 | |
| **S2** | Après un glas, joue encore des cartes | La cloche « se tait » jusqu'à la fin du tour ; au tour suivant, elle recompte depuis 0 | |
| **S3** | Fais tomber le glas avec une **signature** comme dixième | Elle compte comme une carte | |
| **S4** | Mets ton « Armure » à 12, puis à 40, au moment du glas | 12 : « −13 PV ». 40 : « Le glas sonne ! » sans chiffre, et aucun PV perdu | |
| **S5** | À 8/10, « Passer le seuil (84 PV) », puis joue une carte | « Le glas se presse ! » et 8/8 en rouge ; le glas tombe à la carte suivante, pas avant | |
| **S6** | Mets tes PV à 1, Armure 0, et fais tomber le glas | L'effet de la carte se termine, puis l'écran de mort. Plus rien ne se joue entre les deux | |
| **S7** | Pose-lui « +1 Gel » six fois, et fais tomber le glas | Le glas tombe même gelé | |

## Le Roi exhumé, à l'acte 2

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **R1** | Fais-le tomber de quatre façons, en mettant ses PV à 1 juste avant le dernier geste : un coup ; « Balayage » ; trois « +1 Feu », puis la fin de tour ; « Coup Empoisonné » (à ajouter au deck), puis la fin de tour | Chaque fois, trois os et non la victoire | |
| **R2** | Dès qu'il tombe, appuie tout de suite sur la fin de tour | Le combat continue, les os n'attaquent pas, la récompense ne vient pas | |
| **R3** | Brise **un seul** os, puis laisse-le se relever ; refais-le pour chacun | **Crâne** : 30 PV au lieu de 60. **Côtes** : plus d'Armure. **Épée** : Taille 10, Estoc 4. Il annonce toujours Taille en se relevant | |
| **R4** | Relevé, ouvre sa fiche, puis achève-le | « Sa prochaine chute est la dernière. » Il meurt pour de bon : « Le Roi est vaincu » | |
| **R5** | Pose « +1 Gel » trois fois sur un os | L'os gèle et ne fait rien de plus ; le sablier continue | |
| **R6** | Deux os à 3 PV ou moins, le troisième à 23, « Balayage » | Les deux se brisent ensemble, leurs deux cris sur une seule ligne | |
| **R7** | Les trois os à 5 PV, « +1 Feu » trois fois sur celui du milieu, fin de tour | Le Feu les brise tous : « Le Roi est vaincu », puis la récompense | |
| **R8** | « Puissance » à 150 avant le combat, puis deux « Balayage » coup sur coup, sans attendre la fin du premier | Les trois os sont brisés d'un coup, avant de paraître : « Le Roi est vaincu », puis la récompense, sans os à l'écran. C'est voulu | |
| **R9** | Ouvre la fiche de chaque os | « N'agit pas. », et ce que le briser coûte au Roi | |

## Les héros, le son, les écrans, l'anglais

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **P1** 🆕 | Un boss de chaque, sans tricher, avec le **Paladin** et le **Berserker** | Rien de bloqué ni de coupé à l'écran ; note si c'est trop dur ou trop facile | |
| **P2** 🆕 | Le son allumé, sur les trois boss | Le jeu sonne normalement. Le glas fait le bruit d'une attaque ordinaire : il n'a pas encore de cloche | |
| **P3** 🆕 | La version Windows : C1 à C10 | Pareil que dans le navigateur | |
| **P4** | Les trois boss dans une fenêtre presque carrée : 850 de large pour 810 de haut, pas moins, sinon l'orbe de mana et « Fin de tour » sortent de l'écran | La cloche et les os ne couvrent ni le boss ni ta vie ; pour la fosse, vois « À juger ». Le format téléphone tenu debout ne se joue pas encore, avant comme après cette vague | |
| **P5** | Le jeu en anglais, acte 2 et les trois boss | « The Graveyard — Act 2 » ; Gravedigger, Knell Ringer, Exhumed King ; aucun mot français, hors du menu DEBUG | |

## À juger

1. Le **Corbeau charognard** la nuit : le bas du corps et la queue se fondent dans le décor, et il n'a pas d'ombre. Se lit-il assez ? :
2. Fenêtre presque carrée, la **fosse** mord sur le manteau du boss, et sa jauge cache ta Puissance :
3. La **pelle** sur la carte garde sa couleur pendant le tour du boss, au lieu de griser :
4. Fossoyeur mort, la fosse disparaît d'un coup, sans geste ; ses coups ne font pas voler d'éclats de pierre :
5. En grand écran, le cri du glas couvre ta Puissance et ton Armure pendant près de deux secondes :
6. Fenêtre presque carrée, les cris s'arrêtent juste au-dessus de ta Puissance et de ton Armure :
7. Deux os brisés du même coup crient sur une seule ligne :
8. Les effets posés sur un os (Gel, Poison) se rangent en ligne au-dessus de son nom :
9. Ouvrir le deck ou la pause pendant l'annonce du lieu la fait disparaître pour tout l'acte :
10. La difficulté des trois boss, jouée pour de vrai :

**Déjà corrigé, à savoir** : le héros restait un peu plus petit après un coup qui entamait à la fois son Armure et ses PV. Ce défaut datait d'avant la vague.

## À ne pas noter comme un défaut

- Les actes 3, 4 et 5 en Forêt ; aux actes 6 à 10, l'ordre des lieux tiré au sort.
- En fenêtre presque carrée, la pioche et la défausse passent sous l'orbe de mana et « Fin de tour » : c'était déjà ainsi.
- Un héros empoisonné dont les PV perdus au glas s'affichent en vert : c'était déjà ainsi.
- « Tous les ennemis a 0 PV » tue le Roi et ses os d'un coup : c'est un raccourci de debug.

## Défauts trouvés

| # | Test | Ce qui a été vu | Gravité ressentie | Corrigé par |
|:-:|:--|:---|:---|:---|
| | | | | |
