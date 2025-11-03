import 'package:altoqueplata/pages/license_page.dart';
import 'package:altoqueplata/pages/privacy_page.dart';
import 'package:altoqueplata/pages/repayment_all_submit_page.dart';
import 'package:altoqueplata/pages/bank_card_list_page.dart';
import 'package:altoqueplata/pages/first_home_page.dart';
import 'package:altoqueplata/pages/history_page.dart';
import 'package:altoqueplata/pages/kyc_step_page.dart';
import 'package:altoqueplata/pages/loan_confirmation_page.dart';
import 'package:altoqueplata/pages/loan_reject_page.dart';
import 'package:altoqueplata/pages/repayment_page.dart';
import 'package:altoqueplata/pages/terms_page.dart';
import 'package:altoqueplata/provider/app_state.dart';
import 'package:altoqueplata/services/api_service.dart';
import 'package:altoqueplata/services/data_check_service.dart';
import 'package:altoqueplata/services/data_reporting_thread.dart';
import 'package:altoqueplata/services/repayment_api_service.dart';
import 'package:altoqueplata/utils/app_colors.dart';
import 'package:altoqueplata/utils/apps_flyer_helper.dart';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:appsflyer_sdk/appsflyer_sdk.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:shared_preferences/shared_preferences.dart';
// import 'firebase_options.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';
import 'common/userDataHelper.dart';
import 'pages/login_page.dart';
import 'pages/home_page.dart';
import 'package:intl/intl.dart';

void main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  _initWebViewPlatform();
  // await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final initialRoute = await _determineInitialRoute();
  FlutterNativeSplash.remove();
  runApp(MyApp(initialRoute: initialRoute));
}

void _initWebViewPlatform() {
  if (!kIsWeb) {
    WebViewPlatform.instance = WebKitWebViewPlatform();
  }
}

Future<String> _determineInitialRoute() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final isFirstLaunch = prefs.getBool('isFirstLaunch') ?? true;
    if (isFirstLaunch) return '/license';
    final token = await UserDataHelper.getToken();
    if (token == null) return '/login';
    final dataCheckService = DataCheckService();
    final dataCheckResponse = await dataCheckService.checkDataValidity();
    if (dataCheckResponse == null || dataCheckResponse.code != 200) {
      await UserDataHelper.clearUserToken();
      return '/login';
    }
    final progressResponse = await dataCheckService.checkAcquisitionProgress();
    if (progressResponse == null || progressResponse.code != 200) {
      await UserDataHelper.clearUserToken();
      return '/login';
    }
    final filledStep = progressResponse.data!.filledStep;
    final totalStep = progressResponse.data!.totalStep;
    return filledStep < totalStep ? '/KYC' : '/home';
  } catch (_) {
    return '/login';
  }
}


class MyApp extends StatefulWidget {
  final String initialRoute;
  const MyApp({Key? key, required this.initialRoute}) : super(key: key);
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    AppsFlyerHelper.requestTrackingPermission();
    AppsFlyerHelper.afStart();
    WidgetsBinding.instance.addObserver(this);
    DataReportingThread().start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    DataReportingThread().stop();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.detached) {
      DataReportingThread().stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState(),
      child: MaterialApp(
        theme: ThemeData(
          scaffoldBackgroundColor: AppColors.white,
          bottomNavigationBarTheme: BottomNavigationBarThemeData(
            backgroundColor: AppColors.white,
          ),
        ),
        key: UniqueKey(),
        navigatorKey: _navigatorKey,
        // navigatorObservers: [
        //   FirebaseAnalyticsObserver(analytics: AnalyticsService.analytics),
        // ],
        locale: const Locale('en', ''),
        supportedLocales: const [Locale('en', '')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        debugShowCheckedModeBanner: false,
        initialRoute: widget.initialRoute,
        routes: {
          '/license': (_) => MyLicensePage(),
          '/privacy': (_) => PrivacyPage(),
          '/login': (_) => LoginPage(),
          '/home': (_) => HomePage(),
          '/KYC': (_) => KycStepPage(),
          '/reject': (_) => LoanRejectPage(),
          '/bankCL': (_) => BankCardListPage(),
          '/history': (_) => HistoryPage(),
          '/repayment': (context) => RepaymentPage(),
        },
        builder: (context, child) {
          ApiService.init(_navigatorKey);
          return child!;
        },
      ),
    );
  }
}