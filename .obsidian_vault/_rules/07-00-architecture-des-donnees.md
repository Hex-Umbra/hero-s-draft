## 7. Architecture des Données (100% Data-Driven)

> [!IMPORTANT]
> **Une entité, un fichier, et le répertoire porte l'appartenance.** Le nom du fichier **est**
> l'`id`. Une signature rangée sous `classes/paladin/skills/` *est* une signature du paladin —
> le chargeur l'injecte depuis le chemin, et un JSON qui déclarerait `heroClass` échoue au
> chargement ; une carte qui déclarerait `heroClass`, `category` ou `passive` aussi — le dossier
> `cards/<passif>/` injecte le passif d'une carte de lot ([ADR-112](../_adr/ADR-112-forme-c-un-lot-de-cartes-par-passif.md), vague 5). Voir
> [ADR-086](../_adr/ADR-086-autorite-du-repertoire-avec-expiration-de-la-toler.md), complété par
> [ADR-109](../_adr/ADR-109-signatures-hors-du-deck.md) (branche de la vague 4).

### 7.1. Structure de `assets/data/`

```
assets/data/
├── audio.json, patch_notes.json,   # à plat : documents de configuration, pas des catalogues
│   xp_curve.json, effect_icons.json,
│   encounters.json                 # les règles des rencontres, la boucle des biomes et la finale
├── cards/<id>.json                 # cartes neutres ; idem relics/, events/,
│                                   #   forge_upgrades/, passives/, level_up_rewards/, charges/
├── cards/<passif>/<id>.json        # cartes de lot : le dossier est le passif (vague 5) ;
│                                   #   neuf dossiers depuis la vague 8
├── classes/<id>/{class.json, <id>.png, combat.png, combat_shadow.png, skills/<id>.json}
├── enemies/<id>/{enemy.json, sprite.png, sprite_shadow.png}   # un boss ajoute head.png ; une pièce qui
│                                   #   balance, sprite_swing.png et sprite_still.png ; un ennemi mis en scène,
│                                   #   scenes/scenes.json et ses planches .webp ; un héros vainqueur, taken.png
├── tier_marks/tier_<n>.png         # les marques de tier, lues dans le manifeste, sans JSON
└── locations/<id>/{location.json, combat.png}   # un lieu : ses noms, son décor de combat, son portail ;
                                    #   un décor par calques ajoute pieces/
```

