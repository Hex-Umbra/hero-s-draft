import 'dart:math';

/// Le remplissage d'une barre de PV et sa traîne, en règle pure (spec P-05
/// vague 3 bis, A12 : la baisse animée de la barre du héros). Un coup : le
/// remplissage tombe d'un coup, la traîne le rejoint en [damageSeconds]. Un
/// soin : la traîne saute, le remplissage monte en [healSeconds].
class HealthTrail {
  HealthTrail(double value)
      : _fillFrom = value,
        _fillTo = value,
        _trailFrom = value,
        _trailTo = value;

  static const double damageSeconds = 1.2;
  static const double healSeconds = 0.5;

  double _fillFrom;
  double _fillTo;
  double _trailFrom;
  double _trailTo;
  double _elapsed = 0;
  double _duration = 0;

  double get fill => _at(_fillFrom, _fillTo);
  double get trail => _at(_trailFrom, _trailTo);

  void setTarget(double value) {
    if (value == _fillTo) return;
    final fillNow = fill;
    final trailNow = trail;
    if (value < _fillTo) {
      _fillFrom = value;
      _trailFrom = trailNow;
      _duration = damageSeconds;
    } else {
      _fillFrom = fillNow;
      _trailFrom = value;
      _duration = healSeconds;
    }
    _fillTo = value;
    _trailTo = value;
    _elapsed = 0;
  }

  void advance(double dt) => _elapsed = min(_duration, _elapsed + dt);

  double _at(double from, double to) {
    if (_duration <= 0) return to;
    final t = _elapsed / _duration;
    return from + (to - from) * (1 - (1 - t) * (1 - t));
  }
}
