# Vague 7 — `0.6.7` — la refonte de la difficulté

> Fiche de vague du [chantier du bestiaire](README.md). Les décisions citées sont celles du [cadrage](../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md), §1. Écrite le 23/11 (B64, B69) ; **complétée le 07/12**, quand le cadrage de la difficulté s'est clos (B199 à B215, §1.21), sur le [rapport des trois runs du journal](../../possible_upgrades/06-12-2026_rapport_journal_de_run_trois_runs_Opus5.md). Revérifie chaque chemin avant de t'y appuyer.

**Poids** : lourd — le moteur des rencontres se réécrit, la mise à l'échelle des ennemis change de source, le revenu d'XP et d'or aussi, et le champion d'élite demande une séquence à l'écran. L'orchestrateur le confirme à l'ouverture (README §6.1). Un fichier de lot, deux parties : **le moteur et le journal**, puis **le champion à l'écran**.

## Ce qu'elle livre

**La difficulté retravaillée dans son ensemble** (B64), par un moteur neuf. Elle vient après le tier 3 et avant les tiers 4 et 5, qui se construiront sur lui (B69).

### Partie 1 — le moteur et le journal

- **Le moteur en trois temps** (B200) : le nombre d'ennemis, puis un tier pour chacun, puis le partage du budget.
- **Le budget** ne dépend que de l'acte et du nœud — combat ×1, élite ×1,5, boss ×2 — ; le rapport de puissance et le niveau du héros en sortent, et le budget remplace les multiplicateurs de PV et de dégâts (B201).
- **Le nombre d'ennemis**, entre un minimum (le tiers du maximum, arrondi au-dessus) et un maximum (1, plus 1 par tranche de 100 du budget d'un combat normal) ; l'élite tire comme un combat normal ; le surplus va en réserve (B202).
- **La courbe de vie d'un tier**, en donnée : un seuil de budget (le budget d'un combat normal aux actes 6, 11, 16 et 21), un fondu d'entrée de 80 à 120 % du seuil, huit actes à plein poids, puis −10 % par acte jusqu'à un plancher (B203, qui remplace B60).
- **Le partage** : la part d'un ennemi suit son prix de base multiplié par le poids de son tier (1 / 1,25 / 1,5 au départ) ; ses PV et ses dégâts, sa part divisée par son prix de base (B204).
- **Le prix de base**, calculé une fois sur les stats de l'acte 1 au niveau 1 : PV / 4 + 5 × plus gros coup × (1 + critique), + 6 s'il porte un effet (B205, B58 gardé).
- **Le champion d'élite** : une part 2,5 fois plus grosse, le reste en escorte (B206).
- **Le boss jusqu'à `0.7.0`** : un seul ennemi, tout le budget du boss, la règle des tiers de l'élite ; les ennemis `boss_` à stats écrites à la main gardent leur chemin (B208).
- **Les deux familles d'effets** : ce qui se compte en PV suit la part de l'ennemi (dégâts, Armure, vol de vie, Poison et Brûlure par tour) ; ce qui compte des tours ou un seuil grandit en douceur (charges de Gel et de Foudre, durées de la Faiblesse et de la Vulnérabilité, Puissance), au départ +1 par tier ouvert depuis celui de l'ennemi. La famille de chaque effet est une donnée du [catalogue des mécanismes](catalogue_mecanismes.md) (B210).
- **L'XP et l'or d'un combat suivent son budget**, chaque ennemi en porte sa part (B211, qui remplace B130 pour le revenu) ; **la table d'XP** se recalcule pour environ deux niveaux par acte et se prolonge au-delà de l'acte 15 par une règle.
- **Le journal de run** : le critère du pic — le plus gros tour ennemi subi, avant l'Armure, sur les PV max ; combat 10 à 25 %, élite 20 à 40 %, boss 25 à 50 % (B212) ; l'usure en brut, les PV payés pour les cartes à part, le net pour information (B213) ; le bloc `classes`, vide, et la classe affichée (B214) ; le nombre de tours de l'élite et du boss réduit à une alerte (B209) ; les actes 1 et 2 assouplis par le bloc `acts` (B199).

### Partie 2 — le champion à l'écran

**La sélection du champion** (B207) : le combat s'ouvre sans champion ; la couronne et l'aura passent d'un ennemi à l'autre, ralentissent et s'arrêtent sur un seul ; il rejoint le milieu de l'arène et grandit un peu (environ ×1,15). Sa marque : la barre de PV cerclée d'or avec une couronne à sa gauche, et une aura dorée au sol. La durée de la sélection, la vitesse du déplacement et la taille finale se fixent dans la vague.

## Prérequis — avant l'ouverture

