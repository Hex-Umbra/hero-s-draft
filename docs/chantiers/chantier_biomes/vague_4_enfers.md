# Vague 4 — `0.7.4` — les Enfers

> Fiche de vague du [chantier des biomes](README.md). Les décisions M et les choix A sont ceux du [cadrage](../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), §3 et §4. Écrite le 18/12/2026 ; la répartition des créatures est décidée le 22/12 (M73, M74) ; **à compléter quand les trois boss seront cadrés**. La marche à suivre pour un biome est au [README](README.md), §6.4, écrite à l'entrée du [Cimetière](vague_2_cimetiere.md).

**Poids** : à fixer au triage, selon les boss et les mécanismes des créatures nouvelles.

## Ce qu'elle livre

- **Les Enfers, à la quatrième place de la boucle** (M1), la première de niveau 3 : leur dossier, leur nom, leur décor de combat.
- **Leurs créatures** (M20), en bonne partie nouvelles, et **leurs trois boss** (M5).

## Prérequis — avant l'ouverture

1. ✅ **La vague 3 close**, le 22/12.
2. ✅ **La répartition des créatures décidée** par le propriétaire (O7) : M73 et M74, le 22/12.
3. **Le cadrage de chacun de ses trois boss** (M5), valeurs calculées sur les formules de la vague 1.
4. **Tous les sprites** : les créatures nouvelles, les trois boss et leurs petits, les ombres, une tête par boss.
5. **Le décor de combat, à produire** : une arène, selon [`workflow_decor.md`](../../../art_src/docs/workflow_decor.md), validée par le propriétaire.

| Art des Enfers | État |
|:---|:---|
| Décor | à faire |
| Créatures nouvelles | six (M74), à faire : Diablotin et Damné (tier 1), Chien des enfers et Fondeur (tier 2), Tourmenteur (tier 3), Ange déchu (tier 4) ; conseil de l'agent : plutôt pâles, cendre ou fer que rouges, pour se lire sur le décor |
| Boss 1, 2 et 3 | à cadrer |

**Le décor se fait avant les sprites** : chacun se valide sur le fond de son lieu.

## Les questions que la vague tranche

**O7, pour les Enfers : tranchée le 22/12** (M73, M74), sur la [page de la répartition](../../presentations/2026-12-22_enfers_repartition/index.html).

- **Les tiers dont ce biome a besoin.** À sa place de la première boucle (niveau 3), les combats tirent 75 % de tier 2 et 25 % de tier 3, et l'élite les tiers 3 et 4.
- **Ce que le tirage fait du tier 1.** Le plancher de l'acte 4 est le tier 2 (M25) : une créature de tier 1 y est promue et se tire avec le tier 2. Un combat ordinaire y compte toujours deux ennemis.

| Tier | Partagées (M73) | Nouvelles, aux Enfers seuls (M74) |
|:---:|:---|:---|
| 1 | Slime de braise (Forêt) | Diablotin, Damné |
| 2 | — | Chien des enfers, Fondeur |
| 3 | Ogre bourrin (Forêt) ; Chevalier déchu (Donjon) | Tourmenteur |
| 4 | Élémentaire de feu (Forêt) | Ange déchu |
| 5 | Démon enchaîné (Forêt) ; Bourreau (Forêt, Donjon) | — |

**12 créatures, 3, 2, 3, 2 et 2 du tier 1 au tier 5.** Aucun lieu n'en perd. À l'acte 4, la plus fréquente fait 15 % des ennemis ordinaires et 25 % de ceux de l'élite ; 23 % et 25 % peuvent avoir été vues aux actes 1 à 3. Calculs : [`tirages_enfers.py`](../../presentations/2026-12-22_enfers_repartition/tirages_enfers.py).

## Le fichier de lot doit fixer

1. **La répartition** (M73), en donnée : les `locations` de six ennemis existants.
2. **Les créatures nouvelles** (M74) : valeurs, intentions, mécanismes, textes en français et en anglais.
3. **Les trois boss**, d'après leurs cadrages, et leurs mécanismes neufs.
4. **Le retour de la Forêt à ses vraies places** : après cette vague, elle ne tient plus que la première et la cinquième.

## Pièges

Ceux des vagues [2](vague_2_cimetiere.md) et [3](vague_3_donjon.md) valent ici. S'y ajoutent :

- **Un biome entier de Feu.** Plusieurs ennemis qui posent du Feu ensemble cumulent leurs charges sur le héros. Les rencontres se calculent à plusieurs, pas créature par créature. Trois créatures seulement en posent : le Slime, le Chien et l'Élémentaire. Le Fondeur retire l'Armure qui absorbe ce Feu (M60) : la paire Fondeur et Chien se calcule aussi.
- **Le Feu et le décor** : des créatures rouges et orange devant un fond rouge et orange se lisent mal. Le plan du décor garde des valeurs sombres derrière l'arc. Le décor du Donjon, juste avant, a déjà des failles en feu et de la lave : celui des Enfers doit s'en distinguer.
- **Le premier acte de niveau 3** : la marche entre l'acte 3 et l'acte 4 est une des plus hautes de la première boucle, par le tier et par la force à la fois. Le test du propriétaire la regarde en premier.

## À arbitrer

La répartition et les boss ont leur réponse avant l'ouverture. Toute autre question P naît du fichier de lot.

## Ne pas absorber

Comme la vague 2 : aucun autre biome, aucune variante, aucun affixe (Ardent compris, P-14), aucun réglage général de la difficulté.

## Tâches à risque

Les boss, selon leurs cadrages ; les rencontres à plusieurs ennemis de Feu.

## Pour `memory-bank-sync`

Un ADR par famille de mécanismes neufs ; les fiches du bestiaire et des boss ; l'état des Enfers au README du chantier, §5.

## Ce que le joueur voit

À l'acte 4, le monde bascule : le décor, les créatures et la difficulté changent ensemble.
