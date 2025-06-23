

import 'dart:convert';
import 'dart:io';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tbldealers_model.dart';
import 'package:pediaPOS/Data/Models/agent_model.dart';
import 'package:pediaPOS/Data/Models/qrcode-model.dart';
import 'package:pediaPOS/Data/Provider/user_provider.dart';
import 'package:pediaPOS/core/utils/functions/addToListItemInvoice.dart';
import 'package:pediaPOS/core/utils/network/cache_helper.dart';
import 'package:pediaPOS/core/utils/network/sqlite.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' hide TextDirection hide Colors;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tblsales_dtl_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tblsales_model.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'dart:ui' as ui;

//import 'package:printing/printing.dart';
import 'Pdf_api.dart';

PdfPageFormat page = PdfPageFormat.roll80;

// Future<ui.Image> generateQRCodeImage(String content) async {
//   // Validate and generate QR code
//   final qrValidationResult = QrValidator.validate(
//     data: content,
//     version: QrVersions.auto,
//     errorCorrectionLevel: QrErrorCorrectLevel.L,
//   );

//   if (qrValidationResult.status == QrValidationStatus.valid) {
//     final qrCode = qrValidationResult.qrCode!;
//     final painter = QrPainter.withQr(
//       qr: qrCode,
//       color: const Color(0xFF000000),
//       gapless: true,
//       emptyColor: const Color(0xFFFFFFFF),
//     );

//     // Generate image from QR code
//     final ui.Image qrImage =
//         await painter.toImage(300); // Adjust size if needed
//     return qrImage;
//   } else {
//     throw Exception('Failed to generate QR Code');
//   }
// }

