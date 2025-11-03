import 'package:altoqueplata/pages/repayment_submit_page.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../common/SnackBarHelper.dart';
import '../common/contact_page.dart';
import '../common/userDataHelper.dart';
import '../models/repayment_data.dart';
import '../services/repayment_api_service.dart';

import '../utils/app_colors.dart';
import '../widgets/my_loading_dialog.dart';
import 'repayment_all_submit_page.dart';

class RepaymentPage extends StatefulWidget {
  const RepaymentPage({Key? key}) : super(key: key);

  @override
  State<RepaymentPage> createState() => RepaymentPageState();
}

class RepaymentPageState extends State<RepaymentPage> {
  final RepaymentApiService _apiService = RepaymentApiService();
  final Map<String, bool> _selectedMap = {};
  List<RepaymentItem> _items = [];
  int cacheFlag = 0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _getCacheData();
    _loadRepaymentData();
  }

  @override
  void dispose() {
    _apiService.dispose();
    _selectedMap.clear();
    _items.clear();
    cacheFlag = 0;
    _isLoading = false;

    super.dispose();
  }

  Future<void> _getCacheData() async {
    cacheFlag = await UserDataHelper.getCacheData() ?? 0;
  }

  Future<void> _loadRepaymentData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await _apiService.fetchRepaymentData(context);
      if (response != null) {
        setState(() {
          _items = response.data!;
          _selectedMap.clear();
          for (var item in _items) {
            _selectedMap[item.appOrderId] = true;
          }
        });
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _refreshData() async {
    await _loadRepaymentData();
  }

  String formatAmount(num amount) {
    final formatter = NumberFormat('#,##0.###', 'en_GH');
    return formatter.format(amount);
  }

  num get totalSelectedAmount {
    num total = 0;
    for (var item in _items) {
      if (_selectedMap[item.appOrderId] == true) {
        total += item.repayAmount;
      }
    }
    return total;
  }

  List<String> get selectedOrderIds {
    return _items
        .where((item) => _selectedMap[item.appOrderId] == true)
        .map((item) => item.appOrderId)
        .toList();
  }

  List<String> get selectedProductCodes {
    return _items
        .where((item) => _selectedMap[item.productSetCode] == true)
        .map((item) => item.productSetCode)
        .toList();
  }

  void _toggleSelect(int index) {
    final id = _items[index].appOrderId;
    if (_selectedMap.values.where((value) => value).length == 1 && _selectedMap[id] == true) {
      // SnackBarHelper.showSnackBar( "You must select at least one order");
      return;
    }
    setState(() {
      _selectedMap[id] = !(_selectedMap[id] ?? true);
    });
  }

  void _goToRepaymentSubmitPage({required List<String> orderIds}) {
    // AnalyticsService.logClickEvent('repayment_button_click', {'button_name': 'Go to Repayment_Submit_Page'});
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RepaymentSubmitPage(orderIds: orderIds)
      ),
    ).then((_) => _refreshData());
  }

  void _goToAllRepaymentSubmitPage({required List<String> orderIds, required List<String> productCodes}) {
    // AnalyticsService.logClickEvent('repayment_all_button_click', {'button_name': 'Go to Repayment_All_Submit_Page'});
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AllRepaymentSubmitPage(orderIds: orderIds, productCodes: productCodes),
      ),
    ).then((_) => _refreshData());
  }

  Future<void> refreshData() async {
    var oldSelectedMap = Map<String, bool>.from(_selectedMap);
    await _loadRepaymentData();
    setState(() {
      _selectedMap.clear();
      for (var item in _items) {
        _selectedMap[item.appOrderId] = oldSelectedMap[item.appOrderId] ?? true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // AnalyticsService.logScreenView('repayment_page_\${UserDataHelper.getPhoneNumber()}');
    return Stack(
      children: [
        Scaffold(
          body: Column(
            children: [
              Container(
                height: 160,
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(0),
                      child: Image.asset(
                        'assets/images/banner_refund_top.png',
                        width: double.infinity,
                        height: 160,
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
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _refreshData,
                  child: _items.isEmpty
                      ? EmptyView(onReload: _loadRepaymentData)
                      : ListView.builder(
                    itemCount: _items.length,
                    itemBuilder: (context, index) {
                      final item = _items[index];
                      final isSelected = _selectedMap[item.appOrderId] ?? true;
                      return GestureDetector(
                        onTap: () => _toggleSelect(index),
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white70,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  if (cacheFlag == 0)
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: Image.network(
                                        item.productLogo,
                                        width: 24,
                                        height: 24,
                                        errorBuilder: (_, __, ___) => Image.asset(
                                          "assets/images/ic_lishi.png",
                                          width: 24,
                                        ),
                                      ),
                                    ),
                                  const SizedBox(width: 12),
                                  if (cacheFlag == 0)
                                    Expanded(
                                      child: Text(item.productName, style: const TextStyle(fontSize: 16)),
                                    ),
                                  Image.asset(
                                    isSelected
                                        ? "assets/images/icons8-checked-checkbox-60.png"
                                        : "assets/images/icons8-checked-checkbox-50.png",
                                    width: 24,
                                    height: 24,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              const Divider(),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Text(
                                    "GHS ${formatAmount(item.repayAmount)}",
                                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: item.orderStatus == 5 || item.remainingDays >= 0
                                          ? Colors.red[50]
                                          : Colors.red[100],
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      item.orderStatus == 5
                                          ? "Processing"
                                          : item.remainingDays >= 0
                                          ? "Outstanding"
                                          : "Overdue",
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: item.remainingDays < 0 ? const Color(0xffeb1919) : Colors.red,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  GestureDetector(
                                    onTap: () => _goToRepaymentSubmitPage(orderIds: [item.appOrderId]),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryColor,
                                        borderRadius: BorderRadius.circular(30),
                                      ),
                                      child: const Text(
                                        "Repayment >",
                                        style: TextStyle(color: Colors.white, fontSize: 13),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Text(
                                    "Due date",
                                    style: TextStyle(fontSize: 12, color: Color(0xFF999999)),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(item.repayDateStr, style: const TextStyle(fontSize: 12)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              if (_items.isNotEmpty)
                Container(
                  color: AppColors.primaryColor,
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: GestureDetector(
                    onTap: () => _goToAllRepaymentSubmitPage(orderIds: selectedOrderIds, productCodes: selectedProductCodes),
                    child: Text(
                      'Repay: GHS ${formatAmount(totalSelectedAmount)}',
                      style: const TextStyle(color: Colors.white, fontSize: 18),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (_isLoading) const CouponLoadingDialog(),
      ],
    );
  }
}

class EmptyView extends StatelessWidget {
  final VoidCallback onReload;

  const EmptyView({super.key, required this.onReload});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset('assets/images/load_empty.png', width: 160, height: 160),
          const SizedBox(height: 12),
          const Text(
            'No data available at the moment',
            style: TextStyle(fontSize: 14, color: Color(0xFF142C68)),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: onReload,
            child: const Text(
              'Click on me again',
              style: TextStyle(fontSize: 14, color: Color(0xFF142C68), fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
