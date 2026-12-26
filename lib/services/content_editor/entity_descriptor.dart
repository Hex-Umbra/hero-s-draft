import 'dart:convert';

import 'package:meta/meta.dart';

import '../../models/data/card_data.dart';
import '../../models/data/card_delta.dart';
import '../../models/data/charge_data.dart';
import '../../models/data/contract_data.dart';
import '../../models/data/enemy_data.dart';
import '../../models/data/enemy_phase_data.dart';
import '../../models/data/enemy_piece.dart';
import '../../models/data/event_data.dart';
import '../../models/data/forge_upgrade_data.dart';
import '../../models/data/hero_data.dart';
import '../../models/data/level_up_reward_data.dart';
import '../../models/data/passive_data.dart';
import '../../models/data/relic_data.dart';
import '../../models/data/signature_data.dart';
import '../../models/data/signature_evolution_data.dart';
import '../../models/data/sprite_facing.dart';
import '../../models/data/stat_rule.dart';
import '../../models/data/target_selector.dart';
import '../../models/enemy_intent.dart';
import '../../models/enemy_trait.dart';
import '../../models/might_target.dart';

/// Les onze categories d'entites editables, en regard des douze sources de
/// `loadGameDataRegistry` : une par categorie, sauf le lieu, que l'editeur ne
/// cree pas, son decor et ses boss ne tenant pas dans un fichier. La carte est
/// neutre seulement ; la carte d'un lot a la sienne, `lotCard`, et un passif
/// pour proprietaire (spec P-42 T1 / P-44 lot 1, A31) ; la signature de classe
/// a sa propre source (spec P-43 E4, §8). L'audio n'en est pas une, c'est un
/// document de configuration.
enum EntityCategory {
  card,
  lotCard,
  signature,
  relic,
  event,
  passive,
  forgeUpgrade,
  levelUpReward,
  charge,
  heroClass,
  enemy,
}

/// Ce a quoi une entite appartient, quand elle appartient a quelque chose : le
/// dossier du proprietaire la range (A31).
enum EntityOwnerKind {
  /// Une signature : `classes/<classe>/skills/<id>.json`.
  heroClass,

  /// Une carte de lot : `cards/<passif>/<id>.json`.
  passive,
}

/// Ce qu'est une ressource : un son declare dans `audio.json`, ou une image
/// dont le nom est impose par l'identifiant.
enum AssetKind { sound, image }

/// Un emplacement de ressource d'une categorie.
@immutable
class AssetSlot {
  const AssetSlot.sound()
      : kind = AssetKind.sound,
        fileName = null,
        isRequired = false,
        replacedBy = null;

  const AssetSlot.image(
    String this.fileName, {
    this.isRequired = true,
    this.replacedBy,
  }) : kind = AssetKind.image;

  final AssetKind kind;

  /// Le nom du fichier image, jeton `{id}` admis. `null` pour un son.
  final String? fileName;

  /// Vrai si l'entite ne se charge pas sans : l'ecrivain calcule alors la cle
  /// a chaque ecriture. Un son n'est jamais obligatoire.
  final bool isRequired;

  /// La cle du corps qui prend la place de cet emplacement : la ou elle est
  /// ecrite, `fromJson` refuse l'image. `null` : aucune.
  final String? replacedBy;

  /// Les extensions qu'un import accepte.
  List<String> get extensions => kind == AssetKind.sound
      ? const ['wav', 'mp3', 'ogg']
      : const ['png'];
}

/// Ce qu'est une categorie : un chemin, des cles, et un `fromJson`.
///
/// Tout ce qui distingue une categorie d'une autre tient dans cette table.
/// Aucune de ces informations n'a besoin d'etre du code, et aucune ne doit
/// etre recopiee ailleurs.
@immutable
class EntityDescriptor {
  const EntityDescriptor({
    required this.category,
    required this.label,
    required this.directory,
    required this.requiredKeys,
    required this.bilingualBases,
    required this.construct,
    required this.template,
    this.requiredUnless = const {},
    this.forbiddenKeys = const {},
    this.enumKeys = const {},
    this.enumListKeys = const {},
    this.referenceKeys = const {},
    this.referenceListKeys = const {},
    this.hexColorKeys = const {},
    this.assetKeys = const {},
    this.vocabularyKeys = const {},
    this.ownerKind,
    this.alternativeKeys = const {},
    this.folderFile,
  });

  final EntityCategory category;

  /// Le nom montre a l'ecran. Au singulier.
  final String label;

  /// Le repertoire sous `assets/data/`.
  final String directory;

