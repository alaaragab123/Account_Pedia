import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

class Invoicee extends StatefulWidget {
  final len;

  final total;

  const Invoicee(
      {this.len, this.total, super.key});

  @override
  State<StatefulWidget> createState() {
    return InvoicePdf();
  }
}

class InvoicePdf extends State<Invoicee> {
  String? selectedPrinterMac;

  @override
  void initState() {
    super.initState();
    connectToPrinter(); // محاولة الاتصال بالطابعة عند بدء الصفحة
  }

  // دالة للاتصال بالطابعة البلوتوث
  Future<void> connectToPrinter() async {
    bool connected = await PrintBluetoothThermal.connectionStatus;
    if (!connected) {
      List<BluetoothInfo> devices = await PrintBluetoothThermal.pairedBluetooths;
      if (devices.isNotEmpty) {
        // عرض الطابعات المتاحة لاختيار المستخدم
        showPrinterSelectionDialog(devices);
      } else {
        print("لا توجد طابعات مقترنة.");
      }
    }
  }

  // دالة لعرض قائمة الطابعات لاختيار الطابعة
  void showPrinterSelectionDialog(List<BluetoothInfo> devices) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('اختيار الطابعة'),
          content: SizedBox(
            height: 200,
            width: 300,
            child: ListView.builder(
              itemCount: devices.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text(devices[index].name),
                  subtitle: Text(devices[index].macAdress),
                  onTap: () {
                    setState(() {
                      selectedPrinterMac = devices[index].macAdress;
                    });
                    Navigator.pop(context);  // إغلاق نافذة الاختيار
                    connectToSelectedPrinter();  // الاتصال بالطابعة المحددة
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  // دالة للاتصال بالطابعة التي اختارها المستخدم
  Future<void> connectToSelectedPrinter() async {
    if (selectedPrinterMac != null) {
      await PrintBluetoothThermal.connect(macPrinterAddress: selectedPrinterMac!);
      bool connected = await PrintBluetoothThermal.connectionStatus;
      if (connected) {
        print("تم الاتصال بالطابعة بنجاح");
      } else {
        print("فشل الاتصال بالطابعة.");
      }
    }
  }

  // دالة لإنشاء نص الطباعة
  String generatePrintableText() {
    // تحديد عرض الفاتورة (عدد الأحرف الممكن طباعتها على عرض 80 ملم)
    const int totalWidth = 48; // عدد الأحرف الممكن طباعتها (حسب نوع الطابعة)
    const int columns = 5; // عدد الأعمدة
    final int columnWidth = (totalWidth / columns).floor(); // عرض كل عمود بالتساوي
    List<int> tel = utf8.encode("محمد");
    var text = "";

    // Header
    text += "Date: ".padRight(columnWidth * 3) +
        "${DateFormat('dd-MM-yyyy').format(DateTime.now())}";
    text += "\n" + "-" * totalWidth + "\n";

    // Column titles
    text += "محمد".padRight(columnWidth).toString() +
        "Total".padRight(columnWidth).toString() +
        "Price".padRight(columnWidth) +
        "Price".padRight(columnWidth) +
        "Total".padRight(columnWidth) + "\n";
    text += "-" * totalWidth + "\n";

    // Data rows
    for (var i = 0; i < widget.len.length; i++) {
      text += widget.len[i]['quantity'].toString().padRight(columnWidth) +
          widget.len[i]['quantity'].toString().padRight(columnWidth) +
          widget.len[i]['netPrice'].toString().padRight(columnWidth) +
          widget.len[i]['netPrice'].toString().padRight(columnWidth) +
          widget.len[i]['totalPrice'].toString().padRight(columnWidth) + "\n";
    }

    // Footer
    text += "-" * totalWidth + "\n";
    text += "Total: ".padRight(columnWidth * 3) + "${widget.total}";
    text += "\n" +"-" * totalWidth + "\n";
    text += "-" * totalWidth + "\n";

    text += "-" * totalWidth + "\n";

    return text;
  }


  // دالة للطباعة عبر البلوتوث
  Future<void> printWithBluetooth() async {
    String printableText = generatePrintableText();

    bool connected = await PrintBluetoothThermal.connectionStatus;

    if (connected) {
      await Future.delayed(Duration(milliseconds: 500));  // تأخير صغير قبل الطباعة
      await PrintBluetoothThermal.writeString(printText: PrintTextSize(size: 10, text: printableText,),);

      print("تم إرسال النص للطباعة");
    } else {
      print("الطابعة غير متصلة.");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Invoice PDF & Bluetooth')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: (){},
              child: const Text('Print as PDF'),
            ),
            ElevatedButton(
              onPressed: printWithBluetooth,
              child: const Text('Print via Bluetooth'),
            ),
          ],
        ),
      ),
    );
  }
}



