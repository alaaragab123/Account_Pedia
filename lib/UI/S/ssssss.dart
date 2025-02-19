import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';

import '../../core/utils/network/cache_helper.dart';

class InvoicePdf extends StatelessWidget {
  final arabicfont2; // تأكد من أنك قد قمت بتحديد الخط العربي
  final DataOfHdr;  // تأكد من تعريف هذا المتغير في مكان آخر
  final DataOfDtl;  // تأكد من تعريف هذا المتغير في مكان آخر
  final dealerdata; // تأكد من تعريف هذا المتغير في مكان آخر

  InvoicePdf({
    Key? key,
    required this.arabicfont2,
    required this.DataOfHdr,
    required this.DataOfDtl,
    required this.dealerdata,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Invoice PDF')),
      body: Center(
        child: ElevatedButton(
          onPressed: () async {
            final pdf = pw.Document();
            pdf.addPage(
              pw.Page(
                pageFormat: PdfPageFormat.a4,
                build: (pw.Context context) {
                  return pw.Center(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.SizedBox(height: 5),
                        pw.Container(
                          height: 40,
                          width: double.infinity,
                          decoration: pw.BoxDecoration(
                            borderRadius: pw.BorderRadius.circular(20),
                            color: PdfColor(0,0,0),
                          ),
                          child: pw.Center(
                            child: pw.Text(
                              "${CacheHelper.getData(key: "Company_Name")}",
                              textDirection: pw.TextDirection.rtl,
                              style: pw.TextStyle(
                                font: arabicfont2,
                                fontSize: 15,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        pw.SizedBox(height: 5),
                        pw.Text(
                          "********************************",
                          style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                            font: arabicfont2,
                          ),
                        ),
                        pw.SizedBox(height: 5),
                        pw.Text(
                          "  التاريخ  :  ${DateFormat('dd-MM-yyyy').format(DateTime.now())}",
                          textDirection: pw.TextDirection.rtl,
                          style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                            font: arabicfont2,
                          ),
                        ),
                        pw.SizedBox(height: 5),
                        pw.Text(
                          "  الساعة  :  ${DateFormat('hh:mm:ss a').format(DateTime.now())}",
                          textDirection: pw.TextDirection.rtl,
                          style: pw.TextStyle(
                            fontSize: 10,
                            font: arabicfont2,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.SizedBox(height: 5),
                        pw.Text(
                          "  رقم عرض سعر  :  ${DataOfHdr[0].serialIdSqlite}",
                          textDirection: pw.TextDirection.rtl,
                          style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                            font: arabicfont2,
                          ),
                        ),
                        pw.SizedBox(height: 5),
                        // إضافة جدول
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Expanded(
                              flex: 1,
                              child: pw.Text(
                                "الإجمالي",
                                textDirection: pw.TextDirection.rtl,
                                style: pw.TextStyle(
                                  fontSize: 10,
                                  fontWeight: pw.FontWeight.bold,
                                  font: arabicfont2,
                                ),
                              ),
                            ),
                            pw.Expanded(
                              flex: 1,
                              child: pw.Text(
                                "السعر",
                                textDirection: pw.TextDirection.rtl,
                                style: pw.TextStyle(
                                  fontSize: 10,
                                  fontWeight: pw.FontWeight.bold,
                                  font: arabicfont2,
                                ),
                              ),
                            ),
                            pw.Expanded(
                              flex: 1,
                              child: pw.Text(
                                "الكمية",
                                textDirection: pw.TextDirection.rtl,
                                style: pw.TextStyle(
                                  fontSize: 10,
                                  fontWeight: pw.FontWeight.bold,
                                  font: arabicfont2,
                                ),
                              ),
                            ),
                            pw.Expanded(
                              flex: 2,
                              child: pw.Text(
                                "الصنف",
                                textDirection: pw.TextDirection.rtl,
                                style: pw.TextStyle(
                                  fontSize: 10,
                                  fontWeight: pw.FontWeight.bold,
                                  font: arabicfont2,
                                ),
                              ),
                            ),
                          ],
                        ),
                        pw.SizedBox(height: 5),
                        // قائمة العناصر
                        pw.ListView.builder(
                          itemCount: DataOfDtl!.length,
                          itemBuilder: (context, index) {
                            return pw.Row(
                              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                              children: [
                                pw.Expanded(
                                  flex: 1,
                                  child: pw.Text(
                                    DataOfDtl[index].netPrice.toString(),
                                    textDirection: pw.TextDirection.rtl,
                                    style: pw.TextStyle(
                                      font: arabicfont2,
                                      fontSize: 10,
                                      fontWeight: pw.FontWeight.bold,
                                    ),
                                  ),
                                ),
                                pw.Expanded(
                                  flex: 1,
                                  child: pw.Text(
                                    DataOfDtl[index].itemPrice.toString(),
                                    textDirection: pw.TextDirection.rtl,
                                    style: pw.TextStyle(
                                      font: arabicfont2,
                                      fontSize: 10,
                                      fontWeight: pw.FontWeight.bold,
                                    ),
                                  ),
                                ),
                                pw.Expanded(
                                  flex: 1,
                                  child: pw.Text(
                                    DataOfDtl[index].quantity.toString(),
                                    textDirection: pw.TextDirection.rtl,
                                    style: pw.TextStyle(
                                      font: arabicfont2,
                                      fontSize: 10,
                                      fontWeight: pw.FontWeight.bold,
                                    ),
                                  ),
                                ),
                                pw.Expanded(
                                  flex: 2,
                                  child: pw.Text(
                                    DataOfDtl[index].itemName,
                                    textDirection: pw.TextDirection.rtl,
                                    style: pw.TextStyle(
                                      font: arabicfont2,
                                      fontSize: 10,
                                      fontWeight: pw.FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        pw.SizedBox(height: 5),
                        pw.Text(
                          "********************************",
                          style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                            font: arabicfont2,
                          ),
                        ),
                        pw.SizedBox(height: 5),
                        // الإجمالي النهائي
                        pw.Text(
                          " صافي الفاتورة  :  ${DataOfHdr[0].docNetPrice.toString()}",
                          textDirection: pw.TextDirection.rtl,
                          style: pw.TextStyle(
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                            font: arabicfont2,
                          ),
                        ),
                        pw.SizedBox(height: 5),
                        pw.Text(
                          "********************************",
                          style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                            font: arabicfont2,
                          ),
                        ),
                        pw.SizedBox(height: 5),
                        pw.Text(
                          " اسم  العميل  :  ${DataOfHdr[0].dealerName}",
                          textDirection: pw.TextDirection.rtl,
                          style: pw.TextStyle(
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                            font: arabicfont2,
                          ),
                        ),
                        pw.SizedBox(height: 5),
                        pw.Text(
                          " رقم الموبايل  :  ${dealerdata[0].mobile}",
                          textDirection: pw.TextDirection.rtl,
                          style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                            font: arabicfont2,
                          ),
                        ),
                        pw.SizedBox(height: 5),
                        pw.Text(
                          " عنوان العميل  :  ${dealerdata[0].address}",
                          textDirection: pw.TextDirection.rtl,
                          style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                            font: arabicfont2,
                          ),
                        ),
                        pw.SizedBox(height: 10),
                      ],
                    ),
                  );
                },
              ),
            );

            // طباعة PDF
            await Printing.layoutPdf(
              onLayout: (PdfPageFormat format) async => pdf.save(),
            );
          },
          child: Text('Print Invoice'),
        ),
      ),
    );
  }
}
