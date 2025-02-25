import 'package:flutter/material.dart';
import 'package:pediaPOS/UI/S/sqf_det.dart';
import 'package:pediaPOS/core/utils/network/sqlite.dart';
import 'package:sqflite/sqflite.dart'; // تأكد من أنك قمت بإضافة حزمة sqflite في pubspec.yaml
import '../../Data/Models/SQLiteModels/pos_tblsales_dtl_model.dart';

import 'package:flutter/material.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class EditSaleDetailScreenHeader extends StatefulWidget {

 var serialId;
 var itemNameController;
 var itemPriceController;
 var quantityController;

  EditSaleDetailScreenHeader({
  required this.serialId,required this.itemNameController,required this.itemPriceController,required this.quantityController
  });

  @override
  _EditSaleDetailScreenState createState() => _EditSaleDetailScreenState();
}

class _EditSaleDetailScreenState extends State<EditSaleDetailScreenHeader> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _itemNameController;
  late TextEditingController _itemPriceController;
  late TextEditingController _quantityController;
  late double _totalPrice;

  @override
  void initState() {
    super.initState();
    _itemNameController = TextEditingController(text: widget.itemNameController.toString());
    _itemPriceController = TextEditingController(text: widget.itemPriceController.toString());
    _quantityController = TextEditingController(text: widget.quantityController.toString());

    // حساب الإجمالي بناءً على السعر والكمية
    _totalPrice = (double.tryParse(widget.itemPriceController.toString()) ?? 0.0) *
        (double.tryParse(widget.quantityController.toString()) ?? 0.0);
  }

  // دالة التعديل
  Future<void> _updateProduct() async {
    if (_formKey.currentState!.validate()) {
      // حساب الإجمالي الجديد بعد التعديل
      double totalPrice = (double.tryParse(_itemPriceController.text) ?? 0.0) *
          (double.tryParse(_quantityController.text) ?? 0.0);

      // التعديل باستخدام provider
      await Provider.of<SQLiteDbProvi>(context, listen: false).updateInvoice(
        widget.serialId,
        _itemNameController.text,  // اسم الصنف الجديد
        double.tryParse(_itemPriceController.text) ?? 0.0,  // السعر الجديد
        double.tryParse(_quantityController.text) ?? 0.0,  // الكمية الجديدة
      );

      // إظهار رسالة نجاح
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم التعديل بنجاح')),
      );

      // العودة إلى الصفحة السابقة مع قيمة تشير إلى التعديل الناجح
      Navigator.pop(context, true); // القيمة true تشير إلى أنه تم التعديل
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // اسم الصنف
              TextFormField(
                controller: _itemNameController,
                decoration: InputDecoration(labelText: 'اسم الصنف'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'الرجاء إدخال اسم الصنف';
                  }
                  return null;
                },
              ),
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
                    // تأكد من تحويل القيم إلى double قبل إجراء العمليات الحسابية
                    double itemPrice = double.tryParse(value) ?? 0.0;
                    double quantity = double.tryParse(_quantityController.text) ?? 0.0;

                    // تحديث الإجمالي بعد التعديل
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
                    // تأكد من تحويل القيم إلى double قبل إجراء العمليات الحسابية
                    double itemPrice = double.tryParse(_itemPriceController.text) ?? 0.0;
                    double quantity = double.tryParse(value) ?? 0.0;

                    // تحديث الإجمالي بعد التعديل
                    _totalPrice = itemPrice * quantity;
                  });
                },
              ),
              SizedBox(height: 20),
              // عرض الإجمالي
              Text(
                'الإجمالي: $_totalPrice',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _updateProduct,  // استدعاء دالة التعديل عند الضغط على الزر
                child: Text('تعديل'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
