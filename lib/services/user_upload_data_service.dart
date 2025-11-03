import 'package:altoqueplata/basa/constant/api_urls.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../basa/constant/request_headers.dart';
import '../models/submit_user_upload_data.dart';

class UserUploadDataService {
  final Dio _dio = Dio();

  Future<SubmitUserUploadDataResponse?> submitUserUploadData(SubmitUserUploadDataReq data) async {
    try {
      final options = Options(
        headers: await RequestHeaders.commonAppJsonHeaders,
      );

      final response = await _dio.post(
        '${ApiUrls.services}${ApiUrls.UPLOAD_DATA}',
        data: data.toMap(),
        options: options,
      );

      if (response.statusCode == 200) {
        return SubmitUserUploadDataResponseMapper.fromMap(response.data);
      }
      return null;
    } catch (e) {
      debugPrint('Error submitting user upload data: $e');
      return null;
    }
  }
}