Future<File> generatePdfAndsendtowhatsapp(
    {required List<PosTblSalesDtlModel>? DataOfDtl,
      required List<PosTblSalesModel>? DataOfHdr}) async {
  // final theme = ThemeData.withFont(
  //   base: Font.ttf(await rootBundle
  //       .load('assets/fonts/NotoNaskhArabic-VariableFont_wght.ttf')),
  //   bold: Font.ttf(await rootBundle
  //       .load('assets/fonts/NotoNaskhArabic-VariableFont_wght.ttf')),
  // );
  final theme = ThemeData.withFont(
    base: Font.ttf(await rootBundle.load('assets/fonts/Alexandria-Bold.ttf')),
    bold: Font.ttf(
        await rootBundle.load('assets/fonts/Alexandria-ExtraBold.ttf')),
  );
  List<AgentModel> agents = await SQLiteDbProvider.db.getAgent();
  AgentModel agent = agents[0];
  print(agent.agentName);
  PdfPageFormat page = PdfPageFormat.roll80;
  SQLiteDbProvider db = SQLiteDbProvider();
  List<Map<String, dynamic>> datacom =
  await SQLiteDbProvider.db.getAllCompanyData();
  final String base64String = "${datacom[0]["logophoto"]}";
  Uint8List logoImageBytes = base64Decode(base64String);
  final companylogo = pw.MemoryImage(logoImageBytes);

  Future<dynamic> generateQRCodeImage(String content) async {
    final qrValidationResult = QrValidator.validate(
      data: content,
      version: QrVersions.auto,
      errorCorrectionLevel: QrErrorCorrectLevel.L,
    );

    if (qrValidationResult.status == QrValidationStatus.valid) {
      final qrCode = qrValidationResult.qrCode!;
      final painter = QrPainter.withQr(
        qr: qrCode,
        color: const Color(0xFF000000),
        gapless: true,
        emptyColor: const Color(0xFFFFFFFF),
      );

      final ui.Image qrImage = await painter.toImage(200);
      final ByteData? byteData =
      await qrImage.toByteData(format: ui.ImageByteFormat.png);
      final Uint8List imageData = byteData!.buffer.asUint8List();

      return pw.MemoryImage(imageData);
    } else {
      throw Exception('Failed to generate QR Code');
    }
  }
  DateTime invTime = DateTime.now().toUtc();
  DateFormat dateFormat = DateFormat("yyyy-MM-dd'T'HH:mm:ss'Z'");
  String formattedDate = dateFormat.format(invTime);
  String str1 = ' ${CacheHelper.getData(key: "Company_Name")} ';
  String str2 = '${321564825698523}';
  String str3 =
      formattedDate;
  String str4 =
      ' ${DataOfHdr?[0].docNetPrice.toString() ?? 0} SAR';
  String str5 = ' 0 ';
  List<int> seller = utf8.encode(str1);
  List<int> TRN = utf8.encode(str2);
  List<int> dateTime = utf8.encode(str3);
  List<int> total = utf8.encode(str4);
  List<int> vat_total = utf8.encode(str5);


  String content3 =
      " \n Seller's TRN : ${321564825698523} \n Seller's Name : ${CacheHelper.getData(key: "Company_Name")} \n Invoice Date/Time : ${DateFormat.yMEd().add_jms().format(DateTime.now())} \n Invoice Total (with VAT) : ${DataOfHdr?[0].docNetPrice.toString() ?? 0} SAR \n vat Total: 0 SAR";
  String content2 =
      "-------------------------------------\n Seller's Name : ${CacheHelper.getData(key: "Company_Name")}\n-------------------------------------\nSeller's TRN : ${321564825698523}\n-------------------------------------Invoice Date/Time : ${DateFormat.yMEd().add_jms().format(DateTime.now())}\n-------------------------------------\nInvoice Total (with VAT) : ${DataOfHdr?[0].docNetPrice.toString() ?? 0} SAR\n-------------------------------------\nvat Total: 0 SAR\n-------------------------------------\n"; // Your QR code content
  var content = [
    "-------------------------------------",
    "Seller's Name : ${CacheHelper.getData(key: "Company_Name")}",
    "-------------------------------------",
    "Seller's TRN : ${321564825698523}",
    "-------------------------------------",
    "Invoice Date/Time : ${DateFormat.yMEd().add_jms().format(DateTime.now())}",
    "-------------------------------------",
    "Invoice Total (with VAT) : ${DataOfHdr?[0].docNetPrice.toString() ?? 0} SAR",
    "-------------------------------------",
    "vat Total: 0 SAR",
    "-------------------------------------",
  ];
  String afterallprocess =  qrCodeModel.toBase64("Seller's Name :${seller}", "Seller's TRN :  ${TRN}", "Invoice Date/Time : ${dateTime}", "Invoice Total (with VAT) ${total} SAR ", "VAT Total: ${vat_total} SAR");

  var qrImage = await generateQRCodeImage(afterallprocess);

  List<PosTblDealersModel> dealerdata;
  if (DataOfHdr![0].dealerId == null || DataOfHdr[0].dealerId == 0) {
    dealerdata =
    await db.getDealerByIDSqlite(DataOfHdr[0].dealerIDSqlite.toString());
  } else {
    dealerdata = await db.getDealerById(DataOfHdr[0].dealerId.toString());
  }

  final pdf = pw.Document(); // import 'package:pdf/widgets.dart' as pw
  pdf.addPage(
    pw.Page(
      theme: theme,
      pageFormat: page,
      build: (pw.Context context) {
        return pw.Center(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SizedBox(
                height: 5,
              ),

              // Container(
              //   height: 40,
              //   width: double.infinity,
              //   decoration: BoxDecoration(
              //     borderRadius: BorderRadius.circular(20),
              //     color: PdfColor.fromHex("#7C7B76"),
              //   ),
              //child:
              //  pw.Container(
              //   child:
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: 0,
                  ),
                  pw.Image(companylogo, height: 100, width: 100),
                  SizedBox(
                    width: 0,
                  ),
                ],
              ),

              //  ),
              Center(
                child: Text(
                  "${CacheHelper.getData(key: "Company_Name")}",
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    flex: 1,
                    child: Text(
                      "  ${datacom[0]["address"]}",
                      textDirection: TextDirection.rtl,
                      style:
                      TextStyle(fontSize: 7, fontWeight: FontWeight.bold),
                    ),
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      "   ضريبي  :  ${datacom[0]["taxID"]}",
                      textDirection: TextDirection.rtl,
                      style:
                      TextStyle(fontSize: 7, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 3,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    flex: 1,
                    child: Text(
                      "   ت  :  ${datacom[0]["tel"]}",
                      textDirection: TextDirection.rtl,
                      style:
                      TextStyle(fontSize: 7, fontWeight: FontWeight.bold),
                    ),
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      " س . ت   :  ${datacom[0]["segelNumber"]}",
                      textDirection: TextDirection.rtl,
                      style:
                      TextStyle(fontSize: 7, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 5,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(

                    child: DataOfHdr![0].docType == 2 ? Text(
                      "الفاتورة  : فاتورة مبيعات",
                      textDirection: TextDirection.rtl,
                      style:
                      TextStyle(fontSize: 7, fontWeight: FontWeight.bold),
                    ) : DataOfHdr![0].docType == 4   ? Text(
                      "الفاتورة  : فاتورة مرتجع بيع",
                      textDirection: TextDirection.rtl,
                      style:
                      TextStyle(fontSize: 7, fontWeight: FontWeight.bold),
                    ) :Text(
                            "الفاتورة  : فاتورة عرض سعر",
                             textDirection: TextDirection.rtl,
                             style:
                               TextStyle(fontSize: 7, fontWeight: FontWeight.bold),
                                )
                  ),

                ],
              ),
              SizedBox(
                height: 3,
              ),
              SizedBox(
                height: 3,
              ),
              Divider(
                //  color: Colors.black,
                  thickness: 1.5),
              // SizedBox(
              //   height: 5,
              // ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    flex: 1,
                    child: Text(
                      " رقم الفاتورة:  ${DataOfHdr[0].serialIdSqlite}",
                      textDirection: TextDirection.rtl,
                      style:
                      TextStyle(fontSize: 9, fontWeight: FontWeight.bold),
                    ),
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      " نوع الفاتورة:  ${DataOfHdr[0].payKind == 1 ? "نقدى" : DataOfHdr[0].payKind == 2 ? "أجل" : "بطاقة"}",
                      textDirection: TextDirection.rtl,
                      style:
                      TextStyle(fontSize: 8, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),

              SizedBox(
                height: 5,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    flex: 1,
                    child: Text(
                      "  التاريخ  :  ${DateFormat('dd-MM-yyyy').format(DateTime.now())}",
                      textDirection: TextDirection.rtl,
                      style:
                      TextStyle(fontSize: 8, fontWeight: FontWeight.bold),
                    ),
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      "  مسئول البيع  : \n ${agent.agentName}",
                      textDirection: TextDirection.rtl,
                      style:
                      TextStyle(fontSize: 7, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 5,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    flex: 1,
                    child: Text(
                      "  كود العميل  :  ${DataOfHdr[0].dealerId}",
                      textDirection: TextDirection.rtl,
                      style:
                      TextStyle(fontSize: 8, fontWeight: FontWeight.bold),
                    ),
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      " اسم  العميل  : \n  ${DataOfHdr[0].dealerName}",
                      textDirection: TextDirection.rtl,
                      style:
                      TextStyle(fontSize: 7, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 5,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    flex: 1,
                    child: Text(
                      " عنوان العميل  : \n ${dealerdata[0].address}",
                      textDirection: TextDirection.rtl,
                      style:
                      TextStyle(fontSize: 7, fontWeight: FontWeight.bold),
                    ),
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      " رقم الموبايل  : \n ${dealerdata[0].mobile}",
                      textDirection: TextDirection.rtl,
                      style:
                      TextStyle(fontSize: 7, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 5,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(

                    child: Text(
                      " رقم التسجيل الضريبي للعميل  :  ${dealerdata[0].taxCard}",
                      textDirection: TextDirection.rtl,
                      style:
                      TextStyle(fontSize: 7, fontWeight: FontWeight.bold),
                    ),
                  ),

                ],
              ),

              Divider(
                //  color: Colors.black,
                  thickness: 1),
              SizedBox(
                height: 3,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    flex: 1,
                    child: Text(
                      "الإجمالي",
                      textDirection: TextDirection.rtl,
                      style:
                      TextStyle(fontSize: 7, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      "السعر",
                      textDirection: TextDirection.rtl,
                      style:
                      TextStyle(fontSize: 8, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      "الكمية",
                      textDirection: TextDirection.rtl,
                      style:
                      TextStyle(fontSize: 8, fontWeight: FontWeight.bold),
                    ),
                  ),
                  // SizedBox(width: 3),
                  Expanded(
                    flex: 1,
                    child: Text(
                      "الوحدة",
                      textDirection: TextDirection.rtl,
                      style:
                      TextStyle(fontSize: 8, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      "الصنف",
                      textDirection: TextDirection.rtl,
                      style:
                      TextStyle(fontSize: 8, fontWeight: FontWeight.bold),
                    ),
                  ),
                  // Expanded(
                  //   flex: 1,
                  //   child: Text(
                  //     "كود الصنف",
                  //     textDirection: TextDirection.rtl,
                  //     style:
                  //         TextStyle(fontSize: 5, fontWeight: FontWeight.bold),
                  //   ),
                  // )
                ],
              ),
              SizedBox(
                height: 5,
              ),
              ListView.builder(
                  itemBuilder: (Context context, int index) {
                    String subTotal =
                        "${DataOfDtl![index].netPrice * DataOfDtl[index].quantity}";

                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          flex: 1,
                          child: Text(
                            DataOfDtl[index].netPrice.toString(),
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                                fontSize: 8, fontWeight: FontWeight.bold),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Text(
                            DataOfDtl[index].itemPrice.toString(),
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                                fontSize: 8, fontWeight: FontWeight.bold),
                          ),
                        ),
                        pw.SizedBox(width: 5),
                        Expanded(
                          flex: 1,
                          child: Text(
                            DataOfDtl[index].quantity.toString(),
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 8, fontWeight: FontWeight.bold),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Text(
                            DataOfDtl[index].unitName,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                                fontSize: 8, fontWeight: FontWeight.bold),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(DataOfDtl[index].itemName,
                              style: TextStyle(
                                  fontSize: 8, fontWeight: FontWeight.bold),
                              textDirection: TextDirection.rtl),
                        ),
                        // Expanded(
                        //   flex: 1,
                        //   child: Text(DataOfDtl[index].codeDtl,
                        //       style: TextStyle(
                        //           fontSize: 3, fontWeight: FontWeight.bold),
                        //       textDirection: TextDirection.rtl),
                        // ),
                      ],
                    );
                  },
                  itemCount: DataOfDtl!.length),
              SizedBox(
                height: 5,
              ),
              Divider(
                //  color: Colors.black,
                  thickness: 1),
              SizedBox(
                height: 3,
              ),
              ListView.builder(
                  itemBuilder: (Context context, int index) {
                    num subtotal = 0;
                    for (int i = 0; i < DataOfDtl.length; i++) {
                      subtotal = subtotal + DataOfDtl[index].netPrice;
                    }
                    // "   الإجمالى للفاتورة :  ${subtotal} ",

                    return pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                              "${DataOfHdr[0].docNetPrice.toStringAsFixed(2)}"),
                          Text(
                            " صافي الفاتورة  :  ",
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ]);
                  },
                  itemCount: 1),
              SizedBox(
                height: 3,
              ),
              Divider(
                //  color: Colors.black,
                  thickness: 1),
              // Add the QR code image

              pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      width: 0,
                    ),
                    pw.Image(qrImage),
                    SizedBox(
                      width: 0,
                    )
                  ]),

