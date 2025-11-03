import 'package:flutter/material.dart';
import '../common/userDataHelper.dart';
import '../models/loan_reject_info_response.dart';
import '../services/home_service.dart';



class LoanRejectPage extends StatelessWidget {
  const LoanRejectPage({super.key});

  @override
  Widget build(BuildContext context) {
    // AnalyticsService.logScreenView('loan_reject_page_${UserDataHelper.getPhoneNumber()}');
    return Scaffold(
      // backgroundColor: Color(0xFF073160),
      body: FutureBuilder<LoanRejectInfoResponse?>(
        future: HomeConfigsService().fetchRejectInfo(context),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || snapshot.data == null) {
            return Center(child: Text('Error loading data'));
          }

          final data = snapshot.data?.data;

          return CustomScrollView(
            slivers: [
              SliverList(
                delegate: SliverChildListDelegate(
                  [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Text(
                          //   "SimpleLoan",
                          //   style: TextStyle(
                          //     color: Colors.white,
                          //     fontSize: 20,
                          //   ),
                          // ),
                          // SizedBox(height: 32),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        "Orders requiring payment",
                                        textAlign: TextAlign.center,
                                        style: TextStyle(color: Colors.white, fontSize: 12),
                                      ),
                                    ),
                                    // Container(
                                    //   padding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                                    //   decoration: BoxDecoration(
                                    //     color: Colors.orange,
                                    //     borderRadius: BorderRadius.circular(8),
                                    //   ),
                                    //   child: Text(
                                    //     "Pagar ahora",
                                    //     style: TextStyle(color: Colors.white, fontSize: 12),
                                    //   ),
                                    // ),
                                  ],
                                ),
                                SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      children: [
                                        Text(
                                          "${data?.rejectProducts} orders",
                                          style: TextStyle(color: Colors.white, fontSize: 26),
                                        ),
                                        SizedBox(height: 6),
                                        Text(
                                          "Order number",
                                          style: TextStyle(color: Color(0xFFD6DFF9), fontSize: 12),
                                        ),
                                      ],
                                    ),
                                    Container(
                                      width: 1,
                                      height: 40,
                                      color: Colors.grey,
                                    ),
                                    Column(
                                      children: [
                                        Text(
                                          "GHS ${data?.rejectTotalAmount}", // Reject total amount
                                          style: TextStyle(color: Colors.white, fontSize: 26),
                                        ),
                                        SizedBox(height: 6),
                                        Text(
                                          "Total payment",
                                          style: TextStyle(color: Color(0xFFD6DFF9), fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 32),

                          Container(
                            padding: EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Center(
                                  child: Image.asset('assets/images/ic_jujue.png', width: 100, height: 100),
                                ),
                                Center(
                                  child: Text(
                                    "Review rejection",
                                    style: TextStyle(color: Color(0xFFF37102), fontSize: 20),
                                  ),
                                ),
                                SizedBox(height: 40),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Number of loan products",
                                      style: TextStyle(color: Color(0xFF666666), fontSize: 14),
                                    ),
                                    Text(
                                      "${data?.rejectProducts}",
                                      style: TextStyle(color: Colors.black, fontSize: 14),
                                    ),
                                  ],
                                ),

                                SizedBox(height: 20),

                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Loan period",
                                      style: TextStyle(color: Color(0xFF666666), fontSize: 14),
                                    ),
                                    Text(
                                      "${data?.term} Days",
                                      style: TextStyle(color: Colors.black, fontSize: 14),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 30),
                                Text(
                                  "${data?.rejectDescription}",
                                  style: TextStyle(color: Color(0xFFF37102), fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
