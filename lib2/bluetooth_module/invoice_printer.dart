import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_esc_pos_utils/flutter_esc_pos_utils.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:printing/printing.dart';
import 'package:screenshot/screenshot.dart';
import 'dart:io';
import 'package:image/image.dart' as img;

import '../core/utils/network/cache_helper.dart';

class InVoicePrintScreen extends StatefulWidget {
  final bool? isPrescriptionOrder;
  final double dmTips;
  final File image;

  const InVoicePrintScreen(
      {super.key,
      this.isPrescriptionOrder = false,
      required this.dmTips,
      required this.image});

  @override
  State<InVoicePrintScreen> createState() => _InVoicePrintScreenState();
}

class _InVoicePrintScreenState extends State<InVoicePrintScreen> {
  bool connected = false;
  List<BluetoothInfo>? availableBluetoothDevices;
  bool _isLoading = false;
  final List<int> _paperSizeList = [80, 58];
  int _selectedSize = 80;
  ScreenshotController screenshotController = ScreenshotController();
  String? _warningMessage;

  // late final OrderServiceInterface orderServiceInterface;

  Future<void> getBluetooth() async {
    setState(() {
      _isLoading = true;
    });

    final List<BluetoothInfo> bluetoothDevices =
        await PrintBluetoothThermal.pairedBluetooths;
    if (kDebugMode) {
      print("Bluetooth list: $bluetoothDevices");
    }
    connected = await PrintBluetoothThermal.connectionStatus;

    if (!connected) {
      _warningMessage = null;
      setBluetoothMacAddress('');
    } else {
      _warningMessage =
          'please_enable_your_location_and_bluetooth_in_your_system';
    }

    setState(() {
      availableBluetoothDevices = bluetoothDevices;
      _isLoading = false;
    });
  }

  void setBluetoothMacAddress(String? address) => setBluetoothAddress(address);

  String? getBluetoothMacAddress() => getBluetoothAddress();

  Future<void> setBluetoothAddress(String? address) async {
    await CacheHelper.saveData(
        key: 'bluetooth_mac_address', value: address ?? '');
  }

  String? getBluetoothAddress() =>
      CacheHelper.getData(key: 'bluetooth_mac_address');

