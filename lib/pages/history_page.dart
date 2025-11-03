import 'dart:async';
import 'package:altoqueplata/pages/repayment_submit_page.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../common/userDataHelper.dart';
import '../services/order_history_api_service.dart';
import '../models/history_order_data.dart';
import '../models/settled_contract_data.dart';

import '../utils/app_colors.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({Key? key}) : super(key: key);

  @override
  _HistoryPageState createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  bool _isLoading = false;
  List<OrderHistoryItem> _historyData = [];
  final List<CheckoutOrderItem> _checkoutOrders = [];
  final ScrollController _scrollController = ScrollController();
  int _pageIndex = 1;
  final OrderHistoryApiService _service = OrderHistoryApiService();
  int _cacheFlag = 0;

  @override
  void initState() {
    super.initState();
    _fetchOrders();
    _fetchCheckoutOrders(_pageIndex);

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent) {
        _pageIndex++;
        _fetchCheckoutOrders(_pageIndex);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _fetchOrders() async {
    _cacheFlag = await UserDataHelper.getCacheData() ?? 0;
    setState(() => _isLoading = true);

    final orders = await _service.fetchOrderHistory(context, statusList: []);
    setState(() {
      _historyData = orders!;
      _isLoading = false;
    });
  }

  Future<void> _fetchCheckoutOrders(int pageIndex) async {
    final settledData = await _service.checkoutOderRequest(pageIndex);
    final list = settledData?.list ?? [];
    if (list.isNotEmpty) {
      setState(() {
        _checkoutOrders.addAll(list);
      });
    }
  }

  Future<void> _cancelCountdown(String appOrderId) async {
    final success = await _service.removeLoanCountDown(context, appOrderId);
    if (success) {
      setState(() {
        _checkoutOrders.clear();
        _pageIndex = 1;
      });
      await _fetchOrders();
      await _fetchCheckoutOrders(_pageIndex);
    }
  }

  String formatAmount(num amount) {
    final formatter = NumberFormat('#,##0.###', 'en_GH');
    return formatter.format(amount);
  }

  void _showHistoryOrderDetailDialog(OrderHistoryItem item) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          child: FractionallySizedBox(
            widthFactor: 1,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Stack(
                children: [
                  Positioned(
                    top: -10,
                    right: -10,
                    child: IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 30),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Center(
                          child: Text(
                            "Order details",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _buildDetailRow(
                          "Loan amount",
                          "GHS ${formatAmount(item.loanAmount)}",
                        ),
                        const SizedBox(height: 20),
                        _buildDetailRow(
                          "Actual amount received",
                          "GHS ${formatAmount(item.receiptAmount)}",
                        ),
                        const SizedBox(height: 20),
                        _buildDetailRow(
                          "Payment service fee",
                          "GHS ${formatAmount(item.loanAmount-item.receiptAmount)}",
                        ),
                        const SizedBox(height: 20),
                        _buildDetailRow(
                          "Interest",
                          "GHS ${formatAmount(item.interest)}",
                        ),
                        const SizedBox(height: 20),
                        _buildDetailRow(
                          "Amount Due",
                          "GHS ${formatAmount(item.repayAmount + item.interest)}",
                        ),
                        const SizedBox(height: 20),
                        _buildDetailRow("Terms", "${item.totalServiceDays} Days"),
                        const SizedBox(height: 20),
                        _buildDetailRow("Due date", item.repayDateStr),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.black)),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  void _showCheckoutOrderDetailDialog(CheckoutOrderItem item) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          child: FractionallySizedBox(
            widthFactor: 1,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Stack(
                children: [
                  Positioned(
                    top: -10,
                    right: -10,
                    child: IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 30),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Center(
                          child: Text(
                            "Details of the settled order",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _buildDetailRow("Order ID", item.appOrderId),
                        if(_cacheFlag == 0)
                        const SizedBox(height: 20),
                        if(_cacheFlag == 0)
                        _buildDetailRow("Product", item.productName),
                        const SizedBox(height: 20),
                        _buildDetailRow("Amount to Pay", "GHS ${formatAmount(item.repaidAmount)}"),
                        const SizedBox(height: 20),
                        _buildDetailRow("Due date", item.repayDate),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(
            'History',
            style: TextStyle(color: Colors.white, fontSize: 20),
          ),
          backgroundColor: AppColors.primaryColor,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_historyData.isEmpty && _checkoutOrders.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(
            'History',
            style: TextStyle(color: Colors.white, fontSize: 20),
          ),
          backgroundColor: AppColors.primaryColor,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
        body: const NoDataPage(),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'History',
          style: TextStyle(color: Colors.white, fontSize: 20),
        ),
        backgroundColor: AppColors.primaryColor,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _historyData.length,
              itemBuilder: (context, index) {
                final item = _historyData[index];
                return GestureDetector(
                  onTap: () => _showHistoryOrderDetailDialog(item),
                  child: OrderHistoryItemWidget(
                    item: item,
                    onCancel: _cancelCountdown,
                    cacheFlag:_cacheFlag,
                  ),
                );
              },
            ),
            if (_checkoutOrders.isNotEmpty) ...[
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _checkoutOrders.length,
                itemBuilder: (context, index) {
                  final item = _checkoutOrders[index];
                  return GestureDetector(
                    // onTap: () => _showCheckoutOrderDetailDialog(item),
                    child: CheckoutOrderItemCard(
                      item: item,
                      onCancel: _cancelCountdown,
                      cacheFlag:_cacheFlag,
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class NoDataPage extends StatelessWidget {
  const NoDataPage({super.key});

  @override
  Widget build(BuildContext context) {
    // AnalyticsService.logScreenView(
    //   'history_page_${UserDataHelper.getPhoneNumber()}',
    // );
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(
            'assets/images/bg_empty_loan_record.png',
            width: 200.0,
            height: 200.0,
          ),
          SizedBox(height: 20.0),
          Text(
            'There are currently no approved orders.',
            style: TextStyle(fontSize: 16.0, color: Colors.grey),
          ),
          Spacer(),
          GestureDetector(
            onTap: () {
              Navigator.pushNamed(context, '/home');
            },
            child: Container(
              width: double.infinity,
              height: 46.0,
              decoration: BoxDecoration(
                color: AppColors.primaryColor,
                borderRadius: BorderRadius.circular(30),
              ),
              alignment: Alignment.center,
              child: Text(
                'Go get the money now',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CheckoutOrderItemCard extends StatelessWidget {
  final CheckoutOrderItem item;
  final ValueChanged<String> onCancel;
  final int cacheFlag;

  const CheckoutOrderItemCard({
    Key? key,
    required this.item,
    required this.onCancel,
    required this.cacheFlag,
  }) : super(key: key);

  String formatAmount(num amount) {
    final formatter = NumberFormat('#,##0.###', 'en_GH');
    return formatter.format(amount);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white30,
          borderRadius: BorderRadius.circular(8.0),
          boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 4.0)],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (cacheFlag == 0)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Image.network(
                      item.productLogo.replaceFirst("http://", "https://") ?? '',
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
                  if (cacheFlag == 0)
                  Text(
                    item.productName,
                    style: const TextStyle(
                      fontSize: 16.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (cacheFlag == 0)
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color:  Colors.white,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text("Liquidated",
                      style: TextStyle(
                        fontSize: 11,
                        color:  Colors.indigoAccent,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                        Text(
                          "GHS ${formatAmount(item.repaidAmount)}",
                          style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                  ],
                ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const SizedBox(width: 6),
                  Text(
                    'Due date  ',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  Text(
                    item.repayDate,
                    style: TextStyle(fontSize: 12, color: Colors.black),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OrderHistoryItemWidget extends StatefulWidget {
  final OrderHistoryItem item;
  final ValueChanged<String> onCancel;
  final int cacheFlag;

  const OrderHistoryItemWidget({
    Key? key,
    required this.item,
    required this.onCancel,
    required this.cacheFlag,
  }) : super(key: key);

  @override
  _OrderHistoryItemWidgetState createState() => _OrderHistoryItemWidgetState();
}

class _OrderHistoryItemWidgetState extends State<OrderHistoryItemWidget> {
  late Timer _timer;
  int _countdownSeconds = 0;

  @override
  void initState() {
    super.initState();
    _countdownSeconds = widget.item.countdownTime ?? 0;
    if (_countdownSeconds > 0) {
      _startCountdown();
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_countdownSeconds > 0) {
          _countdownSeconds--;
        } else {
          _timer.cancel();
        }
      });
    });
  }

  String formatAmount(num amount) {
    final formatter = NumberFormat('#,##0.###', 'en_GH');
    return formatter.format(amount);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.0),
          boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 4.0)],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if(widget.cacheFlag == 0)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Image.network(
                      widget.item.productLogo.replaceFirst("http://", "https://",) ?? '',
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
                  if(widget.cacheFlag == 0)
                  Text(
                    widget.item.productName,
                    style: const TextStyle(
                      fontSize: 16.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if(widget.cacheFlag == 0)
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: widget.item.orderStatus == 5 || widget.item.remainingDays >= 0 ? Colors.blue[200] : Colors.red[100],
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      widget.item.orderStatus == 5
                          ? "Processing"
                          : widget.item.remainingDays >= 0
                          ? "Outstanding"
                          : "Overdue",
                      style: TextStyle(
                        fontSize: 11,
                        color: widget.item.remainingDays < 0 ?  Colors.red: Colors.indigoAccent,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Divider(),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    "GHS ${formatAmount(widget.item.repayAmount)}",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (!(widget.item.countdownTime != null && widget.item.countdownTime! > 0) &&
                            widget.item.orderStatus != 4)
                          Text(
                            widget.item.getOrderStatusText(),
                            style: TextStyle(
                              fontSize: 10.0,
                              fontWeight: FontWeight.bold,
                              color: _getStatusColor(widget.item.orderStatus),
                            ),
                          ),
                        if (widget.item.countdownTime != null && widget.item.countdownTime! > 0) ...[
                          const SizedBox(width: 8),
                          Container(
                            width: 64,
                            height: 30,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.primaryColor,
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(color: AppColors.primaryColor),
                            ),
                            child: Text(
                              "${_countdownSeconds ~/ 60}:${(_countdownSeconds % 60).toString().padLeft(2, '0')}",
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),

                          const SizedBox(width: 4),
                          OutlinedButton(
                            onPressed: () => widget.onCancel(widget.item.appOrderId),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primaryColor,
                              side: const BorderSide(color: AppColors.primaryColor),
                              backgroundColor: Colors.white,
                            ),
                            child: const Text('Cancel'),
                          ),
                        ],
                        if (widget.item.orderStatus == 4) ...[
                          const SizedBox(width: 8),
                          OutlinedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => RepaymentSubmitPage(
                                    orderIds: [widget.item.appOrderId],
                                  ),
                                ),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Colors.blue),
                              backgroundColor: AppColors.primaryColor,
                            ),
                            child: const Text("Repayment >"),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const SizedBox(width: 6),
                  Text(
                    'Due date  ',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  Text(
                    widget.item.repayDate,
                    style: TextStyle(fontSize: 12, color: Colors.black),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(int status) {
    switch (status) {
      case 3:
        return Colors.green;
      case 4:
        return Colors.red;
      case 6:
        return Colors.grey;
      case 7:
        return Colors.red;
      case 12:
        return Colors.orange;
      default:
        return Colors.black;
    }
  }
}
