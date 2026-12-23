import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/flame.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';

import '../audio/sound_manager.dart';
import '../models/defender_spec.dart';
import '../models/enemy_spec.dart';
import '../models/level_config.dart';
import 'board_metrics.dart';
import 'components/board_component.dart';
import 'components/defender_component.dart';
import 'components/enemy_component.dart';
import 'components/fx_components.dart';
import 'components/rolling_pin_component.dart';
import 'components/yeast_orb_component.dart';
import 'hud_state.dart';
import 'systems/combat_math.dart';
import 'systems/economy_system.dart';
import 'systems/grid_state.dart';
import 'systems/wave_spawner.dart';

typedef GameCompleteCallback = void Function({
  required bool victory,
  required int starsEarned,
  required int score,
  required int endlessWave,
});

/// Core FlameGame coordinating the 5x8 portrait artisan bakery tower defense.
class BakeryGame extends FlameGame with TapCallbacks, DragCallbacks {
  BakeryGame({
    required this.levelConfig,
    required this.soundManager,
    this.onGameFinished,
    Random? random,
  })  : _rng = random ?? Random(),
        gridState = GridState(
          warmTileCount: levelConfig.warmTileCount,
          random: random,
        ),
        economy = EconomySystem(startingYeast: levelConfig.startingYeast),
        waveSpawner = WaveSpawner(levelConfig: levelConfig, random: random) {
    hudNotifier = ValueNotifier<HudSnapshot>(_buildHudSnapshot());
  }

  final LevelConfig levelConfig;
  final SoundManager soundManager;
  final GameCompleteCallback? onGameFinished;
  final Random _rng;

  final GridState gridState;
  final EconomySystem economy;
  final WaveSpawner waveSpawner;

  late final ValueNotifier<HudSnapshot> hudNotifier;

  BoardMetrics metrics = BoardMetrics.compute(Vector2(390, 620));

  final Map<DefenderType, Sprite> _defenderSprites = {};
  final Map<EnemyType, Sprite> _enemySprites = {};
  Sprite? yeastOrbSprite;
  Sprite? rollingPinSprite;

  final List<DefenderComponent> defenders = [];
  final List<EnemyComponent> enemies = [];
  final List<RollingPinComponent> rollingPins = [];
  final List<YeastOrbComponent> yeastOrbs = [];

  ActiveTool activeTool = const ActiveTool.none();
  GridCoord? hoveredCoord;

  GameStatus status = GameStatus.playing;
  double speedMultiplier = 1.0;
  bool isPausedByUser = false;
  int score = 0;
  int rollingPinsUsed = 0;
  int starsEarned = 0;

  double _skyYeastTimer = 3.2;
  double _bannerTimer = 0.0;
  String? _bannerText;
  double _introTipTimer = 7.0;
  double _hudSyncTimer = 0.0;

  // Screen shake state
  double _shakeTimer = 0.0;
  double _shakeIntensity = 0.0;

  Sprite? spriteForDefender(DefenderType type) => _defenderSprites[type];
  Sprite? spriteForEnemy(EnemyType type) => _enemySprites[type];

  @override
  Color backgroundColor() => const Color(0xFF3A1E15);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    Flame.images.prefix = 'assets/images/';
    images = Flame.images;
    await _loadSpritesSafely();

    metrics = BoardMetrics.compute(
      size.x > 0 && size.y > 0 ? size : Vector2(390, 620),
    );

    add(BoardComponent());

    for (var col = 0; col < metrics.columns; col++) {
      final pin = RollingPinComponent(col: col);
      rollingPins.add(pin);
      add(pin);
    }

