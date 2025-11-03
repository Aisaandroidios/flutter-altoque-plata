import 'dart:convert';
import 'package:altoqueplata/utils/app_colors.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../basa/constant/request_headers.dart';
import '../basa/constant/api_urls.dart';
import '../common/snackBarHelper.dart';
import '../common/userDataHelper.dart';
import '../models/bank_card_data.dart';
import '../services/bank_card_api_service.dart';

import '../widgets/confirm_bank_card_dialog.dart';



enum BankCardMode { add, update }

class BankCardFormPage extends StatefulWidget {
  final BankCardMode mode;
  final BankCardInfo? bankCardInfo;
  const BankCardFormPage({Key? key, required this.mode, this.bankCardInfo})
      : super(key: key);

  @override
  _BankCardFormPageState createState() => _BankCardFormPageState();
}

class _BankCardFormPageState extends State<BankCardFormPage> {
  final _formKey = GlobalKey<FormState>();
  final BankCardApiService _apiService = BankCardApiService();
  final Dio dio = Dio();

  late TextEditingController _bankCardNoController;


  String? _selectedBankId;
  String? _selectedBankType;


  List<Map<String, String>> _bankTypes = [];

  List<dynamic> _bankList = [];

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();


    _bankCardNoController = TextEditingController(
      text: widget.mode == BankCardMode.update ? widget.bankCardInfo?.bankCardNo ?? '' : '',
    );


    if (widget.mode == BankCardMode.update && widget.bankCardInfo != null) {
      _selectedBankId = widget.bankCardInfo!.bankId.toString();
      _selectedBankType = widget.bankCardInfo!.bankType.toString();
    }

