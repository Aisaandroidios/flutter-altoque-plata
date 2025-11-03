import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../basa/constant/request_headers.dart';
import '../basa/constant/api_urls.dart';
import '../common/snackBarHelper.dart';
import '../models/coupon_calc_data.dart';
import '../models/coupon_data.dart';

class CouponApiService {
  final Dio dio = Dio();

  Future<CouponListResponse?> getCouponListV2(
      BuildContext context, {
        List<String>? appOrderIds,
        String? couponType,
        List<String>? productCodes,
        int? repaymentType,}) async {
    try {
      final options = Options(headers: {...await RequestHeaders.commonAppJsonHeaders},);

      final response = await dio.post(
        '${ApiUrls.services}${ApiUrls.getCouponList}',
        options: options,
        data: {
          'appOrderIds': appOrderIds ?? [],
          'couponType': couponType ?? '',
          'productCodes': productCodes ?? [],
          'repaymentType': repaymentType ?? 0,
        },
      );

      if (response.statusCode == 200) {
        final couponData = CouponListResponseMapper.fromMap(response.data);
        if (couponData.code == 200) {
          return couponData;
        } else {
          SnackBarHelper.showSnackBar(
            couponData.msg.isNotEmpty ? couponData.msg : 'Error getting coupons',);
        }
      } else {
        SnackBarHelper.showErrorSnackBar( 'Error: Server error');
      }
    } catch (e) {
      SnackBarHelper.showErrorSnackBar( 'System error, please try again!');
    }
    return null;
  }

}