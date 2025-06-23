import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pediaPOS/UI/edit_ofer_sales1/presentation/view_models/edit_sales_cubit/edit_sales_cubit.dart';
import 'package:pediaPOS/UI/edit_ofer_sales1/presentation/view_models/edit_sales_cubit/edit_sales_state.dart';
import 'package:pediaPOS/UI/edit_ofer_sales1/presentation/widgets/edit_invoice_bottomnavigation.dart';
import 'package:pediaPOS/UI/edit_sales/data/models/online_bills_details_model.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../Data/Models/SQLiteModels/pos_tblsales_dtl_model.dart';

class ProductsTable extends StatelessWidget {
  const ProductsTable({
    super.key,
    required this.billId,
  });
  final int billId;
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: [
          const TableHeader(),
          Expanded(
            child: BillsList(
              billId: billId,
            ),
          ),
        ],
      ),
    );
  }
}

class TableHeader extends StatelessWidget {
  const TableHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 45,
      width: double.infinity,
      color: const Color(0xff5D8AA8),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            flex: 23,
            child: Text(
              "الإجمالي",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontFamily: "alex",
                fontWeight: FontWeight.w400,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            flex: 12,
            child: Text(
              "الكمية",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontFamily: "alex",
                fontWeight: FontWeight.w400,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            flex: 20,
            child: Text(
              "السعر",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontFamily: "alex",
                fontWeight: FontWeight.w400,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            flex: 40,
            child: Text(
              "المنتج",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontFamily: "alex",
                fontWeight: FontWeight.w400,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BillsList extends StatefulWidget {
  const BillsList({
    super.key,
    required this.billId,
  });
  final int billId;
  @override
  State<BillsList> createState() => _BillsListState();
}

class _BillsListState extends State<BillsList> {
  @override
  void initState() {
    super.initState();
    context.read<OfferSalesCubit>().getOnlineBillsDetails(billId: widget.billId);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OfferSalesCubit, EditSalesState>(
      builder: (context, state) {
        if (state is GetBillDetailsSuccess) {
          num totalQuantity = 0;
          double totalNetPrice = 0;

          for (var item in state.onlineBillDetailsList) {
            totalQuantity += item.quantity ?? 0;
            totalNetPrice += item.totalPrice ?? 0;
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  itemCount: state.onlineBillDetailsList.length,
                  itemBuilder: (context, index) => Padding(
                    padding: const EdgeInsets.only(top: 1, bottom: 1),
                    child: ProductItem(
                      productName:
                          state.onlineBillDetailsList[index].itemName ?? '',
                      productPrice: state.onlineBillDetailsList[index].itemPrice
                          .toString(),
                      productQuantity: state
                          .onlineBillDetailsList[index].quantity
                          .toString(),
                      total: state.onlineBillDetailsList[index].totalPrice
                          .toString(),
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (context) => ProductDetailsDialog(
                            onlineBillsDetailsModel:
                                state.onlineBillDetailsList[index],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              BillDetailsBottomNavigation(
                billItemsCount: totalQuantity.toString(),
                billNetPrice: totalNetPrice.toString(),
              )
            ],
          );
        } else if (state is GetBillDetailsLoading) {
          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  itemCount: 10,
                  itemBuilder: (context, index) => Skeletonizer(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 1, bottom: 1),
                      child: ProductItem(
                        productName: 'aaaaaaaaaa',
                        productPrice: '100',
                        productQuantity: '10',
                        total: '1000',
                        onTap: () {},
                      ),
                    ),
                  ),
                ),
              ),
              BillDetailsBottomNavigation(
                billItemsCount: '100',
                billNetPrice: '10000',
              )
            ],
          );
        } else if (state is GetBillDetailsFailure) {
          return Center(
            child: Text(state.errorMessage),
          );
        } else {
          return SizedBox.shrink();
        }
      },
    );
  }
}

class ProductItem extends StatelessWidget {
  final String productName;
  final String productPrice;
  final String productQuantity;
  final String total;
  final void Function() onTap;
  const ProductItem({
    super.key,
    required this.productName,
    required this.productPrice,
    required this.productQuantity,
    required this.total,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: GestureDetector(
        onTap: onTap,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              flex: 23,
              child: Text(
                total,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: "alex",
                  fontWeight: FontWeight.w400,
                  fontSize: 15,
                ),
              ),
            ),
            Expanded(
              flex: 12,
              child: Text(
                productQuantity,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: "alex",
                  fontWeight: FontWeight.w400,
                  fontSize: 15,
                ),
              ),
            ),
            Expanded(
              flex: 20,
              child: Text(
                productPrice,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: "alex",
                  fontWeight: FontWeight.w400,
                  fontSize: 15,
                ),
              ),
            ),
            Expanded(
              flex: 40,
              child: Text(
                productName,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
                style: const TextStyle(
                  fontFamily: "alex",
                  fontWeight: FontWeight.w400,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProductDetailsDialog extends StatefulWidget {
  const ProductDetailsDialog(
      {super.key, required this.onlineBillsDetailsModel});
  final PosTblSalesDtlModel onlineBillsDetailsModel;

  @override
  State<ProductDetailsDialog> createState() => _ProductDetailsDialogState();
}

class _ProductDetailsDialogState extends State<ProductDetailsDialog> {
  @override
  Widget build(BuildContext context) {
    TextEditingController controlerItemPrice = TextEditingController(
        text: widget.onlineBillsDetailsModel.itemPrice.toString());
    TextEditingController controlerQuantity = TextEditingController(
        text: widget.onlineBillsDetailsModel.quantity.toString());
    TextEditingController controlerTotalPrice = TextEditingController(
        text: widget.onlineBillsDetailsModel.totalPrice.toString());
    TextEditingController controlerDiscVal = TextEditingController(
        text: widget.onlineBillsDetailsModel.discvDtl.toString());
    TextEditingController controlerDiscPer = TextEditingController(
        text: widget.onlineBillsDetailsModel.discPDtl.toString());
    TextEditingController controlerNote = TextEditingController(
        text: widget.onlineBillsDetailsModel.taxDtl1.toString());
    TextEditingController controlerTotal = TextEditingController(
        text: widget.onlineBillsDetailsModel.totalPrice.toString());
    TextEditingController controlerDisc = TextEditingController(
        text: widget.onlineBillsDetailsModel.invDistDisc.toString());
    TextEditingController controlerPaid = TextEditingController(
        text: widget.onlineBillsDetailsModel.convParm.toString());
    TextEditingController controlerRest = TextEditingController(
        text: widget.onlineBillsDetailsModel.convParm.toString());
    TextEditingController controlerHdrNote = TextEditingController(
        text: widget.onlineBillsDetailsModel.discPDtl.toString());
    TextEditingController controlerPriceId = TextEditingController(
        text: widget.onlineBillsDetailsModel.itemPrice.toString());
    const double itemPrice = 100.0;
    const double quantity = 2.0;
    const double totalPrice = 200.0;
    const double discountValue = 10.0;
    const double discountPercentage = 5.0;
    const String notes = "Sample notes";
    const double stockQuantity = 50.0;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      title: Text(
        widget.onlineBillsDetailsModel.itemName ?? '',
        style: const TextStyle(fontSize: 15, fontFamily: "alex"),
        textAlign: TextAlign.center,
      ),
      content: SingleChildScrollView(
        child: Column(
          textDirection: TextDirection.rtl,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const SizedBox(height: 20),
            const Text(
              "خطة التسعير",
              style: TextStyle(fontSize: 13.5, fontFamily: "alex"),
            ),
            const SizedBox(height: 5),
            DropdownButtonFormField<String>(
              value: "Price Plan 1",
              onChanged: (String? newValue) {
                // Handle price plan change
              },
              items: const [
                DropdownMenuItem(
                  value: "Price Plan 1",
                  child: Text(
                    "Price Plan 1",
                    style: TextStyle(fontSize: 13.5, fontFamily: "alex"),
                  ),
                ),
                DropdownMenuItem(
                  value: "Price Plan 2",
                  child: Text(
                    "Price Plan 2",
                    style: TextStyle(fontSize: 13.5, fontFamily: "alex"),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              child: Column(
                textDirection: TextDirection.rtl,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12.0),
                  const Text(
                    textDirection: TextDirection.rtl,
                    "الوحدة",
                    style: TextStyle(fontSize: 13, fontFamily: "alex"),
                  ),
                  const SizedBox(height: 12.0),
                  Container(
                    height: 42,
                    width: double.infinity,
                    padding:
                        const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black54, width: 0.5),
                      borderRadius: const BorderRadius.all(
                        Radius.circular(5.0),
                      ),
                    ),
                    child: Text(
                      textDirection: TextDirection.rtl,
                      widget.onlineBillsDetailsModel.unitName ?? '',
                      style: const TextStyle(fontFamily: "alex", fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20.0),
            SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                textDirection: TextDirection.rtl,
                children: [
                  const Text(
                    textDirection: TextDirection.rtl,
                    "سعر البيع",
                    style: TextStyle(fontSize: 13, fontFamily: "alex"),
                  ),
                  const SizedBox(height: 12.0),
                  TextField(
                    controller: controlerItemPrice,
                    textDirection: TextDirection.rtl,
                    showCursor: false,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(fontFamily: "alex", fontSize: 14),
                    decoration: InputDecoration(
                      isCollapsed: true,
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 10, horizontal: 5),
                      enabledBorder: OutlineInputBorder(
                        borderSide:
                            BorderSide(color: Colors.black54, width: 0.5),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide:
                            BorderSide(color: Colors.black54, width: 0.5),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20.0),
            SingleChildScrollView(
              child: Column(
                textDirection: TextDirection.rtl,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    textDirection: TextDirection.rtl,
                    "الكمية",
                    style: TextStyle(fontSize: 13, fontFamily: "alex"),
                  ),
                  const SizedBox(height: 12.0),
                  TextField(
                    controller: controlerQuantity,
                    textDirection: TextDirection.rtl,
                    showCursor: false,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(fontSize: 13, fontFamily: "alex"),
                    decoration: const InputDecoration(
                      isCollapsed: true,
                      contentPadding:
                          EdgeInsets.symmetric(vertical: 10, horizontal: 5),
                      enabledBorder: OutlineInputBorder(
                        borderSide:
                            BorderSide(color: Colors.black54, width: 0.5),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide:
                            BorderSide(color: Colors.black54, width: 0.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20.0),
                  const Text(
                    textDirection: TextDirection.rtl,
                    "اجمالي السعر",
                    style: TextStyle(fontFamily: 'alex', fontSize: 13),
                  ),
                  const SizedBox(height: 12.0),
                  Container(
                    height: 41,
                    width: double.infinity,
                    padding:
                        const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black54, width: 0.5),
                      borderRadius: const BorderRadius.all(
                        Radius.circular(5.0),
                      ),
                    ),
                    child: Text(
                      style: const TextStyle(fontSize: 14, fontFamily: "alex"),
                      textDirection: TextDirection.rtl,
                      '${double.parse(controlerItemPrice.text) * double.parse(controlerQuantity.text)}',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20.0),
            Container(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  textDirection: TextDirection.rtl,
                  children: [
                    const Text(
                      textDirection: TextDirection.rtl,
                      "خصم قيمة",
                      style: TextStyle(fontFamily: "alex", fontSize: 13),
                    ),
                    const SizedBox(height: 12.0),
                    TextField(
                      controller: controlerDisc,
                      style:
                          const TextStyle(fontSize: 14.0, fontFamily: "alex"),
                      textDirection: TextDirection.rtl,
                      showCursor: false,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        isCollapsed: true,
                        contentPadding:
                            EdgeInsets.symmetric(vertical: 10, horizontal: 5),
                        enabledBorder: OutlineInputBorder(
                          borderSide:
                              BorderSide(color: Colors.black54, width: 0.5),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide:
                              BorderSide(color: Colors.black54, width: 0.5),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20.0),
                    const Text(
                      textDirection: TextDirection.rtl,
                      "خصم نسبة",
                      style: TextStyle(fontFamily: "alex", fontSize: 13),
                    ),
                    const SizedBox(height: 12.0),
                    TextField(
                      controller: TextEditingController(
                          text: discountPercentage.toString()),
                      style:
                          const TextStyle(fontSize: 14.0, fontFamily: "alex"),
                      showCursor: false,
                      keyboardType: TextInputType.number,
                      textDirection: TextDirection.rtl,
                      decoration: const InputDecoration(
                        isCollapsed: true,
                        contentPadding:
                            EdgeInsets.symmetric(vertical: 10, horizontal: 5),
                        enabledBorder: OutlineInputBorder(
                          borderSide:
                              BorderSide(color: Colors.black54, width: 0.5),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide:
                              BorderSide(color: Colors.black54, width: 0.5),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20.0),
            Container(
              child: SingleChildScrollView(
                child: Column(
                  textDirection: TextDirection.rtl,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      textDirection: TextDirection.rtl,
                      "ملاحظات",
                      style: TextStyle(fontSize: 13, fontFamily: "alex"),
                    ),
                    const SizedBox(height: 12.0),
                    TextField(
                      controller: TextEditingController(text: notes),
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(fontSize: 13, fontFamily: "alex"),
                      decoration: const InputDecoration(
                        isCollapsed: true,
                        contentPadding:
                            EdgeInsets.symmetric(vertical: 10, horizontal: 5),
                        enabledBorder: OutlineInputBorder(
                          borderSide:
                              BorderSide(color: Colors.black54, width: 0.5),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide:
                              BorderSide(color: Colors.black54, width: 0.5),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20.0),
            SizedBox(
              child: SingleChildScrollView(
                child: Column(
                  textDirection: TextDirection.rtl,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      textDirection: TextDirection.rtl,
                      "رصيد الصنف",
                      style: TextStyle(fontFamily: "alex", fontSize: 13),
                    ),
                    const SizedBox(height: 12.0),
                    Container(
                      height: 41,
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          vertical: 10, horizontal: 5),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black54, width: 0.5),
                        borderRadius: const BorderRadius.all(
                          Radius.circular(5.0),
                        ),
                      ),
                      child: Text(
                        textDirection: TextDirection.rtl,
                        style:
                            const TextStyle(fontSize: 14, fontFamily: "alex"),
                        stockQuantity.toString(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10.0),
          ],
        ),
      ),
      actions: <Widget>[
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xffBF4F51),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text(
            'حذف من الفاتورة',
            style: TextStyle(
                fontFamily: "alex", fontSize: 13.5, color: Colors.white),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xff5D8AA8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text(
            'متابعة',
            style: TextStyle(
                fontSize: 13.5, fontFamily: "alex", color: Colors.white),
          ),
        ),
      ],
    );
  }
}
