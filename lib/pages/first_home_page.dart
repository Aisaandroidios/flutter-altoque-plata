import 'dart:async';
import 'package:altoqueplata/pages/repayment_page.dart';
import 'package:altoqueplata/pages/repayment_submit_page.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../common/SnackBarHelper.dart';
import '../common/contact_page.dart';
import '../common/userDataHelper.dart';
import '../models/HomePageData.dart';
import '../provider/app_state.dart';
import '../services/api_service.dart';
import '../services/data_reporting_thread.dart';

import '../utils/app_colors.dart';
import '../widgets/my_loading_dialog.dart';
import '../widgets/order_card_widget.dart';
import 'history_page.dart';
import 'loan_confirmation_page.dart';
import 'loan_reject_page.dart';

class FirstHomePage extends StatefulWidget {
  final VoidCallback onNavigateToRepayment;

  const FirstHomePage({super.key, required this.onNavigateToRepayment,});

  @override
  State<FirstHomePage> createState() => FirstHomePageState();
}

class FirstHomePageState extends State<FirstHomePage> {
  late Future<HomePageData?> _homePageData;
  final ApiService apiService = ApiService();
  List<Product> selectedProducts = [];
  HomePageData? homePageData;
  int _countdownSeconds = 5;
  Timer? _countdownTimer;
  // bool _isFirstVisit = false;
  bool _hasClickedManually = false;
  int cacheFlag = 0;
  bool _isLoading = false;
  bool _isButtonLoading = false;
  bool _isAutoLoan = false;
  DateTime? _lastRefreshTime;

  @override
  void initState() {
    super.initState();
    _homePageData = _fetchDataWithLoading();
    _checkFirstVisitAndStartCountdown();
  }
  @override
  void dispose() {
    _countdownTimer?.cancel();
    ApiService.dispose();
    CachedNetworkImage.evictFromCache('');
    _countdownSeconds = 5;
    _hasClickedManually = false;
    cacheFlag = 0;
    _isLoading = false;
    _isButtonLoading = false;
    _isAutoLoan = false;
    _lastRefreshTime = null;
    selectedProducts.clear();
    super.dispose();
  }

  Future<void> _checkFirstVisitAndStartCountdown() async {
    cacheFlag = await UserDataHelper.getCacheData() ?? 0;
    // SharedPreferences prefs = await SharedPreferences.getInstance();
    // bool hasVisited = prefs.getBool('hasVisitedFirstHomePage') ?? false;
    // if (!hasVisited) {
    //   setState(() {
    //     _isFirstVisit = true;
    //   });
      if (_isAutoLoan){
        _startCountdown();
      }
    // }
  }

  void refreshData() {
    final now = DateTime.now();
    if (_lastRefreshTime != null &&
        now.difference(_lastRefreshTime!).inSeconds < 5) {
      return;
    }
    setState(() {
      _homePageData = _fetchDataWithLoading();
    });
  }

