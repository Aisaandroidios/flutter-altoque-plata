import 'package:dart_mappable/dart_mappable.dart';

part 'face_recognition_response.mapper.dart';

@MappableClass()
class FaceRecognitionResponse with FaceRecognitionResponseMappable {
  final int code;
  final FaceRecognitionData? data;
  final String msg;

  FaceRecognitionResponse({
    required this.code,
    this.data,
    required this.msg,
  });
}

@MappableClass()
class FaceRecognitionData with FaceRecognitionDataMappable {
  final int isSuccess;

  FaceRecognitionData({
    required this.isSuccess,
  });
}