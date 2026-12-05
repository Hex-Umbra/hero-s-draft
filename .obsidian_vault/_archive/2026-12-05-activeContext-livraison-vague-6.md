# Rotation de `activeContext.md` — 2026-12-05 — livraison de la vague 6

Sortis de `../_memory_bank/activeContext.md` le **2026-12-05**, à la **livraison sur branche de la vague 6
du bestiaire** (P-05, le tier 3 : `feat/v0.6.6-bestiaire-tier-3`, en attente du test, de la PR, de la
fusion et du tag du propriétaire). La FIFO à trois livraisons fait sortir la plus ancienne ; le focus
courant change de sujet :

- **le focus courant d'avant la vague 6**, qui disait la vague 5 close et la vague 6 « prête à
  s'ouvrir » — devenu faux sur ce dernier point ; le [journal du chantier](../../docs/chantier_bestiaire/README.md),
  §4, en tient les dates et les commits ;
- **la livraison n° 3, la vague 4 du bestiaire** (le tier 1), close depuis le 2026-12-02 (PR #66, tag
  `v0.6.4`) — son ADR, [ADR-127](../_adr/ADR-127-les-mecanismes-du-tier-1.md), la garde ;
- **la prochaine étape d'avant**, l'ouverture de la vague 6, faite le 2026-12-05.

Textes conservés tels quels.

## Le focus courant d'avant la vague 6

