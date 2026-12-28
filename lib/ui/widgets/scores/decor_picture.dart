import 'package:material_ui/material_ui.dart';

import '../../../game/systems/decor_fit.dart';
import '../../../models/data/location_data.dart';

/// Le décor de combat d'un lieu, à sa taille de décor : son fond, puis ses
/// pièces, pour une run qui a visité les biomes [order] (biomes, vague 6, W6).
class DecorPicture extends StatelessWidget {
  final LocationAssets location;
  final List<String> order;
  final FilterQuality filterQuality;

  const DecorPicture({
    super.key,
    required this.location,
    required this.order,
    required this.filterQuality,
  });

  @override
  Widget build(BuildContext context) {
    final background = location.decorFor(DecorScreen.combat);
    return SizedBox(
      width: decorWidth,
      height: decorHeight,
      child: Stack(
        children: [
          if (background != null)
            Positioned.fill(child: _image(background)),
          for (final (:path, :frame) in location.decorPiecesFor(order))
            Positioned(
              left: frame.left.toDouble(),
              top: frame.top.toDouble(),
              width: frame.width.toDouble(),
              height: frame.height.toDouble(),
              child: _image(path),
            ),
        ],
      ),
    );
  }

  Widget _image(String path) =>
      Image.asset(path, fit: BoxFit.fill, filterQuality: filterQuality);
}
