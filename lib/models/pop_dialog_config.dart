import 'package:dart_mappable/dart_mappable.dart';

part 'pop_dialog_config.mapper.dart';

@MappableClass()
class PopDialogResponse with PopDialogResponseMappable {
  final int? code;
  final PopDialogData? data;
  final String? msg;

  PopDialogResponse({
    this.code,
    this.data,
    this.msg,
  });
}

@MappableClass()
class PopDialogData with PopDialogDataMappable {
  final int isPop;
  final String okText;
  final String cancelText;
  final String title;
  final String description;
  final Config config;
  final int rate;

  PopDialogData({
    required this.isPop,
    required this.okText,
    required this.cancelText,
    required this.title,
    required this.description,
    required this.config,
    required this.rate,
  });
}

@MappableClass()
class Config with ConfigMappable {
  final int score;
  final int isShowEmail;

  Config({
    required this.score,
    required this.isShowEmail,
  });
}