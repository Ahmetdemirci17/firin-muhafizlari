import 'dart:math';

import 'defender_spec.dart';
import 'enemy_spec.dart';

class SpawnEvent {
  const SpawnEvent({
    required this.timeSeconds,
    required this.enemyType,
    this.column = -1,
    this.waveBanner,
    this.hpMultiplier = 1.0,
  });

  final double timeSeconds;
  final EnemyType enemyType;

  /// -1 picks a balanced random column (0..4).
  final int column;
  final String? waveBanner;
  final double hpMultiplier;
}

class LevelConfig {
  const LevelConfig({
    required this.levelNumber,
    required this.title,
    required this.subtitle,
    required this.introTip,
    required this.startingYeast,
    required this.unlockedDefenders,
    required this.events,
    this.newlyUnlockedDefender,
    this.warmTileCount = 0,
    this.skyYeastInterval = 7.5,
    this.isEndless = false,
  });

  final int levelNumber;
  final String title;
  final String subtitle;
  final String introTip;
  final int startingYeast;
  final List<DefenderType> unlockedDefenders;
  final DefenderType? newlyUnlockedDefender;
  final int warmTileCount;
  final double skyYeastInterval;
  final bool isEndless;
  final List<SpawnEvent> events;

  double get lastEventTime =>
      events.isEmpty ? 0.0 : events.last.timeSeconds;

  List<double> get waveFlagRatios {
    if (events.isEmpty || lastEventTime <= 0) return const [];
    return events
        .where((e) => e.waveBanner != null)
        .map((e) => (e.timeSeconds / lastEventTime).clamp(0.05, 0.98))
        .toList(growable: false);
  }
}

class CampaignLevels {
  CampaignLevels._();

  static const int totalCampaignLevels = 5;

  static final List<LevelConfig> all = [
    _level1(),
    _level2(),
    _level3(),
    _level4(),
    _level5(),
  ];

  static LevelConfig byNumber(int levelNumber) {
    if (levelNumber == 0) return endlessConfig();
    return all[(levelNumber - 1).clamp(0, all.length - 1)];
  }

  static LevelConfig endlessConfig() {
    return const LevelConfig(
      levelNumber: 0,
      title: 'Sonsuz Fırın Nöbeti',
      subtitle: 'Bitmeyen yanık akınına karşı dayan!',
      introTip:
          'Sıcak Tepsi karolarını değerlendir, Altın Kızartma ile rekor kır!',
      startingYeast: 200,
      unlockedDefenders: DefenderType.values,
      warmTileCount: 3,
      skyYeastInterval: 7.0,
      isEndless: true,
      events: [],
    );
  }

  static LevelConfig _level1() {
    return const LevelConfig(
      levelNumber: 1,
      title: 'Sabah Açılışı',
      subtitle: 'İlk yanık tostlar fırından çıkıyor',
      introTip:
          'Önce alt sıralara Mayalı Fener yerleştir, ardından düşman gelen sütuna Kurabiye Fırlatıcı koy!',
      startingYeast: 150,
      unlockedDefenders: [
        DefenderType.yeastLantern,
        DefenderType.cookieArcher,
        DefenderType.waffleShield,
      ],
      newlyUnlockedDefender: DefenderType.waffleShield,
      warmTileCount: 0,
      skyYeastInterval: 7.0,
      events: [
        SpawnEvent(timeSeconds: 5.5, enemyType: EnemyType.burntToast, column: 2),
        SpawnEvent(timeSeconds: 14.5, enemyType: EnemyType.burntToast, column: 1),
        SpawnEvent(timeSeconds: 22.0, enemyType: EnemyType.burntToast, column: 3),
        SpawnEvent(timeSeconds: 29.0, enemyType: EnemyType.burntToast),
        SpawnEvent(timeSeconds: 34.0, enemyType: EnemyType.burntToast),
        SpawnEvent(
          timeSeconds: 41.0,
          enemyType: EnemyType.panHelmLoaf,
          column: 2,
          waveBanner: '1. BÜYÜK DALGA GELİYOR!',
        ),
        SpawnEvent(timeSeconds: 43.0, enemyType: EnemyType.burntToast, column: 0),
        SpawnEvent(timeSeconds: 45.0, enemyType: EnemyType.burntToast, column: 4),
        SpawnEvent(timeSeconds: 53.0, enemyType: EnemyType.burntToast),
        SpawnEvent(timeSeconds: 58.0, enemyType: EnemyType.panHelmLoaf),
        SpawnEvent(
          timeSeconds: 66.0,
          enemyType: EnemyType.panHelmLoaf,
          column: 1,
          waveBanner: 'FİNAL DALGASI!',
        ),
        SpawnEvent(timeSeconds: 67.5, enemyType: EnemyType.burntToast, column: 3),
        SpawnEvent(timeSeconds: 69.0, enemyType: EnemyType.burntToast, column: 2),
        SpawnEvent(timeSeconds: 71.0, enemyType: EnemyType.burntToast, column: 0),
      ],
    );
  }

