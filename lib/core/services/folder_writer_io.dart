import 'dart:io';

/// Writes next to the target first, so a crash never leaves half a file under [name].
Future<void> writeTextFile(String folder, String name, String content) async {
  final target = '$folder${Platform.pathSeparator}$name';
  final temporary = File('$target.tmp');
  await temporary.writeAsString(content, flush: true);
  await temporary.rename(target);
}
