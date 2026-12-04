# Rotation de `activeContext.md` — 2026-12-04 — réserves

Sortie de la liste « Réserves à ne pas perdre de vue » de `../_memory_bank/activeContext.md` le
**2026-12-04**, pour tenir le plafond de 240 lignes à l'entrée de la **vague 5 du bestiaire** (le tier
2) : la vague 4 est close (PR #66, `v0.6.4`), et ces réserves restent dans
[ADR-127](../_adr/ADR-127-les-mecanismes-du-tier-1.md) (Conséquences). Une puce, recopiée **telle
quelle** — chiffres, dates et affirmations intouchés ; ses liens se résolvent depuis ce dossier comme
depuis le sien.

## La réserve sortie

- **Ce que la vague 4 du bestiaire laisse ouvert**, consigné dans [ADR-127](../_adr/ADR-127-les-mecanismes-du-tier-1.md) (Conséquences) et au
  [compte rendu de la vague](../../docs/superpowers/reports/2026-12-01-bestiaire-vague-4-compte-rendu.md)
  §4 : **le chemin des cartes a un diff, borné** (`_strike`, l'éclaboussure, les statuts de la carte,
  le registre des coups, le collecteur de `resolveCard` jusqu'à *Marque du Mage*) ; **laissés pour
  plus tard** — le message de refus de `place` sans guillemets, un trait forcé par le debug qui ne
  refait pas l'aller-retour JSON, `morePill` ancré sur une troisième icône injoignable, la composition
  « statuts + butin, traits à part » écrite deux fois, le repli `Random()` de `StrikeLedger` sans
  lecteur ; **`registry.enemies.first` est devenu l'Araignée** dans douze lectures de test (D8, à
  épingler à la prochaine vague d'ennemis) ; **lectures tenues** — la Foudre qu'une riposte charge
  retombe à 0 à la fin du tour du héros (O2), le Corbeau à ses PV max ne se soigne de rien ; **aux
  tests manuels** — l'ombre du Slime neuf peu visible, le Corbeau peu contrasté sur le donjon et le
  cimetière (S7), les deux éclairs du Slime d'orage que seule la couleur sépare dès 6 dégâts (M5),
  deux rats côte à côte et leurs barres (M1) ; **trouvé par cette passe** : des ennemis posent
  désormais des charges sur le héros, et la règle du Gel du héros (`heroDescription`) n'a toujours
  aucun lecteur hors de son modèle ([`_rules/04-00`](../_rules/04-00-alterations-d-etat-statuts.md)).
  **Laissés aux vagues suivantes** : plusieurs coups, Faiblesse et Vulnérable posés par un ennemi
  (vague 5) ; une contre-attaque en dégâts ; le « +1 » de B56 ; le prix d'un effet, le budget et
  l'échelle des doses à la difficulté (B64, vague 7). Méthode : aux Tasks 2 à 5, 7 et 8 de la partie 1,
  le code a précédé les tests, sans rouge observé.
