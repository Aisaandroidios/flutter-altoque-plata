import 'dart:async';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import '../common/SnackBarHelper.dart';
import '../common/userDataHelper.dart';
import '../provider/app_state.dart';
import '../services/home_service.dart';

import '../utils/app_colors.dart';
import '../widgets/my_loading_dialog.dart';
import 'repayment_page.dart';
import 'first_home_page.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  final GlobalKey<RepaymentPageState> _repaymentPageKey = GlobalKey<RepaymentPageState>();
  final GlobalKey<FirstHomePageState> _firstHomePageKey = GlobalKey<FirstHomePageState>();
  final HomeConfigsService homeConfigsService = HomeConfigsService();
  bool _isLoading = false;
  late List<Widget> _pages;
  DateTime? _lastRefreshTime;

  @override
  void initState() {
    super.initState();
    _pages = [
      FirstHomePage(
        key: _firstHomePageKey,
        onNavigateToRepayment: () {
          setState(() {
            _selectedIndex = 1;
            _repaymentPageKey.currentState?.refreshData();
          });
        },
      ),
      RepaymentPage(key: _repaymentPageKey),
      const ProfilePage(),
    ];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final arguments = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (arguments != null && arguments.containsKey('selectedIndex')) {
        final newIndex = arguments['selectedIndex'] as int;
        if (newIndex >= 0 && newIndex < _pages.length) {
          setState(() {
            _selectedIndex = newIndex;
            if (_selectedIndex == 1) {
              _refreshWithCooldown(_repaymentPageKey.currentState?.refreshData);
            }
          });
        }
      }
    });
    _checkLoginStatus();
    _requestLocationPermission();
  }

  Future<void> _requestLocationPermission() async {
    var status = await Permission.location.status;
    if (status.isDenied) {
      status = await Permission.location.request();
      if (status.isGranted) {
        // Permission granted
      } else {
        _showPermissionDeniedDialog();
      }
    } else if (status.isPermanentlyDenied) {
      _showPermissionPermanentlyDeniedDialog();
    }
  }

  void _refreshWithCooldown(void Function()? refreshFunction) {
    final now = DateTime.now();
    if (_lastRefreshTime != null && now.difference(_lastRefreshTime!).inSeconds < 5) {
      return;
    }
    _lastRefreshTime = now;
    refreshFunction?.call();
  }

  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permission Request'),
        content: const Text('This app requires location permission to provide better service. Please grant permission.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _requestLocationPermission();
            },
            child: const Text('Request again'),
          ),
        ],
      ),
    );
  }

  void _showPermissionPermanentlyDeniedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permission Request'),
        content: const Text('Location permission has been permanently denied. Please enable it manually in settings.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  Future<void> _checkLoginStatus() async {
    setState(() => _isLoading = true);
    bool isLoggedIn = await UserDataHelper.isLoggedIn();
    if (!isLoggedIn) {
      Navigator.pushReplacementNamed(context, '/login');
    }
    setState(() => _isLoading = false);
  }

  Future<void> _fetchPopConfig() async {
    final response = await homeConfigsService.getPopConfig(2);
    if (response != null && response.code == 200 && response.data?.isPop == 1) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(response.data!.title),
            content: Text(response.data!.description),
            actions: [
              if (response.data!.cancelText.isNotEmpty)
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(response.data!.cancelText),
                ),
              if (response.data!.okText.isNotEmpty)
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(response.data!.okText),
                ),
            ],
          ),
        );
      }
    } else if (response != null && response.msg.isNotEmpty) {
      // if (mounted) SnackBarHelper.showSnackBar( response.msg);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    if (appState.fromWebView) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _fetchPopConfig();
        appState.setFromWebView(false);
      });
    }

    return Stack(
      children: [
        AbsorbPointer(
          absorbing: _isLoading,
          child: Scaffold(
            body: SafeArea(
              child: IndexedStack(
                index: _selectedIndex,
                children: _pages,
              ),
            ),
            bottomNavigationBar: BottomNavigationBar(
              currentIndex: _selectedIndex,
              onTap: (index) {
                setState(() {
                  _selectedIndex = index;
                  if (index == 0) {
                    _refreshWithCooldown(_firstHomePageKey.currentState?.refreshData);
                  } else if (index == 1) {
                    _refreshWithCooldown(_repaymentPageKey.currentState?.refreshData);
                  }
                });
              },
              items: [
                BottomNavigationBarItem(
                  icon: Image.asset(
                    'assets/images/ic_inicio_selected.png',
                    width: 33,
                    height: 33,
                    color: _selectedIndex == 0 ? AppColors.primaryColor : Colors.grey,
                  ),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Image.asset(
                    'assets/images/ic_huankuan_select.png',
                    width: 33,
                    height: 33,
                    color: _selectedIndex == 1 ? AppColors.primaryColor : Colors.grey,
                  ),
                  label: 'Refund',
                ),
                BottomNavigationBarItem(
                  icon: Image.asset(
                    'assets/images/ic_personal_select.png',
                    width: 33,
                    height: 33,
                    color: _selectedIndex == 2 ? AppColors.primaryColor : Colors.grey,
                  ),
                  label: 'Mine',
                ),
              ],
            ),
          ),
        ),
        if (_isLoading) const CouponLoadingDialog(),
      ],
    );
  }
}