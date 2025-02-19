import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pediaPOS/bluetooth_module/pdf_utils/pdf_creator.dart';
import 'package:pediaPOS/bluetooth_module/pdf_utils/pdf_to_img_conveter.dart';
import 'dart:io';

import 'blue_tooth_scanner.dart';

class RegisterWashingServices extends StatefulWidget {
  const RegisterWashingServices({super.key});
  static String id = 'Register Washing Services Page';
  @override
  State<RegisterWashingServices> createState() =>
      _RegisterWashingServicesState();
}

class _RegisterWashingServicesState extends State<RegisterWashingServices> {
  TextEditingController mobileNumberController = TextEditingController();
  TextEditingController firstLicenController = TextEditingController();
  TextEditingController secondLicenController = TextEditingController();
  TextEditingController thirdLicenController = TextEditingController();
  TextEditingController fourthLicenController = TextEditingController();
  TextEditingController extraWashingController = TextEditingController();
  // late Stream<List<WashService>> streamWashServices;

  var extraServicesMultiSelectField;
  String? selectedWashingService;
  String? selectedPaymentType;
  double extrawashservicecost = 0;
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          backgroundColor: Colors.amber,
          elevation: 0,
          title: const Text(
            'تسجيل غسيل سيارة',
            style: TextStyle(fontSize: 30.0, color: Color(0xFF431931)),
          ),
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(
                height: 10,
              ),
              const Text('رقم جوال العميل'),
              const SizedBox(
                height: 20,
              ),
              const SizedBox(
                height: 20.0,
              ),
              const Text('رقم لوحة السيارة'),
              const SizedBox(
                height: 20.0,
              ),
              const Text('نوع التكلفة'),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 30),
                width: 200,
                child: DropdownButton(
                  hint: const Center(child: Text('اختر نوع التكلفة')),
                  isExpanded: true,
                  items: ['مجانية', 'مدفوعه']
                      .map(
                        (e) => DropdownMenuItem(
                          child: Center(
                            child: Text(e),
                          ),
                          value: e,
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    setState(() {
                      selectedPaymentType = val as String?;
                      print(selectedPaymentType);
                    });
                  },
                  value: selectedPaymentType,
                ),
              ),
              const Text('نوع الغسيل'),
              const SizedBox(
                height: 20.0,
              ),
              const SizedBox(
                height: 20,
              ),
              Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: ElevatedButton(
                    child: Text("Print"),
                    onPressed: () async {
                      await PdfGenerator.init();
                      // File pdfFile = await PdfGenerator.createInvoicePdf1();
                      // File imgFile =
                      //     await PdfConverter.convertToImage(pdfFile.path ?? "");

                      if (BluetoothScreen3State.selectedDevice == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("'الرجاء اختيار الطابعه'")));
                        // clearAllInputs();
                        //   Navigator.pop(context, true);

                        // Navigator.of(context)
                        //     .pushReplacementNamed(
                        //     'Register Washing Services Page');
                        return;
                      } else {
                    //    await PrinterManager.printImg(imgFile.path).then();
                      }
                      return;

                      // // for ( ExtraService item in selectedExtraServices) {
                      // //   print(item.serviceName);
                      // // }
                      // // if (firstLicenController.text.isEmpty ||
                      // //     secondLicenController.text.isEmpty ||
                      // //     thirdLicenController.text.isEmpty ||
                      // //     fourthLicenController.text.isEmpty ||
                      // //     (selectedWashingService == null &&
                      // //         selectedExtraServices == null) ||
                      // //     selectedPaymentType == null) {
                      // //   snackBarMessage(context, 'برجاء ملئ جميع البيانات');
                      // //   return;
                      // // }
                      // // selectedExtraServices ?? [];
                      // // selectedWashingService ?? "";
                      // // String licenseNumber =
                      // //     '${firstLicenController.text}${secondLicenController.text}${thirdLicenController.text}${fourthLicenController.text}';
                      // // String clientPhoneNumber = mobileNumberController.text;
                      // // String? selectedWashingServiceName =
                      // //     selectedWashingService?.split('-').first;
                      // // String? selectedWashingServiceCarSize =
                      // // selectedWashingService?.split('-')[1];
                      // //
                      // // double totalWashServiceCost = 0;
                      // // double totalExtraServiceCost = 0;
                      // // double totalInvoiceCost = 0;
                      // //
                      // // totalWashServiceCost = calculateWashServiceCost();
                      // // totalExtraServiceCost = calculateExtraServicesCost();
                      // // totalInvoiceCost = calculateTotalCost(
                      // //     totalWashServiceCost, totalExtraServiceCost);
                      // //
                      // // Invoice invoice = Invoice(
                      // //     invoiceDate: DateTime(
                      // //         DateTime.now().year,
                      // //         DateTime.now().month,
                      // //         DateTime.now().day,
                      // //         DateTime.now().hour,
                      // //         DateTime.now().minute,
                      // //         0),
                      // //     licenseNumber: licenseNumber,
                      // //     clientPhoneNumber: clientPhoneNumber,
                      // //     paymentType: this.selectedPaymentType ?? "",
                      // //     totalWashingServicesCost: totalWashServiceCost,
                      // //     totalExtraServicesCost: totalExtraServiceCost,
                      // //     totalCost: totalInvoiceCost,
                      // //     washServiceWashType: selectedWashingServiceName ?? "",
                      // //     washServiceCarSize:
                      // //     selectedWashingServiceCarSize ?? "",
                      // //     extraServicesCost: [],
                      // //     extraServicesName: []);
                      // //
                      // // if (extraWashingController.text.isNotEmpty) {
                      // //   extrawashservicecost =
                      // //       double.parse(extraWashingController.text);
                      // //
                      // //   selectedExtraServices?.add(ExtraService(
                      // //       serviceName: "غسيل زيادة",
                      // //       cost: extrawashservicecost));
                      // //   //    invoice.totalExtraServicesCost= extrawashservicecost + invoice.totalExtraServicesCost;
                      // //
                      // //   //  invoice.totalCost= invoice.totalCost + invoice.totalExtraServicesCost;
                      // // }
                      // // final selectedExtraServicesLength =
                      // //     selectedExtraServices?.length ?? 0;
                      // //
                      // // for (int i = 0; i < selectedExtraServicesLength; i++) {
                      // //   invoice.extraServicesName
                      // //       .add(selectedExtraServices?[i].serviceName ?? "");
                      // //
                      // //   invoice.extraServicesCost.add(
                      // //       selectedExtraServices?[i].cost.toString() ?? "");
                      // //   print(i);
                      // // }
                      // //print(selectedExtraServices?.last.serviceName??"");
                      // //print(invoice.invoiceDate);
                      // //print(selectedWashingServiceCost??"");
                      // // await getInvoices();
                      // // showDialog(context: context,
                      // //     builder: (context) => Material(
                      // //       child: Column(
                      // //         children: [
                      // //           Text(invoices?.last.id.toString()??""),
                      // //           Text(invoices?.last.invoiceDate.toString()??""),
                      // //           Text(invoices?.last.clientPhoneNumber??""),
                      // //           Text(invoices?.last.licenseNumber??""),
                      // //           Text(invoices?.last.paymentType??""),
                      // //           Text(invoices?.last.washService.first.washType??""),
                      // //           Text(invoices?.last.washService.first.carSize??""),
                      // //           Text(invoices?.last.washService.first.cost.toString()??""),
                      // //           Expanded(
                      // //             child: ListView.builder(
                      // //                 itemBuilder: (context, index){
                      // //               return Text('${invoices?.last.extraServices[index].serviceName}${invoices?.last.extraServices[index].cost}');
                      // //             },
                      // //               shrinkWrap: true,
                      // //               itemCount: invoices?.last.extraServices.length??0,
                      // //             ),
                      // //           )
                      // //         ],
                      // //       ),
                      // //     ),
                      // // );
                      // // showMyDialog(
                      // //   context,
                      // //   'عدد الغسلات',
                      // //   'عدد غسلات العميل',
                      // // );
                      // invoice.totalCost =
                      //     invoice.totalCost + extrawashservicecost;
                      //
                      // invoice.totalExtraServicesCost =
                      //     invoice.totalExtraServicesCost + extrawashservicecost;
                      // print(invoice.totalCost);
                      // print(invoice.totalExtraServicesCost);
                      // print(invoice.totalWashingServicesCost);

                      // showDialog(
                      //   context: context,
                      //   builder: (context1) => Material(
                      //     child: Padding(
                      //       padding: const EdgeInsets.all(16.0),
                      //       child: Column(
                      //         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      //         children: [
                      //           Text(
                      //             objectBox.getCompanyInfo()?.companyName ?? "",
                      //             style: const TextStyle(
                      //                 fontSize: 30,
                      //                 color: Colors.brown,
                      //                 fontWeight: FontWeight.bold),
                      //           ),
                      //           const SizedBox(
                      //             height: 20,
                      //           ),
                      //           Row(
                      //             mainAxisAlignment: MainAxisAlignment.center,
                      //             children: [
                      //               Text(
                      //                 "${invoice.invoiceDate.year}-${invoice.invoiceDate.month}-${invoice.invoiceDate.day} | ${invoice.invoiceDate.hour}:${invoice.invoiceDate.minute}",
                      //                 style: const TextStyle(
                      //                     fontSize: 20, color: Colors.brown),
                      //               ),
                      //               const SizedBox(
                      //                 width: 10,
                      //               ),
                      //               const Text(" التاريخ"),
                      //             ],
                      //           ),
                      //           (invoice.clientPhoneNumber.isEmpty)
                      //               ? Container()
                      //               : SizedBox(
                      //             height: 20,
                      //           ),
                      //           (invoice.clientPhoneNumber.isEmpty)
                      //               ? Container()
                      //               : Row(
                      //             mainAxisAlignment:
                      //             MainAxisAlignment.center,
                      //             children: [
                      //               Text(
                      //                 invoice.clientPhoneNumber,
                      //                 style: const TextStyle(
                      //                     fontSize: 20,
                      //                     color: Colors.brown),
                      //               ),
                      //               const SizedBox(
                      //                 width: 10,
                      //               ),
                      //               const Text('رقم جوال العميل')
                      //             ],
                      //           ),
                      //           const SizedBox(
                      //             height: 20,
                      //           ),
                      //           Row(
                      //             mainAxisAlignment: MainAxisAlignment.center,
                      //             children: [
                      //               Text(
                      //                 invoice.licenseNumber,
                      //                 style: const TextStyle(
                      //                     fontSize: 20, color: Colors.brown),
                      //               ),
                      //               const SizedBox(
                      //                 width: 10,
                      //               ),
                      //               const Text('رقم السيارة')
                      //             ],
                      //           ),
                      //           const SizedBox(
                      //             height: 20,
                      //           ),
                      //           Row(
                      //             mainAxisAlignment: MainAxisAlignment.center,
                      //             children: [
                      //               Text(
                      //                 invoice.paymentType,
                      //                 style: const TextStyle(
                      //                     fontSize: 20, color: Colors.brown),
                      //               ),
                      //               const SizedBox(
                      //                 width: 10,
                      //               ),
                      //               const Text('نوع عملية الدفع'),
                      //             ],
                      //           ),
                      //           (invoice.washServiceWashType.isEmpty)
                      //               ? Container()
                      //               : SizedBox(
                      //             height: 20,
                      //           ),
                      //           (invoice.washServiceWashType.isEmpty)
                      //               ? Container()
                      //               : Row(
                      //             mainAxisAlignment:
                      //             MainAxisAlignment.center,
                      //             children: [
                      //               Text(
                      //                 invoice.washServiceWashType,
                      //                 style: const TextStyle(
                      //                     fontSize: 20,
                      //                     color: Colors.brown),
                      //               ),
                      //               const SizedBox(
                      //                 width: 10,
                      //               ),
                      //               const Text('نوع الغسيل')
                      //             ],
                      //           ),
                      //           (invoice.washServiceWashType.isEmpty)
                      //               ? Container()
                      //               : SizedBox(
                      //             height: 20,
                      //           ),
                      //           (invoice.washServiceWashType.isEmpty)
                      //               ? Container()
                      //               : Row(
                      //             mainAxisAlignment:
                      //             MainAxisAlignment.center,
                      //             children: [
                      //               Text(
                      //                 invoice.washServiceCarSize,
                      //                 style: const TextStyle(
                      //                     fontSize: 20,
                      //                     color: Colors.brown),
                      //               ),
                      //               const SizedBox(
                      //                 width: 10,
                      //               ),
                      //               const Text('حجم السيارة')
                      //             ],
                      //           ),
                      //           const SizedBox(
                      //             height: 20,
                      //           ),
                      //           Row(
                      //             mainAxisAlignment: MainAxisAlignment.center,
                      //             children: [
                      //               Text(
                      //                 invoice.totalWashingServicesCost
                      //                     .toString(),
                      //                 style: const TextStyle(
                      //                     fontSize: 20, color: Colors.brown),
                      //               ),
                      //               const SizedBox(
                      //                 width: 10,
                      //               ),
                      //               const Text("تكلفة الغسيل فقط")
                      //             ],
                      //           ),
                      //           (invoice.extraServicesName.length == 0)
                      //               ? Container()
                      //               : SizedBox(
                      //             height: 20,
                      //           ),
                      //           (invoice.extraServicesName.length == 0)
                      //               ? Container()
                      //               : Expanded(
                      //             child: Container(
                      //               decoration: BoxDecoration(
                      //                   border: Border.all(
                      //                       color: Colors.grey)),
                      //               child: Scrollbar(
                      //                 //isAlwaysShown: true,
                      //                 child: ListView.builder(
                      //                   itemBuilder: (context, index) {
                      //                     return Padding(
                      //                       padding: const EdgeInsets
                      //                           .symmetric(
                      //                           horizontal: 20.0),
                      //                       child: Column(
                      //                         children: [
                      //                           Row(
                      //                             mainAxisAlignment:
                      //                             MainAxisAlignment
                      //                                 .end,
                      //                             children: [
                      //                               Text(
                      //                                 '${invoice.extraServicesName[index]}',
                      //                                 style:
                      //                                 const TextStyle(
                      //                                     fontSize:
                      //                                     20,
                      //                                     color: Colors
                      //                                         .brown),
                      //                               ),
                      //                               const SizedBox(
                      //                                 width: 10,
                      //                               ),
                      //                               const Text(
                      //                                   ' الخدمة الاضافية')
                      //                             ],
                      //                           ),
                      //                           Row(
                      //                             mainAxisAlignment:
                      //                             MainAxisAlignment
                      //                                 .end,
                      //                             children: [
                      //                               Text(
                      //                                 invoice.extraServicesCost[
                      //                                 index],
                      //                                 style:
                      //                                 const TextStyle(
                      //                                     fontSize:
                      //                                     20,
                      //                                     color: Colors
                      //                                         .brown),
                      //                               ),
                      //                               const SizedBox(
                      //                                 width: 10,
                      //                               ),
                      //                               const Text(
                      //                                   'تكلفة الخدمة الاضافية')
                      //                             ],
                      //                           ),
                      //                           const Divider(
                      //                             thickness: 3,
                      //                           )
                      //                         ],
                      //                       ),
                      //                     );
                      //                   },
                      //                   shrinkWrap: true,
                      //                   itemCount: invoice
                      //                       .extraServicesName.length,
                      //                 ),
                      //               ),
                      //             ),
                      //           ),
                      //           const SizedBox(
                      //             height: 10,
                      //           ),
                      //           Text(
                      //             "اجمالي تكلفة الخدمات الاضافية ${invoice.totalExtraServicesCost}",
                      //             style: const TextStyle(
                      //                 fontSize: 20, color: Colors.brown),
                      //           ),
                      //           Text(
                      //             "اجمالي التكلفة ${invoice.totalCost}",
                      //             style: const TextStyle(
                      //                 fontSize: 20, color: Colors.brown),
                      //           ),
                      //           // CustomButton(
                      //           //   inputText: 'تأكيد',
                      //           //   onPressed: () async {
                      //           //
                      //           //     await PdfGenerator.init();
                      //           //     File pdfFile =
                      //           //     await PdfGenerator.createInvoicePdf1();
                      //           //     File imgFile =
                      //           //     await PdfConverter.convertToImage(
                      //           //         pdfFile.path ?? "");
                      //           //     //await OpenFile.open(imgFile.path);
                      //           //
                      //           //     if (BluetoothScreen3State.selectedDevice ==
                      //           //         null) {
                      //           //       snackBarMessage(
                      //           //           context, 'الرجاء اختيار الطابعه');
                      //           //       // clearAllInputs();
                      //           //       Navigator.pop(context, true);
                      //           //
                      //           //       Navigator.of(context)
                      //           //           .pushReplacementNamed(
                      //           //           'Register Washing Services Page');
                      //           //       return;
                      //           //     } else {
                      //           //       await PrinterManager.printImg(
                      //           //           imgFile.path)
                      //           //           .then(Navigator.pop(context, true));
                      //           //     }
                      //           //   },
                      //           // ),
                      //           // const SizedBox(
                      //           //   height: 10,
                      //           // ),
                      //           // CustomButton(
                      //           //   inputText: 'الغاء',
                      //           //   onPressed: () {
                      //           //     Navigator.pop(context, true);
                      //           //   },
                      //           // )
                      //         ],
                      //       ),
                      //     ),
                      //   ),
                      // );
                    },
                  ))
            ],
          ),
        ),
      ),
    );
  }

  double calculateWashServiceCost() {
    if (selectedWashingService == null || (selectedPaymentType == 'مجانية')) {
      return 0;
    }
    double cost = double.parse(selectedWashingService!.split('-').last);
    return cost;
  }

  double calculateTotalCost(
      double totalWashingCost, double totalExtraWashingServicesCost) {
    return totalWashingCost + totalExtraWashingServicesCost;
  }