  static LevelConfig _level2() {
    return const LevelConfig(
      levelNumber: 2,
      title: 'Soğuk Krema',
      subtitle: 'Duman hayaletleri engellerden atlıyor',
      introTip:
          'Naneli Makaron düşmanları yavaşlatır. Duman Hayaleti ilk engelden atlar — arkasına destek koy!',
      startingYeast: 150,
      unlockedDefenders: [
        DefenderType.yeastLantern,
        DefenderType.cookieArcher,
        DefenderType.waffleShield,
        DefenderType.mintMacaron,
      ],
      newlyUnlockedDefender: DefenderType.mintMacaron,
      warmTileCount: 0,
      skyYeastInterval: 7.2,
      events: [
        SpawnEvent(timeSeconds: 5.5, enemyType: EnemyType.burntToast, column: 2),
        SpawnEvent(timeSeconds: 13.0, enemyType: EnemyType.burntToast),
        SpawnEvent(timeSeconds: 20.0, enemyType: EnemyType.ovenWisp, column: 1),
        SpawnEvent(timeSeconds: 26.5, enemyType: EnemyType.burntToast),
        SpawnEvent(timeSeconds: 32.0, enemyType: EnemyType.panHelmLoaf, column: 3),
        SpawnEvent(timeSeconds: 37.0, enemyType: EnemyType.ovenWisp),
        SpawnEvent(
          timeSeconds: 44.0,
          enemyType: EnemyType.ovenWisp,
          column: 2,
          waveBanner: 'DUMAN BASKINI!',
        ),
        SpawnEvent(timeSeconds: 45.5, enemyType: EnemyType.panHelmLoaf, column: 0),
        SpawnEvent(timeSeconds: 47.0, enemyType: EnemyType.burntToast, column: 4),
        SpawnEvent(timeSeconds: 49.0, enemyType: EnemyType.burntToast, column: 1),
        SpawnEvent(timeSeconds: 58.0, enemyType: EnemyType.panHelmLoaf),
        SpawnEvent(timeSeconds: 62.0, enemyType: EnemyType.ovenWisp),
        SpawnEvent(timeSeconds: 66.5, enemyType: EnemyType.burntToast),
        SpawnEvent(
          timeSeconds: 73.0,
          enemyType: EnemyType.panHelmLoaf,
          column: 2,
          waveBanner: 'FİNAL DALGASI!',
        ),
        SpawnEvent(timeSeconds: 74.5, enemyType: EnemyType.ovenWisp, column: 3),
        SpawnEvent(timeSeconds: 76.0, enemyType: EnemyType.ovenWisp, column: 1),
        SpawnEvent(timeSeconds: 78.0, enemyType: EnemyType.panHelmLoaf, column: 4),
        SpawnEvent(timeSeconds: 80.0, enemyType: EnemyType.burntToast, column: 0),
      ],
    );
  }

