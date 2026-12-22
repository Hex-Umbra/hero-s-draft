### 2.2. Système de Héros

Trois classes de héros, une par dossier `assets/data/classes/<id>/` (`class.json` + `<id>.png` + `skills/`) :

| Héros | HP | Mana | Crit. | Maîtrise | Puissance oriente vers | Passif jouable (§Passifs) | Signatures (`skills`) |
|:---|:---|:---|:---|:---|:---|:---|:---|
| **Paladin** | 100 | 3 | 0 | **1** | Attaque · Compétence · Altération | `regen_armor` | `holy_shield`, `smite` |
| **Berserker** | 80 | 3 | **10** | 0 | Attaque | `rage` | `reckless_strike`, `rage_form` |
| **Mage** | 60 | 3 | 0 | 0 | Compétence · Altération | `mana_flux` | `magic_missile`, `mana_surge` |

> [!NOTE]
> **Colonne « Attaque » retirée le 2026-10-02** : elle portait 5, 15 et 10, des dégâts de base
> qu'aucun champ de `class.json` ni de `HeroData` ne porte plus — l'écran de sélection a cessé de
> les afficher avec [ADR-099](../_adr/ADR-099-choix-du-passif-et-conditionnement-des-recompenses.md).

> [!IMPORTANT]
> **Chaque classe oriente sa Puissance** (`HeroData.mightTargets`, obligatoire dans `class.json`) —
> [ADR-097](../_adr/ADR-097-puissance-unique-orientee-par-la-classe.md). Le Paladin est le
> généraliste ; le Berserker ne frappe qu'en direct ; le Mage frappe par ses Compétences et ses
> altérations. **Depuis le lot E4 de P-43** (vague 4, D28), la signature *Projectile Magique* est
> une Compétence ; **depuis la tranche 1 de P-42** (vague 5), le lot Arcaniste lui ajoute des
> Compétences de dégâts (*Éclat*, *Onde*, *Rafale d'étincelles*, *Décharge*).

> [!IMPORTANT]
> **Le Berserker n'a plus jamais d'armure.** Son `class.json` déclare une `statRules` qui convertit
> **tout** gain d'armure — carte, rune, passif, relique, statut `armor_regen` — en Puissance pour
> **un tour**, **à 50 %, arrondi à l'entier supérieur** (`"ratio": 0.5`) : *Mur de Fer* (10 armure,
> carte neutre présente dans tous les decks) lui donne 5 de Puissance pour le tour, *Défense* 3,
> *Éveil* et *Cri de Guerre* 2. Chaque gain est arrondi seul — deux *Défense* font 3 + 3 — par
> `StatRule.convertedAmount`, jamais moins de 1. La Puissance convertie porte la source
> `rule:armor` et ne se confond pas avec celle d'une autre source ([`_rules/04-00`](04-00-alterations-d-etat-statuts.md) §4.3).
> La règle vit sur `RunState.statRules`, redérivée de la classe au chargement et jamais sérialisée,
> et s'applique dans `StatGains.apply(stats, gain, rules)` —
> [ADR-104](../_adr/ADR-104-un-statut-par-source-et-ratio-de-conversion.md).

> [!NOTE]
> **`ratio` est facultatif** sur une règle de `statRules` : absent, il vaut 1, la conversion
> entière. Il est borné à **]0, 1]** et refusé hors bornes par `StatRule.fromJson`, au chargement
> comme dans l'éditeur de contenu. **Le joueur lit le taux sur la règle de classe** — carte de
> classe, étape « Armure & Dégâts » du tutoriel — par une seconde phrase, absente à ratio 1 :
> « Taux : 50%, arrondi à l'entier supérieur — 6 Armure → 3 Puissance. » L'exemple est calculé par
> la même fonction que le gain. Le texte des cartes d'armure, lui, dit toujours l'Armure.

