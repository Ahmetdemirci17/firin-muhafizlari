import 'dart:math';

import '../../models/level_config.dart';

/// Drives campaign wave schedules and infinite waves in Endless mode.
class WaveSpawner {
  WaveSpawner({
    required this.levelConfig,
    Random? random,
  })  : _rng = random ?? Random(),
        _endlessGen = EndlessWaveGenerator(random: random) {
    if (levelConfig.isEndless) {
      _queue.addAll(_endlessGen.generateWave(1, 4.5));
      _endlessWaveIndex = 1;
    } else {
      _queue.addAll(levelConfig.events);
      _queue.sort((a, b) => a.timeSeconds.compareTo(b.timeSeconds));
    }
  }

  final LevelConfig levelConfig;
  final Random _rng;
  final EndlessWaveGenerator _endlessGen;

  final List<SpawnEvent> _queue = <SpawnEvent>[];
  int _nextIndex = 0;
  double _elapsed = 0.0;
  int _endlessWaveIndex = 0;
  int _lastColumn = -1;

  double get elapsed => _elapsed;
  int get endlessWave => _endlessWaveIndex;
  bool get allCampaignEventsDispatched =>
      !levelConfig.isEndless && _nextIndex >= _queue.length;

  /// Returns 0.0..1.0 progress across campaign waves (or current endless wave).
  double get progress {
    if (levelConfig.isEndless) {
      if (_queue.isEmpty) return 0.0;
      final remaining = (_queue.length - _nextIndex).clamp(0, _queue.length);
      return (1.0 - remaining / max(1, _queue.length)).clamp(0.0, 1.0);
    }
    final total = levelConfig.lastEventTime;
    if (total <= 0) return 1.0;
    return (_elapsed / total).clamp(0.0, 1.0);
  }

  List<SpawnEvent> update(double dt, {required int activeEnemyCount}) {
    _elapsed += dt;
    final due = <SpawnEvent>[];

    while (_nextIndex < _queue.length &&
        _queue[_nextIndex].timeSeconds <= _elapsed) {
      final raw = _queue[_nextIndex];
      _nextIndex++;
      final col = raw.column >= 0 ? raw.column : _pickBalancedColumn();
      _lastColumn = col;
      due.add(
        SpawnEvent(
          timeSeconds: raw.timeSeconds,
          enemyType: raw.enemyType,
          column: col,
          waveBanner: raw.waveBanner,
          hpMultiplier: raw.hpMultiplier,
        ),
      );
    }

    // In Endless mode, queue next wave once current wave finishes dispatching
    // and either the board clears or a brief breather passes.
    if (levelConfig.isEndless && _nextIndex >= _queue.length) {
      final lastSpawnTime = _queue.isEmpty ? 0.0 : _queue.last.timeSeconds;
      final breatherPassed = _elapsed >= lastSpawnTime + 11.0;
      final boardClear = activeEnemyCount == 0 && _elapsed >= lastSpawnTime + 2.5;
      if (breatherPassed || boardClear) {
        _endlessWaveIndex++;
        _queue
          ..clear()
          ..addAll(_endlessGen.generateWave(_endlessWaveIndex, _elapsed + 1.5));
        _nextIndex = 0;
      }
    }

    return due;
  }

  bool isCampaignVictory({required int activeEnemyCount}) {
    if (levelConfig.isEndless) return false;
    return allCampaignEventsDispatched && activeEnemyCount == 0;
  }

  int _pickBalancedColumn() {
    var col = _rng.nextInt(5);
    if (col == _lastColumn) {
      col = (col + 1 + _rng.nextInt(4)) % 5;
    }
    return col;
  }
}
