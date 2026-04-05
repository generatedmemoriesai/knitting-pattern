import 'package:flutter/material.dart';
import '../models/app_state.dart';
import '../widgets/grid_painter.dart';
import '../widgets/knitting_row_info.dart';

class KnittingScreen extends StatelessWidget {
  final AppState appState;

  const KnittingScreen({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        KnittingRowInfo(appState: appState),
        const Divider(height: 1),
        Expanded(
          child: GridWidget(appState: appState),
        ),
        // Status bar
        ListenableBuilder(
          listenable: appState,
          builder: (context, _) {
            final col = appState.hoveredCol;
            final row = appState.hoveredRow;
            final coordText =
                (col >= 0 && row >= 0) ? 'Col: ${col + 1}  Row: ${row + 1}' : '';
            return Container(
              height: 24,
              color: Theme.of(context).colorScheme.surfaceContainerHigh,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.centerLeft,
              child: Text(
                coordText,
                style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
              ),
            );
          },
        ),
      ],
    );
  }
}