Les ombres (`shadowPath`, `combatShadow`) et `combatSprite` sont obligatoires, et un ennemi dont le tier
n'a pas de marque est refusé au chargement
([ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)).
Le 2026-12-03, une classe gagne un `portrait.png` optionnel (`portraitSprite`, le héros de face pour les
menus quand `combat.png` le montre de dos — [`_rules/02-2`](02-2-systeme-de-heros.md)).
Depuis la vague 6 du bestiaire, sur sa branche, un dossier d'ennemi peut porter un second sprite et son
ombre pour une phase (`gargouille_animee/sprite_eveil.png`, `sprite_eveil_shadow.png`), nommés par les
chemins `spritePath`/`shadowPath` de la phase — [`_rules/02-5`](02-5-bestiaire.md),
[ADR-131](../_adr/ADR-131-les-phases-d-un-ennemi.md).
**Depuis la vague 10** ([ADR-140](../_adr/ADR-140-les-boss.md)), un boss nomme son lieu
(`"boss": "forest"`), sans `tier` ni `place`, et porte `head.png` (`headPath`, refusé ailleurs) ; un lieu
sans boss fait échouer le chargement. Un ennemi peut dire `summonedOnly` et `feminine_fr`, l'accord de son
nom dans les phrases françaises. **Les clés des boss du Cimetière**
([ADR-145](../_adr/ADR-145-les-mecanismes-de-boss-portes-par-la-donnee.md)) : `collapse`, dont les pièces
sont des `summonedOnly` sans `intents` — les seuls ennemis à pouvoir les omettre — ; `keepStep` d'une phase ;
`swingPath` et `stillPath`, l'un jamais sans l'autre. **Depuis le Donjon**
([ADR-147](../_adr/ADR-147-l-abri-le-sac-et-la-porte-les-boss-du-donjon-en-donnee.md)) : `facing`, le sens
du dessin, et `pieces`, des images à part que la donnée nomme
([`_patterns/05-15`](../_patterns/05-15-le-regard-et-les-pieces-d-un-ennemi.md)) ; `cutsIntent` d'une phase ;
`shelter` d'une intention. **Depuis les Enfers**
([ADR-149](../_adr/ADR-149-les-tetes-la-loi-et-les-contrats-les-boss-des-enfers-en-donnee.md)) : `parts`,
dont le porteur n'écrit rien de son combat et dont les membres sont des `summonedOnly` complets, leurs images
au cadre de la sienne ; `forbids`, `innocent` et `offers` d'une intention ; le trait `contracts`, qui nomme
trois images par Contrat. **Depuis les Abysses**
([ADR-151](../_adr/ADR-151-les-cartes-du-heros-retournees-les-boss-des-abysses-en-donnee.md), [ADR-152](../_adr/ADR-152-le-decor-anime-les-animations-reduites-et-l-allure-par-classe.md)) :
`share`, à la racine et par phase ; les traits `mirror`, `theft`, `seduction` et `crossing`
([`_rules/02-5-6`](02-5-6-les-mecanismes-des-boss-des-abysses.md)) ; `byHeroClass`, les images de chaque classe
du jeu, qui exclut celles de la racine et des phases, et `vortexPath`, posée sur le corps. **Depuis la finale**
([ADR-155](../_adr/ADR-155-le-boss-final-en-donnee.md), [`_rules/02-5-7`](02-5-7-la-finale-ses-ombres-et-son-boss.md)) : les traits
`guarded` et `rewind` ; `stun` et `call`, à la racine et par phase ; `stopsBlow` d'une phase ; `scene` d'une
intention ; `dialogues`, cinq situations en deux langues. `facing` et des scènes s'excluent. **Depuis les héros
vainqueurs** ([ADR-156](../_adr/ADR-156-le-heros-vainqueur-devenu-boss.md)) : `heirOf`, la classe dont ce boss est le
héros vainqueur, et `taken`, son image au moment où les fils le prennent (`path`) et leurs sept attaches (`threads`,
en fractions de l'image), l'un jamais sans l'autre ; `from`, à la racine de `scenes.json`, l'ennemi à qui il
emprunte ses moments absents. **Une classe neuve doit apporter son héritier.**

> [!NOTE]
> **Les lieux** ([ADR-144](../_adr/ADR-144-le-biome-donnee-de-la-run.md)) : `location.json` porte `name_fr` et
> `name_en`, l'`id`, et au besoin `animations`, la boucle d'une planche `combat_anim.png`
> ([ADR-152](../_adr/ADR-152-le-decor-anime-les-animations-reduites-et-l-allure-par-classe.md)) ; plusieurs lieux sont admis. **Ajouter un biome** : son dossier, au moins
> un boss qui le nomme, son id dans les `locations` de ses ennemis et dans `loop.order` d'`encounters.json`
> ([ADR-153](../_adr/ADR-153-chaque-biome-a-son-lieu.md)) — avec son `portal` et ses pièces du décor du Vide ([ADR-154](../_adr/ADR-154-la-forme-de-la-run-et-sa-fin.md)) — tout ensemble, le chargement refuse un état intermédiaire. Le lieu de la finale est nommé par `finale.location`, hors de l'ordre. La marche, pas à pas : le
> [README du chantier](../../docs/chantiers/chantier_biomes/README.md), §6.4. Mécanisme :
> [`_patterns/17-00`](../_patterns/17-00-chargeur-de-donnees-generique-et-motifs-de-che.md) §17.8.

**Un fichier est éclaté s'il est un catalogue d'entités interchangeables ; il reste à plat
s'il est un document de configuration unique** — [ADR-085](../_adr/ADR-085-regle-de-partage-catalogue-configuration.md).
`audio.json` est une table de résolution dont les entrées n'ont de sens que les unes par
rapport aux autres ; dans `patch_notes.json`, l'ordre du tableau **est** la sémantique
(index 0 = version courante) et six consommateurs hors du jeu en dépendent. **`xp_curve.json`**
(vague 3, fusionnée dans `main` le 2026-10-04 —
[ADR-107](../_adr/ADR-107-trouvaille-et-progression.md)) porte une seule table,
`xpPerLevelByAct` — le prix d'un niveau par acte ([`_rules/06-00`](06-00-economie-de-jeu.md)
§6.5) —, lue par `XpCurveData` (`lib/models/data/xp_curve_data.dart`) : une liste non vide
d'entiers d'au moins 1, refusée sinon. Comme `audio.json`, elle n'a ni id ni dossier et reste hors
de l'éditeur de contenu ; **à sa différence, son absence ou sa faute fait échouer le démarrage**,
avec les fautes des entités.