    _fetchDropdownData();
  }

  Future<void> _fetchDropdownData() async {
    try {
      final options =
      Options(headers: await RequestHeaders.commonAppXwwwFormHeaders);
      final response = await dio.get(
        '${ApiUrls.services}${ApiUrls.checkACPElementinfoUrl}',
        queryParameters: {'step': 3},
        options: options,
      );

      if (response.statusCode == 200 && response.data['code'] == 200) {
        final data = response.data['data'];
        if (data != null && data['stepInfoList'] != null && data['stepInfoList'] is List) {
          List<dynamic> stepInfoList = data['stepInfoList'];
          if (stepInfoList.isNotEmpty) {
            // 遍历 entries 寻找对应的 key
            List<dynamic> entries = stepInfoList[0]['entries'] ?? [];

            // 获取账号类型数据，key 为 "hjg45tiorgf"
            final bankTypeEntry = entries.firstWhere(
                  (entry) => entry['key'] == 'hjg45tiorgf',
              orElse: () => null,
            );
            if (bankTypeEntry != null && bankTypeEntry['selectList'] != null) {
              setState(() {
                _bankTypes = List<Map<String, String>>.from(
                  bankTypeEntry['selectList'].map((item) => {
                    'key': item['key'].toString(),
                    'value': item['value'].toString(),
                  }),
                );
              });
            }

            // 获取银行列表数据，key 为 "dfg4uitjnrds3"
            final bankNameEntry = entries.firstWhere(
                  (entry) => entry['key'] == 'dfg4uitjnrds3',
              orElse: () => null,
            );
            if (bankNameEntry != null && bankNameEntry['selectList'] != null) {
              setState(() {
                _bankList = bankNameEntry['selectList'];
              });
            } else {
              // 若返回为空，则调用单独的接口获取银行列表
              await _fetchBankList();
            }
          }
        }
      }
    } catch (e) {
      // print('Error:$e');
      SnackBarHelper.showErrorSnackBar( "System error, please try again!");
    }
  }


  Future<void> _fetchBankList() async {
    try {
      final options =
      Options(headers: await RequestHeaders.commonAppXwwwFormHeaders);
      final response = await dio.get(
        '${ApiUrls.services}${ApiUrls.getBankListUrl}',
        options: options,
      );
      if (response.statusCode == 200 && response.data['code'] == 200) {
        setState(() {
          _bankList = response.data['data']['bankInfoList'] ?? [];
        });
      } else {
        SnackBarHelper.showSnackBar(

          response.data['msg'] != null && response.data['msg'].toString().isNotEmpty
              ? response.data['msg']
              : 'Error getting list of banks',
        );
      }
    } catch (e) {
      // print('Error:$e');
      SnackBarHelper.showErrorSnackBar( 'System error, please try again!');
    }
  }


  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedBankId == null) {
      SnackBarHelper.showErrorSnackBar( 'Please select a bank');
      return;
    }
    if (_selectedBankType == null) {
      SnackBarHelper.showErrorSnackBar( 'Please select the account type');
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => ConfirmBankCardDialog(
        cardNo: _bankCardNoController.text.trim(),
      ),
    );
    if (confirmed == null || !confirmed) return;

    setState(() {
      _isLoading = true;
    });

    bool success = false;
    String bankCardNo = _bankCardNoController.text.trim();

    if (widget.mode == BankCardMode.add) {
      success = await _apiService.addBankCardInfo(
        context,
        bankCardNo: bankCardNo,
        bankId: _selectedBankId!,
        bankType: _selectedBankType!,
      );
    } else if (widget.mode == BankCardMode.update && widget.bankCardInfo != null) {
      success = await _apiService.updateBankCardInfo(
        context,
        bankCardNo: bankCardNo,
        bankId: _selectedBankId!,
        bankType: _selectedBankType!,
        id: widget.bankCardInfo!.id,
      );
    }

    setState(() {
      _isLoading = false;
    });

    if (success) {
      SnackBarHelper.showSnackBar(
        widget.mode == BankCardMode.add
            ? 'Bank card added successfully'
            : 'Bank card updated successfully',
      );
      Navigator.pop(context, true);
    }
  }

  @override
  void dispose() {
    _bankCardNoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // AnalyticsService.logScreenView('bank_card_form_page_${UserDataHelper.getPhoneNumber()}');
    String title = widget.mode == BankCardMode.add
        ? 'Add Bank Card'
        : 'Update Bank Card';
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: Text(title, style: const TextStyle(color: Colors.white)),
        backgroundColor: AppColors.primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Account Type',
                  border: OutlineInputBorder(),
                ),
                value: _selectedBankType,
                isExpanded: true,
                items: _bankTypes.map<DropdownMenuItem<String>>((item) {
                  return DropdownMenuItem<String>(
                    value: item['key'],
                    child: Text(item['value']!),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedBankType = val;
                  });
                },
                validator: (value) => value == null ? 'Please select the account type' : null,
              ),
              const SizedBox(height: 20),
              // 下拉框：银行列表（Nombre del banco）
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Select the Bank',
                  border: OutlineInputBorder(),
                ),
                value: _selectedBankId,
                isExpanded: true,
                items: _bankList.map<DropdownMenuItem<String>>((bank) {
                  if (bank.containsKey('id')) {
                    return DropdownMenuItem<String>(
                      value: bank['id'].toString(),
                      child: Text(bank['bankName'].toString()),
                    );
                  } else {
                    return DropdownMenuItem<String>(
                      value: bank['key'].toString(),
                      child: Text(bank['value'].toString()),
                    );
                  }
                }).toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedBankId = val;
                  });
                },
                validator: (value) => value == null ? 'Please select a bank' : null,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _bankCardNoController,
                decoration: const InputDecoration(
                  labelText: 'Card number',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (val) => val == null || val.isEmpty ? 'Enter the card number' : null,
              ),
              Spacer(),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  'Use the bank account associated with your ID.do not use other people accounts to avoid loan defaults.',
                  style: TextStyle(color: Colors.orange),
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  backgroundColor: AppColors.primaryColor,
                ),
                child: Text(
                  widget.mode == BankCardMode.add ? 'Add Card' : 'Update Card',
                  style: TextStyle(color: Colors.white),
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }
}
