import 'package:dart_mappable/dart_mappable.dart';

part 'extension_info.mapper.dart';

@MappableClass()
class ExtensionInfoResponse with ExtensionInfoResponseMappable {
  final int code;
  final String msg;
  final ExtensionInfoData? data;

  ExtensionInfoResponse({
    required this.code,
    required this.msg,
    this.data,
  });
}
@MappableClass()
class ExtensionInfoData with ExtensionInfoDataMappable {
  final num extensionFee;
  final num newExtensionFee;
  final num extensionWaivedAmount;
  final String extensionRepaymentDate;
  final num totalSureRepayAmounts;
  final int remainingDay;

  ExtensionInfoData({
    required this.extensionFee,
    required this.newExtensionFee,
    required this.extensionWaivedAmount,
    required this.extensionRepaymentDate,
    required this.totalSureRepayAmounts,
    required this.remainingDay,
  });
}