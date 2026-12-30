### 2.5.2. Les Boss

*Vague 10 du bestiaire, dans `main` depuis le 2026-12-17, fusionnée et taguée `v0.7.0` — [ADR-140](../_adr/ADR-140-les-boss.md), B288 à B318 au
[cadrage](../../docs/possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) §1.35 à §1.37 ; leur
courbe de force, [ADR-143](../_adr/ADR-143-la-difficulte-par-niveau.md) ; le lieu d'un acte,
[ADR-144](../_adr/ADR-144-le-biome-donnee-de-la-run.md).* Qui
porte quoi, et à quelles valeurs : la table de [`_rules/02-5`](02-5-bestiaire.md). Le langage des
intentions et les phases d'un ennemi ordinaire : [`_rules/02-5-1`](02-5-1-mecanismes-des-ennemis.md).

> [!IMPORTANT]
> **Un boss habite un lieu, et un lieu a ses boss.** `"boss": "forest"` dans `enemy.json` : le lieu doit
> exister, `head.png` est exigé, `tier` et `place` sont refusés. **Un lieu sans boss fait échouer le
> chargement.** Un boss ne se croise qu'au bout d'un acte ; un ennemi `"summonedOnly": true` (la Couvée,
> les os du Roi exhumé, les têtes du Cerbère) n'entre qu'invoqué, par une chute ou à la place de son porteur. Les combats ordinaires et d'élite ne tirent ni
> l'un ni l'autre.

#### Le choix sur la carte

- À la génération de la carte, les boss du lieu de l'acte sont mélangés et posés **un par nœud** du dernier étage ;
  s'il y en a moins que de nœuds, chacun paraît une fois avant tout doublon (B306). Le nom se garde avec
  la carte, sauvegarde comprise. Sans lien avec la récompense du nœud.
- **La tête du boss tient lieu d'icône** (B314) : 84 px, 102 au survol, à pleine opacité dès le début de
  l'acte ; l'anneau seul dit si le nœud est atteignable. La récompense est une pastille à côté ;
  l'infobulle nomme le boss, au survol de la souris aussi.
- Un nœud sans nom, ou au nom inconnu, tire dans la réserve du lieu à
  l'entrée du combat, et garde son ancienne icône.

#### La force d'un boss