//                        SizedBox(
              //   width: 3,
              // ),
              //     ]
              //   ),
              // SizedBox(
              //   height: 3,
              // ),
              // Text("*******"),
              // SizedBox(
              //   height: 2,
              // ),
              // SizedBox(
              //   width: double.infinity,
              //   child: Text(
              //     "                    للتواصل مع الشركة الرجاء الإتصال على رقم     ",
              //     textDirection: TextDirection.rtl,
              //     style: TextStyle(fontSize: 7, fontWeight: FontWeight.bold),
              //   ),
              // ),
              // Center(
              //   child: Text(
              //     "  012365412369     ",
              //     textDirection: TextDirection.rtl,
              //     style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold),
              //   ),
              // ),
              SizedBox(
                height: 10,
              ),
            ],
          ),
        );
      },
    ),
  );

  return PdfApi.saveDocument(name: "${DataOfHdr[0].dealerName}.pdf", pdf: pdf);
}

Future<bool> generatePdfAndprint(
    {required List<PosTblSalesDtlModel>? DataOfDtl,
      required List<PosTblSalesModel>? DataOfHdr}) async {
  final arabicfont2 =
  await fontFromAssetBundle('assets/fonts/hacen_tunisia.ttf');

  final arabicfont =
  Font.ttf(await rootBundle.load("assets/fonts/hacen_tunisia.ttf"));

  final theme = ThemeData.withFont(
    base: Font.ttf(await rootBundle.load('assets/fonts/hacen_tunisia.ttf')),
  );
  PdfPageFormat page = PdfPageFormat.roll80;
  SQLiteDbProvider db = SQLiteDbProvider();

  List<PosTblDealersModel> dealerdata;
  if (DataOfHdr![0].dealerId == null || DataOfHdr[0].dealerId == 0) {
    dealerdata =
    await db.getDealerByIDSqlite(DataOfHdr[0].dealerIDSqlite.toString());
  } else {
    dealerdata = await db.getDealerById(DataOfHdr[0].dealerId.toString());
  }

  final pdf = pw.Document(); // import 'package:pdf/widgets.dart' as pw
  pdf.addPage(
    pw.Page(
      // theme: theme,
      pageFormat: page,
      build: (pw.Context context) {
        return pw.Center(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SizedBox(
                height: 5,
              ),
              Container(
                height: 40,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: PdfColor.fromHex("#7C7B76"),
                ),
                child: Center(
                  child: Text(
                    "${CacheHelper.getData(key: "Company_Name")}",
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      font: arabicfont2,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 5,
              ),
              Text(
                "********************************",
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  font: arabicfont2,
                ),
              ),
              SizedBox(
                height: 5,
              ),
              Text(
                "  التاريخ  :  ${DateFormat('dd-MM-yyyy').format(DateTime.now())}",
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  font: arabicfont2,
                ),
              ),
              SizedBox(
                height: 5,
              ),
              SizedBox(
                width: double.infinity,
                // "${DateFormat('hh : mm : ss : aaa').format(DateTime.now())} : الساعة  ",

                child: Text(
                  "  الساعة  :  ${DateFormat('mm : hh aaa').format(DateTime.now())}",
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontSize: 10,
                    font: arabicfont2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(
                height: 5,
              ),
              Align(
                alignment: Alignment.centerRight,
                // " ${DataOfHdr![0].serialIdSqlite}  :  رقم القاتورة  ",

                child: Text(
                  "  رقم عرض سعر  :  ${DataOfHdr[0].serialIdSqlite}",
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    font: arabicfont2,
                  ),
                ),
              ),
              SizedBox(
                height: 3,
              ),
              // Text("********************************",
              // style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),),
              SizedBox(
                height: 3,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    flex: 1,
                    child: Text(
                      "الإجمالي",
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        font: arabicfont2,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      "السعر",
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        font: arabicfont2,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      "الكمية",
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        font: arabicfont2,
                      ),
                    ),
                  ),
                  // SizedBox(width: 3),
                  Expanded(
                    flex: 2,
                    child: Text(
                      "الصنف",
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        font: arabicfont2,
                      ),
                    ),
                  )
                ],
              ),
              SizedBox(
                height: 5,
              ),
              ListView.builder(
                  itemBuilder: (Context context, int index) {
                    String subTotal =
                        "${DataOfDtl![index].netPrice * DataOfDtl[index].quantity}";

                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          flex: 1,
                          child: Text(
                            DataOfDtl[index].netPrice.toString(),
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                                font: arabicfont2,
                                fontSize: 10,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Text(
                            DataOfDtl[index].itemPrice.toString(),
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                                font: arabicfont2,
                                fontSize: 10,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Text(
                            DataOfDtl[index].quantity.toString(),
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                                font: arabicfont2,
                                fontSize: 10,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(DataOfDtl[index].itemName,
                              style: TextStyle(
                                  font: arabicfont2,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold),
                              textDirection: TextDirection.rtl),
                        ),
                      ],
                    );
                  },
                  itemCount: DataOfDtl!.length),
              SizedBox(
                height: 5,
              ),
              Text(
                "********************************",
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  font: arabicfont2,
                ),
              ),
              SizedBox(
                height: 3,
              ),
              ListView.builder(
                  itemBuilder: (Context context, int index) {
                    num subtotal = 0;
                    for (int i = 0; i < DataOfDtl.length; i++) {
                      subtotal = subtotal + DataOfDtl[index].netPrice;
                    }
                    // "   الإجمالى للفاتورة :  ${subtotal} ",

                    return Text(
                      " صافي الفاتورة  :  ${DataOfHdr[0].docNetPrice.toString()}",
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        font: arabicfont2,
                      ),
                    );
                  },
                  itemCount: 1),
              SizedBox(
                height: 3,
              ),
              Text(
                "********************************",
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  font: arabicfont2,
                ),
              ),
              SizedBox(
                height: 3,
              ),
              SizedBox(
                width: double.infinity,
                child: Text(
                  " اسم  العميل  :  ${DataOfHdr[0].dealerName}",
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    font: arabicfont2,
                  ),
                ),
              ),
              SizedBox(
                height: 5,
              ),
              SizedBox(
                width: double.infinity,
                child: Text(
                  " رقم الموبايل  :  ${dealerdata[0].mobile}",
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    font: arabicfont2,
                  ),
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: Text(
                  " عنوان العميل  :  ${dealerdata[0].address}",
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    font: arabicfont2,
                  ),
                ),
              ),
              // SizedBox(
              //   height: 3,
              // ),
              // Text("*******"),
              // SizedBox(
              //   height: 2,
              // ),
              // SizedBox(
              //   width: double.infinity,
              //   child: Text(
              //     "                    للتواصل مع الشركة الرجاء الإتصال على رقم     ",
              //     textDirection: TextDirection.rtl,
              //     style: TextStyle(fontSize: 7, fontWeight: FontWeight.bold),
              //   ),
              // ),
              // Center(
              //   child: Text(
              //     "  012365412369     ",
              //     textDirection: TextDirection.rtl,
              //     style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold),
              //   ),
              // ),
              SizedBox(
                height: 10,
              ),
            ],
          ),
        );
      },
    ),
  );

  return await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save());
  // PdfApi.saveDocument(name: "${DataOfHdr[0].dealerName}.pdf", pdf: pdf);
}

