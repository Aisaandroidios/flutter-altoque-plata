import 'package:altoqueplata/pages/person_information_page.dart';
import 'package:altoqueplata/pages/privacy_page.dart';
import 'package:altoqueplata/pages/privacy_policy_web_view_page.dart';
import 'package:altoqueplata/pages/repayment_page.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../basa/constant/request_headers.dart';
import '../basa/constant/api_urls.dart';
import '../common/snackBarHelper.dart';
import '../common/contact_page.dart';
import '../common/userDataHelper.dart';
import '../models/repayment_data.dart';
import '../services/repayment_api_service.dart';
import 'bank_card_list_page.dart';
import 'history_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final Dio _dio = Dio();
  final RepaymentApiService _apiService = RepaymentApiService();
  Future<RepaymentResponse?>? _repaymentFuture;

  String _phone = '';
  int _level = 1;
  int _sex = 1;
  bool _isLoading = false;
  bool _isRepaymentVisible = false;

  static DateTime? _lastConfirmTime;

  static const Duration _cooldown = Duration(seconds: 5);

  static const String _phoneKey = 'cached_phone';
  static const String _sexKey = 'cached_sex';
  static const String _levelKey = 'cached_level';
  static const String _timestampKey = 'cached_timestamp';
  static const Duration _cacheDuration = Duration(days: 1);

  Future<void> _loadCachedData() async {
    final prefs = await SharedPreferences.getInstance();
    final cachedPhone = prefs.getString(_phoneKey);
    final cachedSex = prefs.getInt(_sexKey);
    final cachedLevel = prefs.getInt(_levelKey);
    final cachedTimestamp = prefs.getInt(_timestampKey);

    final currentPhone = await UserDataHelper.getPhoneNumber();

    setState(() {
      _phone = cachedPhone ?? '';
      _sex = cachedSex ?? 1;
      _level = cachedLevel ?? 1;
    });


    if (currentPhone != null && currentPhone != cachedPhone) {
      await _fetchUserInfo();
      setState(() {
        _repaymentFuture = _apiService.fetchRepaymentData(context);
      });
      _repaymentFuture!.then((response) {
        setState(() {
          _isRepaymentVisible = response != null && response.data!.isNotEmpty;
        });
      });
      return;
    }


    if (cachedTimestamp != null) {
      final lastCached = DateTime.fromMillisecondsSinceEpoch(cachedTimestamp);
      if (DateTime.now().difference(lastCached) < _cacheDuration) {
        return;
      }
    }

    await _fetchUserInfo();
  }

  @override
  void initState() {
    super.initState();
    _loadCachedData();
    _repaymentFuture = _apiService.fetchRepaymentData(context);
    _repaymentFuture!.then((response) {
      if (response != null && response.data!.isNotEmpty) {
        setState(() {
          _isRepaymentVisible = true;
        });
      } else {
        setState(() {
          _isRepaymentVisible = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _dio.close();
    _apiService.dispose();
    if (_repaymentFuture != null) {
      _apiService.dispose();
    }
    _phone = '';
    _level = 1;
    _sex = 1;
    _isLoading = false;
    _isRepaymentVisible = false;
    _lastConfirmTime = null;
    super.dispose();
  }


  Future<void> _fetchUserInfo() async {
    final now = DateTime.now();
    if (_lastConfirmTime != null && now.difference(_lastConfirmTime!) < _cooldown) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final headers = await RequestHeaders.commonAppXwwwFormHeaders;
      final response = await _dio.get(
        '${ApiUrls.services}${ApiUrls.getUserInformationUrl}',
        options: Options(headers: headers),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data["code"] == 200 && data["data"] != null) {
          final userData = data["data"];
          final newPhone = userData["phone"]?.toString() ?? '';
          final newSex = userData["sex"] ?? 1;
          final newLevel = userData["level"] ?? 1;

          setState(() {
            _phone = newPhone;
            _sex = newSex;
            _level = newLevel;
            _lastConfirmTime = now;
          });

          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_phoneKey, _phone);
          await prefs.setInt(_sexKey, _sex);
          await prefs.setInt(_levelKey, _level);
          await prefs.setInt(_timestampKey, now.millisecondsSinceEpoch);
        } else {
          SnackBarHelper.showSnackBar(
            data["msg"] ?? "Server error, please try again later.",
          );
        }
      } else {
        SnackBarHelper.showErrorSnackBar(
          "Server error, please try again later..",
        );
      }
    } catch (e) {
      // print('Error: $e');
      SnackBarHelper.showErrorSnackBar( "System error, please try again!");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  String _getAvatarAsset() {
    if (_sex == 0) {
      return 'assets/images/female.png';
    }
    return 'assets/images/man.png';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 16.0, top: 42.0),
              child: Row(
                children: [
                  Image.asset(
                    _isLoading
                        ? 'assets/images/ic_default_avatar.png'
                        : _getAvatarAsset(),
                    width: 60.0,
                    height: 60.0,
                  ),
                  const SizedBox(width: 16.0),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _phone.isNotEmpty ? _phone : '000000000',
                        style: const TextStyle(
                          fontSize: 18.0,
                          color: Color(0XFF274f6c),
                        ),
                      ),
                      // const SizedBox(height: 4.0),
                      // Text(
                      //   'LV$_level',
                      //   style: const TextStyle(
                      //     fontSize: 16.0,
                      //     color: Color(0XFFb3a500),
                      //   ),
                      // ),
                    ],
                  ),
                ],
              ),
            ),

            Visibility(
              visible: _isRepaymentVisible,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 16.0,
                ),
                child: Container(
                  height: 92.0,
                  decoration: BoxDecoration(
                    color: const Color(0xFF274f6c),
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Image.asset(
                          'assets/images/ic_warning.png',
                          width: 24.0,
                          height: 24.0,
                        ),
                      ),
                      const Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(left: 8.0),
                          child: Text(
                            'You have a loan outstanding, please repay it before the due date.',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12.0,
                            ),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const HistoryPage()),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10.0, vertical: 4.0),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(4.0),
                          ),
                          child: const Text(
                            'Refund now',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12.0,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4.0),
                    ],
                  ),
                ),
              ),
            ),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(context, '/history');
                    },
                    child: Container(
                      height: 50.0,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      child: Row(
                        children: [
                          Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Image.asset(
                              'assets/images/history.png',
                              width: 24.0,
                              height: 24.0,
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(left: 10.0),
                              child: Text(
                                'History',
                                style: TextStyle(
                                  fontSize: 14.0,
                                  color: Color(0XFF274f6c),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Image.asset(
                              'assets/images/ic_arrow_huise.png',
                              width: 24.0,
                              height: 12.0,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 8.0),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => ContactPage()),
                      );
                    },
                    child: Container(
                      height: 50.0,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      child: Row(
                        children: [
                          Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Image.asset(
                              'assets/images/service.png',
                              width: 24.0,
                              height: 24.0,
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(left: 10.0),
                              child: Text(
                                'Service',
                                style: TextStyle(
                                  fontSize: 14.0,
                                  color: Color(0XFF274f6c),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Image.asset(
                              'assets/images/ic_arrow_huise.png',
                              width: 24.0,
                              height: 12.0,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 8.0),
                  Visibility(
                    visible: false,
                    child: GestureDetector(
                      onTap: () {

                      },
                      child: Container(
                        height: 35.0,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16.0),
                        ),
                        child: Row(
                          children: [
                            Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Image.asset(
                                'assets/images/help.png',
                                width: 24.0,
                                height: 24.0,
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(left: 10.0),
                                child: Text(
                                  'help',
                                  style: TextStyle(
                                    fontSize: 14.0,
                                    color: Color(0xFF333333),
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Image.asset(
                                'assets/images/ic_arrow_huise.png',
                                width: 24.0,
                                height: 12.0,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // SizedBox(height: 8.0),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => PrivacyPolicyPage()),
                      );
                    },
                    child: Container(
                      height: 50.0,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      child: Row(
                        children: [
                          Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Image.asset(
                              'assets/images/privacy.png',
                              width: 24.0,
                              height: 24.0,
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(left: 10.0),
                              child: Text(
                                'Privacy Policy',
                                style: TextStyle(
                                  fontSize: 14.0,
                                  color: Color(0XFF274f6c),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Image.asset(
                              'assets/images/ic_arrow_huise.png',
                              width: 24.0,
                              height: 12.0,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 8.0),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PersonInformationPage(),
                        ),
                      );
                    },
                    child: Container(
                      height: 50.0,
                      decoration: BoxDecoration(
                        color: Colors.white, // Background color
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      child: Row(
                        children: [
                          Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Image.asset(
                              'assets/images/settings.png',
                              width: 22.0,
                              height: 22.0,
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(left: 10.0),
                              child: Text(
                                'Settings',
                                style: TextStyle(
                                  fontSize: 14.0,
                                  color: Color(0XFF274f6c),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Image.asset(
                              'assets/images/ic_arrow_huise.png',
                              width: 24.0,
                              height: 12.0,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
