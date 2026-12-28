/// The web can't write into folders.
Future<void> writeTextFile(String folder, String name, String content) => throw UnsupportedError('No folders on this platform.');
