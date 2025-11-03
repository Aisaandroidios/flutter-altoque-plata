import 'package:altoqueplata/utils/app_colors.dart';
import 'package:flutter/material.dart';

class LoanApplicationPage extends StatelessWidget {
  const LoanApplicationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFf2f2f2),
      appBar: AppBar(
        title: Text('Loan Application'),
        backgroundColor: AppColors.primaryColor,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(20.0),
          child: Column(
            children: [

              Container(
                padding: EdgeInsets.all(20.0),
                margin: EdgeInsets.only(top: 70.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(color: Colors.grey, blurRadius: 6),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(Icons.circle, size: 16, color: Colors.black), // Dot
                      ],
                    ),
                    SizedBox(height: 20),
                    Text(
                      'The loan amount is up to',
                      style: TextStyle(color: Colors.black),
                    ),
                    SizedBox(height: 16),
                    Text(
                      '\$100,000,0',
                      style: TextStyle(
                          fontSize: 38, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Loan terms are up to 12 months',
                      style: TextStyle(color: Colors.black),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 30),

              Row(
                children: [
                  Image.asset(
                    'assets/images/ic_clock.png',
                    width: 40.0,
                    height: 40.0,
                  ),
                  SizedBox(width: 6),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Low minimum',
                        style: TextStyle(color: Colors.black, fontSize: 14),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Interest',
                        style: TextStyle(color: Colors.black, fontSize: 10),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 30),

              Row(
                children: [
                  Image.asset(
                    'assets/images/icon_persent.png',
                    width: 40.0,
                    height: 40.0,
                  ),
                  SizedBox(width: 6),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Long payment',
                        style: TextStyle(color: Colors.black, fontSize: 14),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Period',
                        style: TextStyle(color: Colors.black, fontSize: 10),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 30),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [

                  Column(
                    children: [
                      Image.asset(
                        'assets/images/icon_step_one.png',
                        width: 40.0,
                        height: 40.0,
                      ),
                      SizedBox(height: 10),
                      Text(
                        '1',
                        style: TextStyle(
                          backgroundColor: Colors.blue,
                          color: Colors.white,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(width: 30),

                  Column(
                    children: [
                      Image.asset(
                        'assets/images/icon_step_two.png',
                        width: 40.0,
                        height: 40.0,
                      ),
                      SizedBox(height: 10),
                      Text(
                        '2',
                        style: TextStyle(
                          backgroundColor: Colors.grey,
                          color: Colors.white,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(width: 30),

                  Column(
                    children: [
                      Image.asset(
                        'assets/images/icon_step_three.png',
                        width: 40.0,
                        height: 40.0,
                      ),
                      SizedBox(height: 10),
                      Text(
                        '3',
                        style: TextStyle(
                          backgroundColor: Colors.grey,
                          color: Colors.white,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 20),

              Container(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {},
                  style: ButtonStyle(
                    backgroundColor: MaterialStateProperty.all(Colors.blue),
                  ),
                  child: Text(
                    'Apply Now',
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              ),
              SizedBox(height: 30),

              Image.asset(
                'assets/images/banner_home_top.png',
                width: double.infinity,
                fit: BoxFit.fitWidth,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
