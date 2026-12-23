# Vague 4 — `0.7.4` — les Enfers

> Fiche de vague du [chantier des biomes](README.md). Les décisions M et les choix A sont ceux du [cadrage](../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), §3 et §4. Écrite le 18/12/2026 ; la répartition des créatures (M73, M74) et les trois boss (M75 à M80) sont décidés le 22/12. La marche à suivre pour un biome est au [README](README.md), §6.4, écrite à l'entrée du [Cimetière](vague_2_cimetiere.md).

**Poids** : à fixer au triage, selon les boss et les mécanismes des créatures nouvelles.

## Ce qu'elle livre

- **Les Enfers, à la quatrième place de la boucle** (M1), la première de niveau 3 : leur dossier, leur nom, leur décor de combat.
- **Leurs créatures** (M20), en bonne partie nouvelles, et **leurs trois boss** (M5).

## Prérequis — avant l'ouverture

1. ✅ **La vague 3 close**, le 22/12.
2. ✅ **La répartition des créatures décidée** par le propriétaire (O7) : M73 et M74, le 22/12.
3. ✅ **Le cadrage de ses trois boss** (M5) : M75 à M80, le 22/12, valeurs calculées sur les formules de la vague 1.
4. ✅ **Tous les sprites**, validés les 22 et 23/12 : les six créatures nouvelles, les trois boss, les trois têtes du Cerbère, les ombres, une tête de carte par boss.
5. ✅ **Le décor de combat** : [sous le soleil noir](../../../art_src/decors/hell/arene/hell_arene_soleil_noir_brief.md), dessiné par le code, validé par le propriétaire le 22/12. La vague l'exporte dans `assets/`.

