import 'dart:math';

import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

class _Particle {
  _Particle({
    required this.pos,
    required this.vel,
    required this.radius,
    required this.color,
    required this.life,
    required this.gravity,
    this.isSquare = false,
  }) : maxLife = life;

  Vector2 pos;
  Vector2 vel;
  double radius;
  Color color;
  double life;
  final double maxLife;
  final double gravity;
  final bool isSquare;
}

/// Crisp, lightweight multi-particle burst (crumbs, frost, flour, embers, pan armor).
class BurstParticlesComponent extends Component {
  BurstParticlesComponent({
    required Vector2 origin,
    required Color primaryColor,
    Color? secondaryColor,
    int count = 10,
    double minSpeed = 35,
    double maxSpeed = 135,
    double minRadius = 2.5,
    double maxRadius = 6.0,
    double lifetime = 0.48,
    double gravity = 180.0,
    bool squares = false,
  }) : super(priority: 50) {
    final rng = Random();
    for (var i = 0; i < count; i++) {
      final angle = rng.nextDouble() * pi * 2;
      final spd = minSpeed + rng.nextDouble() * (maxSpeed - minSpeed);
      final rad = minRadius + rng.nextDouble() * (maxRadius - minRadius);
      final col = (secondaryColor != null && rng.nextBool())
          ? secondaryColor
          : primaryColor;
      _particles.add(
        _Particle(
          pos: origin.clone(),
          vel: Vector2(cos(angle) * spd, sin(angle) * spd - 20),
          radius: rad,
          color: col,
          life: lifetime * (0.65 + rng.nextDouble() * 0.45),
          gravity: gravity,
          isSquare: squares,
        ),
      );
    }
  }

  final List<_Particle> _particles = [];

  @override
  void update(double dt) {
    super.update(dt);
    var alive = 0;
    for (final p in _particles) {
      if (p.life <= 0) continue;
      p.life -= dt;
      p.vel.y += p.gravity * dt;
      p.pos.addScaled(p.vel, dt);
      if (p.life > 0) alive++;
    }
    if (alive == 0) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    for (final p in _particles) {
      if (p.life <= 0) continue;
      final t = (p.life / p.maxLife).clamp(0.0, 1.0);
      final paint = Paint()..color = p.color.withValues(alpha: t);
      if (p.isSquare) {
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset(p.pos.x, p.pos.y),
            width: p.radius * 2 * t,
            height: p.radius * 2 * t,
          ),
          paint,
        );
      } else {
        canvas.drawCircle(Offset(p.pos.x, p.pos.y), p.radius * (0.4 + 0.6 * t), paint);
      }
    }
  }
}

/// Expanding fiery cinnamon shockwave ring for Cinnamon Bomb 3x3 blast.
class ShockwaveRingComponent extends Component {
  ShockwaveRingComponent({
    required this.center,
    required this.maxRadius,
    this.color = const Color(0xFFFF7A2F),
    this.duration = 0.42,
  }) : super(priority: 48);

  final Vector2 center;
  final double maxRadius;
  final Color color;
  final double duration;
  double _elapsed = 0.0;

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    if (_elapsed >= duration) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final t = (_elapsed / duration).clamp(0.0, 1.0);
    final eased = 1.0 - pow(1.0 - t, 3).toDouble();
    final radius = maxRadius * eased;
    final alpha = (1.0 - t).clamp(0.0, 1.0);

    canvas.drawCircle(
      Offset(center.x, center.y),
      radius,
      Paint()..color = color.withValues(alpha: alpha * 0.25),
    );
    canvas.drawCircle(
      Offset(center.x, center.y),
      radius,
      Paint()
        ..color = color.withValues(alpha: alpha * 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.0 * (1.0 - t * 0.65),
    );
  }
}

/// Floating pop-up badge text ("+25", "ALTIN KIZARTMA!", "ZIRH KIRILDI!").
class FloatingTextComponent extends Component {
  FloatingTextComponent({
    required this.text,
    required Vector2 startPosition,
    this.color = const Color(0xFFFFF7D6),
    this.fontSize = 14.0,
    this.duration = 0.85,
  })  : _pos = startPosition.clone(),
        super(priority: 60);

  final String text;
  final Color color;
  final double fontSize;
  final double duration;
  final Vector2 _pos;
  double _elapsed = 0.0;

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    _pos.y -= 34.0 * dt;
    if (_elapsed >= duration) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final t = (_elapsed / duration).clamp(0.0, 1.0);
    final alpha = t < 0.7 ? 1.0 : ((1.0 - t) / 0.3).clamp(0.0, 1.0);

    // Dark outline text for readability over any tile
    final strokePainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.2
            ..color = const Color(0xFF2D1911).withValues(alpha: alpha),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final fillPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          color: color.withValues(alpha: alpha),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final offset = Offset(
      _pos.x - fillPainter.width / 2,
      _pos.y - fillPainter.height / 2,
    );
    strokePainter.paint(canvas, offset);
    fillPainter.paint(canvas, offset);
  }
}
