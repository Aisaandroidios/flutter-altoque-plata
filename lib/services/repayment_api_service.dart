import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import '../basa/constant/request_headers.dart';
import '../basa/constant/api_urls.dart';
import '../common/snackBarHelper.dart';
import '../models/repayment_data.dart';


class RepaymentApiService {
  final Dio dio = Dio();
  static DateTime? _lastConfirmTime;
  static const Duration _cooldown = Duration(seconds: 5);

  void dispose() {
    dio.close();
    _lastConfirmTime = null;
  }

  Future<RepaymentResponse?> fetchRepaymentData(BuildContext context) async {
    final now = DateTime.now();
    if (_lastConfirmTime != null &&
        now.difference(_lastConfirmTime!) < _cooldown) {
      // SnackBarHelper.showSnackBar( 'The operation is too frequent, please try again later.');
      return null;
    }

    _lastConfirmTime = now;
    try {
      final headers = await RequestHeaders.commonAppJsonHeaders;
      final options = Options(headers: headers);
      final data = {"statusList": ["4"]};

      final response = await dio.post(
          '${ApiUrls.services}${ApiUrls.userRepayment}',
          options: options,
          data: data);

      if (response.statusCode == 200 && response.data["code"] == 200) {
        final repaymentResponse = RepaymentResponseMapper.fromMap(
            response.data);
        return repaymentResponse;
      } else {
        SnackBarHelper.showSnackBar(response.data["msg"] ?? "Error");
        return null;
      }
    } catch (e) {
      SnackBarHelper.showErrorSnackBar('System error, please try again!');
      return null;
    }
  }
}
