import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../common/userDataHelper.dart';
import '../../common/getProjeckinfo.dart';
class RequestHeaders {

  static Future<Map<String, String>> _getDeviceInfo() async {
    String osName = 'Unknown';
    String userAgent = 'Unknown';
    String  idfv = 'Unknown';

    try {
      final deviceInfoPlugin = DeviceInfoPlugin();
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final iosInfo = await deviceInfoPlugin.iosInfo;
        osName = 'iOS ${iosInfo.systemVersion}';
        userAgent = iosInfo.utsname.machine ?? 'Unknown';
        idfv = iosInfo.identifierForVendor ?? 'Unknown';

      }
    } catch (e) {
      print('Error fetching device info or ad ID: $e');
    }
    final prefs = await SharedPreferences.getInstance();
    final storedAdFa = prefs.getString('id_fa');
    final storedAfID = prefs.getString('flyer_uid');
    final mediaSource = prefs.getString('mediaSource');
    return {
      'X-Device-OS': osName,
      'UserAgent': userAgent,
      'Google-Ads-Id':storedAdFa ?? '',
      'Gerate-Id': idfv,
      'Werbung':storedAfID ?? '',
      'Medienquellen':mediaSource ?? '',
    };
  }

  static Future<Map<String, String>> get commonAppJsonHeaders async {
    Map<String, String> appVersionInfo = await AppInfo.getProjectVersion();
    final buildNumber = int.tryParse(appVersionInfo['build_number']?.toString() ?? '1') ?? 1;
    final updatedVersion = (buildNumber).toString();
    final deviceInfo = await _getDeviceInfo();
    String? token = await UserDataHelper.getToken();
    if (token == null) {
      print('No token found');
    }
    return {
      'Content-Type': 'application/json',
      'Eingangskanal': 'GHQU',
      'EingangskanalIndex': '0',
      'Anwendungs-Version': updatedVersion,
       if (token != null) 'Autogramm': token,
      'Client-Typ': 'ios',
      'disableEncBody': 'false',
      ...deviceInfo,
    };
  }
  static Future<Map<String, String>> get commonNoTokenAppJsonHeaders async {
    Map<String, String> appVersionInfo = await AppInfo.getProjectVersion();
    final buildNumber = int.tryParse(appVersionInfo['build_number']?.toString() ?? '1') ?? 1;
    final updatedVersion = (buildNumber).toString();
    final deviceInfo = await _getDeviceInfo();
    return {
      'Content-Type': 'application/json',
      'Eingangskanal': 'GHQU',
      'EingangskanalIndex': '0',
      'Anwendungs-Version': updatedVersion,
      'Client-Typ': 'ios',
      'disableEncBody': 'false',
      ...deviceInfo,
    };
  }


  static Future<Map<String, String>> get commonAppXwwwFormHeaders async {
    Map<String, String> appVersionInfo = await AppInfo.getProjectVersion();
    final buildNumber = int.tryParse(appVersionInfo['build_number']?.toString() ?? '1') ?? 1;
    final updatedVersion = (buildNumber).toString();
    final deviceInfo = await _getDeviceInfo();
    String? token = await UserDataHelper.getToken();
    return {
      'Content-Type': 'application/x-www-form-urlencoded',
      'Eingangskanal': 'GHQU',
      'EingangskanalIndex': '0',
      'Anwendungs-Version': updatedVersion,
      if (token != null) 'Autogramm': token,
      'Client-Typ': 'ios',
      'disableEncBody': 'false',
      ...deviceInfo,
    };
  }

  static Future<Map<String, String>> get commonNoTokenAppXwwwFormHeaders async {
    Map<String, String> appVersionInfo = await AppInfo.getProjectVersion();
    final buildNumber = int.tryParse(appVersionInfo['build_number']?.toString() ?? '1') ?? 1;
    final deviceInfo = await _getDeviceInfo();
    final updatedVersion = (buildNumber).toString();
    return {
      'Content-Type': 'application/x-www-form-urlencoded',
      'Eingangskanal': 'GHQU',
      'EingangskanalIndex': '0',
      'Anwendungs-Version': updatedVersion,
      'Client-Typ': 'ios',
      'disableEncBody': 'false',
      ...deviceInfo,
    };
  }

  static Future<Map<String, String>> get commonFileUploadHeaders async {
    Map<String, String> appVersionInfo = await AppInfo.getProjectVersion();
    final buildNumber = int.tryParse(appVersionInfo['build_number']?.toString() ?? '1') ?? 1;
    final updatedVersion = (buildNumber).toString();
    final deviceInfo = await _getDeviceInfo();
    String? token = await UserDataHelper.getToken();
    return {
      'Content-Type': 'multipart/form-data',
      'Eingangskanal': 'GHQU',
      'EingangskanalIndex': '0',
      'Anwendungs-Version': updatedVersion,
      if (token != null) 'Autogramm': token,
      'Client-Typ': 'ios',
      'disableEncBody': 'false',
      ...deviceInfo,
    };
  }
}