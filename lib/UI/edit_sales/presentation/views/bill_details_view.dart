/*
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pediaPOS/UI/edit_sales/presentation/view_models/edit_sales_cubit/edit_sales_cubit.dart';
import 'package:skeletonizer/skeletonizer.dart';

class BillDetailsView extends StatefulWidget {
  const BillDetailsView({super.key, required this.billId});

  final int billId;

  @override
  State<BillDetailsView> createState() => _BillDetailsViewState();
}

class _BillDetailsViewState extends State<BillDetailsView> {
  @override
  void initState() {
    super.initState();
    context.read<EditSalesCubit>().getOnlineBillsDetails(billId: widget.billId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<EditSalesCubit, EditSalesState>(
        builder: (context, state) {
          if (state is GetBillDetailsSuccess) {
            return ListView.separated(
                itemBuilder: (context, index) => Row(
                      children: [
                        Text(state.onlineBillDetailsList[index].totalPrice
                            .toString()),
                        SizedBox(
                          width: 10,
                        ),
                        Text(state.onlineBillDetailsList[index].convParm
                            .toString()),
                        SizedBox(
                          width: 10,
                        ),
                        Text(state.onlineBillDetailsList[index].convParm
                            .toString()),
                        SizedBox(
                          width: 10,
                        ),
                        Text(state.onlineBillDetailsList[index].itemName ?? ''),
                      ],
                    ),
                separatorBuilder: (context, index) => SizedBox(
                      height: 10,
                    ),
                itemCount: state.onlineBillDetailsList.length);
          } else if (state is GetBillDetailsLoading) {
            return ListView.separated(
                itemBuilder: (context, index) => Skeletonizer(
                      child: Row(
                        children: [
                          Text('aaaaaaaaa'),
                          SizedBox(
                            width: 10,
                          ),
                          Text('aaaaaaaaa'),
                          SizedBox(
                            width: 10,
                          ),
                          Text('aaaaaaaaa'),
                          SizedBox(
                            width: 10,
                          ),
                          Text('aaaaaaaaaa'),
                        ],
                      ),
                    ),
                separatorBuilder: (context, index) => SizedBox(
                      height: 10,
                    ),
                itemCount: 10);
          } else if (state is GetBillDetailsFailure) {
            return Center(
              child: Text(state.errorMessage),
            );
          } else {
            return SizedBox.shrink();
          }
        },
      ),
    );
  }
}
*/

import 'package:flutter/material.dart';

import '../widgets/edit_invoice_products_table.dart';
import '../widgets/edit_invoice_row.dart';

class BillDetailsView extends StatelessWidget {
  const BillDetailsView({super.key, required this.billId});
  final int billId;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Color(0xff415769),
          title: Text(
            "المبيعات",
            style: TextStyle(
                fontSize: 15, color: Colors.white, fontWeight: FontWeight.w500),
          ),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios,
              color: Colors.white,
              size: 20,
            ),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ),
        body: Column(
          children: [
            SizedBox(
              height: 10,
            ),
            ItemName(),
            SizedBox(
              height: 10,
            ),
            Expanded(
              child: ProductsTable(
                billId: billId,
              ),
            )
          ],
        ),
      ),
    );
  }
}
