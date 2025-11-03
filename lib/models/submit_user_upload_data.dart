import 'package:dart_mappable/dart_mappable.dart';

part 'submit_user_upload_data.mapper.dart';

@MappableClass()
class SubmitUserUploadDataResponse with SubmitUserUploadDataResponseMappable {
  final int code;
  final String msg;

  SubmitUserUploadDataResponse({
    required this.code,
    required this.msg,
  });
}

@MappableClass()
class SubmitUserUploadDataReq with SubmitUserUploadDataReqMappable {
  late final int? hasCallLogPermission;
  late final int? hasContactPermission;
  late final int? hasGpsPermission;
  late final int? hasSmsPermission;
  final String? submitCallLogBytes;
  late final List<CallLog>? submitCallLogReq;
  late final String? submitUserAppListBytes;
  late final List<UserApp>? submitUserAppListReq;
  late final String? submitUserConnectBytes;
  late final List<UserConnect>? submitUserConnectReq;
  late final String? submitUserDeviceInfoBytes;
  late final UserDeviceInfo? submitUserDeviceInfoReq;
  final String? submitUserSmsBytes;
  late final List<UserSms>? submitUserSmsReq;
  final int? trackId;

  SubmitUserUploadDataReq({
    this.hasCallLogPermission,
    this.hasContactPermission,
    this.hasGpsPermission,
    this.hasSmsPermission,
    this.submitCallLogBytes,
    this.submitCallLogReq,
    this.submitUserAppListBytes,
    this.submitUserAppListReq,
    this.submitUserConnectBytes,
    this.submitUserConnectReq,
    this.submitUserDeviceInfoBytes,
    this.submitUserDeviceInfoReq,
    this.submitUserSmsBytes,
    this.submitUserSmsReq,
    this.trackId,

  });
}

@MappableClass()
class CallLog with CallLogMappable {
  final int? count;
  final String? date;
  final int? duration;
  final int? id;
  final String? name;
  final String? number;
  final int? type;

  CallLog({
    this.count,
    this.date,
    this.duration,
    this.id,
    this.name,
    this.number,
    this.type,
  });
}

@MappableClass()
class UserApp with UserAppMappable {
  final String? appName;
  final String? appPackage;
  final String? appVersion;
  final int? fiTime;
  final int? luTime;
  final String? permission;
  final int? systemApp;

  UserApp({
    this.appName,
    this.appPackage,
    this.appVersion,
    this.fiTime,
    this.luTime,
    this.permission,
    this.systemApp,
  });
}

@MappableClass()
class UserConnect with UserConnectMappable {
  final String? firstName;
  final String? lastName;
  final String? name;
  final String? phone;

  UserConnect({
    this.firstName,
    this.lastName,
    this.name,
    this.phone,
  });
}

@MappableClass()
class UserDeviceInfo with UserDeviceInfoMappable {
  final String? advertisingId;
  final AdvinceDeviceInfoBean? advinceDeviceInfoBean;
  final String? androidId;
  final int? androidVersionCode;
  final String? appVersion;
  final String? baseBand;
  final String? buildBoard;
  final String? buildBrand;
  final String? buildHost;
  final String? buildId;
  final String? buildProduct;
  final String? buildTags;
  final String? buildType;
  final String? buildUser;
  final String? buildUuid;
  final String? cpuCurFrequency;
  final String? cpuMaxFrequency;
  final String? deviceId;
  final String? deviceId9Sn;
  final int? deviceRoot;
  final int? deviceSim;
  final String? firebaseInstanceId;
  final int? hoursSinceLastLaunch;
  final String? imei;
  final int? isSimulator;
  final String? language;
  final String? latitude;
  final String? longitude;
  final String? mac;
  final String? mediaUuid;
  final String? meid;
  final String? newImei;
  final String? osVersion;
  final int? phoneAliveTime;
  final String? phoneBrand;
  final String? phoneModel;
  final String? screenDensity;
  final String? screenResolution;
  final int? sdcardTotalCapacity;
  final int? sdcardUsedCapacity;
  final int? simCardStatus;
  final String? simCode;
  final String? sn;
  final String? snAn9;
  final int? sysCurTimestamp;
  final int? totalMemory;
  final int? totalStorage;
  final int? usedMemory;

  UserDeviceInfo({
    this.advertisingId,
    this.advinceDeviceInfoBean,
    this.androidId,
    this.androidVersionCode,
    this.appVersion,
    this.baseBand,
    this.buildBoard,
    this.buildBrand,
    this.buildHost,
    this.buildId,
    this.buildProduct,
    this.buildTags,
    this.buildType,
    this.buildUser,
    this.buildUuid,
    this.cpuCurFrequency,
    this.cpuMaxFrequency,
    this.deviceId,
    this.deviceId9Sn,
    this.deviceRoot,
    this.deviceSim,
    this.firebaseInstanceId,
    this.hoursSinceLastLaunch,
    this.imei,
    this.isSimulator,
    this.language,
    this.latitude,
    this.longitude,
    this.mac,
    this.mediaUuid,
    this.meid,
    this.newImei,
    this.osVersion,
    this.phoneAliveTime,
    this.phoneBrand,
    this.phoneModel,
    this.screenDensity,
    this.screenResolution,
    this.sdcardTotalCapacity,
    this.sdcardUsedCapacity,
    this.simCardStatus,
    this.simCode,
    this.sn,
    this.snAn9,
    this.sysCurTimestamp,
    this.totalMemory,
    this.totalStorage,
    this.usedMemory,
  });
}

