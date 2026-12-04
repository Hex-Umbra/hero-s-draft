# Rotation de `activeContext.md` — 2026-12-04 — clôture de la vague 5

Sortis de `../_memory_bank/activeContext.md` le **2026-12-04**, à la **clôture de la vague 5 du
bestiaire** (P-05, le tier 2 : PR #67, commit de fusion `68ab6834`, tag `v0.6.5`), écrite dans une
session à part parce que la vague 6 attend ses sprites. Le fichier était à 237 lignes pour un plafond de
240 ; la règle « le focus courant plus les trois dernières livraisons, rien de plus ancien » sort :

- **le focus courant d'avant la clôture**, qui racontait la clôture des vagues 1 à 4 et la vague 5
  « livrée sur la branche, en attente » — devenu faux sur ce dernier point, et plus ancien que le focus
  courant pour le reste ; le [journal du chantier](../../docs/chantier_bestiaire/README.md), §4, en
  tient les dates et les commits ;
- **les réserves de la vague 4 bis** (la sélection du héros), close depuis le 2026-12-02 (PR #66,
  `v0.6.4`) ; elles restent dans [ADR-128](../_adr/ADR-128-l-ecran-de-selection-du-heros.md)
  (Conséquences) ;
- **la liste des rotations précédentes**, une note de 26 lignes que le dossier `_archive/` lui-même
  tient à jour ; la note de `activeContext.md` renvoie désormais ici.

Recopiés **tels quels** — chiffres, dates et affirmations intouchés, y compris ce que la clôture a rendu
faux ; leurs liens `../_adr/` et `../../docs/` se résolvent depuis ce dossier comme depuis le sien.

## Le focus courant sorti

**Le chantier du bestiaire (P-05) est ouvert.** Ses décisions sont au
[cadrage](../../docs/possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) (§1) ; son
déroulé — les vagues, leurs versions, le journal, les fiches, le catalogue des mécanismes et celui
des ennemis — dans [`docs/chantier_bestiaire/`](../../docs/chantier_bestiaire/README.md). **Les
vagues 1 et 2 sont closes** (PR #57 le 22/11, PR #62 le 25/11, taguées, CI/CD verte —
[ADR-121](../_adr/ADR-121-l-interface-des-ennemis-en-combat.md),
[ADR-123](../_adr/ADR-123-le-cadre-de-tier-et-la-carte-d-ennemi-composee.md)). **La vague 3 est close
avec sa seconde partie, la mise en scène** : fusionnée dans `main` le 2026-11-30 par la PR #64 (commit
de fusion `6a4e8ee1`), taguée sur ce commit le même jour, CI de `main` verte sur `1eabd370` et release
verte — constaté le 2026-12-01 à la porte d'entrée de la vague 4
([ADR-124](../_adr/ADR-124-le-langage-des-intentions.md),
[ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md),
[ADR-126](../_adr/ADR-126-les-retouches-des-tests-de-la-mise-en-scene.md)). **La vague 4 est close
avec sa seconde partie, la sélection du héros** : testées et validées par le propriétaire (28 sur 28 le
01/12, 24 sur 24 le 02/12 — le titre des cartes étroites accepté tel quel, T3, option a), fusionnées
dans `main` le 02/12 par la PR #66 (`e2ccab96`), taguées `v0.6.4`, CI de `main` verte sur `a8d1468c` et
release verte — constaté le 03/12 à la porte d'entrée de la vague 5, sa clôture faite à l'ouverture
(`e6c06af2`) ([ADR-127](../_adr/ADR-127-les-mecanismes-du-tier-1.md),
[ADR-128](../_adr/ADR-128-l-ecran-de-selection-du-heros.md)). Le 03/12, hors vague, les trois héros
passent **de dos au combat**, de face dans les menus (`portraitSprite`, `HeroData.menuSprite`),
fusionné dans `main` (`da6df3ef`, `32377971`).
**La vague 5, le tier 2, est livrée sur la branche `feat/v0.6.5-bestiaire-tier-2` le 04/12, en attente
du test, de la fusion et du tag du propriétaire** : plusieurs coups, le Brise-armure, Faiblesse et
Vulnérable posés sur le héros, la durée des statuts en deux familles (B167), l'armure d'un ennemi qui
retombe (B168), l'invocation et la meute, le choix d'intention, sept ennemis du tier 2 —
[ADR-129](../_adr/ADR-129-les-mecanismes-du-tier-2.md), [ADR-130](../_adr/ADR-130-le-choix-d-intention.md).
Son [compte rendu](../../docs/superpowers/reports/2026-12-04-bestiaire-vague-5-compte-rendu.md) est
clos et son [cahier des tests manuels](../../docs/superpowers/reports/2026-12-04-bestiaire-vague-5-tests-manuels.md) écrit (`e5f6e962`). **Aux tests, le
propriétaire a tranché B184**, qui amende B104 : quand deux voisins se touchent sur l'arc, l'arc garde
ses bords et ses écarts s'ajustent — corrigé en place sur la branche (`8cbecc8f`, `46a06eea`), note
reprise (`e012969c`), sans changement de version ([ADR-129](../_adr/ADR-129-les-mecanismes-du-tier-2.md), point 11).
**Le programme a été révisé le 2026-11-23, après un audit** : le visuel et une couture de lieu,
puis le langage des intentions seul, puis les tiers 1 à 3, un par vague, puis une refonte de la
difficulté, les tiers 4 et 5 et les boss ; les lieux viennent après. Suivi en clair :
[`docs/suivi_vagues_chantier/bestiaire.md`](../../docs/suivi_vagues_chantier/bestiaire.md).
`docs/ROADMAP.md` ne change pas à la vague 5 : P-05 se ferme à la clôture du chantier (arbitrage O3
de la spec) ; les catalogues du chantier sont tenus par l'orchestrateur.