  /// Les cles sans lesquelles l'entite n'a pas de sens. `id` n'y figure pas :
  /// il vient du triangle d'identite, pas du corps.
  final Set<String> requiredKeys;

  /// Les cles exigees seulement en l'absence d'une autre : cle -> celle qui la
  /// remplace.
  final Map<String, String> requiredUnless;

  /// Les cles que le repertoire impose et qu'un fichier ne doit pas porter.
  /// Voir `EntitySource.redundantFields` : seul `id` est redeclarable.
  final Set<String> forbiddenKeys;

  /// Motif -> valeurs admises, lues sur l'enumeration Dart reelle. Un motif
  /// imbrique (`intents[].effects[].type`) vise chaque element.
  final Map<String, List<String>> enumKeys;

  /// Comme [enumKeys], pour une cle portant une **liste** de valeurs.
  final Map<String, List<String>> enumListKeys;

  /// Cle -> categorie que sa valeur doit designer. Aucun descripteur livre
  /// n'en declare depuis que la classe ne nomme plus son passif (spec P-49,
  /// §3.4) : le mecanisme reste, verifie sur un descripteur de test.
  final Map<String, EntityCategory> referenceKeys;

  /// Comme [referenceKeys], pour une cle portant une **liste** de references.
  /// Absente, la cle vaut « toute la categorie » ; une liste vide est refusee.
  /// `classes` d'un passif (spec P-49, §8).
  final Map<String, EntityCategory> referenceListKeys;

  /// Les cles dont la valeur, si presente, doit etre un `#RRGGBB` valide —
  /// `themeColor` pour une classe. Une cle absente reste optionnelle et
  /// passe : c'est au gabarit ou au remplissage de la fournir, pas a cette
  /// liste de l'imposer.
  final Set<String> hexColorKeys;

  /// Cle -> emplacement de ressource. Le formulaire rend ces cles en choix de
  /// son ou en import d'image, jamais en texte (spec §5).
  final Map<String, AssetSlot> assetKeys;

  /// Les motifs dont la valeur est une chaine libre dans le modele mais
  /// fermee dans le moteur : un type d'effet inconnu du resolveur ne fait
  /// rien. Admis : les valeurs deja employees sur le disque, et celles du
  /// gabarit (`vocabularyOf`, spec §4.5).
  final Set<String> vocabularyKeys;

  /// Les bases dont les deux variantes `_fr` et `_en` sont exigees. Elles ne
  /// sont **pas** les memes partout : un evenement porte `title`, un ennemi
  /// n'a pas de description.
  final List<String> bilingualBases;

  /// Le `fromJson` reel du modele. Il ne rend rien : on ne l'appelle que pour
  /// savoir s'il leve.
  final void Function(Map<String, dynamic> json) construct;

  /// La mecanique pre-remplie, montree dans l'editeur au moment de creer.
  final String template;

  /// La sorte de proprietaire, pour les seules categories qui en ont un : la
  /// signature appartient toujours a une classe, la carte de lot a un passif.
  /// Le dossier du proprietaire la range, et le validateur refuse une entite
  /// sans proprietaire. `null` : aucune n'appartient a rien.
  final EntityOwnerKind? ownerKind;

  /// Cle du gabarit -> cle qui la remplace : le remplissage ne pose pas la
  /// premiere quand la seconde est saisie. `cost` et `costs` d'une carte sont
  /// exclusifs (A9) ; poser les deux ferait refuser la carte.
  final Map<String, String> alternativeKeys;

  /// Pour les categories qui sont un **dossier** : le nom du fichier qu'il
  /// porte (`class.json`, `enemy.json`).
  final String? folderFile;

  /// Les cles de ressource qui sont des images.
  Iterable<String> get imageKeys => assetKeys.entries
      .where((entry) => entry.value.kind == AssetKind.image)
      .map((entry) => entry.key);

  /// Vrai pour une image **obligatoire** : sa cle n'est jamais saisie,
  /// l'ecrivain la calcule a chaque ecriture. Le corps [body] peut l'avoir
  /// remplacee.
  bool isComputedImage(String key, [Map<String, dynamic> body = const {}]) {
    final slot = assetKeys[key];
    return slot != null &&
        slot.kind == AssetKind.image &&
        slot.isRequired &&
        !body.containsKey(slot.replacedBy);
  }

