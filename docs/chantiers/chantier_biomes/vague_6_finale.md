# Vague 6 — `0.7.6` — la finale

> Fiche de vague du [chantier des biomes](README.md). Les décisions M et les choix A sont ceux du [cadrage](../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), §3 et §4. Écrite le 18/12/2026 ; le boss final est dessiné depuis le 27/12. **Le héros vainqueur devenu boss a sa propre vague, la [7](vague_7_heros_vainqueur.md)** (M133). Les constats de code datent de ce jour : à revérifier.

**Poids** : lourd — des écrans nouveaux, des règles nouvelles, un état sauvegardé. Un fichier de lot, deux parties proposées.

## Ce qu'elle livre

**La première fin gagnante du jeu**, sans retirer le jeu sans fin.

### Partie 1 — le choix et le Vide

- **Le choix après le boss de l'acte 5** (M3) : continuer, ou entrer dans le portail. Il revient à chaque fin de boucle.
- **Le Vide** (M6) : son décor, une carte de dix étages, un seul nœud au sommet. Son niveau est celui du dernier acte, plus deux (M10, A12).
- **Ses cinq créatures**, une par tier (M8), avec son propre plancher et aucun ennemi venu d'ailleurs (A11).

### Partie 2 — le boss final et les scores

- **Le boss final**, toujours le même, plus fort à chaque boucle accomplie (M7), sans récompense (M23).
- **Ici, le boss final est toujours le Premier Héros**, même après une victoire (M133).
- **L'écran des scores** (M9), en cas de victoire seulement, sans annoncer de successeur (M133). La mort arrête la run comme aujourd'hui.

## Prérequis — avant l'ouverture

1. ✅ **La vague 5 close**, le 26/12. Si le propriétaire avance la finale (README §2), la vague 3 close suffit.
2. ✅ **Le cadrage du boss final** (M112 à M119, M125, A14 à A16) : son combat, ses phases, son nom, et comment il se renforce à chaque boucle.
3. ✅ **Le cadrage des cinq créatures du Vide** (M8, M120, M121).
4. **Tous les sprites** : les cinq créatures, le boss final et ses petits, les ombres, sa tête pour la carte.
5. **Le décor du Vide** : une arène, validée avant les sprites, et jugée à côté de celle des Abysses, un lieu hors du monde lui aussi (M91) : une mer noire étoilée, un œil à l'horizon. Le Vide doit montrer autre chose. **Son thème est décidé (M110)** : un lieu que le blanc recouvre en entier, où les cinq lieux ne laissent que des ombres. Le décor est choisi (M111) : des statues blanches, leurs ombres en couleur et une fissure, [en maquette](../../presentations/2026-12-26_decor_vide/index.html). ✅ Dessiné et retenu le même jour.
6. ✅ **O2 et O3 répondues sur maquettes** (M122, M123).

| Art du Vide | État |
|:---|:---|
| Décor | ✅ [les statues et la fissure](../../../art_src/decors/void/arene/void_arene_statues_brief.md) (M110, M111), dessiné par le code, retenu le 26/12 ; les statues suivent l'ordre des lieux visités (M113) ; reste l'export vers `assets/`, par calques, à la vague |
| Les cinq créatures (tiers 1 à 5) | choisies le 26/12 (M120) : la Ronce, la Pleureuse, le Heaume vide, le Cornu, le Noyé ; ✅ dessinées et validées le même jour, dans `art_src/sprites/` |
| Le boss final | choisi le 26/12 (M112) : le Premier Héros ; quatre seuils, des invoqués, un bouclier, un étourdissement et les deux attaques du Recommencement (M115 à M119, A14 à A16) ; valeurs à simuler ; une scène d'introduction où il se transforme (M125) ; ✅ ses poses, ses scènes, ses dialogues et sa tête pour la carte validés le 27/12 (M127 à M131, [brief](../../../art_src/sprites/premier_heros/boss/premier_heros_brief.md)) |
| Le portail | choisi [en maquette](../../presentations/2026-12-26_portail/index.html) le 26/12 (M122, A17) : deux ouvertures dans l'arène ; ✅ dessinées pour chaque lieu, [bords ondulants](../../presentations/2026-12-27_portails_des_lieux/index.html), validées le 27/12 (M132) |

## Les questions que la vague tranche

- ✅ **O2 — le score et ses statistiques** : trois temps et un score ligne par ligne, [en maquette](../../presentations/2026-12-26_ecran_scores/index.html) (M123, A18). Ce qui compte au-delà des boucles osées et du boss final vaincu, et ce que l'écran affiche. **Sur maquette**, avec une vraie fin de run et une run très longue.
- ✅ **O3 — le portail et le choix « continuer »** : dans l'arène du boss vaincu (M122). Sur la carte, dans une fenêtre après la récompense du boss, ou sur un écran à part. **Sur maquette.** Les deux choix doivent donner envie : le cadrage (§5) compte comme un échec un joueur forcé d'entrer, ou jamais tenté.
- ✅ **O4, pour le boss final** : la règle des boss (A16), ses valeurs à simuler. Quelle force il a, et comment chaque boucle l'augmente. Sur ce que la [vague 1](vague_1_moteur.md) a décidé pour les boss ordinaires.
- ✅ **La fusion avec la vague 7** : non, l'historique garde sa vague (M124), la 8 depuis M133.

## Le fichier de lot doit fixer

