# Vague 4 — `0.6.4` — le tier 1 — tests manuels

**Branche** : `feat/v0.6.4-bestiaire-tier-1` · **Compte rendu** : [2026-12-01-bestiaire-vague-4-compte-rendu.md](2026-12-01-bestiaire-vague-4-compte-rendu.md)
**Testé le** : 01/12/2026, sur `656ccd81` (le jeu livré en `bf95aa56`, la note de version en `674be80e` ; les suivants sont des documents), par le propriétaire
**Résultat** : 28 ✅ (T1 à T28) · 0 ❌ · 0 non testé

**Ce que la vague change, en bref.** **Sept ennemis neufs au tier 1, et le Gobelin vole.** Le Rat prend une demi-place, et deux Rats en font une : la composition et le plateau comptent des places (cinq), et des ennemis (six au plus). Une intention porte deux effets au plus, un coup puis son complément : le Slime de givre, de braise et d'orage posent Gel, Feu ou Foudre ; l'Araignée venimeuse, du Poison ; le Corbeau charognard se soigne de la moitié des PV qu'il fait perdre ; le Gobelin vole 5 or par coup. Un ennemi porte des **traits** : l'esquive du Kobold éclaireur (20 %), la riposte des trois slimes élémentaires (50 %), jouées dans le coup du héros. Le Slime et le Gobelin sont redessinés. À l'écran : une pastille par effet, une phrase par intention, les traits en tête des statuts, une section « TRAITS » dans la fiche, « Esquive ! », « Riposte ! », « −5 or ». Les autres ennemis ne changent pas de valeur (le Slime change de dessin) ; le chemin des cartes du héros ne change que là où l'esquive et la riposte entrent.

**Déjà essayé, et ce qui ne l'a pas été — à lire avant de commencer.** Un essai a été fait dans le jeu lancé, **build web de debug, Edge sans tête, 1920 × 1080**, souris seulement : les sept ennemis sur l'arc, l'esquive du Kobold, la riposte du Slime de givre, le vol du Gobelin, le Poison de l'Araignée, le soin du Corbeau, la fiche et sa section « TRAITS », les phrases à deux effets — **aucune exception** à la console. **Rien n'a été vu sous Windows, rien au doigt, et la riposte des Slimes de braise et d'orage n'a jamais été vue en jeu** : T6, T12 et T28 n'ont aucun précédent, ni les plateformes de T19 et T20.

**Repères communs.**
- **Menu de debug.** Il n'existe que dans une « RUN DEBUG » (colonne DEBUG de l'accueil, build debug), rien n'y est sauvegardé ; sa poignée est au bord gauche de l'écran, à mi-hauteur. **Tout appui dans le tiroir ferme une fiche ouverte** : préparer la situation, puis ouvrir la fiche.
- **En combat, un seul onglet, « Combat »** : « Statistiques du heros » (« PV (max N) », « Mana (max N) », « Armure », validés par Entrée ; « Soin complet », « Mana plein ») ; « Ennemis (N) », une ligne par ennemi, « N. <nom> (PV/PV max) », un champ, un bouton « 0 PV » ; **« Faire apparaitre »**, un bouton par ennemi du jeu, triés par tier puis par nom — « + Araignée venimeuse (tier 1) », « + Corbeau charognard (tier 1) », « + Gobelin (tier 1) », « + Kobold éclaireur (tier 1) », « + Rat (tier 1) », « + Slime (tier 1) », « + Slime d'orage (tier 1) », « + Slime de braise (tier 1) », « + Slime de givre (tier 1) », « + Squelette (tier 2) », « + Orc Furieux (tier 3) » — aux PV et à la Puissance d'un combat normal de l'acte courant, ajouté à droite, **jusqu'à six ennemis, sans compter les places** (les boutons se grisent à six) ; **neuf, juste dessous : une ligne par ennemi qui porte un trait, « N. <nom> : » puis trois boutons, « Trait 0 % », « normal », « 100 % »** — 0 % garde le trait sans qu'il parte jamais, 100 % le fait partir à chaque coup, « normal » rend la chance de la donnée ; « Tous les ennemis a 0 PV », « Gagner le combat », « Perdre le combat », « Sauter la phase ennemie » ; « Bonus (languette de gauche) », pour « Heros » et chaque ennemi : « +1 Puissance », « +1 Éveil de Puissance », « +1 Source de Mana », « +1 Métallisation », « +1 Source de Vie », et « Retirer les bonus » ; « Charges », pour « Heros » et chaque ennemi : « +1 Feu », « +1 Gel », « +1 Foudre », et « Retirer les charges ».
- **Sur la carte du monde**, quatre onglets : « Heros », « Run » (**« Or »**, « Acte (sans regenerer la carte) », « Niveau de run », « Drafts en attente », « Cartes par tour », « Main max », « Acte suivant (regenere la carte) »), « Deck » (« Piocher 1 », « Defausser la main », **« Ajouter une carte »** : « <nom> (coût) », tout le catalogue, cartes des lots comprises), « Reliques ». **L'or ne se règle que sur la carte** : il n'y a pas de champ d'or en combat, et l'or n'est montré nulle part en combat — on le lit sur la carte, avant et après.
- **Les cartes utiles**, à ajouter par l'onglet Deck avant le combat : *Salve* (2 dégâts, 3 coups), *Fléau béni* (3 dégâts, 2 coups), *Coup Empoisonné* (3 dégâts, puis 1 Poison pour 2 tours), *Rafale d'étincelles* (1 Foudre, puis 3 dégâts, 3 coups), *Balayage* (3 dégâts à tous les ennemis).
- **Composer une rangée** : « + <nom> » ajoute à droite, « 0 PV » retire ; ne jamais tuer le dernier ennemi (le combat est gagné). Survivre : « PV » du héros à 999, ou « Soin complet » entre deux tours.
- **Les ennemis par acte** : le tirage prend les tiers débloqués — tier 1 seul aux actes 1 à 5 (les neuf du tier 1), tiers 1 et 2 aux actes 6 à 10, tiers 1 à 3 au-delà. **Les places d'un combat** : normal, autant que l'acte (1 à l'acte 1, 2 à l'acte 2…) ; élite, 1 + (acte − 1) / 2 arrondi en dessous ; boss, 1 + (acte − 1) / 5. **Le plateau** : cinq places et six ennemis au plus ; au-delà, la réserve, une file stricte. Le journal du combat (`CombatDebugLogger`, la console : F12 sur le web, le terminal de `flutter run` sous Windows) écrit les ennemis tirés et le plafond.
- **Les sept ennemis neufs et le Gobelin** (acte 1, niveau 1 ; critique 5 %, 10 % pour le Gobelin) :

