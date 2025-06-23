// ignore_for_file: file_names, use_super_parameters, use_build_context_synchronously, non_constant_identifier_names, no_leading_underscores_for_local_identifiers, avoid_print

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:pediaPOS/Data/API_Methods/sales_data.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tblsales_dtl_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tblsales_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pr_TblTransMony.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pr_TblTransMonyDtl.dart';
import 'package:pediaPOS/Data/Provider/home_provider.dart';
import 'package:pediaPOS/Data/Provider/user_provider.dart';
import 'package:pediaPOS/Data/components/navigator.dart';
import 'package:pediaPOS/UI/Commoditys/commodity.dart';
import 'package:pediaPOS/UI/Dealers/DealersPage.dart';
import 'package:pediaPOS/UI/Sales/return_invoice.dart';
import 'package:pediaPOS/UI/TransMoney/addExpense.dart';
import 'package:pediaPOS/UI/TransMoney/addTrans.dart';
import 'package:pediaPOS/UI/TransMoney/boxBalance.dart';
import 'package:pediaPOS/UI/drawer.dart' as dr;
import 'package:pediaPOS/UI/edit_ofer_sales1/presentation/views/read_invoices_header_online.dart';
import 'package:pediaPOS/UI/oferPrice/OferPricePage.dart';
import 'package:pediaPOS/core/utils/network/cache_helper.dart';
import 'package:pediaPOS/core/utils/network/sqlite.dart';
import 'package:pediaPOS/myjob/item_design_begin.dart';
import 'package:pediaPOS/theme/app_colors.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import 'Sales/addInvoice.dart';
import 'edit_sales/presentation/views/read_invoices_header_online.dart';

class HomeNewScreen extends StatefulWidget {
  const HomeNewScreen({Key? key}) : super(key: key);
  static const route = "HomeNewScreen";

  @override
  HomeNewScreenState createState() => HomeNewScreenState();
}

class HomeNewScreenState extends State<HomeNewScreen> {
  List<String> titlePages = <String>[];
  List<String> icons = <String>[];
  List<int> screens = <int>[];
  SalesData Api = SalesData();
  final TextEditingController _dateFromController = TextEditingController();
  final TextEditingController _dateToController = TextEditingController();
  final TextEditingController _invoiceNumberController =
      TextEditingController();
  final TextEditingController _customerNameController = TextEditingController();
  List<dynamic> salesList = []; // قائمة الفواتير الكاملة
  List<dynamic> filteredSalesList = []; // قائمة الفواتير المفلترة
  bool isLoading = true;