1. **Quand le choix s'ouvre** : après la récompense du boss, avant la carte suivante ; et ce qu'une reprise de partie retrouve si le joueur quitte devant le choix.
2. **La carte du Vide** : ce qu'elle garde des règles ordinaires, boutiques et repos compris, et son sommet à un seul nœud.
3. **Les statistiques d'une run** : lesquelles se comptent, depuis quand, et où elles se gardent.
4. **La fin gagnante** : ce qui arrête la run, ce qui efface la sauvegarde, où le joueur revient.
5. **Ce que voit une run de debug** qui gagne.
6. **Ce que le journal de run enregistre** d'une victoire : il ne connaît aujourd'hui que la mort, l'abandon et le rechargement.
7. **La scène d'introduction du boss** (M125) : quand elle se joue, comment on la passe, ce qu'une reprise de partie retrouve.
8. **Les textes** en français et en anglais, dialogues du Premier Héros compris (M128) ; la musique et les sons de la fin, s'il y en a.

## Pièges

**Dans les règles** :

- **Les élites du Vide risquent d'être toujours la même créature.** Après la boucle 1, le Vide est de niveau 5 : ses combats tirent les tiers 4, 5 et 6, ses élites les tiers 5, 6 et 7. Or la promotion du plancher arrête ses créatures des tiers 1 à 4 au tier 4 ; du tier 5, il n'y en a qu'une. **Chaque élite du Vide serait donc la créature du tier 5**, avec une carte qui en compte trois à six. ✅ Réglé par M121 : les cinq créatures sortent à tous les tiers.
- **« Le tier le plus haut » devient ambigu après la boucle 2.** Le plancher du Vide monte alors au tier 5 : ses cinq créatures sont toutes de tier 5, par promotion ou par nature. Pour un tier 6, prend-on la seule vraie, ou n'importe laquelle ? ✅ N'importe laquelle (M121).
- **Le Vide compte pour un acte** (A6) : l'acte 6, et donc la deuxième ligne de la table. Tout ce qui lit l'acte le suit : un Autel ou un Puits d'échange peuvent y tomber ou non, selon la boucle.
- **Le boss final ne donne aucune récompense** (M23), alors que toute victoire de boss ouvre aujourd'hui un choix de cartes, d'XP ou de relique.

**Dans le code** :

- **Battre un boss génère l'acte suivant aussitôt**, puis sauvegarde (`completeCurrentNode`, puis `advanceToNextWorld`, dans `map_progression_manager.dart`). Le choix doit s'intercaler là, et survivre à une fermeture du jeu.
- **Une sauvegarde effacée trop tard fait renaître la run.** La mort l'efface à l'instant où elle survient (`checkpoint_controller.dart`), justement pour cette raison. La victoire doit faire de même, et une run gagnée ne doit plus se sauvegarder.
- **Le boss final et le héros peuvent tomber ensemble** : la règle doit dire si c'est une victoire ou une défaite.
- **Un nouveau type de nœud s'écrit à quatre endroits**, dont la légende, qui n'est liée à aucun type : rien ne signale un oubli ([ROADMAP](../../ROADMAP.md), P-31).
- **Le chargeur exige des boss dans chaque lieu** : le Vide n'en a qu'un, et le sommet de la carte en attend trois.
- **Les statistiques se comptent depuis le premier combat.** Le journal de run en mesure déjà beaucoup, mais c'est un outil de mise au point, que tous les joueurs n'ont pas : le score ne peut pas en dépendre.
- **Le portail s'écrit dans le style de l'interface d'aujourd'hui** (cadrage §5) ; la refonte de l'accueil et de la carte le reprendra. L'écran des scores, lui, est une double page du livre (M123) : ses lettres sont à embarquer dans le jeu, licences vérifiées.

## À arbitrer

O2, O3 et O4 ont leur réponse avant l'ouverture. L'égalité du boss et du héros, et le retour après les scores, se posent au fichier de lot.

**En attente du propriétaire**, relevé à la relecture du 27/12 ; rien n'en est décidé :

- **L'étourdissement** : cinq invocations de deux tours (M117) font 10 tours sur les 12 à 15 visés (A15). Le boss n'attaquerait presque jamais.
- **Les invoqués** (M115) : tirés au hasard parmi les lieux visités, ou choisis d'avance.
- **La carte du Vide** : boutiques, repos, événements, Autel et Puits.
- **Le moment du choix** de fin de boucle, et les textes au survol, encore provisoires.
- **« Passer »** (M129) : le dialogue seul, ou la transformation aussi.
- **La défaite contre lui** (M128) : la mort seule, ou aussi l'abandon en plein combat.
- **Un réglage pour réduire les flashs**, que le jeu n'a pas.
- **La musique et les sons** du boss, des portails et de la victoire.

## Ne pas absorber

Un second boss final, l'Astral, la monnaie de méta-progression (P-13), la refonte de la carte en livre ou de l'accueil : seule la double page des scores se construit ici (M123) ; l'historique (M124) ; le héros vainqueur (M133).

## Tâches à risque

- **Le choix de fin de boucle** : entre la récompense, la carte et la sauvegarde.
- **La fin gagnante** : chaque sortie, une fois, et jamais deux fins pour une run.

## Pour `memory-bank-sync`

Un ADR pour la forme de la run et sa fin, un pour le boss final ; les fiches de la carte, des boss et de la sauvegarde ; la ligne P-10 de la ROADMAP se clôt à la vague 7 (M133).

## Ce que le joueur voit

Au bout des Abysses, un portail. Il peut l'ignorer et repartir pour une boucle plus dure, ou y entrer : un lieu inconnu, des créatures qu'il n'a vues nulle part, et un dernier adversaire. S'il gagne, la run s'arrête là, sur son score.
