import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tbldealers_model.dart';
import 'package:pediaPOS/Globals/GlobalVariables.dart';
import 'package:pediaPOS/UI/Sales/Invoices_select.dart';
import 'package:pediaPOS/UI/Sales/invoice_select_offer.dart';
import 'package:pediaPOS/UI/Sales/stores_select.dart';
import 'package:pediaPOS/UI/edit_ofer_sales1/presentation/view_models/edit_sales_cubit/edit_sales_cubit.dart';
import 'package:pediaPOS/UI/edit_ofer_sales1/presentation/widgets/online_bills_list.dart';
import 'package:pediaPOS/UI/homeNew.dart';
import 'package:pediaPOS/core/utils/network/sqlite.dart';

import '../../../../Data/Models/SQLiteModels/pos_tblsales_model.dart';
import '../../../../core/utils/constants.dart';
import '../../../../core/utils/network/cache_helper.dart';

class SalesDataOnline1 extends StatefulWidget {
  const SalesDataOnline1({super.key});

  @override
  SalesDataOnlineState createState() => SalesDataOnlineState();
}

class SalesDataOnlineState extends State<SalesDataOnline1> {
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _dealerController = TextEditingController();
  final TextEditingController _invoiceNumberController =
      TextEditingController();
  int _selectedDealerPriceId = 0;
  final bool _showDealerSearch = true;

  @override
  void dispose() {
    _dateController.dispose();
    _dealerController.dispose();
    _invoiceNumberController.dispose();
    context.read<OfferSalesCubit>().selectedDate = null;
    context.read<OfferSalesCubit>().dealerId = null;
    context.read<OfferSalesCubit>().dealerIdSqlLite = null;
    context.read<OfferSalesCubit>().branchId = null;
    context.read<OfferSalesCubit>().serialUser = null;

    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (pickedDate != null) {
      setState(() {
        String formattedDate =
            "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
        _dateController.text = formattedDate;

        context.read<OfferSalesCubit>().selectedDate = formattedDate;
      });
    }
  }

  void _navigateToHome() {
    Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => HomeNewScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        context.read<OfferSalesCubit>().selectedDate = null;
        context.read<OfferSalesCubit>().dealerId = null;
        context.read<OfferSalesCubit>().dealerIdSqlLite = null;
        context.read<OfferSalesCubit>().branchId = null;
        context.read<OfferSalesCubit>().serialUser = null;
        return true; // Allow pop
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color(0xff415769),
          title:   Text("فواتير عروض السعر" ,
              style: TextStyle(
                  fontSize: 15,
                  color: Colors.white,
                  fontWeight: FontWeight.w500)),
          centerTitle: true,
          leading: IconButton(
            icon:
                const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
            onPressed: () {
              context.read<OfferSalesCubit>().selectedDate = null;
              context.read<OfferSalesCubit>().dealerId = null;
              context.read<OfferSalesCubit>().dealerIdSqlLite = null;
              context.read<OfferSalesCubit>().branchId = null;
              context.read<OfferSalesCubit>().serialUser = null;
              Navigator.of(context).pop();
            },
          ),
          actions: [
            IconButton(
                icon: Icon(Icons.search, color: Colors.white, size: 23),
                onPressed: () {
                  if (context.read<OfferSalesCubit>().billType == true) {
                    context.read<OfferSalesCubit>().getOnlineBills(
                          branchId: context.read<OfferSalesCubit>().branchId,
                          serialUser: _invoiceNumberController.text.isNotEmpty
                              ? int.parse(_invoiceNumberController.text)
                              : null,
                          dealerId: context.read<OfferSalesCubit>().dealerId,
                          selectedDate:
                              context.read<OfferSalesCubit>().selectedDate,
                        );
                  } else {
                    context.read<OfferSalesCubit>().getOfflineBillsWithSearch();
                  }
                })
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 16.0, horizontal: 12),
              child: Column(
                children: [
                  InvoicesDownt11(),
                  SizedBox(height: 10),
                  if (_showDealerSearch) _buildDealerSearchField(),
                  SizedBox(height: 10),
                  _buildTextField(
                    "رقم الفاتورة",
                    TextInputType.number,
                    controller: _invoiceNumberController,
                  ),
                  SizedBox(height: 10),
                  _buildDateField(),
                  SizedBox(height: 7),

                ],
              ),
            ),
            OnlineBillsList(),
          ],
        ),
      ),
    );
  }

  Widget _buildDealerSearchField() {
    return Column(
      children: [
        SizedBox(height: 7),
        TypeAheadField<PosTblDealersModel>(
          hideOnEmpty: true,
          hideOnSelect: true,
          hideWithKeyboard: true,
          hideOnUnfocus: true,
          controller: _dealerController,
          suggestionsCallback: (pattern) async {
            return pattern.length > 1
                ? await SQLiteDbProvider.db.getDealerByName(pattern)
                : [];
          },
          builder: (context, controller, focusNode) {
            return _buildTextField("اسم العميل", TextInputType.text,
                controller: controller, focusNode: focusNode);
          },
          itemBuilder: (context, dealer) {
            return ListTile(
                title: Text(dealer.dealerName,
                    style: TextStyle(fontSize: 14, color: Colors.black87)));
          },
          onSelected: (dealer) {
            setState(() {
              _selectedDealerPriceId = dealer.salPriceID;
              _dealerController.text = dealer.dealerName;
              if (dealer.dealerID != 0) {
                context.read<OfferSalesCubit>().dealerId = dealer.dealerID;
              } else {
                context.read<OfferSalesCubit>().dealerIdSqlLite =
                    dealer.dealerIDSqlite;
              }
              context.read<OfferSalesCubit>().dealerId = dealer.dealerID;
              FocusScope.of(context).unfocus();
              GlobalVariables.hdrPriceOrder[0]
                ..dealerId = dealer.dealerID
                ..dealerIDSqlite = dealer.dealerIDSqlite
                ..dealerName = dealer.dealerName;
            });
          },
        ),
        SizedBox(height: 7),
      ],
    );
  }

  Widget _buildTextField(
    String hintText,
    TextInputType keyboardType, {
    TextEditingController? controller,
    FocusNode? focusNode,
  }) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      onChanged: (value) {
        context.read<OfferSalesCubit>().serialUser = int.parse(value);
      },
      style: TextStyle(fontSize: 14),
      textAlign: TextAlign.right,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(fontSize: 14, color: Colors.black54),
        enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.black54, width: 0.5)),
        focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.black54, width: 0.5)),
      ),
    );
  }

  Widget _buildDateField() {
    return TextFormField(
      controller: _dateController,
      readOnly: true,
      decoration: InputDecoration(
        hintText: "تاريخ الفاتورة",
        hintStyle: TextStyle(fontSize: 14),
        enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.black54, width: 0.5)),
        focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.black54, width: 0.5)),
        suffixIcon: Icon(Icons.calendar_today),
      ),
      onTap: () {
        _selectDate(context);
      },
    );
  }
}

class CustomTextField extends StatelessWidget {
  const CustomTextField(
      {super.key,
      required this.hintText,
      required this.keyboardType,
      this.controller,
      this.focusNode});

  final String hintText;
  final TextInputType keyboardType;

  final TextEditingController? controller;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      style: TextStyle(fontSize: 14),
      textAlign: TextAlign.right,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(fontSize: 14, color: Colors.black54),
        enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.black54, width: 0.5)),
        focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.black54, width: 0.5)),
      ),
    );
  }
}
