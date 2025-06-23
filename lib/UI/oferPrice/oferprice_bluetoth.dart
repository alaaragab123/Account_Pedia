import 'dart:async';
import 'dart:io';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:pdfx/pdfx.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tblsales_model.dart';
import 'package:pediaPOS/UI/Pdf/New_GeneratePdf.dart';
import 'package:pediaPOS/UI/homeNew.dart';
import 'package:pediaPOS/bluetooth_module/invoice_printer.dart';
import 'package:pediaPOS/bluetooth_module/pdf_utils/pdf_creator.dart';
import 'package:pediaPOS/bluetooth_module/print_maneger.dart';
import 'package:pediaPOS/core/utils/network/sqlite.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../Globals/GlobalVariables.dart';


class BluetoothScreen333334 extends StatefulWidget {
  const BluetoothScreen333334({super.key});

  @override
  State<BluetoothScreen333334> createState() => BluetoothScreen3333State();
}

class BluetoothScreen3333State extends State<BluetoothScreen333334> {
  late List<BluetoothDevice> _devices;
  static BluetoothDevice? selectedDevice;
  late StreamSubscription<List<ScanResult>> _scanSubscription;
  late PdfController pdfController;
  bool fileLoading = false;
  File? file;

  bool isScanning = true;

  @override
  void initState() {
    super.initState();

    _devices = [];
    FlutterBluePlus.instance;
    _startScan();
    initFile();
  }

  Future<void> _checkPermissions() async {
    if (await Permission.location.isDenied) {
      await Permission.location.request();
    }
    if (await Permission.bluetooth.isDenied) {
      await Permission.bluetooth.request();
    }
  }

  _startScan() async {
    await _checkPermissions();

    setState(() {
      isScanning = true;
      _devices.clear();
    });

    FlutterBluePlus.startScan(timeout: Duration(seconds: 10));
    _scanSubscription = FlutterBluePlus.scanResults.listen((results) {
      for (ScanResult result in results) {
        // Filter for devices by name if you know the printer's name pattern
        if (!_isDeviceAdded(result.device) && (result.device.name.isNotEmpty)) {
          setState(() {
            _devices.add(result.device);
          });
        }
      }
    });

    await Future.delayed(const Duration(seconds: 10));
    _stopScan();
  }

  _stopScan() {
    FlutterBluePlus.stopScan();
    _scanSubscription.cancel();
    setState(() {
      isScanning = false;
    });
  }

  bool _isDeviceAdded(BluetoothDevice device) => _devices.contains(device);

  Future<bool> _allowPermission() async {
    if (!await _requestAndCheckPermission(Permission.location)) {
      return false;
    }
    if (!await _requestAndCheckPermission(Permission.bluetooth)) {
      return false;
    }
    if (!await _requestAndCheckPermission(Permission.bluetoothConnect)) {
      return false;
    }
    if (!await _requestAndCheckPermission(Permission.bluetoothScan)) {
      return false;
    }

    return true;
  }

  Future<bool> _requestAndCheckPermission(Permission permission) async {
    await permission.request();
    var status = await permission.status;
    return !status.isDenied;
  }

  initFile() async {
    setState(() {
      fileLoading = true;
    });
    await PdfGenerator.init();
    file = await generatePdfAndsendtowhatsapp(
      DataOfDtl: GlobalVariables.dtlPriceOrder,
      DataOfHdr: GlobalVariables.hdrPriceOrder,
    );
    pdfController = PdfController(
      document: PdfDocument.openFile(file!.path),
    );
    setState(() {
      fileLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
          backgroundColor: Color(0xff415769),

          centerTitle: true,
          title: const Text("الطابعه",style: TextStyle(fontSize: 15,color: Colors.white,fontWeight: FontWeight.w500),),
          actions: [
            IconButton(
                icon: Icon(Icons.print,color: Colors.white,size: 24,),
                onPressed: () async {
                  _allowPermission().then(
                        (access) {
                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return Dialog(

                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(0),
                            ),
                            child: InVoicePrintScreen(
                              isPrescriptionOrder: true,
                              dmTips: 10,
                              image: file!,
                            ),
                          );
                        },
                      );

                      // await PdfGenerator.init();
                      // File file = await generatePdfAndsendtowhatsapp(
                      //   DataOfDtl: GlobalVariables.dtl,
                      //   DataOfHdr: GlobalVariables.hdr,
                      // );
                      // await PrinterManager.printPdf(file.path);
                      // if (BluetoothScreen3State.selectedDevice == null) {
                      //   ScaffoldMessenger.of(context).showSnackBar(
                      //     SnackBar(content: Text("'الرجاء اختيار الطابعه'")),
                      //   );
                      //   return;
                      // } else {
                      //   await PrinterManager.printPdf(file.path);
                      // }
                      // return;
                    },
                  );
                })
          ],
          leading: IconButton(
            onPressed: () async {
              var userID = GlobalVariables.hdrPriceOrder[0].userCreate;
              var agent = GlobalVariables.hdrPriceOrder[0].agentId;
              var x = await SQLiteDbProvider.db.getMaxCode(18);
              GlobalVariables.hdrPriceOrder.clear();
              GlobalVariables.dtlPriceOrder.clear();
              PosTblSalesModel hdr1 = PosTblSalesModel(
                serialIdSqlite: x,
                agentId: agent,
                payKind: 1,
                docType: 18,
                userCreate: userID,
                createDate: DateTime.now().toString(),
                printCount: 0,
                serialID: 0,
                docDate: DateTime.now().toString(),
                docCase: 0,
                docOn: 0,
                docOnID: 0,
                refNo: x.toString(),
              );
              GlobalVariables.hdrPriceOrder.add(hdr1);
              Navigator.pushReplacementNamed(context, HomeNewScreen.route);
            },
            icon: Icon(Icons.arrow_back_ios,size: 21,color: Colors.white,),
          )),
      body: fileLoading
          ? Center(child: CircularProgressIndicator())
          : PdfView(
        controller: pdfController,
      ),
    );
  }
}
