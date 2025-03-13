// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:pediaPOS/Data/components/navigator.dart';
import 'package:pediaPOS/UI/Dealers/DealersBalancesDetails.dart';
import 'package:pediaPOS/UI/Dealers/addDealer.dart';
import 'package:pediaPOS/UI/Dealers/dealers_addresses_view.dart';

class DealersPage extends StatelessWidget {
  const DealersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Color(0xff415769),
        elevation: 10,
        centerTitle: true,
        leading: IconButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            icon: Icon(
              Icons.arrow_back,
              color: Colors.white,
              size: 21,
            )),
        title: const Text(
          " العملاء",
          style: TextStyle(
              fontSize: 15.5,
              color: Colors.white,
              fontWeight: FontWeight.w500,
              fontFamily: "alex"),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              "assets/images/people.png",
              width: 60,
              height: 60,
            ),
            SizedBox(
              height: 45,
            ),
            ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xff5D8AA8),
                    padding: EdgeInsets.only(top: 12, bottom: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5))),
                onPressed: () {
                  AppNavigator.navigateTo(
                    context,
                    const addDealerScreen(),
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'اضافة عميل جديد',
                      style: TextStyle(color: Colors.white, fontSize: 14.5),
                    ),
                    SizedBox(
                      width: 15,
                    ),
                    Icon(
                      Icons.person_add_alt_1_outlined,
                      color: Colors.white,
                    )
                  ],
                )),
            const SizedBox(
              height: 15,
            ),
            ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xff5D8AA8),
                    padding: EdgeInsets.only(top: 12, bottom: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5))),
                onPressed: () {
                  AppNavigator.navigateTo(
                    context,
                    const dealersBalances(),
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('ارصدة العملاء',
                        style: TextStyle(color: Colors.white, fontSize: 14.5)),
                    SizedBox(
                      width: 15,
                    ),
                    Icon(
                      Icons.attach_money_outlined,
                      color: Colors.white,
                    )
                  ],
                )),
            const SizedBox(
              height: 15,
            ),
            ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xff5D8AA8),
                    padding: EdgeInsets.only(top: 12, bottom: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5))),
                onPressed: () {
                  AppNavigator.navigateTo(
                    context,
                    const DealersAddressesView(),
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('عناوين العملاء',
                        style: TextStyle(color: Colors.white, fontSize: 14.5)),
                    SizedBox(
                      width: 15,
                    ),
                    Icon(
                      Icons.place_outlined,
                      color: Colors.white,
                    )
                  ],
                )),
          ],
        ),
      ),
    );
  }
}