  /// Le chemin du fichier, relatif a la racine du projet. Sans proprietaire,
  /// une entite qui en exige un retombe sur le chemin a plat : le validateur
  /// la refuse avant que ce chemin ne serve.
  String pathOf(String id, {String? owner}) {
    if (owner != null) {
      switch (ownerKind) {
        case EntityOwnerKind.heroClass:
          return 'assets/data/classes/$owner/$directory/$id.json';
        case EntityOwnerKind.passive:
          return 'assets/data/$directory/$owner/$id.json';
        case null:
          break;
      }
    }
    if (folderFile != null) {
      return 'assets/data/$directory/$id/$folderFile';
    }
    return 'assets/data/$directory/$id.json';
  }

  /// Le chemin de l'image que [key] designe pour l'entite [id]. Le nom peut
  /// porter le jeton `{id}` : la carte d'une classe est nommee d'apres elle,
  /// le sprite d'un ennemi porte un nom constant. `null` hors image.
  String? imagePathOf(String id, String key) {
    final slot = assetKeys[key];
    final name = slot?.fileName;
    if (slot == null || slot.kind != AssetKind.image || name == null) {
      return null;
    }
    return 'assets/data/$directory/$id/${name.replaceAll('{id}', id)}';
  }

  Map<String, dynamic> decodeTemplate() =>
      jsonDecode(template) as Map<String, dynamic>;
}

List<String> _names(List<Enum> values) =>
    values.map((e) => e.name).toList(growable: false);

final Map<String, List<String>> _cardEnumKeys = {
  'type': _names(CardType.values),
  'rarity': _names(CardRarity.values),
  'target': _names(CardTarget.values),
  'effects[].scaleWith.source': _names(ScaleSource.values),
};

// Le gabarit ne porte que ce qu'une carte emploie (spec §3.1) : ni
// `spritePath`, qu'aucune carte ne porte et qu'aucun ecran n'affiche, ni
// `sfx`, choisi dans le champ de ressource et absent tant qu'aucun son ne
// l'est. `hits` et `costs` n'y figurent pas : absents, ils valent leur
// defaut, et le formulaire les rend selon leur type JSON. `mightRatio` y
// figure a 1 : absent, il vaudrait 0 et l'attaque ne recevrait pas la
// Puissance (B236).
const String _cardTemplate = '''
{
  "cost": 1,
  "type": "attack",
  "rarity": "common",
  "target": "singleEnemy",
  "animation": "melee",
  "isExhaust": false,
  "effects": [
    { "type": "damage", "value": 6, "mightRatio": 1 }
  ]
}''';

