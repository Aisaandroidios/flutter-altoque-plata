import 'package:flutter/material.dart';
import 'package:altoqueplata/pages/web_view_page.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../common/DashedLinePainter.dart';
import '../common/SnackBarHelper.dart';
import '../common/contact_page.dart';
import '../common/userDataHelper.dart';
import '../models/bill_details.dart';
import '../models/coupon_data.dart';
import '../models/post_coupon_calc_data.dart';
import '../services/CouponApiService.dart';
import '../services/CouponCalcApiService.dart';
import '../services/repayment_payment_api_service.dart';
import '../services/repayment_submit_api_service.dart';

import '../utils/app_colors.dart';
import '../widgets/exit_confirmation_dialog.dart';
import 'package:dotted_border/dotted_border.dart';

class AllRepaymentSubmitPage extends StatefulWidget {
  final List<String> orderIds;
  final List<String> productCodes;
  const AllRepaymentSubmitPage({Key? key, required this.orderIds, required this.productCodes}) : super(key: key);

  @override
  _AllRepaymentSubmitPageState createState() => _AllRepaymentSubmitPageState();
}

class _AllRepaymentSubmitPageState extends State<AllRepaymentSubmitPage> {
  final RepaymentSubmitApiService _apiService = RepaymentSubmitApiService();
  final CouponApiService couponApiService = CouponApiService();
  final CouponCalcApiService couponCalcApiService = CouponCalcApiService();
  CouponListResponse? couponListResponse;
  PostLoanCouponResponse? postLoanCouponResponse;
  Future<BillDetailsResponse?>? _billDetailsFuture;
  String _readOnlyAmount = "";
  final TextEditingController _amountController = TextEditingController();
  String? _errorText;
  num? _minAmount;
  num? _maxAmount;
  int cacheFlag = 0;
  bool _isLoading = false;
  int? selectedCouponId;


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
          }
          _amountController.addListener(_validateAmount);
        }
      });
  }


  Future<void> _fetchCouponList() async {
    // final repaymentType = widget.orderIds.length > 1 ? 1 : 0;
    final response = await couponApiService.getCouponListV2(
      context,
      appOrderIds: widget.orderIds,
      couponType: 'POST',
      productCodes: widget.productCodes,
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
    });

    final response = await couponCalcApiService.calculatePostLoanCoupon(
        context,
        appOrderIds: widget.orderIds,
        couponIds: [couponId],
        productCodes: widget.productCodes,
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
    }
  }

  Future<void> _getCacheData() async {
    cacheFlag = await UserDataHelper.getCacheData() ?? 0;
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


  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }


  String _formatAmount(num amount) {
    final formatter = NumberFormat('#,##0.###', 'en_GH');
    return formatter.format(amount);
  }


  Future<bool> _onWillPop() async {
    final shouldExit = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const ExitConfirmationDialog(),
    );
    return shouldExit ?? false;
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

  @override
  Widget build(BuildContext context) {
    // AnalyticsService.logScreenView('repayment_all_submit_page_${UserDataHelper.getPhoneNumber()}');
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
          body:GestureDetector(

                onTap: () {
              FocusScope.of(context).unfocus();
            },
            child:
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
          child: FutureBuilder<BillDetailsResponse?>(
            future: _billDetailsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              } else if (!snapshot.hasData || snapshot.data == null||snapshot.data?.data == null ) {
                return const Center(child: Text('No data'));
              }

              final billDetails = snapshot.data!.data!;
              _readOnlyAmount = _formatAmount(billDetails.totalSureRepayAmounts);

              final allocations = billDetails.loanOrderDetails.map((order) => Allocation(
                allocationAmount: order.repaymentAmount,
                appOrderId: order.appOrderId,
                installmentId: order.installmentId,
              )).toList();

              final isAmountEditable = widget.orderIds.length == 1;
              return SafeArea(
                child: Column(
                  children: [

                    _buildTitleBar(),
                    const SizedBox(height: 18),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3F668E),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: double.infinity,
                              alignment: Alignment.center,
                              child: !isAmountEditable ? Text(
                                "GHS $_readOnlyAmount",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ) : TextField(
                                controller: _amountController,
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                decoration: InputDecoration(
                                  prefix: const Padding(
                                    padding: EdgeInsets.only(right: 4),
                                    child: Text(
                                      'GHS',
                                      style: TextStyle(color: Colors.white, fontSize: 24),
                                    ),
                                  ),
                                  hintText: 'Enter amount',
                                  hintStyle: const TextStyle(color: Colors.white38, fontSize: 24),
                                  border: InputBorder.none,
                                  isCollapsed: true,
                                  contentPadding: EdgeInsets.zero,
                                  suffixIcon: _amountController.text.isNotEmpty
                                      ? IconButton(
                                    icon: const Icon(Icons.edit, size: 20, color: Colors.white70),
                                    onPressed: () {
                                      _amountController.clear();
                                      _validateAmount();
                                      setState(() {});
                                    },
                                  ) : null,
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
                            ),
                            if (isAmountEditable) ...[
                              if (_errorText != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  _errorText!,
                                  style: const TextStyle(fontSize: 12, color: Colors.redAccent),
                                ),
                              ] else
                                const SizedBox(height: 16),
                            ],
                            const Text(
                              "Amount Due",
                              style: TextStyle(fontSize: 16, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const Spacer(),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFC8FCE7),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          "* If you pay on time, you will unlock a higher credit limit. After making your repayment, please return to the homepage. and will offer you more loan products with discounts.",
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF4EA472),
                          ),
                          textAlign: TextAlign.left,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0),
                      child: SizedBox(
                        height: 46,
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor:  Color(0xFF3F668E),
                            minimumSize:  Size(double.infinity, 48),
                          ),
                          onPressed: _errorText == null && !_isLoading ? () async {
                            setState(() => _isLoading = true); // Show loading
                            final raw = _amountController.text.replaceAll(',', '');
                            final repayValue = num.tryParse(raw);
                            if (repayValue == null) {
                              // SnackBarHelper.showSnackBar( 'Invalid amount');
                              setState(() => _isLoading = false);
                              return;
                            }

                            if (allocations.isNotEmpty) {
                              final repaymentService = RepaymentPaymentApiService();
                              final result = await repaymentService.generateRepaymentUrl(
                                context,
                                allocations: allocations,
                                orderType: 1,
                                originalTotalRepayAmount: billDetails.totalSureRepayAmounts,
                                repayAmount: repayValue,
                              );
                              setState(() => _isLoading = false);

                              if (result != null && result.data!.payUrl.isNotEmpty || result?.data!.payUrl!=null) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => WebViewPage(url: result!.data!.payUrl),
                                  ),
                                );
                              } else {
                                // SnackBarHelper.showErrorSnackBar(result?.msg ?? 'The invoice has been paid.');
                              }
                            }
                          } : null,
                          child: _isLoading
                              ?  CircularProgressIndicator(color: Colors.white)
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
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              );
            },
          ),
        ),
      ),
      ),
    );
  }

  PreferredSizeWidget _buildTitleBar() {
    return AppBar(
      backgroundColor: const Color(0xFF3F668E),
      elevation: 0,
      centerTitle: true,
      title: const Text(
        'Payment Detail',
        style: TextStyle(color: Colors.white),
      ),
      leading: IconButton(
        icon: Icon(Icons.arrow_back, color: Colors.white),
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

