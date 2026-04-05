import 'package:flutter/material.dart';
import '../models/app_state.dart';

class KnittingRowInfo extends StatelessWidget {
  final AppState appState;

  const KnittingRowInfo({super.key, required this.appState});

  String _colorName(Color? color) {
    if (color == null) return 'empty';
    if (color == Colors.black) return 'black';
    if (color == Colors.white) return 'white';
    if (color == Colors.red) return 'red';
    if (color == Colors.blue) return 'blue';
    if (color == Colors.green) return 'green';
    if (color == Colors.yellow) return 'yellow';
    if (color == Colors.orange) return 'orange';
    if (color == Colors.purple) return 'purple';
    if (color == Colors.brown) return 'brown';
    if (color == Colors.grey) return 'grey';
    return '#${color.value.toRadixString(16).substring(2).toUpperCase()}';
  }

  @override
  Widget build(BuildContext context) {
    final isNarrow = MediaQuery.of(context).size.width < 600;

    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final row = appState.currentKnittingRow;
        final segments = appState.gridModel.getRowSegments(row);
        final totalRows = appState.gridModel.height;

        return Container(
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
          padding: EdgeInsets.symmetric(
              horizontal: isNarrow ? 8 : 16, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  if (isNarrow) ...[
                    IconButton(
                      onPressed: row > 0
                          ? appState.previousKnittingRow
                          : null,
                      icon: const Icon(Icons.arrow_upward, size: 20),
                      tooltip: 'Previous',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                          minWidth: 36, minHeight: 36),
                    ),
                  ] else
                    FilledButton.tonalIcon(
                      onPressed: row > 0
                          ? appState.previousKnittingRow
                          : null,
                      icon: const Icon(Icons.arrow_upward, size: 16),
                      label: const Text('Previous'),
                    ),
                  SizedBox(width: isNarrow ? 8 : 12),
                  Text(
                    'Row ${row + 1} / $totalRows',
                    style: TextStyle(
                      fontSize: isNarrow ? 14 : 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: isNarrow ? 8 : 12),
                  if (isNarrow)
                    IconButton(
                      onPressed: row < totalRows - 1
                          ? appState.nextKnittingRow
                          : null,
                      icon: const Icon(Icons.arrow_downward, size: 20),
                      tooltip: 'Next',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                          minWidth: 36, minHeight: 36),
                    )
                  else
                    FilledButton.tonalIcon(
                      onPressed: row < totalRows - 1
                          ? appState.nextKnittingRow
                          : null,
                      icon: const Icon(Icons.arrow_downward, size: 16),
                      label: const Text('Next'),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (int i = 0; i < segments.length; i++) ...[
                      if (i > 0)
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 4),
                          child: Text('|',
                              style: TextStyle(color: Colors.grey)),
                        ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: segments[i].$1 ?? Colors.white,
                          border: Border.all(color: Colors.grey.shade400),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '${segments[i].$2}x ${_colorName(segments[i].$1)}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _textColorFor(segments[i].$1),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Color _textColorFor(Color? bg) {
    if (bg == null) return Colors.black;
    final luminance = bg.computeLuminance();
    return luminance > 0.5 ? Colors.black : Colors.white;
  }
}
