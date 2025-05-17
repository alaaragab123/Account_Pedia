

import 'dart:convert';
import 'dart:io';
import 'package:pediaPOS/Data/Models/DealersBalance_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tbldealers_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pr_TblTransMonyDtl.dart';
import 'package:pediaPOS/Data/Models/agent_model.dart';
import 'package:pediaPOS/Data/Models/qrcode-model.dart';
import 'package:pediaPOS/Data/Provider/user_provider.dart';
import 'package:pediaPOS/UI/Pdf/Pdf_api.dart';
import 'package:pediaPOS/UI/Reports/AccSheetDealers_screen.dart';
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
import '../../Data/Models/SQLiteModels/pr_TblTransMony.dart';
import '../../Globals/globalVariables.dart';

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

Future<File> generatePdfAndsendtowhatsappp(
    {required List<PosTblTransMoneyDtlModel>? DataOfDtl,
      required List<PosTblTransMoneyModel>? DataOfHdr}) async {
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
  // List<PosTblTransMoneyDtlModel> agents = await SQLiteDbProvider.db.getDtlRecieptData();
  PosTblTransMoneyDtlModel agent = GlobalVariables.dtlCatchReceipt[0];
  PosTblTransMoneyModel agent1 = GlobalVariables.hdrCatchReceipt[0];
  List<AgentModel> agents = await SQLiteDbProvider.db.getAgent();
  AgentModel agentss = agents[0];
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
  String str4;
  try {
    str4 = '${DataOfHdr![0].dealerName.toString()} SAR';
  } catch (e) {
    str4 = 'No Dealer SAR';
  }

  String str5 = ' 0 ';
  List<int> seller = utf8.encode(str1);
  List<int> TRN = utf8.encode(str2);
  List<int> dateTime = utf8.encode(str3);
  List<int> total = utf8.encode(str4);
  List<int> vat_total = utf8.encode(str5);




  List<PosTblDealersModel>? dealerdata;
  if (DataOfHdr != null && DataOfHdr!.isNotEmpty) {
    final hdr = DataOfHdr![0];

    if (hdr.dealerId == null || hdr.dealerId == 0) {
      dealerdata = await db.getDealerByIDSqlite(hdr.dealerIDSqlite.toString());
    } else {
      dealerdata = await db.getDealerById(hdr.dealerId.toString());
    }

  } else {
    // هنا تعاملي مع الحالة: لا يوجد بيانات
    print('⚠️ DataOfHdr is null or empty');
    dealerdata = null; // أو قيمة افتراضية إذا كنت تحتاجينها
  }

  String formatDate(DateTime date) {
    final DateFormat formatter = DateFormat('dd/MM/yyyy'); // تنسيق التاريخ
    return formatter.format(date); // إرجاع التاريخ المنسق
  }
  final pdf = pw.Document(); // import 'package:pdf/widgets.dart' as pw
  pdf.addPage(
    pw.Page(
      theme: theme,
      pageFormat: page,
      build: (pw.Context context) {
        return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [

              pw.Center(child: pw.Text("ايصال استلام نقدية",
                textDirection: pw.TextDirection.rtl,style: pw.TextStyle(fontSize: 15,fontWeight: FontWeight.bold))),
              pw.SizedBox(height: 10),
              pw.Table(
                defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
                columnWidths: {
                  0: pw.FlexColumnWidth(1), // العمود الأول
                  1: pw.FlexColumnWidth(1), // العمود الثاني (بنفس العرض)
                },
                children: [
                  // الصف الأول (عناوين الأعمدة)
                  pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.only(top: 8,bottom: 8),
                        child: pw.Text('استلمنا من السيد: ${agent.dealerName}', textDirection: pw.TextDirection.rtl,style: pw.TextStyle(fontSize: 10,fontWeight: FontWeight.bold)),
                      ),

                    ],
                  ),
                  // صف بيانات

                ],
              ),
              // pw.Row(
              //   mainAxisAlignment: pw.MainAxisAlignment.end,
              //   children: [
              //
              //     pw.Text(
              //       'استلمنا من السيد: ${agent.dealerName}',
              //       textDirection: pw.TextDirection.rtl,
              //       style: pw.TextStyle(fontSize: 22,fontWeight: FontWeight.bold)
              //     ),
              //   ]
              // ),
              pw.SizedBox(height: 5),

              pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.end,

                  children: [
                    pw.Text(
                      formatDate(DateTime.parse('${agent1.DocDate}')),
                      style: pw.TextStyle(fontSize: 10,fontWeight: FontWeight.bold),
                      textDirection: pw.TextDirection.rtl,
                    ),
                    pw.Text(
                      'التاريخ: ',
                      textDirection: pw.TextDirection.rtl
                        ,style: pw.TextStyle(fontSize: 10,fontWeight: FontWeight.bold)
                    ),
                  ]
              ),
              pw.SizedBox(height: 5),
              pw.Table(
                defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
                columnWidths: {
                  0: pw.FlexColumnWidth(1), // العمود الأول
                  1: pw.FlexColumnWidth(1), // العمود الثاني (بنفس العرض)
                },
                children: [
                  // الصف الأول (عناوين الأعمدة)
                  pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.only(top: 8,bottom: 8),
                        child: pw.Text('مسئول البيع :  ${agentss.agentName}', textDirection: pw.TextDirection.rtl,style: pw.TextStyle(fontSize: 10,fontWeight: FontWeight.bold)),
                      ),

                    ],
                  ),
                  // صف بيانات

                ],
              ),

              pw.SizedBox(height: 10),
              pw.Table(
                border: pw.TableBorder.all(),
                defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
                columnWidths: {
                  0: pw.FlexColumnWidth(1), // العمود الأول
                  1: pw.FlexColumnWidth(1), // العمود الثاني (بنفس العرض)
                },
                children: [
                  // الصف الأول (عناوين الأعمدة)
                  pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('المدفوع', textDirection: pw.TextDirection.rtl,style: pw.TextStyle(fontSize: 10,fontWeight: FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('البيان', textDirection: pw.TextDirection.rtl,style: pw.TextStyle(fontSize: 10,fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  // صف بيانات
                  pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('${agent.CrDbValue.toString()}', textDirection: pw.TextDirection.rtl,style: pw.TextStyle(fontSize: 10,fontWeight: FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('${agent1.note}', textDirection: pw.TextDirection.rtl,style: pw.TextStyle(fontSize: 10,fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              ),

              pw.SizedBox(height: 10),
              pw.Text("التوقيع:..............................",textDirection: pw.TextDirection.rtl,style: pw.TextStyle(fontSize: 10,fontWeight: FontWeight.bold))

            ],

        );
      },
    ),
  );



  final fallbackName = "unknown_dealer.pdf";
  return PdfApi.saveDocument(name: fallbackName, pdf: pdf);}

Future<bool> generatePdfAndprint(
    {required List<PosTblTransMoneyDtlModel>? DataOfDtl,
      required List<PosTblTransMoneyModel>? DataOfHdr}) async {
  final arabicfont2 =
  await fontFromAssetBundle('assets/fonts/hacen_tunisia.ttf');

  final arabicfont =
  Font.ttf(await rootBundle.load("assets/fonts/hacen_tunisia.ttf"));

  final theme = ThemeData.withFont(
    base: Font.ttf(await rootBundle.load('assets/fonts/hacen_tunisia.ttf')),
  );
  PdfPageFormat page = PdfPageFormat.roll80;
  SQLiteDbProvider db = SQLiteDbProvider();
  PosTblTransMoneyDtlModel agent = GlobalVariables.dtlCatchReceipt[0];
  PosTblTransMoneyModel agent1 = GlobalVariables.hdrCatchReceipt[0];

  List<PosTblDealersModel> dealerdata;
  if (DataOfHdr![0].dealerId == null || DataOfHdr[0].dealerId == 0) {
    dealerdata =
    await db.getDealerByIDSqlite(DataOfHdr[0].dealerIDSqlite.toString());
  } else {
    dealerdata = await db.getDealerById(DataOfHdr[0].dealerId.toString());
  }
  String formatDate(DateTime date) {
    final DateFormat formatter = DateFormat('dd/MM/yyyy'); // تنسيق التاريخ
    return formatter.format(date); // إرجاع التاريخ المنسق
  }
  final pdf = pw.Document(); // import 'package:pdf/widgets.dart' as pw
  pdf.addPage(
    pw.Page(
      // theme: theme,
      pageFormat: page,
      build: (pw.Context context) {
        return pw.Center(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Center(child: pw.Text("ايصال استلام نقدية",
                textDirection: pw.TextDirection.rtl,)),
              pw.SizedBox(height: 10),

              pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.end,
                  children: [
                    pw.Text(
                      agent.dealerName,
                      textDirection: pw.TextDirection.rtl,
                    ),
                    pw.Text(
                      'استلمنا من السيد: ',
                      textDirection: pw.TextDirection.rtl,
                    ),
                  ]
              ),
              pw.SizedBox(height: 10),

              pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.end,

                  children: [
                    pw.Text(
                      formatDate(DateTime.parse('${agent1.DocDate}')),
                      textDirection: pw.TextDirection.rtl,
                    ),
                    pw.Text(
                      'التاريخ: ',
                      textDirection: pw.TextDirection.rtl,
                    ),
                  ]
              ),

              pw.SizedBox(height: 20),
              pw.Table(
                border: pw.TableBorder.all(),
                defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
                columnWidths: {
                  0: pw.FlexColumnWidth(1), // العمود الأول
                  1: pw.FlexColumnWidth(1), // العمود الثاني (بنفس العرض)
                },
                children: [
                  // الصف الأول (عناوين الأعمدة)
                  pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('المدفوع', textDirection: pw.TextDirection.rtl),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('البيان', textDirection: pw.TextDirection.rtl),
                      ),
                    ],
                  ),
                  // صف بيانات
                  pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('${agent.CrDbValue.toString()}', textDirection: pw.TextDirection.rtl),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('${agent1.note}', textDirection: pw.TextDirection.rtl),
                      ),
                    ],
                  ),
                ],
              ),

              pw.SizedBox(height: 10),
              pw.Text("التوقيع:...............................",textDirection: pw.TextDirection.rtl,)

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