| Art des Enfers | État |
|:---|:---|
| Décor | ✅ [sous le soleil noir](../../../art_src/decors/hell/arene/hell_arene_soleil_noir_brief.md), le 22/12 ([page](../../presentations/2026-12-22_decor_enfers/index.html)) |
| Créatures nouvelles | six (M74), une par une : ✅ le [Diablotin](../../../art_src/sprites/diablotin/tier_1/diablotin_brief.md) et le [Damné](../../../art_src/sprites/damne/tier_1/damne_brief.md) (tier 1), le [Chien des enfers](../../../art_src/sprites/chien_enfers/tier_2/chien_enfers_brief.md) et le [Fondeur](../../../art_src/sprites/fondeur/tier_2/fondeur_brief.md) (tier 2), le [Tourmenteur](../../../art_src/sprites/tourmenteur/tier_3/tourmenteur_brief.md) (tier 3) et l'[Ange déchu](../../../art_src/sprites/ange_dechu/tier_4/ange_dechu_brief.md) (tier 4), tous validés le 22/12 ; plutôt pâles, cendre ou fer que rouges, ils se lisent sur le décor ; à exporter par la vague |
| Les trois boss | ✅ le [Cerbère](../../../art_src/sprites/cerbere/boss/cerbere_brief.md), le [Juge des damnés](../../../art_src/sprites/juge_damnes/boss/juge_damnes_brief.md) et le [Marchand d'âmes](../../../art_src/sprites/marchand_ames/boss/marchand_ames_brief.md), validés le 23/12, à exporter par la vague, liste ci-dessous |

**Chaque sprite se valide sur ce décor** : `creature_arc.py … --decor ../decors/hell/arene/hell_arene_soleil_noir.png`. Les âmes du fond sont pâles : une créature pâle, comme le Damné, se vérifie aussi à la place du centre, devant elles.

### Les trois boss

Leurs règles : M76 (Cerbère), M77 (Juge des damnés), M78 (Marchand d'âmes) ; leurs valeurs de départ, M79. Tout se joue étape par étape sur la [maquette](../../presentations/2026-12-22_boss_enfers/index.html) ; calculs : [`valeurs_enfers.py`](../../presentations/2026-12-22_boss_enfers/valeurs_enfers.py).

**Les sprites à produire** (M80). Le propriétaire a décidé un corps par boss et ses pièces ; le découpage exact des images est le conseil de l'agent, à confirmer au `/workflow-creature` de chacun.

| Boss | Corps | Pièces à part | Ombres | Tête sur la carte |
|:---|:---|:---|:---|:---|
| ✅ **Cerbère** | un, sans ses têtes, les trois cous tranchés déjà dessinés dessous | trois têtes, une par rôle : la Mordeuse, la Hurleuse, la Veilleuse | le corps ; une par tête, qui part avec elle | une, la Veilleuse seule (décision du propriétaire du 23/12, à la place des trois ensemble) |
| ✅ **Juge des damnés** | un, son trône et son maillet compris | aucune : **la balance n'est plus dans le sprite** (décision du propriétaire du 23/12, à la place des trois images de M80) ; elle n'a rien de physique, le jeu la dessine autour du héros, en apparition violette, et elle penche avec les fautes (M81, [maquette](../../presentations/2026-12-23_balance_du_juge/index.html)) | le corps | une, sans le trône |
| ✅ **Marchand d'âmes** | un, le contrat et la plume dans ses mains compris | aucune : **le parchemin suspendu n'est plus un sprite** (décision du propriétaire du 23/12, à la place de l'image de M80) ; le jeu dessine un parchemin par sorte de Contrat signé, près de lui (M82, [maquette](../../presentations/2026-12-23_parchemins_du_marchand/index.html)) | le corps | une |

Soit **trois corps, trois têtes de Cerbère et trois têtes de carte**, tous livrés, plus les ombres. **La carte Contrat** est le parchemin lui-même (M83, [maquette](../../presentations/2026-12-23_carte_contrat/index.html)) : trois images sans texte, force, mana et sang, à exporter par la vague ; le jeu y écrit le nom, le gain et la dette, en français et en anglais. Elle n'attend pas la nouvelle face de carte (P-57). Les sceaux, la loi et les barres sont de l'interface, dessinés par le code.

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
3. **Les trois boss** (M75 à M80), et leurs mécanismes neufs, chacun une donnée que tout ennemi peut porter : des parties qui sont des cibles et qui agissent, la rage à la perte d'une partie, un soutien donné à toutes les autres ; un type de cartes interdit, les fautes et le coup qui en pèse, l'innocence ; une carte glissée dans la main, la dette par tour, le refus qui profite au boss. Restent à fixer : le nom des coups du Marchand, les textes anglais, et la durée du Vulnérable de « Innocent ! », qui doit couvrir deux tours entiers du héros.
4. **Le retour de la Forêt à ses vraies places** : après cette vague, elle ne tient plus que la première et la cinquième.

## Pièges

Ceux des vagues [2](vague_2_cimetiere.md) et [3](vague_3_donjon.md) valent ici. S'y ajoutent :

- **Un biome entier de Feu.** Plusieurs ennemis qui posent du Feu ensemble cumulent leurs charges sur le héros. Les rencontres se calculent à plusieurs, pas créature par créature. Trois créatures seulement en posent : le Slime, le Chien et l'Élémentaire. Le Fondeur retire l'Armure qui absorbe ce Feu (M60) : la paire Fondeur et Chien se calcule aussi.
- **Le Feu et le décor** : des créatures rouges et orange devant un fond rouge et orange se lisent mal. Le décor retenu y répond : le rouge est dans le ciel, le sol est une cendre éteinte, éclaircie sous les ennemis. Mesuré sur six créatures, l'écart de clarté va de 25 (Élémentaire de feu) à 62. Les créatures nouvelles se mesurent de même.
- **Le premier acte de niveau 3** : la marche entre l'acte 3 et l'acte 4 est une des plus hautes de la première boucle, par le tier et par la force à la fois. Le test du propriétaire la regarde en premier.

## À arbitrer

La répartition et les boss ont leur réponse avant l'ouverture. Toute autre question P naît du fichier de lot.

## Ne pas absorber

Comme la vague 2 : aucun autre biome, aucune variante, aucun affixe (Ardent compris, P-14), aucun réglage général de la difficulté.

## Tâches à risque

Les boss : le Cerbère d'abord, un ennemi à trois cibles (ciblage, mort, statuts, récompense), puis la carte Contrat du Marchand, qui entre dans la main sans entrer dans le deck ; les rencontres à plusieurs ennemis de Feu.

## Pour `memory-bank-sync`

Un ADR par famille de mécanismes neufs ; les fiches du bestiaire et des boss ; l'état des Enfers au README du chantier, §5.

## Ce que le joueur voit

À l'acte 4, le monde bascule : le décor, les créatures et la difficulté changent ensemble.
