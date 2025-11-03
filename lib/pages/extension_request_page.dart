import 'package:flutter/material.dart';
import 'package:altoqueplata/pages/web_view_page.dart';
import 'package:intl/intl.dart';
import '../common/DashedLinePainter.dart';
import '../common/SnackBarHelper.dart';
import '../common/contact_page.dart';
import '../common/userDataHelper.dart';
import '../models/coupon_data.dart';
import '../models/extension_info.dart';
import '../models/post_coupon_calc_data.dart';
import '../services/CouponApiService.dart';
import '../services/CouponCalcApiService.dart';
import '../services/extension_request_api_service.dart';
import '../services/repayment_payment_api_service.dart';

import '../utils/app_colors.dart';
import '../widgets/my_loading_dialog.dart';

class ExtensionRequestPage extends StatefulWidget {
  final int installmentId;
  final String appOrderId;
  const ExtensionRequestPage({Key? key, required this.installmentId, required this.appOrderId}) : super(key: key);

  @override
  _ExtensionRequestPageState createState() => _ExtensionRequestPageState();
}

class _ExtensionRequestPageState extends State<ExtensionRequestPage> {
  final ExtensionRequestApiService _apiService = ExtensionRequestApiService();
  Future<ExtensionInfoResponse?>? _extensionFuture;
  bool _isLoading = false;
  int cacheFlag = 0;
  final CouponCalcApiService couponCalcApiService = CouponCalcApiService();
  final CouponApiService couponApiService = CouponApiService();
  CouponListResponse? couponListResponse;
  PostLoanCouponResponse? postLoanCouponResponse;
  int? selectedCouponId;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _getCacheData();
    // _fetchCouponList();
    _extensionFuture = _apiService.applyExtension(context,couponIds: null,installmentId: widget.installmentId,);
  }

  @override
  void dispose() {
    if (_extensionFuture != null) {
      _extensionFuture = null;
    }
    couponListResponse = null;
    postLoanCouponResponse = null;
    selectedCouponId = null;
    super.dispose();
  }

  Future<void> _getCacheData() async {
    cacheFlag = await UserDataHelper.getCacheData() ?? 0;
  }

  String _formatAmount(num amount) {
    final formatter = NumberFormat('#,##0.###', 'en_GH');
    return formatter.format(amount);
  }

  Future<void> _onConfirmExtension(BuildContext context, ExtensionInfoData extensionInfo) async {
    bool? confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ExtensionConfirmDialog(
        onConfirm: () {
          Navigator.pop(context, true);
        },
        onCancel: () {
          Navigator.pop(context, false);
        },
      ),
    );
    if (confirmed == true) {
      setState(() => _isLoading = true);
      try {
        final allocations = [
          Allocation(
            allocationAmount: extensionInfo.newExtensionFee,
            appOrderId: widget.appOrderId,
            installmentId: widget.installmentId,
          ),
        ];

        final repaymentService = RepaymentPaymentApiService();
        final result = await repaymentService.generateRepaymentUrl(
          context,
          allocations: allocations,
          orderType: 2,
          originalTotalRepayAmount: 0,
          repayAmount: extensionInfo.newExtensionFee,
        );
        if (result != null && result.data!.payUrl.isNotEmpty) {
          final url = result.data!.payUrl;
          // AnalyticsService.logClickEvent('extension_request_button_click', {
          //   'button_name': 'Go to WebViewPage',
          // });
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => WebViewPage(url: url)),
          );
        } else {
          // SnackBarHelper.showSnackBar(  result?.msg ??"");
        }
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _fetchCouponList() async {
    final response = await couponApiService.getCouponListV2(
      context,
      appOrderIds: [widget.appOrderId],
      couponType: 'POST',
      productCodes: [],
      repaymentType: 2,
    );
    if (response != null && response.code == 200) {
      setState(() {
        couponListResponse = response;
      });
    }
  }


  Future<void> _applyCoupon(int couponId) async {

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => CouponLoadingDialog(),
    );

    try {
      final response = await _apiService.applyExtension(context, couponIds: [couponId], installmentId: widget.installmentId);
      if (response != null && response.data != null) {
        setState(() {
          selectedCouponId = couponId;
          _extensionFuture = Future.value(response);
        });
      } else {
        // SnackBarHelper.showSnackBar( 'Error applying coupon');
      }
    } catch (e) {
      // SnackBarHelper.showErrorSnackBar( 'System error applying coupon');
      print("Coupon apply error: $e");
    } finally {
      Navigator.pop(context);
    }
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
    // AnalyticsService.logScreenView('extension_request_page_${UserDataHelper.getPhoneNumber()}');
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF3F668E),
        title: const Text("Deferred payment details", style: TextStyle(color: Colors.white)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.headset_mic, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ContactPage()),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<ExtensionInfoResponse?>(
        future: _extensionFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text("No data"));
          }

          final extensionInfo = snapshot.data!.data!;
          final newAmountText = _formatAmount(extensionInfo.newExtensionFee);
          final extensionAmountText = _formatAmount(extensionInfo.extensionFee);
          final originalAmountText = _formatAmount(extensionInfo.extensionFee);

          return SafeArea(
            child: Stack(
              children: [
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF3F668E), Color(0xFFE3E8EF)],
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
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Text(
                            "Deferred payment amount",
                            style: TextStyle(fontSize: 16, color: Colors.black),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            "GHS $newAmountText",
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if (selectedCouponId != null) ...[
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "GHS $originalAmountText",
                                  style: const TextStyle(
                                    fontSize: 20,
                                    color: Colors.grey,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              ],
                            ),
                          ],
                          // const SizedBox(height: 8),
                          // if (cacheFlag == 0)
                          //   _buildCouponSection(),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF6F6F6),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Text(
                              "After successfully paying the extension, a new order will be generated, and you can make payments according to the date in the updated order.",
                              style: TextStyle(fontSize: 12, color: AppColors.textPrimary),
                            ),
                          ),
                          // const SizedBox(height: 10),
                          // const Align(
                          //   alignment: Alignment.centerLeft,
                          //   child: Text(
                          //     "Nota: Do not transfer money to any personal account.",
                          //     style: TextStyle(
                          //       fontSize: 12,
                          //       color: Color(0xFFF37102),
                          //     ),
                          //   ),
                          // ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "The new due date",
                                style: TextStyle(fontSize: 14, color: Color(0xFF666666)),
                              ),
                              Text(
                                extensionInfo.extensionRepaymentDate,
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Extension Period",
                                style: TextStyle(fontSize: 14, color: Color(0xFF666666)),
                              ),
                              Text(
                                "${extensionInfo.remainingDay} Days",
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Amount due at maturity",
                                style: TextStyle(fontSize: 14, color: Color(0xFF666666)),
                              ),
                              Text(
                                "GHS ${_formatAmount(extensionInfo.totalSureRepayAmounts)}",
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 50),
                          SizedBox(
                            width: double.infinity,
                            height: 46,
                            child: Padding(
                              padding:  EdgeInsets.symmetric(horizontal: 16),
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:  Color(0xFF3F668E),
                                  minimumSize:  Size(double.infinity, 48),
                                ),
                                onPressed: _isLoading ? null : () => _onConfirmExtension(context, extensionInfo),
                                child: _isLoading ?  CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ) :  Text(
                                  "Confirm extension",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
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
            // 第一行：优惠券名称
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

class _ExtensionConfirmDialog extends StatelessWidget {
  final VoidCallback onConfirm;
  final VoidCallback onCancel;
  const _ExtensionConfirmDialog({
    Key? key,
    required this.onConfirm,
    required this.onCancel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 0),
      backgroundColor: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Once the payment extension request is successful, the original order will be automatically settled. Simply pay according to the payment deadline for the new order. Confirm whether you wish to pay the late payment fee.",
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.left,
            ),
            const SizedBox(height: 16),
            Image.asset(
              "assets/images/bg_dialog_extension.png",
              width: 120,
              height: 120,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3F668E),
                  minimumSize: const Size(double.infinity, 48),
                ),
                onPressed: onConfirm,
                child: const Text(
                  "Confirm",
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: onCancel,
              child: const Text(
                "Cancel",
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF96A0B2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
