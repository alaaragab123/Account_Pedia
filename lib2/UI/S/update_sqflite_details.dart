import 'package:flutter/material.dart';
import 'package:pediaPOS/UI/S/sqf_det.dart';
import 'package:pediaPOS/core/utils/network/sqlite.dart';
import 'package:sqflite/sqflite.dart'; // تأكد من أنك قمت بإضافة حزمة sqflite في pubspec.yaml
import '../../Data/Models/SQLiteModels/pos_tblsales_dtl_model.dart';

import 'package:flutter/material.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class EditSaleDetailScreen extends StatefulWidget {
  final int itemId;
  final double itemPriceController;
  final double quantityController;
  final double discvDtlController;
  final double discPDtlController;
  final String salesDtlNoteController;

  EditSaleDetailScreen({
    required this.itemId,
    required this.itemPriceController,
    required this.quantityController,
    required this.discvDtlController,
    required this.discPDtlController,
    required this.salesDtlNoteController,
  });

  @override
  _EditSaleDetailScreenState createState() => _EditSaleDetailScreenState();
}

class _EditSaleDetailScreenState extends State<EditSaleDetailScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _itemPriceController;
  late TextEditingController _quantityController;
  late TextEditingController _discvDtlController;
  late TextEditingController _discPDtlController;
  late TextEditingController _salesDtlNoteController;
  late double _totalPrice;

  @override
  void initState() {
    super.initState();

    // تهيئة المتحكمات بالقيم المرسلة
    _itemPriceController = TextEditingController(text: widget.itemPriceController.toString());
    _quantityController = TextEditingController(text: widget.quantityController.toString());
    _discvDtlController = TextEditingController(text: widget.discvDtlController.toString());
    _discPDtlController = TextEditingController(text: widget.discPDtlController.toString());
    _salesDtlNoteController = TextEditingController(text: widget.salesDtlNoteController);

    // حساب الإجمالي عند التهيئة
    _totalPrice = widget.itemPriceController * widget.quantityController;
  }

  // دالة التعديل
  Future<void> _updateProduct() async {
    if (_formKey.currentState!.validate()) {
      // حساب الإجمالي الجديد
      double itemPrice = double.tryParse(_itemPriceController.text) ?? 0.0;
      double quantity = double.tryParse(_quantityController.text) ?? 0.0;
      double discountValue = double.tryParse(_discvDtlController.text) ?? 0.0;
      double discountPercentage = double.tryParse(_discPDtlController.text) ?? 0.0;
      String notes = _salesDtlNoteController.text;

      double totalPrice = itemPrice * quantity;

      // تحديث البيانات في قاعدة البيانات
      await Provider.of<SQLiteDbProvi>(context, listen: false).updateProduct(
        widget.itemId,
        itemPrice,
        quantity,
        discountValue,
        discountPercentage,
        notes,
      );

      // إظهار رسالة نجاح
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم التعديل بنجاح')),
      );

      // الرجوع إلى الصفحة السابقة
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('تعديل تفاصيل المنتج'),

      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // السعر
                TextFormField(
                  controller: _itemPriceController,
                  decoration: InputDecoration(labelText: 'السعر'),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'الرجاء إدخال السعر';
                    }
                    return null;
                  },
                  onChanged: (value) {
                    setState(() {
                      double itemPrice = double.tryParse(value) ?? 0.0;
                      double quantity = double.tryParse(_quantityController.text) ?? 0.0;
                      _totalPrice = itemPrice * quantity;
                    });
                  },
                ),
                // الكمية
                TextFormField(
                  controller: _quantityController,
                  decoration: InputDecoration(labelText: 'الكمية'),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'الرجاء إدخال الكمية';
                    }
                    return null;
                  },
                  onChanged: (value) {
                    setState(() {
                      double itemPrice = double.tryParse(_itemPriceController.text) ?? 0.0;
                      double quantity = double.tryParse(value) ?? 0.0;
                      _totalPrice = itemPrice * quantity;
                    });
                  },
                ),
                // خصم القيمة
                TextFormField(
                  controller: _discvDtlController,
                  decoration: InputDecoration(labelText: 'خصم القيمة'),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'الرجاء إدخال خصم القيمة';
                    }
                    return null;
                  },
                ),
                // خصم النسبة
                TextFormField(
                  controller: _discPDtlController,
                  decoration: InputDecoration(labelText: 'خصم النسبة'),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'الرجاء إدخال خصم النسبة';
                    }
                    return null;
                  },
                ),
                // الملاحظات
                TextFormField(
                  controller: _salesDtlNoteController,
                  decoration: InputDecoration(labelText: 'ملاحظات'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'الرجاء إدخال الملاحظات';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 20),
                // عرض الإجمالي
                Text(
                  'الإجمالي: $_totalPrice',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 20),
                // زر التعديل
                ElevatedButton(
                  onPressed:  _updateProduct,
                  child: Text('تعديل'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
