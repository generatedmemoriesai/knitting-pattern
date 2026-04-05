import 'package:flutter/material.dart';
import 'models/app_state.dart';
import 'screens/design_screen.dart';
import 'screens/knitting_screen.dart';
import 'utils/file_io.dart';

void main() {
  runApp(const KnittingPatternApp());
}

class KnittingPatternApp extends StatelessWidget {
  const KnittingPatternApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Knitting Pattern',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late final AppState _appState;

  @override
  void initState() {
    super.initState();
    _appState = AppState(gridWidth: 500, gridHeight: 500);
  }

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  void _showScaleDialog() {
    final factorController = TextEditingController(text: '2,0');
    final percentController = TextEditingController(text: '200');
    bool updatingFromFactor = false;
    bool updatingFromPercent = false;

    double? parseFactor(String text) {
      final normalized = text.replaceAll(',', '.');
      return double.tryParse(normalized);
    }

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            final factor = parseFactor(factorController.text);
            final curW = _appState.gridModel.width;
            final curH = _appState.gridModel.height;
            final newW = factor != null ? (curW * factor).round() : '?';
            final newH = factor != null ? (curH * factor).round() : '?';
            final isValid = factor != null && factor > 0;

            return AlertDialog(
              title: const Text('Scale Pattern'),
              content: SizedBox(
                width: 300,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: factorController,
                            decoration: const InputDecoration(
                              labelText: 'Factor (e.g. 0,5 or 2,0)',
                              border: OutlineInputBorder(),
                            ),
                            onChanged: (v) {
                              if (updatingFromPercent) return;
                              updatingFromFactor = true;
                              final f = parseFactor(v);
                              if (f != null) {
                                percentController.text =
                                    (f * 100).round().toString();
                              }
                              setDialogState(() {});
                              updatingFromFactor = false;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: percentController,
                            decoration: const InputDecoration(
                              labelText: 'Percent (%)',
                              border: OutlineInputBorder(),
                              suffixText: '%',
                            ),
                            onChanged: (v) {
                              if (updatingFromFactor) return;
                              updatingFromPercent = true;
                              final p =
                                  double.tryParse(v.replaceAll(',', '.'));
                              if (p != null) {
                                final f = p / 100;
                                factorController.text = f
                                    .toStringAsFixed(2)
                                    .replaceAll('.', ',');
                              }
                              setDialogState(() {});
                              updatingFromPercent = false;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '${curW} x $curH  ->  $newW x $newH',
                      style: TextStyle(
                        fontSize: 13,
                        color: isValid ? Colors.grey : Colors.red,
                      ),
                    ),
                    if (factor != null && factor < 1)
                      const Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Text(
                          'Shrink: some detail may be lost',
                          style:
                              TextStyle(fontSize: 11, color: Colors.orange),
                        ),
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
                  onPressed: isValid
                      ? () {
                          _appState.scalePattern(factor!);
                          Navigator.pop(ctx);
                        }
                      : null,
                  child: const Text('Scale'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showResizeDialog() {
    final widthController =
        TextEditingController(text: _appState.gridModel.width.toString());
    final heightController =
        TextEditingController(text: _appState.gridModel.height.toString());

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Resize Grid'),
          content: SizedBox(
            width: 260,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: widthController,
                  decoration: const InputDecoration(
                    labelText: 'Width (columns)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: heightController,
                  decoration: const InputDecoration(
                    labelText: 'Height (rows)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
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
              onPressed: () {
                final w = int.tryParse(widthController.text);
                final h = int.tryParse(heightController.text);
                if (w != null && h != null && w > 0 && h > 0) {
                  _appState.resizeGrid(w, h);
                }
                Navigator.pop(ctx);
              },
              child: const Text('Resize'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isNarrow = MediaQuery.of(context).size.width < 600;

    return ListenableBuilder(
      listenable: _appState,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Knitting Pattern'),
            titleTextStyle: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            toolbarHeight: 38,
            actions: [
              SegmentedButton<AppMode>(
                segments: [
                  ButtonSegment(
                    value: AppMode.design,
                    label: isNarrow
                        ? null
                        : const Text('Design',
                            style: TextStyle(fontSize: 12)),
                    icon: const Icon(Icons.design_services, size: 16),
                  ),
                  ButtonSegment(
                    value: AppMode.knitting,
                    label: isNarrow
                        ? null
                        : const Text('Knitting',
                            style: TextStyle(fontSize: 12)),
                    icon: const Icon(Icons.grid_on, size: 16),
                  ),
                ],
                selected: {_appState.mode},
                onSelectionChanged: (modes) {
                  _appState.mode = modes.first;
                },
                style: const ButtonStyle(
                  visualDensity: VisualDensity.compact,
                  textStyle: WidgetStatePropertyAll(
                    TextStyle(fontSize: 12),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (isNarrow)
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, size: 20),
                  tooltip: 'More',
                  onSelected: (value) {
                    switch (value) {
                      case 'open':
                        openProject(_appState);
                      case 'save':
                        saveProject(_appState);
                      case 'save_as':
                        saveProjectAs(_appState);
                      case 'scale':
                        _showScaleDialog();
                      case 'resize':
                        _showResizeDialog();
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                        value: 'open', child: Text('Open (.kni)')),
                    PopupMenuItem(value: 'save', child: Text('Save')),
                    PopupMenuItem(
                        value: 'save_as', child: Text('Save As...')),
                    PopupMenuDivider(),
                    PopupMenuItem(
                        value: 'scale', child: Text('Scale Pattern')),
                    PopupMenuItem(
                        value: 'resize', child: Text('Resize Grid')),
                  ],
                )
              else ...[
                IconButton(
                  icon: const Icon(Icons.folder_open, size: 18),
                  tooltip: 'Open (.kni)',
                  onPressed: () => openProject(_appState),
                ),
                IconButton(
                  icon: const Icon(Icons.save, size: 18),
                  tooltip: 'Save',
                  onPressed: () => saveProject(_appState),
                ),
                IconButton(
                  icon: const Icon(Icons.save_as, size: 18),
                  tooltip: 'Save As...',
                  onPressed: () => saveProjectAs(_appState),
                ),
                IconButton(
                  icon: const Icon(Icons.aspect_ratio, size: 18),
                  tooltip: 'Scale Pattern',
                  onPressed: _showScaleDialog,
                ),
                IconButton(
                  icon: const Icon(Icons.grid_3x3, size: 18),
                  tooltip: 'Resize Grid',
                  onPressed: _showResizeDialog,
                ),
              ],
              const SizedBox(width: 8),
            ],
          ),
          body: _appState.mode == AppMode.design
              ? DesignScreen(appState: _appState)
              : KnittingScreen(appState: _appState),
        );
      },
    );
  }
}
