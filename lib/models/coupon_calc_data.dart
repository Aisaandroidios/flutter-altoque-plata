import 'package:dart_mappable/dart_mappable.dart';

part 'coupon_calc_data.mapper.dart';

@MappableClass()
class OrderCustomerCouponResponse with OrderCustomerCouponResponseMappable {
  final int code;
  final OrderCustomerCouponData? data;
  final String msg;

  OrderCustomerCouponResponse({
    required this.code,
    this.data,
    required this.msg,
  });
}

@MappableClass()
class OrderCustomerCouponData with OrderCustomerCouponDataMappable {
  final double actualToAccountMoney;
  final double loanAmount;
  final double newLoanAmount;
  final double? newRepaymentAmount;
  final double rent;
  final double? repaymentAmount;
  final double serviceFee;
  final double totalMinRepayAmounts;

  OrderCustomerCouponData({
    required this.actualToAccountMoney,
    required this.loanAmount,
    required this.newLoanAmount,
    required this.newRepaymentAmount,
    required this.rent,
    required this.repaymentAmount,
    required this.serviceFee,
    required this.totalMinRepayAmounts,
  });
}