@MappableClass()
class AdvinceDeviceInfoBean with AdvinceDeviceInfoBeanMappable {
  final BatteryStatusInfo? batteryStatusInfo;
  final List<CalendarEvent>? calendarEventList;
  final DeviceBaseInfo? deviceBaseInfo;
  final FileInfo? fileInfo;
  final GeneralInfo? generalInfo;
  final ImieInfo? imieInfo;
  final LocalInfo? localInfo;
  final LocationInfo? locationInfo;
  final NetworkInfo? networkInfo;
  final String? newFingerprint;
  final OtherInfo? otherInfo;
  final PhoneSignalInfo? phoneSignalInfo;
  final ScreenInfo? screenInfo;
  final List<SensorInfo>? sensorList;
  final StorageInfo? storageInfo;

  AdvinceDeviceInfoBean({
    this.batteryStatusInfo,
    this.calendarEventList,
    this.deviceBaseInfo,
    this.fileInfo,
    this.generalInfo,
    this.imieInfo,
    this.localInfo,
    this.locationInfo,
    this.networkInfo,
    this.newFingerprint,
    this.otherInfo,
    this.phoneSignalInfo,
    this.screenInfo,
    this.sensorList,
    this.storageInfo,
  });
}

@MappableClass()
class BatteryStatusInfo with BatteryStatusInfoMappable {
  final int? batteryLevel;
  final int? batteryMax;
  final int? batteryPct;
  final int? isAcCharge;
  final int? isCharging;
  final int? isUsbCharge;

  BatteryStatusInfo({
    this.batteryLevel,
    this.batteryMax,
    this.batteryPct,
    this.isAcCharge,
    this.isCharging,
    this.isUsbCharge,
  });
}

@MappableClass()
class CalendarEvent with CalendarEventMappable {
  final int? accessLevel;
  final int? advanceTime;
  final int? allDay;
  final int? availability;
  final String? description;
  final int? displayColor;
  final String? duration;
  final int? endTime;
  final String? eventEndTimeZone;
  final int? eventId;
  final String? eventLocation;
  final String? eventTimeZone;
  final int? hasAlarm;
  final int? hasAttendeeData;
  final int? lastDate;
  final String? rdate;
  final String? rrule;
  final int? startTime;
  final int? status;
  final String? title;

  CalendarEvent({
    this.accessLevel,
    this.advanceTime,
    this.allDay,
    this.availability,
    this.description,
    this.displayColor,
    this.duration,
    this.endTime,
    this.eventEndTimeZone,
    this.eventId,
    this.eventLocation,
    this.eventTimeZone,
    this.hasAlarm,
    this.hasAttendeeData,
    this.lastDate,
    this.rdate,
    this.rrule,
    this.startTime,
    this.status,
    this.title,
  });
}

@MappableClass()
class DeviceBaseInfo with DeviceBaseInfoMappable {
  final String? androidId;
  final String? board;
  final String? brand;
  final int? buildTime;
  final int? cores;
  final int? createTime;
  final int? currentSystemTime;
  final String? deviceName;
  final String? deviceUuid;
  final String? fingerprint;
  final String? gaid;
  final int? isEmulator;
  final String? manufacturer;
  final String? model;
  final int? phoneType;
  final String? release;
  final int? sdkVersion;
  final String? serialNumber;

  DeviceBaseInfo({
    this.androidId,
    this.board,
    this.brand,
    this.buildTime,
    this.cores,
    this.createTime,
    this.currentSystemTime,
    this.deviceName,
    this.deviceUuid,
    this.fingerprint,
    this.gaid,
    this.isEmulator,
    this.manufacturer,
    this.model,
    this.phoneType,
    this.release,
    this.sdkVersion,
    this.serialNumber,
  });
}

@MappableClass()
class FileInfo with FileInfoMappable {
  final int? audioExternal;
  final int? audioInternal;
  final int? downloadFiles;
  final int? imagesExternal;
  final int? imagesInternal;
  final int? videoExternal;
  final int? videoInternal;

  FileInfo({
    this.audioExternal,
    this.audioInternal,
    this.downloadFiles,
    this.imagesExternal,
    this.imagesInternal,
    this.videoExternal,
    this.videoInternal,
  });
}

@MappableClass()
class GeneralInfo with GeneralInfoMappable {
  final int? canCallPhone;
  final int? elapsedRealtime;
  final int? isMockLocation;
  final int? isRootJailbreak;
  final int? isUsbDebug;
  final int? isUsingProxyPort;
  final int? isUsingVpn;
  final int? keyboardType;
  final int? lastBootTime;
  final int? uptimeMillis;

