import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

class PrinterManager {
  static Future<void> printPdf(String pdfPath) async {
    try {
      // Load the PDF file from the specified path
      final pdfFile = File(pdfPath);
      final pdfBytes = await pdfFile.readAsBytes();

      // Use the `Printing` package to print the PDF directly
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdfBytes,
      );

      print('PDF printed successfully');
    } catch (e) {
      print('Error while printing PDF: $e');
    }
  }
}

abstract class OrderServiceInterface {
  Future<void> setBluetoothAddress(String? address);

  String? getBluetoothAddress();
}
