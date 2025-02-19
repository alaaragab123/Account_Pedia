import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_bluetooth_printer/flutter_bluetooth_printer.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/utils/network/cache_helper.dart';

class ReceiptPage extends StatefulWidget {
  const ReceiptPage({super.key});

  @override
  State<ReceiptPage> createState() => _ReceiptPageState();
}

class _ReceiptPageState extends State<ReceiptPage> {
  ReceiptController? controller;
  String? address;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الطابعه'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () async {
              final selected =
              await FlutterBluetoothPrinter.selectDevice(context);
              if (selected != null) {
                setState(() {
                  address = selected.address;
                });
              }
            },
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/Logo.png',
                  fit: BoxFit.fitHeight,
                  height: 60,
                ),
                SizedBox(
                  height: 10,
                ),
                Text('ali sheha',
                    style:
                    TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
                Padding(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 26.0, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('ضريبي : ', style: TextStyle(fontSize: 14)),
                      Text('بنها', style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
                Padding(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 26.0, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('س . ت : ', style: TextStyle(fontSize: 14)),
                      Text('01022830990   : ت', style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
                const Divider(
                  thickness: 2,
                  color: Colors.black,
                ),

                // Receipt Content Section (Items list)
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                              child: ReceiptItem(
                                  name: 'نوع الفاتوره : ', price: 'نقدي')),
                          SizedBox(
                            width: 20,
                          ),
                          Expanded(
                              child: ReceiptItem(
                                  name: 'رقم الفاتوره : ', price: '1')),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                              child: ReceiptItem(
                                  name: 'مسؤول البيع : ', price: 'كريم خالد')),
                          SizedBox(
                            width: 20,
                          ),
                          Expanded(
                              child: ReceiptItem(
                                  name: 'التاريخ : ', price: '11-10-2012')),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                              child: ReceiptItem(
                                  name: 'اسم العميل : ', price: 'كريم خالد')),
                          SizedBox(
                            width: 20,
                          ),
                          Expanded(
                              child: ReceiptItem(
                                  name: 'كود العميل : ', price: '100')),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                              child: ReceiptItem(
                                  name: 'رقم الموبايل : ',
                                  price: '01157446858')),
                          SizedBox(
                            width: 20,
                          ),
                          Expanded(
                              child: ReceiptItem(
                                  name: 'عنوان العميل : ', price: '100')),
                        ],
                      ),
                    ],
                  ),
                ),
                const Divider(
                  thickness: 2,
                  color: Colors.black,
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: const Text(
                              'الصنف',
                              style: TextStyle(fontSize: 14),
                            ),
                          ),
                          Expanded(
                            child: const Text(
                              'الوحده',
                              style: TextStyle(fontSize: 14),
                            ),
                          ),
                          Expanded(
                            child: const Text(
                              'الكميه',
                              style: TextStyle(fontSize: 14),
                            ),
                          ),
                          Expanded(
                            child: const Text(
                              'السعر',
                              style: TextStyle(fontSize: 14),
                            ),
                          ),
                          Expanded(
                            child: const Text(
                              'الاجمالي',
                              style: TextStyle(fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                      ...List.generate(
                        5,
                            (index) => Row(
                          children: [
                            Expanded(
                              child: const Text(
                                'الصنف',
                                style: TextStyle(fontSize: 14),
                              ),
                            ),
                            Expanded(
                              child: const Text(
                                'الوحده',
                                style: TextStyle(fontSize: 14),
                              ),
                            ),
                            Expanded(
                              child: const Text(
                                'الكميه',
                                style: TextStyle(fontSize: 14),
                              ),
                            ),
                            Expanded(
                              child: const Text(
                                'السعر',
                                style: TextStyle(fontSize: 14),
                              ),
                            ),
                            Expanded(
                              child: const Text(
                                'الاجمالي',
                                style: TextStyle(fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
                const Divider(
                  thickness: 2,
                  color: Colors.black,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    children: [
                      const Text(
                        'صافي الفاتوره',
                        style: TextStyle(fontSize: 18),
                      ),
                      const Spacer(),
                      const Text(
                        r'$200.00',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                    ],
                  ),
                ),
                const Divider(
                  thickness: 2,
                  color: Colors.black,
                ),

                // QR Code Section
                Center(
                  child: FutureBuilder<ui.Image>(
                    future: _generateQrCodeImage(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.done &&
                          snapshot.hasData) {
                        return RawImage(
                          image: snapshot.data,
                          width: 240,
                          height: 200,
                          fit: BoxFit.fill,
                        );
                      } else {
                        return const CircularProgressIndicator();
                      }
                    },
                  ),
                ),
                const SizedBox(height: 16),
                const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text('Thank you for your purchase!',
                      textAlign: TextAlign.center),
                ),

                // Print Button
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () async {
                              final selectedAddress = address ??
                                  (await FlutterBluetoothPrinter.selectDevice(
                                      context))
                                      ?.address;

                              if (context.mounted && selectedAddress != null) {
                                PrintingProgressDialog.print(
                                  context,
                                  device: selectedAddress,
                                  controller: controller!,
                                );
                              }
                            },
                            child: const Text('PRINT'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<ui.Image> _generateQrCodeImage() async {
    final qrContent =
        'اسم الشركة: ${CacheHelper.getData(key: "Company_Name")}\n'
        'الرقم التسلسلي:  113131313\n'
        'الإجمالي:  342 ر.س';

    final painter = QrPainter(
      data: qrContent,
      version: QrVersions.auto,
      gapless: true,
    );

    final qrImage = await painter.toImage(200);
    return qrImage;
  }
}

class ReceiptItem extends StatelessWidget {
  final String name;
  final String price;

  const ReceiptItem({super.key, required this.name, required this.price});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            name,
            style: TextStyle(fontSize: 12),
          ),
        ),
        Text(
          price,
          style: TextStyle(fontSize: 12),
        ),
      ],
    );
  }
}

// Printing Progress Dialog (unchanged)
class PrintingProgressDialog extends StatefulWidget {
  final String device;
  final ReceiptController controller;

  const PrintingProgressDialog({
    super.key,
    required this.device,
    required this.controller,
  });

  @override
  State<PrintingProgressDialog> createState() => _PrintingProgressDialogState();

  static void print(
      BuildContext context, {
        required String device,
        required ReceiptController controller,
      }) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PrintingProgressDialog(
        controller: controller,
        device: device,
      ),
    );
  }
}

class _PrintingProgressDialogState extends State<PrintingProgressDialog> {
  double? progress;

  @override
  void initState() {
    super.initState();
    widget.controller.print(
      address: widget.device,
      addFeeds: 5,
      keepConnected: true,
      onProgress: (total, sent) {
        if (mounted) {
          setState(() {
            progress = sent / total;
          });
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Printing Receipt',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey.shade200,
            ),
            const SizedBox(height: 4),
            Text('Processing: ${((progress ?? 0) * 100).round()}%'),
            if (((progress ?? 0) * 100).round() == 100) ...[
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  await FlutterBluetoothPrinter.disconnect(widget.device);

                  if (!context.mounted) return;
                  Navigator.pop(context);
                },
                child: const Text('Disconnect'),
              )
            ]
          ],
        ),
      ),
    );
  }}