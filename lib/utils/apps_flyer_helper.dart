import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:appsflyer_sdk/appsflyer_sdk.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../basa/constant/main_constant.dart';

class AppsFlyerHelper {
  static late AppsflyerSdk _appsflyerSdk;

 static  void afStart() async {
    final prefs = await SharedPreferences.getInstance();
    // SDK Options
    final AppsFlyerOptions options = AppsFlyerOptions(
      afDevKey: Constant.afDevKey,
      appId: Constant.appId,
      showDebug: true,
      timeToWaitForATTUserAuthorization: 10,
      disableAdvertisingIdentifier: false,
      manualStart: false,
    );
    _appsflyerSdk = AppsflyerSdk(options);
    // Init of AppsFlyer SDK
    await _appsflyerSdk.initSdk(
      registerConversionDataCallback: true,
      registerOnAppOpenAttributionCallback: false,
      registerOnDeepLinkingCallback: false,
    );
    // Conversion data callback
    _appsflyerSdk.onInstallConversionData((res) {
      print("onInstallConversionData res: " + res.toString());

      if(res.containsKey("status") && res["status"] == "success" && res.containsKey("payload")) {
        final mediaSource = getMediaSource(res["payload"]);
        prefs.setString('mediaSource', mediaSource);
      }
    });

    String? appsFlyerUID = await _appsflyerSdk.getAppsFlyerUID();
    await prefs.setString('flyer_uid', appsFlyerUID ?? '');
    print("AppsFlyer UID: $appsFlyerUID");

    bool isFirstOpen = prefs.getBool("isFirstOpen")?? true;
    if(isFirstOpen) {
      prefs.setBool("isFirstOpen", false);
      eventFirstOpen();
    }
  }

  static Future<void> requestTrackingPermission() async {
    // 请求追踪授权
    TrackingStatus status = await AppTrackingTransparency.requestTrackingAuthorization();
    final prefs = await SharedPreferences.getInstance();
    // 处理授权结果
    switch (status) {
      case TrackingStatus.authorized:
        String idfa = await AppTrackingTransparency.getAdvertisingIdentifier();
        await prefs.setString('id_fa', idfa);
        print("IDFA: $idfa");
        break;
      case TrackingStatus.denied:
        print("Tracking permission denied");
        break;
      case TrackingStatus.notDetermined:
        print("Tracking permission not determined");
        break;
      case TrackingStatus.restricted:
        print("Tracking permission restricted");
        break;
      case TrackingStatus.notSupported:
        throw UnimplementedError();
    }
  }

  static String getMediaSource(Map<String, dynamic>? conversionData) {
    if (conversionData == null) return "";

    String status = "";

    if (conversionData.containsKey("af_status")) {
      status = conversionData["af_status"].toString();
    }

    if (status.isEmpty || status.toLowerCase() == "organic") {
      return "Organic";
    }

    String campaign = conversionData["campaign"]?.toString() ?? "";
    if (campaign.isNotEmpty && campaign != "None") {
      return campaign;
    }

    String mediaSource = conversionData["media_source"]?.toString() ?? "";
    if (mediaSource.isNotEmpty && mediaSource != "None") {
      return mediaSource;
    }

    return "No-Organic";
  }

  static Future<void> _logEvent(String eventName) async {
    bool? result;
    try {
      Map<String, dynamic> paramMap = {
        "create_time": DateFormat("dd/MM/yyyy HH:mm:ss").format(DateTime.now()),
      };
      result = await _appsflyerSdk.logEvent(eventName, paramMap);
    } on Exception catch (e) {}
    print("Result logEvent: $result");
  }

  static void setCustomerUserId(String customerUserId) {
    try{
      _appsflyerSdk.setCustomerUserId(customerUserId);
    } on Exception catch(e){
      print(e);
    }
  }


  static void eventFirstOpen() {
    _logEvent("first_open");
  }


  static void eventRegisterApply() {
    _logEvent("register_apply");
  }


  static void eventOtpApply() {
    _logEvent("otp_apply");
  }


  static void eventRegisterSuccess() {
    _logEvent("register_success");
  }


  static void eventAutoOrder() {
    _logEvent("auto_order");
  }

  static void eventWithdrawApply() {
    _logEvent("withdraw_apply");
  }

  static void eventWithdrawSuccess() {
    _logEvent("withdraw_success");
  }
}