- **m = (niveau de l'acte + acte) / 2, sans tier, nœud ni promotion** (M29) ; PV et Armure × **m^1,5**,
  coups × **√m**. Le niveau se lit en [`_rules/02-6`](02-6-equilibrage-hybride-budget-de-menace-et-reser.md)
  §1 ; poids, diviseur et exposants sont des données de départ (`encounters.json`, bloc `boss`). Ni bonus de
  PV, ni ratio d'attaque. Les autres effets suivent leur famille
  ([`_rules/03-3`](03-3-pipeline-de-degats-centralise.md)) ; k se lit à l'acte même : 0 aux actes
  1 à 5, 1 aux actes 6 à 10. Un montant de départ se lit donc à l'acte 1.

  | Acte | 1 | 3 | 5 | 8 |
  |:---|---:|---:|---:|---:|
  | m | 1 | 2,5 | 4 | 5,5 |
  | PV de la Mère (120 écrits) | 120 | 474 | 960 | 1 548 |
  | Sa Morsure (12 écrits) | 12 | 19 | 24 | 28 |

- **Un boss a la même force à l'acte 5 et à l'acte 6** : la boucle recommence, le niveau recule d'un cran
  quand l'acte avance d'un.

- **Ses petits suivent la même courbe**, depuis leurs propres valeurs écrites chez le boss (`maxHp`,
  `attack`), et non celles de leur fiche. Ils se lisent comme des ennemis ordinaires : Gel à 3 points, riposte
  au taux le plus bas (B296, B317). Le boss, lui, gèle à 6.
- Il porte seul la récompense du nœud ([`_rules/02-6`](02-6-equilibrage-hybride-budget-de-menace-et-reser.md)
  §12) ; un petit ne rapporte rien. Le combat finit quand **tous** sont morts.

#### Ce que ses phases savent faire

Tout ce qui suit est une donnée, ouverte à un ennemi ordinaire sauf mention.

| Clé | Règle |
|:---|:---|
| `onEnter` (phase) | Au seuil franchi, l'ennemi nommé entre contre son porteur, aussitôt ; il agit à la phase ennemie suivante. Deux seuils d'un coup : les deux entrent. Rien si le porteur meurt du coup, si le combat est fini, ou à six ennemis. **Il ne subit rien de la carte qui l'a détaché** (B316) |
| `opening` (phase) | Une ouverture jouée une fois, avant la liste de la phase |
| `when` (phase) | Deux phases **sœurs** au même seuil : `has_minion`, puis `no_minion`. Choisie au passage ; la première cède à la seconde si ses petits meurent avant que l'ouverture ne soit annoncée |
| `skipUnless: can_summon` (intention) | L'intention d'un cycle est sautée quand elle ne peut rien : la Mère ne perd pas de tour à pondre une troisième Couvée |
| `afterTurns`, `becomes` (dernière phase) | **L'éclosion**, refusée sur un boss — ci-dessous |
| `countdown` → self | Le compte à rebours de l'éclosion, seul dans son intention |
| `devour` → ally | **Le Festin** — ci-dessous |
| `needs: armor` (intention) | **Le coup annulé** — ci-dessous |

- **L'éclosion** (B293 à B296, B318). Après `afterTurns` tours joués, l'ennemi devient `enemyId` : même
  place, mêmes statuts et charges, pleins PV, aux valeurs écrites × la part de sa version — 100, 80 puis
  60 % pour 5, 4 et 3 œufs. **Un tour gelé ne compte pas.**
- **Le Festin** (B297, B298, B311, B312). Il vise le plus fort des petits **de son porteur**, lui prend
  ses PV courants et le retire. Ce n'est pas une mort : ni *Frénésie*, ni relique. Si tous les petits
  meurent après l'annonce, le tour est perdu et la colère prend la suite ; **gelée à ce tour**, la Mère
  perd le Festin et reprend par la Ponte, sans colère, même si ses petits meurent ce tour-là.
- **Le coup annulé** (B303, B310, B315). L'intention ne part que s'il reste de l'Armure à son porteur
  **à la fin du tour du joueur**. Toute l'Armure brisée : l'action est perdue, « L'écorce cède ! »
  flotte, la pastille reste, grise et barrée. Entamée ou percée, le coup part. Annoncée sans Armure
  (l'Écorce gelée), elle naît barrée, sans texte.

L'enterrement, le glas, la chute et `keepStep` : [`_rules/02-5-3`](02-5-3-les-mecanismes-des-boss-du-cimetiere.md) ;
l'abri, le sac, la phase qui coupe et la riposte par phase :
[`_rules/02-5-4`](02-5-4-les-mecanismes-des-boss-du-donjon.md) ; les têtes, la loi et les Contrats :
[`_rules/02-5-5`](02-5-5-les-mecanismes-des-boss-des-enfers.md) ; la part d'un palier, le miroir, le vol, la Séduction et
la traversée : [`_rules/02-5-6`](02-5-6-les-mecanismes-des-boss-des-abysses.md) ; le bouclier, le coup arrêté,
l'étourdissement, l'appel et le Recommencement : [`_rules/02-5-7`](02-5-7-la-finale-ses-ombres-et-son-boss.md).

#### Les trois boss de la forêt

- **La Mère des araignées** : une course contre l'éclosion. Elle pond des Couvées, deux au plus. Sous
  50 %, une fois : 🍖 le Festin s'il lui reste un petit, sinon 💢 la Morsure furieuse ; puis son cycle
  reprend.
- **Le Roi des slimes** : il se divise. À 75, 50 et 25 %, un slime d'orage, de givre puis de braise se
  détache, et le Roi perd le coup de cet élément. Sous 25 %, 👑 il se dresse, puis l'Écrasement royal.
- **Le Seigneur cornu** : seul, autour de son Écorce. Sa Ramure ne part que s'il garde de l'Armure. Sous
  50 %, 🌲 plus de Griffes, et l'Écorce frappe en le couvrant.

#### Les trois boss du Cimetière

- **Le Fossoyeur** : il vole des cartes. Jouer la carte marquée la sauve ; le frapper fort en un tour en
  déterre une. Sous 50 %, son Coup de pelle pèse de chaque carte qu'il garde.
- **Le Sonneur de glas** : il punit les tours longs. Dix cartes jouées, huit sous 50 %, et sa cloche frappe
  aussitôt. Le compte se garde d'un tour à l'autre : c'est le joueur qui choisit quand il tombe.
- **Le Roi exhumé** : à terre, il n'est que trois os. Les briser tous le vainc ; sinon il se relève, plus
  faible de chaque os brisé.

#### Les trois boss du Donjon

- **La Bête en cage** : on ne la touche que cage ouverte, et chaque passage dans la cage la renforce. À 50 %,
  la cage cède : elle ne s'abrite plus, et charge deux fois par tour, puis trois sous 25 %.
- **Le Hobgobelin pillard** : son sac pèse de l'or qu'il vole. À 50 %, il le lance aussitôt, à la place de
  ce qu'il annonçait. Le vaincre rend ce que le sac contient.
- **Le Gardien du gouffre** : chaque coup qu'il reçoit pose du Feu au héros, de plus en plus à 75, 50 et
  25 %. L'Armure gardée absorbe ce Feu à la fin du tour ennemi.

#### Les trois boss des Enfers

- **Le Cerbère** : trois têtes, trois cibles, dans l'ordre du joueur. La Mordeuse frappe fort, la Veilleuse
  couvre les autres, la Hurleuse les renforce ; chacune tranchée enrage celles qui restent.
- **Le Juge des damnés** : il interdit les Attaques un tour, les Compétences le suivant. On peut désobéir :
  chaque faute alourdit sa Sentence, le double sous 50 %. Sans faute, il devient vulnérable.
- **Le Marchand d'âmes** : un tour sur deux, il tend un Contrat, un avantage contre des PV à chaque tour.
  Refusé, il le signe pour lui. Sous 50 %, il en tend un à chaque tour.

#### Les trois boss des Abysses

Tous trois durcissent en trois paliers, sous 67 puis 34 % de leurs PV.

- **Le Reflet** : il renvoie les dernières cartes du tour, deux puis trois. L'ordre des cartes compte ;
  finir par autre chose qu'une attaque l'adoucit.
- **La Tentatrice** : un tour elle vole la dernière carte jouée, le suivant elle la retourne contre le
  héros. À chaque palier, les attaques risquent davantage d'être refusées, ou de se retourner.
- **Le Passeur** : il rame vers l'autre rive, où son coup est terrible. Garder un mana à la fin du tour
  retient la barque.

#### Le boss final

**Le Premier Héros** garde le Vide, seul à son sommet : intouchable tant qu'un autre ennemi vit, il rappelle deux
ennemis à chaque seuil, rejoue son attaque et rend au joueur sa main. Le vaincre gagne la run, sans récompense, et
**le héros vainqueur prend sa place** aux runs suivantes, avec le même combat ([ADR-156](../_adr/ADR-156-le-heros-vainqueur-devenu-boss.md)) —
[`_rules/02-5-7`](02-5-7-la-finale-ses-ombres-et-son-boss.md).

#### À l'écran

- **Le boss ne bouge pas** (B299) : au centre, ses petits de part et d'autre ; l'arc glisse en 0,3 s.
- **Sa barre est en haut, au milieu** (B292, B309) : son nom au-dessus, les PV et les encoches des seuils
  encore devant, l'Armure en voile et en tête des statuts, quatre statuts puis « +N » ; l'intention au
  bout. Pas de marque de tier. À l'étroit, la barre raccourcit, puis passe en bloc réduit.
- Un petit garde sa pile au-dessus de la tête. Aucun effet animé neuf (B291).

> [!NOTE]
> **Toutes les valeurs sont de départ** (B308) : calculées, pas encore jouées. Ce que la vague laisse
> ouvert : Conséquences d'[ADR-140](../_adr/ADR-140-les-boss.md).
