## 8. Conventions de Code & Standards Techniques

### 8.1. Analyse Statique

**`analysis_options.yaml`** :
```yaml
include: package:flutter_lints/flutter.yaml
```
Configuration minimaliste utilisant les règles standard de `flutter_lints` (v6.0.0). Aucune règle custom ajoutée.

### 8.2. Typage Fort par Énumérations

Le codebase utilise exhaustivement des enums pour éliminer les typos et optimiser les branchements `switch` — valeurs re-lues le 2026-10-16 sur la branche de la vague 4 ; `CardCategory` et la rareté `unique` y ont disparu ([ADR-109](../_adr/ADR-109-signatures-hors-du-deck.md)) :

| Enum | Fichier | Valeurs |
|:---|:---|:---|
| `CardType` | `card_data.dart` | `attack`, `skill`, `power`, `status` |
| `CardRarity` | `card_data.dart` | `common`, `uncommon`, `rare`, `epic`, `legendary` |
| `CardTarget` | `card_data.dart` | `singleEnemy`, `allEnemies`, `self`, `none` |
| `MapNodeType` | `map_node.dart` | `combat`, `elite`, `shop`, `rest`, `event`, `boss`, `relicExchange`, `forgeFusion` |
| `IntentKind` | `enemy_intent.dart` | `quickAttack`, `attack`, `heavyAttack`, `devastatingAttack`, `piercingAttack`, `defend`, `buff`, `breakArmor`, `summon`, `heal` (vague 8), `windUp`, `mark` (vague 9 du bestiaire — [ADR-139](../_adr/ADR-139-les-degats-differes-l-elan-et-la-marque.md)) — le genre d'un effet d'intention, porteur des seuils 6/12/20 ; remplace `IntentType` (`attack`, `defend`, `buff`) depuis la vague 3 du bestiaire ([ADR-124](../_adr/ADR-124-le-langage-des-intentions.md)) — puis `countdown`, `devour`, `reflect` — re-lu le 2026-12-26 |
| `EnemyEffectTarget` | `enemy_intent.dart` | `hero`, `self`, `ally` (vague 8, exige `select`, `TargetSelector` — [ADR-138](../_adr/ADR-138-le-soutien-et-les-ennemis-du-tier-4.md)) — la cible d'un effet d'ennemi, vue de son lanceur |
| `TargetRule` | `target_selector.dart` | `most_wounded`, `strongest` — la règle d'un sélecteur de cible (vague 8) |
| `CastableRole` | `enemy_intent.dart` | `lead`, `follow` — le rôle d'une ligne de `castable`, en tête d'une intention ou en complément d'un coup (vague 4 du bestiaire, sur sa branche — [ADR-127](../_adr/ADR-127-les-mecanismes-du-tier-1.md)) |
| `IntentFollow` | `enemy_intent.dart` | `afflict`, `drain`, `steal`, `cover`, `bury`, `burst`, `stealCard` (re-lu le 2026-12-26) — le genre d'un complément, à côté d'`IntentKind`, qui lève sur un complément (même vague) |
| `TraitKind` | `enemy_trait.dart` | `dodge`, `riposte`, `pack`, `unearth`, `toll`, `sack`, `contracts`, `mirror`, `theft`, `seduction`, `crossing` (re-lu le 2026-12-26) — le genre d'un trait d'ennemi, et d'une entrée de `EntityStats.traitLog` (même vague) |
| `ReadoutTone` | `status_readout.dart` | `buff`, `debuff`, `charged`, `trait`, `loot` — le ton d'une entrée de statut ; `trait` et `loot` depuis la même vague |
| `EnemyActionCue` | `enemy_action.dart` | `strike`, `hurlSack`, `guard`, `empower`, `frozen`, `cancelled`, `watch` — ce que le rendu montre d'une action ennemie (même vague) |
| `StatusType` | `status_effect.dart` | `buff`, `debuff` |
| `StatusFamily` | `status_effect.dart` | `periodic`, `lasting`, `deadline` (vague 9) — quand un statut vieillit ; `tickStatuses` ne touche jamais `deadline` |
| `TurnPhase` | `combat_state.dart` | `player`, `enemy` |
| `RelicTrigger` | `relic_data.dart` | `startOfRun`, `startOfCombat`, `startOfTurn`, `endOfTurn`, `onCardPlayed`, `onEnemyKilled`, `onAttackPlayed`, `onSkillPlayed`, `onPowerPlayed`, `onDamageTaken` (P-41 lot B, *Ferveur*), `onDamagingCardPlayed` (vague 8, *Marque du Mage*) — re-lu le 2026-11-18 ; les deux derniers ne sont écoutés par aucune relique |
| `RelicRarity` | `relic_data.dart` | `common`, `uncommon`, `rare`, `epic`, `legendary` |

