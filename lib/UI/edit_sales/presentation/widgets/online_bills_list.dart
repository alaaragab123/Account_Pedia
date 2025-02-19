import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';
import 'package:pediaPOS/UI/edit_sales/presentation/view_models/edit_sales_cubit/edit_sales_cubit.dart';
import 'package:pediaPOS/UI/edit_sales/presentation/views/bill_details_view.dart';

class OnlineBillsList extends StatefulWidget {
  const OnlineBillsList({super.key});

  @override
  State<OnlineBillsList> createState() => _OnlineBillsListState();
}

class _OnlineBillsListState extends State<OnlineBillsList> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EditSalesCubit, EditSalesState>(
      builder: (context, state) {
        if (state is GetOnlineBillsSuccess) {
          return Expanded(
            child: ListView.builder(
              itemCount: state.onlineBillsList.length,
              itemBuilder: (context, index) => Card(
                color: Color(0xFF627A9D),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(
                      30,
                    ),
                  ),
                ),
                margin: EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
                elevation: 4,
                child: ListTile(
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) => BillDetailsView(
                          billId: state.onlineBillsList[index].serialID!))),
                  /*onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) => EditInvoiceScreen())),*/
                  leading: IconButton(
                      icon: Icon(Icons.delete_outline,
                          size: 25, color: Colors.white),
                      onPressed: _deleteInvoice),
                  title: Text(
                      textDirection: TextDirection.rtl,
                      ' اسم العميل : ${state.onlineBillsList[index].dealerName ?? ''}',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: Colors.white,
                      )),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                          textDirection: TextDirection.rtl,
                          "اجمالي السعر: ${state.onlineBillsList[index].docNetPrice ?? ''}",
                          style: TextStyle(
                            fontSize: 13.5,
                            color: Colors.white,
                          )),
                      Text(
                          textDirection: TextDirection.rtl,
                          "تاريخ الفاتورة: ${state.onlineBillsList[index].docDate!.substring(0, 10) ?? ''}",
                          style: TextStyle(
                            fontSize: 13.5,
                            color: Colors.white,
                          )),
                    ],
                  ),
                ),
              ),
            ),
          );
        } else if (state is GetOnlineBillsLoading) {
          return Expanded(
            child: Lottie.asset('assets/lottie/loading.json', width: 200),
          );
        } else if (state is GetOnlineBillsFailure) {
          return Expanded(
            child: Center(
              child: Text(state.errorMessage),
            ),
          );
        } else {
          return SizedBox.shrink();
        }
      },
    );
  }

  void _deleteInvoice() {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.info,
      animType: AnimType.rightSlide,
      btnOkColor: Colors.red,
      btnCancelColor: Colors.blueGrey,
      desc: 'هل تريد حذف الفاتورة؟',
      btnCancelOnPress: () {},
      btnOkText: "نعم",
      btnCancelText: "لا",
      btnOkOnPress: () {},
    ).show();
  }
}
