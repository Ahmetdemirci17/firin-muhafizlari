import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

import '../../audio/sound_manager.dart';
import '../../models/defender_spec.dart';
import '../systems/combat_math.dart';
import '../bakery_game.dart';
import 'fx_components.dart';
import 'projectile_component.dart';

/// Placed bakery guardian on the 5x8 countertop with breathing micro-animation,
/// Warm Tile speed bonus, Waffle damage stages, Cinnamon 3x3 fuse blast, and
/// Golden Overdrive (Altın Kızartma) superpowers.
class DefenderComponent extends PositionComponent
    with HasGameReference<BakeryGame> {
  DefenderComponent({
    required this.type,
    required this.col,
    required this.row,
  })  : spec = DefenderCatalog.of(type),
        hp = DefenderCatalog.of(type).maxHp,
        super(anchor: Anchor.center, priority: 20);

  final DefenderType type;
  final DefenderSpec spec;
  final int col;
  final int row;

  double hp;
  double caramelArmor = 0.0;
  double _animTime = 0.0;
  double _actionTimer = 0.0;
  double _recoil = 0.0;
  double _hitFlash = 0.0;
  double _overdriveTimer = 0.0;
  double _secondShotDelay = 0.0;
  bool _pendingSecondShot = false;
  bool _detonated = false;

  bool get isDead => hp <= 0 || _detonated;
  bool get isOverdriven => _overdriveTimer > 0;
  double get hpRatio => (hp / spec.maxHp).clamp(0.0, 1.0);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    // Stagger initial lantern drop slightly so first orb feels prompt (~3.8s)
    if (spec.isEconomy) {
      _actionTimer = spec.actionInterval * 0.55;
    } else if (spec.shotsPerVolley > 0) {
      _actionTimer = spec.actionInterval * 0.65;
    }
    syncToMetrics();
  }

  void syncToMetrics() {
    final m = game.metrics;
    position.setFrom(m.tileCenter(col, row));
    final dim = m.cellSize * 0.90;
    size.setValues(dim, dim);
  }

  void takeDamage(double amount) {
    if (isDead) return;
    final res = CombatMath.applyDamage(
      currentArmor: caramelArmor,
      currentHp: hp,
      incomingDamage: amount,
    );
    caramelArmor = res.remainingArmor;
    hp = res.remainingHp;
    _hitFlash = 0.14;
    if (res.defeated) {
      _onDefeated();
    }
  }

  /// Activates Golden Overdrive (Altın Kızartma) on this defender!
  void activateOverdrive() {
    if (isDead) return;
    hp = spec.maxHp; // Full heal!
    _recoil = 1.0;
    game.soundManager.play(SoundEffect.overdrive);
    game.add(
      FloatingTextComponent(
        text: 'ALTIN KIZARTMA!',
        startPosition: Vector2(position.x, position.y - size.y * 0.45),
        color: const Color(0xFFFFE066),
        fontSize: 13.5,
      ),
    );
    game.add(
      BurstParticlesComponent(
        origin: position.clone(),
        primaryColor: const Color(0xFFFFD859),
        secondaryColor: const Color(0xFFFFF8DC),
        count: 16,
        minSpeed: 40,
        maxSpeed: 135,
        lifetime: 0.6,
        gravity: 40,
      ),
    );

    switch (type) {
      case DefenderType.yeastLantern:
        _overdriveTimer = 2.0;
        for (var i = 0; i < 3; i++) {
          game.spawnLanternYeast(position, spreadIndex: i - 1);
        }
      case DefenderType.cookieArcher:
        _overdriveTimer = CombatMath.overdriveDurationSeconds;
      case DefenderType.waffleShield:
        _overdriveTimer = CombatMath.overdriveDurationSeconds;
        caramelArmor = 350.0;
        game.add(
          FloatingTextComponent(
            text: '+350 KARAMEL ZIRH!',
            startPosition: Vector2(position.x, position.y - size.y * 0.2),
            color: const Color(0xFFFFC145),
            fontSize: 12.5,
          ),
        );
      case DefenderType.mintMacaron:
        _overdriveTimer = CombatMath.overdriveDurationSeconds;
        // Freeze every enemy in this column!
        var frozeAny = false;
        for (final e in List.of(game.enemies)) {
          if (!e.isMounted || e.isDead) continue;
          if (e.col == col) {
            e.applyFreeze(CombatMath.freezeDurationSeconds);
            e.takeDamage(35, applyChill: true);
            frozeAny = true;
          }
        }
        if (frozeAny) {
          game.soundManager.play(SoundEffect.frost);
          game.add(
            FloatingTextComponent(
              text: 'SÜTUN DONDURULDU!',
              startPosition: Vector2(position.x, position.y - size.y * 0.2),
              color: const Color(0xFF9DF2EE),
              fontSize: 12.5,
            ),
          );
        }
      case DefenderType.doublePretzel:
        _overdriveTimer = CombatMath.overdriveDurationSeconds;
      case DefenderType.cinnamonBomb:
        _detonate(supercharged: true);
    }
  }

  void _onDefeated() {
    game.add(
      BurstParticlesComponent(
        origin: position.clone(),
        primaryColor: spec.accentColor,
        secondaryColor: const Color(0xFFF6E7CE),
        count: 12,
        minSpeed: 30,
        maxSpeed: 105,
      ),
    );
    game.onDefenderRemoved(this);
    removeFromParent();
  }

  void _detonate({bool supercharged = false}) {
    if (_detonated) return;
    _detonated = true;
    final blastDmg = supercharged ? 450.0 : spec.damage;

    game.soundManager.play(SoundEffect.boom);
    game.triggerScreenShake(9.0, 0.36);

    game.add(
      ShockwaveRingComponent(
        center: position.clone(),
        maxRadius: game.metrics.cellSize * 1.75,
        color: const Color(0xFFFF6E24),
        duration: 0.45,
      ),
    );
    game.add(
      BurstParticlesComponent(
        origin: position.clone(),
        primaryColor: const Color(0xFFFF7A2F),
        secondaryColor: const Color(0xFF9C441E),
        count: 26,
        minSpeed: 55,
        maxSpeed: 210,
        minRadius: 3.5,
        maxRadius: 8.5,
        lifetime: 0.62,
        gravity: 110,
      ),
    );
    game.add(
      FloatingTextComponent(
        text: 'TARÇIN PATLAMASI!',
        startPosition: Vector2(position.x, position.y - size.y * 0.3),
        color: const Color(0xFFFFB84D),
        fontSize: 14.5,
      ),
    );

    for (final enemy in List.of(game.enemies)) {
      if (!enemy.isMounted || enemy.isDead) continue;
      final enemyRowFloat = game.metrics.rowFloatAtY(enemy.position.y);
      if (CombatMath.isWithinCinnamonBlast(
        centerCol: col,
        centerRow: row,
        targetCol: enemy.col,
        targetRowFloat: enemyRowFloat,
      )) {
        enemy.takeDamage(blastDmg);
      }
    }

    game.onDefenderRemoved(this);
    removeFromParent();
  }

  @override
  void update(double dt) {
    super.update(dt);
    syncToMetrics();

    _animTime += dt;
    if (_recoil > 0) _recoil = max(0.0, _recoil - dt * 5.0);
    if (_hitFlash > 0) _hitFlash = max(0.0, _hitFlash - dt);
    if (_overdriveTimer > 0) _overdriveTimer = max(0.0, _overdriveTimer - dt);

    // Warm Tile (+20%) and Overdrive (2.0x) speed multipliers
    final warmMul = game.gridState.speedMultiplierFor(col, row);
    final overdriveMul = isOverdriven ? 2.0 : 1.0;
    final rateMul = warmMul * overdriveMul;

    if (spec.isExplosive) {
      _actionTimer += dt;
      // Spark particles on burning fuse
      if (Random().nextDouble() < dt * 16) {
        game.add(
          BurstParticlesComponent(
            origin: Vector2(position.x + 2, position.y - size.y * 0.36),
            primaryColor: const Color(0xFFFFC83D),
            secondaryColor: const Color(0xFFFF5E1A),
            count: 2,
            minSpeed: 25,
            maxSpeed: 65,
            minRadius: 1.8,
            maxRadius: 3.5,
            lifetime: 0.22,
          ),
        );
      }
      if (_actionTimer >= spec.actionInterval) {
        _detonate();
      }
      return;
    }

    if (spec.isEconomy) {
      _actionTimer += dt * rateMul;
      if (_actionTimer >= spec.actionInterval) {
        _actionTimer = 0.0;
        _recoil = 0.85;
        game.spawnLanternYeast(position);
      }
      return;
    }

    if (spec.shotsPerVolley > 0) {
      if (_pendingSecondShot) {
        _secondShotDelay -= dt;
        if (_secondShotDelay <= 0) {
          _pendingSecondShot = false;
          _fireProjectileVolley(isSecondBurst: true);
        }
      }

      _actionTimer += dt * rateMul;
      if (_actionTimer >= spec.actionInterval &&
          game.hasEnemyInColumnAhead(col, position.y)) {
        _actionTimer = 0.0;
        _fireProjectileVolley(isSecondBurst: false);
        if (spec.shotsPerVolley >= 2 ||
            (type == DefenderType.cookieArcher && isOverdriven)) {
          _pendingSecondShot = true;
          _secondShotDelay = 0.16;
        }
      }
    }
  }

  void _fireProjectileVolley({required bool isSecondBurst}) {
    _recoil = 0.85;
    final muzzle = Vector2(position.x, position.y - size.y * 0.34);

    if (type == DefenderType.mintMacaron) {
      game.soundManager.play(SoundEffect.frost);
      game.add(
        ProjectileComponent(
          col: col,
          startPos: muzzle,
          damage: spec.damage,
          kind: ProjectileKind.mintFrost,
          isSupercharged: isOverdriven,
        ),
      );
      return;
    }

    game.soundManager.play(SoundEffect.shoot);
    final kind = type == DefenderType.doublePretzel
        ? ProjectileKind.pretzelSalt
        : ProjectileKind.cookie;

    game.add(
      ProjectileComponent(
        col: col,
        startPos: muzzle,
        damage: spec.damage,
        kind: kind,
        isSupercharged: isOverdriven,
      ),
    );

    // Double Pretzel Overdrive: also fires angled side pretzel shots!
    if (type == DefenderType.doublePretzel && isOverdriven && !isSecondBurst) {
      for (final angle in const [-0.26, 0.26]) {
        game.add(
          ProjectileComponent(
            col: col,
            startPos: muzzle,
            damage: spec.damage * 0.85,
            kind: ProjectileKind.pretzelSalt,
            horizontalVelocityRatio: angle,
            isSupercharged: true,
          ),
        );
      }
    }
  }

  @override
  void render(Canvas canvas) {
    final cx = size.x * 0.5;
    final cy = size.y * 0.5;

    // 1. Soft floor contact shadow
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, size.y * 0.84),
        width: size.x * 0.72,
        height: size.y * 0.22,
      ),
      Paint()..color = const Color(0x40261209),
    );

    // 2. Golden Overdrive pulsing halo
    if (isOverdriven) {
      final glow = 0.5 + 0.5 * sin(_animTime * 11.0);
      canvas.drawCircle(
        Offset(cx, cy),
        size.x * (0.48 + 0.05 * glow),
        Paint()
          ..color = Color.fromRGBO(255, 214, 72, 0.35 + glow * 0.22),
      );
      canvas.drawCircle(
        Offset(cx, cy),
        size.x * 0.48,
        Paint()
          ..color = const Color(0xFFFFC107)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );
    }

    // 3. Breathing + Recoil + Bomb Fuse Swell micro-animation
    var scaleX = 1.0 + 0.03 * sin(_animTime * 3.4 + col + row);
    var scaleY = 1.0 - 0.03 * sin(_animTime * 3.4 + col + row);
    if (_recoil > 0) {
      scaleX += 0.10 * _recoil;
      scaleY -= 0.12 * _recoil;
    }
    if (spec.isExplosive) {
      final fuseProgress = (_actionTimer / spec.actionInterval).clamp(0.0, 1.0);
      final swell = 1.0 + 0.26 * fuseProgress + 0.05 * sin(_animTime * 35.0);
      scaleX = swell;
      scaleY = swell;
    }

    canvas.save();
    canvas.translate(cx, size.y * 0.85);
    canvas.scale(scaleX, scaleY);
    canvas.translate(-cx, -size.y * 0.85);

    final sprite = game.spriteForDefender(type);
    if (sprite != null) {
      Paint? overridePaint;
      if (_hitFlash > 0) {
        overridePaint = Paint()
          ..colorFilter = const ColorFilter.mode(
            Color(0x99FFFFFF),
            BlendMode.srcATop,
          );
      } else if (spec.isWall && hpRatio < 0.35) {
        overridePaint = Paint()
          ..colorFilter = const ColorFilter.mode(
            Color(0x448B3A1E),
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
        size.x * 0.38,
        Paint()..color = spec.accentColor,
      );
    }

    // Waffle Shield crisp crack indicators when below 66% / 33% HP
    if (spec.isWall && hpRatio < 0.66) {
      final crackPaint = Paint()
        ..color = const Color(0xCC3B1B0D)
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(cx - size.x * 0.18, cy - size.y * 0.15),
        Offset(cx - size.x * 0.05, cy + size.y * 0.02),
        crackPaint,
      );
      if (hpRatio < 0.34) {
        canvas.drawLine(
          Offset(cx + size.x * 0.16, cy - size.y * 0.12),
          Offset(cx + size.x * 0.04, cy + size.y * 0.14),
          crackPaint,
        );
      }
    }

    // Caramel Armor sparkling golden rim on Waffle Shield
    if (caramelArmor > 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(3, 3, size.x - 6, size.y - 6),
          const Radius.circular(12),
        ),
        Paint()
          ..color = const Color(0xFFFFB300)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0,
      );
    }

    canvas.restore();

    // 4. Compact HP bar (shown whenever damaged or armored)
    if (hp < spec.maxHp || caramelArmor > 0) {
      _renderHealthBar(canvas);
    }
  }

  void _renderHealthBar(Canvas canvas) {
    final barW = size.x * 0.74;
    final barH = 5.0;
    final left = (size.x - barW) * 0.5;
    final top = size.y - 5.5;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top, barW, barH),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xAA23110B),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top, barW * hpRatio, barH),
        const Radius.circular(3),
      ),
      Paint()
        ..color = hpRatio > 0.45
            ? const Color(0xFF4CAF50)
            : const Color(0xFFE5533D),
    );

    if (caramelArmor > 0) {
      final armorRatio = (caramelArmor / 350.0).clamp(0.0, 1.0);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, top - 4.0, barW * armorRatio, 3.0),
          const Radius.circular(2),
        ),
        Paint()..color = const Color(0xFFFFC107),
      );
    }
  }
}
