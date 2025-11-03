import 'package:dart_mappable/dart_mappable.dart';

part 'history_order_data.mapper.dart';

@MappableClass()
class OrderHistoryResponse with OrderHistoryResponseMappable {
  final int code;
  final String msg;
  final List<OrderHistoryItem>? data;

  OrderHistoryResponse({
    required this.code,
    required this.msg,
    this.data,
  });
}

@MappableClass()
class OrderHistoryItem with OrderHistoryItemMappable {
  final String acqChannel;
  final String appOrderId;
  final String bankCardName;
  final String bankCardNo;
  final String bankCardType;
  final int? closeTime;
  final int? countdownTime;
  final String createTime;
  final num interest;
  final bool isExtensionSwitch;
  final num loanAmount;
  final int orderStatus;
  final String orderStatusStr;
  final int? productLevel;
  final String productLogo;
  final String productName;
  final String productSetCode;
  final int? rejectTime;
  final int remainingDays;
  final num repaidAmount;
  final num receiptAmount;
  final num repayAmount;
  final String repayDate;
  final String repayDateStr;
  final int sort;
  final int term;
  final int totalServiceDays;
  final String updateTime;

  OrderHistoryItem({
    required this.acqChannel,
    required this.appOrderId,
    required this.bankCardName,
    required this.bankCardNo,
    required this.bankCardType,
    this.closeTime,
    this.countdownTime,
    required this.receiptAmount,
    required this.createTime,
    required this.interest,
    required this.isExtensionSwitch,
    required this.loanAmount,
    required this.orderStatus,
    required this.orderStatusStr,
    this.productLevel,
    required this.productLogo,
    required this.productName,
    required this.productSetCode,
    this.rejectTime,
    required this.remainingDays,
    required this.repaidAmount,
    required this.repayAmount,
    required this.repayDate,
    required this.repayDateStr,
    required this.sort,
    required this.term,
    required this.totalServiceDays,
    required this.updateTime,
  });

  // 用于获取订单状态文本
  String getOrderStatusText() {
    switch (orderStatus) {
      case 3:
        return "In the process of disbursement"; // 放款中
      case 4:
        return "Outstanding"; // 进件预下单
      case 5:
        return "Loan delivery failed"; // 放款失败未关闭
      case 6:
        return "Liquidated"; // 结清订单
      case 7:
        return "Exceptionally closed"; // 异常关闭
      case 12:
        return "In the process of disbursement"; //  在还款中
      case 20:
        return "Under review"; // 审核中
      case 22:
        return "Rejection of review"; // 审核拒绝
      default:
        return "Unknown status"; // 未知状态
    }
  }
}
