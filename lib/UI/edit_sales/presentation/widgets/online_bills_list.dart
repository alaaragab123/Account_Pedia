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
  bool isSwitched = false;

  @override
  void initState() {
    super.initState();
    _loadSwitchState();
  }
  _loadSwitchState() async {
    setState(() {
      isSwitched = (CacheHelper.getData(key: "ConnectionMode") ?? false);
      print("isSwitchedValue=$isSwitched");
    });
  }
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<EditSalesCubit, EditSalesState>(
      listener: (context, state) {
        if (state is GetBillDetailsSuccess) {
          if (isReturnMode) {
            GlobalVariables.dtlReturn = state.onlineBillDetailsList;
            isReturnMode = false;
            if (GlobalVariables.dtlReturn.isEmpty) {
              AwesomeDialog(
                context: context,
                dialogType: DialogType.info,
                animType: AnimType.bottomSlide,
                title: 'تنبيه',
                desc: 'تم بالفعل إرجاع كل أصناف هذه الفاتورة',
                btnOkOnPress: () {},
              ).show();
              GlobalVariables.hdrReturn = [];
              GlobalVariables.dtlReturn = [];
              return; // علشان ميكملش

            }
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

                        trailing: CacheHelper.getData(key: 'prmAddReturnSales') == true  && CacheHelper.getData(key: "ConnectionMode") == true && bill.serialID != 0 ?     GestureDetector(
                          onTap: () async {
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
                              context.read<EditSalesCubit>().getOnlineBillsDetailsReturnInvoice(
                                billId: bill.serialID!,
                                companyId: CacheHelper.getData(key: "DefCompany")

                              );
                            }
                          },
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(height: 4),

                              Icon(Icons.keyboard_tab_outlined, color: Colors.green),
                              SizedBox(height: 4),
                              Text(
                                "مرتجع",
                                style: TextStyle(color: Colors.green, fontSize: 12),
                              ),
                              SizedBox(height: 4),

                            ],
                          ),
                        ) : GestureDetector(
                          child: Column(
                            children: [
                              SizedBox(height: 4),
                              Icon(Icons.keyboard_tab_outlined, color: Colors.green),
                              SizedBox(height: 4),
                              Text(
                                "مرتجع",
                                style: TextStyle(color: Colors.green, fontSize: 12),
                              ),
                              SizedBox(height: 4),
                            ],

                          ),
                          onTap: ()async{
                            AwesomeDialog(
                              context: context,
                              width: double.infinity,
                              dialogType: DialogType.warning,
                              animType: AnimType.rightSlide,
                              btnCancelColor: const Color(0xffBF4F51),
                              btnOkColor: const Color(0xff5D8AA8),
                              body: Padding(
                                padding: EdgeInsets.only(top: 25),
                                child: Text(
                                  'لا يوجد مرتجع بيع في حالة الاوفلاين',
                                  style: TextStyle(
                                      fontSize: 15,
                                      fontFamily: "alex",
                                      color: Color.fromARGB(255, 83, 82, 82)),
                                ),
                              ),
                              title: '',
                              btnOk: TextButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                },
                                style: TextButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(5)),
                                  foregroundColor: Colors.white,
                                  padding: EdgeInsets.symmetric(
                                      vertical: 8, horizontal: 16),
                                  backgroundColor: Color(0xff00957b),
                                ),
                                child: Text(
                                  "OK",
                                  style: TextStyle(
                                      fontSize: 15.5,
                                      fontFamily: "alex",
                                      fontWeight: FontWeight.w500),
                                ),
                              ),
                              desc: '',
                              btnOkOnPress: () {},
                            ).show();
                        },
                        ),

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
                            child: GestureDetector(
                              child: Column(
                                children: [
                                  SizedBox(height: 4),
                                  Icon(Icons.delete_outline, size: 25, color: Colors.red),
                                  SizedBox(height: 4),
                                  Text(
                                    "حذف",
                                    style: TextStyle(color: Colors.red, fontSize: 12),
                                  ),
                                  SizedBox(height: 4),
                                ],
                              ),
                              onTap: ()async{

                                print("serialID: ${bill.serialID}, serialUser: ${bill.serialUser}");
                                state is GetOfflineBills ?  _deleteOfflineInvoice (billId:  bill.serialIdSqlite ) :  _deleteOnlineInvoice(billId:  bill.serialID! );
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
                              child: GestureDetector(
                                child: Column(
                                  children: [
                                    SizedBox(height: 4),
                                    Icon(Icons.edit_note, color: Colors.blue,size: 30,),                                    SizedBox(height: 4),
                                    Text(
                                      "تعديل",
                                      style: TextStyle(color: Colors.blue, fontSize: 12),
                                    ),
                                    SizedBox(height: 4),
                                  ],
                                ),
                                onTap: ()async{
                                  GlobalVariables.hdr = [bill];
                                  print(bill);
                                  // bool isOfflineMode = CacheHelper.getData(key: "ConnectionMode") == false;
                                  bool isOnlineBill = bill.serialID != 0; // أو حسب ما عندك بيحدد إن الفاتورة أونلاين
                                  bool isOnlineMode = CacheHelper.getData(key: "ConnectionMode") == true;
                                  bool isOfflineBill = bill.serialID == 0; // أو حسب ما عندك بيحدد إن الفاتورة أونلاين


                                  if (isSwitched == false && isOnlineBill) {
                                    AwesomeDialog(
                                      context: context,
                                      width: double.infinity,
                                      dialogType: DialogType.warning,
                                      animType: AnimType.rightSlide,
                                      btnCancelColor: const Color(0xffBF4F51),
                                      btnOkColor: const Color(0xff5D8AA8),
                                      body: Padding(
                                        padding: EdgeInsets.only(top: 25,right: 10),
                                        child: Text(
                                          'لا يمكن تعديل فاتورة أونلاين أثناء العمل في وضع أوفلاين.',
                                          textAlign: TextAlign.right,
                                          style: TextStyle(
                                              fontSize: 15,
                                              fontFamily: "alex",
                                              color: Color.fromARGB(255, 83, 82, 82)),
                                        ),
                                      ),
                                      title: '',
                                      btnOk: TextButton(
                                        onPressed: () {
                                          Navigator.of(context).pop();
                                        },
                                        style: TextButton.styleFrom(
                                          shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(5)),
                                          foregroundColor: Colors.white,
                                          padding: EdgeInsets.symmetric(
                                              vertical: 8, horizontal: 16),
                                          backgroundColor: Color(0xff00957b),
                                        ),
                                        child: Text(
                                          "OK",
                                          style: TextStyle(
                                              fontSize: 15.5,
                                              fontFamily: "alex",
                                              fontWeight: FontWeight.w500),
                                        ),
                                      ),
                                      desc: '',
                                      btnOkOnPress: () {},
                                    ).show();
                                    GlobalVariables.hdr = [];
                                    GlobalVariables.dtl = [];
                                    return;

                                  }
                                  if (isOnlineMode && isOfflineBill) {
                                    AwesomeDialog(
                                      context: context,
                                      width: double.infinity,
                                      dialogType: DialogType.warning,
                                      animType: AnimType.rightSlide,
                                      btnCancelColor: const Color(0xffBF4F51),
                                      btnOkColor: const Color(0xff5D8AA8),
                                      body: Padding(
                                        padding: EdgeInsets.only(top: 25,right: 10),
                                        child: Text(
                                          'لا يمكن تعديل فاتورة أوفلاين أثناء العمل في وضع أونلاين.',
                                          textAlign: TextAlign.right,
                                          style: TextStyle(
                                              fontSize: 15,
                                              fontFamily: "alex",
                                              color: Color.fromARGB(255, 83, 82, 82)),
                                        ),
                                      ),
                                      title: '',
                                      btnOk: TextButton(
                                        onPressed: () {
                                          Navigator.of(context).pop();
                                        },
                                        style: TextButton.styleFrom(
                                          shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(5)),
                                          foregroundColor: Colors.white,
                                          padding: EdgeInsets.symmetric(
                                              vertical: 8, horizontal: 16),
                                          backgroundColor: Color(0xff00957b),
                                        ),
                                        child: Text(
                                          "OK",
                                          style: TextStyle(
                                              fontSize: 15.5,
                                              fontFamily: "alex",
                                              fontWeight: FontWeight.w500),
                                        ),
                                      ),
                                      desc: '',
                                      btnOkOnPress: () {},
                                    ).show();
                                    GlobalVariables.hdr = [];
                                    GlobalVariables.dtl = [];
                                    return;
                                  }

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
                              )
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
        print("///////${billId}///////ككككككككككككك ");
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