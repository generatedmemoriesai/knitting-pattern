import 'package:flutter/material.dart';
import '../models/app_state.dart';

class DesignToolbar extends StatelessWidget {
  final AppState appState;
  final bool compact;

  const DesignToolbar({
    super.key,
    required this.appState,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        if (compact) return _buildCompact(context);
        return _buildFull(context);
      },
    );
  }

  Widget _buildFull(BuildContext context) {
    return Row(
      children: [
        const SizedBox(width: 8),
        _toolButton(
          icon: Icons.brush,
          label: 'Paint',
          isActive: appState.activeTool == DesignTool.paint,
          onPressed: () => appState.activeTool = DesignTool.paint,
        ),
        _toolButton(
          icon: Icons.auto_fix_high,
          label: 'Eraser',
          isActive: appState.activeTool == DesignTool.eraser,
          onPressed: () => appState.activeTool = DesignTool.eraser,
        ),
        _toolButton(
          icon: Icons.text_fields,
          label: 'Text',
          isActive: appState.activeTool == DesignTool.text,
          onPressed: () => appState.activeTool = DesignTool.text,
        ),
        const SizedBox(width: 16),
        const VerticalDivider(width: 1),
        const SizedBox(width: 12),
        const Text('Size:', style: TextStyle(fontSize: 12)),
        const SizedBox(width: 4),
        SizedBox(
          width: 32,
          height: 28,
          child: Center(
            child: Text(
              '${appState.brushSize}',
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        SizedBox(
          width: 120,
          child: Slider(
            value: appState.brushSize.toDouble(),
            min: 1,
            max: 20,
            divisions: 19,
            onChanged: (v) => appState.brushSize = v.round(),
          ),
        ),
        const SizedBox(width: 12),
        const VerticalDivider(width: 1),
        const SizedBox(width: 12),
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: appState.selectedColor,
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildCompact(BuildContext context) {
    return Row(
      children: [
        const SizedBox(width: 4),
        _compactToolButton(
          icon: Icons.brush,
          isActive: appState.activeTool == DesignTool.paint,
          onPressed: () => appState.activeTool = DesignTool.paint,
          tooltip: 'Paint',
        ),
        _compactToolButton(
          icon: Icons.auto_fix_high,
          isActive: appState.activeTool == DesignTool.eraser,
          onPressed: () => appState.activeTool = DesignTool.eraser,
          tooltip: 'Eraser',
        ),
        _compactToolButton(
          icon: Icons.text_fields,
          isActive: appState.activeTool == DesignTool.text,
          onPressed: () => appState.activeTool = DesignTool.text,
          tooltip: 'Text',
        ),
        const SizedBox(width: 4),
        Container(width: 1, height: 24, color: Colors.grey.shade400),
        const SizedBox(width: 4),
        SizedBox(
          width: 24,
          child: Text(
            '${appState.brushSize}',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: Slider(
            value: appState.brushSize.toDouble(),
            min: 1,
            max: 20,
            divisions: 19,
            onChanged: (v) => appState.brushSize = v.round(),
          ),
        ),
        const SizedBox(width: 4),
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: appState.selectedColor,
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  Widget _compactToolButton({
    required IconData icon,
    required bool isActive,
    required VoidCallback onPressed,
    required String tooltip,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: isActive ? Colors.blue.shade100 : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: onPressed,
          child: SizedBox(
            width: 36,
            height: 32,
            child: Icon(icon,
                size: 18, color: isActive ? Colors.blue.shade800 : null),
          ),
        ),
      ),
    );
  }

  Widget _toolButton({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Tooltip(
        message: label,
        child: Material(
          color: isActive ? Colors.blue.shade100 : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          child: InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: onPressed,
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon,
                      size: 18,
                      color: isActive ? Colors.blue.shade800 : null),
                  const SizedBox(width: 4),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          isActive ? FontWeight.bold : FontWeight.normal,
                      color: isActive ? Colors.blue.shade800 : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
