### 2.5.3. Les Mécanismes des Boss du Cimetière

*Vague 2 du chantier des biomes — [ADR-145](../_adr/ADR-145-les-mecanismes-de-boss-portes-par-la-donnee.md) ;
M41 à M44, M46 et M49 au [cadrage](../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md)
§3, C1 à C47 au [fichier de lot](../../docs/chantiers/chantier_biomes/spec/vague_2_cimetiere_lourd_spec.md).*
Trois mécanismes, chacun une donnée que tout ennemi peut porter. Qui les porte, et à quelles valeurs : la
table de [`_rules/02-5`](02-5-bestiaire.md). Le choix d'un boss, sa force, ses phases :
[`_rules/02-5-2`](02-5-2-les-boss.md).

#### L'enterrement — le Fossoyeur

| Clé | Règle |
|:---|:---|
| `bury` → hero, `value`, `max` | Complément d'un coup : il enterre la carte marquée ; `max` cartes dans la fosse au plus |
| `perBuried` (champ d'un `damage`) | Ce que chaque carte enterrée ajoute au coup, relu à chaque instant |
| `unearth` (trait), `value` | Le seuil du déterrement |

- **La marque.** Au début du tour du joueur, **la pioche finie**, si l'intention annoncée enterre et qu'il
  reste une place : une carte de la main au hasard, Statut compris. À l'ouverture du combat aussi.
- **La sauver** : la jouer, la défausser ou l'épuiser. Toute sortie de la main avant la fin du tour compte.
- **Sinon elle est enterrée** quand le coup part : prise dans la défausse où la fin du tour l'a mise, ou dans
  la pioche ou la main si un remélange l'a emportée. Gelé, le porteur n'enterre rien.
- **Déterrer.** Le compte du tour est ce que le porteur perd, **PV et Armure, pendant le tour du joueur**,
  quelle qu'en soit la source ; jamais plus que ce qu'il avait. Le Feu et le Poison agissent pendant la
  phase ennemie : ils ne comptent pas. Au seuil, **la dernière enterrée revient en main**, ou dans la
  défausse si la main est pleine ; une fois par tour. Elle n'est pas marquée ce tour-là.
- **Une seule fosse par combat**, celle du premier porteur ; un second frappe sans enterrer. À la mort du
  porteur, si le combat continue, elle se vide dans la défausse. Le deck de la run n'est jamais touché.
- **L'annonce** : « Puis enterre la carte marquée » ; « La fosse est pleine : il ne fait que frapper » ;
  « Aucune carte marquée », la pastille alors grise.

#### Le glas — le Sonneur de glas

`{ "type": "toll", "every": [10, 8], "effects": [ … ] }` : un trait, un seuil par phase, la première
comprise, et le coup qu'il porte.

- **Le compte** monte d'un à chaque carte **et à chaque signature** jouée, à 0 mana comprise ; un effet
  répété compte une fois. Il se garde d'un tour à l'autre.
- **Au seuil, le glas sonne aussitôt, pendant le tour du joueur**, une fois la carte entièrement résolue :
  l'Armure qu'elle donne protège déjà. Le seuil est celui affiché **avant** la carte, même si elle fait
  passer le boss de phase.
- C'est **un coup d'ennemi comme un autre** : Armure, Faiblesse et Vulnérable comptent, *Ferveur* en est
  nourrie, il peut tuer. Gelé, le boss sonne quand même.
- Puis le compte revient à 0 et **la cloche se tait jusqu'au tour suivant du joueur**.
- Si la carte tue le porteur ou finit le combat, rien ne sonne.

#### La chute — le Roi exhumé

`"collapse": { "afterTurns": 2, "share": 50, "pieces": [ … ], … }`.

- **À 0 PV la première fois, il tombe : il n'est pas vaincu.** Ni XP, ni or, ni relique, ni passif de mort,
  quelle que soit la cause. Ses statuts, ses charges et son Armure sont perdus, les dégâts en trop aussi.
- **Ses pièces prennent sa place** : des espèces `summonedOnly` sans `intents`, à sa force. Elles n'agissent
  pas et ne rapportent rien. La carte qui l'a fait tomber ne les touche pas ; la limite de six ennemis ne
  les refuse pas. Aucune n'est visée d'office.
- **Toutes brisées, il est vaincu aussitôt**, une seule fois, avec une seule récompense.
- **Sinon il se relève** à la fin de la phase ennemie, après le reste du tour de la chute et `afterTurns`
  tours entiers ; le sablier compte 2, 2, 1. Les pièces debout partent. Il ne retombe plus.
- **Ce que coûte une pièce brisée**, dit par la donnée : `brokenShare`, la part de ses PV max au relèvement
  à la place de `share` (le crâne : 25 % au lieu de 50) ; `brokenAttack`, la part de ses coups (l'épée :
  50 %). **`armor`** s'y gagne à l'inverse : la pièce **debout** lui rend cette Armure au relèvement, puis à
  chaque fin de phase ennemie (les côtes).
- Les PV des pièces et l'Armure des côtes suivent la famille PV du boss.
- **Plateau vide n'est pas victoire** tant qu'un ennemi est tombé. Une chute ne libère aucune place pour la
  réserve.

#### `keepStep`

Une phase qui le porte garde le pas du cycle au passage, au lieu de le remettre à 0 : les coups changent de
force, pas d'ordre. Le Fossoyeur et le Sonneur l'ont, les boss de la Forêt non. Exigé d'un cycle de même
longueur que le précédent, sans `opening`.

#### L'ordre

- **Après une carte ou une signature** : la marque d'une carte partie tombe ; passifs ; reliques ; morts,
  chutes et rage ; faute contre une loi ([`_rules/02-5-5`](02-5-5-les-mecanismes-des-boss-des-enfers.md)) ;
  déterrement ; glas.
- **À la fin de la phase ennemie**, si le combat n'est pas déjà gagné — un dernier os brûlé pendant cette
  phase le gagne — : le relèvement ; l'éclosion ; l'Armure des côtes ; les cloches reprennent ; les
  intentions ; puis le tour du joueur, sa pioche, la marque, et le Contrat tendu.

#### À l'écran

- **La fosse**, à gauche du plateau : ses trous, les cartes qui y dorment, la jauge « à déterrer » pendant
  le tour du joueur. La carte marquée porte son sceau en main.
- **Le compte de la cloche** est posé sur elle : un point par carte, en rouge quand la prochaine la fait
  sonner ; « se tait » ensuite. La cloche balance quand elle sonne.
- **Les pièces** sont en rangée au centre, hors de l'arc, chacune sous son nom et sa barre ; brisée, elle
  reste en gris. Le sablier dit les tours avant le relèvement.
- **Les cris** paraissent au milieu du plateau, et la récompense attend 1,2 s après le dernier coup.
  Architecture : [`_patterns/05-14`](../_patterns/05-14-la-fosse-la-cloche-et-la-chute.md).

> [!NOTE]
> **Toutes les valeurs sont de départ** : calculées, pas encore jouées. À l'acte 2, le Coup de pelle vaut
> 20, et sous 50 % 7 de plus par carte enterrée ; le seuil du déterrement est 34, le glas 25 ; le Roi a
> 119 PV et se relève à 60, ou 30 sans son crâne, avec 11 d'Armure par tour.
