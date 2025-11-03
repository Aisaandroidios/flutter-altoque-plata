import 'package:flutter/material.dart';

class GuidePage extends StatelessWidget {
  const GuidePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF274f6c),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: EdgeInsets.all(10),
                  margin: EdgeInsets.only(top: 30),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(Icons.account_balance_wallet_rounded, size: 16, color: Colors.white),
                      SizedBox(height: 10),
                      Text(
                        'The loan amount is up to',
                        style: TextStyle(color: Colors.white),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'GHS 100,000,0',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 30, color: Colors.white),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Loan term is up to 12 months',
                        style: TextStyle(color: Colors.white),
                      ),
                      Image.asset('assets/images/icon_unapply_home_top_money.png', width: 30, height: 30),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Image.asset('assets/images/ic_clock.png', width: 40, height: 40),
                      SizedBox(width: 6),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Low minimum', style: TextStyle(color: Colors.white, fontSize: 14)),
                          Text('Interest', style: TextStyle(color: Colors.white, fontSize: 10)),
                        ],
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Image.asset('assets/images/icon_persent.png', width: 40, height: 40),
                      SizedBox(width: 6),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Long payment', style: TextStyle(color: Colors.white, fontSize: 14)),
                          Text('Period', style: TextStyle(color: Colors.white, fontSize: 10)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 30),
              Container(
                margin: EdgeInsets.only(top: 20),
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Step One
                    Column(
                      children: [
                        Image.asset('assets/images/icon_step_one.png', width: 40, height: 40),
                        SizedBox(height: 10),
                        Text('Easy to complete', style: TextStyle(fontSize: 14)),
                      ],
                    ),
                    // Step Two
                    Column(
                      children: [
                        Image.asset('assets/images/icon_step_two.png', width: 40, height: 40),
                        SizedBox(height: 10),
                        Text('Quick to lend', style: TextStyle(fontSize: 14, color: Colors.grey)),
                      ],
                    ),
                    // Step Three
                    Column(
                      children: [
                        Image.asset('assets/images/icon_step_three.png', width: 40, height: 40),
                        SizedBox(height: 10),
                        Text('Data insurance', style: TextStyle(fontSize: 14, color: Colors.grey)),
                      ],
                    ),
                  ],
                ),
              ),

              SizedBox(height: 20),
              Container(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, '/KYC');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    padding: EdgeInsets.symmetric(vertical: 24),
                    // shape: RoundedRectangleBorder(
                    //   borderRadius: BorderRadius.circular(8),
                    // ),
                    minimumSize: const Size(double.infinity, 48),
                  ),
                  child: Text('Apply Now', style: TextStyle(fontSize: 18)),
                ),
              ),
              SizedBox(height: 30),
              Image.asset('assets/images/banner_home_top.png', fit: BoxFit.fitWidth),
            ],
          ),
        ),
      ),
    );
  }
}
