// ignore_for_file: camel_case_types, unused_import

import 'dart:convert'; // For base64 encoding
import 'dart:typed_data'; // For List<int>

  class qrCodeModel {
  String seller;
  String vatNo;
  String dateTime;
  String total;
  String tax;

  qrCodeModel(this.seller, this.vatNo, this.dateTime, this.total, this.tax);

  static String toBase64(String seller , String vatNo , String dateTime , String total , String tax) {
    List<int> tlvBytes = [];

    tlvBytes.addAll(getBytes(1, seller));
    tlvBytes.addAll(getBytes(2, vatNo));
    tlvBytes.addAll(getBytes(3, dateTime));
    tlvBytes.addAll(getBytes(4, total));
    tlvBytes.addAll(getBytes(5, tax));

    // Convert the byte list to Base64
    return base64.encode(tlvBytes);
  }

  // Helper function to get bytes from tag and content (similar to C#'s getBytes)
 static List<int> getBytes(int tag, String content) {
    List<int> tagBytes = [tag]; // Convert tag to a single byte
    List<int> contentBytes = utf8.encode(content); // Encode content to UTF-8 bytes
    return [...tagBytes, ...contentBytes]; // Combine tag and content bytes
  }
}
