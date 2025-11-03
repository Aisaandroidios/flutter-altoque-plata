import 'dart:async';
import 'dart:convert';
import 'package:altoqueplata/pages/privacy_policy_web_view_page.dart';
import 'package:altoqueplata/utils/app_colors.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../common/DashedLinePainter.dart';
import '../common/contact_page.dart';
import '../common/userDataHelper.dart';
import '../models/HomePageData.dart';
import '../models/ConfirmUserApplyAmountInfoReq.dart';
import '../models/LoanAmountConfirmResponse.dart';
import '../models/coupon_calc_data.dart';
import '../models/coupon_data.dart';
import '../models/post_coupon_calc_data.dart';
import '../services/CouponApiService.dart';
import '../services/CouponCalcApiService.dart';
import '../services/loan_amount_confirm_api_service.dart';
import '../common/snackBarHelper.dart';

import '../widgets/custom_dialog.dart';
import '../widgets/my_loading_dialog.dart';
import 'bank_card_list_page.dart';
import 'loan_result_page.dart';

class LoanConfirmationPage extends StatefulWidget {
  final int isResetCountDownTime;
  final List<Product> selectedProducts;
  final VoidCallback onBack;

  const LoanConfirmationPage({
    Key? key,
    required this.isResetCountDownTime,
    required this.selectedProducts,
    required this.onBack,
  }) : super(key: key);

  @override
  _LoanConfirmationPageState createState() => _LoanConfirmationPageState();
}

class _LoanConfirmationPageState extends State<LoanConfirmationPage> {
  final LoanAmountConfirmApiService apiService = LoanAmountConfirmApiService();
  final CouponApiService couponApiService = CouponApiService();
  final CouponCalcApiService couponCalcApiService = CouponCalcApiService();

  List<ProductConfirmRes> _allProducts = [];

  LoanAmountConfirmResponse? confirmResponse;
  CouponListResponse? couponListResponse;
  OrderCustomerCouponResponse? couponCalcResponse;
  bool isLoading = false;
  bool _isInitialLoading = true;
  late List<Product> _selectedProducts;
  int? selectedCouponId;
  bool _isSubmitting = false;
  Timer? _countDownTimer;
  int _remainingSeconds = 0;
  bool _isAutoLoanCancelled = false;
  bool _hasShownDialog = false;
  int cacheFlag = 0;
  bool _isPrivacyAgreed = true;


  @override
  void initState() {
    super.initState();
      _selectedProducts = List.from(widget.selectedProducts);
       _fetchConfirmationData().then((_) {
         setState(() {
           _isInitialLoading = false;
         });
         if (widget.isResetCountDownTime == 1 && _remainingSeconds > 0) {
           _startCountDown();
         }
        });
    // _fetchCouponList();
  }

  @override
  void dispose() {
    _countDownTimer?.cancel();
    apiService.dispose();
    // couponApiService.dispose();
    // couponCalcApiService.dispose();
    _allProducts.clear();
    _selectedProducts.clear();
    confirmResponse = null;
    couponListResponse = null;
    couponCalcResponse = null;
    selectedCouponId = null;
    _isSubmitting = false;
    _isAutoLoanCancelled = false;
    _hasShownDialog = false;
    cacheFlag = 0;
    _isPrivacyAgreed = true;
    _isInitialLoading = true;
    _remainingSeconds = 0;
    super.dispose();
  }

  Future<void> _fetchCouponList() async {
    final selectedProductCodes = confirmResponse!.data!.list.where((p) => p.isSelected)
        .map((p) => p.productCode ?? '')
        .where((code) => code.isNotEmpty)
        .toList();

    final response = await couponApiService.getCouponListV2(
      context,
      appOrderIds: [],
      couponType: 'PRE',
      productCodes: selectedProductCodes,
      repaymentType: 0,
    );
    if (response != null && response.code == 200) {
      setState(() {
        couponListResponse = response;
      });
    }
  }

