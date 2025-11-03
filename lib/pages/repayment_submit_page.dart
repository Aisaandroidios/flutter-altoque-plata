import 'package:altoqueplata/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../common/DashedLinePainter.dart';
import '../common/SnackBarHelper.dart';
import '../common/contact_page.dart';
import '../common/userDataHelper.dart';
import '../models/coupon_data.dart';
import '../models/post_coupon_calc_data.dart';
import '../services/CouponApiService.dart';
import '../services/CouponCalcApiService.dart';
import '../services/repayment_payment_api_service.dart';
import '../services/repayment_submit_api_service.dart';
import '../models/bill_details.dart';

import '../widgets/exit_confirmation_dialog.dart';
import 'web_view_page.dart';
import 'extension_request_page.dart';

class RepaymentSubmitPage extends StatefulWidget {
  final List<String> orderIds;
  const RepaymentSubmitPage({Key? key, required this.orderIds}) : super(key: key);

  @override
  _RepaymentSubmitPageState createState() => _RepaymentSubmitPageState();
}

class _RepaymentSubmitPageState extends State<RepaymentSubmitPage> {
  final RepaymentSubmitApiService _apiService = RepaymentSubmitApiService();
  Future<BillDetailsResponse?>? _billDetailsFuture;
  String _readOnlyAmount = "";
  final TextEditingController _amountController = TextEditingController();
  String? _errorText;
  num? _minAmount;
  num? _maxAmount;
  int cacheFlag = 0;
  final CouponCalcApiService couponCalcApiService = CouponCalcApiService();
  final CouponApiService couponApiService = CouponApiService();
  CouponListResponse? couponListResponse;
  PostLoanCouponResponse? postLoanCouponResponse;
  int? selectedCouponId;
  bool isLoading = true;
  bool isAmountReadOnly = false;
  bool _isRepaymentLoading = false;


