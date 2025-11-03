import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import '../basa/constant/request_headers.dart';
import '../basa/constant/api_urls.dart';
import '../common/snackBarHelper.dart';
import '../models/bill_details.dart';

class RepaymentSubmitApiService {
  final Dio dio = Dio();

  Future<BillDetailsResponse?> fetchBillDetails(BuildContext context, List<String> orderIds)
  async {
    try {
      final headers = await RequestHeaders.commonAppJsonHeaders;
      final options = Options(headers: headers);
      final data = {"appOrderIds": orderIds};

      final response = await dio.post(
        '${ApiUrls.services}${ApiUrls.billDetail}',
        options: options,
        data: data,
      );

      if (response.statusCode == 200 && response.data["code"] == 200) {
        final billDetailsResponse = BillDetailsResponseMapper.fromMap(response.data);
        return billDetailsResponse;
      } else {
        SnackBarHelper.showSnackBar( response.data["msg"] ?? "Error");
        return null;
      }
    } catch (e) {
      SnackBarHelper.showErrorSnackBar( "System error, please try again!");
      return null;
    }
  }
}
