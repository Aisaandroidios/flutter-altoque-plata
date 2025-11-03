import 'package:altoqueplata/utils/app_colors.dart';
import 'package:altoqueplata/utils/apps_flyer_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:in_app_review/in_app_review.dart';

import '../basa/constant/main_constant.dart';
import '../common/SnackBarHelper.dart';
import '../common/userDataHelper.dart';
import '../services/api_service.dart';


class LoanResultPage extends StatefulWidget {
  const LoanResultPage({Key? key}) : super(key: key);

  @override
  State<LoanResultPage> createState() => _LoanResultPageState();
}

class _LoanResultPageState extends State<LoanResultPage> {
  final InAppReview inAppReview = InAppReview.instance;

  @override
  void initState() {
    super.initState();
    AppsFlyerHelper.eventWithdrawSuccess();
    // _checkAndShowPopDialog();
    _showPopDialog();
  }

  Future<void> _checkAndShowPopDialog() async {
    if (!(await UserDataHelper.hasShownReviewDialog())) {
      await _showPopDialog();
      await UserDataHelper.setReviewDialogShown();
    }
  }

  Future<void> _initReview() async {
    if (await inAppReview.isAvailable()) {
      inAppReview.requestReview();
    } else {
      // final appStoreUrl = 'https://apps.apple.com/app/id6746621640';
      inAppReview.openStoreListing(appStoreId: Constant.appId);
    }
  }

  Future<void> _showPopDialog() async {
    final popDialogConfig = await ApiService().fetchPopDialogConfig(context);
    if (popDialogConfig != null && popDialogConfig.data?.isPop == 1) {
      double rating = 0; // 用户评分
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text(popDialogConfig.data?.title ?? 'Rate Us'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(popDialogConfig.data?.description ?? 'Please provide your feedback.'),
                SizedBox(height: 16),
                RatingBar.builder(
                  initialRating: 0,
                  minRating: 1,
                  direction: Axis.horizontal,
                  allowHalfRating: false,
                  itemCount: 5,
                  itemPadding: EdgeInsets.symmetric(horizontal: 4.0),
                  itemBuilder: (context, _) => Icon(
                    Icons.star,
                    color: Colors.amber,
                  ),
                  onRatingUpdate: (newRating) {
                    rating = newRating;
                  },
                ),
              ],
            ),
            actions: <Widget>[
              TextButton(
                child: Text(popDialogConfig.data?.cancelText ?? 'Cancel'),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
              TextButton(
                child: Text(popDialogConfig.data?.okText ?? 'Submit'),
                onPressed: () async {
                  if (rating >= (popDialogConfig.data?.config.score ?? 4)) {
                    await _initReview();
                    SnackBarHelper.showSnackBar('Thank you for your feedback!');
                  } else {
                    SnackBarHelper.showSnackBar('Thank you for your submission');
                  }
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // AnalyticsService.logScreenView('loan_result_page_${UserDataHelper.getPhoneNumber()}');
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Loan result',
          style: TextStyle(color: Colors.white, fontSize: 20),
        ),
        backgroundColor: AppColors.primaryColor,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pushReplacementNamed(context, '/home');
          },
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          // image: DecorationImage(
            // image: AssetImage('assets/images/shape_bg_main_layout.png'),
            // fit: BoxFit.cover,
          // ),
        ),
        child: Column(
          children: [
            // Container(
            //   width: double.infinity,
            //   padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
            //   child: Text(
            //     'Loan approved',
            //     textAlign: TextAlign.center,
            //     style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold),
            //   ),
            // ),

            Padding(
              padding: const EdgeInsets.only(top: 14.0),
              child: Center(
                child: Image.asset(
                  'assets/images/bg_loan_success.png',
                  width: 300.0,
                  height: 300.0,
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 0),
              child: Text(
                'Your loan application is under review.\n'
                    'The results will be available within 10 minutes. '
                    'Pull down to refresh on the home page to check the progress.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16.0,
                  color: Colors.black,
                  height: 1.5,
                ),
              ),
            ),
            Spacer(),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40.0, vertical: 30.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 10.0),
                    // shape: RoundedRectangleBorder(
                    //   borderRadius: BorderRadius.circular(16.0),
                    // ),
                    minimumSize: const Size(double.infinity, 48),
                  ),
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, '/home');
                  },
                  child: const Text(
                    'Return to Home',
                    style: TextStyle(
                      fontSize: 18.0,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
