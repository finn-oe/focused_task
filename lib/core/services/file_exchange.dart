import 'dart:convert';
import 'dart:ui' show Rect;

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';

import 'package:focused_task/core/services/folder_writer_stub.dart' if (dart.library.io) 'package:focused_task/core/services/folder_writer_io.dart' as folder;

enum ExchangeFileType {
  json('json', 'application/json', 'public.json'),
  csv('csv', 'text/csv', 'public.comma-separated-values-text');

  const ExchangeFileType(this.extension, this.mimeType, this.uniformType);

  final String extension;
  final String mimeType;
  final String uniformType;
}

/// A text file to hand to the user.
class OutgoingFile {
  const OutgoingFile(this.name, this.content, this.type);

  final String name;
  final String content;
  final ExchangeFileType type;
}

/// Saving and opening files: dialogs on desktop, the share sheet on phones, downloads on the web.
abstract interface class FileExchange {
  /// Lets the user save [files]; `false` if they cancelled. [origin] anchors the share sheet (iPad).
  Future<bool> save(List<OutgoingFile> files, {Rect? origin});

  /// The content of a file the user picks, or `null` if they cancelled. Throws [FormatException] if it isn't text.
  Future<String?> pickText(ExchangeFileType type);

  /// Whether the app can keep writing into a folder the user picked (Windows and Linux).
  bool get canWriteFolders;

  Future<String?> pickFolder();

  /// Writes a file into a picked folder, replacing one of that name only once it is complete.
  Future<void> writeToFolder(String folder, String name, String content);
}

/// [FileExchange] with `file_selector` and `share_plus`.
class PlatformFileExchange implements FileExchange {
  const PlatformFileExchange();

  bool get _isAndroid => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  bool get _isPhone => _isAndroid || (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS);

  XFile _file(OutgoingFile file) => XFile.fromData(utf8.encode(file.content), mimeType: file.type.mimeType, name: file.name);

  XTypeGroup _typeGroup(ExchangeFileType type) => XTypeGroup(
    label: type.extension.toUpperCase(),
    extensions: [type.extension],
    // Android file providers often don't know the type of a `.json` file.
    mimeTypes: [
      type.mimeType,
      if (_isAndroid) ...const ['text/plain', 'application/octet-stream'],
    ],
    uniformTypeIdentifiers: [type.uniformType],
  );

  @override
  Future<bool> save(List<OutgoingFile> files, {Rect? origin}) async {
    if (_isPhone) {
      // Phones have no "save as" dialog; the share sheet offers files, drive and mail.
      final result = await SharePlus.instance.share(
        ShareParams(files: files.map(_file).toList(), fileNameOverrides: [for (final file in files) file.name], sharePositionOrigin: origin),
      );
      return result.status != ShareResultStatus.dismissed;
    }
    for (final file in files) {
      if (kIsWeb) {
        // A download; the path is ignored.
        await _file(file).saveTo(file.name);
        continue;
      }
      final location = await getSaveLocation(suggestedName: file.name, acceptedTypeGroups: [_typeGroup(file.type)]);
      if (location == null) return false;
      await _file(file).saveTo(location.path);
    }
    return true;
  }

  @override
  Future<String?> pickText(ExchangeFileType type) async {
    final file = await openFile(acceptedTypeGroups: [_typeGroup(type)]);
    return file == null ? null : utf8.decode(await file.readAsBytes());
  }

  // Not macOS: its sandbox forgets the permission for a folder when the app quits.
  @override
  bool get canWriteFolders => !kIsWeb && (defaultTargetPlatform == TargetPlatform.windows || defaultTargetPlatform == TargetPlatform.linux);

  @override
  Future<String?> pickFolder() => getDirectoryPath();

  @override
  Future<void> writeToFolder(String path, String name, String content) => folder.writeTextFile(path, name, content);
}
