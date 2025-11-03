// import 'package:altoqueplata/utils/app_colors.dart';
// import 'package:flutter/material.dart';
//
// class TermsPage extends StatelessWidget {
//   const TermsPage({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           'Terms and Conditions',
//           style: TextStyle(color: Colors.white, fontSize: 20),
//         ),
//         backgroundColor: AppColors.primaryColor,
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back, color: Colors.white),
//           onPressed: () {
//             Navigator.pop(context);
//           },
//         ),
//       ),
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // _buildSection(
//               //   'SMS',
//               //   'We collect and upload SMS data to https://www.flashpeso.com, but we only identify SMS messages related to financial transactions. Specifically, we collect the sender's name, description, and transaction amount to accurately assess your credit risk. We do not share any of your personal SMS data with third parties.',
//               // ),
//               // Divider(color: Colors.grey),
//               _buildSection(
//                 'Images',
//                 'We require you to authorize image permissions to conduct a Know Your Customer (KYC) session. Specifically, we will ask you to upload a photo of your ID card and your face to https://www.flashpeso.com, which will be used to confirm your identity and verify that you are the one operating the loan.',
//               ),
//               // Divider(color: Colors.grey),
//               // _buildSection(
//               //   'List of installed applications',
//               //   'We need to collect your finance-related applications to identify and analyze your behavior and risk across multiple loans to assess whether the loan can be processed, uploaded to http://www.flashpeso.com.',
//               // ),
//               Divider(color: Colors.grey),
//               _buildSection(
//                 'Geographic Location',
//                 'We need to know your approximate location to determine if you are within the range of services we offer.',
//               ),
//               Divider(color: Colors.grey),
//               _buildSection(
//                 'Cameras',
//                 'We require you to take a photo or upload your ID and facial recognition to understand your KYC, ensure that you are operating in person, and prevent others from operating your account.',
//               ),
//               Divider(color: Colors.grey),
//               _buildSection(
//                 'Security of Your Personal Information',
//                 'We take the confidentiality of your personal information very seriously. We will use all reasonable efforts to protect your personal information from unauthorized access, collection, use, or disclosure, illegal processing, accidental loss, destruction, damage, or similar risks.',
//               ),
//               Divider(color: Colors.grey),
//               // SizedBox(height: 20),
//               //
//               // Text(
//               //   'Summary of License',
//               //   style: TextStyle(fontSize: 12, color: Color(0xFF444444)),
//               // ),
//               SizedBox(height: 20),
//               ElevatedButton(
//                 onPressed: () {
//                   Navigator.pop(context);
//                 },
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: AppColors.primaryColor,
//                   padding: EdgeInsets.symmetric(vertical: 16),
//                   // shape: RoundedRectangleBorder(
//                   //   borderRadius: BorderRadius.circular(8),
//                   // ),
//                   minimumSize: const Size(double.infinity, 48),
//                 ),
//                 child: Center(
//                   child: Text(
//                     'Accept and Authorize',
//                     style: TextStyle(color: Colors.white, fontSize: 16),
//                   ),
//                 ),
//               )
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSection(String title, String description) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 16.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Container(
//                 width: 3,
//                 height: 11,
//                 color: Color(0xFF00923E),
//               ),
//               SizedBox(width: 6),
//               Text(
//                 title,
//                 style: TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold,
//                   color: Color(0xFF444444),
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: 8),
//           Text(
//             description,
//             style: TextStyle(
//               fontSize: 10,
//               color: Color(0xFF444444),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }