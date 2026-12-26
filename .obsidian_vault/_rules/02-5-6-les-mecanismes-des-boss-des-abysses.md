### 2.5.6. Les Mécanismes des Boss des Abysses

*Vague 5 du chantier des biomes —
[ADR-151](../_adr/ADR-151-les-cartes-du-heros-retournees-les-boss-des-abysses-en-donnee.md) ; M95 à M99 au
[cadrage](../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md) §3, M104 à M106 aux
[décisions en continu](../../docs/chantiers/chantier_biomes/spec/vague_5_abysses_decisions_continu.md).*
Chacun est une donnée. Qui les porte, et à quelles valeurs : la table de [`_rules/02-5`](02-5-bestiaire.md).

#### La part d'un palier — les trois boss

`share` : un pourcentage, à la racine et par phase, 100 sans la clé. Les trois boss ont 75, puis 100 sous
67 % de leurs PV, puis 125 sous 34 %.

- Elle multiplie les coups, l'Armure et la Puissance donnée, avant le seul arrondi ; ni une durée, ni un
  effet `fixed`, ni les PV max.
- **Le coup annoncé garde la sienne** : un palier franchi ne vaut qu'à l'intention suivante.

#### Une carte devient un geste

Le Reflet et la Tentatrice lisent la même table :

| La carte | Son geste |
|:---|:---|
| blesse, quoi qu'elle fasse d'autre | un coup |
| protège ou soigne, régénérations comprises | de l'Armure pour l'ennemi |
| toute autre | de la Puissance pour l'ennemi |

#### Le miroir — le Reflet

Le trait `mirror` : la mémoire de chaque phase et la valeur des trois gestes. Une seule intention, `reflect`.

- **Il renvoie les dernières cartes du tour qui finit**, deux, puis trois dès 67 %, dans leur ordre, une fois.
  Un Pouvoir et une signature comptent, un écho non.
- **La Puissance vaut pour tous les coups du même reflet**, et de lui seul ; sans coup, elle est perdue. Ni
  critique, ni Puissance du héros.
- **Sans carte jouée, il ne fait rien** : « … il t'observe ». Le premier tour en est toujours un.
- **Gelé, il perd ce qu'il allait renvoyer.**
- Il a la silhouette du héros : `byHeroClass`, une image par classe.

#### Le vol — la Tentatrice

Le trait `theft`. Tours impairs, le **Baiser** : un coup, puis elle vole. Tours pairs, la **Trahison**.

- **Elle prend la dernière carte jouée ce tour qui soit dans la défausse.** Un Pouvoir, une carte épuisée ou
  une signature laissent la place à celle d'avant ; une carte refusée se vole. Rien de joué, rien de volé.
- **La Trahison joue le geste de la carte, × son coût affiché en mana**, au moins 1. Un coup reste un seul
  coup ; la Puissance vaut pour le Baiser suivant. Sans carte, c'est un simple coup.
- **La carte revient dans la défausse** après la Trahison, même gelée ou annulée, à la mort de la Tentatrice
  ou à son départ. Le deck la garde toujours.
- Gelée au Baiser, elle ne vole rien. Un Baiser absorbé vole quand même.

#### La Séduction — la Tentatrice

Le trait `seduction` : une charge à chaque palier, celui de l'entrée compris, donc **10, 20, puis 30 %**, au
plus 100. La chance se tire **à chaque carte ou signature qui blesse**, une fois, écho compris.

| Une fois sur deux | Ce qui se passe |
|:---|:---|
| **le héros refuse** | La carte **n'est pas jouée** : rien n'est payé, ni passif, ni relique, ni Reflet ne la voit. Elle va à la défausse, même si elle s'épuiserait. Une signature part en recharge |
| **le héros se frappe** | La carte **est jouée**, et payée : passifs et reliques répondent. Elle n'est plus qu'un coup sur lui, **75 % des dégâts qu'elle affiche**, une seule fois même sur un groupe, au moins 1. Ni critique, ni autre effet, ni écho. L'Armure absorbe ; il peut en mourir |

Tout finit avec elle.

#### La traversée et l'obole — le Passeur

Le trait `crossing` : le nombre de tours par phase, le prix, et le coup de la rive.

- **Il rame à chaque tour**, un coup léger, et la barque avance d'un cran. **Au dernier, l'autre rive**
  remplace la rame, puis la traversée recommence. Quatre tours, puis trois dès 67 % ; celle qui est
  en cours garde sa longueur.
- **L'obole : finir son tour avec au moins 1 mana.** Il le prend, la barque ne bouge pas, et il ne fait que ramer,
  même si la rive était annoncée. Autant de fois qu'on la paie, jamais plus d'un mana par tour.
- **Elle passe avant tout** : avant la réserve de *Canalisation* et avant les reliques de fin de tour.
- **Gelé ou annulé, il ne rame pas et ne prend rien** ; une rive annoncée le reste.

> [!NOTE]
> **Toutes les valeurs sont de départ** : calculées, pas encore jouées par une personne. À l'acte 5 : le
> Reflet a 384 PV, ses coups 6, 8 puis 10 ; la Tentatrice 352 PV, son Baiser 5, 6 puis 8 ; le Passeur
> 400 PV, sa rame 8, 10 puis 13, sa rive 33, 44 puis 55. Au banc, le Reflet et le Passeur sont les plus doux
> de tous les boss : Conséquences
> d'[ADR-151](../_adr/ADR-151-les-cartes-du-heros-retournees-les-boss-des-abysses-en-donnee.md).
