# Suivi des vagues — Les biomes et la finale

**Chantier** : faire traverser à une run cinq lieux, chacun avec ses créatures et ses boss, et lui donner une fin — P-10, P-11 et P-12 dans `docs/ROADMAP.md`
**Versions** : de `0.7.1` à `0.7.7`
**Ouvert le** : 18/12/2026
**Avancement** : 2 vagues livrées sur 7 — dernière : vague 2, le 20/12/2026
**Ce qui fait foi techniquement** : le [chantier des biomes](../chantiers/chantier_biomes/README.md) tient le journal de chaque vague ; les décisions de conception sont dans le [cadrage](../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), §3 et §4
**Modèle** : [`_modele_suivi.md`](_modele_suivi.md)

---

## Le chantier en quelques lignes

Aujourd'hui, une run se joue dans une seule forêt, devant les trois mêmes boss, acte après acte. Et elle n'a qu'une fin possible : la mort du héros. Aussi loin qu'on aille, on ne gagne jamais.

Le chantier donne à la run une forme. Elle traverse cinq lieux, la Forêt, le Cimetière, le Donjon, les Enfers et les Abysses, chacun avec son décor, ses créatures et ses trois boss. Au bout du cinquième, le joueur choisit : repartir pour une boucle plus dure, où les lieux reviennent dans le désordre, ou entrer dans un portail vers le Vide et son dernier adversaire. Le vaincre termine la run sur un score.

Il avance en sept vagues. La première refait la difficulté, encore dans la seule forêt ; les quatre suivantes ouvrent les lieux un par un ; la sixième apporte le portail et la fin ; la dernière garde la trace des runs terminées.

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
