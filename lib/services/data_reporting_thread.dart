import 'dart:async';
import 'dart:io';
import 'package:battery_plus/battery_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart' as geocoding;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as locale;
import 'package:permission_handler/permission_handler.dart';
import 'package:network_info_plus/network_info_plus.dart' as network_info;
import '../common/userDataHelper.dart';
import '../models/submit_user_upload_data.dart';
import '../models/upload_data_check.dart';
import 'data_check_service.dart';
import 'user_upload_data_service.dart';

typedef DataTask = Future<void> Function(int trackId, UploadDataCheckData checkData);

class DataReportingThread {
  static final DataReportingThread _instance = DataReportingThread._internal();
  factory DataReportingThread() => _instance;
  DataReportingThread._internal();

  final DataCheckService _checkService = DataCheckService();
  final UserUploadDataService _uploadService = UserUploadDataService();
  Timer? _timer;
  int _cycleCount = 0;
  final List<DataTask> _tasks = [];

  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();
  final Battery _battery = Battery();
  final network_info.NetworkInfo _networkInfo = network_info.NetworkInfo();
  // final telephony.Telephony? _telephony = Platform.isAndroid ? telephony.Telephony.instance : null;

  void initTasks() {
    _tasks.addAll([
      _reportDeviceInfo,
      // _reportContacts,
      // _reportAppList,
      // _reportCallLogs,
      // _reportSms,
    ]);
  }

  void start() {
    if (_tasks.isEmpty) initTasks();
    _runOnce();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => _runOnce());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> triggerSingleReport() async {
    debugPrint('🔄 Triggering single report');
    if (_tasks.isEmpty) initTasks();
    await _runOnce();
  }


  Future<void> _runOnce() async {
    _cycleCount++;
    debugPrint('▶️ Cycle #$_cycleCount start');
    final token = await UserDataHelper.getToken();
    if (token == null || token.isEmpty ) {
      debugPrint('  ↳ No valid token , skipping cycle');
      debugPrint("token:$token");

      return;
    }

    final resp = await _checkService.checkDataValidity();
    if (resp == null || resp.code != 200) {
      debugPrint('$resp');
      debugPrint('  ↳ Check data validity failed: ${resp?.msg ?? "null response"}');
      return;
    }
    final trackId = resp.data!.appTrackId;
    debugPrint('resp: $resp');
    for (final task in _tasks) {
      try {
        await task(trackId, resp.data!).timeout(
          const Duration(seconds: 10),
          onTimeout: () {
            debugPrint('  ⏱ Task timeout: $task');
          },
        );
      } catch (e, st) {
        debugPrint('  ❌ Task error: $task → $e');
        debugPrint('  Stack: $st');
      }
    }
    debugPrint('▶️ Cycle #$_cycleCount end');
  }

