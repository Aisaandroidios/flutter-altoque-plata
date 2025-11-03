import 'dart:io';
import 'package:flutter/material.dart';
import '../basa/constant/main_constant.dart';
import '../utils/app_colors.dart';
import '../widgets/KYC_exit_dialog.dart';

class MyLicensePage extends StatelessWidget {
  const MyLicensePage({Key? key}) : super(key: key);

  static const double dp10 = 10.0;
  static const double dp20 = 20.0;
  static const double dp25 = 25.0;
  static const double dp23 = 23.0;
  static const double dp11 = 11.0;
  static const double dp16 = 16.0;
  static const double dp3 = 3.0;
  static const double dp6 = 6.0;
  static const double dp22 = 22.0;
  static const double dp46 = 46.0;
  static const double sp16 = 16.0;
  static const double sp10 = 10.0;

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
                child: const Text('OK'),
              ),
            ],
          ),
        );
        return shouldExit ?? false;
      },
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        appBar: AppBar(
          title: Text(
            "Permissions Statement",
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
                      child: const Text('OK'),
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
        body: SafeArea(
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
                  child: SingleChildScrollView(
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(dp11, dp20, dp11, dp23),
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
                          _buildPermissionSection(
                            title: Constant.locationTitle,
                            description: Constant.locationDesc,
                          ),
                          const SizedBox(height: 12),
                          const Divider(),
                          const SizedBox(height: 12),
                          _buildPermissionSection(
                            title: Constant.cameraTitle,
                            description: Constant.cameraDesc,
                          ),
                          const SizedBox(height: 12),
                          const Divider(),
                          const SizedBox(height: 12),
                          _buildPermissionSection(
                            title: Constant.mobileTitle,
                            description: Constant.mobileDesc,
                          ),
                          const SizedBox(height: 12),
                          const Divider(),
                          const SizedBox(height: 12),
                          _buildPermissionSection(
                            title: Constant.inAppTitle,
                            description: Constant.inAppDesc,
                          ),

                        Padding(
                            padding: const EdgeInsets.only(top: dp16),
                            child: Text(
                              Constant.licenseSummary,
                              style: const TextStyle(
                                fontSize: sp10,
                                color: AppColors.textColor,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Divider(),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.fromLTRB(dp20, 0, dp20, 0),
                height: dp46,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, '/privacy');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    foregroundColor: AppColors.buttonTextColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    minimumSize: const Size(double.infinity, dp46),
                  ),
                  child: Text(
                    Constant.agreeAndAuthorize,
                    style: const TextStyle(fontSize: sp16),
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.fromLTRB(0, 0,0, 0),
                height: dp46,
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
                            child: const Text('OK'),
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

  Widget _buildPermissionSection({
    required String title,
    required String description,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: dp22,
          margin: const EdgeInsets.only(top: dp11),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: dp3,
                height: dp11,
                color: AppColors.greenIndicatorColor,
              ),
              const SizedBox(width: dp6),
              Text(
                title,
                style: const TextStyle(
                  fontSize: sp10,
                  color: AppColors.textColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: dp16),
          child: Text(
            description,
            style: const TextStyle(fontSize: sp10, color: AppColors.textColor),
          ),
        ),
      ],
    );
  }
}