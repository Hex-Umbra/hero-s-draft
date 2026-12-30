import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../game/controllers/game_ready_provider.dart';
import 'home_screen.dart';

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ready = ref.watch(gameReadyProvider);

    return Scaffold(
      body: Center(
        child: ready.when(
          data: (_) =>
              const HomeScreen(), // Le jeu est prêt : l'écran d'accueil
          loading: () =>
              const CircularProgressIndicator(), // Pendant le chargement
          error: (error, stack) =>
              Text('Erreur de chargement: $error'), // En cas d'erreur
        ),
      ),
    );
  }
}
