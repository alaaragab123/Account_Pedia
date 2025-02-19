import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tblsales_dtl_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tblsales_model.dart';
import 'package:pediaPOS/core/utils/network/cache_helper.dart';
import 'package:printing/printing.dart';

class PrintPage extends StatelessWidget {
  final List<PosTblSalesDtlModel>? dataOfDtl;
  final List<PosTblSalesModel>? dataOfHdr;
  var itemName;
  var quantity;
  var itemPrice;
  var qenPrice;


  PrintPage({
    Key? key,
    required this.dataOfDtl,
    required this.dataOfHdr,
    required this.itemName,
    required this.quantity,
    required this.itemPrice,
    required this.qenPrice,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("صفحة الطباعة"),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            generatePdfAndPrint(dataOfDtl: dataOfDtl, dataOfHdr: dataOfHdr);
          },
          child: const Text("توليد وطباعة PDF"),
        ),
      ),
    );
  }

  Future<bool> generatePdfAndPrint({
    required List<PosTblSalesDtlModel>? dataOfDtl,
    required List<PosTblSalesModel>? dataOfHdr,
  }) async {
    final arabicFont = await fontFromAssetBundle('assets/fonts/hacen_tunisia.ttf');

    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.SizedBox(height: 10),
              pw.Container(
                height: 40,
                decoration: pw.BoxDecoration(
                  borderRadius: pw.BorderRadius.circular(20),
                  color: PdfColor.fromHex("#7C7B76"),
                ),
                child: pw.Center(
                  child: pw.Text(
                    "اسم الشركة: ${CacheHelper.getData(key: "Company_Name")}",
                    style: pw.TextStyle(font: arabicFont, fontSize: 15, fontWeight: pw.FontWeight.bold),
                    textDirection: pw.TextDirection.rtl,
                  ),
                ),
              ),
              pw.SizedBox(height: 5),
              pw.Text(
                "********************************",
                style: pw.TextStyle(font: arabicFont, fontSize: 10, fontWeight: pw.FontWeight.bold),
                textDirection: pw.TextDirection.rtl,
              ),
              pw.SizedBox(height: 5),
              pw.Text(
                "التاريخ: ${DateFormat('dd-MM-yyyy').format(DateTime.now())}",
                style: pw.TextStyle(font: arabicFont, fontSize: 10, fontWeight: pw.FontWeight.bold),
                textDirection: pw.TextDirection.rtl,
              ),
              pw.Text(
                "الساعة: ${DateFormat('mm : hh aaa').format(DateTime.now())}",
                style: pw.TextStyle(font: arabicFont, fontSize: 10, fontWeight: pw.FontWeight.bold),
                textDirection: pw.TextDirection.rtl,
              ),
              pw.SizedBox(height: 5),
              pw.Text(
                "رقم عرض السعر: ${dataOfHdr![0].serialIdSqlite}",
                style: pw.TextStyle(font: arabicFont, fontSize: 10, fontWeight: pw.FontWeight.bold),
                textDirection: pw.TextDirection.rtl,
              ),
              pw.SizedBox(height: 10),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    "الإجمالي",
                    style: pw.TextStyle(font: arabicFont, fontSize: 10, fontWeight: pw.FontWeight.bold),
                    textDirection: pw.TextDirection.rtl,
                  ),
                  pw.Text(
                    "السعر",
                    style: pw.TextStyle(font: arabicFont, fontSize: 10, fontWeight: pw.FontWeight.bold),
                    textDirection: pw.TextDirection.rtl,
                  ),
                  pw.Text(
                    "الكمية",
                    style: pw.TextStyle(font: arabicFont, fontSize: 10, fontWeight: pw.FontWeight.bold),
                    textDirection: pw.TextDirection.rtl,
                  ),
                  pw.Text(
                    "الصنف",
                    style: pw.TextStyle(font: arabicFont, fontSize: 10, fontWeight: pw.FontWeight.bold),
                    textDirection: pw.TextDirection.rtl,
                  ),
                ],
              ),
              pw.Divider(),
              pw.ListView.builder(
                itemCount: dataOfDtl!.length,
                itemBuilder: (context, index) {
                  return pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        "${dataOfDtl[index].netPrice * dataOfDtl[index].quantity}",
                        style: pw.TextStyle(font: arabicFont, fontSize: 10, fontWeight: pw.FontWeight.bold),
                        textDirection: pw.TextDirection.rtl,
                      ),
                      pw.Text(
                        dataOfDtl[index].itemPrice.toString(),
                        style: pw.TextStyle(font: arabicFont, fontSize: 10, fontWeight: pw.FontWeight.bold),
                        textDirection: pw.TextDirection.rtl,
                      ),
                      pw.Text(
                        dataOfDtl[index].quantity.toString(),
                        style: pw.TextStyle(font: arabicFont, fontSize: 10, fontWeight: pw.FontWeight.bold),
                        textDirection: pw.TextDirection.rtl,
                      ),
                      pw.Text(
                        dataOfDtl[index].itemName,
                        style: pw.TextStyle(font: arabicFont, fontSize: 10, fontWeight: pw.FontWeight.bold),
                        textDirection: pw.TextDirection.rtl,
                      ),
                    ],
                  );
                },
              ),
              pw.SizedBox(height: 10),
              pw.Text(
                "صافي الفاتورة: ${dataOfHdr[0].docNetPrice.toString()}",
                style: pw.TextStyle(font: arabicFont, fontSize: 12, fontWeight: pw.FontWeight.bold),
                textDirection: pw.TextDirection.rtl,
              ),
              pw.SizedBox(height: 10),
              pw.Text(
                "اسم العميل: ${dataOfHdr[0].dealerName}",
                style: pw.TextStyle(font: arabicFont, fontSize: 12, fontWeight: pw.FontWeight.bold),
                textDirection: pw.TextDirection.rtl,
              ),
            ],
          );
        },
      ),
    );

    return await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }
}
