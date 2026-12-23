import 'package:material_ui/material_ui.dart';

import '../audio/sound_manager.dart';
import '../models/defender_spec.dart';
import '../models/level_config.dart';
import '../storage/progress_repository.dart';
import '../theme/bakery_theme.dart';
import 'game_screen.dart';
import 'main_menu_screen.dart';

class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({
    super.key,
    required this.repository,
    required this.soundManager,
  });

  final ProgressRepository repository;
  final SoundManager soundManager;

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  late PlayerProgress _progress;

  @override
  void initState() {
    super.initState();
    _progress = widget.repository.load();
  }

  Future<void> _launchLevel(LevelConfig config) async {
    widget.soundManager.play(SoundEffect.place);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
          levelConfig: config,
          repository: widget.repository,
          soundManager: widget.soundManager,
        ),
      ),
    );
    if (!mounted) return;
    setState(() {
      _progress = widget.repository.load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return PortraitMobileShell(
      child: Scaffold(
        backgroundColor: BakeryColors.parchment,
        appBar: AppBar(
          backgroundColor: BakeryColors.espresso,
          foregroundColor: BakeryColors.creamBg,
          title: const Text(
            'Fırın Yolculuğu',
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: Row(
                children: [
                  const Icon(
                    Icons.star_rounded,
                    color: BakeryColors.goldenGlow,
                    size: 20,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${_progress.totalStars}/${CampaignLevels.totalCampaignLevels * 3}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: BakeryColors.creamBg,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            for (final level in CampaignLevels.all) ...[
              _LevelCard(
                level: level,
                unlocked: _progress.isLevelUnlocked(level.levelNumber),
                stars: _progress.starsFor(level.levelNumber),
                onTap: () => _launchLevel(level),
              ),
              const SizedBox(height: 12),
            ],
            _EndlessCard(
              unlocked: _progress.endlessUnlocked,
              bestWave: _progress.endlessBestWave,
              bestScore: _progress.endlessBestScore,
              onTap: () => _launchLevel(CampaignLevels.endlessConfig()),
            ),
          ],
        ),
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.level,
    required this.unlocked,
    required this.stars,
    required this.onTap,
  });

  final LevelConfig level;
  final bool unlocked;
  final int stars;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final unlockSpec = level.newlyUnlockedDefender != null
        ? DefenderCatalog.of(level.newlyUnlockedDefender!)
        : null;

    return Opacity(
      opacity: unlocked ? 1.0 : 0.62,
      child: Material(
        color: BakeryColors.creamBg,
        borderRadius: BorderRadius.circular(18),
        elevation: unlocked ? 3 : 0,
        child: InkWell(
          onTap: unlocked ? onTap : null,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: unlocked
                    ? BakeryColors.espresso
                    : BakeryColors.espressoMuted,
                width: 2,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: unlocked
                        ? const Color(0xFFD96B27)
                        : BakeryColors.espressoMuted,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: BakeryColors.espresso, width: 2),
                  ),
                  alignment: Alignment.center,
                  child: unlocked
                      ? Text(
                          '${level.levelNumber}',
                          style: const TextStyle(
                            color: BakeryColors.creamBg,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        )
                      : const Icon(
                          Icons.lock_rounded,
                          color: BakeryColors.creamBg,
                          size: 22,
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        level.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: BakeryColors.espresso,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        level.subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: BakeryColors.espressoMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          if (unlockSpec != null)
                            _TagChip(
                              label: 'Kadro: ${unlockSpec.shortName}',
                              color: unlockSpec.accentColor,
                            ),
                          if (level.warmTileCount > 0)
                            _TagChip(
                              label: '${level.warmTileCount} Sıcak Tepsi',
                              color: const Color(0xFFE67E22),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(3, (idx) {
                        final earned = idx < stars;
                        return Icon(
                          Icons.star_rounded,
                          size: 19,
                          color: earned
                              ? BakeryColors.goldenYeast
                              : BakeryColors.warmOak.withValues(alpha: 0.45),
                        );
                      }),
                    ),
                    const SizedBox(height: 6),
                    if (unlockSpec != null)
                      Image.asset(
                        unlockSpec.assetPath,
                        width: 34,
                        height: 34,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EndlessCard extends StatelessWidget {
  const _EndlessCard({
    required this.unlocked,
    required this.bestWave,
    required this.bestScore,
    required this.onTap,
  });

  final bool unlocked;
  final int bestWave;
  final int bestScore;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: unlocked ? 1.0 : 0.65,
      child: Material(
        color: const Color(0xFF2F5E4E),
        borderRadius: BorderRadius.circular(18),
        elevation: unlocked ? 4 : 0,
        child: InkWell(
          onTap: unlocked ? onTap : null,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: BakeryColors.espresso, width: 2.5),
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: BakeryColors.goldenYeast,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: BakeryColors.espresso, width: 2),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    unlocked
                        ? Icons.all_inclusive_rounded
                        : Icons.lock_rounded,
                    color: BakeryColors.espresso,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Sonsuz Fırın Nöbeti',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: BakeryColors.creamBg,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        unlocked
                            ? (bestWave > 0
                                ? 'En İyi: Dalga $bestWave • $bestScore puan'
                                : 'Bitmeyen yanık akınına meydan oku!')
                            : 'Açmak için 5. bölümü tamamla.',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: BakeryColors.creamBg.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
                if (unlocked)
                  const Icon(
                    Icons.play_circle_fill_rounded,
                    color: BakeryColors.goldenGlow,
                    size: 30,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: color.withValues(alpha: 0.95),
        ),
      ),
    );
  }
}
