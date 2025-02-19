import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:pediaPOS/bluetooth_module/blue_tooth_scanner.dart';
import 'package:pediaPOS/bluetooth_module/printer_arabic_bluetooth.dart';

class LaunchScreen extends StatelessWidget {
  const LaunchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Center(
          child: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 80,),
                ElevatedButton(
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) {
                        return BluetoothScreen3();
                      }));
                    },
                    child: Text("Printers ")),
                ElevatedButton(
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) {
                        return RegisterWashingServices();
                      }));
                    },
                    child: Text("Print")),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
