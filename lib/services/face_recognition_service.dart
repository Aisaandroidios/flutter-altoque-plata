import 'package:dio/dio.dart';
import '../basa/constant/api_urls.dart';
import '../basa/constant/request_headers.dart';
import '../models/face_recognition_response.dart';


class FaceRecognitionService {
  final Dio _dio = Dio();

  Future<FaceRecognitionResponse?> checkFaceRecognition({
    required bool isUpdate,
    required MultipartFile file,
    required String processId,
    required String step,
    // String? latitude,
    // String? livenessId,
    // String? longitude,
    // String? wifi,
    // String? advId,
    // String? deviceId,
    // String? token,
  }) async {
    try {
      final formData = FormData.fromMap({
        'multipartFile': file,
        'isUpdate': isUpdate ? '1' : '0',
        'processId': processId,
        'step': step,
        // if (latitude != null) 'latitude': latitude,
        // if (livenessId != null) 'livenessId': livenessId,
        // if (longitude != null) 'longitude': longitude,
        // if (wifi != null) 'wifi': wifi,
      });

      final headers = await RequestHeaders.commonAppXwwwFormHeaders;
      // headers.addAll({
      //   if (advId != null) 'advId': advId,
      //   if (deviceId != null) 'deviceId': deviceId,
      //   if (token != null) 'token': token,
      // });

      final options = Options(headers: headers);

      final response = await _dio.post(
        '${ApiUrls.services}${ApiUrls.faceCompareUrl}',
        data: formData,
        options: options,
      );

      if (response.statusCode == 200) {
        return FaceRecognitionResponseMapper.fromMap(response.data);
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}