  @override
  void initState() {
    super.initState();
    _getCacheData();
    // _fetchCouponList();
    _billDetailsFuture = _apiService.fetchBillDetails(context, widget.orderIds)
      ..then((resp) {
        final data = resp?.data;
        if (data != null) {
          _minAmount = data.totalMinRepayAmounts;
          _maxAmount = data.totalSureRepayAmounts;
          if (_maxAmount != null) {
            _amountController.text = _formatAmount(_maxAmount!);
            if (_minAmount == _maxAmount) {
              isAmountReadOnly = true;
            }
          }
          _amountController.addListener(_validateAmount);
        }
      });
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _getCacheData() async {
    cacheFlag = await UserDataHelper.getCacheData() ?? 0;
  }

  Future<void> _fetchCouponList() async {
    // final repaymentType = widget.orderIds.length > 1 ? 1 : 0;
    final response = await couponApiService.getCouponListV2(
      context,
      appOrderIds: widget.orderIds,
      couponType: 'POST',
      productCodes: [],
      repaymentType: 1,//repaymentType
    );
    if (response != null && response.code == 200) {
      setState(() {
        couponListResponse = response;
      });
    }
  }

  Future<void> _applyCoupon(int couponId) async {
    setState(() {
      // isLoading = true;
      selectedCouponId = couponId;
      isAmountReadOnly = true;
    });

    final response = await couponCalcApiService.calculatePostLoanCoupon(
      context,
      appOrderIds: widget.orderIds,
      couponIds: [couponId],
      productCodes: [],
    );

    if (response != null && response.code == 200) {
      setState(() {
        postLoanCouponResponse = response;
        // isLoading = false;
      });

    } else {
      // setState(() {
      //   isLoading = false;
      // });
      // SnackBarHelper.showSnackBar( 'Error applying coupon');
      setState(() {
        isAmountReadOnly = false;
      });
    }
  }


  void _validateAmount() {
    if (_minAmount == null || _maxAmount == null) {
      setState(() => _errorText = null);
      return;
    }

    final raw = _amountController.text.replaceAll(',', '');
    final value = num.tryParse(raw) ?? -1;
    if (value < _minAmount! || value > _maxAmount!) {
      setState(() {
        _errorText = "The amount cannot be less than GHS ${_formatAmount(_minAmount!)} "
            "~ GHS ${_formatAmount(_maxAmount!)}";
      });
    } else {
      setState(() => _errorText = null);
    }
  }


  String _formatAmount(num amount) {
    final formatter = NumberFormat('#,##0.###', 'en_GH');
    return formatter.format(amount);
  }

  void _showCouponDialog() {
    final coupons = couponListResponse?.data!.coupons ?? [];
    if (coupons.isEmpty) {
      // SnackBarHelper.showSnackBar( 'No coupons available.');
      return;
    }

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          insetPadding: const EdgeInsets.fromLTRB(0, 60, 0, 0),
          child: Container(
            padding: const EdgeInsets.only(top: 20.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  top: 4,
                  right: 16,
                  child: IconButton(
                    icon: const Icon(Icons.close, size: 24),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                SizedBox(height: 8),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 30.0),
                      child: Text(
                        'Coupons available',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Flexible(
                      child: ListView.builder(
                        shrinkWrap: true,
                        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0).copyWith(bottom: 50.0),
                        itemCount: coupons.length,
                        itemBuilder: (context, index) {
                          final coupon = coupons[index];
                          return _buildCouponItem(coupon);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }


  Future<bool> _onWillPop() async {
    final shouldExit = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const ExitConfirmationDialog(),
    );
    return shouldExit ?? false;
  }

  @override
  Widget build(BuildContext context) {
    // AnalyticsService.logScreenView('repayment_submit_page_${UserDataHelper.getPhoneNumber()}');
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF3F668E),
          elevation: 0,
          centerTitle: true,
          title: const Text("Payment Detail", style: TextStyle(color: Colors.white)),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () async {
              final shouldPop = await _onWillPop();
              if (shouldPop) {
                Navigator.of(context).pop();
              }
            },
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.headset_mic, color: Colors.white),
              onPressed: () {
                Navigator.of(context).push(
                  PageRouteBuilder(
                    pageBuilder: (_, __, ___) => ContactPage(),
                    transitionsBuilder: (_, animation, __, child) {
                      return FadeTransition(opacity: animation, child: child);
                    },
                  ),
                );
              },
            ),
          ],
        ),
        body: SafeArea(
          child: Stack(
            children: [
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF3F668E),
                      Color(0xFFE3E8EF),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 20,
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: GestureDetector(
                    onTap: () {
                      FocusScope.of(context).unfocus();
                    },
                    child: FutureBuilder<BillDetailsResponse?>(
                      future: _billDetailsFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        } else if (snapshot.hasError) {
                          return Center(child: Text('Error: ${snapshot.error}'));
                        } else if (!snapshot.hasData || snapshot.data == null) {
                          return const Center(child: Text('There is a problem, please refresh the page.'));
                        } else {
                          final billDetails = snapshot.data!.data!;
                          _readOnlyAmount = _formatAmount(billDetails.totalSureRepayAmounts);

                          final allocations = billDetails.loanOrderDetails.map((order) => Allocation(
                            allocationAmount: order.repaymentAmount,
                            appOrderId: order.appOrderId,
                            installmentId: order.installmentId,
                          )).toList();

                          return SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Center(
                                  child: Text(
                                    "Amount Due",
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Color(0xFF333333),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                if (isAmountReadOnly)
                                  _buildAmountReadOnly(_amountController.text)
                                else TextField(
                                  controller: _amountController,
                                  keyboardType: TextInputType.number,
                                  textAlign: TextAlign.center,
                                  textAlignVertical: TextAlignVertical.center,
                                  readOnly: isAmountReadOnly,
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  decoration: InputDecoration(
                                    prefix: const Padding(
                                      padding: EdgeInsets.only(right: 4),
                                      child: Text(
                                        ' GHS',
                                        style: TextStyle(color: Colors.black, fontSize: 24),
                                      ),
                                    ),
                                    hintText: 'Enter amount',
                                    hintStyle: const TextStyle(color: Colors.blueGrey, fontSize: 24),
                                    border: InputBorder.none,
                                    isCollapsed: true,
                                    contentPadding: EdgeInsets.zero,
                                    suffixIcon: _amountController.text.isNotEmpty
                                        ? IconButton(
                                      icon: const Icon(Icons.edit, size: 20, color: Colors.red),
                                      onPressed: () {
                                        _amountController.clear();
                                        _validateAmount();
                                        setState(() {});
                                      },
                                    )
                                        : null,
                                  ),
                                  onChanged: (_) {
                                    final raw = _amountController.text.replaceAll(',', '');
                                    final v = num.tryParse(raw) ?? 0;

                                    if (_maxAmount != null && v > _maxAmount!) {
                                      final formattedMax = _formatAmount(_maxAmount!);
                                      _amountController.value = TextEditingValue(
                                        text: formattedMax,
                                        selection: TextSelection.collapsed(offset: formattedMax.length),
                                      );
                                    }

                                    _validateAmount();
                                    setState(() {});
                                  },
                                ),
                                if (_errorText != null && !isAmountReadOnly) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    _errorText!,
                                    style: const TextStyle(fontSize: 12, color: Colors.redAccent),
                                  ),
                                ] else
                                //   const SizedBox(height: 16),
                                // if (cacheFlag == 0) _buildCouponSection(),
                                const SizedBox(height: 10),
                                _buildRowItem(
                                  title: "Receiving mobile money",
                                  value: billDetails.loanOrderDetails.isNotEmpty
                                      ? billDetails.loanOrderDetails.first.bankCardNo
                                      : "",
                                ),
                                const SizedBox(height: 20),
                                _buildRowItem(
                                  title: "Due date",
                                  value: billDetails.loanOrderDetails.isNotEmpty
                                      ? billDetails.loanOrderDetails.first.repayDate
                                      : "",
                                ),
                                const SizedBox(height: 20),
                                _buildRowItem(
                                  title: "Principle",
                                  value: "GHS ${billDetails.loanOrderDetails.isNotEmpty ? _formatAmount(billDetails.loanOrderDetails.first.loanAmount) : ""}",
                                ),
                                const SizedBox(height: 20),
                                _buildRowItem(
                                  title: "Interest",
                                  value: "GHS ${billDetails.loanOrderDetails.isNotEmpty ? _formatAmount(billDetails.loanOrderDetails.first.interest) : ""}",
                                ),
                                const SizedBox(height: 20),
                                _buildRowItem(
                                  title: "Penalty interest",
                                  value: "GHS ${billDetails.loanOrderDetails.isNotEmpty ? _formatAmount(billDetails.loanOrderDetails.first.overdueInterest) : ""}",
                                ),
                                const SizedBox(height: 20),
                                _buildRowItem(
                                  title: "Days remaining until repayment due",
                                  value: billDetails.remainingDay.toString(),
                                ),
                                const SizedBox(height: 20),
                                _buildBottomButtons(context, billDetails, allocations),
                                const SizedBox(height: 10),
                              ],
                            ),
                          );
                        }
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAmountReadOnly(String amountText) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F6F6),
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: Text(
        "GHS $amountText",
        style: const TextStyle(
          color: Colors.black,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }


  Widget _buildRowItem({required String title, required String value}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF999999),
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF333333),
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomButtons(BuildContext context, BillDetailsData billDetails, List<Allocation> allocations) {
    final payNowButton = Padding(
      padding:  EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        width: double.infinity,
        height: 46,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryColor,
            minimumSize:  Size(double.infinity, 48),
          ),
          onPressed: _isRepaymentLoading || _errorText != null ? null : () async {
            final raw = _amountController.text.replaceAll(',', '');
            final repayValue = num.tryParse(raw);
            if (repayValue == null) {
              // SnackBarHelper.showSnackBar( "Invalid amount");
              return;
            }

            if (allocations.isNotEmpty) {
              setState(() {
                _isRepaymentLoading = true;
              });
              final repaymentService = RepaymentPaymentApiService();
              try {
                final result = await repaymentService.generateRepaymentUrl(
                  context,
                  allocations: allocations,
                  orderType: 1,
                  originalTotalRepayAmount: billDetails.totalSureRepayAmounts,
                  repayAmount: repayValue,
                );
                if (result != null && result.data!.payUrl.isNotEmpty) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => WebViewPage(url: result.data!.payUrl),
                    ),
                  );
                } else {
                  // SnackBarHelper.showErrorSnackBar( result?.msg ?? 'The invoice has been paid.');
                }
              } finally {
                setState(() {
                  _isRepaymentLoading = false;
                });
              }
            }
          },
          child: _isRepaymentLoading
              ? CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          )
              :  Text(
            "Repay",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );

    final extensionButton = billDetails.isExtensionSwitch ? Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Container(
        width: double.infinity,
        height: 46,
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            backgroundColor: Colors.white,
            side: BorderSide(color: Theme.of(context).primaryColor),
            minimumSize: const Size(double.infinity, 48),
          ),
          onPressed: () {
            int installmentId = billDetails.loanOrderDetails.isNotEmpty
                ? billDetails.loanOrderDetails.first.installmentId
                : 0;
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ExtensionRequestPage(
                  installmentId: installmentId,
                  appOrderId: billDetails.loanOrderDetails.first.appOrderId,
                ),
              ),
            );
          },
          child: Text(
            "Repay for extension",
            style: TextStyle(
              fontSize: 14,
              color: AppColors.primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    )
        : const SizedBox.shrink();

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        payNowButton,
        extensionButton,
      ],
    );
  }

  Widget _buildCouponItem(CouponInfo coupon) {
    final isExpired = coupon.status != 0 || DateTime.now().millisecondsSinceEpoch > coupon.validTo;
    final isUsed = coupon.status == 1;
    final isSelected = selectedCouponId == coupon.couponId;

    return StatefulBuilder(
      builder: (context, setState) {
        bool isExpanded = false;

        return GestureDetector(
          onTap: isExpired || isUsed ? null : () {
            Navigator.pop(context);
            _applyCoupon(coupon.couponId);
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 8.0),
            padding: const EdgeInsets.only(left: 14.0, bottom: 14.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          coupon.title,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isExpired || isUsed ? Colors.grey : Colors.black,
                          ),
                        ),
                        const Spacer(),
                        if (isSelected)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 10.0).copyWith(right: 14.0),
                            child: Icon(
                              Icons.check_circle,
                              size: 20,
                              color: Colors.green,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: CustomPaint(
                        size: const Size(double.infinity, 2),
                        painter: DashedLinePainter(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            coupon.summary,
                            style: TextStyle(
                              fontSize: 12,
                              color: isExpired || isUsed ? Colors.grey : const Color(0xFF656565),
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              isExpanded = !isExpanded;
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10.0),
                            child: AnimatedRotation(
                              turns: isExpanded ? 0.5 : 0,
                              duration: const Duration(milliseconds: 200),
                              child: Icon(
                                Icons.arrow_drop_down,
                                size: 20,
                              ),
                            ),
                          ),
                        ),

                        const Spacer(),
                        Padding(
                          padding: const EdgeInsets.only(right: 14.0),
                          child: Text(
                            '${DateTime.fromMillisecondsSinceEpoch(coupon.validFrom).toString().split(' ')[0]}~${DateTime.fromMillisecondsSinceEpoch(coupon.validTo).toString().split(' ')[0]}',
                            style: TextStyle(
                              fontSize: 10,
                              color: isExpired || isUsed ? Colors.grey : Colors.black,
                            ),
                          ),
                        ),
                      ],
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 200),
                      child: isExpanded
                          ? Padding(
                        padding: const EdgeInsets.only(top: 12.0),
                        child: Text(
                          coupon.summary,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF656565),
                          ),
                        ),
                      ) : const SizedBox.shrink(),
                    ),
                  ],
                ),
                if (isExpired)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Transform.rotate(
                      angle: 45 * 3.14159 / 180,
                      child: Container(
                        width: 70,
                        height: 70,
                        alignment: Alignment.center,
                        child: Container(
                          color: Colors.grey.withOpacity(0.8),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          child: const Text(
                            'Lapsed',
                            style: TextStyle(color: Colors.white, fontSize: 10),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (isUsed)
                  Positioned(
                    left: 90,
                    top: 0,
                    bottom: 0,
                    child: Transform.rotate(
                      angle: 45 * 3.14159 / 180,
                      child: Container(
                        alignment: Alignment.center,
                        child: Container(
                          color: Colors.grey.withOpacity(0.8),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          child: const Text(
                            'Used',
                            style: TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCouponSection() {
    // 已选中：显示真实优惠券信息
    if (selectedCouponId != null && couponListResponse != null) {
      final coupon = couponListResponse!
          .data!.coupons
          .firstWhere((c) => c.couponId == selectedCouponId);

      return _buildChosenCouponCard(coupon);
    }

    return GestureDetector(
      onTap: _showCouponDialog,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFB3DAEB),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Coupon',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),


            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: CustomPaint(
                size: const Size(double.infinity, 2),
                painter: DashedLinePainter(),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Limit Boost/Interest Reduction Coupons etc',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_ios, size: 12, color: Colors.white),
                ],
              ),
            ),

            Container(
              height: 6,
              margin: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                color: const Color(0xFFA2CFE0),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChosenCouponCard(CouponInfo coupon) {
    final title = coupon.title;
    final from = DateTime.fromMillisecondsSinceEpoch(coupon.validFrom)
        .toString()
        .split(' ')[0];
    final to = DateTime.fromMillisecondsSinceEpoch(coupon.validTo)
        .toString()
        .split(' ')[0];

    return GestureDetector(
      onTap: _showCouponDialog,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFB3DAEB),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 10,),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: CustomPaint(
                size: const Size(double.infinity, 2),
                painter: DashedLinePainter(),
              ),
            ),
            SizedBox(height: 10,),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      coupon.summary,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Text(
                    '$from~$to',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_ios, size: 12, color: Colors.white),
                ],
              ),
            ),

            Container(
              height: 6,
              margin: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                color: const Color(0xFFA2CFE0),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
