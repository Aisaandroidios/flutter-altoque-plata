import 'dart:io';

import 'package:altoqueplata/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:permission_handler/permission_handler.dart' as AppSettings;
import 'package:webview_flutter/webview_flutter.dart';
import '../basa/constant/main_constant.dart';

class PrivacyPage extends StatefulWidget {
  const PrivacyPage({Key? key}) : super(key: key);

  @override
  _PrivacyPageState createState() => _PrivacyPageState();
}

class _PrivacyPageState extends State<PrivacyPage> {

  static const double dp10 = 10.0;
  static const double dp11 = 11.0;
  static const double dp16 = 16.0;
  static const double dp20 = 20.0;
  static const double dp25 = 25.0;
  static const double dp3 = 3.0;
  static const double dp6 = 6.0;
  static const double dp22 = 22.0;
  static const double dp46 = 46.0;
  static const double sp16 = 16.0;

  bool _isLoading = true;
  late WebViewController _webViewController;

  @override
  void initState() {
    super.initState();
    _initWebView();
    _requestGpsPermission();
  }

  @override
  void dispose() {
    _webViewController = WebViewController();
    _webViewController.clearCache();
    _isLoading = false;
    super.dispose();
  }

  void _initWebView() {
    _webViewController =
        WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setNavigationDelegate(
            NavigationDelegate(
              onPageStarted: (String url) {
                setState(() {
                  _isLoading = true;
                });
              },
              onPageFinished: (String url) {
                setState(() {
                  _isLoading = false;
                });
              },
            ),
          )
          ..loadRequest(Uri.parse(Constant.URL_PRIVACY_POLICY));
  }

  Future<void> _requestGpsPermission() async {
    final status = await Permission.location.request();
    if (status.isGranted) {
      debugPrint('GPS permission granted');
    } else {
      debugPrint('GPS permission denied');
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Location permit required'),
            content: const Text('We need location access to continue. Please enable permission.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () async {
                  AppSettings.openAppSettings();
                  Navigator.of(context).pop();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        );
      }
    }
  }

  void _onAgreePressed() {
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        final shouldExit = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Exit the application'),
            content: const Text('Are you sure you want to log out?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Go out'),
              ),
            ],
          ),
        );
        return shouldExit ?? false;
      },
      child: Scaffold(
        backgroundColor: AppColors.white,
        appBar: AppBar(
          title: const Text(
            'Privacy Policy',
            style: TextStyle(color: Colors.white, fontSize: 20),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () async {
              final shouldExit = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Exit the application'),
                  content: const Text('Are you sure you want to log out?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      child: const Text('Go out'),
                    ),
                  ],
                ),
              );
              if (shouldExit ?? false) {
                exit(0);
              }
            },
          ),
          backgroundColor: AppColors.primaryColor,
        ),
        body:SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(top: dp10),
                  decoration: const BoxDecoration(
                    color: AppColors.whiteBgColor,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                  ),
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(dp11, dp11, dp11, dp20),
                    padding: const EdgeInsets.symmetric(horizontal: dp10),
                    decoration: BoxDecoration(
                      color: AppColors.whiteBgColor,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // WebView 和 ProgressBar
                        Expanded(
                          child: Container(
                            margin: const EdgeInsets.only(top: 5),
                            child: Stack(
                              children: [
                                WebViewWidget(controller: _webViewController),
                                if (_isLoading)
                                  const Center(
                                    child: CircularProgressIndicator(
                                      color: AppColors.progressBarColor,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              Container(
                margin: const EdgeInsets.fromLTRB(dp20, 0, dp20, 0),
                height: dp46,
                child: ElevatedButton(
                  onPressed: _onAgreePressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    foregroundColor: AppColors.buttonTextColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    minimumSize: const Size(double.infinity, dp46),
                  ),
                  child: Text(
                    Constant.agreeButtonText,
                    style: const TextStyle(fontSize: sp16),
                  ),
                ),
              ),
              SizedBox(
                height: dp46,
                width: double.infinity,
                child: TextButton(
                  onPressed: () async {
                    final shouldExit = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Exit the application'),
                        content: const Text('Are you sure you want to log out?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(true),
                            child: const Text('Go out'),
                          ),
                        ],
                      ),
                    );
                    if (shouldExit ?? false) {
                      exit(0);
                    }
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primaryColor,
                    minimumSize: const Size(double.infinity, dp46),
                  ),
                  child: Text(
                    'Rejection',
                    style: const TextStyle(fontSize: sp16, color: AppColors.primaryColor),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
