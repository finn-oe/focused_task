import 'dart:ui' show Rect;

import 'package:focused_task/core/services/file_exchange.dart';

/// Keeps what was saved and hands out [pickedText] and [pickedFolder] instead of showing dialogs.
class FakeFileExchange implements FileExchange {
  FakeFileExchange({this.canWriteFolders = false, this.pickedText, this.pickedFolder});

  @override
  bool canWriteFolders;

  String? pickedText;
  String? pickedFolder;

  /// Writing into a folder fails.
  bool failWrites = false;

  final List<OutgoingFile> saved = [];

  /// Written files by `folder/name`.
  final Map<String, String> written = {};

  @override
  Future<bool> save(List<OutgoingFile> files, {Rect? origin}) async {
    saved.addAll(files);
    return true;
  }

  @override
  Future<String?> pickText(ExchangeFileType type) async => pickedText;

  @override
  Future<String?> pickFolder() async => pickedFolder;

  @override
  Future<void> writeToFolder(String folder, String name, String content) async {
    if (failWrites) throw StateError('disk full');
    written['$folder/$name'] = content;
  }
}