/// **La declaration des categories editables.** A tenir en regard des sources
/// de `loadGameDataRegistry`, une par categorie, le lieu excepte ; un test
/// verifie qu'aucune ne manque.
final Map<EntityCategory, EntityDescriptor> kEntityDescriptors = {
  EntityCategory.card: EntityDescriptor(
    category: EntityCategory.card,
    label: 'Carte',
    directory: 'cards',
    // `cost` ou `costs`, jamais les deux (A9) : aucune des deux n'est exigee
    // ici, `CardData.fromJson` nomme l'absence des deux.
    requiredKeys: const {'type'},
    // Le repertoire impose l'appartenance : declarer ces cles fait echouer le
    // chargement, `CardData.fromJson` les refuse. `passive` en est une : une
    // carte neutre n'a pas de passif (A8).
    forbiddenKeys: const {'heroClass', 'category', 'passive'},
    enumKeys: _cardEnumKeys,
    bilingualBases: const ['name', 'description'],
    construct: CardData.fromJson,
    assetKeys: const {'sfx': AssetSlot.sound()},
    vocabularyKeys: const {'animation', 'effects[].type', 'effects[].statusId'},
    alternativeKeys: const {'cost': 'costs'},
    template: _cardTemplate,
  ),
  // La carte d'un lot de passif (A31) : celle de la carte neutre, rangee sous
  // `cards/<passif>/`. Le passif est impose par le dossier, jamais ecrit.
  EntityCategory.lotCard: EntityDescriptor(
    category: EntityCategory.lotCard,
    label: 'Carte de lot',
    directory: 'cards',
    ownerKind: EntityOwnerKind.passive,
    requiredKeys: const {'type'},
    forbiddenKeys: const {'heroClass', 'category', 'passive'},
    enumKeys: _cardEnumKeys,
    bilingualBases: const ['name', 'description'],
    construct: CardData.fromJson,
    assetKeys: const {'sfx': AssetSlot.sound()},
    vocabularyKeys: const {'animation', 'effects[].type', 'effects[].statusId'},
    alternativeKeys: const {'cost': 'costs'},
    template: _cardTemplate,
  ),
  EntityCategory.signature: EntityDescriptor(
    category: EntityCategory.signature,
    label: 'Signature',
    // Le sous-dossier de chaque classe : `classes/<classe>/skills/<id>.json`.
    directory: 'skills',
    ownerKind: EntityOwnerKind.heroClass,
    // `evolutions` est obligatoire : la famille 3 en nomme l'absence avant
    // `construct`, au lieu de laisser la famille 7 la decouvrir.
    requiredKeys: const {'cost', 'cooldown', 'type', 'evolutions'},
    // `heroClass` est impose par le dossier de la classe ; `rarity`,
    // `isExhaust` et `category` appartiennent a une carte, et
    // `SignatureData.fromJson` les refuse (spec A11).
    forbiddenKeys: const {'heroClass', 'rarity', 'isExhaust', 'category'},
    enumKeys: {
      // `status` n'est pas jouable : lu sur le modele, pas recopie.
      'type': _names(SignatureData.playableTypes.toList()),
      'target': _names(CardTarget.values),
      // Les trois enumerations d'une evolution, lues sur son modele.
      'evolutions[].tier': _names(EvolutionTier.values),
      'evolutions[].target': SignatureEvolutionData.targetNames,
      'evolutions[].deltas[].type': SignatureEvolutionData.deltaTypeNames,
    },
    bilingualBases: const ['name', 'description'],
    construct: SignatureData.fromJson,
    assetKeys: const {'sfx': AssetSlot.sound()},
    // `icon` et `color` d'une evolution suivent la forme de ceux d'une rune
    // (voir `forgeUpgrade`) : des noms que l'interface traduit un a un, admis
    // s'ils sont deja employes par un fichier livre ou par le gabarit, sans
    // lire les tables de `lib/ui/`. Le test d'integrite exige que chaque
    // evolution livree ait les siens, connus d'`effectIcons` et d'`effectColors`.
    vocabularyKeys: const {
      'animation',
      'effects[].type',
      'effects[].statusId',
      'evolutions[].icon',
      'evolutions[].color',
    },
    template: '''
{
  "cost": 1,
  "cooldown": 2,
  "type": "attack",
  "target": "singleEnemy",
  "animation": "melee",
  "effects": [
    { "type": "damage", "value": 6 }
  ],
  "evolutions": [
    {
      "id": "ardor",
      "tier": "minor",
      "name_fr": "Ardeur",
      "name_en": "Ardor",
      "description_fr": "+{val} % de critique",
      "description_en": "+{val}% critical chance",
      "deltas": [ { "type": "critBonus", "valuePerLevel": 5 } ],
      "icon": "flare_rounded",
      "color": "amber"
    }
  ]
}''',
  ),
  EntityCategory.relic: EntityDescriptor(
    category: EntityCategory.relic,
    label: 'Relique',
    directory: 'relics',
    requiredKeys: const {'trigger', 'effectType', 'value', 'rarity'},
    enumKeys: {
      'trigger': _names(RelicTrigger.values),
      'rarity': _names(RelicRarity.values),
    },
    bilingualBases: const ['name', 'description'],
    construct: RelicData.fromJson,
    assetKeys: const {'sfx': AssetSlot.sound()},
    vocabularyKeys: const {'effectType'},
    template: '''
{
  "trigger": "startOfCombat",
  "effectType": "gain_armor",
  "value": 5,
  "rarity": "common",
  "emoji": "🪙"
}''',
  ),
  EntityCategory.passive: EntityDescriptor(
    category: EntityCategory.passive,
    label: 'Passif',
    directory: 'passives',
    requiredKeys: const {
      'trigger',
      'effectType',
      'value',
      'classes',
      'feeds',
      'icon',
    },
    enumKeys: {
      'trigger': _names(RelicTrigger.values),
      'mastery.field': PassiveMastery.fields,
    },
    // Exigee, une seule classe (A5) ; la recette de classe remplace le
    // `paladin` du gabarit par la classe creee.
    referenceListKeys: const {'classes': EntityCategory.heroClass},
    bilingualBases: const ['name', 'description'],
    construct: PassiveData.fromJson,
    // `icon` suit la forme de celui d'une evolution (voir `signature`) : un
    // nom que l'interface traduit, admis s'il est deja employe.
    vocabularyKeys: const {'effectType', 'icon'},
    // `displayOrder: 0` place ce passif avant ceux deja classes a la main de
    // sa classe, dans le choix de passif. Mais un passif sans lot n'est
    // propose a aucune classe (O5) : celui-ci ne se choisit qu'une fois une
    // carte de lot ecrite sous `cards/<passif>/` (categorie `lotCard`).
    template: '''
{
  "classes": ["paladin"],
  "feeds": ["armor"],
  "trigger": "startOfTurn",
  "effectType": "gain_armor",
  "value": 2,
  "duration": 1,
  "threshold": 0,
  "draw": 0,
  "displayOrder": 0,
  "icon": "autorenew_rounded",
  "mastery": {
    "field": "value",
    "perPoint": 1,
    "description_fr": "+{amount} Armure en debut de tour",
    "description_en": "+{amount} Block at start of turn",
    "unit_fr": "Armure",
    "unit_en": "Block"
  }
}''',
  ),
  EntityCategory.event: EntityDescriptor(
    category: EntityCategory.event,
    label: 'Événement',
    directory: 'events',
    requiredKeys: const {'choices'},
    // Un evenement porte `title`, pas `name`. Les textes de ses choix sont
    // imbriques dans `choices` : le formulaire les rend en paires bilingues,
    // dans chaque choix, hors de la famille bilingue.
    bilingualBases: const ['title', 'description'],
    construct: EventData.fromJson,
    vocabularyKeys: const {'choices[].actions[].type'},
    template: '''
{
  "choices": [
    {
      "text_fr": "Accepter",
      "text_en": "Accept",
      "result_text_fr": "Vous gagnez 20 pieces.",
      "result_text_en": "You gain 20 gold.",
      "actions": [
        { "type": "gold", "value": 20 }
      ]
    }
  ]
}''',
  ),
  EntityCategory.forgeUpgrade: EntityDescriptor(
    category: EntityCategory.forgeUpgrade,
    label: 'Amélioration de forge',
    directory: 'forge_upgrades',
    // La famille 3 n'exige aucune cle : les cles obligatoires d'une rune —
    // `deltas`, `maxLevel` (spec P-43 E1, §3.1) et `minFusionRank` (spec
    // P-43 E2, A8) — sont refusees par `ForgeUpgradeData.fromJson` lui-meme,
    // que la famille 7 appelle. Un fait a un seul endroit.
    requiredKeys: const {},
    enumListKeys: {
      'eligibleCardTypes': _names(CardType.values),
      'eligibleTargets': _names(CardTarget.values),
    },
    // Le type d'un delta, lu sur le parseur (ADR-100 D1).
    enumKeys: {
      'deltas[].type': CardDelta.typeNames,
      'requiresCost': ForgeUpgradeData.requiresCostValues,
    },
    // `excludesRunes` nomme des runes : une liste non vide d'ids existants,
    // une case par rune (spec P-43 E1, §6). Absente : aucune.
    referenceListKeys: const {'excludesRunes': EntityCategory.forgeUpgrade},
    // `color` et `icon` ne sont pas un hex ni un texte libre : ce sont des
    // noms que `runeColors` et `runeIcons` (`lib/ui/widgets/forge/
    // rune_style.dart`) traduisent un a un (`amberAccent`,
    // `flash_on_rounded`), et un nom inconnu y retombe sur du gris et
    // `Icons.help_outline` ; le test d'integrite exige que chaque rune livree
    // ait les siens (spec P-43 E2, A19). Les onze runes livrees les emploient.
    //
    // Les types d'effet qu'une rune nomme, et le statut qu'elle pose, ne sont
    // connus que du registre de strategies et de `createStatus` : des motifs
    // d'**elements**, admis s'ils sont deja employes par un fichier de rune ou
    // par le gabarit (spec P-43 E1, A13 ; `vocabularyOf`).
    vocabularyKeys: const {
      'color',
      'icon',
      'eligibleEffects[]',
      'excludesEffects[]',
      'deltas[].effect',
      'deltas[].statusId',
    },
    bilingualBases: const ['name', 'description'],
    construct: ForgeUpgradeData.fromJson,
    // `eligibleCardTypes` porte **les quatre** types, et non la liste vide :
    // absente, la cle vaut « tous les types » (`ForgeRuneRules.isEligible` ne
    // filtre que si elle est presente), tandis qu'une liste vide n'aurait
    // rendu l'amelioration eligible a **rien**. Les quatre types enumeres sont
    // le seul equivalent honnete de l'absence, et l'auteur n'a qu'a retirer ce
    // qu'il ne veut pas. `eligibleTargets` suit la meme raison, avec les
    // quatre cibles.
    //
    // `maxLevel` y vaut 1, une valeur prudente : un plafond oublie ne laisse
    // pas monter une rune sans fin (spec P-43 E1, §6). `binary` y vaut false :
    // une rune binaire le declare, avec `maxLevel: 1` (spec P-43 E3, A16).
    // `minFusionRank` y vaut 1 : la rune s'offre des la premiere fusion ;
    // `eco` et `quick` en demandent 2 (spec P-43 E2, D48). `eligibleEffects`
    // y porte l'exemple du delta, `damage` ; `excludesRunes` et `requiresCost`
    // n'y figurent pas : absentes, elles valent « aucune », comme `classes` d'un
    // passif.
    template: '''
{
  "icon": "flash_on_rounded",
  "color": "amberAccent",
  "minFusionRank": 1,
  "eligibleCardTypes": ["attack", "skill", "power", "status"],
  "eligibleTargets": ["singleEnemy", "allEnemies", "self", "none"],
  "eligibleEffects": ["damage"],
  "excludesEffects": [],
  "requiresExhaust": false,
  "requiresMinCost": 0,
  "maxLevel": 1,
  "binary": false,
  "deltas": [
    { "type": "percentBonus", "effect": "damage", "valuePercentPerLevel": 15 }
  ],
  "weight": 10,
  "emoji": "🔮"
}''',
  ),
  EntityCategory.levelUpReward: EntityDescriptor(
    category: EntityCategory.levelUpReward,
    label: 'Récompense de niveau',
    directory: 'level_up_rewards',
    // `LevelUpRewardData.fromJson` leve deja sur `effect`, `pool` et sur un
    // palier manquant. Ces deux cles sont celles sans lesquelles le fichier
    // n'a aucun sens, et que la famille 3 nomme avant que `fromJson` ne leve.
    requiredKeys: const {'effect', 'pool'},
    enumKeys: {
      'effect': _names(RewardEffect.values),
      'stat': _names(RewardStat.values),
      'pool': _names(RewardPool.values),
      'requires': _names(RewardRequirement.values),
    },
    // `name` et `description` seulement : `fallbackDescription` et
    // `shortDescription` sont **optionnels et par paires**, ce que
    // `_readOptionalPair` verifie deja au chargement. Les declarer ici les
    // rendrait obligatoires sur les six recompenses qui n'en portent pas.
    bilingualBases: const ['name', 'description'],
    construct: LevelUpRewardData.fromJson,
    // La table des paliers : les cinq du tirage. Une recompense mythique n'en
    // porte qu'un, `mythic` — le gabarit montre le cas courant, et `fromJson`
    // dit lequel manque (`level_up_reward_data.dart:277-286`).
    //
    // Les cles d'une **table** ne sont bornees par aucune des familles du
    // validateur, qui ne savent viser qu'une valeur : c'est `_readValues` qui
    // leve sur une rarete inconnue, via `construct`. Assume, et c'est la
    // categorie ou `fromJson` fait le plus de travail — comme
    // `forgeUpgrade`.
    //
    // Une recompense mythique, ou une recompense `cloneCard`, se termine
    // depuis la vue JSON brute : le gabarit ne montre que le cas courant.
    template: '''
{
  "effect": "stat",
  "stat": "maxHp",
  "pool": "draft",
  "displayOrder": 99,
  "values": {
    "common": 1,
    "uncommon": 2,
    "rare": 3,
    "epic": 5,
    "legendary": 7
  }
}''',
  ),
  EntityCategory.charge: EntityDescriptor(
    category: EntityCategory.charge,
    label: 'Charge élémentaire',
    directory: 'charges',
    requiredKeys: const {
      'threshold',
      'thresholdGrowth',
      'overcharge',
      'decay',
      'breaksOn',
      'rupture',
    },
    // Le moment et la sorte de chaque rupture, lus sur les enumerations du
    // modele : `heroRupture` est facultative, mais sa sorte est bornee des
    // qu'elle est ecrite.
    enumKeys: {
      'breaksOn': _names(ChargeBreaksOn.values),
      'rupture.kind': _names(RuptureKind.values),
      'heroRupture.kind': _names(RuptureKind.values),
    },
    // `name`, `description` et `summary` : `brokenName` et `heroDescription`
    // sont **facultatifs et par paires**, ce que `ChargeData.fromJson`
    // verifie (exiges ou refuses selon la rupture), comme les paires
    // facultatives d'une recompense de niveau.
    bilingualBases: const ['name', 'description', 'summary'],
    construct: ChargeData.fromJson,
    // Le gabarit est celui du Feu, le seul livre sans paire facultative
    // (`brokenName`, `heroDescription`) : elles sont ecartees a dessein, comme
    // celles d'une recompense de niveau. Comme tous les gabarits, il ne porte
    // pas la prose : elle vient des `bilingualBases`.
    template: '''
{
  "threshold": 3,
  "thresholdGrowth": 0,
  "overcharge": true,
  "decay": 0,
  "breaksOn": "bearerTurn",
  "belowThresholdPercent": 50,
  "rupture": {
    "kind": "explode",
    "damagePerPoint": 4,
    "explosionDamage": 12,
    "chargePerNeighbour": 1
  }
}''',
  ),
  EntityCategory.heroClass: EntityDescriptor(
    category: EntityCategory.heroClass,
    label: 'Classe',
    directory: 'classes',
    folderFile: 'class.json',
    assetKeys: const {
      'classCard': AssetSlot.image('{id}.png'),
      // Le sprite de combat et son ombre : deux emplacements obligatoires, aux
      // noms constants. Une classe d'id `combat` ferait de `combat.png` sa
      // carte aussi : le modele la refuse (A30).
      'combatSprite': AssetSlot.image('combat.png'),
      'combatShadow': AssetSlot.image('combat_shadow.png'),
      // Optionnel : le heros de face pour les menus, quand le combat le montre
      // de dos. `HeroData.menuSprite` retombe sinon sur `combatSprite`.
      'portraitSprite': AssetSlot.image('portrait.png', isRequired: false),
      // Optionnelle : les trois classes livrees n'ont pas d'icone dessinee, et
      // `ClassIdentity.imageOf` retombe alors sur `classCard`.
      'iconPath': AssetSlot.image('icon.png', isRequired: false),
    },
    requiredKeys: const {'maxHp', 'maxMana', 'mightTargets'},
    enumListKeys: {'mightTargets': _names(MightTarget.values)},
    // Les trois vocabulaires d'une regle de stat, **lus sur le parseur** :
    // `to` s'ecrit `status:might` et non `statusMight`, et seul `StatRule`
    // connait la correspondance. Sans ces trois lignes, l'editeur laissait
    // ecrire `"mode": "convrt"` — exactement le cas pour lequel il existe
    // (spec P-41, §9.2).
    enumKeys: {
      'statRules[].stat': StatRule.statNames,
      'statRules[].mode': StatRule.modeNames,
      'statRules[].to': StatRule.targetNames,
    },
    hexColorKeys: const {'themeColor'},
    bilingualBases: const ['name', 'description'],
    construct: HeroData.fromJson,
    // Ni `classCard`, `combatSprite`, `combatShadow` ni `skills` ne figurent au
    // gabarit : l'ecrivain calcule les trois premiers, et `_registerSignature`
    // remplit le dernier a chaque signature ecrite. `themeColor` y figure au magenta : une classe dont la
    // couleur n'a pas ete choisie doit se voir.
    //
    // `statRules` y figure **vide**, et non garni : une regle toute faite
    // ferait naitre convertisseuse d'armure toute classe creee depuis la
    // console. Vide, la cle est visible dans le formulaire, et la validation
    // ci-dessus s'applique des qu'une regle y est ajoutee.
    template: '''
{
  "maxHp": 100,
  "maxMana": 3,
  "luck": 0,
  "mastery": 0,
  "critChance": 0,
  "mightTargets": ["attack"],
  "statRules": [],
  "displayOrder": 99,
  "themeColor": "#FF00FF"
}''',
  ),
  EntityCategory.enemy: EntityDescriptor(
    category: EntityCategory.enemy,
    label: 'Ennemi',
    directory: 'enemies',
    folderFile: 'enemy.json',
    // Aucune ne vaut pour tous : le porteur de `parts` n'écrit ni `maxHp`, ni
    // `baseDamage`, ni `intents` (biomes, vague 4, F3), et la pièce d'un
    // `collapse` pas `intents` (vague 2, C2). Le gabarit offre ces dernières,
    // `EnemyData.fromJson` les exige des autres.
    requiredKeys: const {},
    requiredUnless: const {'maxHp': 'parts', 'baseDamage': 'parts'},
    // Un ennemi n'a **pas** de description : seulement un nom.
    bilingualBases: const ['name'],
    construct: EnemyData.fromJson,
    assetKeys: const {
      // Celles de la racine, que l'allure par classe remplace (biomes, vague
      // 5, V22).
      'spritePath': AssetSlot.image('sprite.png', replacedBy: 'byHeroClass'),
      'shadowPath':
          AssetSlot.image('sprite_shadow.png', replacedBy: 'byHeroClass'),
      // Exigée sur un boss, refusée sur tout autre : l'écrivain ne la calcule
      // pas, `EnemyData.fromJson` la juge.
      'headPath': AssetSlot.image(
        'head.png',
        isRequired: false,
        replacedBy: 'byHeroClass',
      ),
      // Optionnelle, à côté de `byHeroClass` : le tourbillon.
      'vortexPath': AssetSlot.image('vortex.png', isRequired: false),
      // Optionnelles, et ensemble : la pièce qui balance, le corps sans elle.
      'swingPath': AssetSlot.image('sprite_swing.png', isRequired: false),
      'stillPath': AssetSlot.image('sprite_still.png', isRequired: false),
      'sfx': AssetSlot.sound(),
    },
    // Ce qu'un ennemi porte : la table du modele, lue une fois (A14).
    enumKeys: {
      // Où regarde le sprite de la racine, et celui d'une phase.
      'facing': _names(SpriteFacing.values),
      'phases[].facing': _names(SpriteFacing.values),
      // Ses pièces de décor : où elles se dessinent, et l'abri qui les montre.
      'pieces[].layer': _names(PieceLayer.values),
      'pieces[].when': _names(PieceMoment.values),
      // Les listes d'intentions valent sous la racine, sous chaque phase
      // (`phases[].intents[]`, A31) et dans son ouverture (bestiaire, vague 10,
      // A17) : une même table, trois chemins. La rive d'une traversée (biomes,
      // vague 5, V18) n'en prend que les effets, plus bas.
      for (final list in const [
        'intents[]',
        'phases[].intents[]',
        'phases[].opening[]',
      ]) ...{
        '$list.effects[].type': [
          ...{for (final row in EnemyEffect.castable) row.type},
        ],
        '$list.effects[].target': _names(EnemyEffectTarget.values),
        '$list.effects[].statusId': [
          ...{for (final row in EnemyEffect.castable) ...?row.statusIds},
        ],
        // La règle du sélecteur d'un effet vers un allié (A25).
        '$list.effects[].select.rule': [
          for (final rule in TargetRule.values) rule.key,
        ],
        // Ce dont un coup a besoin pour partir (A28).
        '$list.needs': [for (final need in IntentNeed.values) need.key],
        // La loi d'une intention, et l'altération de l'innocence (biomes, vague
        // 4, F10, F14).
        '$list.forbids': _names(EnemyIntent.forbiddable),
        '$list.innocent.statusId': [...EnemyEffect.timedAfflictions],
      },
      // La condition d'une intention choisie, écrite par sa clé, et celle du
      // pas qu'un cycle saute (A22) ; une ouverture n'en porte pas.
      for (final prefix in const ['', 'phases[].']) ...{
        '${prefix}intents[].when': [
          for (final condition in IntentCondition.choosing) condition.key,
        ],
        '${prefix}intents[].skipUnless': [
          for (final condition in IntentCondition.skipping) condition.key,
        ],
      },
      // Ce qui choisit entre deux phases soeurs (A16).
      'phases[].when': [
        for (final condition in PhaseCondition.values) condition.key,
      ],
      // Les traits : leurs genres, et les lignes des tables de la riposte, un
      // statut posé sur le heros, et du glas, un coup vers lui.
      'traits[].type': _names(TraitKind.values),
      'traits[].effects[].type': [
        ...{
          for (final row in [...RiposteTrait.castable, ...TollTrait.castable])
            row.type,
        },
      ],
      'traits[].effects[].target': [
        ...{for (final row in RiposteTrait.castable) row.target.name},
      ],
      'traits[].effects[].statusId': [
        ...{for (final row in RiposteTrait.castable) ...?row.statusIds},
      ],
      // La rive d'une traversée ouvre par un coup vers le héros, et le suit de ce
      // qui suit un coup (biomes, vague 5, V18).
      'traits[].landing.effects[].type': [
        ...{for (final row in CrossingTrait.castable) row.type},
      ],
      'traits[].landing.effects[].target': [
        ...{for (final row in CrossingTrait.castable) row.target.name},
      ],
      'traits[].landing.effects[].statusId': [
        ...{for (final row in CrossingTrait.castable) ...?row.statusIds},
      ],
      // Ce qu'un Contrat donne au héros, puis au porteur (biomes, vague 4, F15).
      'traits[].list[].hero.type': _names(ContractGainKind.ofHero),
      'traits[].list[].bearer.type': _names(ContractGainKind.ofBearer),
    },
    // `locations` vient du gabarit, pas de `requiredKeys` : un boss n'en a pas,
    // et un ennemi ordinaire sans elle ferait échouer le chargement suivant.
    template: '''
{
  "maxHp": 30,
  "baseDamage": 5,
  "tier": 1,
  "locations": ["forest"],
  "critChance": 0,
  "intents": [
    { "effects": [ { "type": "damage", "value": 5, "target": "hero" } ] }
  ]
}''',
  ),
};
