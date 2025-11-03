import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../basa/constant/request_headers.dart';
import '../basa/constant/api_urls.dart';
import '../common/snackBarHelper.dart';
import '../models/coupon_calc_data.dart';
import '../models/coupon_data.dart';
import '../models/post_coupon_calc_data.dart';

class CouponCalcApiService {
  final Dio dio = Dio();

  Future<OrderCustomerCouponResponse?> calculatePreLoanCoupon(
      BuildContext context, {
        List<int>? appOrderIds,
        List<int>? couponIds,
        List<String>? productCodes,
      }) async {
    try {
      final options = Options(
        headers: {
          ...await RequestHeaders.commonAppJsonHeaders,
        },
      );

      final response = await dio.post(
        '${ApiUrls.services}${ApiUrls.calculatedAmountaUrl}',
        options: options,
        data: {
          'appOrderIds': appOrderIds ?? [],
          'couponIds': couponIds ?? [],
          'productCodes': productCodes ?? [],
        },
      );

      if (response.statusCode == 200) {
        final couponCalcData = OrderCustomerCouponResponseMapper.fromMap(response.data);
        if (couponCalcData.code == 200) {
          return couponCalcData;
        } else {
          SnackBarHelper.showSnackBar(
            couponCalcData.msg.isNotEmpty ? couponCalcData.msg : 'Error calculating coupon amounts',
          );
        }
      } else {
        SnackBarHelper.showErrorSnackBar( 'Error: Server error');
      }
    } catch (e) {
      SnackBarHelper.showErrorSnackBar( 'System error, please try again!');
    }
    return null;
  }

  Future<PostLoanCouponResponse?> calculatePostLoanCoupon(
      BuildContext context, {
        List<String>? appOrderIds,
        List<int>? couponIds,
        List<String>? productCodes,
        List<int>? installmentId,
      }) async {
    try {
      final options = Options(
        headers: {
          ...await RequestHeaders.commonAppJsonHeaders,
        },
      );

      final response = await dio.post(
        '${ApiUrls.services}${ApiUrls.calculatePostAmount}',
        options: options,
        data: {
          'appOrderIds': appOrderIds ?? [],
          'couponIds': couponIds ?? [],
          'productCodes': productCodes ?? [],
          'installmentId':installmentId,
        },
      );

      if (response.statusCode == 200) {
        final couponCalcData = PostLoanCouponResponseMapper.fromMap(response.data);
        if (couponCalcData.code == 200) {
          return couponCalcData;
        } else {
          SnackBarHelper.showSnackBar(
            couponCalcData.msg.isNotEmpty ? couponCalcData.msg : 'Error calculating coupon amounts',
          );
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