> [!NOTE]
> **Colonnes Crit. et Maîtrise** : `HeroData.critChance` et `HeroData.mastery` (cette dernière
> renommée depuis `armorMastery` par [ADR-096](../_adr/ADR-096-passifs-partages-eligibilite-et-maitrise-hybride.md)).
> Le tutoriel **n'hérite pas** du `critChance` du Berserker, délibérément : ses dégâts doivent rester
> déterministes. Le lien classe → passif ne part pas de la classe : chaque passif déclare ses
> `classes` éligibles, lues par le point d'accès unique `availablePassivesFor()`
> (`lib/game/systems/passive_availability.dart`), qui trie par `(displayOrder, id)`.

#### Signatures

> [!IMPORTANT]
> **Une signature n'est pas une carte** — lot E4 de P-43, vague 4, fusionnée dans `main` le
> 2026-10-24 par la PR #50 —
> [ADR-109](../_adr/ADR-109-signatures-hors-du-deck.md). Chaque classe en a deux, listées par le
> champ `skills` de `class.json` dans leur ordre d'affichage, un fichier chacune sous
> `classes/<classe>/skills/<id>.json` ; elles ne sont **jamais** piochées, défaussées, épuisées,
> offertes, copiées, fusionnées ni runées, et n'entrent dans aucun deck. Le deck de départ compte
> les **5 cartes** choisies au draft, rien d'autre.

| Signature | Classe | Coût | Recharge | Type | Cible |
|:---|:---|:---:|:---:|:---|:---|
| `smite` — Châtiment | Paladin | 1 | 2 | Attaque | Un ennemi |
| `holy_shield` — Bouclier Sacré | Paladin | 1 | 2 | Compétence | Soi |
| `reckless_strike` — Frappe Téméraire | Berserker | 2 | 2 | Attaque | Un ennemi |
| `rage_form` — Posture de Rage | Berserker | 1 | 2 | Compétence | Soi |
| `magic_missile` — Projectile Magique | Mage | 1 | 2 | Compétence (Attaque avant E4, D28) | Un ennemi |
| `mana_surge` — Surtension de Mana | Mage | 0 | 2 | Compétence | Soi |

Re-lu le 2026-10-16 dans les six fichiers. Les coûts sont ceux des anciennes cartes ; la recharge
de 2 tours est la réponse du propriétaire (spec E4 §1.2). **L'épuisement a disparu** : *Bouclier
Sacré* et *Surtension de Mana* se rechargent comme les quatre autres.

- **La recharge** : disponibles dès le premier tour de chaque combat (D41) ; jouée au tour T, une
  signature de recharge 2 revient au tour T + 2 — « tous les deux tours ». La tuile affiche le
  nombre de tours joueur restants. La recharge ne survit pas au combat et n'est jamais sauvegardée.
- **Jouée comme une carte de son type** : coût en Mana, Puissance et critique de la classe,
  mêmes effets que les cartes. Une signature jouée **déclenche les passifs** (`onCardPlayed`, puis
  `onAttackPlayed` ou `onSkillPlayed`, puis `onDamagingCardPlayed` si elle porte un effet `damage`)
  **et les reliques** qui écoutent une carte jouée — *Amulette du Mage*, *Plume de scribe*,
  *Shuriken*, *Croc Kunaï*. *Flux de Mana* compte les deux signatures du Mage. De la vague 4 à la
  vague 7, *Marque du Mage* (`onAttackPlayed`) ne voyait plus *Projectile Magique*, devenu
  Compétence ; **depuis la vague 8** (D34, fusionnée dans `main` le 2026-11-19 par la PR #56 —
  [ADR-118](../_adr/ADR-118-la-tranche-3-carte-de-degats-marque-et-source-de-vie.md)), elle écoute
  `onDamagingCardPlayed` et la signature marque de nouveau — hors son évolution *Nova*, de groupe.
