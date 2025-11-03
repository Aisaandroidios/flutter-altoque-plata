import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../basa/constant/request_headers.dart';
import '../basa/constant/api_urls.dart';
import '../common/snackBarHelper.dart';
import '../models/bank_card_data.dart';

class BankCardApiService {
  final Dio dio = Dio();


  Future<BankCardListResponse?> queryUserBankCardList(BuildContext context) async {
    try {
      final options = Options(
        headers: await RequestHeaders.commonAppXwwwFormHeaders,
      );

      final response = await dio.get(
        '${ApiUrls.services}${ApiUrls.getBankCardListUrl}',
        options: options,
      );

      if (response.statusCode == 200) {
        final bankCardData = BankCardListResponseMapper.fromMap(response.data);
        if (bankCardData.code == 200) {
          return bankCardData;
        } else {
          SnackBarHelper.showSnackBar(
            bankCardData.msg.isNotEmpty ? bankCardData.msg : 'Error fetching bank cards',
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


  Future<bool> addBankCardInfo(BuildContext context, {
    required String bankCardNo,
    required String bankId,
    required String bankType,
  }) async {
    try {
      final options = Options(headers: await RequestHeaders.commonAppJsonHeaders);

      final postData = json.encode({
        "bankCardNo": bankCardNo,
        "bankId": bankId,
        "bankType": bankType,
      });
      final response = await dio.post(
        '${ApiUrls.services}${ApiUrls.addBankInfoUrl}',
        data: postData,
        options: options,
      );
      if (response.statusCode == 200 && response.data['code'] == 200) {
        return true;
      } else {
        SnackBarHelper.showSnackBar(
          response.data['msg'] != null && response.data['msg'].toString().isNotEmpty
              ? response.data['msg']
              : 'Error adding bank card',
        );
      }
    } catch (e) {
      print('Error:$e');
      SnackBarHelper.showErrorSnackBar( 'System error, please try again!');
    }
    return false;
  }


  Future<bool> setDefaultBankCard(BuildContext context, int cardId) async {
    try {
      final options = Options(
        headers: await RequestHeaders.commonAppJsonHeaders,
      );

      final response = await dio.post(
        '${ApiUrls.services}${ApiUrls.setDefaultBankCard}',
        data: {'id': cardId},
        options: options,
      );

      if (response.statusCode == 200 && response.data['code'] == 200) {
        return true;
      } else {
        SnackBarHelper.showSnackBar(
          response.data['msg'] != null && response.data['msg'].toString().isNotEmpty
              ? response.data['msg']
              : 'Error setting default card',
        );
      }
    } catch (e) {
      SnackBarHelper.showErrorSnackBar( 'System error, please try again!');
    }
    return false;
  }

  Future<bool> deleteBankCardInfo(BuildContext context, int cardId) async {
    try {
      final options = Options(
        headers: await RequestHeaders.commonAppJsonHeaders,
      );
      final response = await dio.post(
        '${ApiUrls.services}/api/user/acquisition/deleteBankCardInfo',
        data: {'id': cardId},
        options: options,
      );
      if (response.statusCode == 200 && response.data['code'] == 200) {
        return true;
      } else {
        SnackBarHelper.showSnackBar(
          response.data['msg'] != null && response.data['msg'].toString().isNotEmpty
              ? response.data['msg']
              : 'Error deleting bank card',
        );
      }
    } catch (e) {
      SnackBarHelper.showErrorSnackBar( 'System error, please try again!');
    }
    return false;
  }

  Future<bool> updateBankCardInfo(BuildContext context, {
        required String bankCardNo,
        required String bankId,
        required String bankType,
        required int id}) async {
    try {

      final options = Options(headers: await RequestHeaders.commonAppJsonHeaders);
      final response = await dio.post(
        '${ApiUrls.services}${ApiUrls.editBank}',
        data: {
          "bankCardNo": bankCardNo,
          "bankId": bankId,
          "bankType": bankType,
          "id": id,
        },
        options: options,
      );

      if (response.statusCode == 200 && response.data['code'] == 200) {
        return true;
      } else {
        SnackBarHelper.showSnackBar(
          response.data['msg'] != null && response.data['msg'].toString().isNotEmpty
              ? response.data['msg'] : 'Error updating bank card',
        );
      }
    } catch (e) {
      SnackBarHelper.showErrorSnackBar( 'System error, please try again!');
    }
    return false;
  }

}
