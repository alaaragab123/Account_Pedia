import 'package:flutter/material.dart';

import '../../core/utils/network/cache_helper.dart';
import 'package:http/http.dart' as http;
class EditInvoiceScreen extends StatefulWidget {
  final String serialId;
  final String dealerName;
  final double docNetPrice;
  final double discount;

  EditInvoiceScreen({
    required this.serialId,
    required this.dealerName,
    required this.docNetPrice,
    required this.discount,
  });

  @override
  _EditInvoiceScreenState createState() => _EditInvoiceScreenState();
}

class _EditInvoiceScreenState extends State<EditInvoiceScreen> {
  TextEditingController _dealerNameController = TextEditingController();
  TextEditingController _docNetPriceController = TextEditingController();
  TextEditingController _discountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _dealerNameController.text = widget.dealerName;
    _docNetPriceController.text = widget.docNetPrice.toString();
    _discountController.text = widget.discount.toString();
  }

  // دالة لحفظ التعديل
  Future<void> saveChanges() async {
    String? conn = CacheHelper.getData(key: "Conn_str");
    if (conn == null) {
      throw Exception("Connection string not found!");
    }

    String url = "http://207.180.213.98:80/api/Select?proName=Api_Sales_update&Params=[{ "
        "\"SerialUser\" : \"${widget.serialId}\", "
        "\"DealerName\" : \"${_dealerNameController.text}\", "
        "\"DocNetPrice\" : \"${_docNetPriceController.text}\", "
        "\"DiscV\" : \"${_discountController.text}\" "
        "}]&Constr=$conn";

    try {
      var response = await http.put(Uri.parse(url)); // PUT request to update
      if (response.statusCode == 200) {
        print("تم التعديل بنجاح");
        Navigator.pop(context, true); // العودة مع إشارة نجاح التعديل
      } else {
        print("فشل التعديل: ${response.statusCode}");
      }
    } catch (e) {
      print("حدث خطأ أثناء التعديل: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("تعديل الفاتورة"),
        backgroundColor: Color(0xff415769),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _dealerNameController,
              decoration: InputDecoration(labelText: 'اسم العميل'),
            ),
            TextField(
              controller: _docNetPriceController,
              decoration: InputDecoration(labelText: 'السعر'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _discountController,
              decoration: InputDecoration(labelText: 'الخصم'),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: saveChanges,
              child: Text("حفظ التعديل"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xff009579), // يمكنك تغيير اللون حسب الحاجة
              ),
            ),
          ],
        ),
      ),
    );
  }
}
