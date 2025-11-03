import 'package:package_info_plus/package_info_plus.dart';

class AppInfo {

  static Future<Map<String, String>> getProjectVersion() async {
    try {
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      String version = packageInfo.version;
      String buildNumber = packageInfo.buildNumber;

      return {'version': version, 'build_number': buildNumber};
    } catch (e) {

      return {'version': 'Unknown', 'build_number': 'Unknown'};
    }
  }
}
