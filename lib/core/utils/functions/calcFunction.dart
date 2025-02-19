// // ignore_for_file: file_names

// import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tblsales_model.dart';
// import 'package:pediaPOS/Globals/GlobalVariables.dart';
// import 'package:pediaPOS/core/utils/network/sqlite.dart';
// import 'package:tafqit/tafqit.dart';

// Future<void> calc() async {
//   double netTot = 0;
//   var tafqit = Tafqit();
//   GlobalVariables.hdr[0].qnt = 0;
//   netTot = 0;
//   for (var i = 0; i < GlobalVariables.dtl.length; i++) {
//     GlobalVariables.dtl[i].recId = i + 1;
//     GlobalVariables.hdr[0].qnt += GlobalVariables.dtl[i].quantity;
//     GlobalVariables.dtl[i].totalCost = GlobalVariables.dtl[i].itemCost *
//         GlobalVariables.dtl[i].quantity *
//         GlobalVariables.dtl[i].convParm;
//     GlobalVariables.dtl[i].totalPrice =
//         GlobalVariables.dtl[i].itemPrice * GlobalVariables.dtl[i].quantity;
//     GlobalVariables.dtl[i].taxDtlval1 = ((GlobalVariables.dtl[i].totalPrice -
//             (GlobalVariables.dtl[i].totalPrice *
//                 GlobalVariables.dtl[i].discPDtl /
//                 100) +
//             GlobalVariables.dtl[i].totAddDtl -
//             ((GlobalVariables.dtl[i].totalPrice -
//                     (GlobalVariables.dtl[i].totalPrice *
//                         GlobalVariables.dtl[i].discPDtl /
//                         100) +
//                     GlobalVariables.dtl[i].totAddDtl) *
//                 GlobalVariables.dtl[i].discPDtl2 /
//                 100) +
//             GlobalVariables.dtl[i].totAddDtl2 -
//             ((GlobalVariables.dtl[i].totalPrice -
//                     (GlobalVariables.dtl[i].totalPrice *
//                         GlobalVariables.dtl[i].discPDtl /
//                         100) +
//                     GlobalVariables.dtl[i].totAddDtl -
//                     ((GlobalVariables.dtl[i].totalPrice -
//                             (GlobalVariables.dtl[i].totalPrice *
//                                 GlobalVariables.dtl[i].discPDtl /
//                                 100) +
//                             GlobalVariables.dtl[i].totAddDtl) *
//                         GlobalVariables.dtl[i].discPDtl2 /
//                         100) +
//                     GlobalVariables.dtl[i].totAddDtl2) *
//                 GlobalVariables.dtl[i].discPDtl3 /
//                 100) -
//             GlobalVariables.dtl[i].discvDtl -
//             GlobalVariables.dtl[i].totDiscDtl +
//             GlobalVariables.dtl[i].totAddDtl3) *
//         (GlobalVariables.dtl[i].taxDtl1 / 100));

//     GlobalVariables.dtl[i].taxDtlval2 = ((GlobalVariables.dtl[i].totalPrice -
//             (GlobalVariables.dtl[i].totalPrice *
//                 GlobalVariables.dtl[i].discPDtl /
//                 100) +
//             GlobalVariables.dtl[i].totAddDtl -
//             ((GlobalVariables.dtl[i].totalPrice -
//                     (GlobalVariables.dtl[i].totalPrice *
//                         GlobalVariables.dtl[i].discPDtl /
//                         100) +
//                     GlobalVariables.dtl[i].totAddDtl) *
//                 GlobalVariables.dtl[i].discPDtl2 /
//                 100) +
//             GlobalVariables.dtl[i].totAddDtl2 -
//             ((GlobalVariables.dtl[i].totalPrice -
//                     (GlobalVariables.dtl[i].totalPrice *
//                         GlobalVariables.dtl[i].discPDtl /
//                         100) +
//                     GlobalVariables.dtl[i].totAddDtl -
//                     ((GlobalVariables.dtl[i].totalPrice -
//                             (GlobalVariables.dtl[i].totalPrice *
//                                 GlobalVariables.dtl[i].discPDtl /
//                                 100) +
//                             GlobalVariables.dtl[i].totAddDtl) *
//                         GlobalVariables.dtl[i].discPDtl2 /
//                         100) +
//                     GlobalVariables.dtl[i].totAddDtl2) *
//                 GlobalVariables.dtl[i].discPDtl3 /
//                 100) -
//             GlobalVariables.dtl[i].discvDtl -
//             GlobalVariables.dtl[i].totDiscDtl +
//             GlobalVariables.dtl[i].totAddDtl3) *
//         (GlobalVariables.dtl[i].taxDtl2 / 100));

