import 'dart:math';

class ArmorDamageResult {
  const ArmorDamageResult({
    required this.remainingArmor,
    required this.remainingHp,
    required this.armorBrokenNow,
    required this.defeated,
  });

  final double remainingArmor;
  final double remainingHp;
  final bool armorBrokenNow;
  final bool defeated;
}

/// Pure combat math helpers shared by Flame components and unit tests.
class CombatMath {
  CombatMath._();

  static const double chillSpeedMultiplier = 0.55; // 45% slow
  static const double chillDurationSeconds = 3.5;
  static const double freezeDurationSeconds = 2.5;
  static const double overdriveDurationSeconds = 5.0;

  /// Applies incoming damage to armor first, then overflows into HP.
  static ArmorDamageResult applyDamage({
    required double currentArmor,
    required double currentHp,
    required double incomingDamage,
  }) {
    if (incomingDamage <= 0) {
      return ArmorDamageResult(
        remainingArmor: currentArmor,
        remainingHp: currentHp,
        armorBrokenNow: false,
        defeated: currentHp <= 0,
      );
    }

    var armor = currentArmor;
    var hp = currentHp;
    var damageLeft = incomingDamage;
    var brokeArmor = false;

    if (armor > 0) {
      final absorbed = min(armor, damageLeft);
      armor -= absorbed;
      damageLeft -= absorbed;
      if (armor <= 0) {
        armor = 0;
        brokeArmor = true;
      }
    }

    if (damageLeft > 0) {
      hp = max(0.0, hp - damageLeft);
    }

    return ArmorDamageResult(
      remainingArmor: armor,
      remainingHp: hp,
      armorBrokenNow: brokeArmor,
      defeated: hp <= 0,
    );
  }

  /// Checks whether target tile/position falls inside a Cinnamon Bomb 3x3 blast
  /// centered on (centerCol, centerRow).
  static bool isWithinCinnamonBlast({
    required int centerCol,
    required int centerRow,
    required int targetCol,
    required double targetRowFloat,
  }) {
    final colDist = (targetCol - centerCol).abs();
    final rowDist = (targetRowFloat - centerRow).abs();
    return colDist <= 1 && rowDist <= 1.35;
  }

  /// Computes 1-3 campaign stars based on how many Rolling Pins were lost.
  static int computeCampaignStars({required int rollingPinsUsed}) {
    if (rollingPinsUsed <= 0) return 3;
    if (rollingPinsUsed <= 2) return 2;
    return 1;
  }

  /// Computes effective enemy speed factor given chill & freeze timers.
  static double effectiveSpeedFactor({
    required double freezeTimer,
    required double chillTimer,
  }) {
    if (freezeTimer > 0) return 0.0;
    if (chillTimer > 0) return chillSpeedMultiplier;
    return 1.0;
  }
}
