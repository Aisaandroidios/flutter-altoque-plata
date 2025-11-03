import 'package:dart_mappable/dart_mappable.dart';

part 'pop_config.mapper.dart';

@MappableClass()
class PopConfigResponse with PopConfigResponseMappable {
  final int code;
  final PopConfigData? data;
  final String msg;

  PopConfigResponse({
    required this.code,
    this.data,
    required this.msg,
  });
}

@MappableClass()
class PopConfigData with PopConfigDataMappable {
  final String cancelText;
  final Map<String, dynamic> config;
  final String description;
  final int isPop;
  final String okText;
  final int rate;
  final String title;

  PopConfigData({
    required this.cancelText,
    required this.config,
    required this.description,
    required this.isPop,
    required this.okText,
    required this.rate,
    required this.title,
  });
}