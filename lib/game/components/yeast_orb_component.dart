import 'dart:math';

import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

import '../bakery_game.dart';

/// Collectible Golden Yeast (Altın Maya) orb. Tapping or swiping over it flies
/// it toward the top-left currency HUD with a radiant golden trail.
class YeastOrbComponent extends PositionComponent
    with HasGameReference<BakeryGame> {
  YeastOrbComponent({
    required Vector2 startPos,
    required Vector2 targetPos,
    this.value = 25,
    required this.fromSky,
  })  : _startPos = startPos.clone(),
        _targetPos = targetPos.clone(),
        super(
          position: startPos.clone(),
          anchor: Anchor.center,
          priority: 45,
        );

  final Vector2 _startPos;
  final Vector2 _targetPos;
  final int value;
  final bool fromSky;

  double _age = 0.0;
  double _flightTimer = 0.0;
  bool _collected = false;
  Vector2 _collectStart = Vector2.zero();

  static const double _maxLifetime = 11.5;

  bool get isCollected => _collected;

  bool containsTouch(Vector2 point) {
    if (_collected) return false;
    final hitRadius = max(28.0, game.metrics.cellSize * 0.64);
    return position.distanceTo(point) <= hitRadius;
  }

  void collect() {
    if (_collected) return;
    _collected = true;
    _collectStart = position.clone();
    _flightTimer = 0.0;
    game.onYeastOrbCollected(this);
  }

  @override
  void update(double dt) {
    super.update(dt);
    final cell = game.metrics.cellSize;
    final targetDim = cell * 0.68;
    size.setValues(targetDim, targetDim);

    if (_collected) {
      _flightTimer += dt;
      final t = (_flightTimer / 0.34).clamp(0.0, 1.0);
      final eased = 1.0 - pow(1.0 - t, 3).toDouble();
      final hudDest = Vector2(56, 18);
      position.setFrom(_collectStart + (hudDest - _collectStart) * eased);
      scale.setAll(1.0 - 0.55 * eased);
      if (t >= 1.0) {
        removeFromParent();
      }
      return;
    }

    _age += dt;
    if (fromSky) {
      // Gentle descent from top oven warmth to resting tile
      final travelDur = 2.6;
      final t = (_age / travelDur).clamp(0.0, 1.0);
      final eased = 1.0 - pow(1.0 - t, 2).toDouble();
      final sway = sin(_age * 3.0) * cell * 0.14 * (1.0 - t);
      position.setValues(
        _startPos.x + (_targetPos.x - _startPos.x) * eased + sway,
        _startPos.y + (_targetPos.y - _startPos.y) * eased,
      );
    } else {
      // Juicy parabolic pop out of Mayalı Fener
      const popDur = 0.52;
      final t = (_age / popDur).clamp(0.0, 1.0);
      final arc = sin(t * pi) * cell * 0.48;
      position.setValues(
        _startPos.x + (_targetPos.x - _startPos.x) * t,
        _startPos.y + (_targetPos.y - _startPos.y) * t - arc,
      );
    }

    if (_age >= _maxLifetime) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final sprite = game.yeastOrbSprite;
    final blinkAlpha = (!_collected && _age > _maxLifetime - 2.6)
        ? (0.45 + 0.55 * sin(_age * 16.0).abs())
        : 1.0;

    final cx = size.x * 0.5;
    final cy = size.y * 0.5;
    final pulse = 1.0 + 0.08 * sin(_age * 5.0);

    // Warm golden aura halo behind orb so it stands out on every tile
    canvas.drawCircle(
      Offset(cx, cy),
      size.x * 0.52 * pulse,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Color.fromRGBO(255, 224, 102, 0.72 * blinkAlpha),
            Color.fromRGBO(245, 166, 35, 0.25 * blinkAlpha),
            const Color(0x00F5A623),
          ],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: size.x * 0.55)),
    );

    if (sprite != null) {
      final bobY = sin(_age * 4.0) * 2.0;
      sprite.render(
        canvas,
        position: Vector2(0, bobY),
        size: size,
        overridePaint: Paint()
          ..color = Color.fromRGBO(255, 255, 255, blinkAlpha),
      );
    } else {
      canvas.drawCircle(
        Offset(cx, cy),
        size.x * 0.36,
        Paint()..color = Color.fromRGBO(245, 166, 35, blinkAlpha),
      );
    }
  }
}
