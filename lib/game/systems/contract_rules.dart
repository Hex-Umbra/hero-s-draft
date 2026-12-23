import 'dart:math' show min;

import '../../models/contract_ledger.dart';
import '../../models/data/contract_data.dart';
import '../../models/enemy_instance.dart';
import '../../models/entity_stats.dart';
import '../../models/status_effect.dart';
import '../services/effect_resolver.dart';

/// Une signature : le porteur du Contrat, après elle, et ce qui s'est signé.
typedef ContractSignature = ({EnemyInstance bearer, SignedContract entry});

/// Le devenir d'un Contrat tendu : encore à signer, signé par l'un ou l'autre,
/// ou éteint sans signature.
enum ContractFate { offered, signedByHero, signedByBearer, lapsed }

/// Les règles pures des Contrats (biomes, vague 4, F15 à F22) : quand un porteur
/// en tend un, et ce qu'il gagne à signer celui que le héros refuse.
/// `CombatController` les applique à l'ouverture du tour du héros et à sa
/// signature, `TurnPhaseManager` à chaque intention résolue.
abstract final class ContractRules {
  /// La durée d'une Puissance de Contrat : tout le combat.
  static const int mightTurns = 99;

  /// [enemy] au début d'un tour du héros (F17) : le prochain Contrat tendu s'il
  /// annonce une intention qui porte `offers`, gelé ou non ; sinon plus rien de
  /// tendu.
  static EnemyInstance opened(EnemyInstance enemy) {
    final trait = enemy.data.contracts;
    final offers = trait != null &&
        enemy.stats.currentPv > 0 &&
        (enemy.currentIntent?.offers ?? false);
    if (offers) {
      return enemy.copyWith(ledger: enemy.ledger.offering(trait.list));
    }
    return lapsed(enemy);
  }

  /// [enemy], son offre éteinte sans signature ; lui-même sans offre.
  static EnemyInstance lapsed(EnemyInstance enemy) => enemy.ledger.offer == null
      ? enemy
      : enemy.copyWith(ledger: enemy.ledger.withoutOffer());

  /// [enemy], son tour joué (F19) : il signe le Contrat encore tendu et prend
  /// son gain, hors de toute échelle ; lui-même sans offre, ou à 0 PV. Ses coups
  /// de plus ne s'écrivent pas : `EnemyInstance.effectiveEffect` les lit dans ses
  /// Contrats.
  static EnemyInstance signedByBearer(EnemyInstance enemy) {
    final offer = enemy.ledger.offer;
    if (offer == null || enemy.stats.currentPv <= 0) return enemy;
    final stats = enemy.stats;
    return enemy.copyWith(
      ledger: enemy.ledger.signedBy(ContractParty.bearer),
      stats: switch (offer.bearer.kind) {
        ContractGainKind.might =>
          stats.addStatus(might(offer.bearer.value, enemy.id)),
        ContractGainKind.heal => stats.copyWith(
            currentPv: min(
              stats.maxPv,
              stats.currentPv + healOf(stats, offer.bearer.value),
            ),
          ),
        ContractGainKind.hits => stats,
        ContractGainKind.mana =>
          throw StateError("un ennemi n'a pas de mana à gagner"),
      },
    );
  }

  /// Ce qu'est devenu le Contrat que [bearer], nul s'il a quitté le plateau, a
  /// tendu en [rank]e, quand [signedBefore] étaient déjà signés.
  static ContractFate fateOf(
    EnemyInstance? bearer, {
    required int rank,
    required int signedBefore,
  }) {
    final ledger = bearer?.ledger;
    if (ledger == null) return ContractFate.lapsed;
    if (ledger.offer != null && ledger.offered == rank) {
      return ContractFate.offered;
    }
    return switch (ledger.signed.elementAtOrNull(signedBefore)?.party) {
      ContractParty.hero => ContractFate.signedByHero,
      ContractParty.bearer => ContractFate.signedByBearer,
      null => ContractFate.lapsed,
    };
  }

  /// La Puissance d'un Contrat de l'ennemi [bearerId], à la source de cet
  /// ennemi.
  static StatusEffect might(int value, String bearerId) =>
      EffectResolver.createStatus(
        'might',
        value,
        mightTurns,
        sourceId: StatusSource.contract(bearerId),
      )!;

  /// Les PV que rendent [percent] % des PV max de [stats], arrondis.
  static int healOf(EntityStats stats, int percent) =>
      (stats.maxPv * percent / 100).round();

  /// Le mana que ses Contrats donnent au héros à chaque début de tour (F18) :
  /// ceux des porteurs de [enemies] qui vivent.
  static int manaPerTurn(Iterable<EnemyInstance> enemies) => enemies
      .where((enemy) => enemy.stats.currentPv > 0)
      .fold(
        0,
        (sum, enemy) =>
            sum +
            enemy.ledger.gained(ContractParty.hero, ContractGainKind.mana),
      );

  /// Les signatures, du héros ou d'un porteur, faites entre [before] et
  /// [after], deux états du plateau, dans l'ordre du plateau. Un ennemi absent
  /// de [before] entre ou se relève : ses Contrats passés n'y sont pas neufs.
  static List<ContractSignature> signedBetween(
    Iterable<EnemyInstance> before,
    Iterable<EnemyInstance> after,
  ) {
    final known = {
      for (final enemy in before) enemy.id: enemy.ledger.signed.length,
    };
    return [
      for (final enemy in after)
        if (known[enemy.id] case final count?)
          for (final entry in enemy.ledger.signed.skip(count))
            (bearer: enemy, entry: entry),
    ];
  }

  /// Les cris, dans [locale], des porteurs qui ont signé à la place du héros
  /// entre [before] et [after] (F19).
  static Set<String> cries(
    Iterable<EnemyInstance> before,
    Iterable<EnemyInstance> after,
    String locale,
  ) =>
      {
        for (final (:bearer, :entry) in signedBetween(before, after))
          if (entry.party == ContractParty.bearer)
            ?bearer.data.contracts?.shoutOf(locale),
      };
}
