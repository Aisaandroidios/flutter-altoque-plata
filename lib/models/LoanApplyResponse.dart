import 'package:dart_mappable/dart_mappable.dart';

part 'LoanApplyResponse.mapper.dart';

@MappableClass()
class LoanApplyResponse with LoanApplyResponseMappable {
  final int code;
  final LoanApplyData? data;
  final String msg;

  LoanApplyResponse({
    required this.code,
    this.data,
    required this.msg,
  });
}

@MappableClass()
class LoanApplyData with LoanApplyDataMappable {
  final List<OrderDetail>? list;

  LoanApplyData({
   this.list,
  });
}

@MappableClass()
class OrderDetail with OrderDetailMappable {
  final String? appOrderId;
  // final String feeId;
  final num loanAmount;
  final String productCode;

  OrderDetail({
    this.appOrderId,
    // required this.feeId,
    required this.loanAmount,
    required this.productCode,
  });
}
