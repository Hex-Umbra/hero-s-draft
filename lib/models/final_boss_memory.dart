import 'package:meta/meta.dart';

import 'data/enemy_dialogues.dart';

/// Ce que le jeu retient du boss final, d'une run à l'autre (biomes, vague 6,
/// W30, M151).
@immutable
class FinalBossMemory {
  /// Les morts du héros contre lui, et les victoires.
  final int defeats;
  final int victories;

  /// Vrai dès que le dialogue du premier retour s'est ouvert.
  final bool returnHeard;

  /// Vrai du début d'un combat contre lui à sa fin : le trouver vrai à
  /// l'ouverture, c'est l'avoir abandonné.
  final bool fightOpen;

  /// La classe du dernier vainqueur ; nulle avant la première victoire. Rien ne
  /// la montre encore (M151).
  final String? lastVictor;

  const FinalBossMemory({
    this.defeats = 0,
    this.victories = 0,
    this.returnHeard = false,
    this.fightOpen = false,
    this.lastVictor,
  });

  /// Ce qu'il dira au prochain combat (M151) : l'abandon, puis le premier retour
  /// après une défaite, puis « Le secret », sinon le premier combat.
  DialogueSituation get greeting => switch (this) {
        _ when fightOpen => DialogueSituation.abandoned,
        _ when defeats > 0 && !returnHeard => DialogueSituation.firstReturn,
        _ when returnHeard || victories > 0 => DialogueSituation.secret,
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

  /// Un héros de la classe [heroClass] l'a vaincu.
  FinalBossMemory won(String heroClass) => _with(
        victories: victories + 1,
        fightOpen: false,
        lastVictor: heroClass,
      );

  /// Une nouvelle run referme le combat laissé ouvert, sans rien compter.
  FinalBossMemory forNewRun() => fightOpen ? _with(fightOpen: false) : this;

  FinalBossMemory _with({
    int? defeats,
    int? victories,
    bool? returnHeard,
    bool? fightOpen,
    String? lastVictor,
  }) =>
      FinalBossMemory(
        defeats: defeats ?? this.defeats,
        victories: victories ?? this.victories,
        returnHeard: returnHeard ?? this.returnHeard,
        fightOpen: fightOpen ?? this.fightOpen,
        lastVictor: lastVictor ?? this.lastVictor,
      );

  Map<String, dynamic> toJson() => {
        'defeats': defeats,
        'victories': victories,
        'returnHeard': returnHeard,
        'fightOpen': fightOpen,
        'lastVictor': lastVictor,
      };

  factory FinalBossMemory.fromJson(Map<String, dynamic> json) =>
      FinalBossMemory(
        defeats: json['defeats'] as int,
        victories: json['victories'] as int,
        returnHeard: json['returnHeard'] as bool,
        fightOpen: json['fightOpen'] as bool,
        lastVictor: json['lastVictor'] as String?,
      );
}
