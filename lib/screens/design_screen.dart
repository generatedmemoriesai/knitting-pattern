import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/app_state.dart';
import '../utils/pixel_font.dart';
import '../widgets/design_toolbar.dart';
import '../widgets/grid_painter.dart';
import '../widgets/palette_panel.dart';

class DesignScreen extends StatefulWidget {
  final AppState appState;

  const DesignScreen({super.key, required this.appState});

  @override
  State<DesignScreen> createState() => _DesignScreenState();
}

class _DesignScreenState extends State<DesignScreen> {
  final FocusNode _focusNode = FocusNode();

  AppState get appState => widget.appState;

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _handleCellTap(BuildContext context, int col, int row) {
    if (appState.hasTextPreview) {
      appState.commitTextPreview();
      return;
    }
    if (appState.activeTool == DesignTool.text) {
      _showTextDialog(context, col, row);
    } else {
      appState.paintCell(col, row);
    }
  }

  void _handleCellDrag(int col, int row) {
    if (appState.hasTextPreview) {
      appState.moveTextPreview(col, row);
      return;
    }
    appState.paintCell(col, row);
  }

  void _handleCellHover(int col, int row) {
    if (appState.hasTextPreview) {
      appState.moveTextPreview(col, row);
    }
  }

  void _showTextDialog(BuildContext context, int col, int row) {
    final controller = TextEditingController();
    int textHeight = 7;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            void beginPreview() {
              if (controller.text.isNotEmpty) {
                final bitmap =
                    textToBitmap(controller.text, targetHeight: textHeight);
                appState.startTextPreview(bitmap, col, row);
              }
              Navigator.pop(ctx);
            }

            return AlertDialog(
              title: const Text('Enter Text'),
              content: SizedBox(
                width: 300,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: controller,
                      autofocus: true,
                      decoration: const InputDecoration(
                        hintText: 'Type text to stamp...',
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => beginPreview(),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Text('Height: '),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Slider(
                            value: textHeight.toDouble(),
                            min: 5,
                            max: 50,
                            divisions: 45,
                            onChanged: (v) {
                              setDialogState(() => textHeight = v.round());
                            },
                          ),
                        ),
                        SizedBox(
                          width: 56,
                          child: Text(
                            '$textHeight cells',
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'After placing, drag to position. Tap to confirm.',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: beginPreview,
                  child: const Text('Place'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape &&
        appState.hasTextPreview) {
      appState.cancelTextPreview();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final isNarrow = MediaQuery.of(context).size.width < 600;

    return Focus(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _focusNode.requestFocus(),
        child: ListenableBuilder(
          listenable: appState,
          builder: (context, _) {
            return Column(
              children: [
                Container(
                  height: 42,
                  color:
                      Theme.of(context).colorScheme.surfaceContainerHigh,
                  child: DesignToolbar(
                      appState: appState, compact: isNarrow),
                ),
                if (appState.hasTextPreview)
                  _buildTextPreviewBanner(isNarrow),
                Expanded(
                  child: isNarrow
                      ? Column(
                          children: [
                            Expanded(
                              child: GridWidget(
                                appState: appState,
                                onCellTap: (col, row) =>
                                    _handleCellTap(context, col, row),
                                onCellDrag: _handleCellDrag,
                                onCellHover: _handleCellHover,
                              ),
                            ),
                            PalettePanel(
                                appState: appState, compact: true),
                          ],
                        )
                      : Row(
                          children: [
                            PalettePanel(appState: appState),
                            Expanded(
                              child: GridWidget(
                                appState: appState,
                                onCellTap: (col, row) =>
                                    _handleCellTap(context, col, row),
                                onCellDrag: _handleCellDrag,
                                onCellHover: _handleCellHover,
                              ),
                            ),
                          ],
                        ),
                ),
                Container(
                  height: 24,
                  color:
                      Theme.of(context).colorScheme.surfaceContainerHigh,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${(appState.hoveredCol >= 0 && appState.hoveredRow >= 0) ? 'Col: ${appState.hoveredCol + 1}  Row: ${appState.hoveredRow + 1}' : ''}    Grid: ${appState.gridModel.width} x ${appState.gridModel.height}',
                    style: const TextStyle(
                        fontSize: 11, fontFamily: 'monospace'),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildTextPreviewBanner(bool isNarrow) {
    return Container(
      height: 32,
      color: Colors.amber.shade100,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              isNarrow
                  ? 'Drag to position. Tap to place.'
                  : 'Move to position text. Click to place. Press Esc to cancel.',
              style: const TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ),
          TextButton.icon(
            onPressed: () => appState.cancelTextPreview(),
            icon: const Icon(Icons.close, size: 16),
            label: const Text('Cancel', style: TextStyle(fontSize: 12)),
            style: TextButton.styleFrom(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ),
    );
  }
}
