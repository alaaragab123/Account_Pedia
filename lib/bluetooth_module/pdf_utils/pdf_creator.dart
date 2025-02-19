import 'dart:io';

import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tblsales_dtl_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tblsales_model.dart';
import 'package:pediaPOS/Globals/globalVariables.dart';
import 'package:pediaPOS/core/utils/network/cache_helper.dart';

class PdfGenerator {
  static late Font arFont;
  static double FontSize = 16.0;
  static init() async {
    arFont = Font.ttf((await rootBundle.load("assets/fonts/Tajawal-Bold.ttf")));
  }

  static Future<File> createInvoicePdf(var invoice) async {
    String path = (await getApplicationDocumentsDirectory()).path;
    File file = File("${path}MY_PDF.pdf");

    Document pdf = Document();
    pdf.addPage(_createInvoicePage(invoice));

    Uint8List bytes = await pdf.save();
    await file.writeAsBytes(bytes);
    return file;
  }

  static Page _createInvoicePage(var invoice) {
    return Page(
        textDirection: TextDirection.rtl,
        theme: ThemeData.withFont(
          base: arFont,
        ),
        pageFormat: PdfPageFormat.roll80,
        build: (context) {
          return Padding(
              padding: const EdgeInsets.only(right: 30, left: 10),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: 5),
                    Text(" مــغــاســل الـهـويـدي",
                        style: const TextStyle(
                          fontSize: 20,
                        )),
                    SizedBox(height: 5),

                    SizedBox(height: 5),
                    Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        border: Border.all(color: PdfColors.black),
                        borderRadius:
                            const BorderRadius.all(Radius.circular(10)),
                      ),
                      child: Text(
                        '${invoice.invoiceDate.year}-${invoice.invoiceDate.month}-${invoice.invoiceDate.day} ${invoice.invoiceDate.hour}:${invoice.invoiceDate.minute}',
                      ),
                    ),
                    SizedBox(height: 5),
                    Row(children: [
                      Expanded(
                          child: Container(
                        alignment: Alignment.center,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          border: Border.all(color: PdfColors.black),
                          borderRadius:
                              const BorderRadius.all(Radius.circular(10)),
                        ),
                        child: Text(invoice.id.toString()),
                      )),
                      Expanded(
                          child: Text(
                        'فاتورة رقم',
                      )),
                    ]),

                    SizedBox(height: 5),

