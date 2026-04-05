import 'package:flutter/material.dart';
import 'grid_model.dart';

enum AppMode { design, knitting }

enum DesignTool { paint, eraser, text }

class AppState extends ChangeNotifier {
  final GridModel gridModel;
  AppMode _mode = AppMode.design;
  DesignTool _activeTool = DesignTool.paint;
  Color _selectedColor = Colors.black;
  List<Color> _palette = [
    Colors.black,
    Colors.white,
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.yellow,
    Colors.orange,
    Colors.purple,
    Colors.brown,
    Colors.grey,
  ];
  int _brushSize = 1;
  int _currentKnittingRow = 0;
  int _hoveredCol = -1;
  int _hoveredRow = -1;

  List<List<bool>>? _textPreview;
  int _textPreviewCol = 0;
  int _textPreviewRow = 0;

  AppState({int gridWidth = 500, int gridHeight = 500})
      : gridModel = GridModel(width: gridWidth, height: gridHeight) {
    _currentKnittingRow = 0;
  }

  AppMode get mode => _mode;
  DesignTool get activeTool => _activeTool;
  Color get selectedColor => _selectedColor;
  List<Color> get palette => List.unmodifiable(_palette);
  int get brushSize => _brushSize;
  int get currentKnittingRow => _currentKnittingRow;
  int get hoveredCol => _hoveredCol;
  int get hoveredRow => _hoveredRow;
  List<List<bool>>? get textPreview => _textPreview;
  int get textPreviewCol => _textPreviewCol;
  int get textPreviewRow => _textPreviewRow;
  bool get hasTextPreview => _textPreview != null;

  set mode(AppMode value) {
    if (_mode == value) return;
    _mode = value;
    notifyListeners();
  }

  set activeTool(DesignTool value) {
    if (_activeTool == value) return;
    _activeTool = value;
    notifyListeners();
  }

  set selectedColor(Color value) {
    if (_selectedColor == value) return;
    _selectedColor = value;
    notifyListeners();
  }

  set brushSize(int value) {
    final clamped = value.clamp(1, 20);
    if (_brushSize == clamped) return;
    _brushSize = clamped;
    notifyListeners();
  }

  void setHoveredCell(int col, int row) {
    if (_hoveredCol == col && _hoveredRow == row) return;
    _hoveredCol = col;
    _hoveredRow = row;
    notifyListeners();
  }

  void addPaletteColor(Color color) {
    if (!_palette.contains(color)) {
      _palette.add(color);
      notifyListeners();
    }
  }

  void removePaletteColor(Color color) {
    if (_palette.remove(color)) {
      if (_selectedColor == color && _palette.isNotEmpty) {
        _selectedColor = _palette.first;
      }
      notifyListeners();
    }
  }

  void paintCell(int col, int row) {
    if (_mode != AppMode.design) return;
    if (_activeTool == DesignTool.text) return;

    final color = _activeTool == DesignTool.paint ? _selectedColor : null;
    final half = (_brushSize - 1) ~/ 2;
    for (int r = row - half; r <= row - half + _brushSize - 1; r++) {
      for (int c = col - half; c <= col - half + _brushSize - 1; c++) {
        gridModel.setCell(c, r, color);
      }
    }
    notifyListeners();
  }

  void startTextPreview(List<List<bool>> bitmap, int col, int row) {
    _textPreview = bitmap;
    _textPreviewCol = col;
    _textPreviewRow = row;
    notifyListeners();
  }

  void moveTextPreview(int col, int row) {
    if (_textPreview == null) return;
    if (_textPreviewCol == col && _textPreviewRow == row) return;
    _textPreviewCol = col;
    _textPreviewRow = row;
    notifyListeners();
  }

  void commitTextPreview() {
    if (_textPreview == null) return;
    stampPixelText(_textPreviewCol, _textPreviewRow, _textPreview!);
    _textPreview = null;
  }

  void cancelTextPreview() {
    if (_textPreview == null) return;
    _textPreview = null;
    notifyListeners();
  }

  void stampPixelText(int startCol, int startRow, List<List<bool>> bitmap) {
    for (int r = 0; r < bitmap.length; r++) {
      for (int c = 0; c < bitmap[r].length; c++) {
        if (bitmap[r][c]) {
          gridModel.setCell(startCol + c, startRow + r, _selectedColor);
        }
      }
    }
    notifyListeners();
  }

  void nextKnittingRow() {
    if (_currentKnittingRow < gridModel.height - 1) {
      _currentKnittingRow++;
      notifyListeners();
    }
  }

  void previousKnittingRow() {
    if (_currentKnittingRow > 0) {
      _currentKnittingRow--;
      notifyListeners();
    }
  }

  void resizeGrid(int newWidth, int newHeight) {
    gridModel.resize(newWidth, newHeight);
    if (_currentKnittingRow >= newHeight) {
      _currentKnittingRow = newHeight - 1;
    }
    notifyListeners();
  }

  void scalePattern(double factor) {
    if (factor <= 0) return;
    gridModel.scaleByFactor(factor);
    _currentKnittingRow = (_currentKnittingRow * factor).round();
    if (_currentKnittingRow >= gridModel.height) {
      _currentKnittingRow = gridModel.height - 1;
    }
    if (_currentKnittingRow < 0) _currentKnittingRow = 0;
    notifyListeners();
  }

  static String? _colorToHex(Color? c) {
    if (c == null) return null;
    return '#${c.value.toRadixString(16).padLeft(8, '0').toUpperCase()}';
  }

  static Color? _hexToColor(String? hex) {
    if (hex == null) return null;
    final s = hex.startsWith('#') ? hex.substring(1) : hex;
    final v = int.tryParse(s, radix: 16);
    if (v == null) return null;
    return Color(v);
  }

  Map<String, dynamic> toJson() {
    final rows = <List<String?>>[];
    for (int r = 0; r < gridModel.height; r++) {
      final row = <String?>[];
      for (int c = 0; c < gridModel.width; c++) {
        row.add(_colorToHex(gridModel.getCell(c, r)));
      }
      rows.add(row);
    }
    return {
      'version': 1,
      'width': gridModel.width,
      'height': gridModel.height,
      'knittingRow': _currentKnittingRow,
      'palette': _palette.map(_colorToHex).toList(),
      'rows': rows,
    };
  }

  void loadFromJson(Map<String, dynamic> json) {
    final width = json['width'] as int;
    final height = json['height'] as int;
    gridModel.resize(width, height);
    gridModel.clear();

    final rows = json['rows'] as List<dynamic>;
    for (int r = 0; r < rows.length && r < height; r++) {
      final row = rows[r] as List<dynamic>;
      for (int c = 0; c < row.length && c < width; c++) {
        gridModel.setCell(c, r, _hexToColor(row[c] as String?));
      }
    }

    _currentKnittingRow = (json['knittingRow'] as int?) ?? 0;
    if (_currentKnittingRow >= height) _currentKnittingRow = 0;

    final paletteData = json['palette'] as List<dynamic>?;
    if (paletteData != null) {
      _palette = paletteData
          .map((e) => _hexToColor(e as String?))
          .whereType<Color>()
          .toList();
      if (_palette.isNotEmpty) {
        _selectedColor = _palette.first;
      }
    }

    _mode = AppMode.design;
    notifyListeners();
  }
}