- **Où le joueur les voit** : une barre à gauche du HUD de combat, une tuile par signature, cinq
  états (inactive, en recharge, Mana insuffisant, armée, disponible) ; une signature à cible
  unique s'**arme** au toucher, puis se joue sur l'ennemi touché. Aussi : un tableau des signatures
  sur la fiche de la sélection du héros — la signature, son coût, sa recharge, son effet, l'icône de
  la sorte de son premier effet (B151, B163 ; vague 4 bis, [ADR-128](../_adr/ADR-128-l-ecran-de-selection-du-heros.md) — un bloc « Signatures » sur la carte de classe avant elle), un onglet « Signatures » au dictionnaire, la
  prose de l'étape « Votre deck de départ » du tutoriel ([`_rules/08-00`](08-00-systeme-de-tutoriel-autonome.md)).
  *Depuis la mise en scène* (vague 3 bis du bestiaire, fusionnée dans `main` le 2026-11-30 par la PR #64 — [ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)) : la barre disparaît ; chaque signature est **un médaillon** de part et d'autre du
  héros, aux mêmes cinq états, son détail au survol ou à l'appui long, et la fiche du héros les écrit
  toutes, « prête » ou « dans N tours ».
- **Elles évoluent** tous les 5 niveaux du héros, une évolution choisie parmi trois de leur pool —
  règle en [`_rules/02-8`](02-8-evolutions-de-signature.md), vague 5 ([ADR-114](../_adr/ADR-114-les-evolutions-de-signature.md)).
- **Le mot `skills`** de `class.json` et le répertoire `skills/` sont les seuls à porter ce mot :
  ils n'ont **aucun rapport** avec le système de compétences héroïques supprimé par
  [ADR-084](../_adr/ADR-084-suppression-de-la-chaine-de-competences-heroiques.md), dont l'interdit
  de noms tient (ADR-109). Les valeurs de ces compétences mortes sont archivées dans
  `../_archive/2026-09-05-competences-heroiques.md`.

**Identité visuelle portée par la donnée** — [ADR-090](../_adr/ADR-090-identite-visuelle-de-classe-portee-par-la-donnee.md) :

| Champ de `class.json` | Obligatoire | Rôle | Si absent |
|:---|:---:|:---|:---|
| `classCard` | oui | Carte de classe affichée en combat, `classes/<id>/<id>.png` ; *Depuis la mise en scène* ([ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)), hors du combat seulement (sélection, éditeur) ; *depuis la vague 4 bis* ([ADR-128](../_adr/ADR-128-l-ecran-de-selection-du-heros.md)), la sélection du héros montre le sprite de combat et non plus cette carte (B148) : restent la fiche des stats et l'éditeur | — (chargement refusé) |
| `combatSprite`, `combatShadow` | oui, *Depuis la mise en scène* ([ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)) | Le sprite du héros en combat et son ombre, deux PNG de même taille, `classes/<id>/combat.png` et `combat_shadow.png` ; deux chemins d'image égaux sont refusés | — (chargement refusé) |
| `portraitSprite` | non, depuis le 2026-12-03 | Le héros **de face**, pour les menus, `classes/<id>/portrait.png`, quand le combat le montre **de dos** — les trois classes livrées en portent un. La sélection du héros (portrait et médaille) lit `HeroData.menuSprite` | `menuSprite` retombe sur `combatSprite` |
| `themeColor` | non | Couleur d'accent `#RRGGBB` : paladin `#2196F3`, berserker `#F44336`, mage `#9C27B0` | Bleu |
| `iconPath` | non | Vraie icône de classe — aucune classe livrée n'en porte | Carte de classe recadrée |

> [!IMPORTANT]
> **Aucun écran ne déduit l'identité d'une classe de son `id`.** La sélection du héros (le
> choix de la classe et le draft de départ avant la vague 4 bis) et le dialogue de stats lisent ces champs ; le dégradé des boutons se dérive de `themeColor`.
> Une classe ajoutée par un simple dossier s'affiche partout dans sa couleur et avec son image.

**Passifs** (répartis par `TraitSystem.dispatch`, un fichier par passif sous `assets/data/passives/`,
chacun réservé à sa classe par son propre champ `classes`) — détail du mécanisme et de la Maîtrise :
[`_patterns/03-3`](../_patterns/03-3-traitsystem-passifs-de-heros.md).

**Neuf passifs, trois par classe**, rangés par `displayOrder`. Depuis le **lot C partie 2** de P-41,
le joueur **choisit le sien à l'écran de sélection** : tous les passifs que
`availablePassivesFor()` rend pour la classe, et celui qu'il retient part avec la run. **Depuis la
vague 4 bis du bestiaire** ([ADR-128](../_adr/ADR-128-l-ecran-de-selection-du-heros.md)), c'est la
sélection du héros : une carte par passif, côte à côte, toutes visibles — quand il agit, son icône
(`icon`, en donnée), son nom, sa description, sa valeur avec la Maîtrise de départ de la classe
(« 2 → 3 Armure », l'unité `mastery.unit_*` en donnée ; à Maîtrise 0, la phrase de ce qu'un point
apportera, B161) et le nombre de cartes de son lot (B150) ; cocher un passif montre son lot dans la
colonne du deck, et en retire les cartes de l'ancien (B152) ; changer de classe coche son premier
passif, par la même règle (B155). Le
`displayOrder` ne décide donc plus du passif de départ — il décide de l'ordre d'affichage et du
choix par défaut ([ADR-099](../_adr/ADR-099-choix-du-passif-et-conditionnement-des-recompenses.md)).

> [!IMPORTANT]
> **Un passif sans lot de cartes n'est pas proposé** (O5 ; vague 5, fusionnée dans `main` le
> 2026-11-09 — [ADR-112](../_adr/ADR-112-forme-c-un-lot-de-cartes-par-passif.md)). `availablePassivesFor` rend
> les passifs **éligibles à la classe et pourvus d'un lot** : au moins une carte du registre porte
> leur id dans `passive` ([`_rules/02-3`](02-3-catalogue-de-cartes.md)). Aucune liste n'est écrite :
> un lot qui arrive ouvre son passif sans code. **Depuis la tranche 2, deux passifs par classe sont
> jouables** (vague 6, fusionnée dans `main` le 2026-11-15 —
> [ADR-116](../_adr/ADR-116-canalisation-une-banque-de-mana.md)) — `regen_armor` et `fervor`,
> `rage` et `bloodthirst`, `channeling` et `mana_flux` ; le Mage démarre de nouveau sur
> *Canalisation*, son premier par `displayOrder`. **Depuis la tranche 3, les neuf sont jouables,
> trois par classe** (vague 8, fusionnée dans `main` le 2026-11-19 par la PR #56 —
> [ADR-118](../_adr/ADR-118-la-tranche-3-carte-de-degats-marque-et-source-de-vie.md)) : `blessing`,
> `frenzy` et `mage_mark` reviennent avec leurs lots, par la donnée ; la règle d'O5 reste, sans
> plus rien masquer. Le passif choisi par défaut reste le premier de chaque classe. Chaque passif déclare **exactement une classe** dans `classes` (D9) et, dans **`feeds`**, ce
> qu'une carte de son lot doit toucher (D45).

