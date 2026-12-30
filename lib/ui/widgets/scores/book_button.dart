import 'package:material_ui/material_ui.dart';

import 'book_style.dart';

/// Un bouton du livre des scores : son nom, écrit à la main à l'encre rouge.
class BookButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const BookButton({super.key, required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: BookColors.action,
          padding: const EdgeInsets.all(bookUnit),
        ),
        child: Text(label, style: BookText.hand(2.3, color: BookColors.action)),
      );
}