**`encounters.json`** (vague 7 du bestiaire, dans `main` depuis le 2026-12-09 —
[ADR-134](../_adr/ADR-134-le-moteur-de-la-difficulte.md), schéma refait par
[ADR-136](../_adr/ADR-136-la-difficulte-sans-budget.md) puis
[ADR-143](../_adr/ADR-143-la-difficulte-par-niveau.md)) porte **les règles des rencontres** : l'ordre des
biomes de la boucle (`loop`), le niveau de chaque place (`levels`), les parts de
tiers (`tierTable`), le décalage de l'élite (`elite`), la part tirée de partout (`everywhere`), les poids de
la force (`strength`), la hausse par tier gravi (`promotion`), les actes des crans (`softSteps`), les multiplicateurs de nœud du m (`nodeMultipliers`), les ratios d'attaque
(`attackRatios`), l'amortissement (`damping`), le bonus de PV (`hpBonus`), le nombre de places
(`places`), le champion et le déroulé de sa sélection (`champion`, `champion.reveal`), la force et les
exposants des boss (`boss`), la table de
récompense, ses multiplicateurs de nœud et ses taux (`reward`), et la table des familles d'effets
(`families`), et, au besoin, la finale (`finale` : son lieu, son niveau, son sommet, son plafond de tier, les
points du score — [ADR-154](../_adr/ADR-154-la-forme-de-la-run-et-sa-fin.md)) — règles : [`_rules/02-6`](02-6-equilibrage-hybride-budget-de-menace-et-reser.md). Lu par
`EncounterRulesData` (`lib/models/data/encounter_rules_data.dart`) et `encounterRulesProvider`, chargé
**avant** `xp_curve.json`, dont la table se prolonge sur sa récompense ; hors de l'éditeur ; **son
absence ou sa faute fait échouer le démarrage**, la clé nommée — une clé inconnue ou absente, une table
de récompense qui recule ou dépasse la droite, un niveau qui baisse ou n'est pas un par biome, des parts de
tiers dont la somme n'est pas 1, des actes de crans qui ne croissent pas, un biome sans dossier, un
trou dans l'échelle des tiers, un effet de famille que `EnemyEffect.castable` ne connaît pas, et, pour un effet des familles PV et douce, une valeur sous 1.

**Le schéma d'un ennemi perd `xp` et `gold`** (même vague, A24) : un `enemy.json` qui les porte est
refusé au chargement, le revenu d'un ennemi suivant sa part de la récompense
([`_rules/06-00`](06-00-economie-de-jeu.md) §6.6) ; ses PV et ses dégâts écrits sont ceux d'un ennemi à
m = 1. Les 23 fichiers livrés les ont perdus.