  double totalNetPrice = 0.0; // إجمالي المبيعات
  double totalDiscount = 0.0; // إجمالي الخصومات
  GlobalKey<ScaffoldState> scafoldt = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    requestBluetoothPermissions();
    init();
  }

  Future<void> requestBluetoothPermissions() async {
    if (await Permission.bluetooth.isDenied) {
      await Permission.bluetooth.request();
    }
    if (await Permission.bluetoothScan.isDenied) {
      await Permission.bluetoothScan.request();
    }
    if (await Permission.bluetoothConnect.isDenied) {
      await Permission.bluetoothConnect.request();
    }
    print('wefeewfwefvewfwe');
    print(Permission.bluetooth.value);
    print(Permission.bluetooth.value);
  }

  init() async {
    List<Map<String, dynamic>> _data = [];

    List<Map<String, dynamic>> data =
        await SQLiteDbProvider.db.getAllDataperm();

    _data = data;
    // final LocalData = Provider.of<SQLiteDbProvider>(context, listen: false);
    // await LocalData.fillDataFromLocal("100", "1001", "1");
    setState(() {
      if (_data[0]["prmAddSales"] == "1") {
        titlePages.add('المبيعات');
        icons.add('assets/images/trend.png');
        screens.add(0);
      }

      if (_data[0]["prmAddClient"] == "1") {
        titlePages.add('العملاء');
        icons.add('assets/images/people.png');
        screens.add(1);
      }

      if (true) {
        titlePages.add('الصندوق');
        icons.add('assets/images/bag.png');
        screens.add(2);
      }

      if (_data[0]["prmPayMoney"] == "1") {
        titlePages.add('المصروفات');
        icons.add('assets/images/spending.png');
        screens.add(3);
      }

      if (_data[0]["prmAddReturnSales"] == "1") {
        titlePages.add('مرتجع مبيعات');
        icons.add('assets/images/investment.png');
        screens.add(4);
      }

      if (_data[0]["prmSearchSales"] == "1") {
        titlePages.add('تعديل فاتورة بيع');
        icons.add('assets/images/report.png');
        screens.add(5);
      }

      if (_data[0]["prmDeleteSales"] == "1") {
        CacheHelper.saveData(key: 'prmDeleteSales', value: true);
      } else {
        CacheHelper.saveData(key: 'prmDeleteSales', value: false);
      }

      if (_data[0]["prmAddReturnSales"] == "1") {
        CacheHelper.saveData(key: 'prmAddReturnSales', value: true);

      }else{
        CacheHelper.saveData(key: 'prmAddReturnSales', value: false);

      }


      if (_data[0]["prmEditSales"] == "1") {
        CacheHelper.saveData(key: 'prmEditSales', value: true);
      } else {
        CacheHelper.saveData(key: 'prmEditSales', value: false);
      }

      if (_data[0]["prmPrintSales"] == "1") {
        CacheHelper.saveData(key: 'prmPrintSales', value: true);
      } else {
        CacheHelper.saveData(key: 'prmPrintSales', value: false);
      }

      if (_data[0]["prmReceiveMoney"] == "1") {
        titlePages.add('سند قبض');
        icons.add('assets/images/shopping.png');
        screens.add(6);
      }
      if (_data[0]["prmPriceOrders"] == "1") {
        titlePages.add('عرض أسعار');
        icons.add('assets/images/stock.png');
        screens.add(7);
      }
      if (_data[0]["prmAddDisbursementGoods"] == "1") {
        titlePages.add('طلب بضاعه');
        icons.add('assets/images/stock.png');
        screens.add(8);
      }
      if (_data[0]["prmPriceOrders"] == "1") {
        titlePages.add('تعديل عرض سعر');
        icons.add('assets/images/stock.png');
        screens.add(9);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // prevent back
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Consumer<HomeProvider>(
          builder: (BuildContext context, provider, child) {
            return Scaffold(
              key: scafoldt,
              backgroundColor: Colors.white,
              appBar: AppBar(
                backgroundColor: Color(0xff415769),
                leading: IconButton(
                    onPressed: () {
                      scafoldt.currentState?.openDrawer();
                    },
                    icon: Icon(
                      Icons.menu,
                      color: Colors.white,
                    )),
                centerTitle: true,
                title: Text(
                  CacheHelper.getData(key: "Company_Name"),
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
                actions: <Widget>[
                  PopupMenuButton(
                      color: Colors.white,
                      icon: const Icon(
                        Icons.account_tree_outlined,
                        color: Colors.white,
                      ),
                      itemBuilder: (context) {
                        return [
                          const PopupMenuItem<int>(
                            value: 0,
                            child: Text(
                              "تحديث الأصناف والعملاء",
                              style: TextStyle(
                                  fontSize: 14,
                                  color: Color.fromARGB(255, 83, 82, 82)),
                            ),
                          ),
                          const PopupMenuItem<int>(
                            value: 1,
                            child: Text(
                              "تحديث الأرصدة والأسعار",
                              style: TextStyle(
                                  fontSize: 14,
                                  color: Color.fromARGB(255, 83, 82, 82)),
                            ),
                          ),
                          const PopupMenuItem<int>(
                            value: 2,
                            child: Text(
                              "تحديث كل البيانات",
                              style: TextStyle(
                                  fontSize: 14,
                                  color: Color.fromARGB(255, 83, 82, 82)),
                            ),
                          ),
                          const PopupMenuItem<int>(
                            value: 3,
                            child: Text(
                              " إرسال الفواتير للسيرفر",
                              style: TextStyle(
                                  fontSize: 14,
                                  color: Color.fromARGB(255, 83, 82, 82)),
                            ),
                          ),
                          // const PopupMenuItem<int>(
                          //   value: 4,
                          //   child: Text("تحديث الاصناف",style: TextStyle(fontSize: 14,color: Color.fromARGB(255, 83, 82, 82)),),
                          // ),
                        ];
                      },
                      onSelected: (value) async {
                        bool result = await InternetConnectionChecker
                            .instance.hasConnection;
                        if (result == true) {
                          //      DealersData data = DealersData();
                          final user =
                              Provider.of<UserProvider>(context, listen: false);
                          await user.getUserprofile();
                          final localData = Provider.of<SQLiteDbProvider>(
                              context,
                              listen: false);
                          if (value == 0) {
                            // عرض شاشة التحميل
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (context) => Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CircularProgressIndicator(
                                        color: Colors.red, strokeWidth: 6.0),
                                    SizedBox(height: 25),
                                    Text(
                                      '... جاري تحديث البيانات ',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontFamily: "alex",
                                        color: Colors.white,
                                        decoration: TextDecoration.none,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );

                            try {
                              var x = await localData.fillPosTblDealers(
                                user.userState.data!.defCompany.toString(),
                                user.userState.data!.defBransh.toString(),
                                user.userState.data!.userID.toString(),
                              );

                              print("value of x$x");

                              await localData.fillDealersBalance(
                                  user.userState.data!.defCompany.toString(),
                                  1);

                              await localData.fillSCTblItems(
                                user.userState.data!.defCompany.toString(),
                                user.userState.data!.defBransh.toString(),
                                user.userState.data!.userID.toString(),
                              );
                              await localData.fillUnits(
                                  user.userState.data!.defCompany.toString());
                              await localData.fillBarcodes(
                                  user.userState.data!.defCompany.toString());
                              await localData.fillSCTblItemUnits(
                                user.userState.data!.defCompany.toString(),
                                user.userState.data!.defBransh.toString(),
                                user.userState.data!.userID.toString(),
                              );
                              await localData.fillPosTblBanks(
                                user.userState.data!.defCompany.toString(),
                                user.userState.data!.defBransh.toString(),
                                user.userState.data!.userID.toString(),
                              );

                              // إغلاق شاشة التحميل
                              Navigator.of(context).pop();

                              // عرض رسالة نجاح
                              AwesomeDialog(
                                context: context,
                                width: double.infinity,
                                dialogType: DialogType.success,
                                animType: AnimType.rightSlide,
                                btnCancelColor: const Color(0xffBF4F51),
                                btnOkColor: const Color(0xff5D8AA8),
                                body: Padding(
                                  padding: EdgeInsets.only(top: 25),
                                  child: Text(
                                    'تم تحديث البيانات بنجاح',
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
                                        vertical: 8,
                                        horizontal: 16), // حجم أصغر
                                    backgroundColor:
                                        Color(0xff00957b), // لون النص
                                  ),
                                  child: Text(
                                    "OK",
                                    style: TextStyle(
                                        fontSize: 15.5,
                                        fontFamily: "alex",
                                        fontWeight:
                                            FontWeight.w500), // حجم خط أصغر
                                  ),
                                ),
                                desc: '',
                                btnOkOnPress: () {},
                              ).show();
                            } catch (e) {
                              // إغلاق شاشة التحميل
                              Navigator.of(context).pop();

                              // عرض رسالة خطأ
                              AwesomeDialog(
                                context: context,
                                width: double.infinity,
                                dialogType: DialogType.error,
                                animType: AnimType.rightSlide,
                                btnCancelColor: const Color(0xffBF4F51),
                                btnOkColor: const Color(0xff5D8AA8),
                                body: Padding(
                                  padding: EdgeInsets.only(top: 25),
                                  child: Text(
                                    'لم يتم تحديث البيانات يوجد خطأ',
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
                                        vertical: 8,
                                        horizontal: 16), // حجم أصغر
                                    backgroundColor:
                                        Color(0xffBF4F51), // لون النص
                                  ),
                                  child: Text(
                                    "OK",
                                    style: TextStyle(
                                        fontSize: 15.5,
                                        fontFamily: "alex",
                                        fontWeight:
                                            FontWeight.w500), // حجم خط أصغر
                                  ),
                                ),
                                desc: '',
                                btnOkOnPress: () {},
                              ).show();
                            }
                          } else if (value == 1) {
                            // عرض شاشة التحميل
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (context) => Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CircularProgressIndicator(
                                        color: Colors.red, strokeWidth: 6.0),
                                    SizedBox(height: 25),
                                    Text(
                                      '... جاري تحديث البيانات ',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontFamily: "alex",
                                        color: Colors.white,
                                        decoration: TextDecoration.none,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );

                            try {
                              await localData.fillPosPrices(
                                user.userState.data!.defCompany.toString(),
                                user.userState.data!.defBransh.toString(),
                                user.userState.data!.userID.toString(),
                              );
                              await localData.fillSCTblItemPrices(
                                user.userState.data!.defCompany.toString(),
                                user.userState.data!.defBransh.toString(),
                                user.userState.data!.userID.toString(),
                              );
                              await localData.fillAgent();
                              await localData.fillSCTblItemStocks(
                                user.userState.data!.defCompany.toString(),
                                user.userState.data!.defBransh.toString(),
                                user.userState.data!.userID.toString(),
                              );

                              // إغلاق شاشة التحميل
                              Navigator.of(context).pop();

                              // عرض رسالة نجاح
                              AwesomeDialog(
                                context: context,
                                width: double.infinity,
                                dialogType: DialogType.success,
                                animType: AnimType.rightSlide,
                                btnCancelColor: const Color(0xffBF4F51),
                                btnOkColor: const Color(0xff5D8AA8),
                                body: Padding(
                                  padding: EdgeInsets.only(top: 25),
                                  child: Text(
                                    'تم تحديث البيانات بنجاح',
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
                                        vertical: 8,
                                        horizontal: 16), // حجم أصغر
                                    backgroundColor:
                                        Color(0xff00957b), // لون النص
                                  ),
                                  child: Text(
                                    "OK",
                                    style: TextStyle(
                                        fontSize: 15.5,
                                        fontFamily: "alex",
                                        fontWeight:
                                            FontWeight.w500), // حجم خط أصغر
                                  ),
                                ),
                                desc: '',
                                btnOkOnPress: () {},
                              ).show();
                            } catch (e) {
                              // إغلاق شاشة التحميل
                              Navigator.of(context).pop();

                              // عرض رسالة خطأ
                              AwesomeDialog(
                                context: context,
                                width: double.infinity,
                                dialogType: DialogType.error,
                                animType: AnimType.rightSlide,
                                btnCancelColor: const Color(0xffBF4F51),
                                btnOkColor: const Color(0xff5D8AA8),
                                body: Padding(
                                  padding: EdgeInsets.only(top: 25),
                                  child: Text(
                                    'لم يتم تحديث البيانات يوجد خطأ',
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
                                        vertical: 8,
                                        horizontal: 16), // حجم أصغر
                                    backgroundColor:
                                        Color(0xffBF4F51), // لون النص
                                  ),
                                  child: Text(
                                    "OK",
                                    style: TextStyle(
                                        fontSize: 15.5,
                                        fontFamily: "alex",
                                        fontWeight:
                                            FontWeight.w500), // حجم خط أصغر
                                  ),
                                ),
                                desc: '',
                                btnOkOnPress: () {},
                              ).show();
                            }
                          } else if (value == 2) {
                            try {
                              showDialog(
                                context: context,
                                barrierDismissible: false,
                                builder: (context) => Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      CircularProgressIndicator(
                                          color: Colors.red, strokeWidth: 6.0),
                                      SizedBox(height: 25),
                                      Text(
                                        '... جاري تحديث البيانات ',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontFamily: "alex",
                                          color: Colors.white,
                                          decoration: TextDecoration.none,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );

                              // إجراء عملية تحديث البيانات
                              await localData.fillDataFromLocal(
                                user.userState.data!.defCompany.toString(),
                                user.userState.data!.defBransh.toString(),
                                user.userState.data!.userID.toString(),
                              );
                              var y = await localData.fillPosTblStores(
                                user.userState.data!.userID.toString(),
                              );
                              print("value of x$y");
                              // إغلاق حوار التحميل
                              Navigator.of(context).pop();

                              // عرض حوار النجاح
                              AwesomeDialog(
                                context: context,
                                width: double.infinity,
                                dialogType: DialogType.success,
                                animType: AnimType.rightSlide,
                                btnCancelColor: const Color(0xffBF4F51),
                                btnOkColor: const Color(0xff5D8AA8),
                                body: Padding(
                                  padding: EdgeInsets.only(top: 25),
                                  child: Text(
                                    'تم تحديث البيانات بنجاح',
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
                            } catch (e) {
                              // إغلاق حوار التحميل في حالة حدوث خطأ
                              Navigator.of(context).pop();

                              // عرض حوار الخطأ
                              AwesomeDialog(
                                context: context,
                                width: double.infinity,
                                dialogType: DialogType.error,
                                animType: AnimType.rightSlide,
                                btnCancelColor: const Color(0xffBF4F51),
                                btnOkColor: const Color(0xff5D8AA8),
                                body: Padding(
                                  padding: EdgeInsets.only(top: 25),
                                  child: Text(
                                    'لم يتم تحديث البيانات يوجد خطا',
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
                                    backgroundColor: Color(0xffBF4F51),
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
                            }
                          } else if (value == 3) {
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (context) => Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CircularProgressIndicator(
                                        color: Colors.red, strokeWidth: 6.0),
                                    SizedBox(height: 25),
                                    Text(
                                      '... جاري ارسال البيانات ',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontFamily: "alex",
                                        color: Colors.white,
                                        decoration: TextDecoration.none,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );

                            try {
                              List<PosTblSalesModel> resultOfHdr =
                                  await SQLiteDbProvider.db.getHdrData();
                              List<PosTblSalesDtlModel> resultOfDtl =
                                  await SQLiteDbProvider.db.getDtlData();
                              List<PosTblTransMoneyModel> resultOfHdrReceipt =
                                  await SQLiteDbProvider.db.getHdrReceiptData();
                              List<PosTblTransMoneyDtlModel>
                                  resultOfDtlReceipt =
                                  await SQLiteDbProvider.db.getDtlRecieptData();

                              print(resultOfHdr);
                              print(resultOfDtl);

                              final response = await Api.salesInsert(
                                  resultOfHdr, resultOfDtl);
                              if (response[0]["Result"] == "O.K") {
                                SQLiteDbProvider.db
                                    .deleteTableData("Pos_TblSales");
                                SQLiteDbProvider.db
                                    .deleteTableData("Pos_TblSalesDtl");
                                await localData.fillPosTblDealers(
                                  user.userState.data!.defCompany.toString(),
                                  user.userState.data!.defBransh.toString(),
                                  user.userState.data!.userID.toString(),
                                );
                              }

                              final res = await Api.transInsertMoney(
                                  resultOfHdrReceipt, resultOfDtlReceipt);
                              if (res[0]["Result"] == "O.K") {
                                await SQLiteDbProvider.db
                                    .deleteTableData("PR_TblTransMony");
                                await SQLiteDbProvider.db
                                    .deleteTableData("PR_TblTransMonyDtl");

                                await localData.fillDealersBalance(
                                  user.userState.data!.defCompany.toString(),
                                  1,
                                );
                              }

                              // إغلاق شاشة التحميل
                              Navigator.of(context).pop();

                              // عرض رسالة نجاح
                              AwesomeDialog(
                                context: context,
                                width: double.infinity,
                                dialogType: DialogType.success,
                                animType: AnimType.rightSlide,
                                btnCancelColor: const Color(0xffBF4F51),
                                btnOkColor: const Color(0xff5D8AA8),
                                body: Padding(
                                  padding: EdgeInsets.only(top: 25),
                                  child: Text(
                                    'تم ارسال البيانات بنجاح',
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
                            } catch (e) {
                              print(e.toString());

                              // إغلاق شاشة التحميل
                              Navigator.of(context).pop();

                              // عرض رسالة خطأ
                              AwesomeDialog(
                                context: context,
                                width: double.infinity,
                                dialogType: DialogType.error,
                                animType: AnimType.rightSlide,
                                btnCancelColor: const Color(0xffBF4F51),
                                btnOkColor: const Color(0xff5D8AA8),
                                body: Padding(
                                  padding: EdgeInsets.only(top: 25),
                                  child: Text(
                                    'لم يتم ارسال البيانات يوجد خطأ',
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
                                    backgroundColor: Color(0xffBF4F51),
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
                            }
                          }
                          // else if (value == 4) {
                          //   try {
                          //
                          //     showDialog(
                          //       context: context,
                          //       barrierDismissible: false,
                          //       builder: (context) => Center(
                          //         child: Column(
                          //           mainAxisSize: MainAxisSize.min,
                          //           children: [
                          //             CircularProgressIndicator(color: Colors.red,  strokeWidth: 6.0),
                          //             SizedBox(height: 25),
                          //             Text(
                          //               '... جاري تحديث البيانات ',
                          //               style: TextStyle(fontSize: 16, fontFamily: "alex", color: Colors.white, decoration: TextDecoration.none,),
                          //             ),
                          //           ],
                          //         ),
                          //       ),
                          //     );
                          //
                          //     // إجراء عملية تحديث البيانات
                          //
                          //     await localData.fillSCTblItems(
                          //       user.userState.data!.defCompany.toString(),
                          //       user.userState.data!.defBransh.toString(),
                          //       user.userState.data!.userID.toString(),
                          //     );
                          //     await localData.fillUnits(
                          //         user.userState.data!.defCompany.toString());
                          //     await localData.fillBarcodes(
                          //         user.userState.data!.defCompany.toString());
                          //     await localData.fillSCTblItemUnits(
                          //       user.userState.data!.defCompany.toString(),
                          //       user.userState.data!.defBransh.toString(),
                          //       user.userState.data!.userID.toString(),
                          //     );
                          //     await localData.fillPosTblBanks(
                          //       user.userState.data!.defCompany.toString(),
                          //       user.userState.data!.defBransh.toString(),
                          //       user.userState.data!.userID.toString(),
                          //     );
                          //     await localData.fillPosPrices(
                          //       user.userState.data!.defCompany.toString(),
                          //       user.userState.data!.defBransh.toString(),
                          //       user.userState.data!.userID.toString(),
                          //     );
                          //     await localData.fillSCTblItemPrices(
                          //       user.userState.data!.defCompany.toString(),
                          //       user.userState.data!.defBransh.toString(),
                          //       user.userState.data!.userID.toString(),
                          //     );
                          //     await localData.fillSCTblItemStocks(
                          //       user.userState.data!.defCompany.toString(),
                          //       user.userState.data!.defBransh.toString(),
                          //       user.userState.data!.userID.toString(),
                          //     );
                          //
                          //
                          //
                          //     // إغلاق حوار التحميل
                          //     Navigator.of(context).pop();
                          //
                          //     // عرض حوار النجاح
                          //     AwesomeDialog(
                          //       context: context,
                          //       width: double.infinity,
                          //       dialogType: DialogType.success,
                          //       animType: AnimType.rightSlide,
                          //       btnCancelColor: const Color(0xffBF4F51),
                          //       btnOkColor: const Color(0xff5D8AA8),
                          //       body: Padding(
                          //         padding: EdgeInsets.only(top: 25),
                          //         child: Text(
                          //           'تم تحديث البيانات بنجاح',
                          //           style: TextStyle(fontSize: 15, fontFamily: "alex", color: Color.fromARGB(255, 83, 82, 82)),
                          //         ),
                          //       ),
                          //       title: '',
                          //       btnOk: TextButton(
                          //         onPressed: () {
                          //           Navigator.of(context).pop();
                          //         },
                          //         style: TextButton.styleFrom(
                          //           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                          //           foregroundColor: Colors.white,
                          //           padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                          //           backgroundColor: Color(0xff00957b),
                          //         ),
                          //         child: Text(
                          //           "OK",
                          //           style: TextStyle(fontSize: 15.5, fontFamily: "alex", fontWeight: FontWeight.w500),
                          //         ),
                          //       ),
                          //       desc: '',
                          //       btnOkOnPress: () {},
                          //     ).show();
                          //   } catch (e) {
                          //     // إغلاق حوار التحميل في حالة حدوث خطأ
                          //     Navigator.of(context).pop();
                          //
                          //     // عرض حوار الخطأ
                          //     AwesomeDialog(
                          //       context: context,
                          //       width: double.infinity,
                          //       dialogType: DialogType.error,
                          //       animType: AnimType.rightSlide,
                          //       btnCancelColor: const Color(0xffBF4F51),
                          //       btnOkColor: const Color(0xff5D8AA8),
                          //       body: Padding(
                          //         padding: EdgeInsets.only(top: 25),
                          //         child: Text(
                          //           'لم يتم تحديث البيانات يوجد خطا',
                          //           style: TextStyle(fontSize: 15, fontFamily: "alex", color: Color.fromARGB(255, 83, 82, 82)),
                          //         ),
                          //       ),
                          //       title: '',
                          //       btnOk: TextButton(
                          //         onPressed: () {
                          //           Navigator.of(context).pop();
                          //         },
                          //         style: TextButton.styleFrom(
                          //           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                          //           foregroundColor: Colors.white,
                          //           padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                          //           backgroundColor: Color(0xffBF4F51),
                          //         ),
                          //         child: Text(
                          //           "OK",
                          //           style: TextStyle(fontSize: 15.5, fontFamily: "alex", fontWeight: FontWeight.w500),
                          //         ),
                          //       ),
                          //       desc: '',
                          //       btnOkOnPress: () {},
                          //     ).show();
                          //   }
                          // }
                        } else {
                          AwesomeDialog(
                            context: context,
                            width: double.infinity,
                            dialogType: DialogType.error,
                            animType: AnimType.rightSlide,
                            btnCancelColor: const Color(0xffBF4F51),
                            btnOkColor: const Color(0xff5D8AA8),
                            body: Padding(
                              padding: EdgeInsets.only(top: 25),
                              child: Text(
                                'من فضلك تاكد من الاتصال بالانترنت',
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
                                    vertical: 8, horizontal: 16), // حجم أصغر
                                backgroundColor: Color(0xffBF4F51), // لون النص
                              ),
                              child: Text(
                                "OK",
                                style: TextStyle(
                                    fontSize: 15.5,
                                    fontFamily: "alex",
                                    fontWeight: FontWeight.w500), // حجم خط أصغر
                              ),
                            ),
                            desc: '',
                            btnOkOnPress: () {},
                          ).show();
                        }
                      }),
                ],
              ),
              body: Container(
                  decoration: BoxDecoration(
                      color: Colors.white60,
                      borderRadius: BorderRadius.circular(5)),
                  padding: EdgeInsets.all(5),
                  margin: EdgeInsets.all(0),
                  child: GridView.builder(
                    shrinkWrap: true,
                    itemCount: icons.length,
                    itemBuilder: (context, index) => buildGridProduct(
                      context,
                      title: titlePages[index],
                      icons: icons[index],
                      screens: screens[index],
                    ),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 2.0,
                        mainAxisSpacing: 2.0,
                        childAspectRatio: 1.1),
                  )

                  //   child: GridView.count(
                  //   crossAxisCount: 2,
                  //   shrinkWrap: true,
                  //   physics: const NeverScrollableScrollPhysics(),
                  //   mainAxisSpacing: 1.0,
                  //   crossAxisSpacing: 1.0,
                  //   childAspectRatio: 1,
                  //   children: List.generate(
                  //     icons.length,
                  //         (index) =>
                  //         buildGridProduct(
                  //           context,
                  //           title: titlePages[index],
                  //           icons: icons[index],
                  //           screens: screens[index],
                  //         ),
                  //   ),
                  // ),
                  ),
              drawer: Theme(
                  data: Theme.of(context).copyWith(
                    iconTheme: const IconThemeData(color: Colors.black54),
                    canvasColor: AppColor.liteBlack.withOpacity(.5),
                  ),
                  child: const dr.NavigationDrawer()),
            );
          },
        ),
      ),
    );
  }

  Widget buildGridProduct(
    context, {
    String? title,
    required String icons,
    int? screens,
  }) =>
      InkWell(
        onTap: ({
          int index = 0,
        }) {
          switch (screens) {
            case 0:
              AppNavigator.navigateTo(context, const AddInvoiceScreen());
              break;

            case 1:
              AppNavigator.navigateTo(context, const DealersPage());
              break;
            case 2:
              AppNavigator.navigateTo(context, boxBalanceScreen());
              break;
            case 3:
              AppNavigator.navigateTo(context, const addExpenseScreen());
              break;
            case 4:
              // AwesomeDialog(
              //   context: context,
              //   width: double.infinity,
              //   dialogType: DialogType.error,
              //   animType: AnimType.rightSlide,
              //   btnCancelColor: const Color(0xffBF4F51),
              //   btnOkColor: const Color(0xff5D8AA8),
              //   body: Padding(
              //     padding: EdgeInsets.only(top: 25, bottom: 5),
              //     child: Text(
              //       'عملينا العزيز هذا القسم في حالة التطوير',
              //       style: TextStyle(
              //           fontSize: 14.5,
              //           fontFamily: "alex",
              //           color: Color.fromARGB(255, 83, 82, 82)),
              //     ),
              //   ),
              //   title: '',
              //   btnOk: TextButton(
              //     onPressed: () {
              //       Navigator.of(context).pop();
              //     },
              //     style: TextButton.styleFrom(
              //       shape: RoundedRectangleBorder(
              //           borderRadius: BorderRadius.circular(5)),
              //       foregroundColor: Colors.white,
              //       padding: EdgeInsets.symmetric(
              //           vertical: 8, horizontal: 16), // حجم أصغر
              //       backgroundColor: Color(0xffBF4F51), // لون النص
              //     ),
              //     child: Text(
              //       "OK",
              //       style: TextStyle(
              //           fontSize: 14.5,
              //           fontFamily: "alex",
              //           fontWeight: FontWeight.w500), // حجم خط أصغر
              //     ),
              //   ),
              //   desc: '',
              //   btnOkOnPress: () {},
              // ).show();
              AppNavigator.navigateTo(context, ReturnInvoiceScreen());
              break;
            case 5:
              /*AwesomeDialog(
                context: context,
                width: double.infinity,
                dialogType: DialogType.error,
                animType: AnimType.rightSlide,
                btnCancelColor: const Color(0xffBF4F51),
                btnOkColor: const Color(0xff5D8AA8),
                body: Padding(
                  padding: EdgeInsets.only(top: 25, bottom: 5),
                  child: Text(
                    'عملينا العزيز هذا القسم في حالة التطوير',
                    style: TextStyle(
                        fontSize: 14.5,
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
                        vertical: 8, horizontal: 16), // حجم أصغر
                    backgroundColor: Color(0xffBF4F51), // لون النص
                  ),
                  child: Text(
                    "OK",
                    style: TextStyle(
                        fontSize: 14.5,
                        fontFamily: "alex",
                        fontWeight: FontWeight.w500), // حجم خط أصغر
                  ),
                ),
                desc: '',
                btnOkOnPress: () {},
              ).show();*/
              AppNavigator.navigateTo(context, SalesDataOnline());

              break;
            case 6:
              AppNavigator.navigateTo(context, const addTransScreen());
              break;
            case 7:
              AppNavigator.navigateTo(context, const priceOrderPage());
              break;
            case 8:
              AppNavigator.navigateTo(context, const OrderScreen());
              break;
            case 9:
              AppNavigator.navigateTo(context, const SalesDataOnline1());
              break;

          }
        },
        child: itemCardDesign(
          image: Image.asset(icons),
          title: title,
        ),
      );
}
