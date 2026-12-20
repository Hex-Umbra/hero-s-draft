# Vague 3 — `0.7.3` — le Donjon

> Fiche de vague du [chantier des biomes](README.md). Les décisions M et les choix A sont ceux du [cadrage](../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), §3 et §4. Écrite le 18/12/2026 ; **à compléter quand la répartition des créatures et les trois boss seront cadrés**. La marche à suivre pour un biome est au [README](README.md), §6.4, écrite à l'entrée du [Cimetière](vague_2_cimetiere.md) : relis sa fiche et son fichier de lot avant d'écrire celui-ci.

**Poids** : à fixer au triage, selon les boss.

## Ce qu'elle livre

- **Le Donjon, à la troisième place de la boucle** (M1) : son dossier, son nom, son décor de combat.
- **Ses créatures** (M20) et **ses trois boss** (M5).

## Prérequis — avant l'ouverture

1. **La vague 2 close.**
2. **La répartition des créatures décidée** par le propriétaire (O7), avec ce que la Forêt et le Cimetière gardent.
3. **Le cadrage de chacun de ses trois boss** (M5), valeurs calculées sur les formules de la vague 1.
4. **Tous les sprites** : les créatures nouvelles, les trois boss et leurs petits, les ombres, une tête par boss.
5. **Le décor de combat** : ✅ [l'arène du donjon](../../../art_src/decors/dungeon/arene/dungeon_arene_brief.md), validée le 28/11 ; c'est elle qui va en jeu, et elle reste à exporter dans `assets/`.

| Art du Donjon | État |
|:---|:---|
| Décor | ✅ validé, à exporter |
| Créatures nouvelles | liste à écrire au cadrage (prérequis 2) |
| Boss 1, 2 et 3 | à cadrer |

## Les questions que la vague tranche

**O7, pour le Donjon**, avant l'ouverture.

- **Les tiers dont ce biome a besoin.** Même niveau que le Cimetière, 2 : des tiers 1 et 2 en combat, 2 et 3 à l'élite. À l'acte 3, un combat peut compter deux ennemis avec les règles d'aujourd'hui (O4, vague 1) : les créatures se jugent donc aussi par paires.
- **Une piste de l'agent, non décidée**, d'après les noms :

| Tier | Ennemis existants qui iraient au Donjon |
|:---:|:---|
| 1 | Kobold éclaireur, Rat, Gobelin |
| 2 | Rat alpha, Golem d'argile, Voleur des cryptes |
| 3 | Chevalier déchu, Gargouille animée, Orc Furieux |
| 4 | Chaman orc |
| 5 | Bourreau, Golem moine |

**Ce que la piste montre** : le Donjon peut s'ouvrir avec très peu de créatures nouvelles. Le Rat et le Voleur des cryptes y voisinent avec le Cimetière : A10 permet de les partager.

## Le fichier de lot doit fixer

1. **La répartition**, en donnée.
2. **Les créatures nouvelles**, s'il en faut : valeurs, intentions, textes en français et en anglais.
3. **Les trois boss**, d'après leurs cadrages, et leurs mécanismes neufs.
4. **Ce que la vague 2 a laissé ouvert** : lis son compte rendu.

## Pièges

Ceux de la [vague 2](vague_2_cimetiere.md) valent ici : un lieu n'entre pas sans ses boss, un dossier neuf se déclare, la Forêt s'appauvrit. S'y ajoutent :

- **Le décor est très sombre** : un sprite sombre (une gargouille, un chevalier noir) peut s'y perdre. Chaque sprite nouveau se valide **sur ce décor**, dans l'arc, avec `creature_arc.py --decor` ; et les ennemis déplacés, dessinés devant la Forêt, s'y vérifient aussi.
- **D'autres décors de donjon existent** sous `art_src/decors/` : celui de `dungeon/combat/`, un carrefour de galeries, et l'ancien `anciens_320x180/dungeon/`. Ne pas les confondre avec l'arène validée.
- **Les réglages de la paire** : à ce niveau, une créature faible seule peut être dure à deux. Les valeurs se calculent pour les deux cas.

## À arbitrer

La répartition et les boss ont leur réponse avant l'ouverture. Toute autre question P naît du fichier de lot.

## Ne pas absorber

Comme la vague 2 : aucun autre biome, aucune variante, aucun affixe, aucun réglage général de la difficulté.

## Tâches à risque

Les boss, selon leurs cadrages.

## Pour `memory-bank-sync`

Un ADR si un boss apporte un mécanisme ; les fiches du bestiaire et des boss ; l'état du Donjon au README du chantier, §5.

## Ce que le joueur voit

Après le Cimetière, une grande salle de pierre éclairée aux torches, ses gardiens et ses voleurs, et trois nouveaux boss.
