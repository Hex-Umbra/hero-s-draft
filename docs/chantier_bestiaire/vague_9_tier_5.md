# Vague 9 — `0.6.9` — le tier 5

> Fiche de vague du [chantier du bestiaire](README.md). Les décisions citées sont celles du [cadrage](../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md), §1. Écrite le 22/11 ; placée le 23/11 après la refonte de la difficulté et le tier 4 (B69). Écrite avant les vagues 2 à 8 : relis leurs specs, et revérifie chaque chemin.

**Poids** : lourd, à confirmer au triage (README §6.1) — un fichier de lot, deux parties (les mécanismes, puis les ennemis).

## Ce qu'elle livre

- **L'ouverture du tier 5** ([catalogue](catalogue_mecanismes.md), #17) : **déjà écrite en donnée par la vague 7** : `openingActs`, dans `assets/data/encounters.json`, l'ouvre à l'acte 21 (B60), et le tirage saute un tier sans ennemi. Il reste à livrer les ennemis.
- **La marque du tier 5** : l'écusson et les gemmes de son cadre, dessiné le 24/11 (B81), passent sur la barre de PV (B102) ; elle s'affiche dès que le tier s'ouvre. Le cadre lui-même ne s'affiche plus (B101).
- **Les dégâts différés** (#18) : une marque posée sur le héros, qui frappe plus tard.
- **Le soin de soi** (#10) : il se construit ici, avec la Liche, son premier ennemi (B46, B68).
- **Les ennemis de tier 5**, proposés le 27/07 comme des « quasi-boss » ; leurs lignes complètes sont au [catalogue des ennemis](catalogue_ennemis.md), §6 ; **la liste est confirmée le 12/12 (B266)**, le Bourreau à la place du Béhémoth de guerre (B267) et le Golem runique à la place de la Chimère trifrons (B268) le 13/12, le Démon enchaîné à la place du Dragon juvénile (B269) le 14/12 :

| Ennemi | Mécanisme | Source |
|:---|:---|:---|
| Liche mineure | un cycle de quatre intentions : se renforcer, une attaque lourde, se soigner, une attaque qui perce l'armure | 27/07 — son « attaque de zone » ne veut rien dire contre un héros seul |
| Bourreau | des PV énormes, une attaque massive tous les deux tours, que le panneau annonce : la hache levée, puis abattue | 13/12 (B267), le rôle du Béhémoth de guerre du 27/07, une figure de boss |
| Cavalier de la mort | la marque à dégâts différés, et une esquive occasionnelle | 27/07 |
| Golem runique | trois intentions en alternance : Feu, Gel, Foudre, un trio de boules au-dessus de chaque paume, animé par le moteur | 13/12 (B268), le rôle de la Chimère trifrons du 27/07, une figure de boss |
| Démon enchaîné | deux seuils, avec les phases du tier 3 : à genoux et enchaîné, debout après 1/3 de ses PV perdus, déchaîné après 2/3 ; un sprite par phase | 14/12 (B269), le rôle du Dragon juvénile du 27/07, P-09 |

## Prérequis — avant l'ouverture

1. **La liste des ennemis**, confirmée, réduite ou complétée par le propriétaire — **fait le 12/12** : les cinq (B266) ; leurs familles restent à nommer.
2. **Les sprites, tous livrés** (B51, B65) : les lignes du tier 5 du [catalogue des ennemis](catalogue_ennemis.md) à ✅. **Cinq sur cinq le 15/12 :** la Liche mineure, à `H9`, le Bourreau, à `H10`, et le Cavalier de la mort, à `H10`, le 13/12 ; le Golem runique, à `H5`, le 14/12 ; le Démon enchaîné, trois sprites à `H5`, `H6` et `H8`, un par phase, le 15/12. Les sprites se valident dans l'arc, sur les décors de leur lieu (B97) ; l'écusson et les gemmes du tier 5 sont dans `art_src/cadres/tier_5.aseprite` (B81, B102).
3. **Les réponses du propriétaire** (classe P), sur maquettes quand elles se voient :
   - **un tier 5 ou un boss** : ce qui sépare un ennemi de tier 5, que le 27/07 appelait un « quasi-boss », d'un boss du tier à part (B47) ;
   - **la marque** : un statut à elle, ou une forme du Feu, qui se résout déjà au tour du héros ; combien de tours avant qu'elle frappe, et comment le compte à rebours se lit ; si elle survit à la mort du Cavalier, comme le Poison ;
   - **le Bourreau** : l'attaque massive annoncée un tour avant, comme toute intention (vague 1), ou deux — une annonce à deux tours serait un mécanisme de plus, absent du catalogue ;
   - les valeurs des ennemis.

## Porte d'entrée

Celle de l'orchestration §3.1, sur la vague 8 : fusionnée, `v0.6.8` posé sur un commit de `main`, CI et release vertes ; la vague 8 passe à « close ».

## Fichiers

`spec/vague_9_tier_5_lourd_spec.md` pour le fichier de lot (README §6.3), le poids suivant le triage ; `bestiaire-vague-9` pour le compte rendu et les tests manuels.

## À lire

Le format des intentions (vague 3), l'esquive (vague 4), les phases (vague 6), l'ouverture d'un tier de la [vague 8](vague_8_tier_4.md) — leurs specs, leurs ADR ; ce que la refonte de la difficulté (vague 7) a changé ; `lib/game/systems/charge_rules.dart` et `lib/game/controllers/combat/status_effect_processor.dart` (le Feu, qui se résout au tour du héros ; le Poison, qui s'additionne) ; ADR-122 (un combat fini ne rouvre aucun tour) ; la ligne P-09 de `docs/ROADMAP.md` ; le cadrage §1.

## La spec doit fixer

1. **L'ouverture du tier 5** : déjà en donnée ; vérifier qu'un combat se remplit et se tire bien aux actes où il entre.
2. **Les dégâts différés** : l'effet qui pose la marque, son délai, le moment où elle frappe, ce qui l'efface ; ce qui arrive en fin de combat.
3. **Le soin de soi** : l'effet, et ce qui l'empêche d'allonger un combat sans fin.
4. **Les ennemis** : leurs fichiers, leurs sprites, leurs valeurs, leurs textes en français et en anglais ; les trois phases du Démon enchaîné, chacune avec son sprite.
5. **Ce que le joueur lit** : la marque et son compte à rebours, la rage, l'attaque massive annoncée.
6. **Les outils** : l'éditeur de contenu, le menu de debug (sauter à l'acte d'ouverture, poser une marque).
7. **Les tests** (ADR-113).

## À arbitrer

Les questions P ont leur réponse dans les prérequis. Le reste est de classe T.

## Ne pas absorber

Le tier boss, son cadre et les boss (`0.7.0`) ; aucune reprise de la formule de difficulté (vague 7) ; P-14, P-19, P-44 lot 2 ; aucun ennemi hors de la table ; aucun équilibrage des ennemis des vagues précédentes.

## Tâche à risque

**La marque et la fin du combat** : une marque qui frappe après la mort du dernier ennemi ne doit rouvrir aucun tour (ADR-122), et une marque qui tue le héros doit conclure le combat comme un coup ordinaire.

## Pour `memory-bank-sync`

Un ADR pour les dégâts différés ; les fiches `_rules` du bestiaire et du combat que le diff périme ; les lignes P-05 et P-15 de `docs/ROADMAP.md` ; le [catalogue des ennemis](catalogue_ennemis.md).

## Ce que le joueur voit

Un cavalier dont la marque frappe plus tard, un démon qui brise ses chaînes quand il faiblit, un golem moine dont les boules changent d'élément à chaque tour, un bourreau dont on voit venir le coup, une liche qui fait tout à la fois.
