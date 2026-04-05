import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/app_state.dart';
import '../models/grid_model.dart';

class _GridCanvasPainter extends CustomPainter {
  final GridModel gridModel;
  final double cellSize;
  final AppMode mode;
  final int currentKnittingRow;
  final int hoveredCol;
  final int hoveredRow;
  final List<List<bool>>? textPreview;
  final int textPreviewCol;
  final int textPreviewRow;
  final Color textPreviewColor;
  final double zoomLevel;

  _GridCanvasPainter({
    required this.gridModel,
    required this.cellSize,
    required this.mode,
    required this.currentKnittingRow,
    required this.hoveredCol,
    required this.hoveredRow,
    this.textPreview,
    this.textPreviewCol = 0,
    this.textPreviewRow = 0,
    this.textPreviewColor = Colors.black,
    this.zoomLevel = 1.0,
  });

  Color _contrastColor(Color? bg) {
    if (bg == null) return Colors.black;
    final luminance = bg.computeLuminance();
    if (luminance > 0.5) return Colors.black;
    return const Color(0xFF00FF00);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final gridLinePaint = Paint()
      ..color = const Color(0xFFCCCCCC)
      ..strokeWidth = 0.5;

    final int visibleCols =
        (size.width / cellSize).ceil().clamp(0, gridModel.width);
    final int visibleRows =
        (size.height / cellSize).ceil().clamp(0, gridModel.height);

    final bool drawGridLines = zoomLevel >= 0.3;

    for (int row = 0; row < visibleRows; row++) {
      for (int col = 0; col < visibleCols; col++) {
        final color = gridModel.getCell(col, row);
        final rect = Rect.fromLTWH(
          col * cellSize,
          row * cellSize,
          cellSize,
          cellSize,
        );

        if (color != null) {
          paint.color = color;
          if (mode == AppMode.knitting && row > currentKnittingRow) {
            paint.color = color.withAlpha(50);
          }
          canvas.drawRect(rect, paint);
        }

        if (drawGridLines) {
          canvas.drawLine(
            Offset(rect.left, rect.top),
            Offset(rect.right, rect.top),
            gridLinePaint,
          );
          canvas.drawLine(
            Offset(rect.left, rect.top),
            Offset(rect.left, rect.bottom),
            gridLinePaint,
          );
        }
      }
    }

    if (drawGridLines) {
      final totalWidth = visibleCols * cellSize;
      final totalHeight = visibleRows * cellSize;
      canvas.drawLine(Offset(totalWidth, 0), Offset(totalWidth, totalHeight),
          gridLinePaint);
      canvas.drawLine(Offset(0, totalHeight), Offset(totalWidth, totalHeight),
          gridLinePaint);
    }

    if (mode == AppMode.knitting) {
      final borderPaint = Paint()
        ..color = Colors.blue
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke;
      final rowRect = Rect.fromLTWH(
        0,
        currentKnittingRow * cellSize,
        gridModel.width * cellSize,
        cellSize,
      );
      canvas.drawRect(rowRect, borderPaint);

      final segments = gridModel.getRowSegments(currentKnittingRow);
      int colOffset = 0;
      for (final (color, count) in segments) {
        final segmentWidth = count * cellSize;
        final centerX = colOffset * cellSize + segmentWidth / 2;
        final centerY = currentKnittingRow * cellSize + cellSize / 2;

        final textColor = _contrastColor(color);
        final textPainter = TextPainter(
          text: TextSpan(
            text: '$count',
            style: TextStyle(
              color: textColor,
              fontSize: cellSize * 0.75,
              fontWeight: FontWeight.bold,
            ),
          ),
          textDirection: TextDirection.ltr,
        );
        textPainter.layout();
        textPainter.paint(
          canvas,
          Offset(
            centerX - textPainter.width / 2,
            centerY - textPainter.height / 2,
          ),
        );

        colOffset += count;
      }
    }

    if (textPreview != null) {
      final previewPaint = Paint()..color = textPreviewColor.withAlpha(140);
      final borderPaint = Paint()
        ..color = textPreviewColor.withAlpha(60)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5;
      for (int r = 0; r < textPreview!.length; r++) {
        for (int c = 0; c < textPreview![r].length; c++) {
          final cellRect = Rect.fromLTWH(
            (textPreviewCol + c) * cellSize,
            (textPreviewRow + r) * cellSize,
            cellSize,
            cellSize,
          );
          if (textPreview![r][c]) {
            canvas.drawRect(cellRect, previewPaint);
          } else {
            canvas.drawRect(cellRect, borderPaint);
          }
        }
      }
    }

    if (hoveredCol >= 0 && hoveredRow >= 0) {
      final hoverPaint = Paint()
        ..color = Colors.blue.withAlpha(40)
        ..style = PaintingStyle.fill;
      final hoverRect = Rect.fromLTWH(
        hoveredCol * cellSize,
        hoveredRow * cellSize,
        cellSize,
        cellSize,
      );
      canvas.drawRect(hoverRect, hoverPaint);

      final hoverBorderPaint = Paint()
        ..color = Colors.blue.withAlpha(120)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;
      canvas.drawRect(hoverRect, hoverBorderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _GridCanvasPainter oldDelegate) {
    return oldDelegate.hoveredCol != hoveredCol ||
        oldDelegate.hoveredRow != hoveredRow ||
        oldDelegate.currentKnittingRow != currentKnittingRow ||
        oldDelegate.mode != mode ||
        oldDelegate.textPreview != textPreview ||
        oldDelegate.textPreviewCol != textPreviewCol ||
        oldDelegate.textPreviewRow != textPreviewRow ||
        oldDelegate.textPreviewColor != textPreviewColor ||
        oldDelegate.zoomLevel != zoomLevel ||
        oldDelegate.gridModel != gridModel ||
        true; // grid cell data may have changed
  }
}

class GridWidget extends StatefulWidget {
  final AppState appState;
  final void Function(int col, int row)? onCellTap;
  final void Function(int col, int row)? onCellDrag;
  final void Function(int col, int row)? onCellHover;

  const GridWidget({
    super.key,
    required this.appState,
    this.onCellTap,
    this.onCellDrag,
    this.onCellHover,
  });

  @override
  State<GridWidget> createState() => _GridWidgetState();
}

class _GridWidgetState extends State<GridWidget> {
  Matrix4 _transform = Matrix4.identity();
  static const double _cellSize = 14.0;
  double _zoomLevel = 1.0;

  // Mouse panning state (middle button)
  bool _isMousePanning = false;
  Offset? _lastMousePanPosition;

  // Touch gesture state
  int _activePointers = 0;
  bool _isTouchPanZoom = false;
  Offset? _lastTouchFocalPoint;
  double? _lastTouchScale;

  (int, int)? _localToCell(Offset localPosition) {
    final inverted = Matrix4.inverted(_transform);
    final scenePoint = MatrixUtils.transformPoint(inverted, localPosition);

    final col = (scenePoint.dx / _cellSize).floor();
    final row = (scenePoint.dy / _cellSize).floor();

    if (col < 0 ||
        col >= widget.appState.gridModel.width ||
        row < 0 ||
        row >= widget.appState.gridModel.height) {
      return null;
    }
    return (col, row);
  }

  void _handlePointerDown(PointerDownEvent event) {
    _activePointers++;

    if (event.kind == PointerDeviceKind.mouse) {
      if (event.buttons == kMiddleMouseButton) {
        _isMousePanning = true;
        _lastMousePanPosition = event.localPosition;
        return;
      }
      if (widget.appState.mode == AppMode.knitting) return;
      if (event.buttons == kPrimaryButton) {
        final cell = _localToCell(event.localPosition);
        if (cell != null) {
          widget.onCellTap?.call(cell.$1, cell.$2);
        }
      }
    } else if (event.kind == PointerDeviceKind.touch) {
      if (_activePointers == 1 &&
          widget.appState.mode == AppMode.design &&
          !_isTouchPanZoom) {
        final cell = _localToCell(event.localPosition);
        if (cell != null) {
          widget.onCellTap?.call(cell.$1, cell.$2);
        }
      }
      if (_activePointers >= 2) {
        _isTouchPanZoom = true;
      }
    }
  }

  void _handlePointerMove(PointerMoveEvent event) {
    final cell = _localToCell(event.localPosition);
    if (cell != null) {
      widget.appState.setHoveredCell(cell.$1, cell.$2);
      widget.onCellHover?.call(cell.$1, cell.$2);
    } else {
      widget.appState.setHoveredCell(-1, -1);
    }

    // Mouse middle-button panning
    if (_isMousePanning && _lastMousePanPosition != null) {
      final delta = event.localPosition - _lastMousePanPosition!;
      _lastMousePanPosition = event.localPosition;
      setState(() {
        _transform = Matrix4.translationValues(delta.dx, delta.dy, 0) *
            _transform;
      });
      return;
    }

    // Touch: single finger drag-to-paint (only if not in pan/zoom mode)
    if (event.kind == PointerDeviceKind.touch &&
        _activePointers == 1 &&
        !_isTouchPanZoom &&
        widget.appState.mode == AppMode.design &&
        widget.appState.activeTool != DesignTool.text) {
      if (cell != null) {
        widget.onCellDrag?.call(cell.$1, cell.$2);
      }
      return;
    }

    // Mouse: primary button drag-to-paint
    if (event.kind == PointerDeviceKind.mouse &&
        event.buttons == kPrimaryButton &&
        widget.appState.mode == AppMode.design &&
        widget.appState.activeTool != DesignTool.text) {
      if (cell != null) {
        widget.onCellDrag?.call(cell.$1, cell.$2);
      }
    }
  }

  void _handlePointerUp(PointerUpEvent event) {
    _activePointers = (_activePointers - 1).clamp(0, 99);
    if (event.kind == PointerDeviceKind.mouse) {
      _isMousePanning = false;
      _lastMousePanPosition = null;
    }
    if (_activePointers == 0) {
      _isTouchPanZoom = false;
      _lastTouchFocalPoint = null;
      _lastTouchScale = null;
    }
  }

  void _handlePointerCancel(PointerCancelEvent event) {
    _activePointers = (_activePointers - 1).clamp(0, 99);
    if (_activePointers == 0) {
      _isMousePanning = false;
      _lastMousePanPosition = null;
      _isTouchPanZoom = false;
      _lastTouchFocalPoint = null;
      _lastTouchScale = null;
    }
  }

  void _handlePointerHover(PointerHoverEvent event) {
    final cell = _localToCell(event.localPosition);
    if (cell != null) {
      widget.appState.setHoveredCell(cell.$1, cell.$2);
      widget.onCellHover?.call(cell.$1, cell.$2);
    } else {
      widget.appState.setHoveredCell(-1, -1);
    }
  }

  void _applyZoom(double scale, Offset focalPoint) {
    setState(() {
      _zoomLevel *= scale;
      _transform = Matrix4.translationValues(
              focalPoint.dx, focalPoint.dy, 0) *
          Matrix4.diagonal3Values(scale, scale, 1) *
          Matrix4.translationValues(
              -focalPoint.dx, -focalPoint.dy, 0) *
          _transform;
    });
  }

  void _setZoomLevel(double targetZoom) {
    final scale = targetZoom / _zoomLevel;
    setState(() {
      _zoomLevel = targetZoom;
      _transform = Matrix4.diagonal3Values(scale, scale, 1) * _transform;
    });
  }

  void _fitToView(Size viewSize) {
    final gridWidth = widget.appState.gridModel.width * _cellSize;
    final gridHeight = widget.appState.gridModel.height * _cellSize;
    final scaleX = viewSize.width / gridWidth;
    final scaleY = viewSize.height / gridHeight;
    final fitScale = scaleX < scaleY ? scaleX : scaleY;
    setState(() {
      _zoomLevel = fitScale;
      _transform = Matrix4.diagonal3Values(fitScale, fitScale, 1);
    });
  }

  void _handlePointerSignal(PointerSignalEvent event) {
    if (event is PointerScrollEvent) {
      final scale = event.scrollDelta.dy > 0 ? 0.9 : 1.1;
      _applyZoom(scale, event.localPosition);
    }
  }

  // Scale gesture handlers for touch pinch-zoom and two-finger pan
  void _onScaleStart(ScaleStartDetails details) {
    _lastTouchFocalPoint = details.localFocalPoint;
    _lastTouchScale = 1.0;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    if (details.pointerCount < 2) return;

    setState(() {
      // Pan
      if (_lastTouchFocalPoint != null) {
        final delta = details.localFocalPoint - _lastTouchFocalPoint!;
        _transform = Matrix4.translationValues(delta.dx, delta.dy, 0) *
            _transform;
      }

      // Zoom
      if (_lastTouchScale != null && details.scale != _lastTouchScale) {
        final scaleChange = details.scale / _lastTouchScale!;
        _zoomLevel *= scaleChange;
        _transform = Matrix4.translationValues(
                details.localFocalPoint.dx, details.localFocalPoint.dy, 0) *
            Matrix4.diagonal3Values(scaleChange, scaleChange, 1) *
            Matrix4.translationValues(
                -details.localFocalPoint.dx, -details.localFocalPoint.dy, 0) *
            _transform;
      }

      _lastTouchFocalPoint = details.localFocalPoint;
      _lastTouchScale = details.scale;
    });
  }

  void _onScaleEnd(ScaleEndDetails details) {
    _lastTouchFocalPoint = null;
    _lastTouchScale = null;
  }

  @override
  Widget build(BuildContext context) {
    final gridWidth = widget.appState.gridModel.width * _cellSize;
    final gridHeight = widget.appState.gridModel.height * _cellSize;
    final zoomPercent = (_zoomLevel * 100).round();

    return LayoutBuilder(
      builder: (context, constraints) {
        final viewSize = Size(constraints.maxWidth, constraints.maxHeight);
        return Stack(
          children: [
            GestureDetector(
              onScaleStart: _onScaleStart,
              onScaleUpdate: _onScaleUpdate,
              onScaleEnd: _onScaleEnd,
              child: Listener(
                onPointerDown: _handlePointerDown,
                onPointerMove: _handlePointerMove,
                onPointerUp: _handlePointerUp,
                onPointerCancel: _handlePointerCancel,
                onPointerHover: _handlePointerHover,
                onPointerSignal: _handlePointerSignal,
                child: ClipRect(
                  child: ListenableBuilder(
                    listenable: widget.appState,
                    builder: (context, _) {
                      return Transform(
                        transform: _transform,
                        child: CustomPaint(
                          size: Size(gridWidth, gridHeight),
                          painter: _GridCanvasPainter(
                            gridModel: widget.appState.gridModel,
                            cellSize: _cellSize,
                            mode: widget.appState.mode,
                            currentKnittingRow:
                                widget.appState.currentKnittingRow,
                            hoveredCol: widget.appState.hoveredCol,
                            hoveredRow: widget.appState.hoveredRow,
                            textPreview: widget.appState.textPreview,
                            textPreviewCol: widget.appState.textPreviewCol,
                            textPreviewRow: widget.appState.textPreviewRow,
                            textPreviewColor: widget.appState.selectedColor,
                            zoomLevel: _zoomLevel,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            Positioned(
              right: 8,
              bottom: 8,
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .surfaceContainerHigh
                      .withAlpha(230),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade400, width: 0.5),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _zoomButton(Icons.remove, () {
                      _applyZoom(
                          0.8,
                          Offset(
                              viewSize.width / 2, viewSize.height / 2));
                    }),
                    SizedBox(
                      width: 48,
                      child: Text(
                        '$zoomPercent%',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                    _zoomButton(Icons.add, () {
                      _applyZoom(
                          1.25,
                          Offset(
                              viewSize.width / 2, viewSize.height / 2));
                    }),
                    const SizedBox(width: 4),
                    _zoomButton(
                        Icons.fit_screen, () => _fitToView(viewSize)),
                    _zoomButton(
                        Icons.center_focus_strong, () => _setZoomLevel(1.0)),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _zoomButton(IconData icon, VoidCallback onPressed) {
    return SizedBox(
      width: 28,
      height: 28,
      child: IconButton(
        icon: Icon(icon, size: 15),
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        splashRadius: 14,
        tooltip: icon == Icons.fit_screen
            ? 'Fit'
            : icon == Icons.center_focus_strong
                ? '100%'
                : null,
      ),
    );
  }
}
