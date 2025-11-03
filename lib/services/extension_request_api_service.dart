import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import '../basa/constant/request_headers.dart';
import '../basa/constant/api_urls.dart';
import '../common/snackBarHelper.dart';
import '../models/extension_info.dart';

class ExtensionRequestApiService {
  final Dio dio = Dio();

  Future<ExtensionInfoResponse?> applyExtension(
      BuildContext context, {required int installmentId,List<int>? couponIds})
  async {
    try {
      final headers = await RequestHeaders.commonAppJsonHeaders;
      final options = Options(headers: headers);

      final data = {
        "couponIds":couponIds ?? [],
        // "iblegy": 0,
        "installmentId": installmentId,
        // "noitsj": []
      };

      final response = await dio.post(
        '${ApiUrls.services}${ApiUrls.applyExtensionUrl}',
        options: options,
        data: data,
      );

      if (response.statusCode == 200 && response.data["code"] == 200) {
        final extensionInfoResponse = ExtensionInfoResponseMapper.fromMap(response.data);
        return extensionInfoResponse;
      } else {
        SnackBarHelper.showSnackBar( response.data["msg"] ?? "Error");
        return null;
      }
    } catch (e) {
      SnackBarHelper.showErrorSnackBar( "System error, please try again!");
      print("Extension apply error: $e");
      return null;
    }
  }
}