  static LevelConfig _level3() {
    return const LevelConfig(
      levelNumber: 3,
      title: 'Sıcak Tepsi',
      subtitle: 'Parlayan karolar hız kazandırır, hamur balonları bölünür',
      introTip:
          'Altın parlayan Sıcak Tepsi karoları +%20 hız verir! Sıkıştığında Tarçın Bombası kullan.',
      startingYeast: 175,
      unlockedDefenders: [
        DefenderType.yeastLantern,
        DefenderType.cookieArcher,
        DefenderType.waffleShield,
        DefenderType.mintMacaron,
        DefenderType.cinnamonBomb,
      ],
      newlyUnlockedDefender: DefenderType.cinnamonBomb,
      warmTileCount: 2,
      skyYeastInterval: 7.4,
      events: [
        SpawnEvent(timeSeconds: 5.5, enemyType: EnemyType.burntToast, column: 1),
        SpawnEvent(timeSeconds: 13.0, enemyType: EnemyType.burntToast, column: 3),
        SpawnEvent(timeSeconds: 20.0, enemyType: EnemyType.doughSlime, column: 2),
        SpawnEvent(timeSeconds: 28.0, enemyType: EnemyType.ovenWisp),
        SpawnEvent(timeSeconds: 34.0, enemyType: EnemyType.panHelmLoaf),
        SpawnEvent(timeSeconds: 40.0, enemyType: EnemyType.doughSlime),
        SpawnEvent(
          timeSeconds: 47.0,
          enemyType: EnemyType.doughSlime,
          column: 1,
          waveBanner: 'HAMUR TAŞKINI!',
        ),
        SpawnEvent(timeSeconds: 48.5, enemyType: EnemyType.panHelmLoaf, column: 3),
        SpawnEvent(timeSeconds: 50.0, enemyType: EnemyType.ovenWisp, column: 2),
        SpawnEvent(timeSeconds: 52.0, enemyType: EnemyType.burntToast, column: 0),
        SpawnEvent(timeSeconds: 54.0, enemyType: EnemyType.burntToast, column: 4),
        SpawnEvent(timeSeconds: 63.0, enemyType: EnemyType.doughSlime),
        SpawnEvent(timeSeconds: 68.0, enemyType: EnemyType.ovenWisp),
        SpawnEvent(timeSeconds: 72.0, enemyType: EnemyType.panHelmLoaf),
        SpawnEvent(
          timeSeconds: 80.0,
          enemyType: EnemyType.doughSlime,
          column: 2,
          waveBanner: 'FİNAL DALGASI!',
        ),
        SpawnEvent(timeSeconds: 81.5, enemyType: EnemyType.doughSlime, column: 4),
        SpawnEvent(timeSeconds: 83.0, enemyType: EnemyType.panHelmLoaf, column: 0),
        SpawnEvent(timeSeconds: 84.5, enemyType: EnemyType.ovenWisp, column: 1),
        SpawnEvent(timeSeconds: 86.0, enemyType: EnemyType.ovenWisp, column: 3),
      ],
    );
  }

