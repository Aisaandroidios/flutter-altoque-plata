import 'package:dart_mappable/dart_mappable.dart';
part 'repayment_result.mapper.dart';

@MappableClass()
class RepaymentResultResponse with RepaymentResultResponseMappable {
  final int code;
  final String msg;
  final RepaymentResultData? data;

  RepaymentResultResponse({
    required this.code,
    required this.msg,
    this.data,
  });
}

@MappableClass()
class RepaymentResultData with RepaymentResultDataMappable {
  final String? payChannel;
  final String payUrl;
  final String? paymentCode;
  final String? productLogo;
  final String? productName;
  final num? repayAmount;
  final num? repaymentAmount;
  final int? type;

  RepaymentResultData({
    this.payChannel,
    required this.payUrl,
    this.paymentCode,
    this.productLogo,
    this.productName,
    this.repayAmount,
    this.repaymentAmount,
    this.type,
  });
}
