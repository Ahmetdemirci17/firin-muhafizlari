import 'dart:math';

import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

import '../bakery_game.dart';
import '../hud_state.dart';

/// Renders the sunlit artisan bakery countertop, brick oven spawn chutes at top,
/// Warm Tile thermal glows, and interactive tap/drag placement previews.
class BoardComponent extends Component with HasGameReference<BakeryGame> {
  BoardComponent() : super(priority: 0);

  double _animTime = 0.0;

  @override
  void update(double dt) {
    super.update(dt);
    _animTime += dt;
  }

  @override
  void render(Canvas canvas) {
    final m = game.metrics;
    final size = game.size;

    // 1. Cozy roasted-walnut kitchen floor surround
    final bgRect = Rect.fromLTWH(0, 0, size.x, size.y);
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF3A1E15),
          Color(0xFF5C3120),
          Color(0xFF422116),
        ],
      ).createShader(bgRect);
    canvas.drawRect(bgRect, bgPaint);

    // 2. Wooden countertop outer frame shadow & bevel
    final outerFrame = Rect.fromLTRB(
      m.boardLeft - 7,
      m.ovenRect.top - 5,
      m.boardRight + 7,
      m.rollingPinRect.bottom + 6,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(outerFrame.translate(0, 4), const Radius.circular(18)),
      Paint()..color = const Color(0x66160A05),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(outerFrame, const Radius.circular(18)),
      Paint()..color = const Color(0xFF7B4122),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(outerFrame, const Radius.circular(18)),
      Paint()
        ..color = const Color(0xFF2E160C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    // 3. Top Brick Oven Hood & 5 glowing arched oven chutes
    _renderBrickOvenHood(canvas, m);

    // 4. 5x8 Alternating Artisan Butcher-Block & Cream Pastry Marble Tiles
    _renderPastryGrid(canvas, m);

    // 5. Bottom Rolling Pin Resting Tray (Altın Vitrin)
    _renderBottomShowcaseTray(canvas, m);

    // 6. Placement Preview / Drag Ghost / Overdrive Target Glow
    _renderInteractionOverlay(canvas, m);
  }

  void _renderBrickOvenHood(Canvas canvas, dynamic m) {
    final Rect ovenRect = m.ovenRect;
    final rRect = RRect.fromRectAndCorners(
      ovenRect,
      topLeft: const Radius.circular(13),
      topRight: const Radius.circular(13),
    );

    final hoodPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF4B2117), Color(0xFF7A3522)],
      ).createShader(ovenRect);
    canvas.drawRRect(rRect, hoodPaint);

    // Subtle mortar brick lines
    final mortarPaint = Paint()
      ..color = const Color(0x45220D08)
      ..strokeWidth = 1.5;
    final midY = ovenRect.top + ovenRect.height * 0.45;
    canvas.drawLine(
      Offset(ovenRect.left + 4, midY),
      Offset(ovenRect.right - 4, midY),
      mortarPaint,
    );

    // 5 Glowing Oven Chutes aligned over columns 0..4
    for (var col = 0; col < m.columns; col++) {
      final cx = m.columnCenterX(col);
      final archW = m.cellSize * 0.72;
      final archH = ovenRect.height * 0.76;
      final archRect = Rect.fromLTWH(
        cx - archW / 2,
        ovenRect.bottom - archH,
        archW,
        archH + 2,
      );
      final archRRect = RRect.fromRectAndCorners(
        archRect,
        topLeft: Radius.circular(archW * 0.48),
        topRight: Radius.circular(archW * 0.48),
      );

      // Dark iron brick rim
      canvas.drawRRect(
        archRRect.inflate(2.2),
        Paint()..color = const Color(0xFF2B140E),
      );

      // Flickering furnace interior glow
      final flicker = 0.5 + 0.5 * sin(_animTime * 4.2 + col * 1.3);
      final glowPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF1F0D09),
            Color.lerp(
              const Color(0xFF8A2B12),
              const Color(0xFFD95B1C),
              flicker,
            )!,
            Color.lerp(
              const Color(0xFFE07622),
              const Color(0xFFFFB84D),
              flicker,
            )!,
          ],
          stops: const [0.0, 0.62, 1.0],
        ).createShader(archRect);
      canvas.drawRRect(archRRect, glowPaint);

      // Cast-iron grate vertical bars
      final barPaint = Paint()
        ..color = const Color(0xAA26120C)
        ..strokeWidth = 2.0;
      for (final frac in const [-0.24, 0.0, 0.24]) {
        final bx = cx + archW * frac;
        canvas.drawLine(
          Offset(bx, archRect.top + 8),
          Offset(bx, archRect.bottom - 1),
          barPaint,
        );
      }
    }

    // Iron oven lip divider strip
    canvas.drawRect(
      Rect.fromLTWH(ovenRect.left, ovenRect.bottom - 3, ovenRect.width, 4),
      Paint()..color = const Color(0xFF331810),
    );
  }

  void _renderPastryGrid(Canvas canvas, dynamic m) {
    final grid = game.gridState;

    for (var row = 0; row < m.rows; row++) {
      for (var col = 0; col < m.columns; col++) {
        final Rect rect = m.tileRect(col, row);
        final isCream = (row + col) % 2 == 0;

        // Warm alternating pastry marble vs honey-oak wood tiles
        final baseColor = isCream
            ? const Color(0xFFF6E7CE)
            : const Color(0xFFE6C598);
        canvas.drawRect(rect, Paint()..color = baseColor);

        // Subtle inner highlight top edge + woodgrain warmth
        canvas.drawLine(
          Offset(rect.left + 1, rect.top + 1),
          Offset(rect.right - 1, rect.top + 1),
          Paint()..color = const Color(0x45FFFFFF),
        );
        if (!isCream) {
          final grainPaint = Paint()
            ..color = const Color(0x1C8B4C24)
            ..strokeWidth = 1.2;
          canvas.drawLine(
            Offset(rect.left + 5, rect.top + rect.height * 0.32),
            Offset(rect.right - 6, rect.top + rect.height * 0.35),
            grainPaint,
          );
          canvas.drawLine(
            Offset(rect.left + 8, rect.top + rect.height * 0.70),
            Offset(rect.right - 4, rect.top + rect.height * 0.67),
            grainPaint,
          );
        }

        // Warm Tile (Sıcak Tepsi) golden pulsing glow + +20% heat emblem!
        if (grid.isWarmTile(col, row)) {
          final pulse = 0.5 + 0.5 * sin(_animTime * 3.4 + col + row);
          final warmGlow = Paint()
            ..shader = RadialGradient(
              colors: [
                Color.fromRGBO(255, 198, 72, 0.38 + pulse * 0.16),
                Color.fromRGBO(255, 128, 36, 0.16 + pulse * 0.08),
                const Color(0x00FF8024),
              ],
            ).createShader(rect);
          canvas.drawRect(rect, warmGlow);

          final borderPaint = Paint()
            ..color = Color.fromRGBO(242, 140, 32, 0.55 + pulse * 0.35)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0;
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect.deflate(2.5), const Radius.circular(6)),
            borderPaint,
          );

          // Tiny warm flame/star corner mark
          final markCenter = Offset(rect.right - 9, rect.top + 9);
          canvas.drawCircle(
            markCenter,
            4.2,
            Paint()..color = const Color(0xFFF59E0B),
          );
          canvas.drawCircle(
            markCenter,
            2.0,
            Paint()..color = const Color(0xFFFFF7D6),
          );
        }
      }
    }

    // Subtle column lane dividers for crisp readability
    final seamPaint = Paint()
      ..color = const Color(0x1E6C3B1E)
      ..strokeWidth = 1.0;
    for (var col = 1; col < m.columns; col++) {
      final x = m.boardLeft + col * m.cellSize;
      canvas.drawLine(
        Offset(x, m.boardTop),
        Offset(x, m.boardBottom),
        seamPaint,
      );
    }
  }

  void _renderBottomShowcaseTray(Canvas canvas, dynamic m) {
    final Rect tray = m.rollingPinRect;
    final rRect = RRect.fromRectAndCorners(
      tray,
      bottomLeft: const Radius.circular(13),
      bottomRight: const Radius.circular(13),
    );
    final trayPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFC48B56), Color(0xFF9C6032)],
      ).createShader(tray);
    canvas.drawRRect(rRect, trayPaint);

    // Subtle wooden trim line separating defense grid from rolling pin shelf
    canvas.drawLine(
      Offset(tray.left, tray.top),
      Offset(tray.right, tray.top),
      Paint()
        ..color = const Color(0xFF5A2F16)
        ..strokeWidth = 2.2,
    );

    // Soft dashed golden defense threshold line
    final dashPaint = Paint()
      ..color = const Color(0x66FFE8B3)
      ..strokeWidth = 1.5;
    for (var x = tray.left + 6; x < tray.right - 8; x += 12) {
      canvas.drawLine(
        Offset(x, tray.top + 3),
        Offset(min(x + 6, tray.right - 4), tray.top + 3),
        dashPaint,
      );
    }
  }

  void _renderInteractionOverlay(Canvas canvas, dynamic m) {
    final tool = game.activeTool;
    final hover = game.hoveredCoord;

    // Highlight every placed defender when Overdrive or Spatula targeting is active
    if (tool.kind == ActiveToolKind.overdrive ||
        tool.kind == ActiveToolKind.spatula) {
      final pulse = 0.45 + 0.35 * sin(_animTime * 6.0);
      final ringColor = tool.kind == ActiveToolKind.overdrive
          ? Color.fromRGBO(255, 200, 48, pulse)
          : Color.fromRGBO(220, 72, 56, pulse);
      final ringPaint = Paint()
        ..color = ringColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0;
      for (final d in game.defenders) {
        final rect = m.tileRect(d.col, d.row).deflate(3);
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(8)),
          ringPaint,
        );
      }
    }

    if (hover == null || tool.kind != ActiveToolKind.placeDefender) return;

    final canPlace = game.gridState.isEmpty(hover.col, hover.row);
    final Rect cellRect = m.tileRect(hover.col, hover.row);

    // Subtle column range highlight beam pointing up toward the oven
    if (canPlace) {
      final laneRect = Rect.fromLTWH(
        m.boardLeft + hover.col * m.cellSize,
        m.boardTop,
        m.cellSize,
        m.boardHeight,
      );
      canvas.drawRect(
        laneRect,
        Paint()..color = const Color(0x1EFFF3C4),
      );
    }

    final fillColor = canPlace
        ? const Color(0x553E9C5C)
        : const Color(0x55D9534F);
    final strokeColor = canPlace
        ? const Color(0xFF2F854C)
        : const Color(0xFFC0392B);

    canvas.drawRRect(
      RRect.fromRectAndRadius(cellRect.deflate(2), const Radius.circular(8)),
      Paint()..color = fillColor,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(cellRect.deflate(2), const Radius.circular(8)),
      Paint()
        ..color = strokeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    // Render translucent ghost sprite of selected defender inside hovered tile
    final defType = tool.defenderType;
    if (defType != null && canPlace) {
      final sprite = game.spriteForDefender(defType);
      if (sprite != null) {
        final inset = m.cellSize * 0.08;
        sprite.render(
          canvas,
          position: Vector2(cellRect.left + inset, cellRect.top + inset),
          size: Vector2.all(m.cellSize - inset * 2),
          overridePaint: Paint()..color = const Color(0xAAFFFFFF),
        );
      }
    }
  }
}