  static LevelConfig _level4() {
    return const LevelConfig(
      levelNumber: 4,
      title: 'Çifte Fırın',
      subtitle: 'Kömür Fırın Golemi uyanıyor!',
      introTip:
          'Çifte Pretzel Topçu ağır zırhları parçalar. Finaldeki Kömür Golemine Altın Kızartma sakla!',
      startingYeast: 200,
      unlockedDefenders: DefenderType.values,
      newlyUnlockedDefender: DefenderType.doublePretzel,
      warmTileCount: 3,
      skyYeastInterval: 7.4,
      events: [
        SpawnEvent(timeSeconds: 5.0, enemyType: EnemyType.burntToast, column: 2),
        SpawnEvent(timeSeconds: 11.5, enemyType: EnemyType.burntToast),
        SpawnEvent(timeSeconds: 18.0, enemyType: EnemyType.panHelmLoaf, column: 1),
        SpawnEvent(timeSeconds: 24.0, enemyType: EnemyType.ovenWisp, column: 3),
        SpawnEvent(timeSeconds: 30.0, enemyType: EnemyType.doughSlime, column: 2),
        SpawnEvent(timeSeconds: 36.0, enemyType: EnemyType.panHelmLoaf),
        SpawnEvent(
          timeSeconds: 43.0,
          enemyType: EnemyType.panHelmLoaf,
          column: 0,
          waveBanner: 'BÜYÜK FIRIN DALGASI!',
        ),
        SpawnEvent(timeSeconds: 44.5, enemyType: EnemyType.doughSlime, column: 2),
        SpawnEvent(timeSeconds: 46.0, enemyType: EnemyType.ovenWisp, column: 4),
        SpawnEvent(timeSeconds: 48.0, enemyType: EnemyType.burntToast, column: 1),
        SpawnEvent(timeSeconds: 50.0, enemyType: EnemyType.burntToast, column: 3),
        SpawnEvent(timeSeconds: 59.0, enemyType: EnemyType.doughSlime),
        SpawnEvent(timeSeconds: 64.0, enemyType: EnemyType.ovenWisp),
        SpawnEvent(timeSeconds: 69.0, enemyType: EnemyType.panHelmLoaf),
        SpawnEvent(timeSeconds: 74.0, enemyType: EnemyType.burntToast),
        SpawnEvent(
          timeSeconds: 82.0,
          enemyType: EnemyType.charcoalGolem,
          column: 2,
          waveBanner: 'BOSS: KÖMÜR FIRIN GOLEMİ!',
        ),
        SpawnEvent(timeSeconds: 84.0, enemyType: EnemyType.panHelmLoaf, column: 1),
        SpawnEvent(timeSeconds: 85.5, enemyType: EnemyType.panHelmLoaf, column: 3),
        SpawnEvent(timeSeconds: 87.5, enemyType: EnemyType.ovenWisp, column: 0),
        SpawnEvent(timeSeconds: 89.0, enemyType: EnemyType.doughSlime, column: 4),
      ],
    );
  }

