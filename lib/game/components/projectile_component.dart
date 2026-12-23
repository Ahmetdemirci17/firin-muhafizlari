import 'dart:ui';

import 'package:flame/components.dart';

import '../../audio/sound_manager.dart';
import '../bakery_game.dart';
import 'fx_components.dart';

enum ProjectileKind { cookie, mintFrost, pretzelSalt }

/// Upward-traveling bakery projectile fired by defenders toward incoming enemies.
class ProjectileComponent extends PositionComponent
    with HasGameReference<BakeryGame> {
  ProjectileComponent({
    required this.col,
    required Vector2 startPos,
    required this.damage,
    required this.kind,
    this.horizontalVelocityRatio = 0.0,
    this.isSupercharged = false,
  }) : super(
          position: startPos.clone(),
          anchor: Anchor.center,
          priority: 30,
        );

  final int col;
  final double damage;
  final ProjectileKind kind;

  /// Non-zero for diagonal Overdrive spread volleys.
  final double horizontalVelocityRatio;
  final bool isSupercharged;

  double _spin = 0.0;
  double _trailTimer = 0.0;

  @override
  void update(double dt) {
    super.update(dt);
    final m = game.metrics;
    final diameter = m.cellSize * (isSupercharged ? 0.34 : 0.28);
    size.setValues(diameter, diameter);

    final speedY = m.cellSize * (kind == ProjectileKind.pretzelSalt ? 6.8 : 5.8);
    position.y -= speedY * dt;
    position.x += horizontalVelocityRatio * speedY * dt;
    _spin += dt * 11.0;

    // Emit crisp mint frost or golden overdrive sparkles
    _trailTimer += dt;
    if ((kind == ProjectileKind.mintFrost || isSupercharged) &&
        _trailTimer >= 0.055) {
      _trailTimer = 0.0;
      game.add(
        BurstParticlesComponent(
          origin: position.clone(),
          primaryColor: kind == ProjectileKind.mintFrost
              ? const Color(0xFF9DF2EE)
              : const Color(0xFFFFD86B),
          count: 2,
          minSpeed: 8,
          maxSpeed: 28,
          minRadius: 1.8,
          maxRadius: 3.4,
          lifetime: 0.24,
          gravity: 10,
        ),
      );
    }

    // Check enemy hit
    final hitRadius = m.cellSize * 0.40;
    for (final enemy in List.of(game.enemies)) {
      if (!enemy.isMounted || enemy.isDead) continue;
      // Match same column for straight shots, or pure proximity for angled spread
      final colOk = horizontalVelocityRatio != 0.0
          ? (enemy.position.x - position.x).abs() <= hitRadius
          : enemy.col == col;
      if (colOk && (enemy.position.y - position.y).abs() <= hitRadius) {
        enemy.takeDamage(
          damage,
          applyChill: kind == ProjectileKind.mintFrost,
        );
        game.soundManager.play(SoundEffect.hit);
        _spawnImpactBurst();
        removeFromParent();
        return;
      }
    }

    // Cleanup once projectile leaves top oven hood or horizontal bounds
    if (position.y < m.ovenRect.top - m.cellSize * 0.3 ||
        position.x < m.boardLeft - m.cellSize ||
        position.x > m.boardRight + m.cellSize) {
      removeFromParent();
    }
  }

  void _spawnImpactBurst() {
    switch (kind) {
      case ProjectileKind.cookie:
        game.add(
          BurstParticlesComponent(
            origin: position.clone(),
            primaryColor: const Color(0xFFD99A5B),
            secondaryColor: const Color(0xFF4A2511),
            count: 7,
            minSpeed: 30,
            maxSpeed: 95,
            minRadius: 2.0,
            maxRadius: 4.5,
            lifetime: 0.34,
          ),
        );
      case ProjectileKind.mintFrost:
        game.add(
          BurstParticlesComponent(
            origin: position.clone(),
            primaryColor: const Color(0xFF7BE3DE),
            secondaryColor: const Color(0xFFFFFFFF),
            count: 9,
            minSpeed: 30,
            maxSpeed: 105,
            minRadius: 2.2,
            maxRadius: 4.8,
            lifetime: 0.40,
            gravity: 60,
            squares: true,
          ),
        );
      case ProjectileKind.pretzelSalt:
        game.add(
          BurstParticlesComponent(
            origin: position.clone(),
            primaryColor: const Color(0xFFA85426),
            secondaryColor: const Color(0xFFFFF8EC),
            count: 8,
            minSpeed: 35,
            maxSpeed: 110,
            minRadius: 2.2,
            maxRadius: 4.5,
            lifetime: 0.32,
          ),
        );
    }
  }

  @override
  void render(Canvas canvas) {
    final r = size.x * 0.5;
    canvas.save();
    canvas.translate(r, r);
    canvas.rotate(_spin);

    if (isSupercharged) {
      canvas.drawCircle(
        Offset.zero,
        r * 1.25,
        Paint()..color = const Color(0x66FFD859),
      );
    }

    switch (kind) {
      case ProjectileKind.cookie:
        // Golden baked cookie with crisp chocolate chips
        canvas.drawCircle(Offset.zero, r, Paint()..color = const Color(0xFFD8924C));
        canvas.drawCircle(
          Offset.zero,
          r,
          Paint()
            ..color = const Color(0xFF3E1E0F)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.8,
        );
        final chipPaint = Paint()..color = const Color(0xFF3C1C0E);
        canvas.drawCircle(Offset(-r * 0.35, -r * 0.25), r * 0.2, chipPaint);
        canvas.drawCircle(Offset(r * 0.32, -r * 0.12), r * 0.18, chipPaint);
        canvas.drawCircle(Offset(-r * 0.08, r * 0.34), r * 0.2, chipPaint);

      case ProjectileKind.mintFrost:
        // Glowing icy mint cream sphere with frost core
        canvas.drawCircle(Offset.zero, r * 1.05, Paint()..color = const Color(0xFF5BC0BE));
        canvas.drawCircle(Offset(-r * 0.2, -r * 0.2), r * 0.55, Paint()..color = const Color(0xFFE0FFFD));
        canvas.drawCircle(
          Offset.zero,
          r * 1.05,
          Paint()
            ..color = const Color(0xFF1F6668)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );

      case ProjectileKind.pretzelSalt:
        // Glossy toasted pretzel nugget with coarse salt flecks
        canvas.drawCircle(Offset.zero, r * 0.96, Paint()..color = const Color(0xFF9C4A1E));
        canvas.drawCircle(
          Offset(-r * 0.22, -r * 0.22),
          r * 0.38,
          Paint()..color = const Color(0xFFD98743),
        );
        canvas.drawCircle(
          Offset.zero,
          r * 0.96,
          Paint()
            ..color = const Color(0xFF33160A)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.8,
        );
        final salt = Paint()..color = const Color(0xFFFFFBF2);
        canvas.drawRect(Rect.fromCenter(center: Offset(r * 0.25, -r * 0.15), width: 3, height: 3), salt);
        canvas.drawRect(Rect.fromCenter(center: Offset(-r * 0.22, r * 0.26), width: 3, height: 3), salt);
    }

    canvas.restore();
  }
}
