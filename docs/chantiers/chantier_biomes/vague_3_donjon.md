# Vague 3 — `0.7.3` — le Donjon

> Fiche de vague du [chantier des biomes](README.md). Les décisions M et les choix A sont ceux du [cadrage](../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), §3 et §4. Écrite le 18/12/2026 ; la répartition des créatures est décidée le 21/12 (M52 à M54) ; **à compléter quand les trois boss seront cadrés**. La marche à suivre pour un biome est au [README](README.md), §6.4, écrite à l'entrée du [Cimetière](vague_2_cimetiere.md) : relis sa fiche et son fichier de lot avant d'écrire celui-ci.

**Poids** : à fixer au triage, selon les boss.

## Ce qu'elle livre

- **Le Donjon, à la troisième place de la boucle** (M1) : son dossier, son nom, son décor de combat.
- **Ses créatures** (M20) et **ses trois boss** (M5).

## Prérequis — avant l'ouverture

1. **La vague 2 close.**
2. ✅ **La répartition des créatures décidée** par le propriétaire (O7) : M52 à M54, le 21/12, sur la [page de la répartition](../../presentations/2026-12-21_donjon_repartition/index.html).
3. **Le cadrage de chacun de ses trois boss** (M5), valeurs calculées sur les formules de la vague 1.
4. **Tous les sprites** : les quatre créatures nouvelles (M53), les trois boss et leurs petits, les ombres, une tête par boss.
5. **Le décor de combat** : ✅ [l'arène du donjon](../../../art_src/decors/dungeon/arene/dungeon_arene_brief.md), validée le 28/11 ; c'est elle qui va en jeu, et elle reste à exporter dans `assets/`.

| Art du Donjon | État |
|:---|:---|
| Décor | ✅ validé, à exporter |
| Créatures nouvelles | quatre (M53), à dessiner : le Coffre mimique, le Forçat, l'Arbalétrier, le Geôlier |
| Boss 1, 2 et 3 | à cadrer |

## Les questions que la vague tranche

**O7, pour le Donjon : tranchée le 21/12** (M52 à M54).

- **Les tiers dont ce biome a besoin.** Même niveau que le Cimetière, 2 : des tiers 1 et 2 en combat, 2 et 3 à l'élite. À l'acte 3, un combat peut compter deux ennemis avec les règles d'aujourd'hui (O4, vague 1) : les créatures se jugent donc aussi par paires.

| Tier | Au Donjon seul | Partagées (A10) | Nouvelles (M53) |
|:---:|:---|:---|:---|
| 1 | Kobold éclaireur | Gobelin (Forêt) | Coffre mimique, Forçat |
| 2 | — | Golem d'argile (Forêt) ; Voleur des cryptes (Forêt, Cimetière) | Arbalétrier |
| 3 | Chevalier déchu, Orc Furieux | Gargouille animée (Forêt, Cimetière) | — |
| 4 | Chaman orc | — | Geôlier, qui invoque des Forçats |
| 5 | — | Bourreau, Golem moine (Forêt) | — |

**14 créatures, 4, 3, 3, 2 et 2 du tier 1 au tier 5** (M54). La Forêt en garde 21 : 7, 5, 3, 3 et 3 (M39). Ni le Rat ni le Rat alpha. À l'acte 3, sur 30 000 tirages, la créature la plus fréquente fait 19 % des combats et 25 % des élites ; 36 % des combats et 58 % des élites opposent des créatures déjà vues aux actes 1 et 2.

## Le fichier de lot doit fixer

1. **La répartition** (M52), en donnée : les `locations` de dix ennemis existants.
2. **Les quatre créatures nouvelles** (M53) : valeurs, intentions, textes en français et en anglais ; pour le Geôlier, combien de Forçats il invoque, ce qui fixe les places qu'il compte à la composition.
3. **Les trois boss**, d'après leurs cadrages, et leurs mécanismes neufs.
4. **Ce que la vague 2 a laissé ouvert** : lis son compte rendu.

## Pièges

Ceux de la [vague 2](vague_2_cimetiere.md) valent ici : un lieu n'entre pas sans ses boss, un dossier neuf se déclare, la Forêt s'appauvrit. S'y ajoutent :

- **Le décor est très sombre** : un sprite sombre (une gargouille, un chevalier noir) peut s'y perdre. Chaque sprite nouveau se valide **sur ce décor**, dans l'arc, avec `creature_arc.py --decor` ; et les ennemis déplacés, dessinés devant la Forêt, s'y vérifient aussi. Contrôlés le 21/12 : tous se lisent ; le Voleur, le Chevalier déchu et la Gargouille, les plus sombres, se jugent en jeu (M52).
- **D'autres décors de donjon existent** sous `art_src/decors/` : celui de `dungeon/combat/`, un carrefour de galeries, et l'ancien `anciens_320x180/dungeon/`. Ne pas les confondre avec l'arène validée.
- **Les réglages de la paire** : à ce niveau, une créature faible seule peut être dure à deux. Les valeurs se calculent pour les deux cas. À surveiller à l'acte 3 : deux Golems d'argile ou deux Arbalétriers (deux marques) à l'élite, deux Gobelins au combat.
- **Le Geôlier invoque le Forçat**, créature ordinaire du Donjon, comme le Rat alpha ses rats : l'invocateur et son invoqué vivent dans le même lieu.

## À arbitrer

La répartition et les boss ont leur réponse avant l'ouverture. Toute autre question P naît du fichier de lot.

## Ne pas absorber

Comme la vague 2 : aucun autre biome, aucune variante, aucun affixe, aucun réglage général de la difficulté.

## Tâches à risque

Les boss, selon leurs cadrages.

## Pour `memory-bank-sync`

Un ADR si un boss apporte un mécanisme ; les fiches du bestiaire et des boss ; l'état du Donjon au README du chantier, §5.

## Ce que le joueur voit

Après le Cimetière, une grande salle de pierre éclairée aux torches, ses gardiens, ses voleurs et ses prisonniers, et trois nouveaux boss.
