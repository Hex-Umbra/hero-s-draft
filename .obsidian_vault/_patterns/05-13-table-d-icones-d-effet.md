### 5.13. Table d'Icônes d'Effet — `EffectIconTable`, `EffectKind` et `effect_style`

Une seule table dit l'icône et la couleur de chaque **sorte d'effet** en combat : la bande et la
liste de la tuile de signature, les puces d'évolution, le panneau des statuts du héros et celui du
tutoriel. Vague 5, fusionnée dans `main` le 2026-11-09 — réponse P-6 (a),
[ADR-114](../_adr/ADR-114-les-evolutions-de-signature.md) D6. Le document et ses dix-huit sortes — `status:mana_regen` ajoutée par la vague 6
([ADR-116](../_adr/ADR-116-canalisation-une-banque-de-mana.md)), à l'icône et à la couleur de
`gain_mana`, comme `status:might_regen` reprend celles de `status:might` ; `status:hp_regen` par la
vague 8, sur sa branche ([ADR-118](../_adr/ADR-118-la-tranche-3-carte-de-degats-marque-et-source-de-vie.md)),
au cœur rose du `heal` (`favorite_rounded`, `pinkAccent`) — le Vol de vie, absent de la table, garde
son cœur rouge au panneau ; 18 re-comptées le 2026-11-18 (`grep -c '"icon"' assets/data/effect_icons.json`) :
[`_rules/07-00`](../_rules/07-00-architecture-des-donnees.md) §7.1.

**Depuis la vague 4 bis du bestiaire** (sur la branche `feat/v0.6.4-bestiaire-tier-1`,
[ADR-128](../_adr/ADR-128-l-ecran-de-selection-du-heros.md)), **un passif nomme aussi son icône** dans le
même vocabulaire : le champ `icon` de `assets/data/passives/<id>.json`, exigé, traduit par `effectIcons`,
qui gagne sept noms (B156) ; la carte de passif de la sélection du héros le lit. **L'icône d'une
signature** dans le tableau de cet écran est celle de la sorte de son premier effet, par `EffectKind.of`
et `effectVisualsOf` — jamais par `effect.type` (B163). Les icônes de la pastille « quand » ne sont
pas dans la table : un `switch` sur `RelicTrigger`, `passiveTriggerIcon` (`passive_card.dart`).

> [!IMPORTANT]
> **La donnée nomme, l'interface traduit.** `assets/data/effect_icons.json` porte des **noms**
> (`"hardware_rounded"`, `"redAccent"`) ; seul `lib/ui/widgets/effect_style.dart` les traduit en
> `IconData` et `Color`. La couche données ne connaît ni Flutter ni Material, comme pour les runes
> (`rune_style.dart`, [`_patterns/10-00`](10-00-architecture-du-systeme-de-forge-et-de-fusion.md)).

#### 5.13.1. Les pièces

| Pièce | Fichier | Rôle |
|:---|:---|:---|
| `EffectKind` | `lib/models/data/effect_kind.dart` | **La seule écriture du vocabulaire** : `of(effect)` rend `status:<statusId>` pour un `apply_status`, son type sinon ; `isKind(key)` vrai pour `damage`, `armor`, `heal`, `draw`, `gain_mana`, `crit`, `target:allEnemies` ou `status:<id>` en `snake_case` |
| `EffectIconTable` / `EffectIconEntry` | `lib/models/data/effect_icon_table.dart` | Le document chargé : `entryOf(kind)`, `kinds` ; `fromJson` refuse, en nommant la clé, une sorte inconnue (`apply_status` nu compris), une valeur qui n'est pas un objet à `icon` et `color` non vides, une clé de trop. `EffectIconTable.empty()` sert de défaut aux widgets et aux registres de test |
| `effectIcons`, `effectColors` | `lib/ui/widgets/effect_style.dart` | Les deux tables de traduction, partagées avec les icônes d'évolution (`EvolutionIcon`, l'anneau d'une majeure) et, depuis la vague 4 bis, l'icône d'un passif |
| `effectVisualsOf(table, kind)` | même fichier | L'icône et la couleur d'une sorte ; un nom inconnu ou une sorte absente retombent sur `Icons.help_outline` et le gris |
| `effectVisualsOrNull(table, kind)` | même fichier | `null` pour une sorte absente : le panneau des statuts garde alors son icône d'aujourd'hui (`metallicize`, `lifesteal`), jamais l'icône d'aide |

#### 5.13.2. Le chemin de la table

