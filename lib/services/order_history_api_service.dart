import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../basa/constant/request_headers.dart';
import '../basa/constant/api_urls.dart';
import '../common/snackBarHelper.dart';
import '../models/history_order_data.dart';
import '../models/settled_contract_data.dart';

class OrderHistoryApiService {
  final Dio dio = Dio();

  Future<List<OrderHistoryItem>?> fetchOrderHistory(
      BuildContext context, {
        List<int>? statusList,
      }) async {
    try {
      final headers = await RequestHeaders.commonAppJsonHeaders;
      final options = Options(headers: headers);
      final body = {
        "statusList": statusList ?? [],
      };

      final response = await dio.post(
        '${ApiUrls.services}${ApiUrls.userRepayment}',
        options: options,
        data: body,
      );

      if (response.statusCode == 200 && response.data["code"] == 200) {
        final historyResponse = OrderHistoryResponseMapper.fromMap(response.data);
        print("historyResponse:$historyResponse");
        return historyResponse.data;
      } else {
        SnackBarHelper.showSnackBar( response.data["msg"] ?? "Error getting order history");
        return [];
      }
    } catch (e) {
      SnackBarHelper.showErrorSnackBar( 'System error, please try again!');
      return [];
    }
  }

  Future<SettledContractData?> checkoutOderRequest(int pageIndex) async {
    try {
      final headers = await RequestHeaders.commonAppJsonHeaders;
      final options = Options(headers: headers);

      final response = await dio.get(
        '${ApiUrls.services}${ApiUrls.getSettledOrderList}',
        queryParameters: {'pageIndex': pageIndex},
        options: options,
      );
      if (response.statusCode == 200 && response.data["code"] == 200) {
        final settledResponse = SettledContractResponseMapper.fromMap(response.data);
        return settledResponse.data;
      } else {
        debugPrint("CheckoutOrderRequest error: ${response.data["msg"]}");
        return null;
      }
    } catch (e) {
      debugPrint("CheckoutOrderRequest exception: $e");
      return null;
    }
  }

  Future<bool> removeLoanCountDown(BuildContext context, String appOrderId) async {
    try {
      final headers = await RequestHeaders.commonAppJsonHeaders;
      final options = Options(headers: headers);

      final body = {
        "appOrderIds": [appOrderId],
      };

      final response = await dio.post(
        '${ApiUrls.services}${ApiUrls.removeCountDownTime}',
        data: body,
        options: options,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['code'] == 200) {
          return true;
        } else {
          SnackBarHelper.showSnackBar( data['msg'] ?? 'Cancel failed');
        }
      } else {
        SnackBarHelper.showErrorSnackBar( 'Server error');
      }
    } catch (e) {
      SnackBarHelper.showErrorSnackBar( 'System error, please try again!');
    }
    return false;
  }
}
