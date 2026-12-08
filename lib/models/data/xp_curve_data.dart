import 'dart:math' show max, min;

/// La courbe d'XP de la run (spec P-43 E3, §3.2 ; D24, D58, D67) : le prix
/// d'un niveau, par acte, lu dans `assets/data/xp_curve.json`.
///
/// Un document de configuration, pas une entité : ni id, ni dossier, hors de
/// l'éditeur de contenu, comme `audio.json`. Le palier d'un niveau en est
/// **dérivé** à chaque lecture, jamais stocké (A8). Sa table est celle de la
/// vague 7 (A27) : le palier de l'acte a vaut 115 × B(a) / 28, aux 5 près.
class XpCurveData {
  /// Le prix d'un niveau à l'acte 1, 2, … ; au-delà de la table, il suit le
  /// budget normal (A27).
  final List<int> xpPerLevelByAct;

  /// Le budget normal d'un acte (`EncounterRulesData.budgetAt`), sur lequel la
  /// table se prolonge. Nul pour une courbe construite à la main : la dernière
  /// valeur se répète alors (D67).
  final double Function(int act)? budgetAt;

  const XpCurveData(this.xpPerLevelByAct, {this.budgetAt});

  /// Le palier d'XP à l'acte [act] : l'acte borné à 1 en dessous ; au-delà de
  /// la table, le dernier palier mis à l'échelle du budget, 3 325 × B(a) /
  /// B(15) pour une table de quinze actes.
  int thresholdFor(int act) {
    final last = xpPerLevelByAct.length;
    final budget = budgetAt;
    if (act > last && budget != null) {
      return (xpPerLevelByAct.last * budget(act) / budget(last)).round();
    }
    return xpPerLevelByAct[min(max(act, 1), last) - 1];
  }

  /// Refuse une table absente ou vide, et tout palier qui n'est pas un
  /// entier d'au moins 1 : un palier nul ferait boucler `gainXp` sans fin.
  factory XpCurveData.fromJson(
    Map<String, dynamic> json, {
    double Function(int act)? budgetAt,
  }) {
    final raw = json['xpPerLevelByAct'];
    if (raw is! List || raw.isEmpty) {
      throw const FormatException(
        'xp_curve : "xpPerLevelByAct" doit etre une liste non vide d entiers',
      );
    }
    final values = <int>[];
    for (final value in raw) {
      if (value is! int || value < 1) {
        throw FormatException(
          'xp_curve : "xpPerLevelByAct" porte "$value" ; un palier est un '
          'entier d au moins 1',
        );
      }
      values.add(value);
    }
    return XpCurveData(List.unmodifiable(values), budgetAt: budgetAt);
  }
}