> [!IMPORTANT]
> **Un `switch` exhaustif, jamais une cascade de `if`, pour couvrir un enum.** Dart 3
> vérifie l'exhaustivité d'un `switch` sur un enum **à la compilation** : ajouter une valeur
> casse le build partout où elle n'est pas traitée. Une cascade de `if` ne dit rien et
> retombe silencieusement sur sa dernière branche. C'est ainsi que la Forge d'Acier
> légendaire (rebaptisée *Affinité* depuis P-49) a rendu la valeur d'un commun pendant des mois
> sans que rien ne le signale — voir [`_rules/06-00`](../_rules/06-00-economie-de-jeu.md). Attention à `RewardRarity`, qui
> compte **six** valeurs, `mythic` incluse : un `case legendary: case mythic:` groupé est
> explicite, un `else` ne l'est pas.

### 8.3. Principes de Code Documentés

- **Zéro logique métier dans les vues** : toutes les mutations d'état sont déléguées aux contrôleurs Riverpod.
- **Validation obligatoire** : `dart analyze` / `flutter analyze` doit retourner 0 erreur et 0 avertissement à chaque fin de phase.
- **Constructeurs `const`** : Utilisation systématique pour optimiser le rebuild de l'arbre de widgets Flutter.
- **Proscription du `dynamic`** : Typage fort partout où possible (exception : `EventAction.value` qui accepte int ou String).

### 8.4. Responsivité Dynamique

Le projet applique deux grandes stratégies complémentaires de responsivité pour gérer les variations de résolutions (mobiles étroits, tablettes, formats de bureau, orientations portrait/paysage) :