  Future<void> _applyCoupon(int couponId) async {
    setState(() {
      isLoading = true;
      selectedCouponId = couponId;
    });
    final productCodes = _selectedProducts.map((p) => p.productCode ?? '').where((code) => code.isNotEmpty).toList();
    final response = await couponCalcApiService.calculatePreLoanCoupon(context,
        appOrderIds: [],
        couponIds: [couponId],
        productCodes: productCodes);
    if (response != null && response.code == 200) {
      setState(() {
        couponCalcResponse = response;
        isLoading = false;
      });
      await _fetchConfirmationDataWithReset();
    } else {
      setState(() {
        isLoading = false;
      });
      SnackBarHelper.showSnackBar( 'Error applying coupon');
    }
  }

  String _formatAmount(num amount) {
    final formatter = NumberFormat('#,##0.###', 'en_GH');
    return formatter.format(amount);
  }

  String _maskCardNumber(String cardNo) {
    if (cardNo.length <= 4) return cardNo;
    return '**** **** ${cardNo.substring(cardNo.length - 4)}';
  }

  Future<void> _fetchConfirmationData() async {
    cacheFlag = await UserDataHelper.getCacheData() ?? 0;

    List<Param> paramList = _selectedProducts.map((product) {
      return Param(
        loanAmount: product.productAccount,
        productCode: product.productCode ?? '',
      );
    }).toList();

    ConfirmUserApplyAmountInfoReq reqData = ConfirmUserApplyAmountInfoReq(
      isResetCountDownTime: widget.isResetCountDownTime,
      list: paramList,
    );

    final response = await apiService.confirmLoanAmount(context, reqData);

    if (response != null) {
      if (_allProducts.isEmpty) {
        _allProducts = response.data!.list
            .map((item) => ProductConfirmResMapper.fromJson(item.toJson()))
            .toList();
      }
      setState(() {
        confirmResponse = response;
        _remainingSeconds = response.data!.countDownTime;
        isLoading = false;
      });

      if (_selectedProducts.isNotEmpty &&
          widget.isResetCountDownTime == 1 &&
          !_hasShownDialog && _remainingSeconds > 0) {
        _hasShownDialog = true;
        _showAutoLoanDialog();
      }
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  void _showAutoLoanDialog() {
    CustomDialog.showWarningDialog(
      context,
          () {
        // _startCountDown();
        },
          () {_showCancelOrderDialog();},
    );
  }

  void _showCancelOrderDialog() {
    CustomDialog.showCancelOrderDialog(
      context,
          () {
        // _startCountDown();
        },
          () {_cancelAutoLoan();},
    );
  }

  void _showCancelAutoLoanDialog() {
    CustomDialog.showCancelOrderDialog(
      context,
          () {
        // _startCountDown();
      },
          () {_cancelAutoLoan();},
    );
  }

  Future<void> _cancelAutoLoan() async {
    setState(() {
      _isAutoLoanCancelled = true;
      _countDownTimer?.cancel();
      _remainingSeconds = 0;
    });

    final productCodes = _selectedProducts
        .map((product) => product.productCode ?? '')
        .where((code) => code.isNotEmpty)
        .toList();
    final success = await apiService.removeAutoLoan(
      context,
      productCodes: productCodes,
    );

    if (success) {
      await _fetchConfirmationDataWithReset();
      // Navigator.pop(context);
    }
  }

  Future<void> _confirmBankChangeAndNavigate() async {
    bool? result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => BankCardListPage()),
    );

    // bool? result = await Navigator.pushNamed(context, '/bankCL');
    // if (result == true) {
      await _fetchConfirmationDataWithReset();
    // }
  }