`loadGameDataRegistry` la charge par `GameDataLoader.loadDocument`, sa faute accumulée avec celles
des entités ([`_patterns/17-00`](17-00-chargeur-de-donnees-generique-et-motifs-de-che.md) §17.7) ;
le registre la porte en `effectIcons`, `EffectIconTable.empty()` par défaut. `GameScreen` la lit
dans le registre et la passe à `SignatureBar` et à `CombatSidePanels`, qui la passe à
`StatusEffectsPanel` ; le panneau des éléments du tutoriel la lit sur `engine.data`. *Depuis la mise en scène* (vague 3 bis, [ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)),
ces trois widgets disparaissent : `GameScreen` la passe au détail d'une signature (`SignatureDetail`)
et la clôt dans `effectVisuals`, la fonction qu'il donne à `HerosDraftGame` pour l'icône d'un médaillon —
Flame ne lit rien de `lib/ui/`. **Aucun widget
ne lit le registre lui-même** : la table descend par paramètre, comme les autres données de combat.

#### 5.13.3. Ce qui garde l'alignement

| Garde | Ce qu'il rend impossible |
|:---|:---|
| `test/unit/effect_icon_table_test.dart` | Une sorte mal formée acceptée, une faute non nommée |
| `test/unit/referential_integrity_test.dart` | Un nom d'icône ou de couleur livré absent de `effectIcons` / `effectColors` — d'une évolution, d'une sorte ou, depuis la vague 4 bis, d'un passif ; une entrée de `effectIcons` qu'aucun des trois n'emploie ; un `status:<id>` que `EffectResolver.createStatus` ne fabrique pas **et qui n'est pas une charge du catalogue** — `status:burn`, `status:freeze`, `status:shock` depuis la vague 7 ([ADR-117](../_adr/ADR-117-les-charges-elementaires.md)), chaque charge devant avoir son entrée ; **une sorte que les faces des cartes dessinent autrement** — Flutter (`getEffectVisuals`, `ui_card_helpers.dart`) et Flame (`CardTextRenderer.getEffectVisuals`) comparés au document, P-6 (a) |

> [!NOTE]
> **Quatre jeux d'icônes subsistent à côté de la table** : les faces des cartes, qui gardent leur
> propre code mais doivent rester égales au document ; **les émojis des statuts** —
> `statusEmoji` (`lib/game/systems/status_readout.dart`, pur depuis la vague 1 du bestiaire, sur la
> branche `feat/v0.6.1-interface-des-ennemis` ; `status_indicator.dart` avant), lus par les
> languettes des ennemis **et du héros**, la fiche d'un ennemi et le « +N 🔥 » de la vague du Feu ;
> `mana_regen` 💎 et `hp_regen` 💖 (B41) ; **les pastilles des intentions** (`IntentPips`,
> `lib/ui/widgets/hud/intent_pips.dart`, déménagé dans `lib/game/systems/intent_texts.dart` sur la branche de
> la mise en scène, lu par Flame et par Flutter), qui gardent leurs icônes et couleurs propres — le
> bouclier `Icons.shield` de la Défense, la flèche montante violette de la Puissance (B31) — et ne
> lisent pas la table ([ADR-121](../_adr/ADR-121-l-interface-des-ennemis-en-combat.md)) ; depuis
> la vague du langage des intentions, sur sa branche, **une pastille par effet**, dans l'ordre des
> effets, son icône et sa couleur lues sur le genre de l'effet (`IntentKind`), toujours pas sur la
> table ([ADR-124](../_adr/ADR-124-le-langage-des-intentions.md)) ; depuis la vague 4, sur sa branche
> ([ADR-127](../_adr/ADR-127-les-mecanismes-du-tier-1.md)), **le complément d'un coup** prend
> l'icône et la couleur de `status:<id>` de la table — Poison, Gel, Feu, Foudre —, recopiées en Dart
> dans `IntentPips.followVisuals` parce que `lib/game/systems/` ne lit pas le convertisseur de
> `lib/ui/`, **et un test les compare à la table** ; le vol de vie (`favorite_rounded` vert) et le
> larcin (`paid_rounded` or) n'y ont pas d'entrée ; l'icône de la rune
> *Précis*, qui reprend le Vulnérable des cartes (`gps_fixed_rounded`) quand le critique de la
> table est `flare_rounded`. Passer les faces, les émojis et *Précis* sur le document est la ligne
> P-55 de `docs/ROADMAP.md`.