  Future<HomePageData?> _fetchDataWithLoading() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final data = await apiService.fetchHomePageData(context);
      if(data?.data!.orderLockViewData?.confirmData?.autoLoan == 1){
        setState(() {
          _isAutoLoan = true;
        });
      }
      // print('data:$data');
      return data;
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_hasClickedManually) {
        timer.cancel();
        return;
      }

      setState(() {
        _countdownSeconds--;
      });

      if (_countdownSeconds <= 0) {
        timer.cancel();
        if (!_hasClickedManually) {
          _handleButtonClick();
        }
      }
    });
  }

  Future<void> _markAsVisited() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasVisitedFirstHomePage', true);
  }


  Future<bool> _checkPermissions() async {
    var locationStatus = await Permission.locationWhenInUse.status;
    if (!locationStatus.isGranted) {
      locationStatus = await Permission.locationWhenInUse.request();
      if (!locationStatus.isGranted) {
        _showPermissionDeniedDialog('Location');
        return false;
      }
    }

    return true;
  }

  void _showPermissionDeniedDialog(String permission) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$permission permission denied'),
        content: Text('Please grant me $permission permission to proceed with the loan application.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleButtonClick() async {
    if (selectedProducts.isEmpty) return;

    // AnalyticsService.logClickEvent('product_button_click', {
    //   'button_name': 'Go to loan confirmation page',
    // });

    debugPrint('Button pressed, triggering single report');
    await DataReportingThread().triggerSingleReport();

    bool hasPermissions = await _checkPermissions();
    if(cacheFlag == 0){
      if (!hasPermissions) return;
    }

    Navigator.push(context,
      MaterialPageRoute(
        builder: (context) => LoanConfirmationPage(
          isResetCountDownTime: 1,
          selectedProducts: selectedProducts,
          onBack: () {},
        ),
      ),
    ).then((_) {
      _refreshData();
    });

    // saveParameters(1, selectedProducts);
    _markAsVisited();
  }

  Future<void> _refreshData() async {
    setState(() {
      _homePageData = _fetchDataWithLoading();
    });
  }

  Future<void> saveParameters(int isResetCountDownTime, List<Product> selectedProducts) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt('isResetCountDownTime', isResetCountDownTime);
    await prefs.setStringList('selectedProducts', selectedProducts.map((e) => e.toString()).toList());
  }

  String formatAmount(num amount) {
    final formatter = NumberFormat('#,##0.###', 'en_GH');
    return formatter.format(amount);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _refreshData,
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverToBoxAdapter(
                          child: FutureBuilder<HomePageData?>(
                            future: _homePageData,
                            builder: (context, snapshot) {
                              if (snapshot.connectionState == ConnectionState.waiting && homePageData == null) {
                                return const SizedBox.shrink();
                              } else if (snapshot.hasError) {
                                return Center(child: Text('Error: ${snapshot.error}'));
                              } else if (!snapshot.hasData || snapshot.data?.data == null) {
                                return const Center(child: Text('There is a problem, please refresh the page.'));
                              } else {
                                homePageData = snapshot.data!;
                                final details = homePageData!.data!;
                                if (details.toView == 2) {
                                  return _buildLoanNoteAndProduct(details.orderLockViewData!);
                                } else if (details.toView == 3) {
                                  return _buildLoanNoteAndProductForView3(details.orderProcessingViewData!);
                                } else {
                                  return const Center(child: Text('Data Error'));
                                }
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (selectedProducts.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 18),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(25),
                      onTap: _isButtonLoading ? null : () async {
                        setState(() {
                          _hasClickedManually = true;
                          _isButtonLoading = true;
                        });
                        _countdownTimer?.cancel();
                        await _handleButtonClick();
                        if (mounted) {
                          setState(() {
                            _isButtonLoading = false;
                          });
                        }
                      },

                      child: Container(
                        height: 50,
                        decoration: BoxDecoration(
                          color: _isButtonLoading ? Colors.grey : const Color(0xFF274f6c),
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: Row(
                          children: [
                            Container(
                              height: 50,
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              decoration: const BoxDecoration(
                                color: Color(0xFFFF7F00),
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(25),
                                  bottomLeft: Radius.circular(25),
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '${selectedProducts.length} Products',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Center(
                                child: _isButtonLoading ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                    strokeWidth: 2,
                                  ),
                                ) : Text(
                                  'Get Money',
                                  // 'Get Money ${ _countdownSeconds > 0 && !_hasClickedManually && _isAutoLoan ? " (${_countdownSeconds}s)" : ""}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (_isLoading)
          const CouponLoadingDialog(),
      ],
    );
  }

  Widget _buildLoanNoteAndProduct(OrderLockViewData lockData) {
    final confirmData = lockData.confirmData!;
    if (confirmData.list != null && confirmData.list!.every((p) => p.productStatus != 0)) {
      return const LoanRejectPage();
    }

    if (selectedProducts.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() {
          selectedProducts = (confirmData.list ?? [])
              .where((p) => p.productStatus == 0)
              .toList();
        });
      });
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/images/banner_home_top.png',
                  width: double.infinity,
                  height: 120,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                top: 10,
                right: 2,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black45,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.headset_mic, size: 28, color: Colors.white),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => ContactPage()),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            child: Text(
              'Choose the product you need !',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          if (confirmData.list != null && confirmData.list!.isNotEmpty)
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: confirmData.list!.length,
              itemBuilder: (context, index) {
                final product = confirmData.list![index];

                if (product.productStatus != 0) {
                  return _buildUnavailableProductItem(product);
                }
                bool isSelected = selectedProducts.contains(product);
                return _buildAvailableProductItem(product, isSelected);
              },
            )
          else
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 18),
              child: Text('There are currently no products to lend.'),
            ),
        ],
      ),
    );
  }

  Widget _buildLoanNoteAndProductForView3(OrderProcessingViewData processingData) {
    final confirmData = processingData.confirmData!;
    if (selectedProducts.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() {
          selectedProducts = (confirmData.list ?? [])
              .where((p) => p.productStatus == 0)
              .toList();
        });
      });
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/images/banner_home_top.png',
                  width: double.infinity,
                  height: 120,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                top: 10,
                right: 2,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black45,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.headset_mic, size: 28, color: Colors.white),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => ContactPage()),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
          if (cacheFlag == 0)
          _buildLoanConfirmation(processingData),
          if (selectedProducts.isNotEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            child: Text(
              'Choose the product you need !',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 8),
          if (confirmData.list != null && confirmData.list!.isNotEmpty)
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: confirmData.list!.length,
              itemBuilder: (context, index) {
                final product = confirmData.list![index];
                if (product.productStatus == 0) {
                  return _buildAvailableProductItem(product, selectedProducts.contains(product));
                } else if (product.productStatus == 1) {
                  final dueOrder = processingData.orderListDue?.firstWhere(
                        (order) => order.appOrderId == product.appOrderId,
                  );
                  final orderIds = dueOrder != null ? [dueOrder.appOrderId!] : <String>[];
                  return _buildRepayingProductItem(product, orderIds);
                } else if (product.productStatus == 2) {
                  // final progressOrder = processingData.processingOrderList?.firstWhere(
                  //       (order) => order.productName == product.productName,
                  // );
                  // final orderStatusStr = progressOrder != null ? progressOrder.orderStatusStr : 'Processing';
                  return _buildInProgressProductItem(product);
                } else {
                  return _buildUnavailableProductItem(product);
                }
              },
            )
          else
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 18),
              child: Text('There are currently no products to lend.'),
            ),
        ],
      ),
    );
  }

  Widget _buildLoanConfirmation(OrderProcessingViewData processingData) {
    final orderListDue = processingData.orderListDue ?? [];
    final orderListProcessing = processingData.orderListProcessing ?? [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        OrderCardWidget(
          title: 'Outstanding',
          orderCount: orderListDue.length,
          orderText: 'Orders',
          onTap: widget.onNavigateToRepayment,
          // orderTextColor: orderListDue.isNotEmpty ? Colors.red : Colors.black,
          orderTextColor: Colors.black,
          height: 40,
        ),
        const SizedBox(height: 8),
        OrderCardWidget(
          title: 'Disbursing',
          orderCount: orderListProcessing.length,
          orderText: 'Orders',
          onTap: () {
            Navigator.pushNamed(context, '/history').then((_) {
              _refreshData();
            });
          },
          height: 40,
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildAvailableProductItem(Product product, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          if (isSelected) {
            if (selectedProducts.length > 1) {
              selectedProducts.remove(product);
            } else {
              SnackBarHelper.showSnackBar('You must select at least one product.');
            }
          } else {
            selectedProducts.add(product);
          }
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFC1CBED) : const Color(0xFFE5F4FF),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Color(0x0f4e2ce8) : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(
                  isSelected ? Icons.check_circle_rounded : Icons.check_circle_outline_rounded,
                  color: isSelected ? Colors.blue : Colors.grey,
                  size: 30,
                ),
                const SizedBox(width: 12),
                if (cacheFlag == 0)
                Expanded(
                  child: Text(
                    product.productName ?? 'Product',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                  ),
                ),
                const SizedBox(width: 6),
                if (cacheFlag == 0)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Image.network(
                      product.productLogo?.replaceFirst("http://", "https://") ?? '',
                      width: 28,
                      height: 28,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) => Image.asset(
                        'assets/images/icon_progress_image.png',
                        width: 28,
                        height: 28,
                      ),
                    ),
                  )
              ],
            ),
            const SizedBox(height: 10),
            _buildInfoRow(
              'Loan amount',
              product.loanLimitFrom == product.loanLimitTo
                  ? 'GHS ${formatAmount(product.loanLimitFrom as num)}'
                  : 'GHS ${formatAmount(product.loanLimitFrom as num)} ~ GHS ${formatAmount(product.loanLimitTo as num)}',
            ),
            const SizedBox(height: 8),
            _buildInfoRow(
              'Terms',
              product.daysPerTermFrom == product.daysPerTermTo
                  ? '${product.daysPerTermFrom ?? 7} Days'
                  : '${product.daysPerTermFrom ?? 7} ~ ${product.daysPerTermTo ?? 180} Days',
            ),
            const SizedBox(height: 8),
            _buildInfoRow(
              'Daily interests',
              product.dailyInterestRateFrom == product.dailyInterestRateTo
                  ? '${((product.dailyInterestRateFrom ?? 0.01) * 100).toStringAsFixed(2)}%'
                  : '${((product.dailyInterestRateFrom ?? 0.01) * 100).toStringAsFixed(2)}% ~ ${((product.dailyInterestRateTo ?? 0.05) * 100).toStringAsFixed(2)}%',
            ),
            // const SizedBox(height: 8),
            // _buildCouponBanner(),
          ],
        ),
      ),
    );
  }

  Widget _buildRepayingProductItem(Product product, List<String> orderIds) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (cacheFlag == 0)
              Expanded(
                child: Text(
                  product.productName ?? 'Product',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.end,
                ),
              ),
              const SizedBox(width: 6),
              if (cacheFlag == 0)
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Image.network(
                    product.productLogo?.replaceFirst("http://", "https://") ?? '',
                    width: 28,
                    height: 28,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) => Image.asset(
                      'assets/images/icon_progress_image.png',
                      width: 28,
                      height: 28,
                    ),
                  ),
                )
            ],
          ),
          const SizedBox(height: 8),
          _buildInfoRow(
            'Loan amount',
            product.loanLimitFrom == product.loanLimitTo
                ? 'GHS ${formatAmount(product.loanLimitFrom as num)}'
                : 'GHS ${formatAmount(product.loanLimitFrom as num)} ~ GHS ${formatAmount(product.loanLimitTo as num)}',
          ),
          const SizedBox(height: 8),
          _buildInfoRow(
            'Terms',
            product.daysPerTermFrom == product.daysPerTermTo
                ? '${product.daysPerTermFrom ?? 7} Days'
                : '${product.daysPerTermFrom ?? 7} ~ ${product.daysPerTermTo ?? 180} Days',
          ),
          const SizedBox(height: 8),
          _buildInfoRow(
            'Daily interests',
            product.dailyInterestRateFrom == product.dailyInterestRateTo
                ? '${((product.dailyInterestRateFrom ?? 0.01) * 100).toStringAsFixed(2)}%'
                : '${((product.dailyInterestRateFrom ?? 0.01) * 100).toStringAsFixed(2)}% ~ ${((product.dailyInterestRateTo ?? 0.05) * 100).toStringAsFixed(2)}%',
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ElevatedButton(
                onPressed: () {
                  // AnalyticsService.logClickEvent('first_home_button_click', {
                  //   'button_name': 'Go to RepaymentSubmitPage',
                  // });
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => RepaymentSubmitPage(orderIds: orderIds),
                    ),
                  ).then((_) {
                    _refreshData();
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.yellowAccent[700],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                ),
                child: const Text(
                  'Repayment',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          // const SizedBox(height: 8),
          // _buildCouponBanner(),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildInProgressProductItem(Product product) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Color(0x34190EEF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (cacheFlag == 0)
              Expanded(
                child: Text(
                  product.productName ?? 'Product',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.end,
                ),
              ),
              const SizedBox(width: 6),
              if (cacheFlag == 0)
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Image.network(
                    product.productLogo?.replaceFirst("http://", "https://") ?? '',
                    width: 28,
                    height: 28,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) => Image.asset(
                      'assets/images/icon_progress_image.png',
                      width: 28,
                      height: 28,
                    ),
                  ),
                )
            ],
          ),
          const SizedBox(height: 8),
          _buildInfoRow(
            'Loan amount',
            product.loanLimitFrom == product.loanLimitTo
                ? 'GHS ${formatAmount(product.loanLimitFrom as num)}'
                : 'GHS ${formatAmount(product.loanLimitFrom as num)} ~ GHS ${formatAmount(product.loanLimitTo as num)}',
          ),
          const SizedBox(height: 8),
          _buildInfoRow(
            'Terms',
            product.daysPerTermFrom == product.daysPerTermTo
                ? '${product.daysPerTermFrom ?? 7} Days'
                : '${product.daysPerTermFrom ?? 7} ~ ${product.daysPerTermTo ?? 180} Days',
          ),
          const SizedBox(height: 8),
          _buildInfoRow(
            'Daily interests',
            product.dailyInterestRateFrom == product.dailyInterestRateTo
                ? '${((product.dailyInterestRateFrom ?? 0.01) * 100).toStringAsFixed(2)}%'
                : '${((product.dailyInterestRateFrom ?? 0.01) * 100).toStringAsFixed(2)}% ~ ${((product.dailyInterestRateTo ?? 0.05) * 100).toStringAsFixed(2)}%',
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ElevatedButton(
                onPressed: null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                ),
                child: const Text(
                  'Processing',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          // const SizedBox(height: 8),
          // _buildCouponBanner(),
        ],
      ),
    );
  }

  Widget _buildUnavailableProductItem(Product product) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.black12,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Row(
            children: [
              Align(
                alignment: Alignment.bottomRight,
                child: Image.asset(
                  'assets/images/icon_new_lock.jpg',
                  width: 20,
                  height: 20,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  product.productName ?? 'Product',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.end,
                ),
              ),
              const SizedBox(width: 6),
              if (cacheFlag == 0)
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Image.network(
                  product.productLogo?.replaceFirst("http://", "https://") ?? '',
                  width: 28,
                  height: 28,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) => Image.asset(
                    'assets/images/icon_progress_image.png',
                    width: 28,
                    height: 28,
                  ),
                ),
              )
            ],
          ),
          const SizedBox(height: 8),
          _buildInfoRow(
            'Loan amount',
            product.loanLimitFrom == product.loanLimitTo
                ? 'GHS ${formatAmount(product.loanLimitFrom as num)}'
                : 'GHS ${formatAmount(product.loanLimitFrom as num)} ~ GHS ${formatAmount(product.loanLimitTo as num)}',
          ),
          const SizedBox(height: 8),
          _buildInfoRow(
            'Terms',
            product.daysPerTermFrom == product.daysPerTermTo
                ? '${product.daysPerTermFrom ?? 7} Days'
                : '${product.daysPerTermFrom ?? 7} ~ ${product.daysPerTermTo ?? 180} Days',
          ),
          const SizedBox(height: 8),
          _buildInfoRow(
            'Daily interests',
            product.dailyInterestRateFrom == product.dailyInterestRateTo
                ? '${((product.dailyInterestRateFrom ?? 0.01) * 100).toStringAsFixed(2)}%'
                : '${((product.dailyInterestRateFrom ?? 0.01) * 100).toStringAsFixed(2)}% ~ ${((product.dailyInterestRateTo ?? 0.05) * 100).toStringAsFixed(2)}%',
          ),
          // const SizedBox(height: 8),
          // _buildCouponBanner(),
        ],
      ),
    );
  }

  Widget _buildCouponBanner() {
    final details = homePageData?.data;

    if (details?.hasAvailableCoupons != true ||
        details?.couponsTitle?.isEmpty != false) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primaryColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.card_giftcard,
            size: 20,
            color: Color(0xFFFF9900),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              details!.couponsTitle!,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class OrderCardWidget extends StatelessWidget {
  final String title;
  final int orderCount;
  final String orderText;
  final VoidCallback onTap;
  final double height;
  final Color? orderTextColor;

  const OrderCardWidget({
    Key? key,
    required this.title,
    required this.orderCount,
    required this.orderText,
    required this.onTap,
    this.height = 70,
    this.orderTextColor = Colors.black,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color:Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: orderTextColor!,
            width: 1,
          ),
          boxShadow: const [
            BoxShadow(color: Colors.grey, blurRadius: 4, spreadRadius: 1),
          ],
        ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  // fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              Row(
                children: [
                  Text(
                    '$orderCount $orderText',
                    style: TextStyle(
                      fontSize: 16,
                      // fontWeight: FontWeight.bold,
                      color: orderTextColor,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 20,
                    color: Colors.deepOrange,
                  ),
                ],
              ),
            ],
          )
      ),
    );
  }
}