    _pushHud();
  }

  Future<void> _loadSpritesSafely() async {
    try {
      for (final spec in DefenderCatalog.all) {
        final img = await images.load(spec.flameImageName);
        _defenderSprites[spec.type] = Sprite(img);
      }
      for (final spec in EnemyCatalog.all) {
        final img = await images.load(spec.flameImageName);
        _enemySprites[spec.type] = Sprite(img);
      }
      yeastOrbSprite = Sprite(await images.load('yeast_orb.png'));
      rollingPinSprite = Sprite(await images.load('rolling_pin.png'));
    } catch (_) {
      // Fallback painted shapes render cleanly if headless test lacks image bindings
    }
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (size.x <= 0 || size.y <= 0) return;
    metrics = BoardMetrics.compute(size);
    for (final pin in rollingPins) {
      pin.syncToMetrics();
    }
    for (final d in defenders) {
      d.syncToMetrics();
    }
  }

  @override
  void update(double dt) {
    if (status != GameStatus.playing || isPausedByUser) {
      return;
    }

    // Clamp dt for stability and scale by 1x / 2x game speed
    final scaledDt = min(dt, 0.05) * speedMultiplier;
    super.update(scaledDt);

    if (_shakeTimer > 0) {
      _shakeTimer = max(0.0, _shakeTimer - dt);
    }
    if (_bannerTimer > 0) {
      _bannerTimer = max(0.0, _bannerTimer - dt);
      if (_bannerTimer <= 0) {
        _bannerText = null;
      }
    }
    if (_introTipTimer > 0) {
      _introTipTimer = max(0.0, _introTipTimer - dt);
    }

    economy.tick(scaledDt);

    // Passive Golden Yeast drifting from warm bakery sunlight/oven
    _skyYeastTimer += scaledDt;
    if (_skyYeastTimer >= levelConfig.skyYeastInterval) {
      _skyYeastTimer = 0.0;
      _spawnSkyYeast();
    }

    // Dispatch scheduled enemy waves
    final dueSpawns = waveSpawner.update(
      scaledDt,
      activeEnemyCount: enemies.length,
    );
    for (final event in dueSpawns) {
      if (event.waveBanner != null) {
        showBanner(event.waveBanner!);
        soundManager.play(SoundEffect.wave);
      }
      _spawnEnemy(
        type: event.enemyType,
        col: event.column,
        hpMultiplier: event.hpMultiplier,
      );
    }

    // Check campaign victory condition
    if (waveSpawner.isCampaignVictory(activeEnemyCount: enemies.length)) {
      _finishGame(victory: true);
      return;
    }

    // Keep HUD smooth (~15Hz snapshot updates + instant updates on user actions)
    _hudSyncTimer += dt;
    if (_hudSyncTimer >= 0.065) {
      _hudSyncTimer = 0.0;
      _pushHud();
    }
  }

  @override
  void renderTree(Canvas canvas) {
    if (_shakeTimer > 0 && _shakeIntensity > 0) {
      final ox = (_rng.nextDouble() * 2 - 1) * _shakeIntensity;
      final oy = (_rng.nextDouble() * 2 - 1) * _shakeIntensity;
      canvas.save();
      canvas.translate(ox, oy);
      super.renderTree(canvas);
      canvas.restore();
      return;
    }
    super.renderTree(canvas);
  }

  // --- Interaction Handlers (Tap, Swipe-to-Collect, Drag-and-Drop from Dock) ---

  @override
  void onTapDown(TapDownEvent event) {
    if (status != GameStatus.playing || isPausedByUser) return;
    if (_introTipTimer > 0) {
      _introTipTimer = 0.0;
      _pushHud();
    }
    final p = event.localPosition;

    // 1. Prioritize collecting any Golden Yeast orb under finger
    if (_collectOrbsNear(p)) return;

    // 2. Otherwise interact with tile under finger
    final coord = metrics.pixelToCoord(p);
    if (coord == null) {
      activeTool = const ActiveTool.none();
      hoveredCoord = null;
      _pushHud();
      return;
    }
    _handleTileInteraction(coord);
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    if (status != GameStatus.playing || isPausedByUser) return;
    // Effortless one-thumb swipe-to-collect Golden Yeast orbs!
    _collectOrbsNear(event.localEndPosition);
    if (activeTool.kind == ActiveToolKind.placeDefender) {
      hoveredCoord = metrics.pixelToCoord(event.localEndPosition);
    }
  }

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    hoveredCoord = null;
  }

  bool _collectOrbsNear(Vector2 pos) {
    var collected = false;
    for (final orb in List.of(yeastOrbs)) {
      if (orb.isMounted && orb.containsTouch(pos)) {
        orb.collect();
        collected = true;
      }
    }
    return collected;
  }

  /// Called by Flutter Draggable dock cards while dragging over the GameWidget.
  void updateDragPreview(DefenderType type, Offset? localOffset) {
    if (localOffset == null) {
      hoveredCoord = null;
      return;
    }
    activeTool = ActiveTool.place(type);
    hoveredCoord = metrics.pixelToCoord(Vector2(localOffset.dx, localOffset.dy));
  }

  /// Called by Flutter DragTarget when a card is dropped onto the board.
  void commitDragPlacement(DefenderType type, Offset localOffset) {
    hoveredCoord = null;
    if (status != GameStatus.playing || isPausedByUser) return;
    final coord = metrics.pixelToCoord(Vector2(localOffset.dx, localOffset.dy));
    if (coord == null) {
      activeTool = const ActiveTool.none();
      _pushHud();
      return;
    }
    activeTool = ActiveTool.place(type);
    _handleTileInteraction(coord);
  }

  void _handleTileInteraction(GridCoord coord) {
    switch (activeTool.kind) {
      case ActiveToolKind.none:
        return;

      case ActiveToolKind.placeDefender:
        final type = activeTool.defenderType;
        if (type == null) return;
        if (!gridState.isEmpty(coord.col, coord.row)) return;
        if (!economy.spendFor(type)) return;

        gridState.place(coord.col, coord.row, type);
        final defender = DefenderComponent(
          type: type,
          col: coord.col,
          row: coord.row,
        );
        defenders.add(defender);
        add(defender);
        soundManager.play(SoundEffect.place);

        add(
          BurstParticlesComponent(
            origin: metrics.tileCenter(coord.col, coord.row),
            primaryColor: const Color(0xFFFFF8EC),
            secondaryColor: const Color(0xFFD8A068),
            count: 9,
            minSpeed: 20,
            maxSpeed: 75,
            lifetime: 0.35,
            gravity: 60,
          ),
        );

        activeTool = const ActiveTool.none();
        hoveredCoord = null;
        _pushHud();

      case ActiveToolKind.spatula:
        final target = _defenderAt(coord.col, coord.row);
        if (target == null) return;
        final refund = gridState.removeWithRefund(coord.col, coord.row);
        defenders.remove(target);
        target.removeFromParent();
        if (refund > 0) {
          economy.addYeast(refund);
          add(
            FloatingTextComponent(
              text: '+$refund İADE',
              startPosition: metrics.tileCenter(coord.col, coord.row),
              color: const Color(0xFFFFE066),
            ),
          );
        }
        soundManager.play(SoundEffect.place);
        activeTool = const ActiveTool.none();
        _pushHud();

      case ActiveToolKind.overdrive:
        final target = _defenderAt(coord.col, coord.row);
        if (target == null) return;
        if (!economy.consumeOverdrive()) return;
        target.activateOverdrive();
        activeTool = const ActiveTool.none();
        _pushHud();
    }
  }

  // --- Commands invoked by Flutter HUD & Bottom Dock ---

  void selectDefenderTool(DefenderType type) {
    if (status != GameStatus.playing || isPausedByUser) return;
    if (activeTool.kind == ActiveToolKind.placeDefender &&
        activeTool.defenderType == type) {
      activeTool = const ActiveTool.none();
    } else if (economy.canSelect(type)) {
      activeTool = ActiveTool.place(type);
    }
    _pushHud();
  }

  void toggleSpatulaTool() {
    if (status != GameStatus.playing || isPausedByUser) return;
    activeTool = activeTool.kind == ActiveToolKind.spatula
        ? const ActiveTool.none()
        : const ActiveTool.spatula();
    _pushHud();
  }

  void toggleOverdriveTool() {
    if (status != GameStatus.playing || isPausedByUser) return;
    if (!economy.isOverdriveReady) return;
    activeTool = activeTool.kind == ActiveToolKind.overdrive
        ? const ActiveTool.none()
        : const ActiveTool.overdrive();
    _pushHud();
  }

  void toggleSpeed() {
    speedMultiplier = speedMultiplier >= 1.9 ? 1.0 : 2.0;
    _pushHud();
  }

  void setPaused(bool paused) {
    isPausedByUser = paused;
    _pushHud();
  }

  void toggleMute() {
    soundManager.setMuted(!soundManager.isMuted);
    _pushHud();
  }

  // --- World Helpers called by Flame Components ---

  void triggerScreenShake(double intensity, double duration) {
    _shakeIntensity = max(_shakeIntensity, intensity);
    _shakeTimer = max(_shakeTimer, duration);
  }

  void showBanner(String message) {
    _bannerText = message;
    _bannerTimer = 2.8;
    _pushHud();
  }

  void _spawnSkyYeast() {
    final col = _rng.nextInt(metrics.columns);
    final targetRow = 1 + _rng.nextInt(metrics.rows - 2);
    final start = Vector2(
      metrics.columnCenterX(col) + (_rng.nextDouble() * 14 - 7),
      metrics.boardTop + 6,
    );
    final dest = metrics.tileCenter(col, targetRow);
    final orb = YeastOrbComponent(
      startPos: start,
      targetPos: dest,
      value: 25,
      fromSky: true,
    );
    yeastOrbs.add(orb);
    add(orb);
  }

  void spawnLanternYeast(Vector2 origin, {int spreadIndex = 0}) {
    final cell = metrics.cellSize;
    final offsetX = spreadIndex == 0
        ? (_rng.nextDouble() * 0.5 - 0.25) * cell
        : spreadIndex * cell * 0.44;
    final dest = Vector2(
      (origin.x + offsetX).clamp(metrics.boardLeft + 24, metrics.boardRight - 24),
      (origin.y + cell * 0.22).clamp(metrics.boardTop + 24, metrics.boardBottom - 16),
    );
    final orb = YeastOrbComponent(
      startPos: Vector2(origin.x, origin.y - cell * 0.12),
      targetPos: dest,
      value: 25,
      fromSky: false,
    );
    yeastOrbs.add(orb);
    add(orb);
  }

  void onYeastOrbCollected(YeastOrbComponent orb) {
    yeastOrbs.remove(orb);
    economy.addYeast(orb.value);
    soundManager.play(SoundEffect.collect);
    add(
      FloatingTextComponent(
        text: '+${orb.value}',
        startPosition: orb.position.clone(),
        color: const Color(0xFFFFE57F),
        fontSize: 15.0,
      ),
    );
    _pushHud();
  }

  void _spawnEnemy({
    required EnemyType type,
    required int col,
    double hpMultiplier = 1.0,
    double? customY,
  }) {
    final enemy = EnemyComponent(
      type: type,
      col: col.clamp(0, metrics.columns - 1),
      startY: customY ?? metrics.spawnY,
      hpMultiplier: hpMultiplier,
    );
    enemies.add(enemy);
    add(enemy);
  }

  void spawnSplitMiniCrumbs(int col, double y, int count) {
    for (var i = 0; i < count; i++) {
      final offset = (i - (count - 1) / 2.0) * metrics.cellSize * 0.35;
      _spawnEnemy(
        type: EnemyType.miniCrumb,
        col: col,
        customY: (y + offset).clamp(metrics.boardTop, metrics.boardBottom - 8),
      );
    }
  }

  bool hasEnemyInColumnAhead(int col, double defenderY) {
    for (final e in enemies) {
      if (!e.isMounted || e.isDead) continue;
      if (e.col == col &&
          e.position.y <= defenderY + metrics.cellSize * 0.36 &&
          e.position.y >= metrics.ovenRect.top) {
        return true;
      }
    }
    return false;
  }

  DefenderComponent? _defenderAt(int col, int row) {
    for (final d in defenders) {
      if (d.isMounted && !d.isDead && d.col == col && d.row == row) {
        return d;
      }
    }
    return null;
  }

  RollingPinComponent? rollingPinForColumn(int col) {
    for (final pin in rollingPins) {
      if (pin.col == col) return pin;
    }
    return null;
  }

  void onDefenderRemoved(DefenderComponent defender) {
    defenders.remove(defender);
    gridState.clearCell(defender.col, defender.row);
  }

  void onEnemyDefeated(EnemyComponent enemy, {required bool grantRewards}) {
    enemies.remove(enemy);
    if (grantRewards) {
      score += enemy.spec.scoreValue;
      economy.addOverdrive(enemy.spec.overdriveReward);
    }
    _pushHud();
  }

  void onRollingPinTriggered(int col) {
    rollingPinsUsed++;
    showBanner('MERDANE DEVREYE GİRDİ!');
    _pushHud();
  }

  void onShowcaseBreached() {
    if (status != GameStatus.playing) return;
    _finishGame(victory: false);
  }

  void _finishGame({required bool victory}) {
    if (status != GameStatus.playing) return;
    status = victory ? GameStatus.victory : GameStatus.defeat;
    activeTool = const ActiveTool.none();
    hoveredCoord = null;
    starsEarned = victory
        ? CombatMath.computeCampaignStars(rollingPinsUsed: rollingPinsUsed)
        : 0;
    soundManager.play(victory ? SoundEffect.win : SoundEffect.lose);
    _pushHud();
    onGameFinished?.call(
      victory: victory,
      starsEarned: starsEarned,
      score: score,
      endlessWave: waveSpawner.endlessWave,
    );
  }

  HudSnapshot _buildHudSnapshot() {
    return HudSnapshot(
      yeast: economy.yeast,
      overdriveRatio: economy.overdriveRatio,
      overdriveReady: economy.isOverdriveReady,
      waveProgress: waveSpawner.progress,
      waveFlagRatios: levelConfig.waveFlagRatios,
      endlessWave: waveSpawner.endlessWave,
      score: score,
      speedMultiplier: speedMultiplier,
      paused: isPausedByUser,
      muted: soundManager.isMuted,
      activeTool: activeTool,
      cooldownProgress: economy.snapshotCooldownProgress(),
      status: status,
      starsEarned: starsEarned,
      rollingPinsRemaining: max(0, metrics.columns - rollingPinsUsed),
      levelTitle: levelConfig.isEndless
          ? 'Sonsuz • Dalga ${waveSpawner.endlessWave}'
          : 'Bölüm ${levelConfig.levelNumber}: ${levelConfig.title}',
      isEndless: levelConfig.isEndless,
      bannerText: _bannerText,
      introTip: _introTipTimer > 0 ? levelConfig.introTip : null,
    );
  }

  void _pushHud() {
    hudNotifier.value = _buildHudSnapshot();
  }

  @override
  void onRemove() {
    hudNotifier.dispose();
    super.onRemove();
  }
}
