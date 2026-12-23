import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

import '../../models/enemy_spec.dart';
import '../systems/combat_math.dart';
import '../bakery_game.dart';
import 'defender_component.dart';
import 'fx_components.dart';

/// Marching kitchen invader descending from the brick oven toward the showcase.
/// Supports cast-iron pan armor, Oven Wisp vaulting, Dough Slime splitting,
/// frost chill/freeze overlays, and Charcoal Golem boss tremors.
class EnemyComponent extends PositionComponent
    with HasGameReference<BakeryGame> {
  EnemyComponent({
    required this.type,
    required this.col,
    required double startY,
    this.hpMultiplier = 1.0,
  })  : spec = EnemyCatalog.of(type),
        hp = EnemyCatalog.of(type).maxHp * hpMultiplier,
        maxHpScaled = EnemyCatalog.of(type).maxHp * hpMultiplier,
        armorHp = EnemyCatalog.of(type).armorHp * hpMultiplier,
        maxArmorScaled = EnemyCatalog.of(type).armorHp * hpMultiplier,
        super(
          position: Vector2(0, startY),
          anchor: Anchor.center,
          priority: 25,
        );

  final EnemyType type;
  final EnemySpec spec;
  final int col;
  final double hpMultiplier;

  double hp;
  final double maxHpScaled;
  double armorHp;
  final double maxArmorScaled;

  double _animTime = 0.0;
  double _hitFlash = 0.0;
  double _chillTimer = 0.0;
  double _freezeTimer = 0.0;
  double _golemSlamTimer = 0.0;

  // Oven Wisp single vault leap state
  bool _hasVaulted = false;
  bool _vaulting = false;
  double _vaultProgress = 0.0;
  double _vaultStartY = 0.0;
  double _vaultEndY = 0.0;

  bool _dead = false;
  bool get isDead => _dead;
  bool get isChilled => _chillTimer > 0;
  bool get isFrozen => _freezeTimer > 0;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _syncHorizontalAndSize();
  }

  void _syncHorizontalAndSize() {
    final m = game.metrics;
    position.x = m.columnCenterX(col);
    final dim = m.cellSize * 0.90 * spec.scaleFactor;
    size.setValues(dim, dim);
  }

  void takeDamage(double amount, {bool applyChill = false}) {
    if (_dead) return;
    if (applyChill) {
      _chillTimer = max(_chillTimer, CombatMath.chillDurationSeconds);
    }

    final res = CombatMath.applyDamage(
      currentArmor: armorHp,
      currentHp: hp,
      incomingDamage: amount,
    );
    armorHp = res.remainingArmor;
    hp = res.remainingHp;
    _hitFlash = 0.13;

    if (res.armorBrokenNow) {
      game.add(
        FloatingTextComponent(
          text: 'TAVA KIRILDI!',
          startPosition: Vector2(position.x, position.y - size.y * 0.45),
          color: const Color(0xFFD6E0E8),
          fontSize: 12.0,
        ),
      );
      game.add(
        BurstParticlesComponent(
          origin: Vector2(position.x, position.y - size.y * 0.28),
          primaryColor: const Color(0xFF3E424A),
          secondaryColor: const Color(0xFFB5BDC6),
          count: 10,
          minSpeed: 45,
          maxSpeed: 135,
          squares: true,
        ),
      );
    }

    if (res.defeated) {
      _die(spawnSplits: true, grantRewards: true);
    }
  }

  void applyFreeze(double durationSeconds) {
    if (_dead) return;
    _freezeTimer = max(_freezeTimer, durationSeconds);
    _chillTimer = max(_chillTimer, durationSeconds + 2.0);
  }

  void crushByRollingPin() {
    if (_dead) return;
    _die(spawnSplits: false, grantRewards: true);
  }

  void _die({required bool spawnSplits, required bool grantRewards}) {
    if (_dead) return;
    _dead = true;

    game.add(
      BurstParticlesComponent(
        origin: position.clone(),
        primaryColor: spec.accentColor,
        secondaryColor: const Color(0xFF2B1C16),
        count: spec.isBoss ? 24 : 11,
        minSpeed: 35,
        maxSpeed: spec.isBoss ? 180 : 115,
        lifetime: spec.isBoss ? 0.65 : 0.44,
      ),
    );

    if (spawnSplits && spec.splitsIntoMiniCrumbs > 0) {
      game.spawnSplitMiniCrumbs(col, position.y, spec.splitsIntoMiniCrumbs);
    }

    game.onEnemyDefeated(this, grantRewards: grantRewards);
    removeFromParent();
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_dead) return;

    _syncHorizontalAndSize();
    _animTime += dt;
    if (_hitFlash > 0) _hitFlash = max(0.0, _hitFlash - dt);
    if (_chillTimer > 0) _chillTimer = max(0.0, _chillTimer - dt);
    if (_freezeTimer > 0) _freezeTimer = max(0.0, _freezeTimer - dt);

    final m = game.metrics;
    final speedFactor = CombatMath.effectiveSpeedFactor(
      freezeTimer: _freezeTimer,
      chillTimer: _chillTimer,
    );

    // Handle active Oven Wisp parabolic vault over its first defender
    if (_vaulting) {
      _vaultProgress += dt / 0.52;
      final t = _vaultProgress.clamp(0.0, 1.0);
      position.y = _vaultStartY + (_vaultEndY - _vaultStartY) * t;
      if (t >= 1.0) {
        _vaulting = false;
      }
      return;
    }

    // Check if an alive defender blocks this enemy right ahead
    final blocker = _findBlockingDefender(m.cellSize);
    if (blocker != null) {
      if (spec.canVaultFirstDefender && !_hasVaulted && !isFrozen) {
        _hasVaulted = true;
        _vaulting = true;
        _vaultProgress = 0.0;
        _vaultStartY = position.y;
        _vaultEndY = min(
          m.boardBottom - m.cellSize * 0.25,
          blocker.position.y + m.cellSize * 0.62,
        );
        game.add(
          FloatingTextComponent(
            text: 'SÜZÜLDÜ!',
            startPosition: Vector2(position.x, position.y - size.y * 0.35),
            color: const Color(0xFFFFD86B),
            fontSize: 11.5,
          ),
        );
        return;
      }

      // Chew / slam the defender!
      if (speedFactor > 0) {
        blocker.takeDamage(spec.dps * speedFactor * dt);
        if (spec.isBoss) {
          _golemSlamTimer += dt * speedFactor;
          if (_golemSlamTimer >= 0.85) {
            _golemSlamTimer = 0.0;
            game.triggerScreenShake(3.8, 0.16);
          }
        }
      }
      return;
    }

    // Advance downward along column
    final pixelsPerSec = spec.speedRowsPerSec * m.cellSize * speedFactor;
    position.y += pixelsPerSec * dt;

    // Trigger Rolling Pin if enemy enters bottom showcase threshold
    if (position.y >= m.boardBottom + m.cellSize * 0.05) {
      final pin = game.rollingPinForColumn(col);
      if (pin != null && pin.isReady) {
        pin.trigger();
      } else if (position.y >= m.breachY) {
        game.onShowcaseBreached();
      }
    }
  }

  DefenderComponent? _findBlockingDefender(double cellSize) {
    DefenderComponent? closest;
    var bestDist = double.infinity;
    for (final d in game.defenders) {
      if (!d.isMounted || d.isDead || d.col != col) continue;
      final dy = d.position.y - position.y;
      // Defender blocks enemy when just ahead of enemy center
      if (dy >= -cellSize * 0.18 && dy <= cellSize * 0.44) {
        if (dy.abs() < bestDist) {
          bestDist = dy.abs();
          closest = d;
        }
      }
    }
    return closest;
  }

  @override
  void render(Canvas canvas) {
    final cx = size.x * 0.5;
    final cy = size.y * 0.5;
    final speedFactor = CombatMath.effectiveSpeedFactor(
      freezeTimer: _freezeTimer,
      chillTimer: _chillTimer,
    );

    // 1. Contact shadow (shrinks while Oven Wisp is airborne mid-vault)
    final vaultArc = _vaulting ? sin(_vaultProgress * pi) : 0.0;
    final shadowScale = 1.0 - 0.35 * vaultArc;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, size.y * 0.84),
        width: size.x * 0.68 * shadowScale,
        height: size.y * 0.20 * shadowScale,
      ),
      Paint()..color = const Color(0x45220F07),
    );

    // 2. Expressive walk wobble & bob (or ghost hover + vault arc)
    final wobble = isFrozen
        ? 0.0
        : sin(_animTime * (spec.speedRowsPerSec * 15.0) * max(0.3, speedFactor)) *
            0.075;
    final bobY = type == EnemyType.ovenWisp
        ? sin(_animTime * 5.0) * 4.5 - vaultArc * size.y * 0.55
        : -sin(_animTime * 9.0).abs() * 2.5 * speedFactor;

    canvas.save();
    canvas.translate(cx, cy + bobY);
    canvas.rotate(wobble);
    canvas.translate(-cx, -cy);

    final sprite = game.spriteForEnemy(type);
    if (sprite != null) {
      Paint? overridePaint;
      if (_hitFlash > 0) {
        overridePaint = Paint()
          ..colorFilter = const ColorFilter.mode(
            Color(0xAAFFFFFF),
            BlendMode.srcATop,
          );
      } else if (isFrozen) {
        overridePaint = Paint()
          ..colorFilter = const ColorFilter.mode(
            Color(0x886FE7F0),
            BlendMode.srcATop,
          );
      } else if (isChilled) {
        overridePaint = Paint()
          ..colorFilter = const ColorFilter.mode(
            Color(0x555BC0BE),
            BlendMode.srcATop,
          );
      }
      sprite.render(
        canvas,
        position: Vector2.zero(),
        size: size,
        overridePaint: overridePaint,
      );
    } else {
      canvas.drawCircle(
        Offset(cx, cy),
        size.x * 0.36,
        Paint()..color = spec.accentColor,
      );
    }

    // Visual cue when Pan-Helm Loaf loses its skillet armor: dark cracked tint on top
    if (type == EnemyType.panHelmLoaf && armorHp <= 0) {
      canvas.drawCircle(
        Offset(cx, size.y * 0.24),
        size.x * 0.12,
        Paint()..color = const Color(0x552B140C),
      );
    }

    // Solid frost crystal frame when completely frozen by Mint Macaron Overdrive
    if (isFrozen) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(size.x * 0.12, size.y * 0.14, size.x * 0.76, size.y * 0.72),
          const Radius.circular(10),
        ),
        Paint()
          ..color = const Color(0x558CF4F8)
          ..style = PaintingStyle.fill,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(size.x * 0.12, size.y * 0.14, size.x * 0.76, size.y * 0.72),
          const Radius.circular(10),
        ),
        Paint()
          ..color = const Color(0xFFE0FFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
    }

    canvas.restore();

    // 3. Health + Armor bars (always shown for bosses or any damaged/armored enemy)
    if (spec.isBoss || hp < maxHpScaled || armorHp > 0) {
      _renderBars(canvas);
    }
  }

  void _renderBars(Canvas canvas) {
    final barW = size.x * (spec.isBoss ? 0.85 : 0.70);
    final barH = spec.isBoss ? 6.0 : 4.5;
    final left = (size.x - barW) * 0.5;
    final top = 2.0;

    final hpRatio = (hp / maxHpScaled).clamp(0.0, 1.0);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top, barW, barH),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xBB1E0E09),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top, barW * hpRatio, barH),
        const Radius.circular(3),
      ),
      Paint()
        ..color = spec.isBoss
            ? const Color(0xFFFF6B2B)
            : const Color(0xFFE0483E),
    );

    if (maxArmorScaled > 0 && armorHp > 0) {
      final armorRatio = (armorHp / maxArmorScaled).clamp(0.0, 1.0);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, top - 4.0, barW * armorRatio, 3.0),
          const Radius.circular(2),
        ),
        Paint()..color = const Color(0xFFB7C4CF),
      );
    }
  }
}