**La vague 5, le tier 2, est close** : testée et validée par le propriétaire le 04/12 (12 sur 12 ; un
défaut en T3, corrigé par B184, qui amende B104 — quand deux voisins se touchent, l'arc garde ses bords
et ses écarts s'ajustent —, puis T3 et T12 rejoués), fusionnée dans `main` le 04/12 par la PR #67
(commit de fusion `68ab6834`), taguée `v0.6.5` sur ce commit le même jour, CI de `main` verte sur
`68ab6834` (run `47384532853`), release `v0.6.5` verte et publiée (run `47385422355`) — constaté par
`gh` le 04/12 ([ADR-129](../_adr/ADR-129-les-mecanismes-du-tier-2.md),
[ADR-130](../_adr/ADR-130-le-choix-d-intention.md)). **Les trois choix laissés au propriétaire sont
gardés tels quels** : *Ferveur* garde ses deux tours (B167 telle quelle), le Squelette garde 50 XP et
15 or (A34), les couleurs de la Faiblesse et du Brise-armure restent (A7, A10). **Sa clôture est
écrite dans une session à part**, et non à l'ouverture de la vague 6 comme d'habitude, parce que la
vague 6 attend ses sprites ; le journal le dit (`2294cc5c`).

**La vague 6, le tier 3 (`0.6.6`), est prête à s'ouvrir** : ses prérequis sont remplis
([fiche](../../docs/chantier_bestiaire/vague_6_tier_3.md)). **Sa liste est tranchée le 04/12** : les sept
ennemis, la Gargouille devenue un second porteur des phases, l'éveil (B185), et les familles des cinq
neufs — Ogre la rage, Chevalier ignorer l'armure, Nécromancien relever les morts, Sorcière les
maléfices alternés, la Gargouille forme de tier 3 du Golem (B186). **Ses sept sprites sont livrés**
(B51, B65), les 04 et 05/12, par la PR #71 (`f765d3b6`) : l'Orc recalé à `H8`, la Faucheuse refaite à
`H9`, l'Ogre, la Gargouille en deux sprites (en pierre, éveillée), le Chevalier déchu, le Nécromancien
et la Sorcière ([catalogue des ennemis](../../docs/chantier_bestiaire/catalogue_ennemis.md), §1 :
« 7 / 7 »). **Ses questions P sont tranchées le 05/12** (B187 à B193, cadrage §1.19, PR #72) : la
Faucheuse ennemi à part ; une phase visible avant de tomber (encoche, fiche) ; l'intention annoncée
qui se joue au passage du seuil, ce qui arrête sa tâche à risque ; le choix d'intention au seul
Nécromancien, qui relève un Squelette à la fois ; l'Orc qui garde son cycle ; les valeurs, seuils à
50 %. Son mécanisme : **les phases** (#15), une liste d'intentions par seuil de PV.

## La livraison sortie de la FIFO

3. **Bestiaire, vague 4 — le tier 1** (2026-12-01, branche `feat/v0.6.4-bestiaire-tier-1`, ouverture
   `1eabd370` ; spec et plans `359d8421` → `99e06130`, partie 1 `21a862bf` → `f0be2792`, partie 2
   `4d07e4e3` → `bf95aa56`, note de version `674be80e` — testée et validée par le propriétaire le 01/12,
   28 sur 28 ; **fusionnée dans `main` le 02/12 par la PR #66, taguée `v0.6.4` — close, constatée le
   03/12**) — **sept créatures sortent de l'ombre.**
   **La place** (B3, B28) : `"place"`, 1 ou ½, le Rat seul à demi ; **la composition compte des
   places** contre le plafond de l'acte (deux rats pour une place à l'acte 1) et **le plateau cinq
   places et six ennemis** (B21, B30), une seule règle — `EncounterSystem.fitsOnBoard`,
   `boardEntrants` — pour l'ouverture et la réserve, une file stricte (B19). **Le prix d'un effet**,
   +6 une fois, le tout × la place (B58, A3, A4 ; `carriesEffect`) ; l'XP et l'or du tier 1 par B130.
   **Une intention à deux effets** (B56), un coup puis un complément : un statut ou une charge sur le
   héros, le vol de vie sur les PV perdus (`EnemyStrike`, la demie vers le haut, B140), le larcin vers
   le butin du voleur, perdu (`loseGold`, `loot`, B57) ; chaque ligne de `castable` dit son rôle et son
   prix, `IntentFollow` ; l'inventaire dans `EnemyCast`. **Les traits** (`EnemyTrait`,
   `EnemyTraitRules`), gardés gelé (B144) : **l'esquive**, étape 0 du calcul partagé
   (`DamagePipeline.dodges`, B4) — un coup esquivé ne pose pas ce que la carte pose ensuite (B138, le
   registre des coups `StrikeLedger`), ne ricoche pas (B145), et *Marque du Mage* saute l'ennemi qui a
   tout esquivé (B143) — ; **la riposte**, dans le coup du héros, après un coup porté sur un porteur
   vivant (B71, B132 à B135, B137). **Le journal des traits** (`traitLog`, hors sauvegarde) :
   « Esquive ! », « Riposte ! », « −N or » ; une pastille et une phrase par complément ; les traits en
   tête de la ligne des statuts (B136) et dans une section « Traits » de la fiche (B142) ; l'éditeur et
   le debug (« Trait à 0 % · normal · 100 % »). **Sept ennemis neufs** — `rat`, `slime_givre`,
   `slime_braise`, `slime_orage`, `araignee_venimeuse` (B139), `corbeau_charognard`, `kobold_eclaireur`
   — et le Gobelin qui vole 5 or ; neuf sprites exportés, la tolérance des sprites d'ennemis (une ombre
   vide, 11 pixels sous le sol). Un arrêt à la spec sur huit questions P, levé le même jour (B138 à
   B145) ; deux tours de spec, un plan de deux tours et un d'un tour ; quatorze tâches de SDD, aucune en
   tour de correction ; les sept ennemis vus dans le jeu lancé. **2284 tests** (2165 à l'ouverture, 2279
   après la partie 1), `dart analyze` propre, **11 ennemis** (**vérifié le 2026-12-01**, sur la branche à
   `90dbe053`) — [ADR-127](../_adr/ADR-127-les-mecanismes-du-tier-1.md), qui complète ADR-124, ADR-125 et ADR-118 et amende ADR-028 et ADR-071.

## La prochaine étape d'avant

**Le propriétaire** : ouvrir la vague 6 (le tier 3), ses trois prérequis remplis — la liste (B185,
B186), les sprites (PR #71), les questions P (B187 à B193) ([fiche](../../docs/chantier_bestiaire/vague_6_tier_3.md)).
Sa porte d'entrée (orchestration §3.1) porte sur la vague 5, déjà constatée fusionnée, taguée et verte
le 04/12. L'orchestrateur tient les catalogues du chantier. Deux cadrages restent à tenir avant leurs
vagues : la difficulté, après le tier 3, et les boss.

**Puis la vague 6 du bestiaire (le tier 3)**, la première de la méthode allégée, que le propriétaire ouvre — ce fichier n'en ouvre
aucune ; le journal du chantier (README §4) en tient l'avancement. **P-07 doit lire
[ADR-083](../_adr/ADR-083-latence-et-synchronisation-du-chemin-de-lecture.md) D6 avant de toucher
aux animations.**
