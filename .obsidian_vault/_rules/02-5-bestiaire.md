### 2.5. Bestiaire

**11 ennemis**, un par dossier `assets/data/enemies/<id>/` (`enemy.json`, `sprite.png` et `sprite_shadow.png`, l'ombre à part, sur la grille fine ×1 — [ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)) — re-comptés le 2026-12-01 (`ls assets/data/enemies/*/enemy.json | wc -l`). Les sept ennemis neufs du tier 1 et le larcin du Gobelin sont *livrés sur la branche `feat/v0.6.4-bestiaire-tier-1`* (vague 4 du bestiaire, en attente du test, de la PR, de la fusion et du tag du propriétaire — [ADR-127](../_adr/ADR-127-les-mecanismes-du-tier-1.md)) ; le Slime, le Squelette et l'Orc ne changent pas de donnée.

| ID | Nom | PV | Dégâts | Tier | Crit | Place | Intentions (le cycle) | Traits | XP · or |
|:---|:---|:---:|:---:|:---:|:---:|:---:|:---|:---|:---:|
| `rat` | Rat | 8 | 3 | 1 | 5 % | **½** | [damage 3 → hero] | — | 10 · 7 |
| `slime` | Slime | 18 | 4 | 1 | 5 % | 1 | [damage 4 → hero] | — | 25 · 10 |
| `slime_givre` | Slime de givre | 18 | 3 | 1 | 5 % | 1 | [damage 3 → hero, apply_status `freeze` 2 → hero] | riposte 50 % : 1 Gel | 30 · 11 |
| `slime_braise` | Slime de braise | 18 | 3 | 1 | 5 % | 1 | [damage 3 → hero, apply_status `burn` 1 → hero] | riposte 50 % : 1 Feu | 30 · 11 |
| `slime_orage` | Slime d'orage | 18 | 4 | 1 | 5 % | 1 | [damage 4 → hero, apply_status `shock` 1 → hero] | riposte 50 % : 1 Foudre | 30 · 11 |
| `araignee_venimeuse` | Araignée venimeuse | 16 | 2 | 1 | 5 % | 1 | [damage 2 → hero, apply_status `poison` 1 pour 3 tours → hero] (B139) | — | 25 · 10 |
| `corbeau_charognard` | Corbeau charognard | 16 | 4 | 1 | 5 % | 1 | [damage 4 → hero, lifesteal 50 % → self] | — | 30 · 11 |
| `kobold_eclaireur` | Kobold éclaireur | 14 | 4 | 1 | 5 % | 1 | [damage 4 → hero] | esquive 20 % | 30 · 11 |
| `gobelin` | Gobelin | 28 | 5 | 1 | 10 % | 1 | [damage 5 → hero, **steal_gold 5 → hero**] | — | 35 · 12 |
| `squelette` | Squelette | 22 | 8 | 2 | 10 % | 1 | [damage 8 → hero], [damage 10 → hero] — cycle de deux | — | 50 · 15 |
| `orc` | Orc Furieux | 50 | 8 | 3 | 15 % | 1 | [damage 8 → hero], [apply_status `might` 2 pour 99 tours → self], [damage 12 → hero] — cycle de trois | — | 100 · 25 |

Les familles et leur signature au tier 1 (B2, B131) : le Rat la meute (sa demi-place seule ici), les slimes les charges, l'Araignée le Poison, le Gobelin le larcin, le Corbeau le vol de vie, le Kobold l'esquive. L'XP et l'or du tier 1 suivent **B130** : l'XP au prix de l'acte 1, niveau 1 ([`_rules/02-6`](02-6-equilibrage-hybride-budget-de-menace-et-reser.md) §3), arrondi aux 5 du dessous, l'or à 5 + XP / 5 — un test le garde pour chaque ennemi livré sauf l'Orc.

> [!IMPORTANT]
> **Le langage des intentions** (vague 3 du bestiaire, B1 — fusionnée dans `main` le 2026-11-30 par
> la PR #64 ; [ADR-124](../_adr/ADR-124-le-langage-des-intentions.md)). Une intention s'écrit
> `{ "effects": [ { "type": …, "value": …, "target": "hero" | "self" } ] }`, avec les clés des effets
> de cartes ; la liste `intents`, **exigée et non vide**, est le cycle, joué dans l'ordre. Un ennemi
> ne porte que ce que la table `EnemyEffect.castable` admet ; tout le reste est refusé au chargement,
> l'ancien format (`type`/`value` à la racine) compris. La valeur d'un `damage` suit l'échelle
> d'apparition et la Puissance ; tout autre effet se pose tel qu'écrit. Le nom affiché (« Attaque
> Lourde », « Défense », « Buff Puissance ») se lit sur le premier effet, après l'échelle, aux seuils
> 6, 12 et 20 (`IntentKind`). **Il n'y a plus de tirage au hasard** : un ennemi sans intention
> n'existe plus.

> [!IMPORTANT]
> **Les mécanismes du tier 1** (vague 4, sur sa branche — [ADR-127](../_adr/ADR-127-les-mecanismes-du-tier-1.md)).
> - **Deux effets au plus par intention** (B56) : un coup (`damage` → `hero`), puis un **complément**.
>   Chaque ligne de la table dit son rôle (en tête ou en complément) et si elle a un prix :
>
>   | Ligne | Rôle | Prix | Règle |
>   |:---|:---:|:---:|:---|
>   | `damage` → hero | tête | — | Le coup ; deux `damage` sont refusés (plusieurs coups : vague 5) |
>   | `armor` → self, `apply_status` `might` → self | tête | — | Inchangés ; la Puissance de l'Orc ne paie rien |
>   | `apply_status` → hero, statut `poison` | complément | +6 | `duration` exigée |
>   | `apply_status` → hero, charge `freeze`, `burn`, `shock` | complément | +6 | `duration` refusée ; posée par la règle des charges ([`_rules/04-00`](04-00-alterations-d-etat-statuts.md) §4.5) |
>   | `lifesteal` → self | complément | +6 | Soigne de la valeur, en %, des **PV réellement perdus** par le héros sous le coup qui précède, la demie vers le haut (B140), borné aux PV max ; rien si l'Armure a tout pris. Aucun texte flottant |
>   | `steal_gold` → hero | complément | +6 | Retire la valeur en or, plafonnée à l'or du héros ; l'or volé s'écrit au **butin** du voleur et **est perdu**, même à sa mort (B57) ; « −N or » au-dessus du héros, l'or réellement retiré, rien pour un vol de 0 |
>
>   Un complément ne vient jamais seul, ni en tête, ni après autre chose qu'un coup.
> - **La place** (B3, B28) : `"place"` vaut `1` ou `0.5`, 1 par défaut ; le Rat prend une demie. La
>   composition et le plateau la comptent ([`_rules/02-6`](02-6-equilibrage-hybride-budget-de-menace-et-reser.md)) ; à l'acte 1, deux rats pour une place.
> - **Les traits** : permanents, portés dès l'entrée en combat, gardés par un porteur gelé (B144).
>   **L'esquive** (`dodge`, une chance) : un jet par coup du héros, avant le calcul
>   ([`_rules/03-3`](03-3-pipeline-de-degats-centralise.md), étape 0). **La riposte** (`riposte`, une
>   chance et **un** effet, un statut ou une charge sur le héros) : un jet par coup du héros qui inflige
>   au moins 1 dégât au porteur, Armure comprise, si le porteur survit ; ni le Poison ni le Feu ne la
>   déclenchent, un coup esquivé non plus (B132 à B135). Elle s'ajoute à ce que le slime pose en
>   attaquant (B134) ; un héros gelé par riposte l'est à son tour suivant (B137). Une contre-attaque en
>   dégâts est refusée au chargement jusqu'à son premier ennemi. Deux traits du même type sont refusés.
> - **À l'écran** : une pastille par effet, le complément à la couleur de son statut (B6) — Poison vert,
>   Gel bleu clair, Feu orange, Foudre ambre, vol de vie ♥ vert, larcin or —, sa valeur nue ; une phrase
>   par intention. Les traits **en tête de la ligne des statuts**, toujours montrés (💨 esquive, ↩️
>   riposte, leur pourcentage en vert, B136) ; le butin 💰 parmi les bonus ; dans la fiche, une section
>   « Traits » avant les bonus (B142). « Esquive ! » et « Riposte ! » flottent en vert.

> [!IMPORTANT]
> **Refonte du Scaling de Difficulté par Acte — Escalier Géométrique & Déblocage de Tier (branche `feature/combat_scaling`, mergée vers `main` via PR #20, livrée en v0.4.5)** :
> L'ancien système comptait l'Acte **deux fois** : une fois dans `enemyLevel`, une seconde fois directement dans les multiplicateurs HP/Dégâts (introduits par ADR-066), provoquant une explosion de difficulté incontrôlée en mode endless (ex : Acte 25 ≈ x36.5 HP par le seul effet de l'Acte). La correction rend `enemyLevel` **strictement indépendant de l'Acte** — l'Acte n'apparaît plus que dans un facteur d'escalier géométrique dédié, ce qui rend le double comptage impossible par construction plutôt que patché numériquement. Voir `decisionLog.md` (ADR-070) pour l'arbitrage complet et `docs/superpowers/specs/2026-07-24-combat-difficulty-scaling-design.md` pour les valeurs numériques détaillées.

> [!IMPORTANT]
> **Accélération de la Cadence du Scaling de Difficulté (branche `fix/combat_scaling`, mergée vers `main` via PR #22, ADR-072)** :
> Suite à un retour de playtest indiquant que le joueur monte en puissance plus vite que les ennemis, la *cadence* du système ci-dessus (bases numériques inchangées) a été resserrée : le palier géométrique HP/Dégâts passe de 5 à **2 actes**, et le déblocage de tier de 10 à **5 actes**. Conséquence assumée : une courbe de difficulté exponentielle sans plafond, plus punitive en fin de run endless (facteur HP à l'Acte 25 : x36.64, proche en magnitude de l'ancien bug de double-comptage corrigé par ADR-070) — trade-off explicitement voulu, pas une régression. Voir `decisionLog.md` (ADR-072) et `docs/superpowers/specs/2026-07-26-difficulty-scaling-acceleration-design.md`.

**Scaling de combat** (`CombatController.initializeCombat` / `EncounterSystem`) :
- **Niveau d'ennemi** ($EnemyLevel$) : $EnemyLevel = \max(1, PlayerLevel + NodeModifier)$, où $NodeModifier$ est de $+2$ pour un Boss et $+1$ pour un Élite. **L'Acte n'intervient plus dans ce calcul.**
- **Facteur d'Acte en escalier géométrique** (palier de **2 actes**, resserré de 5 à 2 actes par ADR-072) :
  - $bracket = \lfloor (Act - 1) / 2 \rfloor$, $positionInBracket = (Act - 1) \bmod 2$
  - $ActFactor_{HP} = 1.35^{bracket} \times (1 + 0.05 \times positionInBracket)$
  - $ActFactor_{Dmg} = 1.25^{bracket} \times (1 + 0.03 \times positionInBracket)$
  - Chaque palier de 2 actes accélère géométriquement (composé, bases inchangées), tandis que la rampe intra-palier reste douce (max +5% HP / +3% Dégâts en fin de palier, un seul acte de ramp désormais) et **se réinitialise** à chaque nouveau palier.
- **Multiplicateurs finaux appliqués aux statistiques de base de l'ennemi** :
  - **Multiplicateur HP** : $(1.0 + 0.06 \times (EnemyLevel - 1)) \times ActFactor_{HP} \times NodeMultiplier$
  - **Multiplicateur Dégâts** : $(1.0 + 0.04 \times (EnemyLevel - 1)) \times ActFactor_{Dmg} \times NodeMultiplier$
  - Où $NodeMultiplier$ vaut $3.0$ pour un Boss, $1.5$ pour un Élite, et $1.0$ sinon.
- **Déblocage de tier d'ennemi tous les 5 actes** (resserré de 10 à 5 actes par ADR-072) : $UnlockedTier = \min(3, 1 + \lfloor (Act - 1)/5 \rfloor)$. Le pool d'ennemis disponibles est filtré à `tier <= UnlockedTier` avant la sélection par budget (repli automatique sur le pool complet si ce filtre viderait la sélection). **Gating strict assumé** : le Squelette (tier 2), auparavant accessible dès l'Acte 2 via la sélection molle par budget, n'est plus disponible avant l'**Acte 6** (tier 3 avant l'**Acte 11**). Ce compromis de design conscient réduit la variété d'ennemis des Actes 1-5 (fenêtre resserrée depuis les Actes 1-10) au roster du tier 1 — neuf ennemis depuis la vague 4 du bestiaire, sur sa branche (ci-dessus).
- *Comparaison Acte 25 (effet de l'Acte isolé, niveau joueur constant) : ancien système double-compté ≈ x36.5 HP / x18.2 Dégâts → palier 5 actes (ADR-070) ≈ x3.99 HP / x2.73 Dégâts → palier 2 actes (ADR-072, actuel) ≈ x36.64 HP / x14.55 Dégâts.*

> [!IMPORTANT]
> **Règle de Détermination de Boss (`isBoss`)** :
> Un ennemi ou un combat est classifié comme de type Boss si et seulement si :
> 1. Le nœud de la carte est explicitement de type Boss (`nodeType == MapNodeType.boss`).
> 2. Le type de nœud n'est pas spécifié/null (`nodeType == null`) **ET** le niveau/floor de la run est supérieur à 0 et divisible par 10 (`level > 0 && level % 10 == 0`).
> 
> *Raison de la correction* : Auparavant, toute rencontre au floor 10 (ou multiple de 10) était tagguée comme Boss, même si le joueur se trouvait sur un nœud de combat standard (`MapNodeType.combat`), appliquant à tort un multiplicateur massif de statistiques ($3.0 \times$ HP / $2.0 \times$ Dégâts). La correction garantit que les modificateurs de boss ne s'appliquent pas aux nœuds de combat classiques, préservant ainsi l'équilibrage de la courbe de difficulté.


| Type | Multiplicateur HP de Base | Multiplicateur Attaque de Base | Nombre |
|:---|:---|:---|:---|
| Normal (level ≤5) | ×1.0 | ×1.0 | 1-2 |
| Normal (level >5) | ×1.0 | ×1.0 | 1-3 |
| Élite | ×1.5 | ×1.5 | 2-3 |
| Boss | ×3.0 | ×2.0 | 1 |

Le **nombre** se lit en **places** depuis la vague 4 (sur sa branche) : un Rat compte une demie — plafonds par acte et plateau à [`_rules/02-6`](02-6-equilibrage-hybride-budget-de-menace-et-reser.md) §4 et §5.
