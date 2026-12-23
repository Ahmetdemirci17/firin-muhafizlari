import '../models/defender_spec.dart';

enum GameStatus { playing, victory, defeat }

enum ActiveToolKind { none, placeDefender, spatula, overdrive }

class ActiveTool {
  const ActiveTool.none()
      : kind = ActiveToolKind.none,
        defenderType = null;

  const ActiveTool.place(DefenderType type)
      : kind = ActiveToolKind.placeDefender,
        defenderType = type;

  const ActiveTool.spatula()
      : kind = ActiveToolKind.spatula,
        defenderType = null;

  const ActiveTool.overdrive()
      : kind = ActiveToolKind.overdrive,
        defenderType = null;

  final ActiveToolKind kind;
  final DefenderType? defenderType;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ActiveTool &&
          other.kind == kind &&
          other.defenderType == defenderType;

  @override
  int get hashCode => Object.hash(kind, defenderType);
}

class HudSnapshot {
  const HudSnapshot({
    required this.yeast,
    required this.overdriveRatio,
    required this.overdriveReady,
    required this.waveProgress,
    required this.waveFlagRatios,
    required this.endlessWave,
    required this.score,
    required this.speedMultiplier,
    required this.paused,
    required this.muted,
    required this.activeTool,
    required this.cooldownProgress,
    required this.status,
    required this.starsEarned,
    required this.rollingPinsRemaining,
    required this.levelTitle,
    required this.isEndless,
    this.bannerText,
    this.introTip,
  });

  final int yeast;
  final double overdriveRatio;
  final bool overdriveReady;
  final double waveProgress;
  final List<double> waveFlagRatios;
  final int endlessWave;
  final int score;
  final double speedMultiplier;
  final bool paused;
  final bool muted;
  final ActiveTool activeTool;
  final Map<DefenderType, double> cooldownProgress;
  final GameStatus status;
  final int starsEarned;
  final int rollingPinsRemaining;
  final String levelTitle;
  final bool isEndless;
  final String? bannerText;
  final String? introTip;
}
