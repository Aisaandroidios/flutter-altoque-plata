import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../basa/constant/request_headers.dart';
import '../basa/constant/api_urls.dart';
import '../common/snackBarHelper.dart';
import '../models/repayment_result.dart';

class RepaymentPaymentApiService {
  final Dio dio = Dio();

  Future<RepaymentResultResponse?> generateRepaymentUrl(
      BuildContext context, {
        required List<Allocation> allocations,
        List<int> couponIds = const [],
        required int orderType,
        required num originalTotalRepayAmount,
        required num repayAmount,
      }) async {
    try {
      final headers = await RequestHeaders.commonAppJsonHeaders;
      final options = Options(headers: headers);
      final data = {
        "allocations": allocations.map((a) => a.toJson()).toList(),
        "couponIds": couponIds,
        "orderType": orderType,
        "originalTotalRepayAmount": originalTotalRepayAmount,
        "repayAmount": repayAmount,
      };

      final response = await dio.post(
        '${ApiUrls.services}${ApiUrls.generatesUrl}',
        options: options,
        data: data,
      );


      // if (response.statusCode == 200) {
      //   final result = RepaymentResultResponseMapper.fromMap(response.data);
      //   return result;
      if (response.statusCode == 200 && response.data["code"] == 200) {
        final result = RepaymentResultResponseMapper.fromMap(response.data);
        return result;
      } else {
        SnackBarHelper.showSnackBar( response.data["msg"] ?? "Error");
      }
    } catch (e) {
      SnackBarHelper.showErrorSnackBar( "System error, please try again!");
    }
    return null;
  }
}

class Allocation {
  final num allocationAmount;
  final String appOrderId;
  final int installmentId;

  Allocation({
    required this.allocationAmount,
    required this.appOrderId,
    required this.installmentId,
  });

  Map<String, dynamic> toJson() => {
    "allocationAmount": allocationAmount,
    "appOrderId": appOrderId,
    "installmentId": installmentId,
  };
}
