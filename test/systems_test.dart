import 'dart:math';

import 'package:firin_muhafizlari/game/systems/combat_math.dart';
import 'package:firin_muhafizlari/game/systems/economy_system.dart';
import 'package:firin_muhafizlari/game/systems/grid_state.dart';
import 'package:firin_muhafizlari/game/systems/wave_spawner.dart';
import 'package:firin_muhafizlari/models/defender_spec.dart';
import 'package:firin_muhafizlari/models/level_config.dart';
import 'package:firin_muhafizlari/storage/progress_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('GridState', () {
    test('enforces 5x8 occupancy, Warm Tile +20% speed, and Spatula 50% refund', () {
      final grid = GridState(
        explicitWarmTiles: {const GridCoord(2, 4)},
      );

      expect(grid.isValidCoord(0, 0), isTrue);
      expect(grid.isValidCoord(4, 7), isTrue);
      expect(grid.isValidCoord(5, 0), isFalse);
      expect(grid.isValidCoord(0, 8), isFalse);

      expect(grid.speedMultiplierFor(2, 4), closeTo(1.2, 0.001));
      expect(grid.speedMultiplierFor(0, 0), closeTo(1.0, 0.001));

      expect(grid.place(2, 4, DefenderType.cookieArcher), isTrue);
      expect(grid.place(2, 4, DefenderType.waffleShield), isFalse);
      expect(grid.occupantAt(2, 4), DefenderType.cookieArcher);

      // Spatula returns 50% of Cookie Archer's 100 Maya cost = 50
      expect(grid.removeWithRefund(2, 4), 50);
      expect(grid.isEmpty(2, 4), isTrue);

      // Cinnamon Bomb refunds 0 when removed
      expect(grid.place(1, 3, DefenderType.cinnamonBomb), isTrue);
      expect(grid.removeWithRefund(1, 3), 0);
    });
  });

  group('EconomySystem', () {
    test('tracks Golden Yeast balance, card cooldowns, and Overdrive gauge', () {
      final eco = EconomySystem(startingYeast: 150);

      expect(eco.canSelect(DefenderType.cookieArcher), isTrue);
      expect(eco.canSelect(DefenderType.doublePretzel), isFalse);

      expect(eco.spendFor(DefenderType.cookieArcher), isTrue);
      expect(eco.yeast, 50);
      expect(eco.isOnCooldown(DefenderType.cookieArcher), isTrue);
      expect(eco.canSelect(DefenderType.cookieArcher), isFalse);

      eco.tick(5.1);
      expect(eco.isOnCooldown(DefenderType.cookieArcher), isFalse);

      eco.addYeast(150);
      expect(eco.yeast, 200);
      expect(eco.canSelect(DefenderType.doublePretzel), isTrue);

      // Overdrive fills to 100 and resets on consume
      expect(eco.isOverdriveReady, isFalse);
      eco.addOverdrive(60);
      expect(eco.isOverdriveReady, isFalse);
      eco.addOverdrive(55);
      expect(eco.isOverdriveReady, isTrue);
      expect(eco.consumeOverdrive(), isTrue);
      expect(eco.overdrive, 0);
      expect(eco.consumeOverdrive(), isFalse);
    });
  });

  group('WaveSpawner', () {
    test('dispatches Level 1 events in order and triggers victory when clear', () {
      final spawner = WaveSpawner(
        levelConfig: CampaignLevels.byNumber(1),
        random: Random(42),
      );

      final early = spawner.update(3.0, activeEnemyCount: 0);
      expect(early, isEmpty);
      expect(spawner.isCampaignVictory(activeEnemyCount: 0), isFalse);

      // Advance past entire Level 1 schedule
      final spawned = <SpawnEvent>[];
      for (var i = 0; i < 80; i++) {
        spawned.addAll(spawner.update(1.0, activeEnemyCount: 1));
      }
      expect(spawned.length, CampaignLevels.byNumber(1).events.length);
      expect(spawner.allCampaignEventsDispatched, isTrue);
      expect(spawner.isCampaignVictory(activeEnemyCount: 1), isFalse);
      expect(spawner.isCampaignVictory(activeEnemyCount: 0), isTrue);
    });

    test('endless mode continuously scales waves', () {
      final spawner = WaveSpawner(
        levelConfig: CampaignLevels.endlessConfig(),
        random: Random(7),
      );
      expect(spawner.endlessWave, 1);

      for (var i = 0; i < 60; i++) {
        spawner.update(1.0, activeEnemyCount: 0);
      }
      expect(spawner.endlessWave, greaterThanOrEqualTo(2));
      expect(spawner.isCampaignVictory(activeEnemyCount: 0), isFalse);
    });
  });

  group('CombatMath', () {
    test('armor absorbs damage before HP and signals exact break', () {
      final hit1 = CombatMath.applyDamage(
        currentArmor: 150,
        currentHp: 110,
        incomingDamage: 100,
      );
      expect(hit1.remainingArmor, 50);
      expect(hit1.remainingHp, 110);
      expect(hit1.armorBrokenNow, isFalse);
      expect(hit1.defeated, isFalse);

      final hit2 = CombatMath.applyDamage(
        currentArmor: hit1.remainingArmor,
        currentHp: hit1.remainingHp,
        incomingDamage: 80,
      );
      expect(hit2.remainingArmor, 0);
      expect(hit2.remainingHp, 80);
      expect(hit2.armorBrokenNow, isTrue);
      expect(hit2.defeated, isFalse);
    });

    test('chill slows enemy by 45% and freeze halts completely', () {
      expect(
        CombatMath.effectiveSpeedFactor(freezeTimer: 0, chillTimer: 0),
        1.0,
      );
      expect(
        CombatMath.effectiveSpeedFactor(freezeTimer: 0, chillTimer: 2.0),
        closeTo(0.55, 0.001),
      );
      expect(
        CombatMath.effectiveSpeedFactor(freezeTimer: 1.5, chillTimer: 3.0),
        0.0,
      );
    });

    test('Cinnamon Bomb hits 3x3 neighborhood and excludes distant columns', () {
      expect(
        CombatMath.isWithinCinnamonBlast(
          centerCol: 2,
          centerRow: 4,
          targetCol: 3,
          targetRowFloat: 5.1,
        ),
        isTrue,
      );
      expect(
        CombatMath.isWithinCinnamonBlast(
          centerCol: 2,
          centerRow: 4,
          targetCol: 4,
          targetRowFloat: 4.0,
        ),
        isFalse,
      );
    });

    test('star rating awards 3, 2, or 1 stars based on rolling pins used', () {
      expect(CombatMath.computeCampaignStars(rollingPinsUsed: 0), 3);
      expect(CombatMath.computeCampaignStars(rollingPinsUsed: 1), 2);
      expect(CombatMath.computeCampaignStars(rollingPinsUsed: 2), 2);
      expect(CombatMath.computeCampaignStars(rollingPinsUsed: 3), 1);
    });
  });

  group('ProgressRepository', () {
    test('persists stars, level unlocks, endless unlock after level 5, and mute', () async {
      SharedPreferences.setMockInitialValues({});
      final repo = await ProgressRepository.create();

      var p = repo.load();
      expect(p.highestUnlockedLevel, 1);
      expect(p.endlessUnlocked, isFalse);

      p = await repo.recordCampaignWin(levelNumber: 1, starsEarned: 3);
      expect(p.highestUnlockedLevel, 2);
      expect(p.starsFor(1), 3);

      // Lower star replay must not overwrite 3-star record
      p = await repo.recordCampaignWin(levelNumber: 1, starsEarned: 1);
      expect(p.starsFor(1), 3);

      p = await repo.recordCampaignWin(levelNumber: 5, starsEarned: 2);
      expect(p.endlessUnlocked, isTrue);

      p = await repo.recordEndlessRun(waveReached: 7, score: 4250);
      expect(p.endlessBestWave, 7);
      expect(p.endlessBestScore, 4250);

      p = await repo.setMuted(true);
      expect(p.muted, isTrue);
    });
  });
}
