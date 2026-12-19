# Suivi des vagues — Les biomes et la finale

**Chantier** : faire traverser à une run cinq lieux, chacun avec ses créatures et ses boss, et lui donner une fin — P-10, P-11 et P-12 dans `docs/ROADMAP.md`
**Versions** : de `0.7.1` à `0.7.7`
**Ouvert le** : 18/12/2026
**Avancement** : 1 vague livrée sur 7 — dernière : vague 1, le 19/12/2026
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
