import 'package:meta/meta.dart';

/// Un acte du Recommencement (biomes, vague 6, W21) ; [key] est son écriture
/// dans un fichier.
enum RewindAct {
  /// La main du début de ce tour revient au début du suivant.
  dejaVu('deja_vu'),

  /// L'attaque jouée se rejoue aussitôt.
  again('again');

  final String key;

  const RewindAct(this.key);

  /// L'acte écrit [key] ; nul si aucun ne l'est.
  static RewindAct? ofKey(Object? key) =>
      values.where((act) => act.key == key).firstOrNull;
}

/// Où en est le Recommencement d'un porteur de `rewind` depuis son réveil
/// (biomes, vague 6, W21, M147). Un étourdissement le remet à neuf. Jamais
/// sauvegardé : un combat ne l'est pas.
@immutable
class RewindState {
  /// L'acte qu'il annonce à côté de son intention ; nul tant qu'il est étourdi.
  final RewindAct? act;

  /// Le rang de l'acte suivant dans la liste du trait.
  final int step;

  /// Vrai si une attaque est partie depuis son réveil.
  final bool hasStruck;

  /// Vrai entre l'attaque d'un `again` et sa reprise.
  final bool isReplaying;

  const RewindState({
    this.act,
    this.step = 0,
    this.hasStruck = false,
    this.isReplaying = false,
  });

  /// Lui, l'acte suivant de [acts] annoncé. Un `again` sans attaque à rejouer
  /// attend, et `deja_vu`, si le trait l'a, revient à sa place.
  RewindState announced(List<RewindAct> acts) {
    final due = acts[step % acts.length];
    final waits = due == RewindAct.again && !hasStruck;
    return RewindState(
      act: !waits
          ? due
          : acts.contains(RewindAct.dejaVu)
              ? RewindAct.dejaVu
              : null,
      step: waits ? step : step + 1,
      hasStruck: hasStruck,
    );
  }

  /// Lui, son attaque partie : elle se rejoue si `again` est annoncé.
  RewindState struck() => RewindState(
        act: act,
        step: step,
        hasStruck: true,
        isReplaying: act == RewindAct.again,
      );

  /// Lui, sa reprise jouée.
  RewindState replayed() =>
      RewindState(act: act, step: step, hasStruck: hasStruck);
}

/// La main qu'un `deja_vu` rendra (biomes, vague 6, W21) : les ids des cartes
/// tenues au début du tour où [bearerId] l'annonce.
@immutable
class NotedHand {
  final String bearerId;
  final List<String> cardIds;

  NotedHand(this.bearerId, List<String> cardIds)
      : cardIds = List.unmodifiable(cardIds);
}
