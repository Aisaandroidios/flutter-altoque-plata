import 'dart:math';
import 'package:flutter/material.dart';
import '../common/SnackBarHelper.dart';
import '../common/userDataHelper.dart';
import '../models/bank_card_data.dart';
import '../services/bank_card_api_service.dart';

import '../utils/app_colors.dart';
import 'bank_card_form_page.dart';

class BankCardListPage extends StatefulWidget {
  const BankCardListPage({Key? key}) : super(key: key);

  @override
  _BankCardListPageState createState() => _BankCardListPageState();
}

class _BankCardListPageState extends State<BankCardListPage> {
  late Future<BankCardListResponse?> _futureBankCards;
  final BankCardApiService _apiService = BankCardApiService();


  BankCardInfo? _selectedCard;

  @override
  void initState() {
    super.initState();
    _refreshBankCardList();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _refreshBankCardList() {
    setState(() {
      _futureBankCards = _apiService.queryUserBankCardList(context);
    });
  }

  final List<Color> _cardColors = [
    Colors.blueGrey,
    Colors.orange,
    Colors.green,
    Colors.purple,
    Colors.brown,
  ];


  String _maskCardNumber(String cardNo) {
    if (cardNo.length <= 4) return cardNo;
    return '**** **** ${cardNo.substring(cardNo.length - 4)}';
  }


  Future<void> _setDefaultCard() async {
    if (_selectedCard == null) {
      SnackBarHelper.showSnackBar("Please select a card.");
      return;
    }
    final success = await _apiService.setDefaultBankCard(
      context,
      _selectedCard!.id,
    );
    if (success) {
      SnackBarHelper.showSnackBar( "Default card set successfully.");
      _refreshBankCardList();
    }
  }


  Future<void> _deleteBankCard(BankCardInfo card) async {
    bool confirm =
        await showDialog<bool>(
          context: context,
          builder:
              (context) => AlertDialog(
                title: const Text('Delete Card'),
                content: const Text('Are you sure you want to delete this card?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('ok'),
                  ),
                ],
              ),
        ) ??
        false;

    if (!confirm) {
      return;
    }
    final success = await _apiService.deleteBankCardInfo(context, card.id);
    if (success) {
      SnackBarHelper.showSnackBar( "Card successfully removed.");
      _refreshBankCardList();
    }
  }

  @override
  Widget build(BuildContext context) {
    // AnalyticsService.logScreenView('bank_card_list_page_${UserDataHelper.getPhoneNumber()}');
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Bank Cards',
          style: TextStyle(color: Colors.white, fontSize: 20),
        ),
        backgroundColor: AppColors.primaryColor,
        elevation: 0,
        centerTitle: true,
        leading: BackButton(color: Colors.white),
      ),
      body: FutureBuilder<BankCardListResponse?>(
        future: _futureBankCards,
        builder: (context, snapshot) {
          Widget content;
          if (snapshot.connectionState == ConnectionState.waiting) {
            // 正在加载中
            content = const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            // 出错时显示错误信息
            content = Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data == null) {
            // 没有数据时提示
            content = const Center(child: Text('Error getting data'));
          } else {
            final bankData = snapshot.data!.data!;
            final bankCards = bankData.userBankCardInfoRespList;
            if (bankCards.isEmpty) {
              content = Center(
                child: Text(
                  'No bank cards available yet',
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),
              );
            } else {
              content = ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: bankCards.length,
                itemBuilder: (context, index) {
                  final card = bankCards[index];
                  final Color bgColor = _cardColors[index % _cardColors.length];
                  return _buildBankCardItem(card, bgColor);
                },
              );
            }
          }
          return Column(
            children: [
              Expanded(child: content),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Text(
                  snapshot.hasData
                      ? 'You can add up to ${snapshot.data!.data!.bankCardMaxNum} Bank accounts. '
                      'If the added bank account is unavailable and needs to be replaced, please contact customer service.'
                      : 'Please try again later.',
                  textAlign: TextAlign.left,
                  style: TextStyle(fontSize: 12, color: Colors.deepOrangeAccent),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 8),
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          side: const BorderSide(color: AppColors.primaryColor),
                          // shape: RoundedRectangleBorder(
                          //   borderRadius: BorderRadius.circular(8),
                          // ),
                          minimumSize: const Size(double.infinity, 48),
                        ),
                        onPressed: _setDefaultCard,
                        child: const Text(
                          'Set as default',
                          style: TextStyle(color: AppColors.textPrimary),
                        ),
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryColor,
                          // shape: RoundedRectangleBorder(
                          //   borderRadius: BorderRadius.circular(8),
                          // ),
                          minimumSize: const Size(double.infinity, 48),
                        ),
                        onPressed: () {
                          // 新增银行卡
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const BankCardFormPage(
                                mode: BankCardMode.add,
                              ),
                            ),
                          ).then((value) {
                            if (value == true) _refreshBankCardList();
                          });
                        },
                        child: const Text(
                          'Add bank account',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBankCardItem(BankCardInfo card, Color bgColor) {
    final bool isSelected = _selectedCard?.id == card.id;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCard = card;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: isSelected ? Border.all(color: Colors.blue, width: 2) : null,
        ),
        child: Row(
          children: [
            Icon(
              card.priority > 0
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              color: card.priority > 0 ? Colors.greenAccent : Colors.white,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    card.bankName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _maskCardNumber(card.bankCardNo),
                    style: const TextStyle(fontSize: 14, color: Colors.white),
                  ),
                ],
              ),
            ),
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => BankCardFormPage(mode: BankCardMode.update, bankCardInfo: card),
                  ),
                ).then((value) {
                  if (value == true) _refreshBankCardList();
                });
              },
              child: const Icon(Icons.edit, color: Colors.white),
            ),
            // const SizedBox(width: 8),
            // InkWell(
            //   onTap: () => _deleteBankCard(card),
            //   child: const Icon(Icons.delete, color: Colors.white),
            // ),
          ],
        ),
      ),
    );
  }
}
