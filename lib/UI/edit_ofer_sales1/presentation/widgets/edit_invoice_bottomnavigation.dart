import 'package:flutter/material.dart';

class BillDetailsBottomNavigation extends StatelessWidget {
  const BillDetailsBottomNavigation(
      {super.key, required this.billNetPrice, required this.billItemsCount});
  final String billNetPrice;
  final String billItemsCount;
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: BottomAppBar(
        height: 60,
        padding: const EdgeInsets.all(0),
        color: Colors.white,
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff415769),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(0))),
                onPressed: () {},
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Padding(padding: EdgeInsets.only(top: 5)),
                    const Text(
                      "عدد القطع",
                      style: TextStyle(
                          fontSize: 14.5,
                          color: Colors.white,
                          fontFamily: "alex",
                          fontWeight: FontWeight.w500),
                    ),
                    Padding(padding: EdgeInsets.only(top: 5)),
                    Text(
                      billItemsCount,
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          fontFamily: "alex",
                          fontWeight: FontWeight.w500),
                    ),
                    Padding(padding: EdgeInsets.only(top: 5)),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff009579),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(0))),
                onPressed: () {},
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Padding(padding: EdgeInsets.only(top: 5)),
                    const Text(
                      "صافي الفاتورة",
                      style: TextStyle(
                          fontSize: 14.5,
                          color: Colors.white,
                          fontFamily: "alex",
                          fontWeight: FontWeight.w500),
                    ),
                    Padding(padding: EdgeInsets.only(top: 5)),
                    Text(
                      textDirection: TextDirection.rtl,
                      billNetPrice,
                      style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          fontFamily: "alex",
                          fontWeight: FontWeight.w500),
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