                    // Row(children: [
                    //   Expanded(
                    //       child: Container(
                    //           alignment: Alignment.center,
                    //           padding: const EdgeInsets.all(10),
                    //           decoration: BoxDecoration(
                    //             border: Border.all(color: PdfColors.black),
                    //             borderRadius:
                    //             const BorderRadius.all(Radius.circular(10)),
                    //           ),
                    //           child: Text(invoice.licenseNumber,))),
                    //   Expanded(child: Text('رقم سيارة',)),
                    // ]),
                    // (invoice.washServiceWashType.isEmpty)?Container():SizedBox(height: 5),
                    //
                    // (invoice.washServiceWashType.isEmpty)?Container(): Row(children: [
                    //   Expanded(
                    //       child: Container(
                    //           alignment: Alignment.center,
                    //           padding: const EdgeInsets.all(10),
                    //           decoration: BoxDecoration(
                    //             border: Border.all(color: PdfColors.black),
                    //             borderRadius:
                    //             const BorderRadius.all(Radius.circular(10)),
                    //           ),
                    //           child: Text(invoice.washServiceWashType,))),
                    //   Expanded(child: Text('نوع الغاسيل',)),
                    // ]),
                    // (invoice.washServiceWashType.isEmpty)?Container():  SizedBox(height: 5),
                    //
                    // (invoice.washServiceWashType.isEmpty)?Container():  Row(children: [
                    //   Expanded(
                    //       child: Container(
                    //           alignment: Alignment.center,
                    //           padding: const EdgeInsets.all(10),
                    //           decoration: BoxDecoration(
                    //             border: Border.all(color: PdfColors.black),
                    //             borderRadius:
                    //             const BorderRadius.all(Radius.circular(10)),
                    //           ),
                    //           child: Text(invoice.washServiceCarSize,))),
                    //   Expanded(child: Text('حجم السيارة',)),
                    // ]),
                    // SizedBox(height: 5),
                    //
                    // Row(children: [
                    //   Expanded(
                    //       child: Container(
                    //           alignment: Alignment.center,
                    //           padding: const EdgeInsets.all(10),
                    //           decoration: BoxDecoration(
                    //             border: Border.all(color: PdfColors.black),
                    //             borderRadius:
                    //             const BorderRadius.all(Radius.circular(10)),
                    //           ),
                    //           child: Text(invoice.totalWashingServicesCost.toString(),))),
                    //   Expanded(child: Center(child: Text('تكلفة الفسيل فقط',))),
                    // ]),
                    // (invoice.extraServicesName.isEmpty)?Container():SizedBox(height: 5),
                    //
                    // (invoice.extraServicesName.isEmpty)?Container():Container(
                    //   alignment: Alignment.center,
                    //   padding: const EdgeInsets.all(10),
                    //   decoration: BoxDecoration(
                    //     border: Border.all(color: PdfColors.black),
                    //     borderRadius: const BorderRadius.all(Radius.circular(10)),
                    //   ),
                    //   child: Column(
                    //       crossAxisAlignment: CrossAxisAlignment.center,
                    //       children: [
                    //         Row(children: [
                    //           Expanded(child: Center(child: Text('تكلفة الخدمة',))),
                    //
                    //           Expanded(child: Center(child: Text('الخدمة اضافية',))),
                    //
                    //         ]),
                    //         SizedBox(height: 15),
                    //         ListView.builder(
                    //             itemBuilder: (context, index) {
                    //               var extraServiceName = invoice.extraServicesName[index];
                    //               var extraServiceCost = invoice.extraServicesCost[index];
                    //               return Column(children: [
                    //                 Row(children: [
                    //
                    //                   Expanded(
                    //                       child: Center(
                    //                         child: Text(extraServiceCost,),
                    //                       )),
                    //                   Expanded(
                    //                       child: Center(
                    //                           child: Text(extraServiceName,))),
                    //                 ]),
                    //
                    //               ]);
                    //             },
                    //             itemCount: invoice.extraServicesName.length),
                    //
                    //       ]
                    //   ),
                    // ),
                    // SizedBox(height: 5),
                    // Row(children: [
                    //   Expanded(
                    //       child: Container(
                    //           alignment: Alignment.center,
                    //           padding: const EdgeInsets.all(10),
                    //           decoration: BoxDecoration(
                    //             border: Border.all(color: PdfColors.black),
                    //             borderRadius:
                    //             const BorderRadius.all(Radius.circular(10)),
                    //           ),
                    //           child: Text(invoice.totalExtraServicesCost.toString(),))),
                    //   Expanded(child: Text('تكلفة الخدمات الاضافية',)),
                    // ]),
                    // SizedBox(height: 5),
                    // Row(children: [
                    //   Expanded(
                    //       child: Container(
                    //           alignment: Alignment.center,
                    //           padding: const EdgeInsets.all(10),
                    //           decoration: BoxDecoration(
                    //             border: Border.all(color: PdfColors.black),
                    //             borderRadius:
                    //             const BorderRadius.all(Radius.circular(10)),
                    //           ),
                    //           child: Text(invoice.totalCost.toString(),))
                    //   ),
                    //   Expanded(child: Text('اجمالي تكلفة',)),
                    // ]),
                    // SizedBox(height: 5),
                    // objectBox.getCompanyInfo()?.companyNotes == null?Container(): Container(
                    //     alignment: Alignment.center,
                    //     padding: const EdgeInsets.all(10),
                    //     decoration: BoxDecoration(
                    //       border: Border.all(color: PdfColors.black),
                    //       borderRadius:
                    //       const BorderRadius.all(Radius.circular(10)),
                    //     ),
                    //     child: Text(objectBox.getCompanyInfo()?.companyNotes??"",)),
                    // SizedBox(height: 5),
                    //
                    // Text(objectBox.getCompanyInfo()?.companyPhoneNumber??"",)
                  ]));
        });
  }

  static Future<File> createInvoicePdf1(
      {required List<PosTblSalesDtlModel>? DataOfDtl,
      required List<PosTblSalesModel>? DataOfHdr}) async {
    String path = (await getApplicationDocumentsDirectory()).path;
    File file = File(path + "MY_PDF.pdf");

    Document pdf = Document();
    pdf.addPage(_createInvoicePage1(
      DataOfDtl: DataOfDtl,
      DataOfHdr: DataOfHdr,
    ));

    Uint8List bytes = await pdf.save();
    await file.writeAsBytes(bytes);
    return file;
  }

  static Page _createInvoicePage1(
      {required List<PosTblSalesDtlModel>? DataOfDtl,
      required List<PosTblSalesModel>? DataOfHdr}) {
    return Page(
        textDirection: TextDirection.rtl,
        theme: ThemeData.withFont(
          base: arFont,
        ),
        pageFormat: PdfPageFormat.roll80,
        build: (context) {
          return Padding(
              padding: EdgeInsets.only(right: 30, left: 10),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: 5),
                    Text("${CacheHelper.getData(key: "Company_Name")}",
                        style: TextStyle(
                          fontSize: 20,
                        )),
              Divider(
                  //  color: Colors.black,
                  thickness: 1),
                    SizedBox(height: 5),
                    Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    flex: 1,
                    child: Text(
                      " رقم الفاتورة:  ${DataOfHdr?[0].serialIdSqlite}",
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
                      " نوع الفاتورة:  ${DataOfHdr?[0].payKind == 1 ? "نقدي" : DataOfHdr?[0].payKind == 2 ? "أجل" : "بطاقة"}",
                      textDirection: TextDirection.rtl,
                      style:
                          TextStyle(fontSize: 8, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
                    SizedBox(height: 5),
                    Row(children: [
                      Expanded(
                          child: Container(
                        alignment: Alignment.center,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          border: Border.all(color: PdfColors.black),
                          borderRadius:
                              const BorderRadius.all(Radius.circular(10)),
                        ),
                        child: Text("فاتورة رقم"),
                      )),
                      Expanded(
                          child: Text(
                        'فاتورة رقم',
                      )),
                    ]),

                    SizedBox(height: 5),

                    ...List.generate(
                        50,
                        (index) => Text(
                              'فاتورة رقم $index',
                            ))
                    
                  ]));
        });
  }

  // static Future<File> createServicesReportPdf(List<ServiceReport> services,
  //     DateTime startDate, DateTime endDate) async {
  //   String path = (await getApplicationDocumentsDirectory()).path;
  //   File file = File(path + "MY_PDF.pdf");
  //
  //   Document pdf = Document();
  //   pdf.addPage(_createServicesReportPage(services, startDate, endDate));
  //
  //   Uint8List bytes = await pdf.save();
  //   await file.writeAsBytes(bytes);
  //   return file;
  // }

  // static Page _createServicesReportPage(
  //     List<ServiceReport> services, DateTime startDate, DateTime endDate) {
  //   int numberOfInvoicesInTimeFrame =
  //       objectBox.countNumberOfInvoicesInTimeFrame(startDate, endDate);
  //   double salesInTimeFrame =
  //       objectBox.getTotalSalesInTimeFrame(startDate, endDate);
  //
  //   return Page(
  //       textDirection: TextDirection.rtl,
  //       theme: ThemeData.withFont(
  //         base: arFont,
  //       ),
  //       pageFormat: PdfPageFormat.roll80,
  //       build: (context) {
  //         return Padding(
  //             padding: EdgeInsets.all(32),
  //             child: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.center,
  //                 children: [
  //                   Row(children: [
  //                     Expanded(
  //                         child: Center(
  //                       child: Text(
  //                         'الي',
  //                       ),
  //                     )),
  //                     Expanded(
  //                         child: Center(
  //                       child: Text(
  //                         'من',
  //                       ),
  //                     )),
  //                   ]),
  //                   SizedBox(height: 5),
  //                   Container(
  //                       alignment: Alignment.center,
  //                       padding: const EdgeInsets.all(10),
  //                       decoration: BoxDecoration(
  //                         border: Border.all(color: PdfColors.black),
  //                         borderRadius:
  //                             const BorderRadius.all(Radius.circular(10)),
  //                       ),
  //                       child: Row(children: [
  //                         Expanded(
  //                             child: Center(
  //                                 child: Column(children: [
  //                           Text(
  //                             '${endDate.year}-${endDate.month}-${endDate.day}',
  //                           ),
  //                           Text(
  //                             '${endDate.hour}:${endDate.minute}',
  //                           ),
  //                         ]))),
  //                         Expanded(
  //                             child: Center(
  //                                 child: Column(children: [
  //                           Text(
  //                             '${startDate.year}-${startDate.month}-${startDate.day}',
  //                           ),
  //                           Text(
  //                             '${startDate.hour}:${startDate.minute}',
  //                           ),
  //                         ])))
  //                       ])),
  //                   SizedBox(height: 5),
  //                   Row(children: [
  //                     Expanded(
  //                         child: Container(
  //                             alignment: Alignment.center,
  //                             padding: const EdgeInsets.all(10),
  //                             decoration: BoxDecoration(
  //                               border: Border.all(color: PdfColors.black),
  //                               borderRadius:
  //                                   const BorderRadius.all(Radius.circular(10)),
  //                             ),
  //                             child: Text(
  //                               numberOfInvoicesInTimeFrame.toString(),
  //                             ))),
  //                     Expanded(
  //                         child: Center(
  //                             child: Text(
  //                       'عدد الفواتير',
  //                     ))),
  //                   ]),
  //                   SizedBox(height: 5),
  //                   Row(children: [
  //                     Expanded(
  //                         child: Container(
  //                             alignment: Alignment.center,
  //                             padding: const EdgeInsets.all(10),
  //                             decoration: BoxDecoration(
  //                               border: Border.all(color: PdfColors.black),
  //                               borderRadius:
  //                                   const BorderRadius.all(Radius.circular(10)),
  //                             ),
  //                             child: Text(
  //                               salesInTimeFrame.toString(),
  //                             ))),
  //                     Expanded(
  //                         child: Center(
  //                             child: Text(
  //                       'المبيعات',
  //                     ))),
  //                   ]),
  //                   SizedBox(height: 5),
  //                   Container(
  //                     alignment: Alignment.center,
  //                     padding: const EdgeInsets.all(10),
  //                     decoration: BoxDecoration(
  //                       border: Border.all(color: PdfColors.black),
  //                       borderRadius:
  //                           const BorderRadius.all(Radius.circular(10)),
  //                     ),
  //                     child: Column(
  //                         crossAxisAlignment: CrossAxisAlignment.center,
  //                         children: [
  //                           Row(children: [
  //                             Expanded(
  //                                 child: Center(
  //                                     child: Text(
  //                               'المبيعات',
  //                             ))),
  //                             Expanded(
  //                                 child: Center(
  //                                     child: Text(
  //                               'العدد',
  //                             ))),
  //                             Expanded(
  //                                 child: Center(
  //                                     child: Text(
  //                               'الخدمة',
  //                             ))),
  //                           ]),
  //                           SizedBox(height: 5),
  //                           ListView.builder(
  //                               itemBuilder: (context, index) {
  //                                 ServiceReport serviceReport = services[index];
  //                                 return Column(children: [
  //                                   Row(children: [
  //                                     Expanded(
  //                                         child: Center(
  //                                             child: Text(
  //                                       serviceReport.serviceSales.toString(),
  //                                     ))),
  //                                     Expanded(
  //                                         child: Center(
  //                                       child: Text(
  //                                         serviceReport.countOfServicesMade
  //                                             .toString(),
  //                                       ),
  //                                     )),
  //                                     Expanded(
  //                                         child: Center(
  //                                       child: Text(
  //                                         serviceReport.serviceName,
  //                                       ),
  //                                     )),
  //                                   ]),
  //                                   Divider(
  //                                     thickness: 1,
  //                                   ),
  //                                 ]);
  //                               },
  //                               itemCount: services.length)
  //                         ]),
  //                   )
  //                 ]));
  //       });
  //}
// static Future<File?> createImg(String path) async {
//   return await PdfConverter.convertToImage(path);
// }
}