  Future<void> setConnect(String mac) async {
    final bool result =
        await PrintBluetoothThermal.connect(macPrinterAddress: mac);

    if (result) {
      setState(() {
        connected = true;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    getBluetooth();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _printReceipt(File file) async {
    bool connectionStatus = await PrintBluetoothThermal.connectionStatus;

    if (connectionStatus) {
      try {
        if (file.path.endsWith('.pdf')) {
          // Process the PDF file
          List<int> ticket = await _generatePrintDataFromPdf(file);
          final result = await PrintBluetoothThermal.writeBytes(ticket);
          if (kDebugMode) {
            print("Print result: $result");
          }
        } else {
          // Process as an image file
          Uint8List fileBytes = await file.readAsBytes();
          List<int> ticket = await _generatePrintDataFromImage(fileBytes);
          final result = await PrintBluetoothThermal.writeBytes(ticket);
          if (kDebugMode) {
            print("Print result: $result");
          }
        }
      } catch (e) {
        print("Error in _printReceipt: $e");
        // Handle the error (e.g., show a message to the user)
      }
    } else {
      print("No thermal printer connected");
      // Optionally show a message when no printer is connected
    }
  }

  Future<List<int>> _generatePrintDataFromImage(Uint8List fileBytes) async {
    final img.Image? image = img.decodeImage(fileBytes);
    if (image == null) {
      throw Exception("Failed to decode image from file data.");
    }

    // Resize the image to fit the printer paper size (adjust as needed)
    img.Image resized =
        img.copyResize(image, width: 500); // Adjust width based on your printer

    final profile = await CapabilityProfile.load();
    final generator = Generator(PaperSize.mm80, profile);

    // Convert the image to printer commands
    List<int> bytes = generator.image(resized);
    bytes += generator.feed(2); // Feed some lines for spacing
    return bytes;
  }

  Future<List<int>> _generatePrintDataFromPdf(File pdfFile) async {
    List<int> bytes = [];
    final profile = await CapabilityProfile.load();
    final generator = Generator(PaperSize.mm80, profile);

    // Rasterize PDF pages and convert them to images
    await for (var page
        in Printing.raster(pdfFile.readAsBytesSync(), pages: [0])) {
      final img.Image? image = img.decodeImage(await page.toPng());
      if (image != null) {
        final img.Image resized = img.copyResize(image,
            width: 500); // Adjust width to fit printer paper
        bytes += generator.image(resized);
        bytes += generator.feed(2); // Add spacing between pages if necessary
      }
    }
    return bytes;
  }

  Future<List<int>> testTicket(Uint8List screenshot) async {
    List<int> bytes = [];
    final img.Image? image = img.decodeImage(screenshot);
    img.Image resized =
        img.copyResize(image!, width: _selectedSize == 80 ? 500 : 365);
    final profile = await CapabilityProfile.load();
    final generator = Generator(
        _selectedSize == 80 ? PaperSize.mm80 : PaperSize.mm58, profile);

    // Using `ESC *`
    bytes += generator.image(resized);

    bytes += generator.feed(2);
    // bytes += generator.cut();
    return bytes;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: SingleChildScrollView(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(children: [
                    Text(
                      'الطابعات المتاحه',
                      style: TextStyle(fontSize: 15,color: Colors.black87,fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(width: 20),
                    SizedBox(
                      height: 20,
                      width: 20,
                      child: _isLoading
                          ? CircularProgressIndicator(
                        color: Theme.of(context).primaryColor,
                      )
                          : InkWell(
                        onTap: () => getBluetooth(),
                        child: Icon(Icons.refresh,
                            color: Theme.of(context).primaryColor),
                      ),
                    ),
                  ]),
                  SizedBox(
                      width: 100,
                      child: DropdownButton<int>(
                        hint: Text('select'),
                        value: _selectedSize,
                        items: _paperSizeList.map((int? value) {
                          return DropdownMenuItem<int>(
                              value: value, child: Text('$value' 'mm'));
                        }).toList(),
                        onChanged: (int? value) {
                          setState(() {
                            _selectedSize = value!;
                          });
                        },
                        isExpanded: true,
                        underline: const SizedBox(),
                      )),
                ],
              ),
            ),
          ),
          availableBluetoothDevices != null &&
              (availableBluetoothDevices?.length ?? 0) > 0
              ? ListView.builder(
              itemCount: availableBluetoothDevices?.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, index) {
                // return GetBuilder<OrderController>(
                //     builder: (orderController) {
                bool isConnected = connected &&
                    availableBluetoothDevices![index].macAdress ==
                        getBluetoothMacAddress();

                return Stack(children: [
                  ListTile(
                    selected: isConnected,
                    onTap: () {
                      if (availableBluetoothDevices?[index]
                          .macAdress
                          .isNotEmpty ??
                          false) {
                        if (!connected) {
                          setBluetoothMacAddress(
                              availableBluetoothDevices?[index].macAdress);
                        }
                        setConnect(
                            availableBluetoothDevices?[index].macAdress ??
                                '');
                      }
                    },
                    title: Text(availableBluetoothDevices?[index].name ?? '',style: TextStyle(fontSize: 14,color: Colors.black87,fontWeight: FontWeight.w400,fontFamily: "alex"),),
                    subtitle: Text(
                      style: TextStyle(fontSize: 15,color: Colors.black87,fontWeight: FontWeight.w400,fontFamily: "alex"),
                      isConnected ? 'connected' : "click to connect",
                    ),
                  ),
                  if (availableBluetoothDevices?[index].macAdress ==
                      getBluetoothMacAddress())
                    Positioned.fill(
                      child: Align(
                          alignment: Alignment.centerRight,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 0,
                              horizontal: 15,
                            ),
                            child: Icon(
                              Icons.check_circle_outline_outlined,
                              color: Theme.of(context).primaryColor,
                              size: 24,
                            ),
                          )),
                    ),
                ]);
                // });
              })
              : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              _warningMessage ?? '',
            ),
          ),
          SizedBox(height: 10,),

          CircleAvatar(
            radius: 28,
            backgroundColor: Color(0xff009579),
            child: IconButton(
                onPressed: () {
                  _printReceipt(widget.image);
                },
                icon: Icon(
                  Icons.print,
                  color: Colors.white,
                  size: 28,
                )),
          ),
          SizedBox(height: 20,),
        ],
      )
    );
  }
}
