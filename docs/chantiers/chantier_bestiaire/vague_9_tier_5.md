# Vague 9 — `0.6.9` — le tier 5

> Fiche de vague du [chantier du bestiaire](README.md). Les décisions citées sont celles du [cadrage](../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md), §1. Écrite le 22/11 ; placée le 23/11 après la refonte de la difficulté et le tier 4 (B69). **Mise à jour le 15/12**, sur le code de `main` après la vague 8, avec les réponses du propriétaire (B273 à B282, cadrage §1.33).

**Poids** : lourd, à confirmer au triage (README §6.1) — un fichier de lot, deux parties (les mécanismes, puis les ennemis).

## Ce qu'elle livre

- **L'ouverture du tier 5** ([catalogue](catalogue_mecanismes.md), #17) : **déjà écrite en donnée par la vague 7** : `openingActs`, dans `assets/data/encounters.json`, l'ouvre à l'acte 21 (B60), et le tirage saute un tier sans ennemi. Il reste à livrer les ennemis.
- **La marque du tier 5** : l'écusson et les gemmes de son cadre, dessiné le 24/11 (B81), passent sur la barre de PV (B102) ; elle s'affiche dès que le tier s'ouvre. Le cadre lui-même ne s'affiche plus (B101).
- **Les dégâts différés** (#18) : la marque, un statut à elle, posé sur le héros ; elle frappe à la fin de son deuxième tour, et l'Armure l'absorbe (B276) ; le montant se lit en languette, les tours restants en médaillon (B277).
- **Le soin de soi** (#10) : il se construit ici, avec la Liche, son premier ennemi (B46, B68, B279).
- **L'annonce à deux tours** (#21) : un tour d'élan qui montre déjà le coup, avec le Bourreau (B278).
- **Les ennemis de tier 5**, proposés le 27/07 comme des « quasi-boss », et désormais des ennemis ordinaires, les plus hauts de l'échelle (B273) ; leurs familles sont en B274, leurs valeurs en B281, leurs lignes complètes sont au [catalogue des ennemis](catalogue_ennemis.md), §6 ; **la liste est confirmée le 12/12 (B269)**, le Bourreau à la place du Béhémoth de guerre (B270) et le Golem runique à la place de la Chimère trifrons (B271) le 13/12, le Démon enchaîné à la place du Dragon juvénile (B272) le 14/12 :

| Ennemi | Mécanisme | Source |
|:---|:---|:---|
| Liche mineure | un cycle de quatre intentions : de l'Armure, une attaque lourde, un soin d'elle-même, une attaque qui ignore l'armure (B279) | 27/07 — son « attaque de zone » ne veut rien dire contre un héros seul |
| Bourreau | des PV énormes, une attaque massive tous les deux tours, annoncée deux tours avant : la hache levée, puis abattue (B278) | 13/12 (B270), le rôle du Béhémoth de guerre du 27/07, une figure de boss |
| Cavalier de la mort | la marque (B276), et une esquive de 15 % | 27/07 |
| Golem moine, « Golem runique » jusqu'au 15/12 (B275) | Feu, Gel, Foudre, puis une Méditation qui lui donne de l'Armure (B274) ; les paumes vides, ses boules attendent P-56 (B282) | 13/12 (B271), le rôle de la Chimère trifrons du 27/07, une figure de boss |
| Démon enchaîné | deux seuils, avec les phases du tier 3 : à genoux et enchaîné, debout après 1/3 de ses PV perdus, déchaîné après 2/3 ; un sprite par phase (B280) | 14/12 (B272), le rôle du Dragon juvénile du 27/07, P-09 |

## Prérequis — avant l'ouverture

**Tous remplis le 15/12.**

1. **La liste des ennemis**, confirmée, réduite ou complétée par le propriétaire — **fait le 12/12** : les cinq (B269) ; leurs familles et leurs noms le 15/12 (B274, B275).
2. **Les sprites, tous livrés** (B51, B65) : les lignes du tier 5 du [catalogue des ennemis](catalogue_ennemis.md) à ✅. **Cinq sur cinq le 15/12 :** la Liche mineure, à `H9`, le Bourreau, à `H10`, et le Cavalier de la mort, à `H10`, le 13/12 ; le Golem runique, à `H5`, le 14/12 ; le Démon enchaîné, trois sprites à `H5`, `H6` et `H8`, un par phase, le 15/12. Les sprites se valident dans l'arc, sur les décors de leur lieu (B97) ; l'écusson et les gemmes du tier 5 sont dans `art_src/cadres/tier_5.aseprite` (B81, B102).
3. **Les réponses du propriétaire** (classe P), sur maquettes quand elles se voient — **faites le 15/12** (cadrage §1.33), sur la [page des questions](../../presentations/2026-12-15_vague_9_prerequis/index.html) :
   - **un tier 5 ou un boss** : un ennemi ordinaire ; le boss est unique (B273) ;
   - **la marque** : ce qu'elle est, quand elle frappe, ce qui l'efface (B276), comment elle se lit (B277) ;
   - **le Bourreau** : annoncé deux tours avant (B278) ; **la Liche** : de l'Armure (B279) ; **le Démon** : ses trois phases (B280) ;
   - **les valeurs des ennemis** (B281), **les effets animés** : aucun dans cette vague (B282).

## Porte d'entrée

Celle de l'orchestration §3.1, sur la vague 8 : fusionnée, `v0.6.8` posé sur un commit de `main`, CI et release vertes ; la vague 8 passe à « close ».

## Fichiers

`spec/vague_9_tier_5_lourd_spec.md` pour le fichier de lot (README §6.3), le poids suivant le triage ; `bestiaire-vague-9` pour le compte rendu et les tests manuels.

## À lire

Le format des intentions (vague 3), l'esquive (vague 4), les phases (vague 6), l'ouverture d'un tier de la [vague 8](vague_8_tier_4.md) — leurs specs, leurs ADR ; ce que la refonte de la difficulté (vague 7) a changé ; `lib/game/systems/charge_rules.dart` et `lib/game/controllers/combat/status_effect_processor.dart` (le Feu, qui se résout au tour du héros ; le Poison, qui s'additionne) ; ADR-122 (un combat fini ne rouvre aucun tour) ; la ligne P-09 de `docs/ROADMAP.md` ; le cadrage §1.

## La spec doit fixer

1. **L'ouverture du tier 5** : déjà en donnée ; vérifier qu'un combat se remplit et se tire bien aux actes où il entre.
2. **Les dégâts différés** (B276) : la forme de l'effet et du statut, plusieurs marques à la fois ; sa place dans la fin du tour du héros, avant ou après le vieillissement des statuts (`TurnPhaseManager`, B167) ; ce qui arrive en fin de combat.
3. **Le soin de soi** (B279) : l'effet `heal` sur soi. Avant la vague, la stratégie du soin n'acceptait qu'un allié, et la section `families` d'`encounters.json` ne connaissait `heal` que pour la cible `ally` ; c'est fait (A1 à A3 du fichier de lot) : elle s'appelle `HealStrategy` et lit la cible sur l'effet.
4. **L'annonce à deux tours** (B278) : le type d'effet de l'élan, car une intention exige au moins un effet ; comment il lit le montant du coup qui suit ; ce que devient le coup si le Bourreau est gelé (il perd son action, et son cycle avance).
5. **Les ennemis** : leurs fichiers, leurs sprites, leurs valeurs, leurs textes en français et en anglais ; les trois phases du Démon enchaîné, chacune avec son sprite. Le Golem est livré sans ombre, alors que `shadowPath` est obligatoire : à résoudre.
6. **Ce que le joueur lit** : les icônes et les couleurs de la marque, de son médaillon et de l'élan, que les maquettes proposent ; les phases du Démon et leurs cris.
7. **Les outils** : l'éditeur de contenu, le menu de debug (sauter à l'acte d'ouverture, poser une marque).
8. **Les tests** (ADR-113).

## À arbitrer

Les questions P ont leur réponse dans les prérequis (B273 à B282). Le reste est de classe T.

## Ne pas absorber

Le tier boss, son cadre et les boss (`0.7.0`) ; aucune reprise de la formule de difficulté (vague 7) ; P-14, P-19, P-44 lot 2 ; aucun ennemi hors de la table ; aucun effet animé ancré aux sprites (P-56, B282) ; aucun équilibrage des ennemis des vagues précédentes.

## Tâche à risque

**La marque et la fin du combat** : une marque qui frappe après la mort du dernier ennemi ne doit rouvrir aucun tour (ADR-122), et une marque qui tue le héros doit conclure le combat comme un coup ordinaire.

## Pour `memory-bank-sync`

Un ADR pour les dégâts différés ; les fiches `_rules` du bestiaire et du combat que le diff périme ; les lignes P-05 et P-15 de `docs/ROADMAP.md` ; le [catalogue des ennemis](catalogue_ennemis.md).

## Ce que le joueur voit

Un cavalier dont la marque frappe plus tard, un démon qui brise ses chaînes quand il faiblit, un golem moine qui change d'élément à chaque tour, puis médite, un bourreau dont on voit venir le coup, une liche qui fait tout à la fois.
