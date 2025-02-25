// ignore_for_file: file_names, camel_case_types

import 'package:flutter/material.dart';
import 'package:pediaPOS/Data/components/navigator.dart';

import 'package:pediaPOS/features/Dealer/presentation/Dealers/views/view/addDealerScreen.dart';
import 'package:pediaPOS/features/Dealer/presentation/Dealers/views/view/dealerBalanceDetails.dart';
import 'package:pediaPOS/helpers/Custom_Button.dart';

class dealerScreenBody extends StatelessWidget {
  const dealerScreenBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 10,
        centerTitle: true,
        title: const Text(
          " العملاء",
          style: TextStyle(fontSize: 25),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomButon(
              text: 'أضافة عميل جديد',
              Height: 60,
              onTap: () {
                AppNavigator.navigateTo(
                  context,
                  const AddDealerScreen(),
                );
              },
            ),
        const    SizedBox(
              height: 30,
            ),
            CustomButon(
              text: 'أرصدة العملاء',
              Height: 60,
              onTap: () {
                AppNavigator.navigateTo(
                  context,
                  const dealersBalanceDeatil(),
                );
              },
            )
          ],
        ),
      ),
    );
  }
}
