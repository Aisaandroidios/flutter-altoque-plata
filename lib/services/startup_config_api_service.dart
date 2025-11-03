import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../basa/constant/request_headers.dart';
import '../basa/constant/api_urls.dart';
import '../common/snackBarHelper.dart';
import '../models/startup_config_api.dart';

class StartupConfigApiService {
  final Dio dio = Dio();

  Future<StartupConfigResponse?> fetchStartupConfig(BuildContext context) async {
    try {
      final headers = await RequestHeaders.commonAppJsonHeaders;
      final response = await dio.post(
        '${ApiUrls.services}${ApiUrls.getAppSystemConfig}',
        options: Options(headers: headers),
      );

      if (response.statusCode == 200) {
        final configData = StartupConfigResponseMapper.fromMap(response.data);
        if (configData.code == 200) {
          return configData;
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