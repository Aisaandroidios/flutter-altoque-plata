import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:altoqueplata/utils/app_colors.dart';

class SnackBarHelper {
  static void showSnackBar(String message, {Duration duration = const Duration(seconds: 3),}) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.TOP,
      backgroundColor: AppColors.success.withOpacity(0.9),
      textColor: Colors.white,
    );
  }

  static void showErrorSnackBar(String message, {Duration duration = const Duration(seconds: 3),}) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.TOP,
      backgroundColor: AppColors.error,
      textColor: Colors.white,
    );
  }

}
