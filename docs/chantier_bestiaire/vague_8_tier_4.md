# Vague 8 — `0.6.8` — le tier 4

> Fiche de vague du [chantier du bestiaire](README.md). Les décisions citées sont celles du [cadrage](../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md), §1. Écrite le 22/11 ; placée le 23/11 après la refonte de la difficulté (B69) : **le tier 4 se construit sur la formule que la vague 7 a refaite** (B229 à B235). **Mise à jour le 11/12**, sur le code de `main`, après la vague 7.

**Poids** : lourd — S1, S2, S5, S7, relevés le 11/12 ; l'orchestrateur le confirme à l'ouverture (README §6.1). Un fichier de lot, deux parties (les mécanismes, puis les ennemis).

## Ce qu'elle livre

- **L'ouverture du tier 4** ([catalogue](catalogue_mecanismes.md), #17), **déjà écrite en donnée par la vague 7** (relevé le 10/12) : `openingActs`, dans `assets/data/encounters.json`, l'ouvre à l'acte 16 (B60), et le tirage saute un tier sans ennemi. Il reste à livrer les ennemis : le tier 4 pèse alors 18 % des tirages d'un combat à l'acte 16, 32 % à l'acte 17, et l'élite le voit dès l'acte 13 (B231).
- **La marque du tier 4** : l'écusson et les gemmes de son cadre, dessiné le 24/11 (B81), passent sur la barre de PV (B102) ; elle est déjà dans le jeu (`assets/data/tier_marks/tier_4.png`). Le cadre lui-même ne s'affiche plus (B101).
- **Le soutien** : le Chaman soigne ou renforce un autre ennemi. **Viser un allié** (#13) se construit ici, avec lui, son premier ennemi (B46, B68) : qui il vise (B239), comment le joueur le lit (B240), ce que donne le renfort (B241).
- **Deux effets animés, et leurs ancres en donnée** (B245) : la lueur du soutien et la flamme du col. **Leurs maquettes ne sont pas à faire par la vague** : le propriétaire les valide dans une session à part, depuis le 11/12. Le fichier de lot prévoit les ancres et la place des deux effets ; leur aspect validé s'y ajoute quand le propriétaire le donne.
- **Les ennemis de tier 4**, proposés le 27/07 et **confirmés le 11/12** (B237), leurs familles avec eux (B238) ; leurs valeurs sont en B243, leurs lignes complètes au [catalogue des ennemis](catalogue_ennemis.md), §5. La liste en compte six depuis l'ajout de l'Élémentaire de foudre par le propriétaire (07/12), quand le tier 1 en a neuf et les tiers 2 et 3 sept :

| Ennemi | Mécanisme | Source |
|:---|:---|:---|
| Élémentaire de feu | pose du Feu à chaque coup | 27/07 |
| Élémentaire de givre | pose du Gel à chaque coup | 27/07 |
| Élémentaire de foudre | pose de la Foudre à chaque coup | le propriétaire, 07/12 |
| Chevalier spectral | une attaque qui perce toujours l'armure | 27/07 |
| Chaman orc | soigne ou renforce les autres ennemis : le premier soutien | 27/07 |
| Docteur de la peste | un coup qui pose à la fois Vulnérable et Faiblesse | le propriétaire, 07/12, à la place de l'Aberration difforme (27/07) |

## Prérequis — avant l'ouverture

**Tous remplis le 11/12.**

1. **La liste des ennemis**, confirmée, réduite ou complétée par le propriétaire — **fait le 11/12** : les six (B237) et leurs familles (B238).
2. **Les sprites, tous livrés** (B51, B65) : les lignes du tier 4 du [catalogue des ennemis](catalogue_ennemis.md) à ✅ — **fait le 10/12** : les six, sous `art_src/sprites/` (PR #82), validés le 07/12. L'écusson et les gemmes du tier 4 sont dans `art_src/cadres/tier_4.aseprite` (B81, B102).
3. **Les réponses du propriétaire** (classe P), sur maquettes quand elles se voient — **faites le 11/12** (B238 à B245, cadrage §1.25), sur la [page des questions](../presentations/2026-12-10_vague_8_prerequis/index.html) :
   - **les familles** : les Élémentaires à part, le Chaman de la famille de l'Orc (B238) ;
   - **le soutien à l'écran** : quel allié le Chaman vise (B239), comment le joueur le lit (B240), ce que donne le renfort (B241) ;
   - **les valeurs des ennemis** (B243), **et les doses de charge par coup** (B242) ;
   - **le « +1 » de B6** (B244) ;
   - **les effets animés** que les sprites attendent du moteur (B245).

## Porte d'entrée

Celle de l'orchestration §3.1, sur la vague 7 : fusionnée, `v0.6.7` posé sur un commit de `main`, CI et release vertes ; la vague 7 passe à « close ». La CI de tête est celle du dernier commit de `main`.

**Une exception, sur les porteurs de version** : ils sont déjà à `0.6.8`, qui porte aussi l'export du journal (README §1) et n'est pas encore taguée. La vérification est `bash .github/scripts/verify_version.sh 0.6.8`, et non `0.6.7`. À l'étape 3.7, la note de patch `0.6.8` **se complète**, elle ne s'ouvre pas ; `pubspec.yaml` et `site/_site/versions.json` ne bougent pas.

## Fichiers

`spec/vague_8_tier_4_lourd_spec.md` pour le fichier de lot (README §6.3), le poids suivant le triage ; `bestiaire-vague-8` pour le compte rendu et les tests manuels.

## À lire

Le format des intentions (vague 3) ; le perce-armure, l'invocation et le choix d'intention (vague 5) ; les phases (vague 6) — leurs specs, leurs ADR ; ce que la refonte de la difficulté (vague 7) a changé ; `lib/game/systems/encounter_system.dart` et `assets/data/encounters.json` (`openingActs`, le m, les familles d'effets : ni note ni budget depuis B229) ; `lib/models/enemy_instance.dart` (`effectiveEffect`) ; `lib/game/systems/charge_rules.dart` ; la ligne P-15 de `docs/ROADMAP.md` ; le cadrage §1.

## La spec doit fixer

« La spec » est le fichier de lot (README §6.3).

1. **L'ouverture d'un tier** : déjà en donnée ; vérifier qu'un combat se remplit et se tire bien aux actes 13 (élite), 16 et 17 une fois les six ennemis entrés. Le tier 5 n'aura que ses ennemis à ajouter.
2. **Viser un allié et le soutien** : l'écriture du sélecteur de cible sur l'effet (B239), la cible lue à l'annonce et redésignée si elle meurt, le renfort qui suit l'attaque (B241), le type d'effet `heal`, et ce qui arrête un combat sans fin entre deux ennemis qui se soignent l'un l'autre.
3. **Les ennemis** : leurs fichiers, leurs sprites, leurs textes en français et en anglais ; leurs familles et leurs valeurs sont tranchées (B238, B242, B243).
4. **Ce que le joueur lit** : la pastille du soutien, la marque sur sa cible, la fiche (B240) ; le « +1 » (B244) — les icônes et les couleurs.
5. **Les ancres en donnée** (B245) : un point nommé par sprite, un effet par point, pour la flamme du col (96, 16) et la lueur de la paume (202, 111).
6. **Les outils** : l'éditeur de contenu, le menu de debug (sauter à l'acte d'ouverture).
7. **Les tests** (ADR-113, et les trois règles du README §6.5).

## Pièges relevés le 10/12

Ceux de l'audit du 23/11 — le budget, le tirage uniforme, la table d'XP — sont tombés avec la vague 7 (B229 à B232).

- **`heal` n'a pas de famille** dans `assets/data/encounters.json`, et le chargement refuse un effet d'ennemi sans famille : il s'y ajoute, dans celle des PV (B241). Le soin d'un ennemi n'existe aujourd'hui que par le vol de vie.
- **La Puissance est douce pour tous** (B210) : B241 en fait une exception pour celle qu'un ennemi donne à un allié, sans toucher à celle qu'il se donne.
- **La fin de partie n'a jamais été jouée** : aucun run du journal n'atteint l'acte 16. Les valeurs de B243 sont des points de départ (B215) ; les calibrer n'est pas de cette vague.

## À arbitrer

Les questions P ont leur réponse dans les prérequis. Le reste est de classe T.

## Ne pas absorber

Le tier 5 et les dégâts différés (vague 9) ; les boss (`0.7.0`) ; aucune reprise de la formule de difficulté (vague 7) ; P-14, P-19, P-44 lot 2 ; aucun ennemi hors de la table ; les effets d'ambiance des Élémentaires et du Docteur (B245) ; aucun équilibrage des ennemis des vagues précédentes.

## Tâche à risque

**Viser un allié** : le premier effet qu'un ennemi porte sur un autre ennemi. La cible se choisit à l'annonce et peut mourir, ou le Chaman se retrouver seul, avant qu'il agisse ; et deux soigneurs ne doivent pas rendre un combat sans fin. *L'ouverture du tier 4, que cette fiche donnait ici, est livrée depuis la vague 7.*

## Pour `memory-bank-sync`

Un ADR pour le soutien et les ancres ; les fiches `_rules` du bestiaire et du combat que le diff périme ; les lignes P-05 et P-15 de `docs/ROADMAP.md` ; le [catalogue des ennemis](catalogue_ennemis.md).

## Ce que le joueur voit

Des élémentaires qui brûlent ou gèlent à chaque coup, un chevalier spectral que l'armure n'arrête pas, un chaman qui soigne ses alliés, un docteur de la peste qui affaiblit et rend vulnérable d'un seul coup.
