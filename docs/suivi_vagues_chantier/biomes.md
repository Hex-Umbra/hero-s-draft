# Suivi des vagues — Les biomes et la finale

**Chantier** : faire traverser à une run cinq lieux, chacun avec ses créatures et ses boss, et lui donner une fin — P-10, P-11 et P-12 dans `docs/ROADMAP.md`
**Versions** : de `0.7.1` à `0.7.8`
**Ouvert le** : 18/12/2026
**Avancement** : 7 vagues livrées sur 8 — dernière : vague 7, le 30/12/2026
**Ce qui fait foi techniquement** : le [chantier des biomes](../chantiers/chantier_biomes/README.md) tient le journal de chaque vague ; les décisions de conception sont dans le [cadrage](../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), §3 et §4
**Modèle** : [`_modele_suivi.md`](_modele_suivi.md)

---

## Le chantier en quelques lignes

Aujourd'hui, une run se joue dans une seule forêt, devant les trois mêmes boss, acte après acte. Et elle n'a qu'une fin possible : la mort du héros. Aussi loin qu'on aille, on ne gagne jamais.

Le chantier donne à la run une forme. Elle traverse cinq lieux, la Forêt, le Cimetière, le Donjon, les Enfers et les Abysses, chacun avec son décor, ses créatures et ses trois boss. Au bout du cinquième, le joueur choisit : repartir pour une boucle plus dure, où les lieux reviennent dans le désordre, ou entrer dans un portail vers le Vide et son dernier adversaire. Le vaincre termine la run sur un score.

Il avance en huit vagues. La première refait la difficulté, encore dans la seule forêt ; les quatre suivantes ouvrent les lieux un par un ; la sixième apporte le portail et la fin ; la septième fait du héros vainqueur le boss final suivant ; la dernière garde la trace des runs terminées.

---

## Vague 1 — version `0.7.1` — Une difficulté par boucles

*Livrée le 19/12/2026.*

**Pourquoi cette vague.** Jusqu'ici, la difficulté montait d'un pas régulier à chaque acte, et les créatures changeaient tous les cinq actes. Les combats ordinaires des cinq premiers actes ne montraient que les mêmes neuf créatures, puis celles-ci se faisaient de plus en plus rares. Une run qui traverse cinq lieux a besoin d'autre chose : que chaque lieu ait sa place et sa dureté, et qu'un deuxième passage soit plus rude que le premier. Cette vague pose cette règle avant tout nouveau décor, dans une forêt et contre des créatures que le joueur connaît déjà. Ce qui change ne vient donc que de la difficulté, et peut se régler seul.

**Ce qu'elle apporte au jeu.** Une run avance désormais par boucles de cinq actes, de plus en plus durs. Les créatures du deuxième tier arrivent dès l'acte 2, celles du troisième dès l'acte 4, et une élite est toujours menée d'un tier au-dessus de ce qu'on attend. Les créatures du début ne s'effacent plus : dès l'acte 4, elles reviennent promues, avec plus de PV, des coups plus forts et la marque du tier qu'elles ont gagné. Passé l'acte 5, une nouvelle boucle commence : elle s'ouvre un peu plus bas que la fin de la précédente, puis monte plus haut. Le début de run est nettement plus rude qu'avant, l'acte 4 surtout ; les boss sont bien plus solides jusqu'à l'acte 10 environ, et bien moins démesurés au-delà. Tout se joue encore dans la seule Forêt, avec ses trois boss. Le jeu sait déjà passer d'un lieu à l'autre, dans l'ordre puis au hasard, mais rien ne le montre avant l'arrivée du Cimetière.

---

## Vague 2 — version `0.7.2` — Le Cimetière

*Livrée le 20/12/2026.*

**Pourquoi cette vague.** La run savait avancer par boucles, mais elle ne changeait jamais de lieu : cinq actes dans la même forêt, devant les trois mêmes boss. Rien à l'écran ne disait non plus où l'on était. Cette vague ouvre le premier des lieux promis. Elle sert aussi de modèle : le chemin qu'elle trace est écrit, et les trois lieux suivants le reprendront.

**Ce qu'elle apporte au jeu.** L'acte 2 se joue désormais au Cimetière, dans une abbaye en ruine, la nuit. Son nom s'annonce en grand à l'ouverture de l'acte, puis reste dans le titre de la carte, comme celui de tous les lieux. On y croise trois créatures nouvelles, la Main rampante, l'Âme errante et le Crâne mordeur, et les morts-vivants qui ont quitté la Forêt. Trois boss l'attendent, chacun avec une règle qui change la façon de jouer son tour. Le Fossoyeur enterre une carte de la main si on ne la joue pas à temps, et il faut le frapper fort pour la reprendre. Le Sonneur de glas compte les cartes jouées, et sa cloche frappe en plein dans le tour du joueur. Le Roi exhumé tombe en trois os : tous brisés à temps, il est vaincu ; sinon il se relève, privé de ceux qu'on a brisés. La Forêt change de décor, une pinède au matin. Les actes 3 à 5 s'y jouent encore, en attendant le Donjon, les Enfers et les Abysses. La force des trois boss est calculée, pas encore éprouvée en vraie partie : elle pourra bouger. Enfin, le Feu et le Poison du joueur agissent désormais avant la marque du Cavalier de la mort : s'ils achèvent le dernier ennemi, la marque ne frappe pas.