  Future<void> _reportDeviceInfo(int trackId, UploadDataCheckData checkData) async {
    if (checkData.isValidDeviceInfo != 0) {
      debugPrint('  ↳ Device info not required by server');
      return;
    }

    final hasGps = await _checkAndRequest(Permission.location);
    if (!hasGps) {
      debugPrint('  ↳ Skipping device info: Location permission denied');
      return;
    }

    try {
      final hasGps = await _checkAndRequest(Permission.location);
      // final hasPhone = await _checkAndRequest(Permission.phone);
      // final hasStorage = await _checkAndRequest(Permission.storage);

      Position? pos;
      if (hasGps && await Geolocator.isLocationServiceEnabled()) {
        var perm = await Geolocator.checkPermission();
        if (perm == LocationPermission.denied) {
          perm = await Geolocator.requestPermission();
        }
        if (perm == LocationPermission.always || perm == LocationPermission.whileInUse) {
          pos = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high,
          );
        }
      }

      final pkg = await PackageInfo.fromPlatform();
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final locale = Platform.localeName;
      final timezone = DateTime.now().timeZoneName;

      final batteryLevel = await _battery.batteryLevel;
      final batteryState = await _battery.batteryState;

      String? ipAddress;
      String? wifiName;
      String? wifiBSSID;
      String? wifiMac;
      String networkType = 'unknown';
      if (hasGps) {
        ipAddress = await _networkInfo.getWifiIP();
        wifiName = await _networkInfo.getWifiName();
        wifiBSSID = await _networkInfo.getWifiBSSID();
        // networkType = wifiName != null ? 'wifi' : Platform.isAndroid 'cellular';
      }

      String? advertisingId;
      String? androidId;
      int? androidVersionCode;
      String? baseBand;
      String? buildBoard;
      String? buildBrand;
      String? buildHost;
      String? buildId;
      String? buildProduct;
      String? buildTags;
      String? buildType;
      String? buildUser;
      String? buildUuid;
      String? deviceId;
      int? isSimulator;
      String? osVersion;
      String? phoneBrand;
      String? phoneModel;
      String? sn;
      String? macAddr;
      String? imei;
      String? meid;
      int? deviceRoot;
      int? deviceSim;
      String? simCode;
      int? simCardStatus;
      String? screenDensity;
      int? densityDpi;
      int? widthPixels;
      int? heightPixels;
      String? cpuCurFrequency;
      String? cpuMaxFrequency;
      int? totalMemory;
      int? usedMemory;
      int? sdcardTotalCapacity;
      int? sdcardUsedCapacity;
      String? firebaseInstanceId;

      final mediaQuery = MediaQueryData.fromWindow(WidgetsBinding.instance.window);
      screenDensity = mediaQuery.devicePixelRatio.toString();
      densityDpi = (mediaQuery.devicePixelRatio * 160).round();
      widthPixels = mediaQuery.size.width.round();
      heightPixels = mediaQuery.size.height.round();

      if (Platform.isAndroid) {
        final info = await _deviceInfo.androidInfo;
        androidId = info.id;
        androidVersionCode = info.version.sdkInt;
        baseBand = info.version.baseOS;
        buildBoard = info.board;
        buildBrand = info.brand;
        buildHost = info.host;
        buildId = info.id;
        buildProduct = info.product;
        buildTags = info.tags;
        buildType = info.type;
        buildUser = info.version.codename;
        buildUuid = info.fingerprint;
        deviceId = info.device;
        isSimulator = info.isPhysicalDevice ? 0 : 1;
        osVersion = info.version.release;
        phoneBrand = info.brand;
        phoneModel = info.model;
        sn = info.serialNumber;
        // imei = hasPhone && _telephony != null ? await _getAndroidImei() : null;
        deviceRoot = await _checkRootStatus() ? 1 : 0;
        // deviceSim = _telephony != null ? await _checkSimStatus() ? 1 : 0 : 0;
        // simCode = _telephony != null ? await _getSimOperator() : null;
        simCardStatus = deviceSim;
        totalMemory = await _getTotalMemory();
        usedMemory = await _getUsedMemory();
        sdcardTotalCapacity = await _getStorageTotal();
        sdcardUsedCapacity = await _getStorageUsed();
        firebaseInstanceId = await _getFirebaseInstanceId();
      }
      else if (Platform.isIOS) {
        final info = await _deviceInfo.iosInfo;
        advertisingId = await _getIosAdvertisingId();
        buildBoard = info.utsname.machine;
        buildBrand = 'Apple';
        buildId = info.utsname.machine;
        buildProduct = info.model;
        buildUuid = info.identifierForVendor;
        deviceId = info.identifierForVendor;
        isSimulator = info.isPhysicalDevice ? 0 : 1;
        osVersion = info.systemVersion;
        phoneBrand = 'Apple';
        // phoneModel = info.model;
        phoneModel = info.utsname.machine;
        sn = info.utsname.nodename;
        firebaseInstanceId = await _getFirebaseInstanceId();
      }

      final advBean = AdvinceDeviceInfoBean(
        batteryStatusInfo: BatteryStatusInfo(
          batteryLevel: batteryLevel,
          batteryPct: batteryLevel,
          isAcCharge: batteryState == BatteryState.charging ? 1 : 0,
          isCharging: batteryState == BatteryState.charging ? 1 : 0,
          isUsbCharge: batteryState == BatteryState.charging ? 0 : 0,
          batteryMax: await _getBatteryCapacity(),
        ),
        deviceBaseInfo: DeviceBaseInfo(
          androidId: androidId,
          board: buildBoard,
          brand: buildBrand,
          currentSystemTime: nowMs,
          deviceName: phoneBrand,
          deviceUuid: buildUuid,
          fingerprint: buildUuid,
          isEmulator: isSimulator,
          manufacturer: phoneBrand,
          model: phoneModel,
          release: osVersion,
          sdkVersion: androidVersionCode,
          serialNumber: sn,
        ),
        // fileInfo: await _getFileInfo(hasStorage),
        generalInfo: GeneralInfo(
          // canCallPhone: hasPhone ? 1 : 0,
          elapsedRealtime: await _getElapsedRealtime(),
          isMockLocation: pos?.isMocked ?? false ? 1 : 0,
          isRootJailbreak: deviceRoot,
          isUsbDebug: Platform.isAndroid ? await _checkUsbDebug() ? 1 : 0 : 0,
          isUsingProxyPort: await _checkProxy() ? 1 : 0,
          isUsingVpn: await _checkVpn() ? 1 : 0,
          lastBootTime: await _getLastBootTime(),
          uptimeMillis: await _getUptime(),
        ),
        // imieInfo: Platform.isAndroid && hasPhone && _telephony != null
        //     ? ImieInfo(
        //   imei1: imei,
        //   simSerialNumber: await _getSimSerialNumber(),
        //   subscriberId: await _getSubscriberId(),
        // ) : null,
        localInfo: LocalInfo(
          language: locale.split('_')[0],
          localeIso3Language: await _getIso3Language(),
          localeIso3Country: await _getIso3Country(),
          // networkOperatorName: _telephony != null ? await _getNetworkOperatorName() : null,
          // simCountryIso: _telephony != null ? await _getSimCountryIso() : null,
          timeZoneId: timezone,
        ),
        locationInfo: pos != null ? LocationInfo(
          accuracy: pos.accuracy.toString(),
          latitude: pos.latitude.toString(),
          longitude: pos.longitude.toString(),
          time: pos.timestamp.millisecondsSinceEpoch,
          address: await _getAddressFromLocation(pos),
        ) : null,
        networkInfo: NetworkInfo(
          configuredWifi: await _getConfiguredWifi(),
          currentWifi: wifiName != null
              ? NetWorkInfo(
            bssid: wifiBSSID,
            name: wifiName,
            ssid: wifiName,
          ) : null,
          ip: ipAddress,
          networkType: networkType,
        ),
        newFingerprint: buildUuid,
        otherInfo: OtherInfo(
          appFreeMemory: await _getAppFreeMemory(),
          appMaxMemory: await _getAppMaxMemory(),
          appTotalMemory: await _getAppTotalMemory(),
        ),
        // phoneSignalInfo: Platform.isAndroid && hasPhone && _telephony != null
        //     ? await _getPhoneSignalInfo() : null,
        // screenInfo: ScreenInfo(
        //   density: screenDensity,
        //   densityDpi: densityDpi,
        //   widthPixels: widthPixels,
        //   heightPixels: heightPixels,
        // ),
        sensorList: await _getSensorList(),
        storageInfo: StorageInfo(
          internalStorageTotal: sdcardTotalCapacity,
          internalStorageUsable: sdcardTotalCapacity != null && sdcardUsedCapacity != null
              ? sdcardTotalCapacity - sdcardUsedCapacity : null,
          ramTotalSize: totalMemory,
          ramUsableSize: totalMemory != null && usedMemory != null ? totalMemory - usedMemory : null,
        ),
      );

      final deviceInfo = UserDeviceInfo(
        advertisingId: advertisingId,
        advinceDeviceInfoBean: advBean,
        androidId: androidId,
        androidVersionCode: androidVersionCode,
        appVersion: pkg.version,
        baseBand: baseBand,
        buildBoard: buildBoard,
        buildBrand: buildBrand,
        buildHost: buildHost,
        buildId: buildId,
        buildProduct: buildProduct,
        buildTags: buildTags,
        buildType: buildType,
        buildUser: buildUser,
        buildUuid: buildUuid,
        deviceId: deviceId,
        deviceRoot: deviceRoot,
        deviceSim: deviceSim,
        firebaseInstanceId: firebaseInstanceId,
        isSimulator: isSimulator,
        language: locale.split('_')[0],
        latitude: pos?.latitude.toString(),
        longitude: pos?.longitude.toString(),
        mac: macAddr,
        osVersion: osVersion,
        phoneBrand: phoneBrand,
        phoneModel: phoneModel,
        screenDensity: screenDensity,
        screenResolution: widthPixels != null && heightPixels != null ? '${widthPixels}x${heightPixels}' : null,
        sdcardTotalCapacity: sdcardTotalCapacity,
        sdcardUsedCapacity: sdcardUsedCapacity,
        simCardStatus: simCardStatus,
        simCode: simCode,
        sn: sn,
        sysCurTimestamp: nowMs,
        totalMemory: totalMemory,
        totalStorage: sdcardTotalCapacity,
        usedMemory: usedMemory,
      );

      final req = SubmitUserUploadDataReq(
        trackId: trackId,
        hasGpsPermission: hasGps ? 1 : 0,
        // hasPhonePermission: hasPhone ? 1 : 0,
        submitUserDeviceInfoReq: deviceInfo,
      );

      final up = await _uploadService.submitUserUploadData(req);
      if (up != null && up.code == 200) {
        debugPrint('  ✔ Device info uploaded');
        debugPrint('req:$req\n');
      } else {
        debugPrint('  ✖ Device info upload failed: ${up?.msg}');
      }
    } catch (e, st) {
      debugPrint('  ❌ Device info exception: $e');
      debugPrint('  Stack: $st');
    }
  }

  // Future<void> _reportContacts(int trackId, UploadDataCheckData checkData) async {
  //   if (checkData.isValidContacts != 0) {
  //     debugPrint('  ↳ Contacts not required by server');
  //     return;
  //   }
  //
  //   final hasContacts = await _checkAndRequest(Permission.contacts);
  //   if (!hasContacts) {
  //     debugPrint('  ↳ Skipping contacts: Contacts permission denied');
  //     return;
  //   }
  //
  //   try {
  //     final hasContacts = await _checkAndRequest(Permission.contacts);
  //     List<UserConnect> connects = [];
  //     if (hasContacts) {
  //       final all = await ContactsService.getContacts();
  //       connects = all
  //           .where((c) => (c.phones?.isNotEmpty ?? false))
  //           .take(100)
  //           .map((c) => UserConnect(
  //         firstName: c.givenName,
  //         lastName: c.familyName,
  //         name: c.displayName,
  //         phone: c.phones!.first.value,
  //       ))
  //           .toList();
  //     }
  //     if (connects.isEmpty) {
  //       debugPrint('  ↳ No contacts to upload');
  //       return;
  //     }
  //
  //     final req = SubmitUserUploadDataReq(
  //       trackId: trackId,
  //       hasContactPermission: hasContacts ? 1 : 0,
  //       // hasPhonePermission: hasPhone ? 1 : 0,
  //       submitUserConnectReq: connects,
  //     );
  //     final up = await _uploadService.submitUserUploadData(req);
  //     if (up != null && up.code == 200) {
  //       debugPrint('  ✔ Contacts uploaded');
  //       debugPrint('req:$req\n');
  //     } else {
  //       debugPrint('  ✖ Contacts upload failed: ${up?.msg}');
  //     }
  //   } catch (e, st) {
  //     debugPrint('  ❌ Contacts exception: $e');
  //     debugPrint('  Stack: $st');
  //   }
  // }
  //
  // Future<void> _reportAppList(int trackId, UploadDataCheckData checkData) async {
  //   if (checkData.isValidAppList != 0) {
  //     debugPrint('  ↳ App list not required by server');
  //     return;
  //   }
  //   try {
  //     List<UserApp> apps = [];
  //     if (Platform.isAndroid) {
  //       final installedApps = await DeviceApps.getInstalledApplications(
  //         includeAppIcons: false,
  //         includeSystemApps: true,
  //         onlyAppsWithLaunchIntent: true,
  //       );
  //       apps = installedApps
  //           .map((app) => UserApp(
  //         appName: app.appName,
  //         appPackage: app.packageName,
  //         appVersion: app.versionName,
  //         systemApp: app.systemApp ? 1 : 0,
  //         fiTime: app.installTimeMillis,
  //         luTime: app.updateTimeMillis,
  //       )).toList();
  //     }
  //     else if (Platform.isIOS) {
  //       try {
  //         final jsonString = await rootBundle.loadString('assets/apps.json');
  //         final data = json.decode(jsonString) as List<dynamic>;
  //         for (var item in data) {
  //           final scheme = item['urlScheme'] as String?;
  //           final name = item['name'] as String?;
  //           if (scheme != null && name != null) {
  //             final uri = Uri.tryParse(scheme.endsWith('://') ? scheme : '$scheme://');
  //             if (uri != null && await canLaunchUrl(uri)) {
  //               apps.add(UserApp(
  //                 appName: name,
  //                 appPackage: scheme,
  //                 appVersion: 'unknown',
  //                 systemApp: 0,
  //                 fiTime: 0,
  //                 luTime: 0,
  //               ));
  //             } else {
  //               debugPrint('  ✗ Failed to detect iOS app: $name ($scheme)');
  //             }
  //           } else {
  //             debugPrint('  ✗ Invalid entry in apps.json: $item');
  //           }
  //         }
  //       } catch (e, st) {
  //         debugPrint('  ❌ iOS app list parsing exception: $e');
  //         debugPrint('  Stack: $st');
  //       }
  //     }
  //     if (apps.isEmpty) {
  //       debugPrint('↳ No apps detected');
  //       return;
  //     }
  //     final req = SubmitUserUploadDataReq(trackId: trackId, submitUserAppListReq: apps,
  //       // submitUserAppListBytes: jsonEncode(apps.map((e) => e.toJson()).toList()),
  //     );
  //     final up = await _uploadService.submitUserUploadData(req);
  //     if (up != null && up.code == 200) {
  //       debugPrint('✔ App list uploaded');
  //       debugPrint('req:$req\n');
  //     } else {
  //       debugPrint('✖ App list upload failed: ${up?.msg}');
  //     }
  //   } catch (e, st) {
  //     debugPrint('❌ App list exception: $e');
  //     debugPrint('Stack: $st');
  //   }
  // }
  //
  // Future<void> _reportCallLogs(int trackId, UploadDataCheckData checkData) async {
  //   if (checkData.isValidCallLog != 0) {
  //     debugPrint('  ↳ Call logs not required by server');
  //     return;
  //   }
  //
  //   if (!Platform.isAndroid) {
  //     debugPrint('  ↳ Call logs not supported on iOS');
  //     return;
  //   }
  //
  //   final hasCallLog = await _checkAndRequest(Permission.phone);
  //   if (!hasCallLog) {
  //     debugPrint('  ↳ Skipping call logs: Phone permission denied');
  //     return;
  //   }
  //
  //   try {
  //     final hasCallLog = await _checkAndRequest(Permission.phone);
  //     List<CallLog> callLogs = [];
  //     if (hasCallLog) {
  //       final logs = await call_log.CallLog.get();
  //       callLogs = logs
  //           .take(100)
  //           .map((log) => CallLog(
  //         date: log.timestamp.toString(),
  //         duration: log.duration,
  //         name: log.name,
  //         number: log.number,
  //         type: log.callType?.index,
  //       ))
  //           .toList();
  //     }
  //     if (callLogs.isEmpty) {
  //       debugPrint('  ↳ No call logs to upload');
  //       return;
  //     }
  //
  //     final req = SubmitUserUploadDataReq(
  //       trackId: trackId,
  //       hasCallLogPermission: hasCallLog ? 1 : 0,
  //       submitCallLogReq: callLogs,
  //     );
  //     final up = await _uploadService.submitUserUploadData(req);
  //     if (up != null && up.code == 200) {
  //       debugPrint('  ✔ Call logs uploaded');
  //       debugPrint('req:$req\n');
  //     } else {
  //       debugPrint('  ✖ Call logs upload failed: ${up?.msg}');
  //     }
  //   } catch (e, st) {
  //     debugPrint('  ❌ Call logs exception: $e');
  //     debugPrint('  Stack: $st');
  //   }
  // }
  //
  // Future<void> _reportSms(int trackId, UploadDataCheckData checkData) async {
  //   if (checkData.isValidSmsRecord != 0) {
  //     debugPrint('  ↳ SMS not required by server');
  //     return;
  //   }
  //
  //   final hasSms = await _checkAndRequest(Permission.sms);
  //   if (!hasSms) {
  //     debugPrint('  ↳ Skipping SMS: SMS permission denied');
  //     return;
  //   }
  //
  //   if (!Platform.isAndroid || _telephony == null) {
  //     debugPrint('  ↳ SMS not supported on this platform');
  //     return;
  //   }
  //
  //   try {
  //     final hasSms = await _checkAndRequest(Permission.sms);
  //     List<UserSms> smsList = [];
  //     if (hasSms) {
  //       final smsMessages = await _telephony.getInboxSms();
  //       smsList = smsMessages
  //           .take(100)
  //           .map((sms) => UserSms(
  //         body: sms.body,
  //         date: sms.date,
  //         dateSent: sms.dateSent,
  //         phone: sms.address,
  //         type: sms.type?.index,
  //       ))
  //           .toList();
  //     }
  //     if (smsList.isEmpty) {
  //       debugPrint('  ↳ No SMS to upload');
  //       return;
  //     }
  //
  //     final req = SubmitUserUploadDataReq(
  //       trackId: trackId,
  //       hasSmsPermission: hasSms ? 1 : 0,
  //       submitUserSmsReq: smsList,
  //     );
  //     final up = await _uploadService.submitUserUploadData(req);
  //     if (up != null && up.code == 200) {
  //       debugPrint('  ✔ SMS uploaded');
  //       debugPrint('req:$req\n');
  //     } else {
  //       debugPrint('  ✖ SMS upload failed: ${up?.msg}');
  //     }
  //   } catch (e, st) {
  //     debugPrint('  ❌ SMS exception: $e');
  //     debugPrint('  Stack: $st');
  //   }
  // }



  // Future<bool> _checkAndRequest(Permission p) async {
  //   var status = await p.status;
  //   if (!status.isGranted) {
  //     status = await p.request();
  //   }
  //   return status.isGranted;
  // }

  // Future<List<String>> _checkInstalledAppsWeb() async {
  //   List<String> installedApps = [];
  //   // 尝试从加载在线 apps.json
  //   List<Map<String, String>> apps = [];
  //   try {
  //     final response = await http.get(Uri.parse("https://alto-web-28f9d.web.app/apps.json")).timeout(Duration(seconds: 10));
  //     if (response.statusCode == 200) {
  //       final List<dynamic> jsonData = jsonDecode(response.body);
  //       apps = jsonData.map((e) => Map<String, String>.from(e)).toList();
  //       print('Loaded apps.json from Firebase Storage');
  //     } else {
  //       throw Exception(
  //         // 'No se pudo cargar apps.json desde Firebase: ${response.statusCode}',
  //       );
  //     }
  //   } catch (e) {
  //     print('Error loading apps.json from Firebase: $e');
  //     // 回退到本地 apps.json
  //     try {
  //       final String jsonString = await rootBundle.loadString(
  //         'assets/apps.json',
  //       );
  //       final List<dynamic> jsonData = jsonDecode(jsonString);
  //       apps = jsonData.map((e) => Map<String, String>.from(e)).toList();
  //       print('Loaded apps.json from local assets');
  //     } catch (localError) {
  //       print('Error loading local apps.json: $localError');
  //       return installedApps;
  //     }
  //   }
  //
  //   ///web 探测有没有安装
  //   // for (var app in apps) {
  //   //   print('urlScheme:${app['urlScheme']!}');
  //   //   bool installed = await tryToLaunchApp(app['urlScheme']!);
  //   //   print('installed:$installed');
  //   //   if (installed) {
  //   //     installedApps.add(app['name']!);
  //   //   }
  //   // }
  //
  //   return installedApps;
  // }

  // Future<bool> tryToLaunchApp(String urlScheme) async {
  //   final completer = Completer<bool>();
  //   final iframe = html.IFrameElement()
  //     ..src = urlScheme
  //     ..style.visibility = 'hidden'
  //     ..onLoad.listen((_) {
  //       completer.complete(true);
  //     })
  //     ..onError.listen((_) {
  //       completer.complete(false);
  //     });
  //   html.document.body?.append(iframe);
  //
  //   await Future.delayed(Duration(milliseconds: 200));
  //   iframe.remove();
  //   return completer.future;
  // }

  // Future<bool> _checkAndRequest(Permission p) async {
  //   try {
  //     var status = await p.status;
  //     if (!status.isGranted) {
  //       status = await p.request();
  //     }
  //     debugPrint('Permission $p: $status');
  //     return status.isGranted;
  //   } catch (e) {
  //     debugPrint('Error checking permission $p: $e');
  //     return false;
  //   }
  // }
  Future<bool> _checkAndRequest(Permission p) async {
    try {
      var status = await p.status;
      debugPrint('Permission $p: $status');
      return status.isGranted;
    } catch (e) {
      debugPrint('Error checking permission $p: $e');
      return false;
    }
  }



  /// Checks if device is rooted (Android only).
  Future<bool> _checkRootStatus() async {
    if (!Platform.isAndroid) return false;
    try {
      final result = await Process.run('which', ['su']);
      return result.exitCode == 0;
    } catch (e) {
      return false;
    }
  }



  /// Gets iOS advertising ID (requires additional setup).
  Future<String?> _getIosAdvertisingId() async {
    // Requires 'admob' or similar package for IDFA
    return null;
  }

  /// Gets Firebase instance ID (requires Firebase setup).
  Future<String?> _getFirebaseInstanceId() async {
    // Requires 'firebase_messaging' package
    return null;
  }

  /// Gets battery capacity.
  Future<int?> _getBatteryCapacity() async {
    // Requires platform channel to access battery capacity
    try {
      const channel = MethodChannel('com.example/battery');
      return await channel.invokeMethod('getBatteryCapacity');
    } catch (e) {
      return null;
    }
  }

  /// Gets file info (media counts).
  Future<FileInfo> _getFileInfo(bool hasStorage) async {
    if (!hasStorage) return FileInfo();
    try {
      const channel = MethodChannel('com.example/files');
      final result = await channel.invokeMethod('getMediaCounts');
      return FileInfo(
        audioExternal: result['audioExternal'] ?? 0,
        audioInternal: result['audioInternal'] ?? 0,
        imagesExternal: result['imagesExternal'] ?? 0,
        imagesInternal: result['imagesInternal'] ?? 0,
        videoExternal: result['videoExternal'] ?? 0,
        videoInternal: result['videoInternal'] ?? 0,
        downloadFiles: result['downloadFiles'] ?? 0,
      );
    } catch (e) {
      return FileInfo();
    }
  }

  /// Gets elapsed realtime.
  Future<int?> _getElapsedRealtime() async {
    final bootTime = await _getLastBootTime();
    if (bootTime == null) return null;
    return DateTime.now().millisecondsSinceEpoch - bootTime;
  }

  /// Gets last boot time.
  Future<int?> _getLastBootTime() async {
    try {
      const channel = MethodChannel('com.example/system');
      return await channel.invokeMethod('getBootTime');
    } catch (e) {
      return null;
    }
  }

  /// Gets uptime.
  Future<int?> _getUptime() async {
    return await _getElapsedRealtime();
  }

  /// Checks USB debugging (Android only).
  Future<bool> _checkUsbDebug() async {
    if (!Platform.isAndroid) return false;
    try {
      const channel = MethodChannel('com.example/system');
      return await channel.invokeMethod('isUsbDebugEnabled');
    } catch (e) {
      return false;
    }
  }

  /// Checks proxy usage.
  Future<bool> _checkProxy() async {
    try {
      const channel = MethodChannel('com.example/network');
      return await channel.invokeMethod('isProxyEnabled');
    } catch (e) {
      return false;
    }
  }

  /// Checks VPN usage.
  Future<bool> _checkVpn() async {
    try {
      const channel = MethodChannel('com.example/network');
      return await channel.invokeMethod('isVpnEnabled');
    } catch (e) {
      return false;
    }
  }

  /// Gets ISO3 language code.
  Future<String?> _getIso3Language() async {
    try {
      return locale.split('_')[0].toUpperCase();
    } catch (e) {
      return null;
    }
  }

  /// Gets ISO3 country code.
  Future<String?> _getIso3Country() async {
    try {
      return locale.split('_').last.toUpperCase();
    } catch (e) {
      return null;
    }
  }


  /// Gets address from location.
  Future<String?> _getAddressFromLocation(Position pos) async {
    try {
      final placemarks = await geocoding.placemarkFromCoordinates(pos.latitude, pos.longitude);
      final placemark = placemarks.first;
      return '${placemark.locality}, ${placemark.administrativeArea}, ${placemark.country}';
    } catch (e) {
      return null;
    }
  }

  /// Gets configured Wi-Fi networks.
  Future<List<NetWorkInfo>> _getConfiguredWifi() async {
    try {
      const channel = MethodChannel('com.example/network');
      final wifiList = await channel.invokeMethod('getConfiguredWifi');
      return (wifiList as List).map((wifi) => NetWorkInfo(
        bssid: wifi['bssid'],
        name: wifi['name'],
        ssid: wifi['ssid'],
      )).toList();
    } catch (e) {
      return [];
    }
  }


  /// Gets sensor list.
  Future<List<SensorInfo>> _getSensorList() async {
    try {
      const channel = MethodChannel('com.example/sensors');
      final sensors = await channel.invokeMethod('getSensorList');
      return (sensors as List).map((s) => SensorInfo(name: s['name'], type: s['type'])).toList();
    } catch (e) {
      return [];
    }
  }

  /// Gets total memory.
  Future<int?> _getTotalMemory() async {
    try {
      const channel = MethodChannel('com.example/system');
      return await channel.invokeMethod('getTotalMemory');
    } catch (e) {
      return null;
    }
  }

  /// Gets used memory.
  Future<int?> _getUsedMemory() async {
    try {
      const channel = MethodChannel('com.example/system');
      return await channel.invokeMethod('getUsedMemory');
    } catch (e) {
      return null;
    }
  }

  /// Gets total storage.
  Future<int?> _getStorageTotal() async {
    if (!await _checkAndRequest(Permission.storage)) return null;
    // try {
    //   return await storage_info.StorageInfo.getStorageTotalSpace;
    // } catch (e) {
    //   return null;
    // }
    return null;
  }

  /// Gets used storage.
  Future<int?> _getStorageUsed() async {
    if (!await _checkAndRequest(Permission.storage)) return null;
    // try {
    //   return await storage_info.StorageInfo.getStorageUsedSpace;
    // } catch (e) {
    //   return null;
    // }
    return null;
  }

  /// Gets iOS screen density.
  Future<String?> _getIosScreenDensity() async {
    try {
      const channel = MethodChannel('com.example/screens');
      return (await channel.invokeMethod('getScreenDensity')).toString();
    } catch (e) {
      return null;
    }
  }

  /// Gets iOS density DPI.
  Future<int?> _getIosDensityDpi() async {
    try {
      const channel = MethodChannel('com.example/screens');
      return await channel.invokeMethod('getDensityDpi');
    } catch (e) {
      return null;
    }
  }

  /// Gets iOS screen width.
  Future<int?> _getIosScreenWidth() async {
    try {
      const channel = MethodChannel('com.example/screens');
      return await channel.invokeMethod('getScreenWidth');
    } catch (e) {
      return null;
    }
  }

  /// Gets iOS screen height.
  Future<int?> _getIosScreenHeight() async {
    try {
      const channel = MethodChannel('com.example/screens');
      return await channel.invokeMethod('getScreenHeight');
    } catch (e) {
      return null;
    }
  }

  /// Gets app free memory.
  Future<int?> _getAppFreeMemory() async {
    try {
      const channel = MethodChannel('com.example/memory');
      return await channel.invokeMethod('getAppFreeMemory');
    } catch (e) {
      return null;
    }
  }

  /// Gets app max memory.
  Future<int?> _getAppMaxMemory() async {
    try {
      const channel = MethodChannel('com.example/memory');
      return await channel.invokeMethod('getAppMaxMemory');
    } catch (e) {
      return null;
    }
  }

  /// Gets app total memory.
  Future<int?> _getAppTotalMemory() async {
    try {
      const channel = MethodChannel('com.example/memory');
      return await channel.invokeMethod('getAppTotalMemory');
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    throw UnimplementedError();
  }
}