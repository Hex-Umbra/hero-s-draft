# Vague 10 — `0.7.0` — les boss

> Fiche de vague du [chantier du bestiaire](README.md). Les décisions citées sont celles du [cadrage](../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md), §1. Écrite le 16/12, à la fin du cadrage des boss avec le propriétaire (B288 à B292, §1.35 ; B293 à B309, §1.36).

**Poids** : lourd, à confirmer au triage (README §6.1) — un fichier de lot, deux parties (les mécanismes, la carte et la barre, puis les trois boss).

## Ce qu'elle livre

- **Le tier boss** ([catalogue](catalogue_mecanismes.md), #19) : une réserve de boss à part, par biome (B47, B288). Ils remplacent les ennemis ordinaires des nœuds de fin d'acte.
- **Un boss différent et visible sur chacun des trois nœuds** (B306) : sa tête dans le nœud, la récompense en pastille, son nom dans l'infobulle.
- **Une courbe de force propre aux boss** (B307) : deux réglages en donnée, l'un pour les PV et l'Armure, l'autre pour l'attaque.
- **La barre du boss en haut de l'écran** (B292, B309), et le boss toujours au centre, ses petits de part et d'autre (B299).
- **Cinq mécanismes réutilisables**, en donnée (#22 à #26) : la phase au bout de N tours, la phase qui agit quand elle commence, l'état des compagnons dans une phase, dévorer un allié, le coup annulé si l'Armure est brisée.
- **Les trois boss de la forêt** (B289), leurs phases (#15) et leurs petits ; valeurs de départ en B308 :

| Boss | Son combat | Son cycle | Ses phases | Décisions |
|:---|:---|:---|:---|:---|
| **Mère des araignées** | une course contre l'éclosion de ses Couvées | Ponte, Toile, Morsure venimeuse | sous 50 %, une seule fois : Festin s'il reste un petit, sinon la colère et la Morsure furieuse | B293 à B298 |
| **Roi des slimes** | il se divise et perd ses éléments | un coup par élément qu'il porte encore : Orage, Givre, Braise | à 75, 50 et 25 % : un slime se détache ; sous 25 %, l'Écrasement royal, annoncé deux tours avant | B300 à B302 |
| **Seigneur cornu** | seul ; briser son écorce annule son gros coup | Griffes, Écorce, Ramure | sous 50 % : plus de Griffes, et l'Écorce frappe aussi | B303 à B305 |

- **La Couvée** (B290, B294 à B296) : un ennemi invoqué, trois sprites selon ses PV, qui éclôt après deux tours du joueur.

## Prérequis — avant l'ouverture

**Tous remplis le 16/12.**

1. **La liste des boss** : trois, pour la forêt (B288, B289).
2. **Les sprites** (B51) : la Mère, le Roi, le Seigneur et les trois versions de la Couvée, livrés les 15 et 16/12 ([catalogue des ennemis](catalogue_ennemis.md), §7). Aucun sprite intermédiaire d'animation (B291). L'araignée et les trois petits slimes ont déjà le leur en jeu.
3. **Les réponses du propriétaire** (classe P), sur [maquettes](../presentations/2026-12-16_vague_10_boss/) :
   - **les mécanismes et les phases** des trois boss (B293 à B305) ;
   - **le tirage et la carte** (B306), maquette `tirage.png` ;
   - **la courbe de force** (B307) et **les valeurs de départ** (B308) ;
   - **la barre** (B309), maquette `barre.png`.

## Porte d'entrée

Celle de l'orchestration §3.1, sur la vague 9 : fusionnée, `v0.6.9` posé sur un commit de `main`, CI et release vertes ; la vague 9 passe à « close ». **Remplie le 16/12** : la clôture est sur `main` ([journal](README.md), PR #89).

## Fichiers

`spec/vague_10_boss_lourd_spec.md` pour le fichier de lot (README §6.3), le poids suivant le triage ; `bestiaire-vague-10` pour le compte rendu et les tests manuels.

## À lire

Les phases (vague 6), l'invocation et le choix d'intention (vague 5), l'annonce à deux tours (vague 9) : leurs specs, leurs ADR ; `lib/game/systems/encounter_system.dart` (le tirage du boss, `isCustomBoss`), `charge_rules.dart` (le seuil du Gel), `arc_layout.dart` et `ornament_layout.dart` (la place d'un ennemi et de sa pile), `hud_layout.dart` (le haut de l'écran) ; `lib/services/map/` (les nœuds de fin d'acte) ; ADR-122 (un combat fini ne rouvre aucun tour) ; les lignes P-08 et P-09 de `docs/ROADMAP.md` ; le cadrage §1.35 et §1.36.

## La spec doit fixer

1. **La réserve des boss** : comment une donnée dit qu'un ennemi est un boss, et de quel biome. Le préfixe `boss_` donne aujourd'hui m = 1 et k = 0 (B233) : la courbe de B307 le remplace.
2. **Le tirage** (B306) : quand les trois boss sont mélangés, où le choix se garde dans la carte et dans la sauvegarde, ce que fait un biome qui a moins de trois boss.
3. **La courbe** (B307) : ses deux réglages dans `encounters.json` ; ce que suivent le Poison, les charges, la Faiblesse et l'Armure ; ce que deviennent les multiplicateurs du nœud de boss.
4. **Les valeurs d'un petit** (B308) : une araignée éclose et un slime détaché n'ont pas les valeurs de leur fiche. L'invocation doit donc porter les siennes ; comment la part des œufs (100, 80, 60 %) s'y ajoute, et comment la valeur d'un acte s'arrondit.
5. **La phase au bout de N tours** (B294, B296) : ce qui compte un tour, le retard du Gel, le retour à pleins PV, le changement de sprite et de nom.
6. **La phase qui agit quand elle commence** (B300) : faire entrer un slime au passage d'une encoche ; deux encoches franchies d'un coup ; un coup qui franchit une encoche et tue (B195).
7. **Le Festin** (B297, B298) : choisir la phase selon les petits vivants au passage du seuil ; l'effet qui dévore un allié et rend ses PV ; la cible morte, remplacée (B239) ; plus aucun petit, le tour perdu puis la colère.
8. **La Ponte sautée** (B293) : dans un cycle, une intention dont la condition n'est pas remplie est passée. Aujourd'hui, cycle et condition ne se mélangent pas.
9. **Le coup annulé** (B303) : quand l'Armure est dite brisée, ce que le Brise-armure, le Feu et le Poison y font, ce que le joueur voit au moment où elle casse. L'intention annoncée ne change pas (B171) : c'est le coup qui ne part pas.
10. **Le Gel des petits** (B296) : 3 points, et 6 pour le boss, dans le même combat.
11. **La place** (B292, B299) : le boss fixé au centre, sa tête sans pile, ses petits ordinaires ; trois slimes à la fois à côté du Roi.
12. **La barre** (B309) : les écrans étroits, où quatre statuts tiennent de justesse d'après le calcul ; le toucher et les infobulles loin du sprite ; la marque d'un boss, qui n'a pas de tier.
13. **Ce que le joueur lit** : les icônes des phases, du compte à rebours, du Festin et du coup annulé, que les maquettes proposent ; les cris ; les noms et les textes en français et en anglais ; les trois têtes dans les nœuds de la carte.
14. **Les ombres** des sprites, le décor et la musique d'un combat de boss.
15. **Les outils** : l'éditeur de contenu, le menu de debug (choisir un boss, sauter à un seuil), le nom du boss dans le journal de run.
16. **Les tests** (ADR-113, README §6.5).

## À arbitrer

Les questions P connues ont leur réponse (B288 à B309). Trois choses se voient et n'ont pas été montrées : les icônes définitives, les têtes des boss à la taille d'un nœud, et le moment où l'écorce casse. Le reste est de classe T.

## Ne pas absorber

Les biomes et leurs boss, entre la `0.7.0` et la `0.8.0` (B288) ; les animations des boss (B291) ; les affixes d'élite (P-14) et les intentions cachées (P-19) ; aucun équilibrage des ennemis des vagues précédentes.

## Tâche à risque

**Le passage du seuil de la Mère** : l'action déjà annoncée se joue d'abord, puis le choix entre le Festin et la colère dépend des petits vivants, qui peuvent mourir, geler ou éclore entre-temps. Ses cas s'écrivent en tests avant le code.

**Les valeurs** viennent d'un calcul simplifié (`docs/presentations/2026-12-16_vague_10_boss/valeurs_boss.py`), jamais d'un combat joué. Points faibles connus : l'acte 1 est dur pour un héros faible ; à l'acte 8, les boss usent trop peu, et laisser manger la Mère coûte moins que nettoyer, contre la règle de B298. Après l'acte 8, aucune partie ne permet de juger.

## Pour `memory-bank-sync`

Un ADR pour les boss (la réserve, la courbe, les phases nouvelles) ; les fiches `_rules` du bestiaire, du combat et de la carte que le diff périme ; les lignes P-05, P-08, P-09 et P-15 de `docs/ROADMAP.md` ; le [catalogue des ennemis](catalogue_ennemis.md). C'est la dernière vague : la clôture du chantier suit (README §5).

## Ce que le joueur voit

Trois têtes de boss au bout de la carte, et le choix de son adversaire. Une mère araignée dont il faut casser les œufs avant qu'ils éclosent, et qui dévore ses petits quand elle faiblit ; un roi de gelée qui se défait en slimes à mesure qu'on l'entame ; un seigneur des bois dont on brise l'écorce pour arrêter le coup.
