import 'package:dart_mappable/dart_mappable.dart';

part 'loan_reject_info_response.mapper.dart';

@MappableClass()
class LoanRejectInfoResponse with LoanRejectInfoResponseMappable {
  final int code;
  final String msg;
  final LoanRejectInfoData? data;

  LoanRejectInfoResponse({
    required this.code,
    required this.msg,
    this.data,
  });
}

@MappableClass()
class LoanRejectInfoData with LoanRejectInfoDataMappable {
  final String rejectDescription;
  final int rejectProducts;
  final num rejectTotalAmount;
  final int term;

  LoanRejectInfoData({
    required this.rejectDescription,
    required this.rejectProducts,
    required this.rejectTotalAmount,
    required this.term,
  });
}
