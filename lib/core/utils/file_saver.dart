import 'file_saver_mobile.dart'
    if (dart.library.html) 'file_saver_web.dart' as saver;

class FileSaver {
  static void save({
    required List<int> bytes,
    required String fileName,
    String mimeType = 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  }) {
    saver.saveFile(bytes, fileName, mimeType);
  }

  static void openInNewTab(String url) {
    saver.openUrl(url);
  }
}
