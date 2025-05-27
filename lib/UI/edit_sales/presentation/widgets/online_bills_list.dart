import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tblsales_dtl_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tblsales_model.dart';
import 'package:pediaPOS/UI/Sales/addInvoice.dart';
import 'package:pediaPOS/UI/Sales/return_invoice.dart';
import 'package:pediaPOS/UI/edit_sales/presentation/view_models/edit_sales_cubit/edit_sales_cubit.dart';
import 'package:pediaPOS/UI/edit_sales/presentation/views/bill_details_view.dart';
import 'package:pediaPOS/core/utils/network/cache_helper.dart';

import '../../../../Globals/GlobalVariables.dart';
import '../../../../core/utils/network/sqlite.dart';

class OnlineBillsList extends StatefulWidget {
  const OnlineBillsList({super.key});

  @override
  State<OnlineBillsList> createState() => _OnlineBillsListState();
}

class _OnlineBillsListState extends State<OnlineBillsList> {
  bool isReturnMode = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<EditSalesCubit, EditSalesState>(
      listener: (context, state) {
        if (state is GetBillDetailsSuccess) {
          if (isReturnMode) {
            GlobalVariables.dtlReturn = state.onlineBillDetailsList;
            isReturnMode = false;
            if (CacheHelper.getData(key: 'prmAddReturnSales') == true) {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => ReturnInvoiceScreen()),
              );
            }
          } else {
            GlobalVariables.dtl = state.onlineBillDetailsList;
            if (CacheHelper.getData(key: 'prmEditSales') == true) {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => AddInvoiceScreen()),
              );
            }
          }
        }
      },

      builder: (context, state) {
        return BlocBuilder<EditSalesCubit, EditSalesState>(
          buildWhen: (previous, current) =>
          current is GetOfflineBills ||
              current is GetOnlineBillsSuccess ||
              current is GetOnlineBillsLoading ||
              current is GetOnlineBillsFailure,
          builder: (context, state) {
            List<PosTblSalesModel> billsList = [];

            if (state is GetOfflineBills) {
              billsList = state.offlineBillsList;
            } else if (state is GetOnlineBillsSuccess) {
              billsList = state.onlineBillsList;
            }

            if (state is GetOnlineBillsLoading) {
              return Expanded(
                child: Center(
                  child: Lottie.asset('assets/lottie/loading.json', width: 200),
                ),
              );
            }

            if (state is GetOnlineBillsFailure) {
              return Expanded(
                child: Center(
                  child: Text(state.errorMessage,
                      style: TextStyle(color: Colors.red)),
                ),
              );
            }

            if (state is GetOfflineBills && billsList.isEmpty) {
              return Expanded(
                child: Center(
                  child: Text(
                    textAlign: TextAlign.center,
                    "لا يوجد فواتير متاحة\nابحث مره اخرى",
                    style: TextStyle(color: Colors.black, fontSize: 20),

                  ),
                ),
              );
            }else{
              return Expanded(
                child: ListView.builder(
                  itemCount: billsList.length,
                  itemBuilder: (context, index) {
                    final bill = billsList[index];
                    return Card(
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(30),
                        ),
                      ),
                      margin:
                      EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
                      elevation: 4,
                      child: ListTile(
                        shape: RoundedRectangleBorder(
                          side: BorderSide(width: 2,color: Color(0xFF627A9D)),
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(30),
                          ),
                        ),
                        onTap: () async {

                        },

                        trailing: CacheHelper.getData(key: 'prmAddReturnSales') == true ? IconButton(
                          icon: Icon(Icons.keyboard_tab_outlined, color: Colors.green),
                          onPressed: () async {
                            GlobalVariables.hdrReturn = [bill];
                            print(bill);

                            if (state is GetOfflineBills) {
                              GlobalVariables.dtlReturn = await SQLiteDbProvider.db
                                  .getDtlDataById(serialIdSqlite: bill.serialIdSqlite);
                              print(GlobalVariables.dtlReturn);
                              Navigator.of(context).push(
                                MaterialPageRoute(builder: (context) => ReturnInvoiceScreen()),
                              );
                            } else {
                              isReturnMode = true;
                              context.read<EditSalesCubit>().getOnlineBillsDetails(
                                billId: bill.serialID!,
                              );
                            }
                          },
                        ) : Text(''),

                        leading:
                        CacheHelper.getData(key: 'prmDeleteSales') == true
                            ? BlocListener<EditSalesCubit, EditSalesState>(
                            listener: (context, state) {
                              if (state is DeleteBillSuccess) {
                                context
                                    .read<EditSalesCubit>()
                                    .getOnlineBills();
                              }
                            },
                            child: IconButton(
                              icon: Icon(Icons.delete_outline,
                                  size: 25, color: Colors.red),
                              onPressed: () {
                                state is GetOfflineBills ?  _deleteOfflineInvoice (billId:  bill.serialIdSqlite ) :  _deleteOnlineInvoice(billId:  bill.serialUser! );
                              },
                            ))
                            : SizedBox(),
                        title: Text(
                          textDirection: TextDirection.rtl,
                          ' رقم الفاتورة : ${bill.serialUser ?? bill.serialIdSqlite }',
                          style: TextStyle(fontSize: 13.5, color: Colors.black),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              textDirection: TextDirection.rtl,
                              ' اسم العميل : ${bill.dealerName ?? ''}',
                              style:
                              TextStyle(fontSize: 13.5, color: Colors.black),
                            ),
                            Text(
                              textDirection: TextDirection.rtl,
                              "اجمالي السعر: ${bill.docNetPrice ?? ''}",
                              style:
                              TextStyle(fontSize: 13.5, color: Colors.black),
                            ),
                            Text(
                              textDirection: TextDirection.rtl,
                              "تاريخ الفاتورة: ${bill.docDate!.substring(0, 10) ?? ''}",
                              style:
                              TextStyle(fontSize: 13.5, color: Colors.black),
                            ),
                            Center(
                              child: IconButton(
                                icon: Icon(Icons.edit_note, color: Colors.blue,size: 30,),
                                onPressed: () async {
                                  GlobalVariables.hdr = [bill];
                                  print(bill);

                                  if(state is GetOfflineBills){
                                    GlobalVariables.dtl =await SQLiteDbProvider.db
                                        .getDtlDataById(serialIdSqlite: bill.serialIdSqlite);
                                    print(GlobalVariables.dtl);
                                    Navigator.of(context).push(
                                        MaterialPageRoute(builder: (context) => AddInvoiceScreen()));
                                  }else{
                                    context.read<EditSalesCubit>().getOnlineBillsDetails(
                                      billId: bill.serialID!,
                                    );
                                  }


                                },
                              ),
                            )
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            }


          },
        );
      },
    );
  }

  void _deleteOnlineInvoice({required int billId}) {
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
      btnOkOnPress: () {
        context.read<EditSalesCubit>().deleteBill(billId: billId);
      },
    ).show();
  }
  void _deleteOfflineInvoice({required int billId}) {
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
      btnOkOnPress: ()async{
        await SQLiteDbProvider.db.deleteSalesBySerialId(billId);
        context.read<EditSalesCubit>().fetchOfflineBills() ;
      },
    ).show();
  }
}