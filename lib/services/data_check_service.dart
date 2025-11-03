import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../basa/constant/api_urls.dart';
import '../basa/constant/request_headers.dart';
import '../models/acquisition_progress.dart';
import '../models/upload_data_check.dart';
import '../common/snackBarHelper.dart';
import 'package:provider/provider.dart';
import '../provider/app_state.dart';

class DataCheckService {
  static Dio _dio = Dio();
  static GlobalKey<NavigatorState>? _navigatorKey;
  static DateTime? _lastConfirmTime;

  static void init(GlobalKey<NavigatorState> key) {
    _navigatorKey = key;
    _dio.interceptors.add(InterceptorsWrapper(
      onResponse: (response, handler) {
        if (response.data is Map<String, dynamic> && response.data['code'] == 401) {
          final context = _navigatorKey?.currentContext;
          if (context != null) {
            final appState = Provider.of<AppState>(context, listen: false);
            appState.logout();
            _navigatorKey?.currentState?.pushNamedAndRemoveUntil('/login', (Route<dynamic> route) => false);
          }
          return handler.reject(DioException(
            requestOptions: response.requestOptions,
            response: response,
            type: DioExceptionType.badResponse,
            error: 'Authentication failed',
          ));
        }
        return handler.next(response);
      },
      onError: (DioException e, ErrorInterceptorHandler handler) {
        final context = _navigatorKey?.currentContext;
        if (e.response?.statusCode == 401 && context != null) {
          final appState = Provider.of<AppState>(context, listen: false);
          appState.logout();
          _navigatorKey?.currentState?.pushNamedAndRemoveUntil('/login', (Route<dynamic> route) => false);
        } else if (context != null) {
          SnackBarHelper.showErrorSnackBar( _parseErrorMessage(e));
        }
        return handler.next(e);
      },
    ));
  }
  static void dispose() {

    _dio.close(force: true);
    _dio.interceptors.clear();
    _dio = Dio();
    _lastConfirmTime = null;
    _navigatorKey = null;
  }

  Future<UploadDataCheckResponse?> checkDataValidity({bool bypassCooldown = false}) async {
    try {
      if (!bypassCooldown && !_canRequest()) {
        return null;
      }
      final options = Options(
        headers: await RequestHeaders.commonAppXwwwFormHeaders,
        responseType: ResponseType.json,
        validateStatus: (status) => status != null && status < 500,
      );

      final response = await _dio.get(
        '${ApiUrls.services}${ApiUrls.CHECK_UPLOAD_VALID}',
        options: options,
      );

      if (response.statusCode == 200 && response.data != null) {
        _lastConfirmTime = DateTime.now();
        return UploadDataCheckResponseMapper.fromMap(response.data);
      } else {
        return null;
      }
    } on DioException catch (e) {
      print('Error checking data validity: $e');
      return null;
    } catch (e) {
      print('Unexpected error: $e');
      return null;
    }
  }


  static String _parseErrorMessage(DioException e) {
    if (e.response?.data is Map<String, dynamic> && e.response?.data['message'] != null) {
      return e.response!.data['message'].toString();
    }
    return e.message ?? 'Authentication failed';
  }


  static bool _canRequest() {
    if (_lastConfirmTime == null) return true;
    final now = DateTime.now();
    return now.difference(_lastConfirmTime!) >= const Duration(seconds: 5);
  }


  void cancelRequests() {
    _dio.close(force: true);
  }

  Future<AcquisitionProgressResponse?> checkAcquisitionProgress() async {
    try {
      final options = Options(headers: await RequestHeaders.commonAppXwwwFormHeaders);

      final response = await _dio.get(
        '${ApiUrls.services}${ApiUrls.getApplyRouter}',
        options: options,
      );

      if (response.statusCode == 200) {
        return AcquisitionProgressResponseMapper.fromMap(response.data);
      }
      return null;
    } catch (e) {
      print('Error checking acquisition progress: $e');
      return null;
    }
  }
}