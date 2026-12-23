import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

import '../../audio/sound_manager.dart';
import '../bakery_game.dart';
import 'fx_components.dart';

enum RollingPinState { ready, sweeping, spent }

/// Column-end emergency wooden Rolling Pin sweeper (Ahşap Merdane).
class RollingPinComponent extends PositionComponent
    with HasGameReference<BakeryGame> {
  RollingPinComponent({required this.col})
      : super(anchor: Anchor.center, priority: 35);

  final int col;
  RollingPinState state = RollingPinState.ready;
  double _flourTimer = 0.0;
  double _rollPhase = 0.0;

  bool get isReady => state == RollingPinState.ready;

  void syncToMetrics() {
    final m = game.metrics;
    size.setValues(m.cellSize * 0.92, m.cellSize * 0.54);
    if (state == RollingPinState.ready) {
      position.setValues(m.columnCenterX(col), m.rollingPinY);
    }
  }

  void trigger() {
    if (state != RollingPinState.ready) return;
    state = RollingPinState.sweeping;
    game.soundManager.play(SoundEffect.rollingPin);
    game.triggerScreenShake(5.5, 0.28);
    game.onRollingPinTriggered(col);
  }

  @override
  void update(double dt) {
    super.update(dt);
    final m = game.metrics;
    size.setValues(m.cellSize * 0.92, m.cellSize * 0.54);

    if (state == RollingPinState.ready) {
      position.setValues(m.columnCenterX(col), m.rollingPinY);
      return;
    }

    if (state == RollingPinState.sweeping) {
      final speed = m.cellSize * 7.8;
      position.y -= speed * dt;
      _rollPhase += dt * 26.0;
      _flourTimer += dt;

      if (_flourTimer >= 0.045) {
        _flourTimer = 0.0;
        game.add(
          BurstParticlesComponent(
            origin: Vector2(position.x, position.y + size.y * 0.25),
            primaryColor: const Color(0xFFFFFBF2),
            secondaryColor: const Color(0xFFF3DFC1),
            count: 5,
            minSpeed: 20,
            maxSpeed: 75,
            minRadius: 3.0,
            maxRadius: 6.5,
            lifetime: 0.42,
            gravity: 30,
          ),
        );
      }

      // Sweep every enemy in this column that touches the rolling pin
      for (final enemy in List.of(game.enemies)) {
        if (!enemy.isMounted || enemy.isDead) continue;
        if (enemy.col == col &&
            (enemy.position.y - position.y).abs() <= m.cellSize * 0.58) {
          enemy.crushByRollingPin();
        }
      }

      if (position.y < m.ovenRect.top - m.cellSize * 0.5) {
        state = RollingPinState.spent;
        removeFromParent();
      }
    }
  }

  @override
  void render(Canvas canvas) {
    if (state == RollingPinState.spent) return;

    // Soft resting shadow under rolling pin
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.x * 0.5, size.y * 0.72),
        width: size.x * 0.78,
        height: size.y * 0.34,
      ),
      Paint()..color = const Color(0x44221108),
    );

    final sprite = game.rollingPinSprite;
    final wobble = state == RollingPinState.sweeping
        ? sin(_rollPhase) * 0.08
        : 0.0;

    canvas.save();
    canvas.translate(size.x * 0.5, size.y * 0.5);
    canvas.scale(1.0, 1.0 + wobble);
    if (sprite != null) {
      sprite.render(
        canvas,
        position: Vector2(-size.x * 0.5, -size.y * 0.78),
        size: Vector2(size.x, size.x * 0.92),
      );
    } else {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: size.x * 0.85,
            height: size.y * 0.55,
          ),
          const Radius.circular(8),
        ),
        Paint()..color = const Color(0xFFD49A6A),
      );
    }
    canvas.restore();
  }
}