**`effect_icons.json`** (vague 5, fusionnée dans `main` le 2026-11-09 —
[ADR-114](../_adr/ADR-114-les-evolutions-de-signature.md), réponse P-6 (a)) est **la table d'icônes
d'effet** : pour chaque **sorte** d'effet, l'icône et la couleur, par leur nom, que la bande et la
liste de la tuile de signature, les puces d'évolution et les panneaux des statuts du héros et du
tutoriel lui donnent (*Depuis la mise en scène* ([ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)) : les médaillons et le détail des signatures, la fiche du
héros, le schéma des languettes du tutoriel). Une sorte est `damage`, `armor`, `heal`, `draw`, `gain_mana`,
`status:<id>` (jamais `apply_status` nu), `crit` ou `target:allEnemies` ; **dix-huit sont livrées**
(`status:mana_regen` depuis la vague 6, à l'icône et à la couleur de `gain_mana` ; `status:hp_regen`
depuis la vague 8, sur sa branche, au cœur rose du `heal` — re-compté le 2026-11-18, `grep -c '"icon"'
assets/data/effect_icons.json`),
chacune à l'icône et à la couleur que les faces des cartes donnent à la même sorte — un test garde
l'égalité. `EffectIconTable.fromJson` refuse une clé qui n'est pas une sorte, une valeur qui n'est
pas un objet à `icon` et `color` non vides ; un nom inconnu de la table de traduction retombe sur
l'icône d'aide. Chargée par `loadDocument`, sa faute fait échouer le démarrage comme celle de la
courbe d'XP. Les faces des cartes, les émojis des statuts ennemis et l'icône de la rune *Précis* ne
la lisent pas encore (`docs/ROADMAP.md`).

