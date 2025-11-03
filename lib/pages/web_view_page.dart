import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:provider/provider.dart';
import '../provider/app_state.dart';
import '../utils/app_colors.dart';

class WebViewPage extends StatefulWidget {
  final String url;

  const WebViewPage({Key? key, required this.url}) : super(key: key);

  @override
  State<WebViewPage> createState() => _WebViewPageState();
}

class _WebViewPageState extends State<WebViewPage> with TickerProviderStateMixin {
  late final WebViewController webViewController;
  late final AnimationController _animationController;
  double progress = 0;
  String? errorMessage;

  bool _isInitialLoad = true;
  bool canGoBack = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );
    _animationController.repeat();

    webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.transparent)
      ..addJavaScriptChannel(
        'quickSave',
        onMessageReceived: (JavaScriptMessage message) {
          final appState = Provider.of<AppState>(context, listen: false);
          switch (message.message) {
            case 'goBakHome':
              appState.setFromWebView(true);
              Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
              break;
            case 'finish':
              appState.setFromWebView(true);
              Navigator.pop(context);
              break;
            default:
              print('quickSave: Unsupported message: ${message.message}');
          }
        },
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progressValue) {
            if (_isInitialLoad) {
              setState(() {
                progress = progressValue / 100;
              });
              if (progressValue == 100) {
                _animationController.stop();
              }
            }
          },
          onPageStarted: (String url) {
            setState(() {
              errorMessage = null;
              if (_isInitialLoad) {
                progress = 0;
                _animationController.repeat();
              }
            });
            webViewController.canGoBack().then((value) {
              setState(() {
                canGoBack = value;
              });
            });
          },
          onPageFinished: (String url) {
            if (_isInitialLoad && url == widget.url) {
              setState(() {
                progress = 1.0;
                _animationController.stop();
                _isInitialLoad = false;
              });
            }
            webViewController.runJavaScript("""
              window.quickSave = window.quickSave || {};
              window.quickSave.goBakHome = function() {
                quickSave.postMessage('goBakHome');
              };
              window.quickSave.finish = function() {
                quickSave.postMessage('finish');
              };
            """);
          },
          onWebResourceError: (WebResourceError error) {
            setState(() {
              errorMessage = "The page could not be loaded: ${error.description}";
              _animationController.stop();
              _isInitialLoad = false;
            });
          },
          onNavigationRequest: (NavigationRequest request) {
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url)).catchError((e) {
        setState(() {
          errorMessage = "Error loading: $e";
          _animationController.stop();
          _isInitialLoad = false;
        });
      });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context, listen: false);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Repayment",
          style: TextStyle(color: Colors.white, fontSize: 20),
        ),
        backgroundColor: AppColors.primaryColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () async {
            if (await webViewController.canGoBack()) {
              webViewController.goBack();
            } else {
              final appState = Provider.of<AppState>(context, listen: false);
              appState.setFromWebView(true);
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/home', (route) => false,
                arguments: {'selectedIndex': 1},
              );
            }
          },
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4.0),
          child: _isInitialLoad && progress < 1.0
              ? LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.white24,
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
          )
              : const SizedBox.shrink(),
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: webViewController),
          if (_isInitialLoad && progress < 1.0 && errorMessage == null)
            Center(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RotationTransition(
                      turns: Tween(begin: 0.0, end: 1.0)
                          .animate(_animationController),
                      child: const Icon(
                        Icons.refresh,
                        color: Colors.white,
                        size: 40,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "Loading progress ${(progress * 100).toInt()}%",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