| Rang | ID | Classe | Trigger | EffectType | Valeurs | Mécanisme |
|:---:|:---|:---|:---|:---|:---|:---|
| 1 | `regen_armor` | Paladin | `endOfTurn` | `gain_armor` | 2 | +2 armure à chaque fin de tour |
| 2 | `fervor` | Paladin | `onDamageTaken` | `fervor` | 1, durée 2 | Quand l'armure encaisse des dégâts, +1 Puissance pendant 2 tours |
| 3 | `blessing` | Paladin | `startOfTurn` | `blessing` | 1, seuil 5 | Chaque tranche de 5 d'**armure survivante**, après le Feu et le Poison du héros, devient 1 PV ; son soin s'ajoute à celui de la *Source de Vie* (`hp_regen`) du même début de tour, sous les PV max |
| 1 | `rage` | Berserker | `startOfTurn` | `rage` | 1, durée 1 | +1 Puissance pour le tour, +1 par tranche de 10 PV manquants |
| 2 | `bloodthirst` | Berserker | `onAttackPlayed` | `bloodthirst` | 1, durée 2 | Arme le Vol de vie 2 tours : 1 PV par carte de dégâts, +1 par quart de PV manquants |
| 3 | `frenzy` | Berserker | `onEnemyKilled` | `frenzy` | 2, durée 1, pioche 1 | Chaque ennemi abattu : +2 Puissance pour le tour et 1 carte piochée |
| 1 | `channeling` | Mage | `endOfTurn` | `mana_reserve` | 0, Maîtrise +1 | **Banque de mana** (D30) : à la fin du tour, le Mana non dépensé est mis en réserve, jusqu'au Mana max + `value` ; le tour suivant commence à `maxMana` + réserve. La Maîtrise relève le plafond de 1 par point ([`_rules/03-1`](03-1-gestion-du-mana.md), ADR-116). Jusqu'à la vague 5 : chaque Mana non dépensé devenait 1 armure |
| 2 | `mage_mark` | Mage | `onDamagingCardPlayed` | `mage_mark` | **2**, durée 2 | La **première carte de dégâts** du tour, Attaque ou Compétence, signature comprise, **qui vise un seul ennemi sans le tuer**, lui applique 2 Vulnérable pendant 2 tours. Une carte de groupe ne marque ni ne consomme (A3 (c)) ; une carte qui tue sa cible non plus, la suivante marque (A4 (ii)) ; les points s'additionnent d'un tour à l'autre, le pipeline en compte 4 au plus. Vague 8 ; `onAttackPlayed` et la première Attaque avant, 1 Vulnérable avant la vague 5 |
| 3 | `mana_flux` | Mage | `onSkillPlayed` | `mana_flux` | 1, seuil 3, plancher 2 | Toutes les 3 Compétences d'un combat, +1 Mana pour le tour ; la Maîtrise abaisse le seuil, jamais sous 2 |

