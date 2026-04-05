import 'package:flutter/material.dart';
import '../models/app_state.dart';

class PalettePanel extends StatelessWidget {
  final AppState appState;
  final bool compact;

  const PalettePanel({
    super.key,
    required this.appState,
    this.compact = false,
  });

  void _showColorPicker(BuildContext context) {
    double hue = 0;
    double saturation = 1;
    double value = 1;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            final color =
                HSVColor.fromAHSV(1.0, hue, saturation, value).toColor();
            return AlertDialog(
              title: const Text('Add Yarn Color'),
              content: SizedBox(
                width: 300,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: color,
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _sliderRow('Hue', hue, 0, 360, (v) {
                      setDialogState(() => hue = v);
                    }),
                    _sliderRow('Saturation', saturation, 0, 1, (v) {
                      setDialogState(() => saturation = v);
                    }),
                    _sliderRow('Brightness', value, 0, 1, (v) {
                      setDialogState(() => value = v);
                    }),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    appState.addPaletteColor(color);
                    appState.selectedColor = color;
                    Navigator.pop(ctx);
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _sliderRow(String label, double val, double min, double max,
      ValueChanged<double> onChanged) {
    return Row(
      children: [
        SizedBox(width: 80, child: Text(label)),
        Expanded(
          child: Slider(value: val, min: min, max: max, onChanged: onChanged),
        ),
      ],
    );
  }

  void _showColorContextMenu(BuildContext context, Color color) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove color?'),
        content: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color,
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 12),
            const Text('Remove this yarn color from the palette?'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              appState.removePaletteColor(color);
              Navigator.pop(ctx);
            },
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (compact) return _buildCompact(context);
    return _buildFull(context);
  }

  Widget _buildFull(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        return Container(
          width: 60,
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          child: Column(
            children: [
              const SizedBox(height: 8),
              const Text('Yarn',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  children: [
                    for (final color in appState.palette)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: GestureDetector(
                          onTap: () => appState.selectedColor = color,
                          onLongPress: () =>
                              _showColorContextMenu(context, color),
                          onSecondaryTap: () =>
                              _showColorContextMenu(context, color),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: color,
                              border: Border.all(
                                color: appState.selectedColor == color
                                    ? Colors.blue
                                    : Colors.grey.shade400,
                                width:
                                    appState.selectedColor == color ? 3 : 1,
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: GestureDetector(
                        onTap: () => _showColorPicker(context),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade400),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(Icons.add, size: 20),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCompact(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        return Container(
          height: 52,
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          child: Row(
            children: [
              const SizedBox(width: 8),
              const RotatedBox(
                quarterTurns: 0,
                child: Text('Yarn',
                    style:
                        TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  children: [
                    for (final color in appState.palette)
                      Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: GestureDetector(
                          onTap: () => appState.selectedColor = color,
                          onLongPress: () =>
                              _showColorContextMenu(context, color),
                          onSecondaryTap: () =>
                              _showColorContextMenu(context, color),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: color,
                              border: Border.all(
                                color: appState.selectedColor == color
                                    ? Colors.blue
                                    : Colors.grey.shade400,
                                width:
                                    appState.selectedColor == color ? 3 : 1,
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: GestureDetector(
                        onTap: () => _showColorPicker(context),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade400),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(Icons.add, size: 18),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