  static LevelConfig _level5() {
    return const LevelConfig(
      levelNumber: 5,
      title: 'Büyük Fırın Baskını',
      subtitle: 'Tüm kadroyla tezgâhın son savunması',
      introTip:
          '3 büyük dalga ve çift Kömür Golemi seni bekliyor. Tüm muhafızları uyum içinde kullan!',
      startingYeast: 225,
      unlockedDefenders: DefenderType.values,
      warmTileCount: 3,
      skyYeastInterval: 7.2,
      events: [
        SpawnEvent(timeSeconds: 4.5, enemyType: EnemyType.burntToast, column: 2),
        SpawnEvent(timeSeconds: 10.0, enemyType: EnemyType.panHelmLoaf, column: 0),
        SpawnEvent(timeSeconds: 15.5, enemyType: EnemyType.ovenWisp, column: 4),
        SpawnEvent(timeSeconds: 21.0, enemyType: EnemyType.doughSlime, column: 2),
        SpawnEvent(timeSeconds: 27.0, enemyType: EnemyType.panHelmLoaf),
        SpawnEvent(
          timeSeconds: 34.0,
          enemyType: EnemyType.doughSlime,
          column: 1,
          waveBanner: '1. BÜYÜK BASKIN!',
        ),
        SpawnEvent(timeSeconds: 35.5, enemyType: EnemyType.panHelmLoaf, column: 3),
        SpawnEvent(timeSeconds: 37.0, enemyType: EnemyType.ovenWisp, column: 0),
        SpawnEvent(timeSeconds: 38.5, enemyType: EnemyType.ovenWisp, column: 4),
        SpawnEvent(timeSeconds: 41.0, enemyType: EnemyType.burntToast, column: 2),
        SpawnEvent(timeSeconds: 50.0, enemyType: EnemyType.doughSlime),
        SpawnEvent(timeSeconds: 55.0, enemyType: EnemyType.panHelmLoaf),
        SpawnEvent(
          timeSeconds: 62.0,
          enemyType: EnemyType.charcoalGolem,
          column: 3,
          waveBanner: '2. BASKIN — GOLEM ÖNCÜSÜ!',
        ),
        SpawnEvent(timeSeconds: 64.0, enemyType: EnemyType.doughSlime, column: 1),
        SpawnEvent(timeSeconds: 66.0, enemyType: EnemyType.ovenWisp, column: 2),
        SpawnEvent(timeSeconds: 68.0, enemyType: EnemyType.panHelmLoaf, column: 0),
        SpawnEvent(timeSeconds: 70.0, enemyType: EnemyType.burntToast, column: 4),
        SpawnEvent(timeSeconds: 80.0, enemyType: EnemyType.doughSlime),
        SpawnEvent(timeSeconds: 84.0, enemyType: EnemyType.ovenWisp),
        SpawnEvent(
          timeSeconds: 92.0,
          enemyType: EnemyType.charcoalGolem,
          column: 1,
          waveBanner: 'FİNAL: ÇİFTE GOLEM BASKINI!',
        ),
        SpawnEvent(timeSeconds: 93.5, enemyType: EnemyType.charcoalGolem, column: 3),
        SpawnEvent(timeSeconds: 95.5, enemyType: EnemyType.panHelmLoaf, column: 2),
        SpawnEvent(timeSeconds: 97.0, enemyType: EnemyType.doughSlime, column: 0),
        SpawnEvent(timeSeconds: 98.5, enemyType: EnemyType.doughSlime, column: 4),
        SpawnEvent(timeSeconds: 100.5, enemyType: EnemyType.ovenWisp, column: 2),
      ],
    );
  }
}

/// Generates progressively harder waves for Endless mode (Sonsuz Fırın Nöbeti).
class EndlessWaveGenerator {
  EndlessWaveGenerator({Random? random}) : _rng = random ?? Random();

  final Random _rng;

  List<SpawnEvent> generateWave(int waveIndex, double startTime) {
    final events = <SpawnEvent>[];
    final count = 5 + waveIndex * 2;
    final hpScale = 1.0 + (waveIndex - 1) * 0.12;
    final spacing = max(0.85, 2.6 - waveIndex * 0.12);

    for (var i = 0; i < count; i++) {
      final isFirst = i == 0;
      final enemyType = _pickEnemy(waveIndex, i, count);
      events.add(
        SpawnEvent(
          timeSeconds: startTime + i * spacing,
          enemyType: enemyType,
          column: _rng.nextInt(5),
          waveBanner: isFirst ? 'SONSUZ DALGA $waveIndex!' : null,
          hpMultiplier: hpScale,
        ),
      );
    }
    return events;
  }

  EnemyType _pickEnemy(int wave, int idx, int total) {
    if (wave >= 3 && idx == total - 1 && wave % 2 == 1) {
      return EnemyType.charcoalGolem;
    }
    final roll = _rng.nextDouble();
    if (wave == 1) {
      return roll < 0.72 ? EnemyType.burntToast : EnemyType.panHelmLoaf;
    }
    if (wave == 2) {
      if (roll < 0.42) return EnemyType.burntToast;
      if (roll < 0.72) return EnemyType.panHelmLoaf;
      return EnemyType.ovenWisp;
    }
    if (roll < 0.22) return EnemyType.burntToast;
    if (roll < 0.45) return EnemyType.panHelmLoaf;
    if (roll < 0.67) return EnemyType.ovenWisp;
    if (roll < 0.89) return EnemyType.doughSlime;
    return EnemyType.charcoalGolem;
  }
}
