import 'package:firin_muhafizlari/audio/sound_manager.dart';
import 'package:firin_muhafizlari/main.dart';
import 'package:firin_muhafizlari/models/level_config.dart';
import 'package:firin_muhafizlari/storage/progress_repository.dart';
import 'package:firin_muhafizlari/theme/bakery_theme.dart';
import 'package:firin_muhafizlari/ui/almanac_screen.dart';
import 'package:firin_muhafizlari/ui/game_screen.dart';
import 'package:firin_muhafizlari/ui/level_select_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<ProgressRepository> createTestRepo() async {
    SharedPreferences.setMockInitialValues({});
    return ProgressRepository.create();
  }

  testWidgets('MainMenu, LevelSelect, and Almanac render cleanly on portrait phone (390x844)', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repo = await createTestRepo();
    final sound = SoundManager(enabled: false);

    await tester.pumpWidget(
      FirinMuhafizlariApp(repository: repo, soundManager: sound),
    );
    await tester.pumpAndSettle();

    expect(find.text('FIRIN MUHAFIZLARI'), findsOneWidget);
    expect(find.byKey(const Key('btn_play_now')), findsOneWidget);
    expect(find.byKey(const Key('btn_level_select')), findsOneWidget);
    expect(find.byKey(const Key('btn_almanac')), findsOneWidget);

    // Navigate to Level Select
    await tester.tap(find.byKey(const Key('btn_level_select')));
    await tester.pumpAndSettle();
    expect(find.text('Fırın Yolculuğu'), findsOneWidget);
    expect(find.text('Sabah Açılışı'), findsOneWidget);
    expect(find.text('Büyük Fırın Baskını'), findsOneWidget);

    // Pop back to menu and open Almanac (Tarif Kitabı)
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_almanac')));
    await tester.pumpAndSettle();
    expect(find.text('Usta Fırıncı Tarif Kitabı'), findsOneWidget);
    expect(find.text('Mayalı Fener'), findsOneWidget);

    await tester.tap(find.text('Düşmanlar (6)'));
    await tester.pumpAndSettle();
    expect(find.text('Yanık Tost Akıncısı'), findsOneWidget);
  });

  testWidgets('GameScreen renders HUD, 5x8 Flame board, dock cards, speed toggle, and pause modal without overflow', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repo = await createTestRepo();
    final sound = SoundManager(enabled: false);

    await tester.pumpWidget(
      MaterialApp(
        theme: BakeryTheme.build(),
        home: GameScreen(
          levelConfig: CampaignLevels.byNumber(5),
          repository: repo,
          soundManager: sound,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    // All 6 defender cards render in Level 5 dock without overflow
    expect(find.byKey(const Key('hud_yeast_value')), findsOneWidget);
    expect(find.text('225'), findsOneWidget);
    expect(find.byKey(const Key('card_yeast_lantern')), findsOneWidget);
    expect(find.byKey(const Key('card_cookie_archer')), findsOneWidget);
    expect(find.byKey(const Key('card_waffle_shield')), findsOneWidget);
    expect(find.byKey(const Key('card_mint_macaron')), findsOneWidget);
    expect(find.byKey(const Key('card_double_pretzel')), findsOneWidget);
    expect(find.byKey(const Key('card_cinnamon_bomb')), findsOneWidget);

    // Toggle speed 1x -> 2x
    expect(find.text('1×'), findsOneWidget);
    await tester.tap(find.byKey(const Key('btn_speed')));
    await tester.pump();
    expect(find.text('2×'), findsOneWidget);

    // Open pause modal
    await tester.tap(find.byKey(const Key('btn_pause')));
    await tester.pump();
    expect(find.text('Oyun Duraklatıldı'), findsOneWidget);

    // Resume game
    await tester.tap(find.text('Devam Et'));
    await tester.pump();
    expect(find.text('Oyun Duraklatıldı'), findsNothing);
  });

  testWidgets('LevelSelectScreen and AlmanacScreen render cleanly standalone', (tester) async {
    final repo = await createTestRepo();
    final sound = SoundManager(enabled: false);

    await tester.pumpWidget(
      MaterialApp(
        theme: BakeryTheme.build(),
        home: LevelSelectScreen(repository: repo, soundManager: sound),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sabah Açılışı'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: BakeryTheme.build(),
        home: const AlmanacScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Muhafızlar (6)'), findsOneWidget);
  });
}
