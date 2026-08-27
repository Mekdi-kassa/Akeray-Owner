import 'package:url_launcher/url_launcher.dart';

void saveFile(List<int> bytes, String fileName, String mimeType) {
  // Mobile fallback
}

Future<void> openUrl(String url) async {
  try {
    final uri = Uri.parse(url);
    await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
  } catch (e) {
    try {
      final uri = Uri.parse(url);
      await launchUrl(uri);
    } catch (_) {}
  }
}
