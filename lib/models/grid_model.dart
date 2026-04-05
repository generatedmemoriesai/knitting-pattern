import 'dart:ui';

class GridModel {
  int _width;
  int _height;
  late List<List<Color?>> _cells;

  GridModel({int width = 500, int height = 500})
      : _width = width,
        _height = height {
    _cells = List.generate(height, (_) => List.filled(width, null));
  }

  int get width => _width;
  int get height => _height;

  Color? getCell(int col, int row) {
    if (col < 0 || col >= _width || row < 0 || row >= _height) return null;
    return _cells[row][col];
  }

  void setCell(int col, int row, Color? color) {
    if (col < 0 || col >= _width || row < 0 || row >= _height) return;
    _cells[row][col] = color;
  }

  List<Color?> getRow(int row) {
    if (row < 0 || row >= _height) return [];
    return _cells[row];
  }

  /// Returns run-length encoded segments for a row: list of (color, count).
  List<(Color?, int)> getRowSegments(int row) {
    if (row < 0 || row >= _height) return [];
    final rowData = _cells[row];
    if (rowData.isEmpty) return [];

    final segments = <(Color?, int)>[];
    Color? current = rowData[0];
    int count = 1;

    for (int i = 1; i < rowData.length; i++) {
      if (rowData[i] == current) {
        count++;
      } else {
        segments.add((current, count));
        current = rowData[i];
        count = 1;
      }
    }
    segments.add((current, count));
    return segments;
  }

  void resize(int newWidth, int newHeight) {
    final newCells =
        List.generate(newHeight, (_) => List<Color?>.filled(newWidth, null));
    final copyW = newWidth < _width ? newWidth : _width;
    final copyH = newHeight < _height ? newHeight : _height;
    for (int r = 0; r < copyH; r++) {
      for (int c = 0; c < copyW; c++) {
        newCells[r][c] = _cells[r][c];
      }
    }
    _cells = newCells;
    _width = newWidth;
    _height = newHeight;
  }

  /// Scales the grid content by an arbitrary factor using nearest-neighbor sampling.
  /// factor > 1.0 enlarges, factor < 1.0 shrinks.
  void scaleByFactor(double factor) {
    if (factor <= 0) return;
    final newWidth = (_width * factor).round();
    final newHeight = (_height * factor).round();
    if (newWidth < 1 || newHeight < 1) return;

    final newCells =
        List.generate(newHeight, (_) => List<Color?>.filled(newWidth, null));
    for (int r = 0; r < newHeight; r++) {
      final srcR = (r / factor).floor().clamp(0, _height - 1);
      for (int c = 0; c < newWidth; c++) {
        final srcC = (c / factor).floor().clamp(0, _width - 1);
        newCells[r][c] = _cells[srcR][srcC];
      }
    }
    _cells = newCells;
    _width = newWidth;
    _height = newHeight;
  }

  void clear() {
    for (int r = 0; r < _height; r++) {
      for (int c = 0; c < _width; c++) {
        _cells[r][c] = null;
      }
    }
  }
}
