import 'package:dart_mappable/dart_mappable.dart';

part 'LoanAmountConfirmResponse.mapper.dart';

@MappableClass()
class LoanAmountConfirmResponse with LoanAmountConfirmResponseMappable {
  final int code;
  final LoanAmountConfirmData? data;
  final String msg;

  LoanAmountConfirmResponse({
    required this.code,
    this.data,
    required this.msg,
  });
}

@MappableClass()
class LoanAmountConfirmData with LoanAmountConfirmDataMappable {
  final int actualToAccountMoney;
  final String autoConfirmTips;
  final int? autoLoan;
  final int bankCardId;
  final String bankCardName;
  final String bankCardNo;
  final String bankCardType;
  final int cancelAutoConfirmSwitch;
  final int countDownTime;
  final List<ProductConfirmRes> list;
  final int loanAmount;
  final String payDate;
  final int rent;
  final String repayDate;
  final int serviceFee;

  LoanAmountConfirmData({
    required this.actualToAccountMoney,
    required this.autoConfirmTips,
    this.autoLoan,
    required this.bankCardId,
    required this.bankCardName,
    required this.bankCardNo,
    required this.bankCardType,
    required this.cancelAutoConfirmSwitch,
    required this.countDownTime,
    required this.list,
    required this.loanAmount,
    required this.payDate,
    required this.rent,
    required this.repayDate,
    required this.serviceFee,
  });
}

@MappableClass()
class ProductConfirmRes with ProductConfirmResMappable {
  late final int actualToAccount;
  late final String appOrderIdStr;
  final String appOrderId;
  final int? customerLevelUnlock;
  final double? dailyInterestRateFrom;
  final double? dailyInterestRateTo;
  final int? daysPerTermFrom;
  final int? daysPerTermTo;
  final String dueDate;
  final int? loanLimitFrom;
  final int? loanLimitTo;
  final num productAccount;
  final String productCode;
  final int productInterest;
  final int? productLevel;
  final String productLogo;
  final String productName;
  final int? productStatus;
  final int serviceFee;
  final int totalServiceDays;
  bool isSelected;

  ProductConfirmRes({
    required this.actualToAccount,
    required this.appOrderId,
    required this.appOrderIdStr,
    this.customerLevelUnlock,
    this.dailyInterestRateFrom,
    this.dailyInterestRateTo,
    this.daysPerTermFrom,
    this.daysPerTermTo,
    required this.dueDate,
    this.loanLimitFrom,
    this.loanLimitTo,
    required this.productAccount,
    required this.productCode,
    required this.productInterest,
    this.productLevel,
    required this.productLogo,
    required this.productName,
    this.productStatus,
    required this.serviceFee,
    required this.totalServiceDays,
    this.isSelected = true,
  });
}