  GeneralInfo({
    this.canCallPhone,
    this.elapsedRealtime,
    this.isMockLocation,
    this.isRootJailbreak,
    this.isUsbDebug,
    this.isUsingProxyPort,
    this.isUsingVpn,
    this.keyboardType,
    this.lastBootTime,
    this.uptimeMillis,
  });
}

@MappableClass()
class ImieInfo with ImieInfoMappable {
  final String? imei1;
  final String? imei2;
  final String? line1Number;
  final String? simSerialNumber;
  final int? subscriberId;

  ImieInfo({
    this.imei1,
    this.imei2,
    this.line1Number,
    this.simSerialNumber,
    this.subscriberId,
  });
}

@MappableClass()
class LocalInfo with LocalInfoMappable {
  final String? language;
  final String? localeDisplayLanguage;
  final String? localeIso3Country;
  final String? localeIso3Language;
  final String? networkOperatorName;
  final String? simCountryIso;
  final String? timeZoneId;

  LocalInfo({
    this.language,
    this.localeDisplayLanguage,
    this.localeIso3Country,
    this.localeIso3Language,
    this.networkOperatorName,
    this.simCountryIso,
    this.timeZoneId,
  });
}

@MappableClass()
class LocationInfo with LocationInfoMappable {
  final String? accuracy;
  final String? address;
  final List<dynamic>? addressList;
  final String? addressObject;
  final String? adminArea;
  final String? countryCode;
  final String? countryName;
  final String? featureName;
  final String? latitude;
  final String? locality;
  final String? longitude;
  final String? subAdminArea;
  final int? time;

  LocationInfo({
    this.accuracy,
    this.address,
    this.addressList,
    this.addressObject,
    this.adminArea,
    this.countryCode,
    this.countryName,
    this.featureName,
    this.latitude,
    this.locality,
    this.longitude,
    this.subAdminArea,
    this.time,
  });
}

@MappableClass()
class NetworkInfo with NetworkInfoMappable {
  final List<NetWorkInfo>? configuredWifi;
  final NetWorkInfo? currentWifi;
  final String? ip;
  final String? mac;
  final String? networkType;

  NetworkInfo({
    this.configuredWifi,
    this.currentWifi,
    this.ip,
    this.mac,
    this.networkType,
  });
}

@MappableClass()
class NetWorkInfo with NetWorkInfoMappable {
  final String? bssid;
  final String? mac;
  final String? name;
  final String? ssid;

  NetWorkInfo({
    this.bssid,
    this.mac,
    this.name,
    this.ssid,
  });
}

@MappableClass()
class OtherInfo with OtherInfoMappable {
  final int? appFreeMemory;
  final int? appMaxMemory;
  final int? appTotalMemory;

  OtherInfo({
    this.appFreeMemory,
    this.appMaxMemory,
    this.appTotalMemory,
  });
}

@MappableClass()
class PhoneSignalInfo with PhoneSignalInfoMappable {
  final int? dbm;
  final int? level;
  final int? type;

  PhoneSignalInfo({
    this.dbm,
    this.level,
    this.type,
  });
}

@MappableClass()
class ScreenInfo with ScreenInfoMappable {
  final String? density;
  final int? densityDpi;
  final int? heightPixels;
  final String? physicalSize;
  final String? scaledDensity;
  final int? widthPixels;
  final String? xdpi;
  final String? ydpi;

  ScreenInfo({
    this.density,
    this.densityDpi,
    this.heightPixels,
    this.physicalSize,
    this.scaledDensity,
    this.widthPixels,
    this.xdpi,
    this.ydpi,
  });
}

@MappableClass()
class SensorInfo with SensorInfoMappable {
  final num? maxRange;
  final int? minDelay;
  final String? name;
  final num? power;
  final num? resolution;
  final int? type;
  final String? vendor;
  final int? version;

  SensorInfo({
    this.maxRange,
    this.minDelay,
    this.name,
    this.power,
    this.resolution,
    this.type,
    this.vendor,
    this.version,
  });
}

@MappableClass()
class StorageInfo with StorageInfoMappable {
  final int? internalStorageTotal;
  final int? internalStorageUsable;
  final int? memoryCardSize;
  final int? memoryCardSizeUse;
  final int? ramTotalSize;
  final int? ramUsableSize;
  final int? storageDirSize;
  final int? storageDirSizeUsable;

  StorageInfo({
    this.internalStorageTotal,
    this.internalStorageUsable,
    this.memoryCardSize,
    this.memoryCardSizeUse,
    this.ramTotalSize,
    this.ramUsableSize,
    this.storageDirSize,
    this.storageDirSizeUsable,
  });
}

@MappableClass()
class UserSms with UserSmsMappable {
  final String? body;
  final int? date;
  final int? dateSent;
  final String? id;
  final String? md5;
  final String? person;
  final String? phone;
  final int? type;

  UserSms({
    this.body,
    this.date,
    this.dateSent,
    this.id,
    this.md5,
    this.person,
    this.phone,
    this.type,
  });
}