---

## Vague 3 — version `0.7.3` — Le Donjon

*Livrée le 22/12/2026.*

**Pourquoi cette vague.** Après le Cimetière, l'acte 3 ramenait le joueur dans la Forêt. Il lui fallait son propre lieu. Deux choses gênaient aussi dans tous les combats. Les ennemis regardaient tous dans la direction de leur dessin, parfois dos au héros. Et le Feu ou le Poison du héros le frappait au début de son tour, quand son Armure venait de tomber : se protéger n'y changeait rien.

**Ce qu'elle apporte au jeu.** L'acte 3 se joue désormais au Donjon, dans une immense salle de piliers fendue par le feu, qui s'ouvre au fond sur les profondeurs. On y croise quatre créatures nouvelles. Le Coffre mimique prend son élan avant de mordre, le Forçat devient plus fort à chaque colère, l'Archer vise avant de tirer, et le Geôlier fait sortir des Forçats. Ce dernier ne se montre qu'à la deuxième boucle. Trois boss gardent la sortie. La Bête en cage est un homme qui devient loup-garou : tant que sa cage est fermée, rien ne la blesse, et elle finit par la briser. Le Hobgobelin pillard vole de l'or, frappe plus fort à mesure que son sac se remplit, puis le lance à la figure du héros ; une partie de l'or revient. Le Gardien du gouffre brûle qui le frappe, de plus en plus fort à mesure que sa porte s'ouvre. Dans tous les lieux, les ennemis des côtés se tournent vers le héros. Le Feu et le Poison du héros le frappent maintenant à la fin du tour ennemi, et l'Armure qui lui reste l'en protège. Les actes 4 et 5 se jouent encore en Forêt, en attendant les Enfers et les Abysses. La force des trois boss est calculée, pas encore éprouvée en vraie partie, et plusieurs choix d'écran attendent l'avis du propriétaire : l'un et l'autre pourront bouger.

---

## Vague 4 — version `0.7.4` — Les Enfers

*Livrée le 23/12/2026.*

**Pourquoi cette vague.** Le Donjon s'ouvrait sur les profondeurs, mais l'acte 4 ramenait encore le joueur dans la Forêt. Il fallait descendre. C'était aussi l'occasion de boss qui posent une vraie question à chaque tour, au lieu de seulement frapper plus fort : laquelle abattre d'abord, que s'interdire, que vendre.

**Ce qu'elle apporte au jeu.** L'acte 4 se joue désormais aux Enfers, sous un soleil noir. On y croise six créatures nouvelles. Le Diablotin excite le plus fort de ses compagnons, le Damné affaiblit parfois qui le touche, le Chien des enfers mord et enflamme. Le Fondeur fait fondre l'Armure avant de frapper, le Tourmenteur fouette puis laisse le héros vulnérable, et la lance de l'Ange déchu traverse toute protection. Trois boss les commandent. Le Cerbère est une seule bête à trois têtes : l'une mord, l'autre protège, la troisième excite les deux premières. On choisit laquelle trancher, et chaque tête coupée enrage celles qui restent. Le Juge des damnés interdit à chaque tour les Attaques ou les Compétences. On peut désobéir, mais il compte les fautes sur une balance et les fait payer ; à qui n'en commet aucune, il offre une ouverture. Le Marchand d'âmes tend des Contrats. Signer donne tout de suite de la force, du mana ou de la vie, contre des PV perdus à chaque fin de tour, que l'Armure n'arrête pas. Refuser laisse le Marchand prendre l'avantage pour lui. L'acte 5 se joue encore en Forêt, en attendant les Abysses. Les trois boss ont été battus aux essais, par un joueur automatique et sans relique ; leur force pourra encore bouger, comme plusieurs choix d'écran qui attendent l'avis du propriétaire.

---

## Vague 5 — version `0.7.5` — Les Abysses

*Livrée le 26/12/2026.*

**Pourquoi cette vague.** L'acte 5, le plus dur de la boucle, se jouait encore dans la Forêt du début. Il manquait le dernier des cinq lieux. Il fallait aussi que ses boss ne ressemblent pas aux autres : après ceux qui interdisent ou qui vendent, en voici trois qui se servent de ce que joue le héros.

