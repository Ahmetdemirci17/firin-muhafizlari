import 'dart:math';

import '../../models/defender_spec.dart';

/// Tracks Golden Yeast (Altın Maya) currency, defender card cooldowns,
/// and Golden Overdrive (Altın Kızartma) meter (0..100).
class EconomySystem {
  EconomySystem({
    required int startingYeast,
    double initialOverdrive = 0.0,
  })  : _yeast = startingYeast,
        _overdrive = initialOverdrive.clamp(0.0, 100.0);

  static const int maxYeast = 9990;
  static const double maxOverdrive = 100.0;

  int _yeast;
  double _overdrive;
  final Map<DefenderType, double> _cooldowns = {
    for (final t in DefenderType.values) t: 0.0,
  };

  int get yeast => _yeast;
  double get overdrive => _overdrive;
  bool get isOverdriveReady => _overdrive >= maxOverdrive;
  double get overdriveRatio => (_overdrive / maxOverdrive).clamp(0.0, 1.0);

  void tick(double dt) {
    for (final type in DefenderType.values) {
      final rem = _cooldowns[type] ?? 0.0;
      if (rem > 0) {
        _cooldowns[type] = max(0.0, rem - dt);
      }
    }
  }

  double cooldownRemaining(DefenderType type) => _cooldowns[type] ?? 0.0;

  /// Returns 0.0 when ready, 1.0 when cooldown just started.
  double cooldownProgress(DefenderType type) {
    final spec = DefenderCatalog.of(type);
    if (spec.cooldownSeconds <= 0) return 0.0;
    return (cooldownRemaining(type) / spec.cooldownSeconds).clamp(0.0, 1.0);
  }

  bool isOnCooldown(DefenderType type) => cooldownRemaining(type) > 0.0;

  bool canAfford(DefenderType type) => _yeast >= DefenderCatalog.of(type).cost;

  bool canSelect(DefenderType type) =>
      canAfford(type) && !isOnCooldown(type);

  void addYeast(int amount) {
    if (amount <= 0) return;
    _yeast = min(maxYeast, _yeast + amount);
  }

  bool spendFor(DefenderType type) {
    if (!canSelect(type)) return false;
    final spec = DefenderCatalog.of(type);
    _yeast -= spec.cost;
    _cooldowns[type] = spec.cooldownSeconds;
    return true;
  }

  void addOverdrive(double amount) {
    if (amount <= 0) return;
    _overdrive = min(maxOverdrive, _overdrive + amount);
  }

  bool consumeOverdrive() {
    if (!isOverdriveReady) return false;
    _overdrive = 0.0;
    return true;
  }

  Map<DefenderType, double> snapshotCooldownProgress() => {
        for (final t in DefenderType.values) t: cooldownProgress(t),
      };
}
