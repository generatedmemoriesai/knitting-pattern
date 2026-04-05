import 'dart:convert';
import 'dart:js_interop';
import 'package:file_selector/file_selector.dart';
import 'package:web/web.dart' as web;
import '../models/app_state.dart';

const _kniTypeGroup = XTypeGroup(
  label: 'Knitting Pattern',
  extensions: ['kni'],
);

String? currentFilePath;

void _downloadString(String content, String filename) {
  final blob = web.Blob(
    [content.toJS].toJS,
    web.BlobPropertyBag(type: 'application/json'),
  );
  final url = web.URL.createObjectURL(blob);
  final anchor = web.document.createElement('a') as web.HTMLAnchorElement;
  anchor.href = url;
  anchor.download = filename;
  anchor.click();
  web.URL.revokeObjectURL(url);
}

Future<void> saveProject(AppState appState) async {
  await saveProjectAs(appState);
}

Future<void> saveProjectAs(AppState appState) async {
  final json = appState.toJson();
  final content = jsonEncode(json);
  final name = currentFilePath ?? 'pattern';
  final filename = name.endsWith('.kni') ? name : '$name.kni';
  _downloadString(content, filename);
}

Future<void> openProject(AppState appState) async {
  final file = await openFile(acceptedTypeGroups: [_kniTypeGroup]);
  if (file == null) return;

  currentFilePath = file.name;
  final content = await file.readAsString();
  final json = jsonDecode(content) as Map<String, dynamic>;
  appState.loadFromJson(json);
}