**Ce qu'elle apporte au jeu.** L'acte 5 se joue désormais aux Abysses, sous un œil immense qui regarde autour de lui et cligne. On y croise huit créatures nouvelles : la Méduse luisante, l'Étoile tombée, l'Œil errant, le Tentacule, la Stèle éveillée, le Cultiste, la Murène d'étoiles et la Roue d'yeux. Trois boss les commandent. Le Reflet a l'allure du héros : il retient ses dernières cartes et les lui renvoie, un coup pour une attaque, de l'Armure pour une défense. La dernière carte jouée compte donc autant que la première. La Tentatrice vole une carte et la joue contre le héros. Elle le séduit aussi, de plus en plus : une attaque peut alors être refusée, ou se retourner contre lui. Le Passeur rame vers l'autre rive ; s'il l'atteint, il frappe très fort. Finir son tour avec un mana le retient, car il le prend pour son obole. Une boucle traverse maintenant cinq lieux différents, et la Forêt ne remplace plus personne. À partir de l'acte 6, les lieux reviennent dans le désordre, jamais deux fois de suite le même. Dans tous les combats, la réserve de mana s'annonce au-dessus de l'orbe, où elle n'est plus coupée par le bas de l'écran. Les trois boss ont été battus aux essais par un joueur automatique ; le Reflet et le Passeur y ont paru plus doux que les autres, et leur force attend l'avis du propriétaire. La run n'a toujours pas de fin : c'est la vague suivante.

---

## Vague 6 — version `0.7.6` — La finale

*Livrée le 28/12/2026.*

**Pourquoi cette vague.** Une run traversait cinq lieux, puis recommençait, sans jamais finir autrement que par la mort du héros. Il manquait une raison d'aller au bout, et un dernier adversaire. Les cinq lieux étant tous ouverts, la run pouvait enfin recevoir sa fin.

**Ce qu'elle apporte au jeu.** Quand le boss du cinquième lieu tombe, le décor s'ouvre en deux. À gauche, le premier lieu de la boucle suivante, plus dure ; à droite, le Vide, d'où l'on ne revient pas. Chaque côté annonce ce qu'on y gagne et ce qu'on y risque, et le choix est définitif. Le Vide est un lieu de pierre où se dressent les statues des lieux traversés, dans l'ordre du voyage. Cinq créatures y rôdent : la Ronce, la Pleureuse, le Heaume vide, le Cornu et le Noyé. Au bout attend le Premier Héros. Il parle, et ce qu'il dit change selon les combats déjà livrés contre lui. Deux ennemis l'accompagnent dès le début, et il frappe dès le premier tour. Tant qu'un autre ennemi est debout, il est Protégé ; à chaque cinquième de sa vie perdu, il reste Étourdi un tour et appelle deux ennemis des lieux visités. Il se joue aussi du temps : avec Déjà-vu, la main du tour revient au suivant ; avec Encore, il frappe deux fois. Le vaincre gagne la run, pour la première fois, et ouvre le livre des scores. Un nouveau réglage, « Flashs », réduit ou désactive les éclats de lumière. Enfin, tomber en même temps que le dernier ennemi ne donne plus de récompense, sauf face au boss final, où c'est une victoire. La force du boss vient d'un joueur automatique et attend l'avis du propriétaire, comme plusieurs choix d'écran. Les runs gagnées ne laissent pas encore de trace : le héros vainqueur et l'historique viennent avec les vagues suivantes.

---

## Vague 7 — version `0.7.7` — Le héros vainqueur

*Livrée le 30/12/2026.*

**Pourquoi cette vague.** On pouvait enfin gagner une run, mais la victoire ne laissait rien derrière elle : à la partie suivante, le même Premier Héros attendait au bout du Vide, comme s'il n'était jamais tombé. Son histoire disait pourtant autre chose. Il avait été un héros, lui aussi, et quelqu'un l'avait laissé là.

**Ce qu'elle apporte au jeu.** Le héros qui bat le boss final prend sa place. À la partie suivante, c'est lui qui attend : le Paladin oublié, la Mage oubliée ou le Berserker oublié. Sa tête, ternie et tenue par les fils, se voit déjà au sommet de la carte du Vide. À genoux, le visage caché, il reproche au joueur de l'avoir abandonné ; ses mots changent s'il a déjà gagné contre lui, ou si le joueur s'est enfui. Puis les fils l'arrachent du sol, et il devient la même créature divine que le Premier Héros. Le combat garde ses règles, mais il n'attaque qu'avec une signature de sa classe. Chaque nouvelle victoire désigne un nouvel adversaire, qui ne se souvient de rien, même s'il est de la même classe. Une partie déjà commencée garde le Premier Héros jusqu'à sa fin. Après le livre des scores, deux scènes montrent ce que la victoire a coûté : les fils prennent le héros qui vient de gagner, puis une page déchirée annonce qui attendra au bout de la prochaine boucle. Le jeu pèse une dizaine de mégaoctets de plus. Dix choix faits en chemin attendent l'avis du propriétaire. La dernière vague gardera la trace des runs terminées.
