import 'package:altoqueplata/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:dio/dio.dart';

import '../basa/constant/request_headers.dart';
import '../basa/constant/api_urls.dart';
import 'SnackBarHelper.dart';

class ContactPage extends StatefulWidget {
  const ContactPage({super.key});

  @override
  _ContactPageState createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  Map<String, dynamic>? customerServiceData;

  @override
  void initState() {
    super.initState();
    _fetchCustomerServiceInfo();
  }

  Future<void> _fetchCustomerServiceInfo() async {

    try {
      final response = await Dio().get(
        '${ApiUrls.services}${ApiUrls.getCustomerUrl}',
        options: Options(
          headers: await RequestHeaders.commonAppXwwwFormHeaders,
        ),
      );

      if (response.statusCode == 200) {
        setState(() {
          customerServiceData = response.data['data'];
        });
      } else {

      }
    } catch (e) {

    }
  }

  @override
  void dispose() {
    super.dispose();
  }


  void _copyToClipboard(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    // SnackBarHelper.showSnackBar( "Text copied to clipboard");
  }


  Future<void> _launchWhatsApp(String whatsAppUrl) async {
    final Uri appUri = Uri.parse(whatsAppUrl);
    final String? phone = _extractPhoneFromUrl(whatsAppUrl);

    if (await canLaunchUrl(appUri)) {
      final success = await launchUrl(
        appUri,
        mode: LaunchMode.externalApplication,
      );
      if (success) return;
    }

    if (phone != null) {
      final Uri webUri = Uri.parse('https://wa.me/$phone');
      if (await canLaunchUrl(webUri)) {
        await launchUrl(
          webUri,
          mode: LaunchMode.externalApplication,
        );
      } else {
        _showErrorToast();
      }
    } else {
      _showErrorToast();
    }
  }
  String? _extractPhoneFromUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    return uri.queryParameters['phone'];
  }

  void _showErrorToast() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Unable to contact via WhatsApp")),
    );
  }


  Future<void> _launchEmail(String email) async {
    final Uri url = Uri.parse('mailto:$email');
    if (await canLaunch(url.toString())) {
      await launch(url.toString());
    } else {
      throw 'Cannot open the mail application';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (customerServiceData == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text('Service',style: const TextStyle(
            color: Colors.white,
          )),
          backgroundColor: AppColors.primaryColor,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    var appCustomerServiceInfo = customerServiceData?['appCustomerServiceInfo'];
    var appCustomerServiceInfoResps = customerServiceData?['appCustomerServiceInfoResps'];

    return Scaffold(
      appBar: AppBar(
        title: Text(appCustomerServiceInfo['title'],style: const TextStyle(
          color: Colors.white,
        )),
        backgroundColor: AppColors.primaryColor,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              appCustomerServiceInfo['desc'],
              style: TextStyle(fontSize: 16,color:AppColors.textPrimary),
              textAlign: TextAlign.left,
            ),
            SizedBox(height: 30),

            if (appCustomerServiceInfo != null) ...[
              if (appCustomerServiceInfo['accountList'] != null)
                for (var accountInfo in appCustomerServiceInfo['accountList'])
                  if (accountInfo['type'] == 2)
                    Row(
                      children: [
                        Icon(
                          FontAwesomeIcons.whatsapp,
                          color: Colors.green,
                          size: 30,
                        ),
                        SizedBox(width: 10),
                        Text(
                          accountInfo['account'],
                          style: TextStyle(fontSize: 16,color:AppColors.textPrimary),
                        ),
                        Spacer(),
                        IconButton(
                          icon: Icon(Icons.copy),
                          onPressed: () {
                            _copyToClipboard(context, accountInfo['account']);
                          },
                        ),
                        IconButton(
                          icon: Icon(Icons.chat),
                          onPressed: () {
                            String whatsAppUrl = appCustomerServiceInfoResps[0]['account'];
                            _launchWhatsApp(whatsAppUrl);
                          },
                        ),
                      ],
                    ),
              Divider(),

              if (appCustomerServiceInfo['accountList'] != null)
                for (var accountInfo in appCustomerServiceInfo['accountList'])
                  if (accountInfo['type'] == 3)
                    Row(
                      children: [
                        Icon(Icons.email, color: Colors.green),
                        SizedBox(width: 10),
                        Text(
                          accountInfo['account'],
                          style: TextStyle(fontSize: 16,color:AppColors.textPrimary),
                        ),
                        Spacer(),
                        IconButton(
                          icon: Icon(Icons.copy),
                          onPressed: () {
                            _copyToClipboard(context, accountInfo['account']);
                          },
                        ),
                        IconButton(
                          icon: Icon(Icons.email),
                          onPressed: () {
                            _launchEmail(accountInfo['account']);
                          },
                        ),
                      ],
                    ),
              Divider(),
            ],
          ],
        ),
      ),
    );
  }
}
