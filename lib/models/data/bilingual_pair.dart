/// La paire `<prefix>_fr`, `<prefix>_en` de [json] : exigée, deux textes non
/// vides.
(String, String) bilingualPair(Map<String, dynamic> json, String prefix) {
  final fr = json['${prefix}_fr'];
  final en = json['${prefix}_en'];
  if (fr is! String || fr.isEmpty || en is! String || en.isEmpty) {
    throw FormatException(
      '`${prefix}_fr` et `${prefix}_en` sont exigés ensemble, non vides',
    );
  }
  return (fr, en);
}
