import 'package:dart_mappable/dart_mappable.dart';

part 'HomePageData.mapper.dart';

/// 顶层响应数据
@MappableClass()
class HomePageData with HomePageDataMappable {
  final int code;
  final String msg;
  final HomePageDetails? data;

  HomePageData({required this.code, required this.msg, this.data});
}

/// 首页详情数据
@MappableClass()
class HomePageDetails with HomePageDetailsMappable {
  final String? couponsTitle;
  final bool? hasAvailableCoupons;
  final bool? isFadeProduct;

  /// 新客视图数据（新客页面暂不使用）
  final NewUserViewData? newUserViewData;

  /// 订单锁定视图数据
  final OrderLockViewData? orderLockViewData;

  /// 订单处理中视图数据
  final OrderProcessingViewData? orderProcessingViewData;

  /// 指示进入哪个页面，2：借款确认页面，3：借据与可借产品页面
  final int? toView;

  HomePageDetails({
    this.couponsTitle,
    this.hasAvailableCoupons,
    this.isFadeProduct,
    this.newUserViewData,
    this.orderLockViewData,
    this.orderProcessingViewData,
    this.toView,
  });
}

/// 新客视图数据
@MappableClass()
class NewUserViewData with NewUserViewDataMappable {
  final List<Product>? lockProductList;
  final int? maxLoanAmount;

  NewUserViewData({this.lockProductList, this.maxLoanAmount});
}

/// 产品信息
@MappableClass()
class Product with ProductMappable {
  final int? actualToAccount;
  final String? appOrderId;
  final int? customerLevelUnlock;
  final double? dailyInterestRateFrom;
  final double? dailyInterestRateTo;
  final int? daysPerTermFrom;
  final int? daysPerTermTo;
  final String? dueDate;
  final int? loanLimitFrom;
  final int? loanLimitTo;
  final num productAccount;
  final String? productCode;
  final int? productInterest;
  final int? productLevel;
  final String? productLogo;
  final String? productName;
  final int? productStatus;
  final int? serviceFee;
  final int? totalServiceDays;
  bool isSelected;

  Product({
    this.actualToAccount,
    this.appOrderId,
    this.customerLevelUnlock,
    this.dailyInterestRateFrom,
    this.dailyInterestRateTo,
    this.daysPerTermFrom,
    this.daysPerTermTo,
    this.dueDate,
    this.loanLimitFrom,
    this.loanLimitTo,
    required this.productAccount,
    this.productCode,
    this.productInterest,
    this.productLevel,
    this.productLogo,
    this.productName,
    this.productStatus,
    this.serviceFee,
    this.totalServiceDays,
    this.isSelected = false,
  });
}

/// 订单锁定视图数据
@MappableClass()
class OrderLockViewData with OrderLockViewDataMappable {
  final int? allLockProductAccount;
  final ConfirmData? confirmData;

  /// 锁定订单列表（可能为 null 或空列表）
  final List<LockGroupOrder>? lockGroupOrder;

  /// 锁定产品列表
  final List<Product>? lockProductList;

  OrderLockViewData({
    this.allLockProductAccount,
    this.confirmData,
    this.lockGroupOrder,
    this.lockProductList,
  });
}

/// 确认数据
@MappableClass()
class ConfirmData with ConfirmDataMappable {
  final int? actualToAccountMoney;
  final String? autoConfirmTips;
  final int? autoLoan;
  final int? bankCardId;
  final String? bankCardName;
  final String? bankCardNo;
  final String? bankCardType;
  final int? cancelAutoConfirmSwitch;
  final int? countDownTime;
  final List<Product>? list;
  final int? loanAmount;
  final String? payDate;
  final int? rent;
  final String? repayDate;
  final int? serviceFee;

  ConfirmData({
    this.actualToAccountMoney,
    this.autoConfirmTips,
    this.autoLoan,
    this.bankCardId,
    this.bankCardName,
    this.bankCardNo,
    this.bankCardType,
    this.cancelAutoConfirmSwitch,
    this.countDownTime,
    this.list,
    this.loanAmount,
    this.payDate,
    this.rent,
    this.repayDate,
    this.serviceFee,
  });
}

/// 订单处理中视图数据
@MappableClass()
class OrderProcessingViewData with OrderProcessingViewDataMappable {
  final int? allLockProductAccount;
  final ConfirmData? confirmData;
  final List<Product>? lockProductList;
  final List<Order>? orderListDue;
  final List<Order>? orderListProcessing;
  final List<Order>? processingOrderList;

  OrderProcessingViewData({
    this.allLockProductAccount,
    this.confirmData,
    this.lockProductList,
    this.orderListDue,
    this.orderListProcessing,
    this.processingOrderList,
  });
}

/// 订单信息
@MappableClass()
class Order with OrderMappable {
  final String? acqChannel;
  final String? appOrderId;
  final String? bankCardName;
  final String? bankCardNo;
  final String? bankCardType;
  final int? closeTime;
  final int? countdownTime;
  final String? createTime;
  final int? interest;
  final bool? isExtensionSwitch;
  final int? loanAmount;
  final int? orderStatus;
  final String? orderStatusStr;
  final int? productLevel;
  final String? productLogo;
  final String? productName;
  final String? productSetCode;
  final int? rejectTime;
  final int? remainingDays;
  final int? repaidAmount;
  final int? repayAmount;
  final String? repayDate;
  final String? repayDateStr;
  final int? sort;
  final int? term;
  final int? totalServiceDays;
  final String? updateTime;

  Order({
    this.acqChannel,
    this.appOrderId,
    this.bankCardName,
    this.bankCardNo,
    this.bankCardType,
    this.closeTime,
    this.countdownTime,
    this.createTime,
    this.interest,
    this.isExtensionSwitch,
    this.loanAmount,
    this.orderStatus,
    this.orderStatusStr,
    this.productLevel,
    this.productLogo,
    this.productName,
    this.productSetCode,
    this.rejectTime,
    this.remainingDays,
    this.repaidAmount,
    this.repayAmount,
    this.repayDate,
    this.repayDateStr,
    this.sort,
    this.term,
    this.totalServiceDays,
    this.updateTime,
  });
}

/// 锁定组订单数据
@MappableClass()
class LockGroupOrder with LockGroupOrderMappable {
  final int? countDownTime;
  final List<LockGroupOrderItem>? list;
  final int? total;

  LockGroupOrder({this.countDownTime, this.list, this.total});
}

/// 锁定组中单个订单项
@MappableClass()
class LockGroupOrderItem with LockGroupOrderItemMappable {
  final String? appOrderId;
  final String? feeId;
  final int? loanAmount;
  final String? productCode;
  final String? productLogo;
  final String? productName;

  LockGroupOrderItem({
    this.appOrderId,
    this.feeId,
    this.loanAmount,
    this.productCode,
    this.productLogo,
    this.productName,
  });
}