// Future<void> createInvoicePDF(Invoice invoice) async {
//   final doc = pw.Document();
//
//   doc.addPage(
//       pw.Page(
//           pageFormat: PdfPageFormat.a4,
//           build: (pw.Context context){
//             return pw.Center(
//               child: pw.
//                 Column(
//                   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                   children: [
//                     Text(
//                       'مغسلة الهويـــــدي',
//                       style: TextStyle(
//                           fontSize: 30,
//                           color: Colors.brown,
//                           fontWeight: FontWeight.bold),
//                     ),
//                     const SizedBox(
//                       height: 20,
//                     ),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Text(
//                           "${invoice.invoiceDate.year}-${invoice.invoiceDate.month}-${invoice.invoiceDate.day}",
//                           style: const TextStyle(
//                               fontSize: 20, color: Colors.brown),
//                         ),
//                         const SizedBox(
//                           width: 10,
//                         ),
//                         Text(" التاريخ"),
//                       ],
//                     ),
//                     SizedBox(
//                       height: 20,
//                     ),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Text(
//                           invoice.clientPhoneNumber,
//                           style: TextStyle(
//                               fontSize: 20, color: Colors.brown),
//                         ),
//                         SizedBox(
//                           width: 10,
//                         ),
//                         Text('رقم جوال العميل')
//                       ],
//                     ),
//                     SizedBox(
//                       height: 20,
//                     ),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Text(
//                           invoice.licenseNumber,
//                           style: TextStyle(
//                               fontSize: 20, color: Colors.brown),
//                         ),
//                         SizedBox(
//                           width: 10,
//                         ),
//                         Text('رقم السيارة')
//                       ],
//                     ),
//                     SizedBox(
//                       height: 20,
//                     ),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Text(
//                           invoice.paymentType,
//                           style: TextStyle(
//                               fontSize: 20, color: Colors.brown),
//                         ),
//                         SizedBox(
//                           width: 10,
//                         ),
//                         Text('نوع عملية الدفع'),
//                       ],
//                     ),
//                     SizedBox(
//                       height: 20,
//                     ),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Text(
//                           invoice.washServiceWashType,
//                           style: TextStyle(
//                               fontSize: 20, color: Colors.brown),
//                         ),
//                         SizedBox(
//                           width: 10,
//                         ),
//                         Text('نوع الغسيل')
//                       ],
//                     ),
//                     SizedBox(
//                       height: 20,
//                     ),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Text(
//                           invoice.washServiceCarSize,
//                           style: TextStyle(
//                               fontSize: 20, color: Colors.brown),
//                         ),
//                         SizedBox(
//                           width: 10,
//                         ),
//                         Text('حجم السيارة')
//                       ],
//                     ),
//                     SizedBox(
//                       height: 20,
//                     ),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Text(
//                           invoice.totalWashingServicesCost.toString(),
//                           style: TextStyle(
//                               fontSize: 20, color: Colors.brown),
//                         ),
//                         SizedBox(
//                           width: 10,
//                         ),
//                         Text("تكلفة الغسيل فقط")
//                       ],
//                     ),
//                     SizedBox(
//                       height: 20,
//                     ),
//                     Expanded(
//                       child: ListView.builder(
//                         itemBuilder: (context, index) {
//                           return Column(
//                             children: [
//                               Row(
//                                 mainAxisAlignment:
//                                 MainAxisAlignment.center,
//                                 children: [
//                                   Text(
//                                     '${invoice.extraServicesName[index]}',
//                                     style: TextStyle(
//                                         fontSize: 20,
//                                         color: Colors.brown),
//                                   ),
//                                   SizedBox(
//                                     width: 10,
//                                   ),
//                                   Text(' الخدمة الاضافية')
//                                 ],
//                               ),
//                               SizedBox(
//                                 height: 20,
//                               ),
//                               Row(
//                                 mainAxisAlignment:
//                                 MainAxisAlignment.center,
//                                 children: [
//                                   Text(
//                                     '${invoice.extraServicesCost[index]}',
//                                     style: TextStyle(
//                                         fontSize: 20,
//                                         color: Colors.brown),
//                                   ),
//                                   SizedBox(
//                                     width: 10,
//                                   ),
//                                   Text('تكلفة الخدمة الاضافية')
//                                 ],
//                               ),
//                             ],
//                           );
//                         },
//                         shrinkWrap: true,
//                         itemCount: invoice.extraServicesName.length,
//                       ),
//                     ),
//                   ],
//                 ),
//
//             );
//           }
//       )
//   );
//   await Printing.layoutPdf(onLayout:(PdfPageFormat format) async => doc.save());
// }
}
