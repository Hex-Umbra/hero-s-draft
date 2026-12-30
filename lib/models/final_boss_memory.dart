import 'package:meta/meta.dart';

import 'data/enemy_dialogues.dart';

/// Ce que le jeu retient du boss final, d'une run à l'autre (biomes, vague 6,
/// W30, M151). Chaque victoire en ouvre une neuve, au nom du nouveau vainqueur
/// (vague 7, M172).
@immutable
class FinalBossMemory {
  /// Les morts du héros contre lui.
  final int defeats;

  /// Vrai dès que le dialogue du premier retour s'est ouvert.
  final bool returnHeard;

  /// Vrai du début d'un combat contre lui à sa fin : le trouver vrai à
  /// l'ouverture, c'est l'avoir abandonné.
  final bool fightOpen;

  /// La classe du dernier vainqueur, le boss final des runs à naître (vague 7,
  /// M171) ; nulle avant la première victoire.
  final String? lastVictor;

  const FinalBossMemory({
    this.defeats = 0,
    this.returnHeard = false,
    this.fightOpen = false,
    this.lastVictor,
  });

  /// Ce qu'il dira au prochain combat (M151) : l'abandon, puis le premier retour
  /// après une défaite, puis les suivants, dont les mots sont ceux de `secret`
  /// (vague 7, H11), sinon le premier combat.
  DialogueSituation get greeting => switch (this) {
        _ when fightOpen => DialogueSituation.abandoned,
        _ when defeats > 0 && !returnHeard => DialogueSituation.firstReturn,
        _ when returnHeard => DialogueSituation.secret,
        _ => DialogueSituation.firstFight,
      };

  /// Le combat s'ouvre, sur [greeting].
  FinalBossMemory entered() => _with(
        returnHeard: returnHeard || greeting == DialogueSituation.firstReturn,
        fightOpen: true,
      );

  /// Le héros meurt contre lui ; rien hors d'un combat ouvert.
  FinalBossMemory lost() =>
      fightOpen ? _with(defeats: defeats + 1, fightOpen: false) : this;

  /// Une nouvelle run referme le combat laissé ouvert, sans rien compter.
  FinalBossMemory forNewRun() => fightOpen ? _with(fightOpen: false) : this;

  FinalBossMemory _with({int? defeats, bool? returnHeard, bool? fightOpen}) =>
      FinalBossMemory(
        defeats: defeats ?? this.defeats,
        returnHeard: returnHeard ?? this.returnHeard,
        fightOpen: fightOpen ?? this.fightOpen,
        lastVictor: lastVictor,
      );

  Map<String, dynamic> toJson() => {
        'defeats': defeats,
        'returnHeard': returnHeard,
        'fightOpen': fightOpen,
        'lastVictor': lastVictor,
      };

  /// Une mémoire de la `0.7.6`, à sa clé `victories`, comptait pour tous les boss
  /// à la fois (vague 7, H10) : avec un vainqueur, elle est neuve à son nom ; sans
  /// lui, elle est celle du boss d'avant toute victoire, et se garde.
  factory FinalBossMemory.fromJson(Map<String, dynamic> json) {
    final lastVictor = json['lastVictor'] as String?;
    if (json.containsKey('victories') && lastVictor != null) {
      return FinalBossMemory(lastVictor: lastVictor);
    }
    return FinalBossMemory(
      defeats: json['defeats'] as int,
      returnHeard: json['returnHeard'] as bool,
      fightOpen: json['fightOpen'] as bool,
      lastVictor: lastVictor,
    );
  }
}
