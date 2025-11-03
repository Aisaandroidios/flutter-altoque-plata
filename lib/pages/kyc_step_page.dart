import 'dart:convert';
import 'dart:io';
import 'package:altoqueplata/utils/apps_flyer_helper.dart';
import 'package:contacts_service/contacts_service.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import '../common/contact_page.dart';
import '../services/api_service.dart';
import '../common/snackBarHelper.dart';
import '../basa/constant/request_headers.dart';
import '../basa/constant/api_urls.dart';
import '../common/userDataHelper.dart';
import '../services/startup_config_api_service.dart';
import '../utils/app_colors.dart';
import '../widgets/KYC_exit_dialog.dart';
import '../widgets/confirm_bank_card_dialog.dart';
import '../widgets/my_loading_dialog.dart';
import 'face_liveness_page.dart';
import 'face_recognition_page.dart';
import 'image_upload_page.dart';
import '../models/step_response.dart';

class KycStepPage extends StatefulWidget {
  const KycStepPage({Key? key}) : super(key: key);

  @override
  _KycStepPageState createState() => _KycStepPageState();
}

class _KycStepPageState extends State<KycStepPage> {
  late Dio dio;
  String token = '';
  bool isLoading = false;
  int filledStep = 0;
  int totalStep = 5;
  List<dynamic> processSteps = [];
  int currentStep = 0;
  Map<String, dynamic> stepData = {};
  Map<String, List<dynamic>> selectDataCache = {};
  Map<String, dynamic> dataMap = {};

  final ApiService apiService = ApiService();
  Map<String, List<dynamic>> provinceCityCache = {};
  String? selectedProvince;
  String? selectedCity;
  bool _isSubmitted = false;
  bool _showErrors = false;
  bool _isInitialLoading = false;
  final _formKey = GlobalKey<FormState>();
  String _pageTitle = '';
  final List<String> emailSuffixes = [
    '@icloud.com',
    '@gmail.com',
    '@yahoo.com',
    '@outlook.com',
    '@hotmail.com',
    '@zoho.com',
    '@protonmail.com',
  ];
  List<String> _faceLiveSteps = ["headNod"];
  final TextEditingController _emailController = TextEditingController();
  final Map<String, TextEditingController> _controllers = {};

  final Map<int, _ConfirmConfig> _confirmConfigs = {
    3: _ConfirmConfig(
      fieldKey: 'jhskdfg9854it',
      dialogBuilder: (value) => ConfirmBankCardDialog(cardNo: value),
    ),
    4: _ConfirmConfig(
      fieldKey: '435trgfdfer34',
      dialogBuilder: (value) => ConfirmBankCardDialog(cardNo:value,type: 1,),
    ),
  };

  @override
  void initState() {
    super.initState();
    dio = Dio();
    _loadToken();
    _fetchAcquisitionProgress();
    _emailController.text = '';
  }

  @override
  void dispose() {
    dio.close();
    dio = Dio();
    _controllers.forEach((_, controller) => controller.dispose());
    _emailController.dispose();
    ApiService.dispose();
    selectDataCache.clear();
    provinceCityCache.clear();
    dataMap.clear();
    _isSubmitted = false;
    _showErrors = false;
    _isInitialLoading = false;
    super.dispose();
  }

