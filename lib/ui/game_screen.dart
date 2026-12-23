import 'package:flame/game.dart' hide Matrix4;
import 'package:material_ui/material_ui.dart';

import '../audio/sound_manager.dart';
import '../game/bakery_game.dart';
import '../game/hud_state.dart';
import '../models/defender_spec.dart';
import '../models/level_config.dart';
import '../storage/progress_repository.dart';
import '../theme/bakery_theme.dart';
import 'main_menu_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.levelConfig,
    required this.repository,
    required this.soundManager,
  });

  final LevelConfig levelConfig;
  final ProgressRepository repository;
  final SoundManager soundManager;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late BakeryGame _game;
  final GlobalKey _boardKey = GlobalKey();
  bool _savedResult = false;

  @override
  void initState() {
    super.initState();
    _initGame(widget.levelConfig);
  }

  void _initGame(LevelConfig config) {
    _savedResult = false;
    _game = BakeryGame(
      levelConfig: config,
      soundManager: widget.soundManager,
      onGameFinished: _handleGameFinished,
    );
  }

  Future<void> _handleGameFinished({
    required bool victory,
    required int starsEarned,
    required int score,
    required int endlessWave,
  }) async {
    if (_savedResult) return;
    _savedResult = true;

    if (widget.levelConfig.isEndless) {
      await widget.repository.recordEndlessRun(
        waveReached: endlessWave,
        score: score,
      );
    } else if (victory) {
      await widget.repository.recordCampaignWin(
        levelNumber: widget.levelConfig.levelNumber,
        starsEarned: starsEarned,
      );
    }
  }

  void _restartLevel() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
          levelConfig: widget.levelConfig,
          repository: widget.repository,
          soundManager: widget.soundManager,
        ),
      ),
    );
  }

  void _goNextLevel() {
    final nextNum = widget.levelConfig.levelNumber + 1;
    final nextConfig = nextNum <= CampaignLevels.totalCampaignLevels
        ? CampaignLevels.byNumber(nextNum)
        : CampaignLevels.endlessConfig();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
          levelConfig: nextConfig,
          repository: widget.repository,
          soundManager: widget.soundManager,
        ),
      ),
    );
  }

  Offset? _globalToBoardLocal(Offset globalOffset) {
    final box = _boardKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return null;
    return box.globalToLocal(globalOffset);
  }

  @override
  Widget build(BuildContext context) {
    return PortraitMobileShell(
      child: Scaffold(
        backgroundColor: const Color(0xFF3A1E15),
        body: SafeArea(
          child: ValueListenableBuilder<HudSnapshot>(
            valueListenable: _game.hudNotifier,
            builder: (context, hud, _) {
              return Column(
                children: [
                  // 1. Top Compact HUD Bar
                  _TopHudBar(
                    hud: hud,
                    onToggleSpeed: _game.toggleSpeed,
                    onToggleMute: () async {
                      _game.toggleMute();
                      await widget.repository.setMuted(widget.soundManager.isMuted);
                    },
                    onTogglePause: () => _game.setPaused(!hud.paused),
                  ),

                  // 2. Main 5x8 Flame Playfield with DragTarget + Overlays
                  Expanded(
                    child: Stack(
                      children: [
                        DragTarget<DefenderType>(
                          onWillAcceptWithDetails: (_) => true,
                          onMove: (details) {
                            final local = _globalToBoardLocal(details.offset);
                            _game.updateDragPreview(details.data, local);
                          },
                          onLeave: (_) {
                            _game.updateDragPreview(
                              DefenderType.cookieArcher,
                              null,
                            );
                          },
                          onAcceptWithDetails: (details) {
                            final local = _globalToBoardLocal(details.offset);
                            if (local != null) {
                              _game.commitDragPlacement(details.data, local);
                            }
                          },
                          builder: (context, candidateData, rejectedData) {
                            return SizedBox.expand(
                              key: _boardKey,
                              child: GameWidget<BakeryGame>(game: _game),
                            );
                          },
                        ),

                        // Wave announcement banner
                        if (hud.bannerText != null)
                          Positioned(
                            top: 52,
                            left: 20,
                            right: 20,
                            child: IgnorePointer(
                              child: Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: BakeryColors.espresso
                                        .withValues(alpha: 0.92),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: BakeryColors.goldenGlow,
                                      width: 2,
                                    ),
                                  ),
                                  child: Text(
                                    hud.bannerText!,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: BakeryColors.goldenGlow,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 14,
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                        // Active Tool Guidance Pill (Overdrive or Spatula armed)
                        if (hud.activeTool.kind == ActiveToolKind.overdrive ||
                            hud.activeTool.kind == ActiveToolKind.spatula)
                          Positioned(
                            bottom: 10,
                            left: 20,
                            right: 20,
                            child: IgnorePointer(
                              child: Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: hud.activeTool.kind ==
                                            ActiveToolKind.overdrive
                                        ? const Color(0xEEB5650D)
                                        : const Color(0xEE9B2C24),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: BakeryColors.creamBg,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Text(
                                    hud.activeTool.kind ==
                                            ActiveToolKind.overdrive
                                        ? 'ALTIN KIZARTMA: Süper güç için bir muhafıza dokun!'
                                        : 'SPATULA: Söküp %50 iade almak için muhafıza dokun',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: BakeryColors.creamBg,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          )
                        else if (hud.introTip != null &&
                            hud.bannerText == null &&
                            hud.status == GameStatus.playing)
                          Positioned(
                            bottom: 10,
                            left: 16,
                            right: 16,
                            child: IgnorePointer(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: BakeryColors.espresso
                                      .withValues(alpha: 0.84),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: BakeryColors.warmOak,
                                    width: 1.2,
                                  ),
                                ),
                                child: Text(
                                  hud.introTip!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: BakeryColors.creamBg,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),

                        // Pause Modal Overlay
                        if (hud.paused && hud.status == GameStatus.playing)
                          _ModalOverlayCard(
                            title: 'Oyun Duraklatıldı',
                            subtitle: hud.levelTitle,
                            children: [
                              _ModalButton(
                                label: 'Devam Et',
                                icon: Icons.play_arrow_rounded,
                                color: BakeryColors.emeraldOk,
                                onPressed: () => _game.setPaused(false),
                              ),
                              const SizedBox(height: 10),
                              _ModalButton(
                                label: 'Yeniden Başlat',
                                icon: Icons.replay_rounded,
                                color: BakeryColors.cinnamon,
                                onPressed: _restartLevel,
                              ),
                              const SizedBox(height: 10),
                              _ModalButton(
                                label: 'Bölüm Haritasına Dön',
                                icon: Icons.exit_to_app_rounded,
                                color: BakeryColors.espressoMuted,
                                onPressed: () => Navigator.of(context).pop(),
                              ),
                            ],
                          ),

                        // Victory / Defeat Result Overlay
                        if (hud.status != GameStatus.playing)
                          _ResultModalOverlay(
                            victory: hud.status == GameStatus.victory,
                            hud: hud,
                            levelConfig: widget.levelConfig,
                            onReplay: _restartLevel,
                            onNext: _goNextLevel,
                            onBackToMap: () => Navigator.of(context).pop(),
                          ),
                      ],
                    ),
                  ),

                  // 3. Bottom One-Handed Thumb Dock (Overdrive + Spatula + Defender Cards)
                  _BottomThumbDock(
                    hud: hud,
                    unlockedDefenders: widget.levelConfig.unlockedDefenders,
                    onSelectDefender: _game.selectDefenderTool,
                    onToggleSpatula: _game.toggleSpatulaTool,
                    onToggleOverdrive: _game.toggleOverdriveTool,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TopHudBar extends StatelessWidget {
  const _TopHudBar({
    required this.hud,
    required this.onToggleSpeed,
    required this.onToggleMute,
    required this.onTogglePause,
  });

  final HudSnapshot hud;
  final VoidCallback onToggleSpeed;
  final VoidCallback onToggleMute;
  final VoidCallback onTogglePause;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: const BoxDecoration(
        color: BakeryColors.espresso,
        border: Border(
          bottom: BorderSide(color: Color(0xFF7B4122), width: 2),
        ),
      ),
      child: Row(
        children: [
          // Golden Yeast currency pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFF4A2515),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: BakeryColors.goldenYeast, width: 1.8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/yeast_orb.png',
                  width: 22,
                  height: 22,
                ),
                const SizedBox(width: 5),
                Text(
                  '${hud.yeast}',
                  key: const Key('hud_yeast_value'),
                  style: const TextStyle(
                    color: BakeryColors.goldenGlow,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          // Center: Level Title & Wave Progress Bar
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        hud.levelTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: BakeryColors.creamBg,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      '${hud.score}p',
                      style: const TextStyle(
                        color: BakeryColors.warmOak,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                SizedBox(
                  height: 11,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final w = constraints.maxWidth;
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF563222),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: const Color(0xFF8C5532),
                                width: 1,
                              ),
                            ),
                          ),
                          FractionallySizedBox(
                            widthFactor: hud.waveProgress.clamp(0.0, 1.0),
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFF5A623),
                                    Color(0xFFFF6E24),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                          for (final flag in hud.waveFlagRatios)
                            Positioned(
                              left: (w * flag - 4).clamp(0.0, w - 8),
                              top: -2,
                              child: Container(
                                width: 8,
                                height: 15,
                                decoration: BoxDecoration(
                                  color: BakeryColors.goldenGlow,
                                  borderRadius: BorderRadius.circular(2),
                                  border: Border.all(
                                    color: BakeryColors.espresso,
                                    width: 1,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Speed toggle 1x / 2x
          _HudIconPill(
            key: const Key('btn_speed'),
            label: hud.speedMultiplier >= 1.9 ? '2×' : '1×',
            highlighted: hud.speedMultiplier >= 1.9,
            onTap: onToggleSpeed,
          ),
          const SizedBox(width: 5),
          _HudIconPill(
            key: const Key('btn_mute_hud'),
            icon: hud.muted
                ? Icons.volume_off_rounded
                : Icons.volume_up_rounded,
            onTap: onToggleMute,
          ),
          const SizedBox(width: 5),
          _HudIconPill(
            key: const Key('btn_pause'),
            icon: Icons.pause_rounded,
            onTap: onTogglePause,
          ),
        ],
      ),
    );
  }
}

class _HudIconPill extends StatelessWidget {
  const _HudIconPill({
    super.key,
    this.icon,
    this.label,
    this.highlighted = false,
    required this.onTap,
  });

  final IconData? icon;
  final String? label;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: highlighted
              ? BakeryColors.goldenYeast
              : const Color(0xFF4A2515),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: highlighted
                ? BakeryColors.creamBg
                : const Color(0xFF8C5532),
            width: 1.4,
          ),
        ),
        alignment: Alignment.center,
        child: icon != null
            ? Icon(
                icon,
                size: 18,
                color: highlighted
                    ? BakeryColors.espresso
                    : BakeryColors.creamBg,
              )
            : Text(
                label ?? '',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: highlighted
                      ? BakeryColors.espresso
                      : BakeryColors.creamBg,
                ),
              ),
      ),
    );
  }
}

class _BottomThumbDock extends StatelessWidget {
  const _BottomThumbDock({
    required this.hud,
    required this.unlockedDefenders,
    required this.onSelectDefender,
    required this.onToggleSpatula,
    required this.onToggleOverdrive,
  });

  final HudSnapshot hud;
  final List<DefenderType> unlockedDefenders;
  final ValueChanged<DefenderType> onSelectDefender;
  final VoidCallback onToggleSpatula;
  final VoidCallback onToggleOverdrive;

  @override
  Widget build(BuildContext context) {
    final overdriveSelected =
        hud.activeTool.kind == ActiveToolKind.overdrive;
    final spatulaSelected = hud.activeTool.kind == ActiveToolKind.spatula;

    return Container(
      padding: const EdgeInsets.fromLTRB(8, 7, 8, 9),
      decoration: const BoxDecoration(
        color: Color(0xFF472315),
        border: Border(
          top: BorderSide(color: Color(0xFF8C5532), width: 2.5),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Action Strip: Altın Kızartma (Golden Overdrive) gauge + Spatula tool
          Row(
            children: [
              Expanded(
                child: InkWell(
                  key: const Key('btn_overdrive'),
                  onTap: hud.overdriveReady ? onToggleOverdrive : null,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 34,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2B140C),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: overdriveSelected
                            ? BakeryColors.creamBg
                            : (hud.overdriveReady
                                ? BakeryColors.goldenGlow
                                : const Color(0xFF7B4122)),
                        width: hud.overdriveReady ? 2.2 : 1.5,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      children: [
                        FractionallySizedBox(
                          widthFactor: hud.overdriveRatio.clamp(0.0, 1.0),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: hud.overdriveReady
                                    ? const [
                                        Color(0xFFFFB300),
                                        Color(0xFFFFE066),
                                      ]
                                    : const [
                                        Color(0xFFA8541A),
                                        Color(0xFFE08A28),
                                      ],
                              ),
                            ),
                          ),
                        ),
                        Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.local_fire_department_rounded,
                                size: 17,
                                color: hud.overdriveReady
                                    ? BakeryColors.espresso
                                    : BakeryColors.goldenGlow,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                hud.overdriveReady
                                    ? (overdriveSelected
                                        ? 'MUHAFIZA DOKUN!'
                                        : 'ALTIN KIZARTMA HAZIR!')
                                    : 'Altın Kızartma %${(hud.overdriveRatio * 100).round()}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  color: hud.overdriveReady
                                      ? BakeryColors.espresso
                                      : BakeryColors.creamBg,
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
              const SizedBox(width: 8),
              InkWell(
                key: const Key('btn_spatula'),
                onTap: onToggleSpatula,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 34,
                  padding: const EdgeInsets.symmetric(horizontal: 11),
                  decoration: BoxDecoration(
                    color: spatulaSelected
                        ? BakeryColors.strawberry
                        : const Color(0xFF6B3720),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: spatulaSelected
                          ? BakeryColors.creamBg
                          : BakeryColors.warmOak,
                      width: 1.8,
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.cleaning_services_rounded,
                        size: 16,
                        color: BakeryColors.creamBg,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Spatula',
                        style: TextStyle(
                          color: BakeryColors.creamBg,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Defender Seed Cards Row (Tap-to-place OR Drag-and-Drop!)
          SizedBox(
            height: 82,
            child: Row(
              children: [
                for (final type in unlockedDefenders)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2.5),
                      child: _DefenderDockCard(
                        spec: DefenderCatalog.of(type),
                        yeast: hud.yeast,
                        cooldownRatio: hud.cooldownProgress[type] ?? 0.0,
                        selected: hud.activeTool.kind ==
                                ActiveToolKind.placeDefender &&
                            hud.activeTool.defenderType == type,
                        onTap: () => onSelectDefender(type),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DefenderDockCard extends StatelessWidget {
  const _DefenderDockCard({
    required this.spec,
    required this.yeast,
    required this.cooldownRatio,
    required this.selected,
    required this.onTap,
  });

  final DefenderSpec spec;
  final int yeast;
  final double cooldownRatio;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final affordable = yeast >= spec.cost;
    final ready = affordable && cooldownRatio <= 0.001;

    final cardBody = AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      transform: Matrix4.translationValues(0, selected ? -4 : 0, 0),
      decoration: BoxDecoration(
        color: ready ? BakeryColors.creamBg : const Color(0xFFD2BCA3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected
              ? BakeryColors.goldenGlow
              : (ready ? BakeryColors.espresso : const Color(0xFF6B4E3C)),
          width: selected ? 2.8 : 1.8,
        ),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: BakeryColors.goldenGlow.withValues(alpha: 0.65),
                  blurRadius: 8,
                ),
              ]
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Opacity(
            opacity: affordable ? 1.0 : 0.45,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(4, 4, 4, 1),
                    child: Image.asset(
                      spec.assetPath,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                Text(
                  spec.shortName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: BakeryColors.espresso,
                  ),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  color: affordable
                      ? BakeryColors.espresso
                      : const Color(0xFF6A3D2C),
                  child: Text(
                    '${spec.cost}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: affordable
                          ? BakeryColors.goldenGlow
                          : const Color(0xFFE0A99B),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Cooldown dark curtain sliding down smoothly
          if (cooldownRatio > 0.001)
            Align(
              alignment: Alignment.topCenter,
              child: FractionallySizedBox(
                heightFactor: cooldownRatio.clamp(0.0, 1.0),
                widthFactor: 1.0,
                child: Container(
                  color: const Color(0xA623110B),
                ),
              ),
            ),
        ],
      ),
    );

    if (!ready) {
      return GestureDetector(
        key: Key('card_${spec.id}'),
        onTap: onTap,
        child: cardBody,
      );
    }

    return Draggable<DefenderType>(
      data: spec.type,
      dragAnchorStrategy: pointerDragAnchorStrategy,
      feedback: Material(
        color: Colors.transparent,
        child: Transform.translate(
          offset: const Offset(-28, -28),
          child: SizedBox(
            width: 56,
            height: 56,
            child: Image.asset(spec.assetPath, fit: BoxFit.contain),
          ),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.45, child: cardBody),
      child: GestureDetector(
        key: Key('card_${spec.id}'),
        onTap: onTap,
        child: cardBody,
      ),
    );
  }
}

class _ResultModalOverlay extends StatelessWidget {
  const _ResultModalOverlay({
    required this.victory,
    required this.hud,
    required this.levelConfig,
    required this.onReplay,
    required this.onNext,
    required this.onBackToMap,
  });

  final bool victory;
  final HudSnapshot hud;
  final LevelConfig levelConfig;
  final VoidCallback onReplay;
  final VoidCallback onNext;
  final VoidCallback onBackToMap;

  @override
  Widget build(BuildContext context) {
    final hasNext =
        victory && !levelConfig.isEndless && levelConfig.levelNumber <= CampaignLevels.totalCampaignLevels;

    return _ModalOverlayCard(
      title: victory
          ? 'ZAFER! TEZGÂH KURTARILDI!'
          : (levelConfig.isEndless
              ? 'SONSUZ NÖBET BİTTİ!'
              : 'FIRIN ELE GEÇİRİLDİ!'),
      subtitle: levelConfig.isEndless
          ? 'Ulaşılan Dalga: ${hud.endlessWave} • Skor: ${hud.score}'
          : 'Skor: ${hud.score} • Kalan Merdane: ${hud.rollingPinsRemaining}/5',
      children: [
        if (victory && !levelConfig.isEndless) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (i) {
              final earned = i < hud.starsEarned;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Icon(
                  Icons.star_rounded,
                  size: 40,
                  color: earned
                      ? BakeryColors.goldenYeast
                      : BakeryColors.warmOak.withValues(alpha: 0.4),
                ),
              );
            }),
          ),
          const SizedBox(height: 14),
        ],
        if (hasNext) ...[
          _ModalButton(
            label: levelConfig.levelNumber < CampaignLevels.totalCampaignLevels
                ? 'Sonraki Bölüm'
                : 'Sonsuz Modu Dene',
            icon: Icons.arrow_forward_rounded,
            color: BakeryColors.emeraldOk,
            onPressed: onNext,
          ),
          const SizedBox(height: 10),
        ],
        _ModalButton(
          label: 'Tekrar Oyna',
          icon: Icons.replay_rounded,
          color: BakeryColors.cinnamon,
          onPressed: onReplay,
        ),
        const SizedBox(height: 10),
        _ModalButton(
          label: 'Haritaya Dön',
          icon: Icons.map_rounded,
          color: BakeryColors.espressoMuted,
          onPressed: onBackToMap,
        ),
      ],
    );
  }
}

class _ModalOverlayCard extends StatelessWidget {
  const _ModalOverlayCard({
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xAA1A0B06),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(24),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: BakeryColors.creamBg,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: BakeryColors.espresso, width: 3),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.45),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: BakeryColors.espresso,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: BakeryColors.cinnamon,
              ),
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _ModalButton extends StatelessWidget {
  const _ModalButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: BakeryColors.creamBg,
          padding: const EdgeInsets.symmetric(vertical: 13),
        ),
      ),
    );
  }
}