> [!NOTE]
> Les valeurs ci-dessus sont des **valeurs d'équilibrage, pas de conception** : chaque fichier porte
> la sienne et les changer ne demande aucun code. La Maîtrise augmente le paramètre que le bloc
> `mastery` du passif désigne — `value`, `duration` ou `threshold`.

**Deux seuils passent en donnée au lot E3 de P-43** (D43, D60 — vague 3, fusionnée dans `main` le 2026-10-04, [ADR-107](../_adr/ADR-107-trouvaille-et-progression.md)) :
- ***Bénédiction*** lit sa tranche dans `threshold` (5) au lieu d'une constante de sa stratégie ;
  un seuil sous 1 ne fait rien, sans exception en combat. La Maîtrise monte toujours `value`, les
  PV par tranche, sans plancher.
- ***Flux de Mana*** gagne un **plancher** dans son bloc `mastery` : `floor: 2`, appliqué par
  `PassiveData.withMastery` — le seuil vaut `max(2, 3 − Maîtrise)`. Le plancher codé dans la
  stratégie, inerte, a disparu ; un `floor` n'est admis que sur un `perPoint` négatif, et jamais
  au-dessus de la valeur de base du paramètre.
- **L'effet affiché de la Maîtrise dit ce qu'elle change vraiment**, plancher compris :
  `PassiveData.describeMastery(locale, from:, to:)` écrit l'écart du paramètre entre deux nombres
  de points. La fiche des stats (de 0 à la Maîtrise effective, la ligne masquée quand l'écart est
  nul), l'écran de sélection (de 0 à 1 ; depuis la vague 4 bis, seulement quand la Maîtrise de départ
  ne change pas la valeur — sinon la flèche de `masteryValues`) et la carte d'*Affinité* (de la Maîtrise effective à la
  même plus le gain, le repli « sans effet sur votre passif » quand rien ne change) le lisent.