1. **Les tiers 1 à 3 livrés et joués** : fait (vague 6, et les trois runs du journal du 06/12).
2. **Le cadrage de la difficulté** : clos les 06 et 07/12 (B199 à B215).
3. **Un instrument de mesure** : abandonné (B215). Le calibrage se fait sur des tests réels, en jeu, avec le journal.

## Ce que l'audit du 23/11 a lu dans le code

À revérifier avant de s'y appuyer. C'est l'état que la vague remplace.

- **Le budget d'un combat** croît en ligne droite : `(40 + 10 × (niveau − 1) + 25 × (acte − 1))`, modulé par la puissance du héros et multiplié par 1,5 pour une élite, par 2 pour un boss.
- **Les PV et les dégâts d'un ennemi** croissent en puissance : ×1,35 et ×1,25 tous les deux actes, plus 6 % et 4 % par niveau. Le niveau d'un ennemi est celui du héros.
- **Le prix d'un ennemi** : `tier × 15 + PV / 4 + dégâts × 2 × (1 + critique)`, sur ses PV et ses dégâts mis à l'échelle. Le terme du tier, et le +6 d'un effet, ne suivent pas l'échelle. *Mesuré au cadrage* : le prix grandit plus vite que le budget, si bien qu'à l'acte 21 le moins cher des ennemis du tier 2 ne tient plus dans le budget d'un combat normal — les tiers 4 et 5 ne seraient presque jamais sortis.
- **Le nombre d'ennemis** : un de plus par acte en combat normal, un de plus tous les deux actes en élite, tous les cinq actes en boss ; le plateau en porte cinq, le reste attend en réserve.
- **Le tirage** est uniforme parmi les ennemis que le budget restant permet, et se rabat sur le moins cher.
- **Un boss** est un ennemi ordinaire à ×3 en PV et en dégâts.
- **Seuls les dégâts suivent l'échelle** (`EnemyInstance.effectiveEffect`) : tout autre effet se joue tel qu'il est écrit.
- **La table d'XP** (`assets/data/xp_curve.json`) a quinze entrées ; au-delà, la dernière se répète.
- La simulation du chantier précédent est gelée (ADR-108) et s'arrête à l'acte 15 : aucune vague ne la relance.

## Fichiers, porte d'entrée

La porte d'entrée est celle de l'orchestration §3.1, sur la vague 6 ; la branche, `feat/v0.6.7-difficulte` ; `spec/vague_7_difficulte_lourd_spec.md` pour le fichier de lot (README §6.3).

- **Le moteur** : `lib/game/systems/encounter_system.dart` (le budget, le nombre, les tiers, le partage) ; `lib/game/controllers/combat_controller.dart` (`scaledEnemy`) ; `lib/models/enemy_instance.dart` (`effectiveEffect`, les deux familles) ; `lib/models/data/enemy_data.dart` (le prix de base ; `xp` et `gold`, que B211 remplace) ; `lib/game/controllers/reward_controller.dart` (le revenu).
- **Les données** : `assets/data/xp_curve.json` ; la courbe de vie des tiers et les poids de tier, en donnée ; la famille de chaque effet ; les champs `xp` et `gold` des fichiers d'ennemis.
- **Le journal** : `tool/run_journal/difficulty_targets.json` et son [README](../../../tool/run_journal/README.md) ; `lib/models/journal/` ; `lib/game/systems/journal/act_report_rules.dart` ; `lib/ui/widgets/debug/tabs/debug_journal_tab.dart`.
- **Le champion** : `lib/game/components/entities/` (`enemy_card.dart`, `combat_health_bar.dart`) et la mise en place du plateau.

## Tâches à risque

- **La bascule du moteur** : tout ennemi passe par le nouveau partage ; un test de calcul par temps du moteur (nombre, tiers, partage) et un par famille d'effets (ADR-113, D77).
- **La sélection et l'ouverture du combat** : la séquence ne doit ni bloquer la boucle de jeu, ni laisser le joueur agir avant que le champion soit choisi, ni décaler l'intention annoncée.

## Ne pas absorber

Aucun ennemi neuf, aucun mécanisme du catalogue : les tiers 4 et 5 ont leurs vagues, qui suivent celle-ci. Aucun affixe de champion (P-14) ; aucun vrai boss (vague 10) ; aucun simulateur (B215).

## Ce que le joueur voit

Des combats dont le nombre d'ennemis varie, un bestiaire qui se renouvelle au fil des actes — les anciens ennemis deviennent rares —, des combats normaux plus raisonnables en fin de run, et des élites menées par un champion couronné, choisi sous ses yeux, qui rejoint le milieu de l'arène.
