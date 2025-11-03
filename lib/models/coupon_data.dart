import 'package:dart_mappable/dart_mappable.dart';

part 'coupon_data.mapper.dart';

@MappableClass()
class CouponListResponse with CouponListResponseMappable {
  final int code;
  final CouponListData? data;
  final String msg;

  CouponListResponse({
    required this.code,
    this.data,
    required this.msg,
  });
}

@MappableClass()
class CouponListData with CouponListDataMappable {
  final List<CouponInfo> coupons;
  final int showCouponCard;

  CouponListData({
    required this.coupons,
    required this.showCouponCard,
  });
}

@MappableClass()
class CouponInfo with CouponInfoMappable {
  final int couponId;
  final String description;
  final int discountType;
  final double discountValue;
  final double maxDiscountValue;
  final double minDiscountValue;
  final int repaymentType;
  final int status;
  final String summary;
  final String title;
  final String type;
  final int validFrom;
  final int validTo;

  CouponInfo({
    required this.couponId,
    required this.description,
    required this.discountType,
    required this.discountValue,
    required this.maxDiscountValue,
    required this.minDiscountValue,
    required this.repaymentType,
    required this.status,
    required this.summary,
    required this.title,
    required this.type,
    required this.validFrom,
    required this.validTo,
  });
}