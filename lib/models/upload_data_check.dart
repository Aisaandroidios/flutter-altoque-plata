import 'package:dart_mappable/dart_mappable.dart';

part 'upload_data_check.mapper.dart';

@MappableClass()
class UploadDataCheckResponse with UploadDataCheckResponseMappable {
  final int code;
  final UploadDataCheckData? data;
  final String msg;

  UploadDataCheckResponse({
    required this.code,
    this.data,
    required this.msg,
  });
}

@MappableClass()
class UploadDataCheckData with UploadDataCheckDataMappable {
  final int appTrackId;
  final int isValid;
  final int isValidAppList;
  final int isValidCallLog;
  final int isValidContacts;
  final int isValidDeviceInfo;
  final int isValidSmsRecord;

  UploadDataCheckData({
    required this.appTrackId,
    required this.isValid,
    required this.isValidAppList,
    required this.isValidCallLog,
    required this.isValidContacts,
    required this.isValidDeviceInfo,
    required this.isValidSmsRecord,
  });
}