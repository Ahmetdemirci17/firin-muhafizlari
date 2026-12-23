import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

import 'systems/grid_state.dart';

/// Computes responsive portrait board coordinates for a 5x8 bakery countertop
/// with a brick oven spawn hood at the top and Rolling Pin sweepers at the bottom.
class BoardMetrics {
  const BoardMetrics({
    required this.canvasSize,
    required this.columns,
    required this.rows,
    required this.cellSize,
    required this.boardLeft,
    required this.boardTop,
    required this.ovenHeaderHeight,
    required this.rollingPinStripHeight,
  });

  factory BoardMetrics.compute(
    Vector2 canvasSize, {
    int columns = 5,
    int rows = 8,
  }) {
    final safeW = max(120.0, canvasSize.x - 16.0);
    final safeH = max(240.0, canvasSize.y - 12.0);

    // Reserve ~0.82 cell for top brick oven chutes and ~0.68 cell for bottom Rolling Pin strip
    const extraVerticalCells = 1.50;
    final cellByWidth = safeW / columns;
    final cellByHeight = safeH / (rows + extraVerticalCells);
    final cellSize = min(cellByWidth, cellByHeight);

    final ovenH = cellSize * 0.82;
    final pinH = cellSize * 0.68;
    final totalH = ovenH + rows * cellSize + pinH;
    final totalW = columns * cellSize;

    final boardLeft = (canvasSize.x - totalW) * 0.5;
    final topMargin = max(4.0, (canvasSize.y - totalH) * 0.5);
    final boardTop = topMargin + ovenH;

    return BoardMetrics(
      canvasSize: canvasSize.clone(),
      columns: columns,
      rows: rows,
      cellSize: cellSize,
      boardLeft: boardLeft,
      boardTop: boardTop,
      ovenHeaderHeight: ovenH,
      rollingPinStripHeight: pinH,
    );
  }

  final Vector2 canvasSize;
  final int columns;
  final int rows;
  final double cellSize;
  final double boardLeft;
  final double boardTop;
  final double ovenHeaderHeight;
  final double rollingPinStripHeight;

  double get boardWidth => columns * cellSize;
  double get boardHeight => rows * cellSize;
  double get boardRight => boardLeft + boardWidth;
  double get boardBottom => boardTop + boardHeight;

  Rect get boardRect =>
      Rect.fromLTWH(boardLeft, boardTop, boardWidth, boardHeight);

  Rect get ovenRect => Rect.fromLTWH(
        boardLeft,
        boardTop - ovenHeaderHeight,
        boardWidth,
        ovenHeaderHeight,
      );

  Rect get rollingPinRect => Rect.fromLTWH(
        boardLeft,
        boardBottom,
        boardWidth,
        rollingPinStripHeight,
      );

  double get spawnY => boardTop - ovenHeaderHeight * 0.35;
  double get rollingPinY => boardBottom + rollingPinStripHeight * 0.48;
  double get breachY => boardBottom + rollingPinStripHeight * 0.72;

  double columnCenterX(int col) => boardLeft + (col + 0.5) * cellSize;
  double rowCenterY(int row) => boardTop + (row + 0.5) * cellSize;

  Vector2 tileCenter(int col, int row) =>
      Vector2(columnCenterX(col), rowCenterY(row));

  Rect tileRect(int col, int row) => Rect.fromLTWH(
        boardLeft + col * cellSize,
        boardTop + row * cellSize,
        cellSize,
        cellSize,
      );

  double rowFloatAtY(double y) => (y - boardTop) / cellSize - 0.5;

  GridCoord? pixelToCoord(Vector2 pos) {
    if (pos.x < boardLeft ||
        pos.x >= boardRight ||
        pos.y < boardTop ||
        pos.y >= boardBottom) {
      return null;
    }
    final col = ((pos.x - boardLeft) / cellSize).floor();
    final row = ((pos.y - boardTop) / cellSize).floor();
    if (col < 0 || col >= columns || row < 0 || row >= rows) return null;
    return GridCoord(col, row);
  }
}
