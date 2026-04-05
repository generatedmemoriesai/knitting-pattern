import 'dart:convert';
import 'dart:io';
import 'package:file_selector/file_selector.dart';
import '../models/app_state.dart';

const _kniTypeGroup = XTypeGroup(
  label: 'Knitting Pattern',
  extensions: ['kni'],
);

String? currentFilePath;

Future<void> saveProject(AppState appState) async {
  if (currentFilePath != null) {
    final json = appState.toJson();
    final content = jsonEncode(json);
    final file = File(currentFilePath!);
    await file.writeAsString(content);
    return;
  }
  await saveProjectAs(appState);
}

Future<void> saveProjectAs(AppState appState) async {
  final json = appState.toJson();
  final content = jsonEncode(json);

  final location = await getSaveLocation(
    suggestedName: 'pattern',
    acceptedTypeGroups: [_kniTypeGroup],
  );
  if (location == null) return;

  currentFilePath = location.path;
  final file = File(location.path);
  await file.writeAsString(content);
}

Future<void> openProject(AppState appState) async {
  final file = await openFile(acceptedTypeGroups: [_kniTypeGroup]);
  if (file == null) return;

  currentFilePath = file.path;
  final content = await file.readAsString();
  final json = jsonDecode(content) as Map<String, dynamic>;
  appState.loadFromJson(json);
}
