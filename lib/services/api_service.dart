import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../common/snackBarHelper.dart';
import '../basa/constant/api_urls.dart';
import '../basa/constant/request_headers.dart';
import '../models/HomePageData.dart';
import 'dart:convert';
import 'package:provider/provider.dart';
import '../models/pop_dialog_config.dart';
import '../provider/app_state.dart';

class ApiService {
  static Dio dio = Dio();
  static GlobalKey<NavigatorState>? navigatorKey;
  static DateTime? _lastConfirmTime;
  static const Duration _cooldown = Duration(seconds: 5);

  static void init(GlobalKey<NavigatorState> key) {
    navigatorKey = key;
    dio.interceptors.add(
      InterceptorsWrapper(
        onResponse: (response, handler) {
          if (response.data is Map<String, dynamic> &&
              response.data['code'] == 401) {
            final appState = Provider.of<AppState>(
              navigatorKey!.currentContext!,
              listen: false,
            );
            appState.logout();
            navigatorKey!.currentState!.pushNamedAndRemoveUntil(
              '/login',
              (Route<dynamic> route) => false,
            );
            return handler.reject(
              DioException(
                requestOptions: response.requestOptions,
                response: response,
                type: DioExceptionType.badResponse,
                error: 'Authentication failed',
              ),
            );
          }
          return handler.next(response);
        },
        onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
          print('=== 请求头信息 ===');
          print("options.uri:${options.uri}");
          options.headers.forEach((key, value) {
            print('$key: $value');
          });
          print('=================');

          return handler.next(options);
        },
        onError: (DioException e, ErrorInterceptorHandler handler) {
          if (e.response?.statusCode == 401) {
            final appState = Provider.of<AppState>(
              navigatorKey!.currentContext!,
              listen: false,
            );
            appState.logout();
            navigatorKey!.currentState!.pushNamedAndRemoveUntil(
              '/login',
              (Route<dynamic> route) => false,
            );
          }
          return handler.next(e);
        },
      ),
    );
  }

  Future<HomePageData?> fetchHomePageData(BuildContext context) async {
    final now = DateTime.now();
    if (_lastConfirmTime != null &&
        now.difference(_lastConfirmTime!) < _cooldown) {
      return null;
    }

    try {
      final options = Options(
        headers: await RequestHeaders.commonAppXwwwFormHeaders,
      );

      final response = await dio.get(
        '${ApiUrls.services}${ApiUrls.getHomeV3}',
        options: options,
      );

      if (response.statusCode == 200) {
        final homePageData = HomePageDataMapper.fromMap(response.data);
        if (homePageData.code == 200) {
          return homePageData;
        } else {
          SnackBarHelper.showSnackBar(
            homePageData.msg.isNotEmpty
                ? homePageData.msg
                : 'Error fetching provinces and cities data',
          );
          return null;
        }
      } else {
        SnackBarHelper.showErrorSnackBar( 'Error: Server error');
        return null;
      }
    } catch (e) {
      SnackBarHelper.showErrorSnackBar(
        'System error, please try again!',
      );
      return null;
    }
  }

  Future<Map<String, dynamic>?> fetchAcquisitionProgress(
    BuildContext context,
  ) async {
    try {
      final options = Options(
        headers: await RequestHeaders.commonAppXwwwFormHeaders,
      );

      Response response = await dio.get(
        '${ApiUrls.services}${ApiUrls.getApplyRouter}',
        options: options,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['code'] == 200) {
          return data['data'];
        } else {
          SnackBarHelper.showErrorSnackBar( '${data['msg']}');
        }
      } else {
        SnackBarHelper.showErrorSnackBar( 'Error: Server error');
      }
    } catch (e) {
      SnackBarHelper.showErrorSnackBar(
        'System error, please try again!',
      );
    }
    return null;
  }

  static void dispose() {
    dio.close();
    dio.interceptors.clear();
    dio = Dio();
    _lastConfirmTime = null;
    navigatorKey = null;
  }

  Future<PopDialogResponse?> fetchPopDialogConfig(BuildContext context) async {
    try {
      final options = Options(
        headers: await RequestHeaders.commonAppJsonHeaders,
      );

      final response = await dio.get(
        '${ApiUrls.services}${ApiUrls.getRePopDialogConfig}?type=1',
        options: options,
      );

      if (response.statusCode == 200) {
        final popDialogConfig = PopDialogResponseMapper.fromMap(response.data);
        print("popDialogConfig response:$response");
        print("popDialogConfig :$popDialogConfig");
        return popDialogConfig;
      } else {
        SnackBarHelper.showErrorSnackBar( 'Error: Server error');
        return null;
      }
    } catch (e) {
      SnackBarHelper.showErrorSnackBar(
        'System error, please try again!',
      );
      return null;
    }
  }

  Future<Map<String, dynamic>?> fetchAcquisitionData(
    String processId,
    int step,
    BuildContext context,
  ) async {
    try {
      final options = Options(
        headers: await RequestHeaders.commonAppXwwwFormHeaders,
      );

      final queryParameters = {'processId': processId, 'step': step.toString()};

      Response response = await dio.get(
        '${ApiUrls.services}${ApiUrls.getKYCData}',
        queryParameters: queryParameters,
        options: options,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['code'] == 200) {
          return {
            'isAllowEdit': data['data']['isAllowEdit'],
            'stepInfos': data['data']['stepInfos'],
          };
        } else {
          SnackBarHelper.showErrorSnackBar(
            data['msg'] ?? 'System error, please try again!',
          );
        }
      } else {
        SnackBarHelper.showErrorSnackBar( 'Error: Server error');
      }
    } catch (e) {
      SnackBarHelper.showErrorSnackBar(
        'System error, please try again!',
      );
    }
    return null;
  }

  Future<Map<String, dynamic>?> fetchStepData(
    BuildContext context,
    int step,
    String processId,
  ) async {
    try {
      final options = Options(
        headers: await RequestHeaders.commonAppXwwwFormHeaders,
      );

      Response response = await dio.get(
        '${ApiUrls.services}${ApiUrls.getKYCData}',
        queryParameters: {'processId': processId, 'step': step},
        options: options,
      );

      if (response.statusCode == 200) {
        final data = response.data;

        if (data['code'] == 200) {
          return data['data']['stepInfos'] != null &&
                  data['data']['stepInfos'].isNotEmpty
              ? data['data']['stepInfos'][0]['jsonValue']
              : {};
        } else {
          SnackBarHelper.showErrorSnackBar( '${data['msg']}');
        }
      } else {
        SnackBarHelper.showErrorSnackBar( 'Error: Server error');
      }
    } catch (e) {
      SnackBarHelper.showErrorSnackBar(
        'System error, please try again!',
      );
    }
    return null;
  }

  Future<Map<String, dynamic>?> fetchProvincesCitiesArea(
    BuildContext context,
  ) async {
    try {
      final options = Options(
        headers: await RequestHeaders.commonAppXwwwFormHeaders,
      );

      Response response = await dio.get(
        '${ApiUrls.services}${ApiUrls.getPCADataUrl}',
        options: options,
      );
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['code'] == 200) {
          return data['data'];
        } else {
          SnackBarHelper.showErrorSnackBar(
            data['msg'] ?? 'System error, please try again!',
          );
        }
      } else {
        SnackBarHelper.showErrorSnackBar( 'Error: Server error');
      }
    } catch (e) {
      SnackBarHelper.showErrorSnackBar(
        'System error, please try again!',
      );
    }
    return null;
  }

}
