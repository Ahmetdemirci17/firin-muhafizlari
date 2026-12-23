import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'audio/sound_manager.dart';
import 'storage/progress_repository.dart';
import 'theme/bakery_theme.dart';
import 'ui/main_menu_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  final repository = await ProgressRepository.create();
  final progress = repository.load();
  final soundManager = SoundManager(muted: progress.muted);

  runApp(
    FirinMuhafizlariApp(
      repository: repository,
      soundManager: soundManager,
    ),
  );
}

class FirinMuhafizlariApp extends StatelessWidget {
  const FirinMuhafizlariApp({
    super.key,
    required this.repository,
    required this.soundManager,
  });

  final ProgressRepository repository;
  final SoundManager soundManager;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fırın Muhafızları',
      debugShowCheckedModeBanner: false,
      theme: BakeryTheme.build(),
      home: MainMenuScreen(
        repository: repository,
        soundManager: soundManager,
      ),
    );
  }
}