| Ennemi | PV | Place | Intention, répétée | Trait | Prix | XP · or |
|:---|:---:|:---:|:---|:---|:---:|:---:|
| Rat | 8 | ½ | 3 dégâts | — | 11,65 | 10 · 7 |
| Slime de givre | 18 | 1 | 3 dégâts, puis 2 Gel | riposte 50 % : 1 Gel | 31,8 | 30 · 11 |
| Slime de braise | 18 | 1 | 3 dégâts, puis 1 Feu | riposte 50 % : 1 Feu | 31,8 | 30 · 11 |
| Slime d'orage | 18 | 1 | 4 dégâts, puis 1 Foudre | riposte 50 % : 1 Foudre | 33,9 | 30 · 11 |
| Araignée venimeuse | 16 | 1 | 2 dégâts, puis 1 Poison pour 3 tours | — | 29,2 | 25 · 10 |
| Corbeau charognard | 16 | 1 | 4 dégâts, puis se soigne de 50 % des PV perdus par le héros | — | 33,4 | 30 · 11 |
| Kobold éclaireur | 14 | 1 | 4 dégâts | esquive 20 % | 32,9 | 30 · 11 |
| Gobelin | 28 | 1 | 5 dégâts, puis vole 5 or | — | **39,0** (33,0 avant) | 35 · 12 |

- **Les sprites** (canevas, en pixels d'art) : Rat 97 × 136, Slime 128 × 122 (162 × 152 avant), Slime de givre 127 × 129, Slime de braise 128 × 124, Slime d'orage 113 × 136, Araignée 188 × 153, Corbeau 196 × 196, Kobold 227 × 286, Gobelin 138 × 196 (198 × 278 avant). Chacun a son ombre, sauf le Corbeau, en vol bas : son ombre est une image vide. Les pattes avant de l'Araignée descendent jusqu'à 11 pixels sous son sol (voulu).
- **Les mesures en 1080p** (plein écran, un pixel d'écran par pixel d'art), celles de la vague 3 bis : pieds de l'ennemi du centre en (960, 530) ; deux ennemis en x ≈ 750 et 1170, y ≈ 541,6 ; trois en x ≈ 557, 960, 1363 ; cinq en x ≈ 277, 557, 960, 1363, 1643 (y ≈ 698,5, 575,6, 530, 575,6, 698,5) ; six, s'ils ne se touchent pas, en x ≈ 277, 488, 792, 1128, 1432, 1643. Le bas des icônes du haut : y = 56.
- **Plateformes** : l'application Windows s'ouvre maximisée ; le plein écran 1080p se teste dans Chrome, build web, F11 ; le toucher, dans l'application sur un écran tactile, ou Chrome (F12, barre d'appareil, Ctrl + Maj + M, un appareil tactile). Smart App Control peut bloquer l'exécutable Windows : noter alors « Windows non testé ».

## À tester d'abord
<!-- du plus risqué au moins risqué -->
**Le plateau en places — la tâche à risque**
1. **T1** — Deux Rats pour une place, dès l'acte 1 : plus petits, côte à côte (M1, A2, B28).
2. **T2** — Les places aux actes suivants, la réserve en file stricte, la victoire qui l'attend (M15, A5).

**L'esquive et la riposte, dans le chemin des cartes — la tâche à risque**
3. **T3** — L'esquive du Kobold : « Esquive ! », rien d'infligé, rien de posé ensuite (M6, B138).
4. **T4** — *Ricochant* et la Marque du Mage face à une esquive (M6, B145, B143).
5. **T5** — La riposte du Slime de givre, coup par coup ; le héros gelé au tour suivant, pas avant (M7, B137).
6. **T6** — La riposte des Slimes de braise et d'orage — **jamais vue en jeu** (M8).
7. **T7** — Quand la riposte ne part pas, et quand elle part malgré l'Armure (M9, B133, B135).
8. **T8** — Gelés, ils gardent leurs traits : le slime riposte, le Kobold esquive (M13, B144).

**Les compléments d'un coup**
9. **T9** — Le larcin du Gobelin : « −5 or », « −3 or », puis rien ; le butin ; l'or perdu (M12, B57, A17).
10. **T10** — Le vol de vie du Corbeau, sans texte (M11, B140).
11. **T11** — Le Poison de l'Araignée (M10, B139).

**Sous Windows et au doigt — rien n'y a été vu**
12. **T12** — Les textes flottants, l'infobulle et la fiche des ennemis neufs, sous Windows et au doigt.

**Ce que le joueur lit**
13. **T13** — Les pastilles des sept et du Gobelin ; « Attaque Rapide : 2 » pour l'Araignée (M3, A15, B141).
14. **T14** — Les deux éclairs du Slime d'orage, et l'attaque à 6 (M5).
15. **T15** — Les phrases à deux effets, dans l'infobulle et dans la fiche (M3, A16).
16. **T16** — La ligne des statuts : les traits en tête, trois icônes, « +N », le butin (M4, A20, B136).
17. **T17** — La fiche : la section « TRAITS », **en capitales — à confirmer** (M4, B142, S3).
18. **T18** — Les boutons « Trait 0 % · normal · 100 % » du menu de debug (A21).

**Les sprites et l'arc**
19. **T19** — Les neuf sprites sur l'arc ; l'ombre du Slime neuf, le Corbeau sombre — **au propriétaire de juger** (M1).
20. **T20** — L'arc à six (M2).

**La composition — à voir**
21. **T21** — Une élite ou un boss de l'acte 1 tiré comme deux Rats.
22. **T22** — Le Gobelin ne sort plus à l'acte 1 pour le Mage et le Berserker (B58, accepté).

**Les textes, l'éditeur, la note**
23. **T23** — L'interface en anglais (M3).
24. **T24** — L'éditeur de contenu, onglet Ennemi (M14).
25. **T25** — La note de version `0.6.4`.

**Ce qui ne doit pas changer**
26. **T26** — Les quatre ennemis d'aujourd'hui, hors du larcin du Gobelin.
27. **T27** — Le chemin des cartes du héros, face à un ennemi sans trait.
28. **T28** — La Foudre d'une riposte remise à 0 en fin de tour : la règle des charges, **à montrer au propriétaire**.

---

