import 'package:meta/meta.dart';

import 'data/contract_data.dart';

/// Qui a signé un Contrat : le héros, ou l'ennemi qui le proposait.
enum ContractParty { hero, bearer }

/// Un Contrat signé, et par qui.
@immutable
class SignedContract {
  final ContractData contract;
  final ContractParty party;

  const SignedContract(this.contract, this.party);
}

/// Les Contrats d'un porteur du trait `contracts` (biomes, vague 4, F16) :
/// celui qu'il tend, ceux qui sont signés, et le rang du prochain. Ils vivent
/// avec lui, hors du deck, et ne se sauvegardent jamais : un combat ne l'est pas.
@immutable
class ContractLedger {
  /// Celui qu'il tend en ce moment ; nul s'il est signé, éteint, ou si aucun ne
  /// l'est ce tour.
  final ContractData? offer;

  /// Combien il en a tendu depuis le début du combat : le rang du prochain, qui
  /// ne revient jamais en arrière (F17).
  final int offered;

  /// Les signés, dans l'ordre des signatures.
  final List<SignedContract> signed;

  const ContractLedger({
    this.offer,
    this.offered = 0,
    this.signed = const [],
  });

  /// Lui, le prochain Contrat de [list] tendu, le premier après le dernier.
  ContractLedger offering(List<ContractData> list) => ContractLedger(
        offer: list[offered % list.length],
        offered: offered + 1,
        signed: signed,
      );

  /// Lui, le Contrat tendu signé par [party].
  ContractLedger signedBy(ContractParty party) => ContractLedger(
        offered: offered,
        signed: List.unmodifiable([...signed, SignedContract(offer!, party)]),
      );

  /// Lui, plus rien de tendu ; lui-même s'il ne tendait rien.
  ContractLedger withoutOffer() =>
      offer == null ? this : ContractLedger(offered: offered, signed: signed);

  /// Lui, tout éteint, sauf le rang du prochain (F22).
  ContractLedger voided() => ContractLedger(offered: offered);

  /// Lui, sans les signatures dont le rang est dans [ranks] : ce que l'écran
  /// montre tant que leur parchemin vole encore.
  ContractLedger without(Set<int> ranks) => ContractLedger(
        offer: offer,
        offered: offered,
        signed: [
          for (final (rank, entry) in signed.indexed)
            if (!ranks.contains(rank)) entry,
        ],
      );

  /// Ceux que [party] a signés, une entrée par sorte, dans l'ordre de leur
  /// première signature, chacune avec leur nombre.
  List<({ContractData contract, int count})> groupsOf(ContractParty party) {
    final counts = <String, ({ContractData contract, int count})>{};
    for (final SignedContract(:contract, party: signer) in signed) {
      if (signer != party) continue;
      final count = counts[contract.id]?.count ?? 0;
      counts[contract.id] = (contract: contract, count: count + 1);
    }
    return [...counts.values];
  }

  /// Combien de Contrats [party] a signés.
  int countOf(ContractParty party) =>
      signed.where((entry) => entry.party == party).length;

  /// La somme des gains [kind] que ses Contrats donnent à [party].
  int gained(ContractParty party, ContractGainKind kind) {
    var sum = 0;
    for (final SignedContract(:contract, party: signer) in signed) {
      if (signer != party) continue;
      final gain = switch (party) {
        ContractParty.hero => contract.hero,
        ContractParty.bearer => contract.bearer,
      };
      if (gain.kind == kind) sum += gain.value;
    }
    return sum;
  }
}