  Future<void> _fetchConfirmationDataWithReset() async {
    setState(() {
      isLoading = true;
    });

    if (confirmResponse != null) {
      // List<Param> paramList = confirmResponse!.data.list
      //     .where((item) => item.isSelected)
      //     .map((item) {
      //   return Param(
      //     loanAmount: item.productAccount,
      //     productCode: item.productCode,
      //     appOrderId: item.appOrderIdStr,
      //   );
      // }).toList();
      List<Param> paramList = _allProducts
          .where((item) => item.isSelected)
          .map((item) {
        return Param(
          loanAmount: item.productAccount,
          productCode: item.productCode,
          appOrderId: item.appOrderIdStr,
        );
      }).toList();

      ConfirmUserApplyAmountInfoReq reqData = ConfirmUserApplyAmountInfoReq(
        isResetCountDownTime: 0,
        list: paramList,
      );

      final response = await apiService.confirmLoanAmount(context, reqData);

      setState(() {
          confirmResponse = response;
          isLoading = false;
      });

    } else {
      setState(() {
        isLoading = false;
      });
    }
  }


  void _startCountDown() {
    // _remainingSeconds = 1800;
    // _countDownTimer?.cancel();
    _countDownTimer?.cancel();
    if (_remainingSeconds <= 0) return;
    _countDownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds <= 0) {
        timer.cancel();
        _autoConfirmLoan();
      } else {
        setState(() {
          _remainingSeconds--;
        });
      }
    });
  }

  Future<void> _autoConfirmLoan() async {
    if (_isAutoLoanCancelled) return;
    SnackBarHelper.showSnackBar(
      'The countdown has ended. Your order will be shipped automatically...',
    );
  }

  Future<void> _submitLoan() async {
    await _submitLoanRequest();
  }

  Future<void> _submitLoanRequest() async {
    if (confirmResponse == null){
      setState(() {_isSubmitting = false;});
      return;
    }
    setState(() {_isSubmitting = true;});
    final selectedProducts = confirmResponse!.data!.list.where((product) => product.isSelected).toList();

    final productInfoList = selectedProducts.map((product) {
      return {
        "appOrderId": product.appOrderIdStr,
        "loanAmount": product.productAccount,
        "productCode": product.productCode,
      };
    }).toList();

    final requestBody = {
      "bankId": confirmResponse!.data!.bankCardId.toString(),
      "productInfoList": productInfoList,
    };

    final jsonBody = jsonEncode(requestBody);
    final response = await apiService.submitLoanRequest(context, jsonBody);

    if (response != null) {
      SnackBarHelper.showSnackBar( 'Loan application sent successfully!',);
      Future.delayed(const Duration(seconds: 1), () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => LoanResultPage()),
        );
      });
    }
    setState(() {
      _isSubmitting = false;
    });
  }

  void _showCouponDialog() {
    final coupons = couponListResponse?.data!.coupons ?? [];
    if (coupons.isEmpty) {
      SnackBarHelper.showSnackBar( 'No coupons available.');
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
    // AnalyticsService.logScreenView('loan_confirmation_page_${UserDataHelper.getPhoneNumber()}');

    if (_isInitialLoading) {
      return _buildScaffold(
        body: const Center(child: CouponLoadingDialog()),
      );
    }
    if (confirmResponse == null) {
      return _buildScaffold(
        body: const Center(child: Text('Error getting confirmation data')),
      );
    }

    // final selectedProducts = confirmResponse!.data.list.where((product) => product.isSelected).toList();

    // final totalLoanAmount = selectedProducts.fold(0.0, (sum, product) => sum + product.productAccount);

    // final actualToAccount = selectedProducts.fold(0.0, (sum, product) => sum + (product.actualToAccount ?? 0));

    // final amountPaid = selectedProducts.fold(0.0, (sum, product) => sum + (product.productAccount + product.productInterest));

    final selectedProducts = confirmResponse!.data!.list.where((product) => product.isSelected).toList();
    final totalLoanAmount = selectedProducts.fold(0.0,
            (sum, product) => couponCalcResponse?.data!.newLoanAmount ?? sum + (product.productAccount));
    final actualToAccount = selectedProducts.fold(0.0,
            (sum, product) => couponCalcResponse?.data!.actualToAccountMoney ?? sum + (product.actualToAccount ?? 0));
    final amountPaid = couponCalcResponse?.data!.newLoanAmount != null
        ? (couponCalcResponse!.data!.newLoanAmount ?? 0) + (couponCalcResponse!.data!.rent ?? 0)
        : selectedProducts.fold(0.0, (sum, product) => sum + (product.productAccount ?? 0) + (product.productInterest ?? 0));
    final originalTotalLoanAmount = selectedProducts.fold(0.0, (sum, product) => sum + (product.productAccount ?? 0));

    final repaymentDate = confirmResponse!.data!.repayDate;
    final bankName = confirmResponse!.data!.bankCardName;
    final bankCardNo = confirmResponse!.data!.bankCardNo;
    final maskedCardNo = _maskCardNumber(bankCardNo);

    return _buildScaffold(
      body: Stack(
          children: [
            SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.orange,
                  width: 1,
                ),
              ),
              child: Column(
                children: [
                  const Text(
                    'Total loan amount',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  selectedCouponId != null ? RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                      children: [
                        TextSpan(
                          text: 'GHS ${_formatAmount(totalLoanAmount)}\n',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                            decoration: TextDecoration.none,
                          ),
                        ),
                        TextSpan(
                          text: 'GHS ${_formatAmount(originalTotalLoanAmount)}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.normal,
                            color: Colors.grey,
                            decoration: TextDecoration.lineThrough,
                          ),

                        ),
                      ],
                    ),
                  ) : Text('GHS ${_formatAmount(originalTotalLoanAmount)}',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  _buildRowItem('Actual amount received', 'GHS ${_formatAmount(actualToAccount)}'),
                  // const Divider(),
                  _buildRowItem('Due amount', 'GHS ${_formatAmount(amountPaid)}'),
                  // const Divider(),
                  _buildRowItem('Due date', repaymentDate),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // if (cacheFlag == 0)
            //   _buildCouponSection(),
            // const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: Text(
                '* Better credit, higher limit',
                style: const TextStyle(fontSize: 16,color:Colors.black,fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),

            // if (_selectedProducts.isNotEmpty)
            //   Column(
            //     children: _selectedProducts.map((product) => _buildSelectedProductItem(product)).toList(),
            //   ),

            // if (confirmResponse!.data.list.isNotEmpty)
            //   Column(
            //     children: confirmResponse!.data.list
            //         .where((product) => product.isSelected)
            //         .map((product) => _buildSelectedProductItem(product))
            //         .toList(),
            //   ),

            // if (confirmResponse!.data.list.isNotEmpty)
            //   Column(
            //     children: confirmResponse!.data.list
            //         .map((product) => _buildSelectedProductItem(product))
            //         .toList(),
            //   ),
            _buildProductList(),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: Text('* The loan amount will be transferred to the following account.',
                style: const TextStyle(fontSize: 13,color:Colors.black,fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFE5FFF0),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.account_balance_wallet, color: Colors.orange),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          bankName,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(maskedCardNo),
                      ],
                    ),
                  ),
                  // IconButton(
                  //   icon: const Icon(Icons.edit, color: Colors.blue),
                  //   onPressed: () {
                  //     AnalyticsService.logClickEvent(
                  //       'edit_bank_card',
                  //       {
                  //         'page': 'loan_confirmation_page',
                  //         'user_id': UserDataHelper.getPhoneNumber(),
                  //         'bank_name': bankName,
                  //       },
                  //     );
                  //     _confirmBankChangeAndNavigate();
                  //   },
                  // ),
                ],
              ),
            ),

            if (!_isAutoLoanCancelled &&
                _remainingSeconds > 0 &&
                widget.isResetCountDownTime == 1)
              _buildCountDownWidget(),
            Row(
              children: [
                Checkbox(
                  value: _isPrivacyAgreed,
                  onChanged: (value) {
                    setState(() {
                      _isPrivacyAgreed = value ?? true;
                    });
                  },
                ),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      text: 'I have read and agree the ',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                      children: [
                        TextSpan(
                          text: 'Privacy Policy.',
                          style: const TextStyle(fontSize: 12, color: Colors.teal,decoration: TextDecoration.underline),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => PrivacyPolicyPage()),
                              );
                            },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isPrivacyAgreed ? AppColors.primaryColor : Colors.grey,
                  minimumSize: const Size(double.infinity, 48),
                  // enabled: _isPrivacyAgreed,
                ),
                onPressed: () async {
                  if (!_isPrivacyAgreed) return;
                  _isSubmitting ? null : _submitLoan();
                  // if (kIsWeb) {
                  //   // await AnalyticsService.checkInWithWebGeolocation('Loan Confirmation');
                  // } else {
                  //   await AnalyticsService.checkInWithGeolocator('Loan Confirmation');
                  // }
                  // AnalyticsService.logClickEvent(
                  //   'confirm_loan',
                  //   {
                  //     'page': 'loan_confirmation_page',
                  //     'user_id': UserDataHelper.getPhoneNumber(),
                  //     'total_loan_amount': totalLoanAmount,
                  //     'actual_to_account': actualToAccount,
                  //     'amount_paid': amountPaid,
                  //   },
                  // );
                },
                child:   _isSubmitting
                    ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white)),
                ) :const Text('Confirm', style: TextStyle(fontSize: 16, color: Colors.white)),
              ),
            ),
            const SizedBox(height: 8),

            if (!_isAutoLoanCancelled &&
                _remainingSeconds > 0 &&
                widget.isResetCountDownTime == 1)
              InkWell(
                onTap: () {
                  // AnalyticsService.logClickEvent(
                  //   'cancel_auto_loan',
                  //   {
                  //     'page': 'loan_confirmation_page',
                  //     'user_id': UserDataHelper.getPhoneNumber(),
                  //     'remaining_seconds': _remainingSeconds,
                  //   },
                  // );
                  _showCancelAutoLoanDialog();
                },
                child: const Text(
                  'Cancel automatic submission',
                  style: TextStyle(fontSize: 14, color: Colors.orange, decoration: TextDecoration.underline),
                ),
              ),
          ],
        ),
      ),
            if (isLoading)
              const CouponLoadingDialog(),
          ],
      ),
    );
  }

  // void _onProductSelectToggle(ProductConfirmRes product) {
  //   final selectedCount = confirmResponse!.data.list.where((p) => p.isSelected).length;
  //
  //   if (!product.isSelected || selectedCount > 1) {
  //     setState(() {
  //       product.isSelected = !product.isSelected;
  //     });
  //     _fetchConfirmationDataWithReset();
  //     _fetchCouponList();
  //   } else {
  //     SnackBarHelper.showSnackBar( 'You cannot cancel the selection of the last product.');
  //   }
  // }

  // Widget _buildProductList() {
  //   final list = confirmResponse!.data.list;
  //   if (list.isEmpty) return const SizedBox();
  //   return Column(
  //     children: list.map((product) => _buildProductItem(product)).toList(),
  //   );
  // }

  Widget _buildProductList() {
    if (_allProducts.isEmpty) return const SizedBox();
    return Column(
      children: _allProducts.map((product) => _buildProductItem(product)).toList(),
    );
    // if (confirmResponse == null || confirmResponse!.data.list.isEmpty) return const SizedBox();
    // return Column(
    //   children: confirmResponse!.data.list.map((product) => _buildProductItem(product)).toList(),
    // );
  }

  Widget _buildProductItem(ProductConfirmRes product) {
    final productLogo = product.productLogo;
    final productName = product.productName ?? 'Product';
    final loanAmount = _formatAmount(product.productAccount ?? 0);
    final dueDate = product.dueDate ?? 'N/A';

    return GestureDetector(
      onTap: () => _onProductSelectToggle(product),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFE5E5E5)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(
              product.isSelected ? Icons.check_circle : Icons.check_circle_outline,
              color: product.isSelected ? Colors.green : Colors.grey,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (cacheFlag == 0)
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: Image.network(
                            productLogo.replaceFirst("http://", "https://") ?? '',
                            width: 28,
                            height: 28,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Image.asset(
                                'assets/images/icon_progress_image.png',
                                width: 28,
                                height: 28,
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(productName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  const SizedBox(height: 4),
                  _buildRowItem('Loan amount', 'GHS $loanAmount'),
                  _buildRowItem('Due date', ' $dueDate'),
                ],
              ),
            ),
            // IconButton(
            //   icon: const Icon(Icons.cancel, color: Colors.grey),
            //   onPressed: () => _onProductSelectToggle(product),
            // ),
          ],
        ),
      ),
    );
  }

  void _onProductSelectToggle(ProductConfirmRes product) {

    final selectedCount = _allProducts.where((p) => p.isSelected).length;

    // final selectedCount = confirmResponse!.data.list.where((p) => p.isSelected).length;

    if (product.isSelected && selectedCount == 1) {
      SnackBarHelper.showSnackBar( 'You cannot cancel the selection of the last product.');
      return;
    }


    if (couponListResponse != null &&
        couponListResponse!.data!.coupons.isNotEmpty &&
        !product.isSelected) {


      if (product.isSelected == false) {
        SnackBarHelper.showSnackBar( 'When using a coupon, all products must be selected.');
        return;
      }
    }

    setState(() {
      product.isSelected = !product.isSelected;
    });

    _fetchConfirmationDataWithReset();
    // _fetchCouponList();
  }

  // void _onProductSelectToggle(ProductConfirmRes product) {
  //   final selectedCount = confirmResponse!.data.list.where((p) => p.isSelected).length;
  //
  //   if (product.isSelected && selectedCount == 1) {
  //     SnackBarHelper.showSnackBar( 'You cannot cancel the selection of the last product.');
  //     return;
  //   }
  //
  //   if (couponListResponse != null &&
  //       couponListResponse!.data.coupons.isNotEmpty &&
  //       product.isSelected) {
  //     SnackBarHelper.showSnackBar( 'When using a coupon, all products must be selected.');
  //     return;
  //   }
  //
  //   setState(() {
  //     product.isSelected = !product.isSelected;
  //   });
  //   _fetchConfirmationDataWithReset();
  //   _fetchCouponList();
  // }

  Widget _buildSelectedProductItem(ProductConfirmRes product) {
    final productLogo = product.productLogo;
    final productName = product.productName ?? 'Product';
    final loanAmount = _formatAmount(product.productAccount ?? 0);
    final dueDate = product.dueDate ?? 'N/A';

    return GestureDetector(
      onTap: () => _onProductSelectToggle(product),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFE5E5E5)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(
              product.isSelected ? Icons.check_circle : Icons.check_circle_outline,
              color: product.isSelected ? Colors.green : Colors.grey,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (cacheFlag == 0)
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: Image.network(
                            productLogo.replaceFirst("http://", "https://") ?? '',
                            width: 28,
                            height: 28,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) {
                                return child;
                              } else {
                                return const CircularProgressIndicator();
                              }
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Image.asset(
                                'assets/images/icon_progress_image.png',
                                width: 28,
                                height: 28,
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(productName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  const SizedBox(height: 4),
                  _buildRowItem('Loan amount', 'GHS $loanAmount'),
                  _buildRowItem('Due date', ' $dueDate'),
                ],
              ),
            ),
            // IconButton(
            //   icon: const Icon(Icons.cancel, color: Colors.grey),
            //   onPressed: () => _onProductSelectToggle(product),
            // ),
          ],
        ),
      ),
    );
  }


  Widget _buildScaffold({required Widget body}) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Loan confirmation', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          // onPressed: () => Navigator.of(context).pop(),
          onPressed: () {
            widget.onBack();
            Navigator.pushReplacementNamed(context, '/home');
          },
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.headset_mic, color: AppColors.primaryColor),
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
      backgroundColor: Colors.white,
      body: body,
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

  Widget _buildRowItem(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 14, color: Colors.grey[800])),
        Text(value, style: const TextStyle(fontSize: 14,fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildCountDownWidget() {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    final timeStr = '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    final tips = confirmResponse?.data!.autoConfirmTips.trim() ?? '';
    return Container(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 64,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primaryColor,
              border: Border.all(color: AppColors.primaryColor, width: 1),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              timeStr,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              tips,
              style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
              softWrap: true,
            ),
          ),
        ],
      ),
    );
  }
}

