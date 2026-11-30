# Rotation de `activeContext.md` — 2026-11-30

Sortie du bloc « 3 dernières livraisons » de `../_memory_bank/activeContext.md` le **2026-11-30**,
poussée par l'entrée de la **vague 3 bis du bestiaire** (P-05, la mise en scène, seconde partie de la
vague 3), livrée sur la branche `feat/v0.6.3-langage-des-intentions`.
FIFO strict à 3 : la 4ᵉ livraison sort. Recopiée **telle quelle** — chiffres, dates et affirmations
intouchés ; ses liens `../_adr/` se résolvent depuis ce dossier comme depuis le sien.

## La livraison sortie

3. **Bestiaire, vague 1 — l'interface des ennemis en combat** (2026-11-20 → 2026-11-22, branche
   `feat/v0.6.1-interface-des-ennemis`, partie de la correction S9 `8d544a3d` ; cadrage `c2e2dacb`,
   spec et plan `0eec1467` → `86a0f9db`, code `a356cabc` → `23c9823a`, note de version `5ea848fb` —
   **vague 1 du bestiaire, test du propriétaire passé le 2026-11-22, fusionnée dans `main` par la
   PR #57 et taguée le même jour**) — **l'ennemi se lit.** **Le panneau des intentions** en trois
   colonnes — « Niv. N », le nom, seul tronqué, les pastilles —, sans PV, une infobulle par rangée
   (B9, B10 ; la Puissance garde sa flèche violette, B31). **La barre de PV** à la largeur de la
   carte, l'armure en cyan à côté, un voile qui est la jauge de l'armure seule, plein au plus haut
   montant (B12, B15, B16 — dormant) ; la Puissance quitte le dessus de la carte (B11). **Les
   languettes**, sur les ennemis et le héros : bonus à gauche, altérations et charges à droite,
   déroulées au survol de la souris, vers l'intérieur au bord de l'écran (B14, B32, B33, B39, B41).
   **La fiche** : toucher un ennemi sans carte ni signature en attente agrandit sa carte, estompe le
   plateau et ouvre à côté un cadre Flutter ; tout autre appui la ferme (B13, B35, B36, B40). Les
   règles en fonctions pures, la fiche état d'affichage de `HerosDraftGame` reflété en différé, une
   zone par carte de combat, la fermeture par le pointeur retenu, des écarts relatifs d'échelle et
   de place ; `StatBadge`, `StatusIndicator`, `CircleProgressComponent` supprimés. Le tutoriel suit
   (B37). **S9** : un combat fini pendant la phase ennemie ne rouvre aucun tour. Deux arrêts à la
   spec, levés par les réponses B31 à B41 ; plan prêt au troisième tour ; sept tâches, une passe de
   corrections. **Testée par le propriétaire le 22/11** (25 ✅, T20 non atteignable) ; **une correction,
   C1** (`1876a07b`, note `477e9b12`) : la fiche écrit une ligne d'aide sous chaque entrée, la phrase
   courte d'une charge venant de son fichier (`summary_fr` / `summary_en`, obligatoire). **1939 tests**
   (+73 sur la base de **1866**), `dart analyze` propre (**vérifié le 2026-11-22**) — [ADR-121](../_adr/ADR-121-l-interface-des-ennemis-en-combat.md),
   [ADR-122](../_adr/ADR-122-un-combat-fini-ne-rouvre-aucun-tour.md).

## Les réserves de la même vague, sorties avec elle

Sorties du bloc « Réserves » le même jour, telles quelles : elles restent dans
[ADR-121](../_adr/ADR-121-l-interface-des-ennemis-en-combat.md) ; plusieurs portent sur un écran que la
vague 3 bis remplace ([ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)).

- **Ce que la vague 1 du bestiaire laisse ouvert**, consigné dans
  [ADR-121](../_adr/ADR-121-l-interface-des-ennemis-en-combat.md) et au compte rendu de la vague
  (§0, §4) : **le voile d'armure d'un ennemi est dormant** — aucun ennemi n'en gagne, le menu de
  debug n'en pose pas sur un ennemi : B12, B15, B16 ne se testent pas en jeu (T20) ; le cadre de la
  fiche sans hauteur maximale ; une languette intérieure plus large que sa carte recouvre l'autre ;
  `onGameResize`, rappelé à chaque reconstruction de l'écran, coupe encore les secousses et la mort
  d'un ennemi ; Puissance et Foudre partagent ⚡ ; les seuils 6, 12, 20 des paliers d'attaque écrits
  trois fois (à réunir avec B1 — **réunis dans `IntentKind` par la vague 3**, sur sa branche) ;
  `lib/game/components/entities/health_bar.dart` sans lecteur. **Un
  changement visible non tranché** (V1) : les ennemis non sélectionnés gardent une bordure cyan sous
  une carte focalisée. **Aux tests manuels, joués le 22/11** : 25 ✅, T20 non testé (le voile), une
  correction C1 (`1876a07b`) ; V1 et les points vus laissés tels quels par le propriétaire.
