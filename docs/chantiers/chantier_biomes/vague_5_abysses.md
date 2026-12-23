# Vague 5 — `0.7.5` — les Abysses

> Fiche de vague du [chantier des biomes](README.md). Les décisions M et les choix A sont ceux du [cadrage](../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), §3 et §4. Écrite le 18/12/2026 ; **à compléter quand la répartition des créatures et les trois boss seront cadrés**. La marche à suivre pour un biome est au [README](README.md), §6.4, écrite à l'entrée du [Cimetière](vague_2_cimetiere.md).

**Poids** : à fixer au triage, selon les boss et les mécanismes des créatures nouvelles.

## Ce qu'elle livre

- **Les Abysses, à la cinquième place de la boucle** (M1), la dernière avant le choix de la vague 6 : leur dossier, leur nom, leur décor de combat.
- **Leurs créatures** (M20), presque toutes nouvelles, et **leurs trois boss** (M5).
- **La boucle complète** : cinq biomes pour cinq places. La Forêt ne remplace plus personne (A9), et la règle de non-répétition (M21) se tient enfin à l'écran.

## Prérequis — avant l'ouverture

1. ✅ **La vague 4 close**, le 23/12.
2. **Ce que sont les Abysses** : le cadrage les nomme sans les décrire. Un fond marin, un gouffre, un lieu hors du monde ? La réponse du propriétaire commande le décor et toutes les créatures. **À poser en premier, sur maquette**, en distinguant les Abysses du Vide (M6), qui les suit dans une run gagnée.
3. **La répartition des créatures décidée** par le propriétaire (O7).
4. **Le cadrage de chacun de ses trois boss** (M5), valeurs calculées sur les formules de la vague 1.
5. **Tous les sprites** : les créatures nouvelles, les trois boss et leurs petits, les ombres, une tête par boss.
6. **Le décor de combat, à produire** : une arène, selon [`workflow_decor.md`](../../../art_src/docs/workflow_decor.md), validée par le propriétaire avant les sprites.

| Art des Abysses | État |
|:---|:---|
| Le thème | à décider (prérequis 2) |
| Décor | à faire |
| Créatures nouvelles | liste à écrire au cadrage (prérequis 3) |
| Boss 1, 2 et 3 | à cadrer |

## Les questions que la vague tranche

**O7, pour les Abysses**, avant l'ouverture : c'est aussi **la fin de la répartition**. Après cette vague, chaque ennemi a ses biomes définitifs, et la Forêt ne garde que les siens.

- **Les tiers dont ce biome a besoin.** Niveau 3, comme les Enfers : 75 % de tier 2 et 25 % de tier 3 en combat, tiers 3 et 4 à l'élite.
- **Aucun ennemi existant n'y va de soi.** C'est le biome qui demande le plus de créatures nouvelles ; au moins une ou deux par tier, du tier 2 au tier 4, pour que la première visite soit peuplée des siennes.

## Le fichier de lot doit fixer

1. **La répartition définitive** des 34 ennemis d'origine entre les cinq biomes, en donnée.
2. **Les créatures nouvelles** : valeurs, intentions, mécanismes, textes en français et en anglais.
3. **Les trois boss**, d'après leurs cadrages, et leurs mécanismes neufs.
4. **Le sort du repli sur la Forêt** (A9) : ne servant plus, il se retire, ou il reste comme garde-fou annoncé au chargement.
5. **La mesure de la boucle entière**, au journal de run, une fois les cinq biomes en jeu.

## Pièges

Ceux des vagues [2](vague_2_cimetiere.md), [3](vague_3_donjon.md) et [4](vague_4_enfers.md) valent ici. S'y ajoutent :

- **Le boss de l'acte 5 est aujourd'hui un boss comme les autres.** Il deviendra le dernier avant le portail : ses cadrages doivent savoir qu'ils précèdent le choix de la vague 6, sans le construire.
- **Les Abysses et le Vide peuvent se ressembler** : deux lieux sombres et étranges, qui se suivent. Leurs décors se jugent côte à côte.
- **Retirer le repli de la Forêt est une suppression d'ancien chemin** : à prouver par comparaison (P11, README §6.3).
- **Les boucles suivantes changent de visage** : avec cinq biomes, chaque ordre tiré est neuf. Le cas à vérifier est le passage d'une boucle à l'autre, où le premier lieu ne doit pas répéter le dernier.

## À arbitrer

Le thème, la répartition et les boss ont leur réponse avant l'ouverture. Toute autre question P naît du fichier de lot.

## Ne pas absorber

Ni le portail, ni le Vide, ni l'écran des scores ; aucune variante de biome (M4) ; l'Astral reste une idée (cadrage §5) ; aucun affixe.

## Tâches à risque

Les boss, selon leurs cadrages ; le retrait du repli, s'il est décidé.

## Pour `memory-bank-sync`

Un ADR par famille de mécanismes neufs ; les fiches du bestiaire et des boss ; **la ligne P-12 de la ROADMAP se clôt ici**, les cinq biomes livrés.

## Ce que le joueur voit

Cinq actes, cinq lieux, de la Forêt aux Abysses. Au-delà, ils reviennent dans un ordre chaque fois différent.
