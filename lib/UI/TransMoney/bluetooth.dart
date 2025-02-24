import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:io';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:pdfx/pdfx.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pr_TblTransMony.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pr_TblTransMonyDtl.dart';
import 'package:pediaPOS/Data/Models/agent_model.dart';
import 'package:pediaPOS/UI/TransMoney/print_pdf.dart';
import 'package:pediaPOS/UI/homeNew.dart';
import 'package:pediaPOS/bluetooth_module/invoice_printer.dart';
import 'package:pediaPOS/bluetooth_module/pdf_utils/pdf_creator.dart';
import 'package:pediaPOS/bluetooth_module/print_maneger.dart';
import 'package:pediaPOS/core/utils/network/cache_helper.dart';
import 'package:pediaPOS/core/utils/network/sqlite.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../Globals/GlobalVariables.dart';


class BluetoothScreen33 extends StatefulWidget {
  const BluetoothScreen33({super.key});

  @override
  State<BluetoothScreen33> createState() => BluetoothScreen33State();
}

class BluetoothScreen33State extends State<BluetoothScreen33> {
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
    file = await generatePdfAndsendtowhatsappp(
      DataOfDtl: GlobalVariables.dtlCatchReceipt,
      DataOfHdr: GlobalVariables.hdrCatchReceipt,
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
          title: const Text("الطابعه", style: TextStyle(fontSize: 15, color: Colors.white, fontWeight: FontWeight.w500)),
          actions: [
            IconButton(
                icon: Icon(Icons.print, color: Colors.white, size: 24),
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
                    },
                  );
                })
          ],
          leading: IconButton(
            onPressed: () async {
              var userID = CacheHelper.getData(key: "User_ID");
              var agents = await SQLiteDbProvider.db.getAgent();
              AgentModel agent = agents[0];
              var x = await SQLiteDbProvider.db.getMaxCode(11);
              GlobalVariables.hdrCatchReceipt.clear();
              GlobalVariables.dtlCatchReceipt.clear();
              PosTblTransMoneyModel hdr1 = PosTblTransMoneyModel(
                serialIdSqlite: x,
                payMethod: 1,
                userCreate: userID,
                createDate: DateTime.now().toString(),
                printCount: 0,
                crdAcc: 0,
                cheekDate: DateTime.now().toString(),
                serialID: 0,
                DocDate: DateTime.now().toString(),
                docCase: 0,
                refNo: x.toString(),
              );
              GlobalVariables.hdrCatchReceipt.add(hdr1);
              PosTblTransMoneyDtlModel dtl1 = PosTblTransMoneyDtlModel(
                serialId: 0,
                recId: 1,
                AccType: 1,
                serialIdSqlite: x,
                CrDbValue: 0,
                AgentID: agent.agentlID,
                InvType: 1,
              );
              GlobalVariables.dtlCatchReceipt.add(dtl1);
              Navigator.pushReplacementNamed(context, HomeNewScreen.route);
            },
            icon: Icon(Icons.arrow_back_ios, size: 21, color: Colors.white),
          )),
      body: fileLoading
          ? Center(child: CircularProgressIndicator())
          : PdfView(
        controller: pdfController,
      ),
    );
  }
}