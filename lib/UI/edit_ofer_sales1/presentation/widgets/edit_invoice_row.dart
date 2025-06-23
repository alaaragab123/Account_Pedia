import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tblsales_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/sc_tblitems_model.dart';
import 'package:pediaPOS/core/utils/functions/addToListItemInvoice.dart';
import 'package:pediaPOS/core/utils/network/sqlite.dart';
import 'package:tafqit/tafqit.dart';

import '../../../../Globals/GlobalVariables.dart';
import 'edit_invoice_payment_details_awsomedialog.dart';

 class ItemName extends StatefulWidget{
  const ItemName({super.key});

  @override
  State<StatefulWidget> createState() {
    return ItemNameState();
  }

}

class ItemNameState extends State<ItemName>{
  double netTot = 0;
  var tafqit = Tafqit();

  Future<void> calc() async {
    GlobalVariables.hdrPriceOrder[0].qnt = 0;
    netTot = 0;
    for (var i = 0; i < GlobalVariables.dtlPriceOrder.length; i++) {
      GlobalVariables.dtlPriceOrder[i].recId = i + 1;
      GlobalVariables.hdrPriceOrder[0].qnt += GlobalVariables.dtlPriceOrder[i].quantity;
      GlobalVariables.dtlPriceOrder[i].totalCost = GlobalVariables.dtlPriceOrder[i].itemCost *
          GlobalVariables.dtlPriceOrder[i].quantity *
          GlobalVariables.dtlPriceOrder[i].convParm;
      GlobalVariables.dtlPriceOrder[i].totalPrice =
          GlobalVariables.dtlPriceOrder[i].itemPrice * GlobalVariables.dtlPriceOrder[i].quantity;
      GlobalVariables.dtl[i].taxDtlval1 = ((GlobalVariables.dtlPriceOrder[i].totalPrice -
          (GlobalVariables.dtlPriceOrder[i].totalPrice *
              GlobalVariables.dtl[i].discPDtl /
              100) +
          GlobalVariables.dtl[i].totAddDtl -
          ((GlobalVariables.dtl[i].totalPrice -
              (GlobalVariables.dtl[i].totalPrice *
                  GlobalVariables.dtl[i].discPDtl /
                  100) +
              GlobalVariables.dtl[i].totAddDtl) *
              GlobalVariables.dtl[i].discPDtl2 /
              100) +
          GlobalVariables.dtl[i].totAddDtl2 -
          ((GlobalVariables.dtl[i].totalPrice -
              (GlobalVariables.dtl[i].totalPrice *
                  GlobalVariables.dtl[i].discPDtl /
                  100) +
              GlobalVariables.dtl[i].totAddDtl -
              ((GlobalVariables.dtl[i].totalPrice -
                  (GlobalVariables.dtl[i].totalPrice *
                      GlobalVariables.dtl[i].discPDtl /
                      100) +
                  GlobalVariables.dtl[i].totAddDtl) *
                  GlobalVariables.dtl[i].discPDtl2 /
                  100) +
              GlobalVariables.dtl[i].totAddDtl2) *
              GlobalVariables.dtl[i].discPDtl3 /
              100) -
          GlobalVariables.dtl[i].discvDtl -
          GlobalVariables.dtl[i].totDiscDtl +
          GlobalVariables.dtl[i].totAddDtl3) *
          (GlobalVariables.dtl[i].taxDtl1 / 100));

      GlobalVariables.dtl[i].taxDtlval2 = ((GlobalVariables.dtl[i].totalPrice -
          (GlobalVariables.dtl[i].totalPrice *
              GlobalVariables.dtl[i].discPDtl /
              100) +
          GlobalVariables.dtl[i].totAddDtl -
          ((GlobalVariables.dtl[i].totalPrice -
              (GlobalVariables.dtl[i].totalPrice *
                  GlobalVariables.dtl[i].discPDtl /
                  100) +
              GlobalVariables.dtl[i].totAddDtl) *
              GlobalVariables.dtl[i].discPDtl2 /
              100) +
          GlobalVariables.dtl[i].totAddDtl2 -
          ((GlobalVariables.dtl[i].totalPrice -
              (GlobalVariables.dtl[i].totalPrice *
                  GlobalVariables.dtl[i].discPDtl /
                  100) +
              GlobalVariables.dtl[i].totAddDtl -
              ((GlobalVariables.dtl[i].totalPrice -
                  (GlobalVariables.dtl[i].totalPrice *
                      GlobalVariables.dtl[i].discPDtl /
                      100) +
                  GlobalVariables.dtl[i].totAddDtl) *
                  GlobalVariables.dtl[i].discPDtl2 /
                  100) +
              GlobalVariables.dtl[i].totAddDtl2) *
              GlobalVariables.dtl[i].discPDtl3 /
              100) -
          GlobalVariables.dtl[i].discvDtl -
          GlobalVariables.dtl[i].totDiscDtl +
          GlobalVariables.dtl[i].totAddDtl3) *
          (GlobalVariables.dtl[i].taxDtl2 / 100));

      GlobalVariables.dtl[i].taxDtlval3 = ((((GlobalVariables.dtl[i].totalPrice -
          (GlobalVariables.dtl[i].totalPrice *
              GlobalVariables.dtl[i].discPDtl /
              100) +
          GlobalVariables.dtl[i].totAddDtl -
          ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl) *
              GlobalVariables.dtl[i].discPDtl2 /
              100) +
          GlobalVariables.dtl[i].totAddDtl2 -
          ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl - ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl) * GlobalVariables.dtl[i].discPDtl2 / 100) + GlobalVariables.dtl[i].totAddDtl2) *
              GlobalVariables.dtl[i].discPDtl3 /
              100) -
          GlobalVariables.dtl[i].discvDtl -
          GlobalVariables.dtl[i].totDiscDtl +
          GlobalVariables.dtl[i].totAddDtl3) +
          ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl - ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl) + GlobalVariables.dtl[i].discPDtl2 / 100) + GlobalVariables.dtl[i].totAddDtl2 - ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl - ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl) * GlobalVariables.dtl[i].discPDtl2 / 100) + GlobalVariables.dtl[i].totAddDtl2) * GlobalVariables.dtl[i].discPDtl3 / 100) - GlobalVariables.dtl[i].discvDtl - GlobalVariables.dtl[i].totDiscDtl + GlobalVariables.dtl[i].totAddDtl3) *
              (GlobalVariables.dtl[i].taxDtl1 / 100))) +
          (((GlobalVariables.dtl[i].totalPrice -
              (GlobalVariables.dtl[i].totalPrice *
                  GlobalVariables.dtl[i].discPDtl /
                  100) +
              GlobalVariables.dtl[i].totAddDtl -
              ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl) *
                  GlobalVariables.dtl[i].discPDtl2 /
                  100) +
              GlobalVariables.dtl[i].totAddDtl2 -
              ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl - ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl) * GlobalVariables.dtl[i].discPDtl2 / 100) + GlobalVariables.dtl[i].totAddDtl2) *
                  GlobalVariables.dtl[i].discPDtl3 /
                  100) -
              GlobalVariables.dtl[i].discvDtl -
              GlobalVariables.dtl[i].totDiscDtl +
              GlobalVariables.dtl[i].totAddDtl3) +
              ((GlobalVariables.dtl[i].totalPrice -
                  (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) +
                  GlobalVariables.dtl[i].totAddDtl -
                  ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl) * GlobalVariables.dtl[i].discPDtl2 / 100) +
                  GlobalVariables.dtl[i].totAddDtl2 -
                  ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl - ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl) * GlobalVariables.dtl[i].discPDtl2 / 100) + GlobalVariables.dtl[i].totAddDtl2) * GlobalVariables.dtl[i].discPDtl3 / 100) -
                  GlobalVariables.dtl[i].discvDtl -
                  GlobalVariables.dtl[i].totDiscDtl +
                  GlobalVariables.dtl[i].totAddDtl3) *
                  (GlobalVariables.dtl[i].taxDtl1 / 100))))) *
          (GlobalVariables.dtl[i].taxDtl3 / 100));

      GlobalVariables.dtl[i].netPrice = GlobalVariables.dtl[i].totalPrice -
          (GlobalVariables.dtl[i].totalPrice *
              GlobalVariables.dtl[i].discPDtl /
              100) +
          GlobalVariables.dtl[i].totAddDtl -
          ((GlobalVariables.dtl[i].totalPrice -
              (GlobalVariables.dtl[i].totalPrice *
                  GlobalVariables.dtl[i].discPDtl /
                  100) +
              GlobalVariables.dtl[i].totAddDtl) *
              GlobalVariables.dtl[i].discPDtl2 /
              100) +
          GlobalVariables.dtl[i].totAddDtl2 -
          ((GlobalVariables.dtl[i].totalPrice -
              (GlobalVariables.dtl[i].totalPrice *
                  GlobalVariables.dtl[i].discPDtl /
                  100) +
              GlobalVariables.dtl[i].totAddDtl -
              ((GlobalVariables.dtl[i].totalPrice -
                  (GlobalVariables.dtl[i].totalPrice *
                      GlobalVariables.dtl[i].discPDtl /
                      100) +
                  GlobalVariables.dtl[i].totAddDtl) *
                  GlobalVariables.dtl[i].discPDtl2 /
                  100) +
              GlobalVariables.dtl[i].totAddDtl2) *
              GlobalVariables.dtl[i].discPDtl3 /
              100) -
          GlobalVariables.dtl[i].discvDtl -
          //  GlobalVariables.dtl[i].totDiscDtl +
          GlobalVariables.dtl[i].totAddDtl3 +
          GlobalVariables.dtl[i].taxDtlval1 -
          GlobalVariables.dtl[i].taxDtlval2 +
          GlobalVariables.dtl[i].taxDtlval3;

      netTot += GlobalVariables.dtl[i].totalPrice;
    }
    double totItemDisc = 0;
    for (var i = 0; i < GlobalVariables.dtl.length; i++) {
      GlobalVariables.dtl[i].totDiscDtl =
          ((GlobalVariables.dtl[i].discPDtl * netTot) / 100) +
              GlobalVariables.dtl[i].discvDtl;
      totItemDisc += GlobalVariables.dtl[i].totDiscDtl;
    }
    GlobalVariables.hdr[0].totItemDisc = totItemDisc;
    if (GlobalVariables.hdr.isEmpty) {
      GlobalVariables.hdr.add(PosTblSalesModel(
          serialIdSqlite: await SQLiteDbProvider.db.getMaxCode(2)));
    }
    GlobalVariables.hdr[0].docTotal = netTot;
    GlobalVariables.hdr[0].docNetPrice =
        (netTot - (netTot * GlobalVariables.hdr[0].discP / 100)) - totItemDisc;
    int x = GlobalVariables.hdr[0].docNetPrice.toInt();
    int? y = int.tryParse(GlobalVariables.hdr[0].docNetPrice
        .toStringAsFixed(2)
        .split('.')[1]) ??
        0;
    GlobalVariables.hdr[0].tafqeet = tafqit.tafqitNumberWithParts(
        listOfNumberAndParts: [x, y],
        tafqitUnitCode: TafqitUnitCode.egyptianPound)!;
  }

  @override
  Widget build(BuildContext context) {
   return Row(
     children: [
       SizedBox(width: 10,),
       Expanded(
         flex: 5,
           child: TypeAheadField<SCTblItemsModel>(
               hideOnEmpty: true,
               hideOnSelect: true,
               hideWithKeyboard: true,
               controller: controlerItemName,
               suggestionsCallback: (pattern) async {
                 if (pattern.length > 1) {
                   return await SQLiteDbProvider.db
                       .getItemByName(pattern);
                 } else {
                   return [];
                 }
               },
               builder: (context, controller, focusNode) {
                 return TextFormField(
                     textDirection: TextDirection.rtl,
                     controller: controller,
                     focusNode: focusNode,
                     autofocus: false,
                     textAlign: TextAlign.right,
                     style: TextStyle(fontSize: 14),

                     decoration: const InputDecoration(

                         enabledBorder: OutlineInputBorder(
                             borderSide: BorderSide(color: Color(0xff415769),width: 0.5)

                         ),
                         focusedBorder: OutlineInputBorder(
                             borderSide: BorderSide(color: Color(0xff415769),width: 0.5)

                         ),
                         isCollapsed: true,
                         contentPadding: EdgeInsets.symmetric(vertical: 12,horizontal: 10),

                         hintText: 'اسم الصنف',
                         hintStyle: TextStyle(fontSize: 14,color: Colors.black54)
                     ));
               },
               itemBuilder: (context, item) {
                 final x = item;
                 return ClipRRect(
                   borderRadius: BorderRadius.circular(0),
                   child: ListTile(
                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                     title: Text(
                       style: TextStyle(fontSize: 14,color: Colors.black87,fontFamily: "alex"),
                       x.itemName,
                       overflow: TextOverflow.ellipsis,

                     ),
                   ),
                 );
               },
               onSelected: (item) async {
                 //   addItemOrIncrementQuantityManual(item);
                 int index = GlobalVariables.dtl.indexWhere((product) => product.itemId == item.itemID);

                 if (index != -1) {
                   // If the item exists, increment its quantity
                   setState(() {
                     GlobalVariables.dtl[index].quantity += 1;
                     calc();
                   });

                 } else {
                   // If the item does not exist, add it to the list with quantity 1
                   await  addItemToGrid(item);
                 }
                 //     addItemToGrid(item);
               }),

       ),
       Expanded(
         flex: 1,
           child: Payment(),
       ),
     ],
   );
  }


}