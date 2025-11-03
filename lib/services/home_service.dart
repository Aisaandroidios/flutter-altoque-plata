import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import '../basa/constant/request_headers.dart';
import '../basa/constant/api_urls.dart';
import '../common/snackBarHelper.dart';
import '../models/loan_reject_info_response.dart';
import '../models/pop_config.dart';

class HomeConfigsService {
  final Dio dio = Dio();
  int _lastRequestTimestamp = 0;
  final int _requestCooldown = 3000;

  Future<LoanRejectInfoResponse?> fetchRejectInfo(BuildContext context) async {
    try {
      final headers = await RequestHeaders.commonAppJsonHeaders;
      final options = Options(headers: headers);

      final response = await dio.get(
        '${ApiUrls.services}${ApiUrls.rejectInfoUrl}',
        options: options,
      );

      if (response.statusCode == 200 && response.data["code"] == 200) {
        final loanRejectInfoResponse = LoanRejectInfoResponseMapper.fromMap(response.data);
        return loanRejectInfoResponse;
      } else {
        SnackBarHelper.showErrorSnackBar( response.data["msg"] ?? "Error");
        return null;
      }
    } catch (e) {
      SnackBarHelper.showErrorSnackBar( "System error, please try again!");
      print("Error: $e");
      return null;
    }
  }


  Future<PopConfigResponse?> getPopConfig(int? type) async {
    final currentTimestamp = DateTime.now().millisecondsSinceEpoch;

    if (currentTimestamp - _lastRequestTimestamp < _requestCooldown) {
      return null;
    }

    try {
      _lastRequestTimestamp = currentTimestamp;

      final headers = await RequestHeaders.commonAppXwwwFormHeaders;
      final options = Options(headers: headers);

      final queryParameters = <String, dynamic>{};
      if (type != null) queryParameters['type'] = type;

      final response = await dio.get(
        '${ApiUrls.services}${ApiUrls.getPopDialogConfig}',
        queryParameters: queryParameters,
        options: options,
      );

      if (response.statusCode == 200 && response.data['code'] == 200) {
        return PopConfigResponseMapper.fromJson(response.data);
      } else {
        print('Error: ${response.data['msg']}');
      }
    } catch (e) {
      print('Exception: $e');
    }

    return null;
  }
}