#### 8.4.1. Échelonnement Global Flame (ScaleFactor)
Pour l'arène de combat principale Flame, le redimensionnement utilise une formule dynamique basée sur la hauteur réelle du viewport :
```dart
double get scaleFactor => (size.y / 800).clamp(0.85, 2.5);
```
- **Hauteur de référence** : 800px (résolution portrait mobile standard).
- **Clamp** : de 0.85 (plancher mobile étroit) à 2.5 (plafond 4K).
- Les composants Flame du héros et de la main (cartes, espacements, rayons d'arc de main, positions) sont multipliés par ce coefficient. **Les ennemis non** : depuis la vague 2 (fusionnée dans `main` par la PR #62), leur carte suit la taille de `boardScaleFor` (celle du héros, B90, B91), en pixels physiques — [ADR-123](../_adr/ADR-123-le-cadre-de-tier-et-la-carte-d-ennemi-composee.md), qui amende [ADR-002](../_adr/ADR-002-responsivite-dynamique-par-scalefactor.md).
- *Depuis la mise en scène* (vague 3 bis, [ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)) : **le héros non plus**. Tout le plateau, héros et ennemis, suit l'échelle unique `s` de
  `BoardUnit.of` — un pixel d'écran par pixel d'art en 1080p, arrondie à l'entier à 10 % près quand l'ombre du
  héros garde sa marge au-dessus du bord bas (`heroShadowClearance`, ADR-126), lissée sinon — ; la formule ci-dessus vit dans `handScaleFor`
  (`hand_geometry.dart`), que lisent la main (`handCardScaleFor`, × 0,88) et le HUD (`u = hudUnitFor(H)`, 1 en
  1080). Les mesures de mise en page se donnent en **px réf** — un pixel des maquettes 1080p —, × `s` sur le
  plateau, × `u` pour le HUD.

#### 8.4.2. Stratégies de Responsivité de l'UI Flutter (Patrons Unifiés)
Pour l'UI Flutter (notamment le système de tutoriel), quatre patrons majeurs de responsivité sont standardisés et doivent être appliqués :

1. **FittedBox Canvas Scaling Pattern** :
   - *Problématique* : Les illustrations complexes comportant du positionnement absolu ou des animations vectorielles fines (`Map`, `Combat Overview`, `Play Card`, etc.) subissent des chevauchements ou des yellow-black overflow stripes sur les petits écrans.
   - *Solution* : Définir l'illustration dans un conteneur rigide `SizedBox` de dimensions de référence (ex. `360x260`) et l'envelopper dans un widget `FittedBox` avec `fit: BoxFit.contain`.
   - *Code type* :
     ```dart
     Widget build(BuildContext context) {
       return Center(
         child: FittedBox(
           fit: BoxFit.contain,
           child: SizedBox(
             width: 360,
             height: 260,
             child: Stack(
               children: [ /* composants absolus */ ],
             ),
           ),
         ),
       );
     }
     ```

2. **LayoutBuilder Orientation Split Pattern** :
   - *Problématique* : Les affichages empilant verticalement des illustrations et des panneaux textuels (comme `TutorialScreen`) provoquent des écrasements verticaux critiques en orientation mobile paysage (hauteur verticale utile < 500px).
   - *Solution* : Utiliser `LayoutBuilder` pour détecter les dimensions utiles et commuter la structure d'affichage.
     - *Portrait* (ou largeur < 600px) : Structure `Column` (illustration en haut flex 6, description en bas flex 4).
     - *Paysage* (largeur > hauteur et hauteur < 500px, ou largeur >= 720px) : Structure `Row` (illustration à gauche flex 5, description à droite flex 5).

3. **Scrollable Container Pattern** :
   - *Problématique* : Les textes explicatifs dynamiques ou les grilles d'éléments débordent verticalement sur les petits écrans si le défilement est interdit.
   - *Solution* : Remplacer `NeverScrollableScrollPhysics` par `BouncingScrollPhysics` ou encapsuler les éléments extensibles dans des conteneurs `SingleChildScrollView`.

4. **Wrap and Grid Adaptation Pattern** :
   - *Problématique* : Les rangées horizontales d'éléments larges (badges de raretés, listes de cartes) causent des débordements horizontaux.
   - *Solution* : Utiliser `Wrap` (au lieu de `Row`) pour les flux de badges, des scrollviews horizontaux pour les rangées de cartes en main, et réorganiser les grilles d'éléments denses en layouts compacts (ex. grille 3x2 pour les types de nœuds).

### 8.5. Ce qu'une suite de tests garde

> [!IMPORTANT]
> **Les tests gardent les calculs, les données, les contrôleurs et la sauvegarde — pas les écrans**
> (D77, 2026-11-04 — [ADR-113](../_adr/ADR-113-les-tests-gardent-les-calculs-et-les-donnees.md),
> qui amende [ADR-108](../_adr/ADR-108-methode-par-vagues-calibree-plans-de-decisions-sans-simulation.md)).
> Un agent ne joue pas : les tests automatiques gardent ce qu'il ne verrait pas autrement —
> dégâts, statuts, coûts, stats, probabilités, XP ; chargement, intégrité référentielle,
> conventions d'id, `sync_assets` ; contrôleurs ; sauvegarde. **Aucun nouveau test d'écran** —
> mise en page, opacité, couleur, durée d'animation, présence d'un widget, texte affiché : ce qu'il
> aurait vérifié devient un point du fichier de tests manuels de la vague, que le propriétaire
> remplit.

- **Le critère, test par test** : « si ce test devenait rouge, le propriétaire le verrait-il tout
  de suite en jouant à l'écran concerné ? » Oui : pas de test. Non — un chiffre faux de quelques
  pour cent, un cas rare, une donnée corrompue, une sauvegarde perdue, une règle d'état — : un test
  de calcul ou de contrôleur.
- **Une règle logée dans un widget se sort en fonction pure** pour être testée
  (`signatureTileStateOf`, `signatureBandPlacement`, `StarterDraft`) ; à défaut, le test d'écran qui
  la garde reste — le soin du repos, le retour système de trois écrans, le plafond de rune relevé
  ([rapport du tri](../../docs/superpowers/reports/2026-11-04-vague-5-tri-des-tests-d-ecran.md)).
- **Trois règles de plus depuis le 2026-12-09** ([ADR-137](../_adr/ADR-137-ce-qu-un-test-garde.md),
  texte au [README du bestiaire](../../docs/chantiers/chantier_bestiaire/README.md) §6.5) : une fonction pure
  de position, de taille, d'ordre de dessin ou de texte affiché est de l'écran ; aucun test
  n'affirme une valeur d'équilibrage livrée ; le filet d'une refonte meurt avec sa vague.
- **Preuve rouge avant le code** pour un test de calcul : un test écrit après son code et jamais vu
  rouge ne prouve pas qu'il garde quelque chose (S15, vague 5).