## Les réserves sorties

- **Ce que la vague 4 bis laisse ouvert**, consigné dans [ADR-128](../_adr/ADR-128-l-ecran-de-selection-du-heros.md)
  (Conséquences) et au [compte rendu](../../docs/superpowers/reports/2026-12-02-bestiaire-vague-4bis-compte-rendu.md)
  §0 et §4 : **le tutoriel ne ressemble plus au jeu** (B153) — ses étapes 02 et 03 gardent les cartes
  de classe et la grille, `ClassPassiveList.isMobile` n'a plus d'appelant pour `false`, ses commentaires
  nomment les écrans retirés ; une reprise est à la file. Le titre d'une carte de 94 ou 100 px qui
  déborde dans la colonne du deck est **accepté tel quel** par le propriétaire (T3, option a). **Risques** :
  le héros lissé à ×0,90 dans la fenêtre maximisée d'un 1080p à 125 % (V3-1) ; la page étroite sans
  largeur maximale (M14) ; les titres mesurés en Segoe UI seulement.

## La liste des rotations sortie

La note « Rotations » telle quelle au 2026-12-04, sa première ligne comprise (cette rotation-ci y est déjà nommée) :

> [!NOTE]
> **Rotations.** Sorties le 2026-12-04, dans `../_archive/` : `2026-12-04-activeContext-cloture-vague-5.md`
> (à la clôture de la vague 5 : le focus courant d'avant la clôture et les réserves de la vague 4 bis),
> `2026-12-04-activeContext-livraisons.md`
> (la vague 3 bis du bestiaire, la mise en scène) et `2026-12-04-activeContext-reserves.md` (les
> réserves de la vague 4). Sortie le 2026-12-02 : `2026-12-02-activeContext-livraisons.md`
> (la vague 3 du bestiaire, le langage des intentions). Sorties le 2026-12-01 : `2026-12-01-activeContext-livraisons.md`
> (la vague 2 du bestiaire et ses réserves), `2026-12-01-activeContext-reserves.md` (celles des vagues
> 3 et 3 bis). Sortie le 2026-11-30 : `2026-11-30-activeContext-livraisons.md`
> (la vague 1 du bestiaire et ses réserves). Sortie le 2026-11-27 : `2026-11-27-activeContext-livraisons.md`
> (la clôture du chantier « Économie unifiée et catalogue »). Sortie le 2026-11-25 : `2026-11-25-activeContext-livraisons.md`
> (la vague 8, P-42 tranche 3). Sortie le 2026-11-22, dans `../_archive/` : `2026-11-22-activeContext-livraisons.md`
> (la vague 7, P-53). Sortie le 2026-11-19 : `2026-11-19-activeContext-livraisons.md`
> (la vague 6, P-42 tranche 2). Sortie le 2026-11-18 : `2026-11-18-activeContext-livraisons.md`
> (la vague 5, P-42 tranche 1 et P-44 lot 1). Sortie le 2026-11-17 : `2026-11-17-activeContext-livraisons.md`
> (la vague 4, P-43 lot E4). Sortie le 2026-11-15 : `2026-11-15-activeContext-livraisons.md`
> (la vague 3, P-43 lot E3). Sortie le 2026-11-04 : `2026-11-04-activeContext-livraisons.md`
> (la vague 2, P-43 lot E2). Sortie le 2026-10-16 : `2026-10-16-activeContext-livraisons.md`
> (la vague 1, P-43 lots E0 et E1). Sortie le 2026-10-04 : `2026-10-04-activeContext-livraisons.md`
> (le dossier du programme — brainstorm v3, revue, simulation, méthode par vagues). Sorties le
> 2026-10-02 : `2026-10-02-activeContext-livraisons-2.md` (le filtre de classe sur les pools
> d'offre) et `2026-10-02-activeContext-livraisons.md` (P-41 lot D partie 2). Sortie le 2026-10-01 :
> `2026-10-01-activeContext-livraisons.md` (P-41 lot D partie 1). Sortie le 2026-09-21 :
> `2026-09-21-activeContext-livraisons.md` (P-41 lot C partie 2). Sorties le 2026-09-20 :
> `2026-09-20-activeContext-livraisons-3.md`, `-2.md` et `2026-09-20-activeContext-livraisons.md`
> (P-41 lots C partie 1 et B). Sorties le 2026-09-18 : `2026-09-18-activeContext-livraisons-2.md`
> (P-49) et `2026-09-18-activeContext-livraisons.md` (P-41 lot A). Les onze rotations précédentes
> portent le même nom, daté du 2026-09-17 au 2026-08-20.
