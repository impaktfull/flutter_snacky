import 'package:url_launcher/url_launcher_string.dart';

class Links {
  static const docs = 'https://docs.page/impaktfull/flutter_snacky';
  static const github = 'https://github.com/impaktfull/flutter_snacky';
  static const pub = 'https://pub.dev/packages/snacky';

  const Links._();

  static Future<void> open(String url) => launchUrlString(url);
}
