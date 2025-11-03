import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../common/snackBarHelper.dart';
import '../models/ConfirmUserApplyAmountInfoReq.dart';
import '../models/LoanAmountConfirmResponse.dart';
import '../basa/constant/request_headers.dart';
import '../basa/constant/api_urls.dart';
import '../models/LoanApplyResponse.dart';

class LoanAmountConfirmApiService {
  final Dio dio = Dio();
  static DateTime? _lastConfirmTime;
  static const Duration _cooldown = Duration(seconds: 10);


  void dispose() {
    dio.close();
    _lastConfirmTime = null;
  }

  Future<LoanAmountConfirmResponse?> confirmLoanAmount(
      BuildContext context, ConfirmUserApplyAmountInfoReq requestData) async {
    try {
      final options = Options(
        headers: await RequestHeaders.commonAppJsonHeaders,
      );

      final response = await dio.post(
        '${ApiUrls.services}${ApiUrls.confirmUserApplyAmountUrl}',
        data: requestData.toJson(),
        options: options,
      );

      if (response.statusCode == 200) {
        final loanAmountConfirmData = LoanAmountConfirmResponseMapper.fromMap(response.data);
        if (loanAmountConfirmData.code == 200) {
          return loanAmountConfirmData;
        } else {
          SnackBarHelper.showSnackBar(
            loanAmountConfirmData.msg.isNotEmpty ? loanAmountConfirmData.msg : 'Error confirming loan amount',
          );
        }
      } else {
        SnackBarHelper.showErrorSnackBar( 'Error: Server error');
      }
    } catch (e) {
      SnackBarHelper.showErrorSnackBar( 'System error, please try again!');
    }
    return null;
  }

  Future<bool> removeAutoLoan(BuildContext context, {List<int>? appOrderIds,
    List<int>? appOrderStatus, List<String>? productCodes,}) async {
    try {
      final headers = await RequestHeaders.commonAppJsonHeaders;
      final options = Options(headers: headers);

      final body = {
        "appOrderIds": appOrderIds ?? [],
        "appOrderStatus": appOrderStatus ?? [],
        "productCodes": productCodes ?? [],
      };

      final response = await dio.post(
        '${ApiUrls.services}${ApiUrls.cancelAutoOrder}',
        data: body,
        options: options,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['code'] == 200) {
          return true;
        } else {
          SnackBarHelper.showErrorSnackBar( data['msg'] ?? 'Error');
        }
      } else {
        SnackBarHelper.showErrorSnackBar( 'Error: Server error');
      }
    } catch (e) {
      SnackBarHelper.showErrorSnackBar( 'System error, please try again!');
    }
    return false;
  }


  Future<LoanApplyResponse?> submitLoanRequest(BuildContext context, String jsonBody) async {
    final now = DateTime.now();
    if (_lastConfirmTime != null &&
        now.difference(_lastConfirmTime!) < _cooldown) {
      SnackBarHelper.showSnackBar( 'The operation is too frequent, please try again later.');
      return null;
    }
    _lastConfirmTime = now;
    try {
      final headers = await RequestHeaders.commonAppJsonHeaders;
      final options = Options(headers: headers);

      final response = await dio.post(
        '${ApiUrls.services}${ApiUrls. confirmOrderUrl}',
        data: jsonBody,
        options: options,
      );

      if (response.statusCode == 200) {
        final loanApplyResponse = LoanApplyResponseMapper.fromMap(response.data);
        if (loanApplyResponse.code == 200) {
          return loanApplyResponse;
        } else {
          SnackBarHelper.showErrorSnackBar(
            loanApplyResponse.msg.isNotEmpty ? loanApplyResponse.msg : 'Error confirming loan order',
          );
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