  Future<void> _fetchBankList() async {
    final options = Options(
      headers: await RequestHeaders.commonAppXwwwFormHeaders,
    );

    try {
      Response response = await dio.get(
        '${ApiUrls.services}${ApiUrls.getBankListUrl}',
        options: options,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['code'] == 200) {
          List<dynamic> bankList = data['data']['bankInfoList'];
          setState(() {

            processSteps.forEach((step) {
              for (var entry in step['entries']) {
                if (entry['key'] == 'dfg4uitjnrds3') {

                  entry['selectList'] =
                      bankList.map((bank) {
                        return {
                          'key': bank['id'].toString(),
                          'value': bank['bankName'],
                        };
                      }).toList();
                }
              }
            });
          });
        } else {
          SnackBarHelper.showErrorSnackBar(
            data['msg'] ?? 'Error fetching bank list',
          );
        }
      } else {
        SnackBarHelper.showErrorSnackBar('Error: Server error');
      }
    } catch (e) {
      print('Error:$e');
      SnackBarHelper.showErrorSnackBar( 'System error, please try again!');
    }
  }

  Future<void> _loadToken() async {
    String? savedToken = await UserDataHelper.getToken();
    setState(() {
      token = savedToken ?? '';
    });
  }

  Future<void> _fetchStartupConfig() async {
    final response = await StartupConfigApiService().fetchStartupConfig(context);
    if (response != null && response.code == 200 && response.data!.faceLiveStep.isNotEmpty) {
      final filteredSteps = response.data!.faceLiveStep
          .where((step) => step != "frontFaceStep")
          .map((step) => step.replaceAll("Step", ""))
          .toList();
      if (filteredSteps.isNotEmpty) {
        setState(() {
          _faceLiveSteps = filteredSteps;
        });
      }
      debugPrint("faceLiveStep :$_faceLiveSteps");
    }
  }

  Future<void> _fetchAcquisitionProgress() async {
    setState(() {
      isLoading = true;
    });

    final data = await apiService.fetchAcquisitionProgress(context);
    if (data != null) {
      setState(() {
        filledStep = data['filledStep'];
        totalStep = data['totalStep'];
        processSteps = data['processSteps'];
        currentStep = filledStep + 1;
      });
      if (processSteps.isNotEmpty) {
        if (totalStep < currentStep) {
          Navigator.pushReplacementNamed(context, '/home');
        } else {
          await _fetchStepElements(currentStep);
        }
      } else {
        SnackBarHelper.showSnackBar( 'No steps data available.');
      }
    } else {
      SnackBarHelper.showSnackBar( 'Progress could not be obtained.');
    }

    setState(() {
      isLoading = false;
    });
  }

  Future<void> _fetchStepElements(int step) async {
    setState(() {
      isLoading = true;
      _isInitialLoading = true;
    });

    final options = Options(
      headers: await RequestHeaders.commonAppXwwwFormHeaders,
    );

    try {
      Response response = await dio.get(
        '${ApiUrls.services}${ApiUrls.checkACPElementinfoUrl}',
        queryParameters: {'step': step},
        options: options,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['code'] == 200) {

          setState(() {
            _isInitialLoading = false;
            stepData = data['data'];
            processSteps = stepData['stepInfoList'];
            _pageTitle = stepData['stepInfoList'].firstWhere((s) => s['step'] == step)['pageTitle'];
            filledStep = step;
          });
          if (step == 1) {
            _populateProvinceCitySelectList();
          } else if (step == 3) {
            _fetchBankList();
          }
        } else {
          SnackBarHelper.showErrorSnackBar(
            data['msg'] ?? 'System error, please try again!',
          );
        }
      } else {
        SnackBarHelper.showErrorSnackBar('Error: Server error');
      }
    } catch (e) {

      SnackBarHelper.showErrorSnackBar( 'System error, please try again!');
    } finally {
      setState(() {
        isLoading = false;
        _isInitialLoading = false;
      });
    }
  }

  Future<void> _submitStepData() async {
    setState(() {
      _isInitialLoading = true;
      // isLoading = true;
      _isSubmitted = true;
    });

    final options = Options(headers: await RequestHeaders.commonAppJsonHeaders);

    List<Map<String, dynamic>> jsonParam = [];
    String provinceName = "";
    String cityName = "";
    if (selectedProvince != null && provinceCityCache['province'] != null) {
      provinceName =
          provinceCityCache['province']?.firstWhere(
            (province) => province['id'].toString() == selectedProvince,
          )['name'] ??
          '';
    }
    if (selectedCity != null && provinceCityCache['city'] != null) {
      cityName =
          provinceCityCache['city']?.firstWhere(
            (city) => city['id'].toString() == selectedCity,
          )['name'] ??
          '';
    }

    for (var step in processSteps) {
      if (step['step'] == 2) {
        for (var entry in step['entries']) {
          String key = entry['key'];
          dynamic value = stepData[key];
          if (entry['type'] == 8 && entry['submitValue'] != null) {
            jsonParam.add({'key': key, 'value': entry['submitValue']});
          }
          if (entry['key'] == '2345trfdw234' && value != null) {
            Map<String, dynamic> contactData = {'contactPhoneNumber': value};
            jsonParam.add({'key': key, 'value': json.encode(contactData)});
          } else if (entry['key'] == '2345tgfe43' && value != null) {
            Map<String, dynamic> contactData = {'contactPhoneNumber': value};
            jsonParam.add({'key': key, 'value': json.encode(contactData)});
          } else {
            if (value != entry['defaultText'] && value != null) {
              jsonParam.add({'key': key, 'value': value});
            }
          }
        }
      } else {
        for (var entry in step['entries']) {
          String key = entry['key'];
          dynamic value = stepData[key];

          if (entry['type'] == 8 && entry['submitValue'] != null) {
            jsonParam.add({'key': key, 'value': entry['submitValue']});
          }
          if (entry['key'] == 'fd32wqs' && value == null) {
            Map<String, dynamic> provinceCity = {
              'homeCity': cityName,
              'homeProvince': provinceName,
            };
            jsonParam.add({'key': key, 'value': json.encode(provinceCity)});
          } else {
            if (value != entry['defaultText']) {
              jsonParam.add({'key': key, 'value': value});
            }
          }
        }
      }
    }

    int processId = stepData['processId'] ?? 0;
    String postData = json.encode({
      'isUpdate': 0,
      'jsonParam': jsonParam,
      'processId': processId,
      'step': currentStep,
    });
    // print('jsonParam:$jsonParam');
    try {
      Response response = await dio.post(
        '${ApiUrls.services}${ApiUrls.submitAcpInfoUrl}',
        data: postData,
        options: options,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final stepResponse = StepResponseMapper.fromMap(data);
        // print("submitStepResponseData: $stepResponse");

        if (stepResponse.code == 200) {
          SnackBarHelper.showSnackBar( stepResponse.msg);
          if (totalStep <= currentStep) {
            // AnalyticsService.logClickEvent('KYC_info_submit_button_click', {
            //   'button_name': 'Go to home Page',
            // });
            AppsFlyerHelper.eventAutoOrder();
            Navigator.pushReplacementNamed(context, '/home');
          } else {
            // print("nextStep: ${stepResponse.data.nextStep}");
            setState(() {
              currentStep = stepResponse.data!.nextStep;
            });
            _fetchStepElements(currentStep);
          }
        } else {
          SnackBarHelper.showErrorSnackBar( stepResponse.msg);
        }
      } else {
        SnackBarHelper.showErrorSnackBar( 'Error: Server error');
      }
    } catch (e) {
      // print('Error:$e');
      SnackBarHelper.showErrorSnackBar( 'System error, please try again!');
    } finally {
      setState(() {
        isLoading = false;
        _isInitialLoading = false;
      });
    }
  }

  Future<void> _requestContactPermission(String key) async {
    var status = await Permission.contacts.status;
    if (status.isDenied) {
      status = await Permission.contacts.request();
    }
    if (status.isGranted || status.isLimited) {
      _selectContact(key);
    } else {
      SnackBarHelper.showErrorSnackBar('Contact permission denied');
    }
  }

  Future<void> _selectContact(String key) async {
    try {
      Contact? contact = await ContactsService.openDeviceContactPicker();
      if (contact != null && contact.phones!.isNotEmpty) {
        String phoneNumber = contact.phones!.first.value ?? '';
        setState(() {
          stepData[key] = phoneNumber;
          if (_controllers.containsKey(key)) {
            _controllers[key]!.text = phoneNumber;
          }
        });
        FocusScope.of(context).unfocus();
      }
    } catch (e) {
      // print('Error selecting contact: $e');
      SnackBarHelper.showErrorSnackBar( 'Error selecting contact');
    }
  }

  Future<void> _fetchProvincesCities() async {
    final options = Options(
      headers: await RequestHeaders.commonAppXwwwFormHeaders,
    );

    try {
      Response response = await dio.get(
        '${ApiUrls.services}${ApiUrls.getPCADataUrl}',
        options: options,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['code'] == 200) {
          setState(() {
            provinceCityCache = {
              'province': data['data']['province'],
              'city': data['data']['city'],
            };
          });
        } else {
          SnackBarHelper.showErrorSnackBar(
            data['msg'] ?? 'Error fetching provinces and cities data',
          );
        }
      } else {
        SnackBarHelper.showErrorSnackBar( 'Error: Server error');
      }
    } catch (e) {
      // print('Error:$e');
      SnackBarHelper.showErrorSnackBar( 'System error, please try again!');
    }
  }

  Future<void> _populateProvinceCitySelectList() async {
    await _fetchProvincesCities();

    setState(() {
      final provinces = provinceCityCache['province'] ?? [];
      final cities = provinceCityCache['city'] ?? [];
      final cityParentIds = cities.map((city) => city['parentId'] as int).toSet();
      final validProvinces = provinces.where((province) {
        final provinceId = province['id'] as int;
        return cityParentIds.contains(provinceId);
      }).toList();

      selectedProvince = validProvinces.isNotEmpty ? validProvinces[0]['id'].toString() : null;
      selectedCity = null;

      for (var step in processSteps) {
        for (var entry in step['entries']) {
          if (entry['selectList'] == null && entry['type'] == 2) {
            entry['selectList'] = validProvinces.map((province) {
              return {
                'key': province['id'].toString(),
                'value': province['name'],
              };
            }).toList();
          }
        }
      }
    });
  }

  void _onProvinceChanged(String? newProvince) {
    setState(() {
      selectedProvince = newProvince;
      selectedCity = null;
    });
    _fetchCitiesForProvince(newProvince);
  }

  Future<void> _fetchCitiesForProvince(String? provinceId) async {
    if (provinceId != null && provinceCityCache['city'] != null) {
      setState(() {
        selectedCity =
            provinceCityCache['city']
                ?.firstWhere(
                  (city) => city['parentId'] == int.parse(provinceId),
                )['id']
                .toString();
      });
    }
  }

  Widget _buildMailInputField(String key, String label, String currentValue) {
    return Autocomplete<String>(
      optionsBuilder: (TextEditingValue textEditingValue) {
        if (textEditingValue.text.isEmpty) {
          return const Iterable<String>.empty();
        }
        String input = textEditingValue.text.contains('@')
            ? textEditingValue.text.split('@')[0]
            : textEditingValue.text;
        return emailSuffixes.map((suffix) => '$input$suffix');
      },
      onSelected: (String selection) {
        setState(() {
          stepData[key] = selection;
        });
      },
      fieldViewBuilder: (BuildContext context, TextEditingController textEditingController,
          FocusNode focusNode, VoidCallback onFieldSubmitted) {
        if (stepData[key] != null && textEditingController.text.isEmpty) {
          textEditingController.text = stepData[key]!;
        } else if (currentValue.isNotEmpty && textEditingController.text.isEmpty) {
          textEditingController.text = currentValue;
        }
        return TextFormField(
          controller: textEditingController,
          focusNode: focusNode,
          decoration: InputDecoration(
            labelText: label,
            hintText: currentValue.isEmpty ? label : '',
            border: const OutlineInputBorder(),
            errorText: _isSubmitted && (textEditingController.text.trim().isEmpty)
                ? 'This field is required'
                : null,
          ),
          onChanged: (val) {
            setState(() {
              stepData[key] = val;
              if (val.trim().isNotEmpty) {
                _isSubmitted = false;
              }
            });
          },
          validator: (v) => (v == null || v.trim().isEmpty) ? 'This field is required' : null,
        );
      },
    );
  }

  Widget _buildProvinceCityDropdown(dynamic entry, String label, String currentValue) {
    if (provinceCityCache['province'] == null || provinceCityCache['city'] == null) {
      return Container();
    }

    final cityParentIds = (provinceCityCache['city'] as List<dynamic>)
        .map((city) => city['parentId'] as int)
        .toSet();

    final validProvinces = (provinceCityCache['province'] as List<dynamic>)
        .where((province) => cityParentIds.contains(province['id'] as int))
        .toList();

    if (validProvinces.isEmpty) {
      return const Text('There are no provinces with cities available');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          value: null,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
            errorText: selectedProvince == null && _isSubmitted
                ? 'This field is required'
                : null,
          ),
          isExpanded: true,
          items: validProvinces.map<DropdownMenuItem<String>>((province) {
            return DropdownMenuItem<String>(
              value: province['id'].toString(),
              child: Text(province['name']),
            );
          }).toList(),
          onChanged: _onProvinceChanged,
          hint: Text('Select $label'),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'This field is required';
            }
            return null;
          },
        ),
        const SizedBox(height: 20),
        if (selectedProvince != null)
          DropdownButtonFormField<String>(
            value: selectedCity,
            decoration: InputDecoration(
              labelText: 'City',
              border: const OutlineInputBorder(),
              errorText: selectedCity == null && _isSubmitted
                  ? 'This field is required'
                  : null,
            ),
            isExpanded: true,
            items: (provinceCityCache['city'] as List<dynamic>)
                .where((city) => city['parentId'] == int.parse(selectedProvince!))
                .map<DropdownMenuItem<String>>((city) {
              return DropdownMenuItem<String>(
                value: city['id'].toString(),
                child: Text(city['name']),
              );
            }).toList(),
            onChanged: (val) {
              setState(() {
                selectedCity = val;
              });
            },
            hint: const Text('Select City'),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'This field is required';
              }
              return null;
            },
          ),
      ],
    );
  }

  Widget _buildDropdownField(String key, String label, String currentValue, List? selectList) {
    Set<String> uniqueValues = Set<String>();
    bool isValidValue = false;

    if (selectList == null || selectList.isEmpty) {
      return DropdownButtonFormField<String>(
        value: null,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
          errorText: _isSubmitted ? 'This field is required' : null,
        ),
        items: [],
        isExpanded: true,
        onChanged: null,
        validator: (val) => _isSubmitted && (val == null || val.isEmpty) ? 'This field is required' : null,
      );
    }

    List<DropdownMenuItem<String>> items = selectList.map<DropdownMenuItem<String>>((item) {
      String value = item['value'].toString();
      String itemKey = item['key'].toString();

      if (uniqueValues.contains(value)) {
        value = itemKey;
      } else {
        uniqueValues.add(value);
      }

      if (itemKey == currentValue) {
        isValidValue = true;
      }

      return DropdownMenuItem<String>(
        value: itemKey,
        child: Text(value),
      );
    }).toList();

    if (!isValidValue && currentValue != 'Please choose') {
      currentValue = '';
    }

    return DropdownButtonFormField<String>(
      value: currentValue.isNotEmpty && isValidValue ? currentValue : null,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(),
        errorText: _isSubmitted && (currentValue.isEmpty || !isValidValue) ? 'This field is required' : null,
      ),
      items: items,
      isExpanded: true,
      onChanged: (val) {
        setState(() {
          stepData[key] = val;
        });
      },
      validator: (val) {
        if (val == null || val.isEmpty) {
          return 'This field is required';
        }
        return null;
      },
    );
  }

  Widget _buildImageUploadField(String key, String label, String code) {
    String type = (code == '40007') ? 'FRONT' : 'BACK';
    String imageUrl = stepData[key] ?? '';
    bool isValidValue = imageUrl.isNotEmpty;

    return Container(
      height: 220,
      width: double.infinity,
      margin: EdgeInsets.only(top: 20),
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _isSubmitted && !isValidValue ? Colors.red : Colors.grey.withOpacity(0.3),
          width: _isSubmitted && !isValidValue ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 5,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: GestureDetector(
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ImageUploadPage(type: type),
            ),
          );
          if (result != null && result['isSuccess']) {
            dataMap = result['data'];
            _handleOCRData(dataMap);
            String url = dataMap['url'];
            setState(() {
              stepData[key] = url;
            });
            _isSubmitted = false;
            _showErrors = false;
          }else {
            SnackBarHelper.showErrorSnackBar('Image upload failed. Please try again.');
          }
        },
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (imageUrl.isEmpty)
              Container(
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/images/pic_zhengmian.png'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            if (imageUrl.isEmpty)
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/images/ic_camera.png',
                    width: 44,
                    height: 44,
                  ),
                  SizedBox(height: 10),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            if (imageUrl.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  imageUrl,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Loading Image...',
                            style: TextStyle(fontSize: 14, color: Colors.grey),
                          ),
                        ],
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(Icons.error, color: Colors.red);
                  },
                ),
              ),
            if (_isSubmitted && !isValidValue)
              Padding(
                padding: EdgeInsets.only(left: 12, top: 4),
                child: Text(
                  'Please upload an Ghana Card',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 12,
                  ),
                ),
              ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  void _handleOCRData(Map<String, dynamic> ocrData) {
    setState(() {
      void _updateField(String key, dynamic value) {
        String valueStr = value?.toString() ?? '';
        stepData[key] = valueStr;
        _syncController(key, valueStr);
      }

      void _updateGenderField(String key, dynamic gender) {
        String genderStr = gender?.toString() ?? '';
        const Map<String, String> genderMap = {
          '1': 'Male',
          '2': 'Female',
        };
        stepData[key] = genderMap.containsKey(genderStr) ? genderStr : '';
        _syncController(key, genderStr);
      }

      _updateField('435trgfdfer34', ocrData['idCardNumber']); // Ghana Card → idCardNumber
      _updateField('vfgr43234r', ocrData['name']); // Nombres → name
      _updateField('2345trgfdew', ocrData['fatherName']); // Apellidos → fatherName
      _updateField('etr97854ui6j', ocrData['documentNumber']); // Número documento → documentNumber
      _updateField('2345trew', ocrData['birthday']); // Fecha de nacimiento → birthday
      _updateGenderField('vfr432wqe', ocrData['gender']); // Sexo → gender
    });

    if (ocrData['idCardNumber'] == null || ocrData['name'] == null || ocrData['fatherName'] == null) {
      SnackBarHelper.showErrorSnackBar('OCR failed to extract required information. Please try again or enter manually.');
    }
  }

  void _syncController(String key, String value) {
    if (_controllers.containsKey(key)) {
      if (key == 'vfr432wqe') {
        const Map<String, String> genderDisplayMap = {
          '1': 'Male',
          '2': 'Female',
        };
        _controllers[key]!.text = genderDisplayMap[value] ?? '';
      } else {
        _controllers[key]!.text = value;
      }
    }
  }

  void _syncSController(String key, String value) {
    if (_controllers.containsKey(key)) {
      if (key == 'vfr432wqe') {
        const Map<String, String> genderDisplayMap = {
          '1': 'Male',
          '2': 'Female',
        };
        _controllers[key]!.text = genderDisplayMap[value] ?? '';
      } else {
        _controllers[key]!.text = value;
      }
    }
  }

  Widget _buildFaceRecognitionField(String key, String label) {
    String imageUrl = stepData[key] ?? '';
    return Padding(
      padding: const EdgeInsets.only(top: 10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () async {
              _fetchStartupConfig();
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => FaceLivenessPage(faceLiveSteps: _faceLiveSteps),
                ),
              );
              if (result != null && result['isSuccess'] != null) {
                if (result['isSuccess']) {
                  final url = result['url'];
                  setState(() {
                    stepData[key] = url;
                  });
                } else {
                  // print("Failure: ${result['message']}");
                }
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final maxWidth = constraints.maxWidth;
                  const maxHeight = 300.0;

                  if (imageUrl.isNotEmpty) {
                    return Image.network(
                      imageUrl,
                      fit: BoxFit.contain,
                      width: maxWidth,
                      height: maxHeight,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                              ),
                              SizedBox(height: 10),
                              Text('Loading Image...',
                                style: TextStyle(fontSize: 14, color: Colors.grey),
                              ),
                            ],
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(Icons.error, color: Colors.red, size: 48);
                      },
                    );
                  } else {
                    return Image.asset(
                      'assets/images/bg_face.png',
                      fit: BoxFit.contain,
                      width: maxWidth,
                      height: maxHeight,
                    );
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildReadOnlyField(String label, String currentValue) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              currentValue,
              style: TextStyle(fontSize: 16, color: Colors.black54),
              textAlign: TextAlign.left,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm() {
    if (processSteps.isEmpty) {
      return Center(child: Text("No form steps available"));
    }

    List<Widget> formFields = [];
    for (var step in processSteps) {
      if (step['step'] == currentStep) {
        for (var entry in step['entries']) {
          final key = entry['key'] as String;
          final label = (entry['showContent'] ?? entry['defaultText'] ?? key).toString();
          final currentValue = stepData[key]?.toString() ?? '';
          Widget field;

          switch (entry['type']) {
            case 1:
              if (key == '5432wsdc23') {
                field =  _buildMailInputField(entry['key'], label,currentValue);
              } else {
                if (!_controllers.containsKey(key)) {
                  _controllers[key] = TextEditingController(text: currentValue);
                }
                field = TextFormField(
                  controller: _controllers[key],
                  decoration: InputDecoration(
                    labelText: label,
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (v) => stepData[key] = v,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'This field is required' : null,
                );
                break;
              }
              break;
            case 2:
              if (entry['key'] == 'fd32wqs') {
                field = _buildProvinceCityDropdown(entry, label, currentValue);
              } else {
                field = _buildDropdownField(entry['key'], label, currentValue, entry['selectList']);
              }
              break;
            case 3:
            case 9:
            case 10:
              if (key == '2345trfdw234' || key == '2345tgfe43') {
                if (entry['type'] == 10) {
                  if (!_controllers.containsKey(key)) {
                    _controllers[key] = TextEditingController(text: currentValue);
                  }
                  field = TextFormField(
                    controller: _controllers[key],
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: label,
                      border: OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(Icons.perm_contact_cal, color: AppColors.primaryColor),
                        onPressed: () => _requestContactPermission(key),
                      ),
                    ),
                    onChanged: (val) {
                      setState(() {
                        stepData[key] = val;
                      });
                    },
                    validator: (val) => (val == null || val.trim().isEmpty)
                        ? 'This field is required'
                        : null,
                  );
                } else {
                  if (!_controllers.containsKey(key)) {
                    _controllers[key] = TextEditingController(text: currentValue);
                  }
                  field = GestureDetector(
                    onTap: () => _requestContactPermission(key),
                    child: AbsorbPointer(
                      child: TextFormField(
                        controller: _controllers[key],
                        decoration: InputDecoration(
                          labelText: label,
                          border: OutlineInputBorder(),
                          suffixIcon: IconButton(
                            icon: Icon(Icons.perm_contact_cal, color: AppColors.primaryColor),
                            onPressed: () => _requestContactPermission(key),
                          ),
                        ),
                        validator: (val) => (val == null || val.trim().isEmpty)
                            ? 'This field is required'
                            : null,
                      ),
                    ),
                  );
                }
              } else {
                field = TextFormField(
                  initialValue: currentValue,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: label,
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (v) => setState(() => stepData[key] = v),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'This field is required'
                      : null,
                );
              }
              break;
            case 4:

              const Map<String, String> genderMap = {
                '1': 'Male',
                '2': 'Female',
              };
              const Map<String, String> reverseGenderMap = {
                'Male': '1',
                'Female': '2',
              };
              String? displayValue = stepData[key]?.toString().isNotEmpty == true
                  ? genderMap[stepData[key].toString()] : null;
              field = DropdownButtonFormField<String>(
                value: displayValue,
                decoration: InputDecoration(
                  labelText: label,
                  border: OutlineInputBorder(),
                  // errorText: _isSubmitted && (displayValue==null || displayValue.isEmpty) ? 'Please select a gender' : null,
                ),
                items: genderMap.values.map<DropdownMenuItem<String>>((value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (String? v) {
                  setState(() {
                    stepData[key] = v != null ? reverseGenderMap[v] : null;
                  });
                },
                validator: (String? v) {
                  if (_isSubmitted && (v == null || v.isEmpty) ) {
                    return 'Please select a gender';
                  }
                  return null;
                },
              );
              break;
            case 5:
              if (!_controllers.containsKey(key)) {
                _controllers[key] = TextEditingController(text: stepData[key] ?? '');
              }

              field = TextFormField(
                controller: _controllers[key],
                readOnly: true,
                decoration: InputDecoration(
                  labelText: label,
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today),
                  // errorText: _isSubmitted && (stepData[key] == null || stepData[key]!.isEmpty)
                  //     ? 'This field is required' : null,
                ),
                onTap: () async {
                  DateTime? pick = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(1950),
                    lastDate: DateTime(2101),
                  );
                  if (pick != null) {
                    final formatted = DateFormat('yyyy-MM-dd').format(pick);
                    setState(() {
                      stepData[key] = formatted;
                      _syncSController(key, formatted);
                      _isSubmitted = false;
                      _showErrors = false;
                    });
                  }
                },
                validator: (String? v) {
                  if (_isSubmitted && (v == null || v.isEmpty)) {
                    return 'This field is required';
                  }
                  return null;
                },
              );
              break;
            case 6:
              field = _buildImageUploadField(key, label, entry['code']);
              break;
            case 7:
              field = _buildFaceRecognitionField(key, label);
              break;
            case 8:
              field = _buildReadOnlyField(label, currentValue);
              break;
            default:
              field = Container();
          }

          formFields.add(Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: field,
          ));
        }
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: formFields,
    );
  }

  Future<void> _handleContinue() async {
    setState(() {
      _isSubmitted = true;
      _showErrors = true;
    });
    if (!_formKey.currentState!.validate()) return;

    bool faceRecognitionRequired = false;
    String? faceKey;
    for (var step in processSteps) {
      if (step['step'] == currentStep) {
        for (var entry in step['entries']) {
          if (entry['type'] == 7) {
            faceRecognitionRequired = true;
            faceKey = entry['key'];
            break;
          }
        }
      }
      if (faceRecognitionRequired) break;
    }

    if (faceRecognitionRequired && (stepData[faceKey] == null || stepData[faceKey]!.isEmpty)) {
      await _fetchStartupConfig();
      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => FaceLivenessPage(faceLiveSteps: _faceLiveSteps),
        ),
      );
      if (result != null && result['isSuccess'] != null) {
        if (result['isSuccess']) {
          final url = result['url'];
          setState(() {
            stepData[faceKey!] = url;
          });
        } else {
          // print("Failure: ${result['message']}");
        }
      }
      return;
    }

    final cfg = _confirmConfigs[currentStep];
    if (cfg != null) {
      final val = stepData[cfg.fieldKey]?.toString() ?? '';
      if (val.isNotEmpty) {
        showDialog<bool>(
          context: context,
          builder: (_) => cfg.dialogBuilder(val),
        ).then((confirmed) {
          if (confirmed == true) {
            _submitStepData();
            setState(() => _showErrors = false);
          }
        });
        return;
      }
    }

    _submitStepData();
    setState(() => _showErrors = false);
  }

  @override
  Widget build(BuildContext context) {
    // AnalyticsService.logScreenView('KYC_page_${UserDataHelper.getPhoneNumber()}');
    return GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
    child:WillPopScope(
      onWillPop: () async {
        final shouldExit = await showDialog<bool>(
          context: context,
          builder: (context) => KYCExitDialog(),
        );
        if (shouldExit == true) {
          if (Platform.isAndroid) {
            exit(0);
          } else{
            Navigator.of(context).pop(true);
          }
        }
        return false;
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          title: Text(
            _pageTitle,
            style: TextStyle(color: Colors.white, fontSize: 20),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () async {
              final shouldExit = await showDialog<bool>(
                context: context,
                builder: (context) => KYCExitDialog(),
              );
              if (shouldExit == true) {
                if (Platform.isAndroid) {
                  exit(0);
                } else{
                    Navigator.of(context).popUntil((route) => route.isFirst);
                }
              }
            },
          ),
          backgroundColor: AppColors.primaryColor,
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
          child: isLoading ? Center(child: CouponLoadingDialog()) : SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                autovalidateMode: _showErrors
                    ? AutovalidateMode.always
                    : AutovalidateMode.disabled,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 20),

                    Center(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: double.infinity,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(35),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(5),
                              child: LinearProgressIndicator(
                                value: (filledStep / totalStep),
                                backgroundColor: Colors.transparent,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.blue,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: (MediaQuery.of(context).size.width * (filledStep / totalStep)) - 30,
                            child: Icon(
                              Icons.monetization_on,
                              color: Colors.yellow,
                              size: 40,
                            ),
                          ),
                          Positioned(
                            bottom: 8,
                            child: Text(
                              '${((filledStep / totalStep) * 100)
                                  .toStringAsFixed(0)}%',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    _buildForm(),

                    if (isLoading) Expanded(child: SizedBox()),
                    SizedBox(height: 20),
                    Padding(
                      padding:  EdgeInsets.only(bottom: 20.0),
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _handleContinue,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryColor,
                          padding: EdgeInsets.symmetric(vertical: 14),
                          minimumSize:  Size(double.infinity, 48),
                        ),
                        child: Center(
                          child: _isInitialLoading
                              ?  SizedBox(width: 24, height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
                              : Center(
                            child: Text(
                            'Next step',
                            style: TextStyle(color: Colors.white, fontSize: 16),
                          ),
                        ),
                      ),
                    ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
    );
  }
}


class _ConfirmConfig {
  final String fieldKey;
  final Widget Function(String) dialogBuilder;

  _ConfirmConfig({required this.fieldKey, required this.dialogBuilder});
}