## T1 — Deux Rats pour une place, dès l'acte 1 : plus petits, côte à côte
- **Atteindre la situation** : RUN DEBUG, une classe, l'acte 1 ; jouer plusieurs combats normaux (sortir de chacun par « Gagner le combat »), jusqu'à en tirer un de Rats ; le journal du combat dit ce qui a été tiré. Puis, dans un combat quelconque de l'acte 1 : « 0 PV » à l'ennemi d'origine après avoir fait « + Rat (tier 1) » deux fois.
- **Faire** : regarder la rangée à l'ouverture ; lire les barres ; tuer un Rat, puis l'autre ; regarder la récompense.
- **Attendu** : à l'acte 1, un combat normal a **une place** : soit un ennemi d'une place, seul, soit **deux Rats, jamais un seul** (un Rat tiré ne laisse place qu'à un autre Rat). Les deux Rats sont **posés côte à côte sur l'arc**, symétriques autour du centre (pieds en x ≈ 750 et 1170 en 1080p), **plus petits que tout autre ennemi** (le Rat est le plus petit sprite, sans mise à l'échelle), chacun sa barre « 8/8 », son ombre, son intention ⚡ 3. Les neuf ennemis du tier 1 sortent aux actes 1 à 5. À la victoire sur deux Rats : 10 XP et 7 or par Rat.
- **Ne doit pas changer** : un combat de l'acte 1 sans Rat garde un seul ennemi ; l'ordre de la phase ennemie, de gauche à droite.
- **Résultat** : ✅ — le 01/12, validé par le propriétaire

## T2 — Les places aux actes suivants, la réserve en file stricte, la victoire qui l'attend
- **Atteindre la situation** : onglet Run, « Acte (sans regenerer la carte) » à 2, puis à 4 ou 5, puis à 6 ou plus ; à chaque acte, quelques combats normaux, le journal ouvert. Pour la réserve : un combat qui tire plus de cinq places (acte 6 et plus), ou plus de six ennemis (des Rats nombreux, dès l'acte 4).
- **Faire** : compter les places tirées et celles du plateau ; tuer les ennemis un à un, par des cartes ou « 0 PV », en regardant qui entre ; finir par un combat où la réserve n'est pas vide quand le plateau l'est presque.
- **Attendu** : la somme des places tirées ne dépasse jamais l'acte (à l'acte 2 : deux ennemis d'une place, ou un ennemi et deux Rats, ou quatre Rats…). **Le plateau garde cinq places et six ennemis au plus** : six Rats tiennent, un septième attend. **La file est stricte** : quand la tête de la réserve est un ennemi d'une place et qu'il ne reste qu'une demi-place, il attend, **et les Rats derrière lui aussi** — personne ne passe devant ; deux Rats morts peuvent faire entrer un ennemi d'une place, un ennemi d'une place mort peut faire entrer deux Rats. Chaque entrant **arrive sur l'arc**, à sa place, son intention tirée, l'arc se recentrant. **La victoire attend la réserve vide**.
- **Ne doit pas changer** : pour des ennemis d'une place, la règle est celle d'aujourd'hui (cinq sur le plateau, le sixième en réserve) ; le menu de debug pose jusqu'à six ennemis hors des places, et un mort de ces six ne fait entrer personne.
- **Résultat** : ✅ — le 01/12, validé par le propriétaire

## T3 — L'esquive du Kobold : « Esquive ! », rien d'infligé, rien de posé ensuite
- **Atteindre la situation** : un combat de l'acte 1, « + Kobold éclaireur (tier 1) », puis « 100 % » sur sa ligne de trait ; en main *Coup Empoisonné*, *Salve*, *Rafale d'étincelles*, *Balayage* et une attaque simple (Onglet Deck, avant le combat).
- **Faire** : (a) frapper le Kobold d'une attaque simple ; (b) de *Salve* ; (c) de *Coup Empoisonné* ; (d) de *Rafale d'étincelles* ; (e) *Balayage* avec un autre ennemi sur le plateau ; (f) « normal », puis une dizaine de coups ; (g) « Trait 0 % », puis *Coup Empoisonné*.
- **Attendu** : (a) **« Esquive ! » en vert** (`#69F0AE`) au haut de la pile du Kobold, **aucun dégât** (sa barre ne bouge pas, pas de chiffre de dégât, pas de critique) ; (b) **trois « Esquive ! »**, un par coup, décalés ; (c) ni dégât **ni Poison** posé : la carte ne pose pas sur lui ce qui suit un coup esquivé (B138) ; (d) **la Foudre se pose** (elle précède tout coup), les trois coups sont esquivés ; (e) le Kobold esquive, l'autre ennemi prend ses 3 dégâts ; (f) environ un coup sur cinq esquivé ; (g) les dégâts et le Poison, comme sur tout ennemi.
- **Ne doit pas changer** : le Poison et le Feu **déjà posés** sur le Kobold le blessent à son tour (ils ne s'esquivent pas) ; la frappe du Kobold sur le héros ne s'esquive pas (le héros n'a pas de trait).
- **Résultat** : ✅ — le 01/12, validé par le propriétaire

## T4 — *Ricochant* et la Marque du Mage face à une esquive
- **Atteindre la situation** : (a) **en Mage**, un combat à trois ennemis dont le Kobold à « 100 % » ; en main deux cartes de dégâts à cible unique ; (b) si une carte *Ricochant* est à portée (la forge, sur une carte fusionnée), le Kobold à « 100 % » entre deux voisins. *Ricochant* n'est pas atteignable par le menu de debug : sinon, noter « non atteint » (les tests automatiques le gardent).
- **Faire** : (a) jouer la première carte de dégâts du tour sur le Kobold, puis la seconde sur un autre ennemi ; (b) jouer la carte *Ricochant* sur le Kobold, puis sur un voisin.
- **Attendu** : (a) **pas de Vulnérable sur le Kobold**, qui a tout esquivé ; **la seconde carte marque** l'autre ennemi (2 Vulnérable, l'icône dans sa ligne de statuts) : le compteur du passif est resté (B143) ; (b) sur le Kobold, **aucune éclaboussure** sur ses voisins (B145) ; sur un voisin, l'éclaboussure part, et celle qui touche le Kobold a son propre jet (« Esquive ! » à 100 %).
- **Ne doit pas changer** : face à des ennemis sans trait, la Marque et *Ricochant* comme en `0.6.3` (T27).
- **Résultat** : ✅ — le 01/12, validé par le propriétaire

## T5 — La riposte du Slime de givre, coup par coup ; le héros gelé au tour suivant, pas avant
- **Atteindre la situation** : un combat de l'acte 1, « + Slime de givre (tier 1) », « 100 % » sur sa ligne ; *Salve* et *Fléau béni* en main ; le héros sans Gel.
- **Faire** : (a) jouer *Salve* sur lui ; (b) « Retirer les charges », puis « Charges », « Heros : +1 Gel » ×4, puis une attaque simple sur lui, puis une autre carte de dégâts sur un autre ennemi ; finir le tour, regarder le début du suivant ; (c) pendant que le Gel du héros est en attente, une autre attaque sur le slime ; (d) « normal », puis une dizaine de coups.
- **Attendu** : (a) **« Riposte ! » à chaque coup** (trois), en vert, **à côté du slime, du côté du héros**, décalés ; le Gel du héros monte de 1 par coup (sa languette à droite : 1, 2, 3) ; le slime prend ses dégâts ; (b) le coup porte le Gel du héros à **5, son seuil** : le héros n'est **pas gelé tout de suite** — la carte suivante du même tour inflige **tous ses dégâts** ; au **début de son tour suivant**, le voile de gel sur le héros, le givre aux coins de l'écran, et ses cartes infligent **50 % de dégâts en moins** ce tour-là (B137) ; (c) un Gel en attente ne reçoit rien de plus (« Riposte ! » paraît, la languette ne bouge pas) ; (d) environ un coup sur deux riposte. La riposte **s'ajoute** à ce que le slime pose en attaquant : à son tour, 3 dégâts puis 2 Gel.
- **Ne doit pas changer** : l'ordre de la carte — la riposte part entre deux coups, un coup suivant de la même carte la voit ; la carte se résout jusqu'au bout ; les reliques et passifs de la carte jouée après.
- **Résultat** : ✅ — le 01/12, validé par le propriétaire

## T6 — La riposte des Slimes de braise et d'orage — jamais vue en jeu
- **Atteindre la situation** : un combat de l'acte 1, « + Slime de braise (tier 1) » et « + Slime d'orage (tier 1) », « 100 % » sur leurs deux lignes ; *Salve* et *Fléau béni* en main ; le héros sans charge.
- **Faire** : (a) *Fléau béni* sur le Slime de braise ; finir le tour, regarder le Feu du héros se résoudre ; (b) « Retirer les charges », « 0 PV » au Slime de braise, puis *Fléau béni* sur le Slime d'orage ; finir le tour ; (c) « Retirer les charges », puis *Salve* sur le Slime d'orage ; finir le tour (la suite est T28).
- **Attendu** : (a) **deux « Riposte ! »**, **2 Feu** sur le héros (sa languette) ; à son tour, le Feu se résout par sa règle, comme un Feu posé par le menu de debug ; (b) **deux « Riposte ! »**, **2 Foudre** sur le héros, sous le seuil : elles restent au tour ennemi, et chaque coup reçu par le héros frappe plus fort — celui du Slime d'orage, 6 au lieu de 4 hors critique et Armure (la Foudre sous le seuil : +1 par point) ; (c) **trois « Riposte ! »**, la Foudre du héros à **3** : il est **chargé** (le halo jaune), jusqu'à la fin de son tour. Aucune exception, aucun texte manquant ; en anglais, « Riposte! ».
- **Ne doit pas changer** : ce que font le Feu et la Foudre sur le héros (la règle des charges) ; ce que les slimes posent en attaquant, 1 Feu et 1 Foudre.
- **Résultat** : ✅ — le 01/12, validé par le propriétaire

## T7 — Quand la riposte ne part pas, et quand elle part malgré l'Armure
- **Atteindre la situation** : un Slime de givre à « 100 % », PV à 1 par son champ ; un second, à « 100 % », avec de l'Armure — le menu ne règle pas l'Armure d'un ennemi : « Bonus », sur sa ligne, « +1 Métallisation » plusieurs fois, puis un tour, pour qu'il en gagne au début du sien ; un troisième, « Trait 0 % ».
- **Faire** : (a) tuer le premier d'un coup ; (b) frapper le second quand son Armure absorbe tout le coup ; (c) frapper le troisième dix fois.
- **Attendu** : (a) **pas de « Riposte ! »**, pas de Gel sur le héros : un porteur tué ne riposte pas (B135) ; (b) la riposte **part** : le coup a infligé des dégâts, même absorbés (B133) ; (c) **jamais** de riposte ; son icône dit « 0 % ».
- **Ne doit pas changer** : le Poison et le Feu du héros sur un slime ne déclenchent jamais de riposte (ils ne sont pas des coups).
- **Résultat** : ✅ — le 01/12, validé par le propriétaire

## T8 — Gelés, ils gardent leurs traits : le slime riposte, le Kobold esquive
- **Atteindre la situation** : un Slime de givre (ou de braise) et un Kobold éclaireur, tous deux à « 100 % » ; « Charges », « +1 Gel » ×3 sur chacun (leur seuil) : le voile de gel, « Gelé ».
- **Faire** : frapper le slime ; frapper le Kobold ; finir le tour.
- **Attendu** : le slime gelé **riposte** (« Riposte ! », la charge sur le héros) ; le Kobold gelé **esquive** (« Esquive ! », aucun dégât) — B144. À leur tour, gelés, ils perdent leur action (le voile se brise), comme tout ennemi gelé.
- **Ne doit pas changer** : la règle du Gel d'un ennemi (l'action perdue, les pastilles grisées et barrées).
- **Résultat** : ✅ — le 01/12, validé par le propriétaire

## T9 — Le larcin du Gobelin : « −5 or », « −3 or », puis rien ; le butin ; l'or perdu
- **Atteindre la situation** : sur la carte, onglet Run, « Or » à **13** ; noter l'or. Entrer dans un combat de l'acte 1, « + Gobelin (tier 1) », PV du héros à 999.
- **Faire** : finir le tour quatre fois, en regardant au-dessus du héros et la ligne de statuts du Gobelin ; une fois, avec assez d'Armure (champ « Armure ») pour absorber tout le coup ; ouvrir la fiche du Gobelin ; gagner le combat en le tuant ; lire l'or sur la carte. Puis, si possible, deux Gobelins.
- **Attendu** : à chaque coup du Gobelin, **« −5 or » en or** (`#FFD54F`) au-dessus du héros, puis « −5 or », puis **« −3 or »** (il n'en restait que 3), puis **rien ne flotte** (le héros n'a plus d'or) ; **💰 parmi ses statuts**, sa valeur en or, qui monte : « 5 », « 10 », « 13 », puis reste à 13 ; la fiche, dans « BONUS » : « Butin : 13 or » · « L'or volé est perdu. » ; l'Armure qui absorbe tout le coup **n'empêche pas le vol**. **L'or est perdu** : sur la carte, l'or vaut 0 plus la récompense du combat, les 13 ne reviennent pas à sa mort. Deux Gobelins : chacun son butin.
- **Ne doit pas changer** : ses 5 dégâts et son critique de 10 % ; ses PV 28, son XP 35 et son or 12 ; 💰 n'apparaît pas avant le premier vol.
- **Résultat** : ✅ — le 01/12, validé par le propriétaire

## T10 — Le vol de vie du Corbeau, sans texte
- **Atteindre la situation** : un combat de l'acte 1, « + Corbeau charognard (tier 1) », ses PV à **6** par son champ (6/16) ; le héros à 999 PV, Armure 0.
- **Faire** : finir le tour ; puis Armure 2, finir le tour ; puis Armure 20, finir le tour ; puis le Corbeau à 16/16, finir le tour.
- **Attendu** : Armure 0 : le héros perd 4, **le Corbeau remonte de 2** (8/16) — sa barre remonte, le son du soin, **aucun texte** (B140) ; Armure 2 : le héros perd 2 PV, le Corbeau **+1** (la demie vers le haut) ; Armure 20 : **rien** (aucun PV perdu) ; à ses PV max, rien. Un critique fait plus perdre et soigne d'autant (la moitié, vers le haut).
- **Ne doit pas changer** : aucune Puissance ni aucun gain inscrit sur le Corbeau ; la pastille ♥ « 50 % » (T13).
- **Résultat** : ✅ — le 01/12, validé par le propriétaire

## T11 — Le Poison de l'Araignée
- **Atteindre la situation** : un combat de l'acte 1, « + Araignée venimeuse (tier 1) », le héros à 999 PV.
- **Faire** : finir le tour trois fois ; une fois avec une Armure qui absorbe tout le coup ; regarder le début des tours du héros.
- **Attendu** : chaque morsure : 2 dégâts, puis **le Poison paraît sur le héros** (sa languette, à droite) et monte ; il le **blesse au début de ses tours** ; une Armure qui absorbe tout le coup **n'empêche pas le Poison** ; une dose dure trois tours (B139).
- **Ne doit pas changer** : la règle du Poison sur le héros (celle d'une carte qui en pose) ; la fin d'un combat gagné retire le Poison comme aujourd'hui.
- **Résultat** : ✅ — le 01/12, validé par le propriétaire

## T12 — Les textes flottants, l'infobulle et la fiche des ennemis neufs, sous Windows et au doigt
- **Atteindre la situation** : l'application Windows (maximisée) ; puis un écran tactile, ou Chrome en émulation tactile. Un combat avec le Kobold et un Slime de givre à « 100 % », un Gobelin, un Corbeau blessé.
- **Faire** : sous Windows, refaire T3 (a), T5 (a), T9 (deux coups) et T10 (un coup) ; survoler chaque intention, ouvrir chaque fiche. Au doigt : appui long sur chaque intention ; toucher chaque ennemi neuf (le Rat compris, le plus petit) pour sa fiche ; jouer une carte sur le Kobold et sur le slime.
- **Attendu** : sous Windows, **les mêmes textes et aux mêmes places que sur le web** — « Esquive ! », « Riposte ! », « −5 or », les pastilles et leurs couleurs, les émojis 💨 ↩️ 💰 lisibles (pas de carré vide) ; au doigt, l'appui long ouvre l'infobulle de l'intention, le toucher ouvre la fiche, **le Rat se touche** sans viser son voisin, une carte se joue sur le Kobold et la riposte part comme à la souris.
- **Ne doit pas changer** : l'appui au masque et le geste de la vague 3 bis.
- **Résultat** : ✅ — le 01/12, validé par le propriétaire

## T13 — Les pastilles des sept et du Gobelin ; « Attaque Rapide : 2 » pour l'Araignée
- **Atteindre la situation** : un combat de l'acte 1 ; faire apparaître chaque ennemi neuf et le Gobelin (six à la fois au plus), la souris hors du plateau.
- **Faire** : lire les pastilles au-dessus de chaque tête ; survoler chaque intention pour son libellé ; puis geler un slime élémentaire (« +1 Gel » ×3) et le relire.
- **Attendu** : une pastille par effet, dans l'ordre du coup puis du complément :
  - Rat : ⚡ « 3 » orange ; Kobold : ⚡ « 4 » orange ;
  - Slime de givre : ⚡ « 3 » · ❄ « 2 » bleu clair ; Slime de braise : ⚡ « 3 » · 🔥 « 1 » orange ; Slime d'orage : ⚡ « 4 » · éclair arrondi « 1 » ambre (T14) ;
  - Araignée : ⚡ « 2 » · 🧪 « 1 » vert ; **son libellé : « Attaque Rapide : 2 »**, sans nom propre (B141) ;
  - Corbeau : ⚡ « 4 » · ♥ **« 50 % »** vert (« 50% » en anglais) ; Gobelin : ⚡ « 5 » · pièce **« 5 »** or.
  Les icônes et les couleurs des statuts sont celles des cartes du héros (le Poison, le Gel, le Feu, la Foudre de leurs effets). Un complément montre sa valeur nue, sans « + ». Gelé : **les deux pastilles grisées et barrées**.
- **Ne doit pas changer** : la Puissance de l'Orc « +2 » et ses paliers d'attaque ; les libellés d'aujourd'hui (« Attaque Rapide : 3 », « Attaque : 8 »…).
- **Résultat** : ✅ — le 01/12, validé par le propriétaire

## T14 — Les deux éclairs du Slime d'orage, et l'attaque à 6
- **Atteindre la situation** : un combat de l'acte 1, « + Slime d'orage (tier 1) » ; puis « Bonus », sur sa ligne, « +1 Puissance » ×2 (son attaque passe à 6) ; si la pastille ne bouge pas tout de suite, attendre son intention suivante.
- **Faire** : regarder ses deux pastilles, à 4 puis à 6 ; de près (Loupe).
- **Attendu** : à 4, **un éclair orange anguleux** (⚡ « 4 », l'attaque rapide) à côté d'**un éclair arrondi ambre** (« 1 », la Foudre) ; à 6, l'attaque (« Attaque : 6 ») prend l'éclair `flash_on`, **le dessin même de la Foudre** — celle-ci en est la version arrondie — en rouge rosé, la Foudre restant ambre : **seules la couleur et l'arrondi les séparent**. **Au propriétaire de juger** si on les distingue (A15, B6 appliquée).
- **Ne doit pas changer** : les paliers d'attaque (6, 12, 20) ; la Foudre du héros à sa couleur.
- **Résultat** : ✅ — le 01/12, validé par le propriétaire ; les deux éclairs se distinguent (A15)

## T15 — Les phrases à deux effets, dans l'infobulle et dans la fiche
- **Atteindre la situation** : les ennemis de T13.
- **Faire** : survoler l'intention de chacun ; ouvrir sa fiche, section « INTENTION ».
- **Attendu**, l'infobulle (le libellé reste celui du coup, « Attaque Rapide : N ») :
  - « À son tour, Slime de givre attaquera le héros pour 3 dégâts et lui posera 2 Gel. » — de braise : « … 3 dégâts et lui posera 1 Feu. » — d'orage : « … 4 dégâts et lui posera 1 Foudre. » ;
  - « À son tour, Araignée venimeuse attaquera le héros pour 2 dégâts et lui posera 1 Poison. » ;
  - « À son tour, Corbeau charognard attaquera le héros pour 4 dégâts et se soignera de 50 % des PV qu'il lui fera perdre. » ;
  - « À son tour, Gobelin attaquera le héros pour 5 dégâts et lui volera 5 or. » ;
  - le Rat et le Kobold, la phrase d'un coup seul, inchangée : « À son tour, Rat attaquera le héros pour 3 dégâts. ».
  La fiche, les mêmes sans « À son tour, … » : « Attaquera le héros pour 3 dégâts et lui posera 2 Gel. », « … et se soignera de 50 % des PV qu'il lui fera perdre. », « … et lui volera 5 or. ». Le nom de la charge est le sien (« Gel », pas `freeze`). Gelé, la phrase de l'ennemi qui perd son tour remplace l'intention.
- **Ne doit pas changer** : les phrases des intentions d'un seul effet, mot pour mot (Squelette, Orc, Slime) ; le singulier « 1 dégât ».
- **Résultat** : ✅ — le 01/12, validé par le propriétaire

## T16 — La ligne des statuts : les traits en tête, trois icônes, « +N », le butin
- **Atteindre la situation** : un Kobold, un Slime de givre, un Gobelin qui a déjà volé (T9).
- **Faire** : (a) regarder leur ligne de statuts au repos ; (b) poser sur le Kobold « +1 Puissance », « +1 Métallisation », « +1 Source de Vie », puis « +1 Gel » ; (c) survoler la ligne ; (d) sur le Gobelin, « +1 Gel » puis « +1 Puissance » ×2.
- **Attendu** : (a) le Kobold **💨 « 20 % » en vert, en tête** ; le slime **↩️ « 50 % » en vert, en tête** ; le Gobelin 💰 et son total en or ; (b) le trait reste **toujours en tête et jamais sous « +N »** : 💨, puis deux icônes, puis « +N » (le trait compte parmi les trois) ; (c) le tiroir au survol déroule tout ; (d) chez le Gobelin, les altérations d'abord, puis les bonus, **💰 à la fin des bonus**.
- **Ne doit pas changer** : la ligne d'un ennemi sans trait ni butin, comme en `0.6.3` ; les languettes du héros (il n'a ni trait ni butin).
- **Résultat** : ✅ — le 01/12, validé par le propriétaire

## T17 — La fiche : la section « TRAITS », en capitales — à confirmer
- **Atteindre la situation** : un Kobold, un Slime de givre, de braise, d'orage ; un Gobelin qui a volé ; un Rat.
- **Faire** : ouvrir la fiche de chacun.
- **Attendu** : sous « INTENTION », **une section « TRAITS », en vert, avant « BONUS »** : Kobold « Esquive 20 % » · « Esquive 20 % des coups du héros : un coup esquivé n'inflige rien, et ne pose rien de ce que la carte pose ensuite sur lui. » ; Slime de givre « Riposte 50 % » · « Quand le héros le frappe : 50 % de chances de lui poser 1 Gel. » (de braise : « 1 Feu », d'orage : « 1 Foudre ») ; le Gobelin et le Rat **sans section « TRAITS »** (une section vide ne s'affiche pas). **Le titre est en capitales, « TRAITS », comme ses voisines « INTENTION », « BONUS », « ALTÉRATIONS »** — B142 écrivait « Traits » : un arbitrage de l'orchestrateur (S3), **à confirmer par le propriétaire**.
- **Ne doit pas changer** : le reste de la fiche (titre, barre, chiffres, intention, BONUS, ALTÉRATIONS) ; sa place et son agrandissement sur place.
- **Résultat** : ✅ — le 01/12, validé par le propriétaire ; le titre en capitales, « TRAITS », confirmé (S3)

## T18 — Les boutons « Trait 0 % · normal · 100 % » du menu de debug
- **Atteindre la situation** : un combat avec un Kobold, un slime élémentaire, et un ennemi sans trait.
- **Faire** : ouvrir l'onglet Combat ; appuyer « 100 % », « Trait 0 % », « normal » sur chaque ligne, en regardant l'icône du trait et la fiche.
- **Attendu** : **une ligne par ennemi qui porte un trait** (« N. Kobold éclaireur : », « N. Slime de givre : »), aucune pour l'ennemi sans trait ; l'icône du trait suit la chance forcée — « 100 % », puis « 0 % » — et la fiche aussi (« Esquive 100 % ») ; « normal » rend « 20 % » ou « 50 % ». Seul cet ennemi change : un second Kobold garde sa chance.
- **Ne doit pas changer** : les autres boutons de l'onglet ; « Faire apparaitre » se grise à six ennemis.
- **Résultat** : ✅ — le 01/12, validé par le propriétaire

## T19 — Les neuf sprites sur l'arc ; l'ombre du Slime neuf, le Corbeau sombre — au propriétaire de juger
- **Atteindre la situation** : plein écran 1080p (Chrome, F11), puis la fenêtre Windows maximisée ; un combat de l'acte 1 ; composer deux rangées de cinq : Rat, Slime de givre, Kobold, Araignée, Corbeau ; puis Slime, Slime de braise, Gobelin, Slime d'orage, Rat. Pour le donjon et le cimetière, qui ne sont pas en jeu (seule l'arène des pins l'est) : les images du contrôle de la partie 2, `build/arc_vague4/{a,b}_{dungeon,graveyard}.png`.
- **Faire** : regarder chaque créature, ses pieds, son ombre, l'ordre de dessin ; de près (Loupe).
- **Attendu** : chacun **son sprite**, nu sur le sol, ni fond ni cadre ; **le Slime et le Gobelin redessinés** (le Slime, 128 × 122, plus petit qu'avant ; le Gobelin, 138 × 196, bien plus petit qu'avant) ; le Rat le plus petit, le Kobold le plus grand ; chaque ombre sous les pieds, **le Corbeau sans ombre**, en vol bas ; les pattes avant de l'Araignée un peu sous son sol, voulu ; en 1080p, net. **À juger par le propriétaire** : **l'ombre du Slime neuf est à peine visible** (elle n'a pas été vue sur le donjon) ; **le Corbeau est sombre et peu contrasté sur le donjon et sur le cimetière**. Une retouche de dessin, s'il en faut une, est une demande à part.
- **Ne doit pas changer** : le Squelette, l'Orc et les héros ; le placement sur l'arc par la largeur ; les ornements au-dessus des têtes.
- **Résultat** : ✅ — le 01/12, validé par le propriétaire ; les neuf sprites acceptés tels quels, l'ombre du Slime et le Corbeau compris

## T20 — L'arc à six
- **Atteindre la situation** : plein écran 1080p ; « Faire apparaitre » jusqu'à six : (a) six Slimes de givre ; (b) six ennemis mêlés du tier 1, Kobold et Corbeau compris ; (c) quatre ennemis et deux Rats.
- **Faire** : regarder les places, les écarts, le haut des piles.
- **Attendu** : (a) six sur l'arc, pieds en x ≈ 277, 488, 792, 1128, 1432, 1643 ; (b) chacun à sa place ; si deux voisins se toucheraient, le groupe passe côte à côte, et réduit ensemble s'il ne tient pas — les ornements gardent leur taille ; (c) les Rats à leur place, sans règle propre. Partout, **rien sous la barre du haut** : le haut des pastilles reste sous y = 56 (le Kobold au centre garde de la marge).
- **Ne doit pas changer** : les boutons se grisent à six ; l'ordre de la rangée est celui de la phase ennemie.
- **Résultat** : ✅ — le 01/12, validé par le propriétaire

## T21 — Une élite ou un boss de l'acte 1 tiré comme deux Rats
- **Atteindre la situation** : RUN DEBUG, l'acte 1 ; entrer dans un nœud élite, et si possible le boss de l'acte, plusieurs fois (nouvelles runs au besoin), le journal ouvert.
- **Faire** : regarder ce qui est tiré.
- **Attendu** : à l'acte 1, une élite et un boss ont **une place** ; la composition compte des places : **deux Rats peuvent faire toute une élite, ou tout un boss**, aux PV et aux dégâts de l'élite ou du boss. Le code le permet ; **à voir** par le propriétaire : noter si cela arrive et si cela convient.
- **Ne doit pas changer** : l'échelle des élites et des boss ; leurs récompenses.
- **Résultat** : ✅ — le 01/12, validé par le propriétaire ; deux Rats pour une élite ou un boss de l'acte 1, accepté

## T22 — Le Gobelin ne sort plus à l'acte 1 pour le Mage et le Berserker
- **Atteindre la situation** : RUN DEBUG en Mage, puis en Berserker ; plusieurs combats normaux de l'acte 1, le journal ouvert (le budget et les ennemis tirés).
- **Faire** : noter les ennemis tirés.
- **Attendu** : son larcin lui coûte +6 : le Gobelin vaut **39**, au-dessus du budget de l'acte 1 du Mage et du Berserker — **il n'y sort plus** (B58, accepté). Il revient aux actes suivants. Pour le Paladin, noter ce qui se voit.
- **Ne doit pas changer** : le prix des autres ennemis d'aujourd'hui (Slime 27,9, Squelette 53,1, Orc 75,9).
- **Résultat** : ✅ — le 01/12, validé par le propriétaire

## T23 — L'interface en anglais
- **Atteindre la situation** : la langue en anglais ; les ennemis de T13, un Gobelin qui a volé.
- **Faire** : lire les noms, les pastilles, les infobulles, les fiches, les textes flottants.
- **Attendu** : les noms « Rat », « Frost Slime », « Ember Slime », « Storm Slime », « Venomous Spider », « Carrion Crow », « Kobold Scout », « Goblin » ; « Quick Attack: 2 » ; « On its turn, Frost Slime will attack the hero for 3 damage and apply 2 Freeze. », « … and heal for 50% of the HP it takes. », « … and steal 5 gold. » ; la fiche « Will attack the hero for 3 damage and apply 2 Freeze. » ; la pastille « 50% » ; « TRAITS », « Dodge 20% » · « Dodges 20% of the hero's hits: a dodged hit deals nothing, and applies nothing the card applies to it afterwards. », « Riposte 50% » · « When the hero hits it: 50% chance to apply 1 Freeze to the hero. » ; « BUFFS » : « Loot: 5 gold » · « Stolen gold is lost. » ; « Dodge! », « Riposte! », « −5 gold ».
- **Ne doit pas changer** : aucun texte français qui reste, aucune clé brute ; les textes de la vague 3 bis.
- **Résultat** : ✅ — le 01/12, validé par le propriétaire

## T24 — L'éditeur de contenu, onglet Ennemi
- **Atteindre la situation** : accueil, colonne DEBUG, « EDITEUR DE CONTENU » (l'application Windows : il écrit dans le dépôt).
- **Faire** : (a) ouvrir le Kobold, un slime élémentaire, le Rat, le Gobelin ; (b) dans un ennemi neuf (id d'essai), ajouter un trait, une demi-place, une intention à deux effets ; (c) mettre un complément en tête (un `steal_gold` seul, ou avant le coup).
- **Attendu** : (a) chacun s'ouvre, ses traits et sa place lus ; (b) les listes sont fermées : `traits[].type` propose `dodge` et `riposte` ; un effet de riposte, `apply_status` vers `hero` et ses statuts et charges seulement ; un effet d'intention, la table étendue (`lifesteal`, `steal_gold`, Poison, Gel, Feu, Foudre) ; une « place » de 0,5 est admise, toute valeur autre que 1 ou 0,5 refusée ; (c) **refusé** avant l'écriture, un message qui nomme la règle. **Nettoyer ensuite** : supprimer le dossier d'essai, relancer `dart run tool/sync_assets.dart`, vérifier `git status`.
- **Ne doit pas changer** : le gabarit d'un ennemi neuf (sans `place` ni `traits`) ; les autres onglets.
- **Résultat** : ✅ — le 01/12, validé par le propriétaire

## T25 — La note de version `0.6.4`
- **Atteindre la situation** : l'accueil, les notes de version.
- **Faire** : lire la première entrée.
- **Attendu** : **`0.6.4`, « Sept Créatures Sortent de l'Ombre »**, en tête, en français : les sept ennemis, les Rats par deux, les slimes et leur riposte, l'Araignée, le Corbeau, le Kobold, le Gobelin voleur ; le Slime et le Gobelin redessinés ; les traits en tête des statuts et la section « TRAITS » ; la phrase de l'infobulle. Chaque phrase dit vrai sur ce que les tests ci-dessus ont montré.
- **Ne doit pas changer** : les entrées des versions précédentes.
- **Résultat** : ✅ — le 01/12, validé par le propriétaire

## T26 — Les quatre ennemis d'aujourd'hui, hors du larcin du Gobelin
- **Atteindre la situation** : un combat de l'acte 1, PV du héros à 999, Armure 0 ; « + Orc Furieux (tier 3) », puis un Squelette, un Slime, un Gobelin.
- **Faire** : finir le tour six fois face à l'Orc, quatre face au Squelette, deux face au Slime et au Gobelin, en lisant l'intention et les PV perdus.
- **Attendu** (acte 1, niveau 1) : l'Orc **8, +2, 14, 10, +2, 16** ; le Squelette **8, 10, 8, 10** ; le Slime **4** ; le Gobelin **5**, puis son vol (T9) ; PV : Slime 18, Gobelin 28, Squelette 22, Orc 50 ; XP et or : 25/10, 35/12, 50/15, 100/25 ; critique 5 %, 10 %, 10 %, 15 %. Aucun trait, aucun « Esquive ! », aucune « Riposte ! » chez eux ; leurs pastilles et leurs phrases, celles de la vague 3 bis, sauf le Gobelin (T13, T15).
- **Ne doit pas changer** : tout ce qui se joue chez eux ; seul le dessin du Slime et du Gobelin change (T19).
- **Résultat** : ✅ — le 01/12, validé par le propriétaire

## T27 — Le chemin des cartes du héros, face à un ennemi sans trait
- **Atteindre la situation** : un combat face à un Slime, un Gobelin et un Rat (aucun trait) ; puis un Kobold et un slime élémentaire à « Trait 0 % ». Une classe, puis une autre.
- **Faire** : jouer les cartes de la main et une signature à cible unique (*Châtiment*, *Projectile Magique* ou *Frappe Téméraire*) ; *Salve*, *Coup Empoisonné*, *Balayage* ; si elles sont à portée, une carte *Ricochant*, *Résonant* ou *Vampirique* ; en Mage, la Marque.
- **Attendu** : tout comme en `0.6.3` — les dégâts, l'Armure, la Puissance, le critique, les coups multiples, les statuts posés, la Marque du Mage sur la première carte de dégâts du tour, l'éclaboussure, l'écho, le vol de vie de la rune, les signatures et leur recharge ; à « Trait 0 % », le Kobold et le slime se jouent comme des ennemis sans trait.
- **Ne doit pas changer** : rien de ce que fait une carte ; l'ordre des passifs et des reliques de la carte jouée ; le nettoyage des morts.
- **Résultat** : ✅ — le 01/12, validé par le propriétaire

## T28 — La Foudre d'une riposte remise à 0 en fin de tour : la règle des charges, à montrer au propriétaire
- **Atteindre la situation** : un combat de l'acte 1, « + Slime d'orage (tier 1) » à « 100 % », le héros sans charge ; *Salve* en main.
- **Faire** : jouer *Salve* sur lui : trois ripostes, la Foudre du héros à 3 ; regarder le héros chargé ; finir le tour ; regarder la languette du héros et le coup du slime.
- **Attendu** : chargé à 3 pendant son tour (le halo jaune) ; **à la fin du tour du héros, sa Foudre retombe à 0**, le halo s'éteint, **avant la phase ennemie** : personne ne l'a frappé pendant qu'il était chargé, et le coup du Slime d'orage fait **4** (hors critique et Armure, sans bonus de Foudre), puis pose 1 Foudre. Sous le seuil (deux ripostes, T6 b), elle reste et sert au tour ennemi. C'est la règle acquise des charges (ADR-117) appliquée telle quelle : **au propriétaire de dire si elle lui convient** ; un changement serait une décision, non un défaut.
- **Ne doit pas changer** : la règle de la Foudre, sur le héros comme sur un ennemi.
- **Résultat** : ✅ — le 01/12, validé par le propriétaire ; la règle des charges, appliquée à la riposte, lui convient

---

## Ce qui doit rester inchangé
*Une ligne par chose. À contrôler en passant, pendant les tests ci-dessus ; une différence est un défaut.*
- **Les quatre ennemis d'aujourd'hui** : PV, dégâts, critique, XP, or, intentions et cycles du Slime, du Squelette et de l'Orc ; le Gobelin hors de son larcin (T26).
- **Le chemin des cartes du héros** : face à un ennemi sans trait, rien de ce que fait une carte ou une signature ne change ; seules l'esquive et la riposte y entrent (T27).
- **La Foudre d'une riposte** : la règle des charges s'applique telle quelle, remise à 0 à la fin du tour du héros (T28).
- **Les charges et les statuts du héros** : ce que font le Gel (−50 % au tour suivant), le Feu, la Foudre et le Poison posés par un ennemi est la règle d'aujourd'hui.
- **La phase ennemie** : de gauche à droite, un à la fois, ses délais, l'arrêt à la mort du héros.
- **Les textes des intentions d'un seul effet**, mot pour mot.
- **La mise en scène** : l'arc, l'appui au masque, les ornements, la fiche agrandie sur place, la main, les médaillons (vague 3 bis).
- **Le menu de debug** : ses onglets et boutons d'avant, « Faire apparaitre » jusqu'à six ; seule la ligne des traits est neuve.
- **L'éditeur de contenu** : tous les onglets comme avant, hors des listes de l'onglet Ennemi (T24).
- **Les autres écrans** : accueil, sélection de classe, carte du monde, boutique, événement, repos, récompenses, deck, forge, dictionnaire.
- **La sauvegarde** : aucune sauvegarde en combat ; rien de neuf n'est sauvegardé (une sauvegarde d'une version antérieure n'a pas à se reprendre).

## Défauts trouvés
| # | Test | Ce qui a été vu | Gravité ressentie | Corrigé par |
|:---:|:---|:---|:---|:---|
