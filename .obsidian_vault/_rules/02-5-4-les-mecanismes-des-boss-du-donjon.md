### 2.5.4. Les Mécanismes des Boss du Donjon

*Vague 3 du chantier des biomes —
[ADR-147](../_adr/ADR-147-l-abri-le-sac-et-la-porte-les-boss-du-donjon-en-donnee.md) ; M56 à M62 et M64 à
M67 au [cadrage](../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md) §3, E1 à E31 au
[fichier de lot](../../docs/chantiers/chantier_biomes/spec/vague_3_donjon_lourd_spec.md).* Chacun est une
donnée que tout ennemi peut porter. Qui les porte, et à quelles valeurs : la table de
[`_rules/02-5`](02-5-bestiaire.md).

#### L'abri — la Bête en cage

`"shelter": true` sur une intention.

- **De l'annonce jusqu'à la fin du tour ennemi où l'intention se joue, aucun dégât n'atteint le porteur** :
  coup, signature, Feu, éclaboussure, Poison, marque. Ni PV, ni Armure. Gelé, il reste à l'abri ce tour-là.
- **Le reste passe** : on peut le viser ; Vulnérable, Feu, Poison et Gel se posent ; le ricochet repart ;
  une carte de zone frappe les autres normalement. Ni riposte, ni vol de vie.
- **À l'écran** : « À l'abri » sur chaque coup arrêté, un statut 🔒 en tête, l'infobulle de l'intention.

#### Le sac — le Hobgobelin pillard

| Clé | Règle |
|:---|:---|
| `sack` (trait) | L'or volé, le `loot` du porteur, revient au héros. Exige un `steal_gold` |
| `perCoin` (champ d'un `damage`) | Ce que pèse chaque pièce, en % d'un dégât : 50 pour le Larcin (la demie vers le haut), 100 pour le lancer. Relu à chaque instant, compris dans le total annoncé, **jamais mis à l'échelle** |
| `burst_sack` → self | Complément du coup : le sac crève **après** lui, même tout absorbé. La moitié revient, la pièce impaire au héros ; le reste est perdu |

- **À sa mort, tout le sac revient**, avant la récompense. Cet or n'est pas un gain : aucun bonus.
- Un voleur sans `sack`, le Gobelin, garde l'or volé (B57).

#### La phase qui coupe — `cutsIntent`

- Au passage du seuil, l'intention annoncée est **perdue**, quelle qu'elle soit, élan et marque compris ;
  la première de l'`opening` s'annonce à sa place et se joue à la phase ennemie qui suit.
- **Si les ennemis ont commencé à agir, rien n'est coupé** : l'ouverture est l'annonce suivante. Franchi
  par le Feu ou le Poison, au début de la phase ennemie, le seuil coupe, et le coup part dans cette phase.
- Gelé, le porteur perd l'ouverture, comme toute action.

#### La riposte par phase — le Gardien du gouffre

- `"perPhase": [1, 2, 3, 4]` : la dose de la riposte dans chaque phase, la première comprise. Chaque coup
  d'un coup multiple riposte ; absorbé par l'Armure, il riposte aussi ; le Feu et le Poison, non.
- **Le coup qui ouvre un cran prend l'ancienne dose**, celle que l'écran montrait. La fiche dit la
  suivante.
- **Le Feu du Fouet part à la dose annoncée** : un cran ouvert pendant le tour du joueur ne le change qu'à
  l'annonce suivante (B189).

#### `fixed`

Un effet `"fixed": true` garde sa valeur à tout acte : le Feu du Gardien, le +3 des Barreaux.

#### Ce que le héros peut faire du Feu

Le Feu et le Poison du héros frappent à la fin du tour ennemi, et l'Armure qui lui reste les absorbe :
[ADR-148](../_adr/ADR-148-la-fin-du-tour-ennemi.md), [`_rules/04-00`](04-00-alterations-d-etat-statuts.md).

> [!NOTE]
> **Toutes les valeurs sont de départ** : calculées, pas encore jouées. À l'acte 3, la Bête a 198 PV et
> charge à 6 puis 9, + 3 par passage dans la cage ; le Pillard a 217 PV et frappe à 9 ; le Gardien a 198 PV,
> Griffe 6, Fouet 5.
