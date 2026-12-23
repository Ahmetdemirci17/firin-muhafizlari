import 'dart:math';

import '../../models/defender_spec.dart';

class GridCoord {
  const GridCoord(this.col, this.row);

  final int col;
  final int row;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GridCoord && other.col == col && other.row == row;

  @override
  int get hashCode => Object.hash(col, row);

  @override
  String toString() => 'GridCoord($col, $row)';
}

/// Manages 5 columns x 8 rows occupancy and Warm Tile (Sıcak Tepsi) bonus cells.
class GridState {
  GridState({
    this.columns = 5,
    this.rows = 8,
    int warmTileCount = 0,
    Set<GridCoord>? explicitWarmTiles,
    Random? random,
  }) : _cells = List.generate(
          8,
          (_) => List<DefenderType?>.filled(5, null),
        ) {
    if (explicitWarmTiles != null) {
      _warmTiles.addAll(explicitWarmTiles);
    } else if (warmTileCount > 0) {
      _generateWarmTiles(warmTileCount, random ?? Random());
    }
  }

  final int columns;
  final int rows;
  final List<List<DefenderType?>> _cells;
  final Set<GridCoord> _warmTiles = <GridCoord>{};

  Set<GridCoord> get warmTiles => Set.unmodifiable(_warmTiles);

  void _generateWarmTiles(int count, Random rng) {
    // Place warm tiles in strategic mid-board rows (rows 2..6)
    final candidates = <GridCoord>[];
    for (var r = 2; r <= min(rows - 2, 6); r++) {
      for (var c = 0; c < columns; c++) {
        candidates.add(GridCoord(c, r));
      }
    }
    candidates.shuffle(rng);
    for (var i = 0; i < min(count, candidates.length); i++) {
      _warmTiles.add(candidates[i]);
    }
  }

  bool isValidCoord(int col, int row) =>
      col >= 0 && col < columns && row >= 0 && row < rows;

  bool isWarmTile(int col, int row) => _warmTiles.contains(GridCoord(col, row));

  /// Warm tiles (Sıcak Tepsi) boost defender action speed by +20%.
  double speedMultiplierFor(int col, int row) =>
      isWarmTile(col, row) ? 1.2 : 1.0;

  DefenderType? occupantAt(int col, int row) {
    if (!isValidCoord(col, row)) return null;
    return _cells[row][col];
  }

  bool isEmpty(int col, int row) =>
      isValidCoord(col, row) && _cells[row][col] == null;

  bool place(int col, int row, DefenderType type) {
    if (!isEmpty(col, row)) return false;
    _cells[row][col] = type;
    return true;
  }

  /// Removes occupant at [col, row] and returns its 50% spatula refund (or 0).
  int removeWithRefund(int col, int row) {
    final existing = occupantAt(col, row);
    if (existing == null) return 0;
    _cells[row][col] = null;
    final spec = DefenderCatalog.of(existing);
    if (spec.isExplosive) return 0;
    return (spec.cost * 0.5).floor();
  }

  void clearCell(int col, int row) {
    if (isValidCoord(col, row)) {
      _cells[row][col] = null;
    }
  }
}
