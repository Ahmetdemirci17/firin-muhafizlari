import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/level_config.dart';

class PlayerProgress {
  const PlayerProgress({
    required this.highestUnlockedLevel,
    required this.starsByLevel,
    required this.endlessUnlocked,
    required this.endlessBestWave,
    required this.endlessBestScore,
    required this.muted,
  });

  factory PlayerProgress.initial() => const PlayerProgress(
        highestUnlockedLevel: 1,
        starsByLevel: {},
        endlessUnlocked: false,
        endlessBestWave: 0,
        endlessBestScore: 0,
        muted: false,
      );

  final int highestUnlockedLevel;
  final Map<int, int> starsByLevel;
  final bool endlessUnlocked;
  final int endlessBestWave;
  final int endlessBestScore;
  final bool muted;

  int starsFor(int level) => starsByLevel[level] ?? 0;

  int get totalStars =>
      starsByLevel.values.fold<int>(0, (sum, s) => sum + s);

  bool isLevelUnlocked(int level) => level <= highestUnlockedLevel;

  PlayerProgress copyWith({
    int? highestUnlockedLevel,
    Map<int, int>? starsByLevel,
    bool? endlessUnlocked,
    int? endlessBestWave,
    int? endlessBestScore,
    bool? muted,
  }) {
    return PlayerProgress(
      highestUnlockedLevel: highestUnlockedLevel ?? this.highestUnlockedLevel,
      starsByLevel: starsByLevel ?? this.starsByLevel,
      endlessUnlocked: endlessUnlocked ?? this.endlessUnlocked,
      endlessBestWave: endlessBestWave ?? this.endlessBestWave,
      endlessBestScore: endlessBestScore ?? this.endlessBestScore,
      muted: muted ?? this.muted,
    );
  }
}

class ProgressRepository {
  ProgressRepository(this._prefs);

  static const _keyHighestLevel = 'fm_highest_level';
  static const _keyEndlessUnlocked = 'fm_endless_unlocked';
  static const _keyEndlessWave = 'fm_endless_wave';
  static const _keyEndlessScore = 'fm_endless_score';
  static const _keyMuted = 'fm_muted';
  static String _keyStars(int lvl) => 'fm_stars_$lvl';

  final SharedPreferences _prefs;

  static Future<ProgressRepository> create() async {
    final prefs = await SharedPreferences.getInstance();
    return ProgressRepository(prefs);
  }

  PlayerProgress load() {
    final highest = (_prefs.getInt(_keyHighestLevel) ?? 1)
        .clamp(1, CampaignLevels.totalCampaignLevels);
    final stars = <int, int>{};
    for (var i = 1; i <= CampaignLevels.totalCampaignLevels; i++) {
      final s = _prefs.getInt(_keyStars(i)) ?? 0;
      if (s > 0) stars[i] = s.clamp(1, 3);
    }
    return PlayerProgress(
      highestUnlockedLevel: highest,
      starsByLevel: stars,
      endlessUnlocked: _prefs.getBool(_keyEndlessUnlocked) ?? false,
      endlessBestWave: _prefs.getInt(_keyEndlessWave) ?? 0,
      endlessBestScore: _prefs.getInt(_keyEndlessScore) ?? 0,
      muted: _prefs.getBool(_keyMuted) ?? false,
    );
  }

  Future<PlayerProgress> recordCampaignWin({
    required int levelNumber,
    required int starsEarned,
  }) async {
    final current = load();
    final prevStars = current.starsFor(levelNumber);
    final bestStars = max(prevStars, starsEarned.clamp(1, 3));
    await _prefs.setInt(_keyStars(levelNumber), bestStars);

    final nextUnlocked = min(
      CampaignLevels.totalCampaignLevels,
      max(current.highestUnlockedLevel, levelNumber + 1),
    );
    await _prefs.setInt(_keyHighestLevel, nextUnlocked);

    final unlockEndless = current.endlessUnlocked ||
        levelNumber >= CampaignLevels.totalCampaignLevels;
    await _prefs.setBool(_keyEndlessUnlocked, unlockEndless);

    return load();
  }

  Future<PlayerProgress> recordEndlessRun({
    required int waveReached,
    required int score,
  }) async {
    final current = load();
    if (waveReached > current.endlessBestWave) {
      await _prefs.setInt(_keyEndlessWave, waveReached);
    }
    if (score > current.endlessBestScore) {
      await _prefs.setInt(_keyEndlessScore, score);
    }
    return load();
  }

  Future<PlayerProgress> setMuted(bool muted) async {
    await _prefs.setBool(_keyMuted, muted);
    return load();
  }
}
