import 'package:altoqueplata/utils/md5.dart';
import 'dart:convert';
import 'package:altoqueplata/basa/constant/request_headers.dart';
import 'package:altoqueplata/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import '../basa/constant/main_constant.dart';
import '../common/snackBarHelper.dart';
import '../common/userDataHelper.dart';
import '../common/contact_page.dart';
import '../basa/constant/api_urls.dart';
import '../provider/app_state.dart';
import '../services/data_check_service.dart';
import '../utils/apps_flyer_helper.dart';
import '../utils/validators.dart';
import '../widgets/my_loading_dialog.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController otpController = TextEditingController();
  // bool isAgreed = false;
  bool isOtpSent = false;
  bool isOtpSending = false;
  bool isLoading = false;
  bool isSendingOtp = false;
  String phoneNumber = '';
  String countryCode = '233';
  String otpCountdown = '  Retrieve OTP  ';
  late Timer _otpTimer;
  int _otpCountdownTime = 60;
  final Dio dio = Dio();
  final DataCheckService _dataCheckService = DataCheckService();

  @override
  void initState() {
    super.initState();
    _loadPhoneNumber();
    phoneController.addListener(_handlePhoneNumberChange);
  }

  @override
  void dispose() {
    _otpTimer.cancel();
    phoneController.removeListener(_handlePhoneNumberChange);
    phoneController.dispose();
    otpController.dispose();
    dio.close();
    DataCheckService.dispose();
    _otpCountdownTime = 60;
    isOtpSent = false;
    isOtpSending = false;
    isLoading = false;
    isSendingOtp = false;
    phoneNumber = '';
    otpCountdown = ' Retrieve OTP ';
    super.dispose();
  }

  Future<void> _loadPhoneNumber() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isFirstLaunch', false);
    String? savedPhoneNumber = await UserDataHelper.getPhoneNumber();
    if (savedPhoneNumber != null && savedPhoneNumber.isNotEmpty) {
      phoneController.text = savedPhoneNumber;
    }
  }


  void _handlePhoneNumberChange() {
    final newPhoneNumber = phoneController.text.trim();
    if (newPhoneNumber != phoneNumber && isOtpSending) {
      setState(() {
        isOtpSending = false;
        otpCountdown = 'Retrieve OTP';
        _otpTimer.cancel();
      });
      phoneNumber = newPhoneNumber;
    } else if (newPhoneNumber != phoneNumber) {
      phoneNumber = newPhoneNumber;
    }
  }

  Future<void> _registerOrLogin(BuildContext context) async {
    if (isLoading) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const CouponLoadingDialog(),
    );
    final String otp = otpController.text.trim();
    final String phoneNumber = phoneController.text.trim();

    if (phoneNumber.isEmpty || otp.isEmpty) {
      Navigator.of(context).pop();
      SnackBarHelper.showSnackBar(
        "Please enter the phone number and the OTP code.",
      );
      setState(() {
        isLoading = false;
      });
      return;
    }
    if (!Validators.isValidPhoneNumber(phoneNumber)) {
      Navigator.of(context).pop();
      SnackBarHelper.showErrorSnackBar(
        "Invalid phone number. It must have 9 digits.",
      );
      setState(() {
        isLoading = false;
      });
      return;
    }

    AppsFlyerHelper.eventOtpApply();

    final options = Options(
      headers: await RequestHeaders.commonNoTokenAppJsonHeaders,
    );

    try {
      String encryptedRequestData = json.encode({
        'authCode': otp,
        'onlyLogin': 0,
        'phone': '$countryCode|$phoneNumber',
      });

      Response response = await dio.post(
        '${ApiUrls.services}${ApiUrls.loginOrRegister}',
        data: encryptedRequestData,
        options: options,
      );

      if (response.statusCode == 200) {
        final data = response.data;

        if (data['code'] == 200) {

          final userData = data['data'];
          await UserDataHelper.saveUserData(
            phoneNumber,
            userData['token'],
            userData['userId'],
            userData['cacheData'],
          );
          AppsFlyerHelper.setCustomerUserId(Md5.stringToMd5('$countryCode|$phoneNumber'));
          if (userData['isFirstRegister'] == 1) {
            AppsFlyerHelper.eventRegisterSuccess();
          }
          if (userData['isAuditAccount'] == 1) {
            SnackBarHelper.showSnackBar(
              "Your account is under review. Please contact support.",
            );
            if (mounted) {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (context) => ContactPage()));
            }
          } else {
            final progressResponse =
                await _dataCheckService.checkAcquisitionProgress();
            if (progressResponse == null || progressResponse.code != 200) {
              SnackBarHelper.showErrorSnackBar(
                progressResponse?.msg ?? "Unknown error",
              );
              Navigator.of(context).pop();
              return;
            }
            if (mounted) {
              final filledStep = progressResponse.data!.filledStep;
              final totalStep = progressResponse.data!.totalStep;
              // AnalyticsService.logClickEvent('login_button_click', {
              //   'button_name': 'user login',
              // });
              Navigator.pushReplacementNamed(
                context,
                filledStep < totalStep ? '/KYC' : '/home',
              );
            }
          }
        } else {
          Navigator.of(context).pop();
          SnackBarHelper.showErrorSnackBar(

            "${data['msg']}",
          );
        }
      } else {
        Navigator.of(context).pop();
        SnackBarHelper.showErrorSnackBar(

          "System error, please try again!",
        );
      }
    } catch (e) {
      print('Error:$e');
      Navigator.of(context).pop();
      SnackBarHelper.showErrorSnackBar(
        "System error, please try again!",
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _sendOtp(BuildContext context) async {
    if (isOtpSending || isSendingOtp) return;

    setState(() {
      isSendingOtp = true;
    });
    FocusScope.of(context).unfocus();
    final String phoneNumber = phoneController.text.trim();

    if (phoneNumber.isEmpty) {
      setState(() {
        isSendingOtp = false;
        this.phoneNumber = phoneNumber;
      });
      SnackBarHelper.showErrorSnackBar(

        "Please enter the phone number.",
      );
      return;
    }
    if (!Validators.isValidPhoneNumber(phoneNumber)) {
      setState(() {
        isSendingOtp = false;
      });
      SnackBarHelper.showErrorSnackBar(
        "Invalid phone number. It must have 9 digits.",
      );
      return;
    }

    AppsFlyerHelper.eventRegisterApply();

    final options = Options(
      headers: await RequestHeaders.commonNoTokenAppJsonHeaders,
    );

    print("headers:$options");

    try {
      String requestData = json.encode({
        'type': 'phone',
        'phone': '$countryCode|$phoneNumber',
      });
      String encryptedRequestData = requestData;
      // print("Data:$encryptedRequestData");
      Response response = await dio.post(
        '${ApiUrls.services}${ApiUrls.sendVerifyCode}',
        data: encryptedRequestData,
        options: options,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['code'] == 200) {
          setState(() {
            isOtpSending = true;
            otpCountdown = '60s';
            isSendingOtp = false;
          });
          SnackBarHelper.showSnackBar( "OTP sent successfully.");
          _startOtpTimer();
        } else {
          setState(() {
            isSendingOtp = false;
          });
          SnackBarHelper.showErrorSnackBar(

            "${data['msg']}",
          );
        }
      } else {
        setState(() {
          isSendingOtp = false;
        });
        SnackBarHelper.showErrorSnackBar( "Error sending OTP");
      }
    } catch (e) {
      setState(() {
        isSendingOtp = false;
      });
      print('Error:$e');
      SnackBarHelper.showErrorSnackBar(
        "System error, please try again!",
      );
    }
  }

  void _startOtpTimer() {
    _otpCountdownTime = 60;

    _otpTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (_otpCountdownTime == 0) {
        setState(() {
          isOtpSending = false;
          otpCountdown = '  Retrieve OTP  ';
        });
        timer.cancel();
      } else {
        setState(() {
          otpCountdown = '${_otpCountdownTime--}s';
        });
      }
    });
  }

  Widget _buildPhoneInputField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Mobile Phone Number',
          style: TextStyle(color: Colors.black, fontSize: 16),
        ),
        SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  children: [
                    Image.asset(
                      'assets/images/icpa_ic_national.png',
                      width: 40,
                      height: 20,
                    ),
                    SizedBox(width: 2),
                    Text(
                      '+233',
                      style: TextStyle(color: Color(0xFF003C19), fontSize: 20),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 180,
                child: TextField(
                  textInputAction: TextInputAction.done,
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  style: TextStyle(color: Color(0xFF003C19), fontSize: 20),
                  decoration: InputDecoration(
                    hintText: 'Enter your phone number',
                    hintStyle: TextStyle(color: Colors.white, fontSize: 14),
                    border: InputBorder.none,
                    counterText: '',
                  ),
                  maxLength: 9,
                  onSubmitted: (value) {
                    FocusScope.of(context).unfocus();
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOtpInputField() {
    return TextField(
      controller: otpController,
      textInputAction: TextInputAction.done,
      keyboardType: TextInputType.number,
      maxLength: 4,
      decoration: InputDecoration(
        hintText: ' Enter the OTP ',
        hintStyle: TextStyle(color: Colors.white),
        border: InputBorder.none,
        counterText: '',
      ),
      style: TextStyle(color: Color(0xFF003C19)),
      onChanged: (value) {
        if (value.length == 4) {
          FocusScope.of(context).unfocus();
        }
      },
      onSubmitted: (value) {
        FocusScope.of(context).unfocus();
      },
    );
  }

  // Widget _buildTermsConditions(BuildContext context) {
  //   return Padding(
  //     padding: const EdgeInsets.symmetric(horizontal: 15.0),
  //     child: Column(
  //       children: [
  //         Row(
  //           mainAxisAlignment: MainAxisAlignment.center,
  //           children: [
  //             // Checkbox(
  //             //   value: isAgreed,
  //             //   onChanged: (bool? value) {
  //             //     setState(() {
  //             //       isAgreed = value ?? false;
  //             //     });
  //             //   },
  //             //   checkColor: Colors.white,
  //             //   activeColor: Colors.teal,
  //             // ),
  //             Expanded(
  //               child: GestureDetector(
  //                 onTap: () {
  //                   Navigator.pushNamed(context, '/terms');
  //                 },
  //                 child: Text(
  //                   'Hacer clic en el botón Continuar indica que ha leído y aceptado el Acuerdo de Privacidad, los Términos y Condiciones.',
  //                   style: TextStyle(color: Colors.black, fontSize: 12),
  //                   textAlign: TextAlign.left,
  //                 ),
  //               ),
  //             ),
  //           ],
  //         ),
  //       ],
  //     ),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    // AnalyticsService.logScreenView(
    //   'login_page_${UserDataHelper.getPhoneNumber()}',
    // );
    final orientation = MediaQuery.of(context).orientation;
    final topHeight = orientation == Orientation.portrait ? 200.0 : 100.0;
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primaryColor, AppColors.white],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Column(
              children: [
                Container(
                  height: topHeight,
                  color: Colors.transparent,
                  child: Stack(
                    children: [
                      Positioned(
                        top: topHeight * (30 / 200),
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Text(
                            Constant.APP_NAME,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 30 * (topHeight / 200),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: topHeight * (80 / 200),
                        left: 0,
                        right: 0,
                        child: Align(
                          alignment: Alignment.center,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Image.asset(
                              'assets/images/logo1.png',
                              height: 100 * (topHeight / 200),
                              width: 100 * (topHeight / 200),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 10,
                        right: 10,
                        child: IconButton(
                          icon: Icon(Icons.headset_mic, color: Colors.white),
                          onPressed: () {
                            Navigator.of(context).push(
                              PageRouteBuilder(
                                pageBuilder: (_, __, ___) => ContactPage(),
                                transitionsBuilder: (_, animation, __, child) {
                                  return FadeTransition(
                                    opacity: animation,
                                    child: child,
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(horizontal: 15),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          SizedBox(height: 30),
                          _buildPhoneInputField(),
                          SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.white),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: _buildOtpInputField(),
                                ),
                              ),
                              SizedBox(width: 10),
                              SizedBox(
                                width: 120,
                                child: ElevatedButton(
                                  onPressed:
                                      !isOtpSending && !isSendingOtp
                                          ? () => _sendOtp(context)
                                          : null,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primaryColor,
                                    padding: EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                  ),
                                  child:
                                      isSendingOtp
                                          ? const SizedBox(
                                            width: 16,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              color: Colors.white,
                                              strokeWidth: 2,
                                            ),
                                          )
                                          : Text(
                                            otpCountdown,
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 14,
                                            ),
                                          ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 25),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () => _registerOrLogin(context),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryColor,
                                padding: EdgeInsets.symmetric(vertical: 16),
                                minimumSize: const Size(double.infinity, 48),
                              ),
                              child: Text(
                                'Continue',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                          // SizedBox(height: 20),
                          // _buildTermsConditions(context),
                          SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
