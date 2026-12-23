import 'package:flame/flame.dart';
import 'package:material_ui/material_ui.dart';

import '../audio/sound_manager.dart';
import '../models/level_config.dart';
import '../storage/progress_repository.dart';
import '../theme/bakery_theme.dart';
import 'almanac_screen.dart';
import 'game_screen.dart';
import 'level_select_screen.dart';

/// Constrains desktop/web viewports into a crisp mobile portrait stage while
/// filling full screen edge-to-edge on actual smartphones.
class PortraitMobileShell extends StatelessWidget {
  const PortraitMobileShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF24120C),
      alignment: Alignment.center,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: child,
      ),
    );
  }
}

class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({
    super.key,
    required this.repository,
    required this.soundManager,
  });

  final ProgressRepository repository;
  final SoundManager soundManager;

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> {
  late PlayerProgress _progress;
  bool _precached = false;

  @override
  void initState() {
    super.initState();
    _progress = widget.repository.load();
    widget.soundManager.setMuted(_progress.muted);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_precached) {
      _precached = true;
      _precacheAllGameAssets();
    }
  }

  Future<void> _precacheAllGameAssets() async {
    const assetFiles = [
      'yeast_lantern.png',
      'cookie_archer.png',
      'waffle_shield.png',
      'mint_macaron.png',
      'double_pretzel.png',
      'cinnamon_bomb.png',
      'burnt_toast.png',
      'pan_helm_loaf.png',
      'oven_wisp.png',
      'dough_slime.png',
      'mini_crumb.png',
      'charcoal_golem.png',
      'yeast_orb.png',
      'rolling_pin.png',
    ];
    Flame.images.prefix = 'assets/images/';
    for (final file in assetFiles) {
      if (!mounted) return;
      try {
        precacheImage(AssetImage('assets/images/$file'), context).ignore();
      } catch (_) {}
      try {
        Flame.images.load(file).then((_) {}, onError: (_) {});
      } catch (_) {}
    }
    widget.soundManager.preloadAll().ignore();
  }

  void _reloadProgress() {
    if (!mounted) return;
    setState(() {
      _progress = widget.repository.load();
    });
  }

  Future<void> _toggleMute() async {
    final nextMuted = !_progress.muted;
    widget.soundManager.setMuted(nextMuted);
    final updated = await widget.repository.setMuted(nextMuted);
    if (!mounted) return;
    setState(() => _progress = updated);
    if (!nextMuted) {
      widget.soundManager.play(SoundEffect.collect);
    }
  }

  Future<void> _openLevelSelect() async {
    widget.soundManager.play(SoundEffect.place);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LevelSelectScreen(
          repository: widget.repository,
          soundManager: widget.soundManager,
        ),
      ),
    );
    _reloadProgress();
  }

  Future<void> _openQuickPlay() async {
    widget.soundManager.play(SoundEffect.place);
    final nextLevel = _progress.highestUnlockedLevel;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
          levelConfig: CampaignLevels.byNumber(nextLevel),
          repository: widget.repository,
          soundManager: widget.soundManager,
        ),
      ),
    );
    _reloadProgress();
  }

  Future<void> _openEndless() async {
    if (!_progress.endlessUnlocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Sonsuz Mod, 5. bölümü tamamladığında açılır!',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          backgroundColor: BakeryColors.espresso,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    widget.soundManager.play(SoundEffect.place);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
          levelConfig: CampaignLevels.endlessConfig(),
          repository: widget.repository,
          soundManager: widget.soundManager,
        ),
      ),
    );
    _reloadProgress();
  }

  Future<void> _openAlmanac() async {
    widget.soundManager.play(SoundEffect.place);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const AlmanacScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PortraitMobileShell(
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFFFF4E0),
                Color(0xFFF6E1BF),
                Color(0xFFEAC798),
              ],
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top bar: Star tally + Mute toggle
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: BakeryColors.espresso,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: BakeryColors.goldenYeast,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: BakeryColors.goldenGlow,
                              size: 18,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${_progress.totalStars} / ${CampaignLevels.totalCampaignLevels * 3}',
                              style: const TextStyle(
                                color: BakeryColors.creamBg,
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: _toggleMute,
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: BakeryColors.creamBg,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: BakeryColors.espresso,
                              width: 2,
                            ),
                          ),
                          child: Icon(
                            _progress.muted
                                ? Icons.volume_off_rounded
                                : Icons.volume_up_rounded,
                            color: BakeryColors.espresso,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Title Emblem
                  const Text(
                    'FIRIN MUHAFIZLARI',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      color: BakeryColors.espresso,
                      letterSpacing: 0.4,
                      height: 1.05,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Tatlı Tezgâhın Son Savunması',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: BakeryColors.cinnamon,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Handcrafted Storybook Hero Card
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: BakeryColors.espresso,
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: BakeryColors.espresso.withValues(alpha: 0.25),
                          blurRadius: 14,
                          offset: const Offset(0, 7),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: AspectRatio(
                      aspectRatio: 16 / 10,
                      child: Image.asset(
                        'assets/images/menu_hero.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Primary CTA: Continue / Play current unlocked level
                  _BakeryActionButton(
                    key: const Key('btn_play_now'),
                    label: 'BÖLÜM ${_progress.highestUnlockedLevel} — OYNA',
                    subtitle: CampaignLevels.byNumber(
                      _progress.highestUnlockedLevel,
                    ).title,
                    icon: Icons.play_arrow_rounded,
                    background: const Color(0xFFD96B27),
                    onPressed: _openQuickPlay,
                  ),

                  const SizedBox(height: 12),

                  // Campaign Map button
                  _BakeryActionButton(
                    key: const Key('btn_level_select'),
                    label: 'BÖLÜM HARİTASI',
                    subtitle: '5 el yapımı fırın bölümü',
                    icon: Icons.map_rounded,
                    background: BakeryColors.cinnamon,
                    onPressed: _openLevelSelect,
                  ),

                  const SizedBox(height: 12),

                  // Secondary Row: Endless + Almanac
                  Row(
                    children: [
                      Expanded(
                        child: _CompactMenuCard(
                          key: const Key('btn_endless'),
                          title: 'Sonsuz Mod',
                          subtitle: _progress.endlessUnlocked
                              ? (_progress.endlessBestWave > 0
                                  ? 'Rekor: Dalga ${_progress.endlessBestWave}'
                                  : 'Açıldı!')
                              : 'Bölüm 5 kilidi',
                          icon: _progress.endlessUnlocked
                              ? Icons.all_inclusive_rounded
                              : Icons.lock_rounded,
                          tint: _progress.endlessUnlocked
                              ? const Color(0xFF3E9C5C)
                              : BakeryColors.espressoMuted,
                          onTap: _openEndless,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _CompactMenuCard(
                          key: const Key('btn_almanac'),
                          title: 'Tarif Kitabı',
                          subtitle: 'Muhafız & Düşmanlar',
                          icon: Icons.menu_book_rounded,
                          tint: const Color(0xFF3C8C88),
                          onTap: _openAlmanac,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Quick one-handed play tip strip
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: BakeryColors.creamBg.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: BakeryColors.warmOak,
                        width: 1.5,
                      ),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.touch_app_rounded,
                          color: BakeryColors.cinnamon,
                          size: 20,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Tek elle oyna: Altın Mayaları dokunarak veya parmağını kaydırarak topla; kartları sürükle ya da dokunarak yerleştir.',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: BakeryColors.espressoMuted,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BakeryActionButton extends StatelessWidget {
  const _BakeryActionButton({
    super.key,
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.background,
    required this.onPressed,
  });

  final String label;
  final String subtitle;
  final IconData icon;
  final Color background;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(20),
      elevation: 4,
      shadowColor: BakeryColors.espresso.withValues(alpha: 0.35),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: BakeryColors.espresso, width: 2.5),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: BakeryColors.creamBg.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: BakeryColors.creamBg, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        color: BakeryColors.creamBg,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: BakeryColors.creamBg.withValues(alpha: 0.9),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: BakeryColors.creamBg,
                size: 26,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactMenuCard extends StatelessWidget {
  const _CompactMenuCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.tint,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color tint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: BakeryColors.creamBg,
      borderRadius: BorderRadius.circular(18),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: BakeryColors.espresso, width: 2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: tint, size: 20),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w900,
                  color: BakeryColors.espresso,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: BakeryColors.espressoMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