//     GlobalVariables.dtl[i].taxDtlval3 = ((((GlobalVariables.dtl[i].totalPrice -
//                     (GlobalVariables.dtl[i].totalPrice *
//                         GlobalVariables.dtl[i].discPDtl /
//                         100) +
//                     GlobalVariables.dtl[i].totAddDtl -
//                     ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl) *
//                         GlobalVariables.dtl[i].discPDtl2 /
//                         100) +
//                     GlobalVariables.dtl[i].totAddDtl2 -
//                     ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl - ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl) * GlobalVariables.dtl[i].discPDtl2 / 100) + GlobalVariables.dtl[i].totAddDtl2) *
//                         GlobalVariables.dtl[i].discPDtl3 /
//                         100) -
//                     GlobalVariables.dtl[i].discvDtl -
//                     GlobalVariables.dtl[i].totDiscDtl +
//                     GlobalVariables.dtl[i].totAddDtl3) +
//                 ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl - ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl) + GlobalVariables.dtl[i].discPDtl2 / 100) + GlobalVariables.dtl[i].totAddDtl2 - ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl - ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl) * GlobalVariables.dtl[i].discPDtl2 / 100) + GlobalVariables.dtl[i].totAddDtl2) * GlobalVariables.dtl[i].discPDtl3 / 100) - GlobalVariables.dtl[i].discvDtl - GlobalVariables.dtl[i].totDiscDtl + GlobalVariables.dtl[i].totAddDtl3) *
//                     (GlobalVariables.dtl[i].taxDtl1 / 100))) +
//             (((GlobalVariables.dtl[i].totalPrice -
//                     (GlobalVariables.dtl[i].totalPrice *
//                         GlobalVariables.dtl[i].discPDtl /
//                         100) +
//                     GlobalVariables.dtl[i].totAddDtl -
//                     ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl) *
//                         GlobalVariables.dtl[i].discPDtl2 /
//                         100) +
//                     GlobalVariables.dtl[i].totAddDtl2 -
//                     ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl - ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl) * GlobalVariables.dtl[i].discPDtl2 / 100) + GlobalVariables.dtl[i].totAddDtl2) *
//                         GlobalVariables.dtl[i].discPDtl3 /
//                         100) -
//                     GlobalVariables.dtl[i].discvDtl -
//                     GlobalVariables.dtl[i].totDiscDtl +
//                     GlobalVariables.dtl[i].totAddDtl3) +
//                 ((GlobalVariables.dtl[i].totalPrice -
//                         (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) +
//                         GlobalVariables.dtl[i].totAddDtl -
//                         ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl) * GlobalVariables.dtl[i].discPDtl2 / 100) +
//                         GlobalVariables.dtl[i].totAddDtl2 -
//                         ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl - ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl) * GlobalVariables.dtl[i].discPDtl2 / 100) + GlobalVariables.dtl[i].totAddDtl2) * GlobalVariables.dtl[i].discPDtl3 / 100) -
//                         GlobalVariables.dtl[i].discvDtl -
//                         GlobalVariables.dtl[i].totDiscDtl +
//                         GlobalVariables.dtl[i].totAddDtl3) *
//                     (GlobalVariables.dtl[i].taxDtl1 / 100))))) *
//         (GlobalVariables.dtl[i].taxDtl3 / 100));

//     GlobalVariables.dtl[i].netPrice = GlobalVariables.dtl[i].totalPrice -
//         (GlobalVariables.dtl[i].totalPrice *
//             GlobalVariables.dtl[i].discPDtl /
//             100) +
//         GlobalVariables.dtl[i].totAddDtl -
//         ((GlobalVariables.dtl[i].totalPrice -
//                 (GlobalVariables.dtl[i].totalPrice *
//                     GlobalVariables.dtl[i].discPDtl /
//                     100) +
//                 GlobalVariables.dtl[i].totAddDtl) *
//             GlobalVariables.dtl[i].discPDtl2 /
//             100) +
//         GlobalVariables.dtl[i].totAddDtl2 -
//         ((GlobalVariables.dtl[i].totalPrice -
//                 (GlobalVariables.dtl[i].totalPrice *
//                     GlobalVariables.dtl[i].discPDtl /
//                     100) +
//                 GlobalVariables.dtl[i].totAddDtl -
//                 ((GlobalVariables.dtl[i].totalPrice -
//                         (GlobalVariables.dtl[i].totalPrice *
//                             GlobalVariables.dtl[i].discPDtl /
//                             100) +
//                         GlobalVariables.dtl[i].totAddDtl) *
//                     GlobalVariables.dtl[i].discPDtl2 /
//                     100) +
//                 GlobalVariables.dtl[i].totAddDtl2) *
//             GlobalVariables.dtl[i].discPDtl3 /
//             100) -
//         GlobalVariables.dtl[i].discvDtl -
//         GlobalVariables.dtl[i].totDiscDtl +
//         GlobalVariables.dtl[i].totAddDtl3 +
//         GlobalVariables.dtl[i].taxDtlval1 -
//         GlobalVariables.dtl[i].taxDtlval2 +
//         GlobalVariables.dtl[i].taxDtlval3;
//     netTot += GlobalVariables.dtl[i].netPrice;
//   }
//   if (GlobalVariables.hdr.isEmpty) {
//     GlobalVariables.hdr.add(PosTblSalesModel(
//         serialIdSqlite: await SQLiteDbProvider.db.getMaxCode()));
//   }
//   GlobalVariables.hdr[0].docTotal = netTot;
//   GlobalVariables.hdr[0].docNetPrice =
//       netTot - (netTot * GlobalVariables.hdr[0].discP / 100);
//   int x = GlobalVariables.hdr[0].docNetPrice.toInt();
//   int? y = int.tryParse(GlobalVariables.hdr[0].docNetPrice
//           .toStringAsFixed(2)
//           .split('.')[1]) ??
//       0;
//   GlobalVariables.hdr[0].tafqeet = tafqit.tafqitNumberWithParts(
//       listOfNumberAndParts: [x, y],
//       tafqitUnitCode: TafqitUnitCode.egyptianPound)!;
// }