**`charges/<id>.json`** (vague 7, fusionnée dans `main` le 2026-11-18 par la PR #55 — [ADR-117](../_adr/ADR-117-les-charges-elementaires.md)) est **le
catalogue des charges élémentaires** : trois fichiers, `freeze`, `burn`, `shock`, l'id du fichier
étant l'id du statut que posent les cartes. Chacun déclare ses noms, son état rompu, sa description
à jetons, ses seuils, leur montée, la surcharge, le déclin, le moment et la sorte de sa rupture
([`_rules/04-00`](04-00-alterations-d-etat-statuts.md) §4.5) ; `ChargeData.fromJson`
(`lib/models/data/charge_data.dart`) refuse au chargement une clé inconnue, une sorte et un moment
incompatibles, un jeton inconnu, un seuil de Feu inférieur à 3. Une charge future est un fichier de
plus. Les trois entrées `status:burn`, `status:freeze`, `status:shock` d'`effect_icons.json`
restent : chaque charge du catalogue doit y avoir la sienne.

Un dossier de classe ou d'ennemi est **auto-suffisant**, image comprise : l'ajouter, c'est
créer un dossier, pas toucher quatre fichiers dispersés.

> [!NOTE]
> **Ajouter un dossier impose `dart run tool/sync_assets.dart`.** Les déclarations d'assets de
> Flutter ne sont récursives à aucun niveau ; un répertoire non déclaré ne produit **aucun
> message** — son contenu se charge en développement et disparaît en build.

Les identifiants sont en `snake_case` ASCII minuscule, épinglé par
`test/unit/entity_id_convention_test.dart`.

**Neuf dossiers de lot sous `cards/`**, un par passif — trois par tranche ; ceux de la tranche 3,
`blessing/`, `frenzy/`, `mage_mark/`, ont chacun leur ligne de `pubspec.yaml` (vague 8, fusionnée dans
`main` le 2026-11-19 par la PR #56 —
[ADR-118](../_adr/ADR-118-la-tranche-3-carte-de-degats-marque-et-source-de-vie.md)). Six cartes y sont
entrées par `git mv`, sans retouche : un déplacement de dossier ne change ni l'id ni une sauvegarde.

### 7.2. Chaîne de chargement

```
AssetManifest.listAssets()  →  appariement par motif de chemin  →  loadString()
    →  jsonDecode()  →  injection des champs imposés par le répertoire
    →  *.fromJson()  →  GameDataRegistry  →  gameDataLoaderProvider (FutureProvider)
```

`loadGameDataRegistry(bundle)` (`lib/services/game_data_service.dart`) est l'**unique
déclaration des treize sources du jeu** — la dixième, `cards/*/*.json`, celle des cartes de lot
(vague 5) ; la onzième, `charges/*.json`, celle des charges élémentaires, que `chargeCatalogProvider`
expose ; la douzième, `locations/*/location.json`, celle des lieux ; la treizième, `enemies/*/scenes/scenes.json`, les scènes d'un ennemi ; le provider de production et le registre des tests du
tutoriel passent tous deux par elle. Les fautes de chargement **s'accumulent** et sont levées
en une fois, en nommant fichier et champ. Depuis la vague 3, elle charge aussi la
courbe d'XP, un document plat, par `GameDataLoader.loadDocument`, avant la levée ; le registre la
porte en `xpCurve`, que lit `xpCurveProvider`.

Mécanique complète du chargeur — [`_patterns/17-00`](../_patterns/17-00-chargeur-de-donnees-generique-et-motifs-de-che.md).

### 7.3. Graphe de relations entre modèles

```
PassiveData.classes ─────────────► HeroData.id (liste optionnelle, lue par availablePassivesFor)
HeroData.skills ─────────────────► SignatureData.id (signatures de la classe, rangées sous elle)
SignatureData.heroClass ─────────► HeroData.id (exigé, injecté par le chemin)
RunState.signatures ─────────────► List<SignatureInstance> (relues de la classe, jamais sérialisées)
CombatState.signaturesReadyOn ───► SignatureData.id → tour de disponibilité (jamais sérialisé)
PassiveData.trigger ─────────────► RelicTrigger (enum partagé avec RelicData)
CardInstance.data ───────────────► CardData
EnemyInstance.data ──────────────► EnemyData
EnemyData.locations, .boss ──────► LocationAssets.id (les biomes d'un ennemi, le lieu d'un boss)
RunState.biome, .biomeOrder ─────► encounters.json, loop.order ou finale.location (résolus par BiomeRules.locationOf)
EnemyInstance.stats ─────────────► EntityStats
EntityStats.statuses ────────────► List<StatusEffect>
CombatState.enemies ─────────────► List<EnemyInstance>
EventState.activeEvent ──────────► EventData
EventState.selectedChoice ───────► EventChoice
EventState.tradedRelic ──────────► RelicData (la relique que vise trade_relic, vague 3)
RunState.runeCapBonus ───────────► ForgeUpgradeData.id (bonus de plafond par rune, vague 3)
InventoryState.relics ───────────► List<RelicData>
ShopState.cardsForSale ──────────► List<CardInstance>
GameDataRegistry ────────────────► List<T> pour chaque type de données
```

`HeroData.skills` est la liste des `id` des signatures d'une classe, dans leur ordre
d'affichage, résolue par `HeroSkillsLink.getSignatures()` dans `registry.signatures` — une liste
à part de `registry.cards`, ce qui tient les signatures hors de tout pool de cartes par
construction (ADR-109). Le lien est fail-fast : un id introuvable lève. **Homonyme sans rapport**
avec le système de compétences héroïques, supprimé du jeu —
[ADR-084](../_adr/ADR-084-suppression-de-la-chaine-de-competences-heroiques.md).

L'intégrité de ce graphe est gardée par `test/unit/referential_integrity_test.dart` : aucune
référence pendante, aucun dossier incomplet, le dossier `skills/` d'une classe en bijection avec
son champ `skills`, et **aucun id de signature n'est un id de carte**.

### 7.4. Internationalisation (i18n)

- **UI Flutter** : 100% via `AppLocalizations` (fichiers ARB `app_en.arb`, `app_fr.arb`). Zéro chaîne codée en dur.
- **Données JSON** : Double-champs bilingues (`nameEn`/`nameFr`, `descriptionEn`/`descriptionFr`). **Aucun champ de texte visible monolingue ne subsiste depuis le 2026-09-04** — le dernier modèle qui y manquait a disparu avec son système ([ADR-084](../_adr/ADR-084-suppression-de-la-chaine-de-competences-heroiques.md)). Ce n'est pas la même chose que « les deux paires partout » : `EnemyData` n'a pas de description du tout, et le `name` de `StatusEffect` (`lib/models/status_effect.dart`) est un identifiant technique, traduit à l'affichage.
- **Méthodes d'accès** : `getName(locale)` sur chaque modèle porteur d'un nom, `getDescription(locale)` sur ceux qui ont une description.
- **Statuts de combat** : Traduits à la volée par `StatusEffectsPanel` à partir d'identifiants techniques neutres — *Depuis la mise en scène* ([ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)), par `StatusReadout` et les fiches, `StatusEffectsPanel` étant supprimé.
