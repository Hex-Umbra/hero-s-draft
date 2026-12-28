### 2.5.7. La Finale : ses Ombres et son Boss

*Vague 6 du chantier des biomes —
[ADR-155](../_adr/ADR-155-le-boss-final-en-donnee.md) pour le boss,
[ADR-154](../_adr/ADR-154-la-forme-de-la-run-et-sa-fin.md) pour le Vide ; M112 à M120, M134 à M139, M144 et M145 au
[cadrage](../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md) §3, M147 à M165 aux
[décisions en continu](../../docs/chantiers/chantier_biomes/spec/vague_6_finale_decisions_continu.md).*
Comment on y entre : [`_rules/02-1`](02-1-generation-procedurale-de-carte.md) ; la force de ses ennemis :
[`_rules/02-6`](02-6-equilibrage-hybride-budget-de-menace-et-reser.md) §3 bis.

#### Les cinq ombres du Vide

Elles ne vivent que dans le Vide, et elles y sont seules. Chacune répond à **tous** les tiers voulus (M121).

| ID | Nom | PV | Dégâts | Tier | Crit | Intentions | Traits |
|:---|:---|:---:|:---:|:---:|:---:|:---|:---|
| `ronce` | Ronce | 24 | 2 | 1 | 5 % | [damage 2, hits 2] « Fouets » | riposte 20/30/40 % : 1 Poison pour 3 tours |
| `pleureuse` | Pleureuse | 24 | 5 | 2 | 10 % | [damage 5, `weakness` 1 pour 1 tour] « Pleurs », [damage 7] « Lamentation » | — |
| `heaume_vide` | Heaume vide | 42 | 10 | 3 | 15 % | [armor 8 → **allies**] « Pavois », sautée s'il est seul, [damage 10] « Choc » | — |
| `cornu` | Cornu | 56 | 20 | 4 | 15 % | [wind_up → self] « Élan », [damage 20, `burn` 3] « Ruée ardente » | — |
| `noye` | Noyé | 66 | 14 | 5 | 10 % | [damage 14, `freeze` 5] « Étreinte glacée », [damage 16, lifesteal 50 %] « Noyade » | — |

#### Le Premier Héros

`premier_heros`, 50 PV écrits, le seul boss du Vide. À l'acte 6 : 645 PV, des coups de 14, 12 et 35 ; à l'acte 11 :
1 239 PV, 17, 15 et 44. Son cycle est celui des trois signatures du joueur : [damage 6] « Châtiment »,
[damage 5] « Projectile Magique », [damage 15] « Frappe Téméraire ». Quatre seuils : 80, 60, 40 et 20 %.

**Un tour type** : ses invoqués vivent, on ne peut pas le toucher, mais lui frappe, Encore ou Déjà-vu avec lui ;
ils tombent, il est à découvert ; un seuil franchi l'étourdit un tour et rappelle deux ennemis. **Il n'est pas
étourdi à l'ouverture** : il frappe dès le premier tour (M165).

#### Ce que ses clés savent faire

Tout est une donnée, ouverte à un autre ennemi.

| Clé | Règle |
|:---|:---|
| `guarded` (trait) | **Le bouclier.** Rien ne le blesse, ni carte, ni altération, tant qu'un autre ennemi est au combat, réserve comprise. **Les autres ne l'aident pas non plus** : ni soin, ni Puissance, ni Armure (M157) |
| `stopsBlow` (phase) | **Un coup s'arrête au seuil**, le surplus est perdu ; vaut aussi pour le Feu, le Poison et la marque. Les coups suivants de la même carte tombent sur le bouclier |
| `stun` (racine, phase) | **Étourdi**, à l'entrée ou au seuil ; le Premier Héros, aux seuils seulement (M165) : il ne joue pas ce tour-là, et l'attaque coupée revient au réveil. Deux seuils dans un tour n'étourdissent qu'un tour (M163) ; étourdi et gelé, un tour chacun (M148) |
| `call` (racine, phase) : `tier`, `count`, `share` | **L'appel** : des ennemis ordinaires de ce tier naturel, tirés dans les lieux de la boucle, de deux lieux différents, jamais une espèce déjà appelée dans ce combat (M135). Leur force est celle d'un ennemi de ce tier, × `share`. Ni or, ni XP, ni points |
| `rewind` (trait), `acts` | **Le Recommencement**, ci-dessous |

Le boss appelle deux ennemis à l'ouverture, au tier 1, puis deux à chaque seuil, aux tiers 2, 3, 4 et 5, à
25 % de leur force. Un invocateur appelé appelle à son tour.

- **Déjà-vu** : au tour suivant, le joueur retrouve **la main qu'il avait au début de ce tour-ci**. Une carte
  épuisée ou partie est remplacée par la pioche ordinaire.
- **Encore** : l'attaque se rejoue aussitôt.
- Les deux alternent, Déjà-vu d'abord, et l'alternance repart à chaque réveil (M147) : Encore n'a rien à rejouer
  tant qu'il n'a pas frappé.
- **Un étourdissement annule celui qui est annoncé.** Le Gel fait perdre Encore, pas Déjà-vu (M162).

#### Sa mémoire et ses dialogues

Il se souvient d'une run à l'autre. Quatre ouvertures, la première qui convient (M151) : le combat **abandonné**
— quitté une fois commencé, puis repris par « Continuer » —, le **premier retour** après une défaite, le
**secret** ensuite, le **premier combat**. Une cinquième, vaincu. Seule la mort du héros contre lui compte comme
une défaite (M138). « Passer » saute le dialogue, jamais la transformation (M137).

#### Les flashs

Un réglage à trois positions, « Normaux » au départ (M139, M152). **Réduits** : plus de renversement noir et
blanc, les éclats à 30 %. **Désactivés** : aucun saut de lumière. Secousses et durées ne changent pas.

> [!NOTE]
> **Toutes les valeurs sont de départ** (M144, M145). Ce que le banc en dit : Conséquences
> d'[ADR-155](../_adr/ADR-155-le-boss-final-en-donnee.md).
