// ignore_for_file: file_names

class UserModel {
  int userID;
  bool userLang;
  int defBransh;
  int defCompany;
  String storNameArabic;
  String companyNameArabic;
  bool stockingAnnual;
  int groupID;
  bool groupActive;
  String groupCaption;
  bool active;
  String userName;
  String userPassword;
  String companyNameAr;
  String companyNameEn;
  String companyTel;
  String companyFax;
  Null empID;
  bool incomeState;
  String quantityDigit;
  String priceDigit;
  String oldDesign;
  bool prmAddClient;
  bool prmRptClientData;
  bool prmRptClientBalance;
  bool prmAddSales;
  bool prmAddReturnSales;
  bool prmChangeSalesPrice;
  bool prmDeferredSales;
  bool prmPayMoney;
  bool prmReceiveMoney;
  bool prmPriceOrders;
  bool prmEditSales;
  bool prmDeleteSales;
  bool prmPrintSales;
  bool prmSearchSales;
  bool prmAllowItemDiscount;
  bool prmAddDisbursementGoods;
  String posMobileUpdateDate;


 // all in sql
  UserModel({
    required this.userID,
    required this.userLang,
    required this.defBransh,
    required this.defCompany,
    required this.storNameArabic,
    required this.companyNameArabic,
    required this.stockingAnnual,
    required this.groupID,
    required this.groupActive,
    required this.groupCaption,
    required this.active,
    required this.userName,
    required this.userPassword,
    required this.companyNameAr,
    required this.companyNameEn,
    required this.companyTel,
    required this.companyFax,
    required this.empID,
    required this.incomeState,
    required this.quantityDigit,
    required this.priceDigit,
    required this.oldDesign,
    required this.prmAddClient,
    required this.prmRptClientData,
    required this.prmRptClientBalance,
    required this.prmAddSales,
    required this.prmAddReturnSales,
    required this.prmChangeSalesPrice,
    required this.prmDeferredSales,
    required this.prmPayMoney,
    required this.prmReceiveMoney,
    required this.prmPriceOrders,
    required this.prmEditSales,
    required this.prmDeleteSales,
    required this.prmPrintSales,
    required this.prmSearchSales,
    required this.prmAllowItemDiscount,
    required this.prmAddDisbursementGoods,
    required this.posMobileUpdateDate,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
        userID: json['User_ID'],
        userLang: json['UserLang'],
        defBransh: json['DefBransh'],
        defCompany: json['DefCompany']??"",
        storNameArabic: json['StorNameArabic']??"",
        companyNameArabic: json['CompanyNameArabic']??"",
        stockingAnnual: json['StockingAnnual'],
        groupID: json['Group_ID'],
        groupActive: json['Group_Active'],
        groupCaption: json['Group_Caption'],
        active: json['Active'],
        userName: json['User_Name'],
        userPassword: json['User_Password'],
        companyNameAr: json['CompanyNameAr'],
        companyNameEn: json['CompanyNameEn'],
        companyTel: json['CompanyTel'],
        companyFax: json['CompanyFax'],
        empID: json['EmpID'],
        incomeState: json['IncomeState'],
        quantityDigit: json['QuantityDigit'],
        priceDigit: json['PriceDigit'],
        oldDesign: json['OldDesign'],
        prmAddClient: json['PrmAddClient'] == "1" ? true : false,
        prmRptClientData: json['PrmRptClientData'] == "1" ? true : false,
        prmRptClientBalance: json['PrmRptClientBalance'] == "1" ? true : false,
        prmAddSales: json['PrmAddSales'] == "1" ? true : false,
        prmAddReturnSales: json['PrmAddReturnSales'] == "1" ? true : false,
        prmChangeSalesPrice: json['PrmChangeSalesPrice'] == "1" ? true : false,
        prmDeferredSales: json['PrmDeferredSales'] == "1" ? true : false,
        prmPayMoney: json['PrmPayMoney'] == "1" ? true : false,
        prmReceiveMoney: json['PrmReceiveMoney'] == "1" ? true : false,
        prmPriceOrders: json['PrmPriceOrders'] == "1" ? true : false,
       prmEditSales: json['PrmEditSales'] == "1" ? true : false,
       prmDeleteSales: json['PrmDeleteSales'] == "1" ? true : false,
       prmPrintSales: json['PrmPrintSales'] == "1" ? true : false,
       prmSearchSales: json['PrmSearchSales'] == "1" ? true : false,
       prmAllowItemDiscount: json['PrmAllowItemDiscount'] == "1" ? true : false,
       prmAddDisbursementGoods: json['PrmAddDisbursementGoods'] == "1" ? true : false,
       posMobileUpdateDate: json['POSMobileUpdateDate'] ?? '',
        
        );
        
  }
  Map<String, dynamic> toMap() {
    return {
      'userID': userID,
      'userLang': userLang,
      'defBransh': defBransh,
      'defCompany': defCompany,
      'storNameArabic': storNameArabic,
      'companyNameArabic': companyNameArabic,
      'stockingAnnual': stockingAnnual,
      'groupID': groupID,
      'groupActive': groupActive,
      'groupCaption': groupCaption,
      'active': active,
      'userName': userName,
      'userPassword': userPassword,
      'companyNameAr': companyNameAr,
      'companyNameEn': companyNameEn,
      'companyTel': companyTel,
      'companyFax': companyFax,
      'empID': empID,
      'incomeState': incomeState,
      'quantityDigit': quantityDigit,
      'priceDigit': priceDigit,
      'oldDesign': oldDesign,
      'prmAddClient': prmAddClient,
      'prmRptClientData': prmRptClientData,
      'prmRptClientBalance': prmRptClientBalance,
      'prmAddSales': prmAddSales,
      'prmAddReturnSales': prmAddReturnSales,
      'prmChangeSalesPrice': prmChangeSalesPrice,
      'prmDeferredSales': prmDeferredSales,
      'prmPayMoney': prmPayMoney,
      'prmReceiveMoney': prmReceiveMoney,
      'PrmPriceOrders':prmPriceOrders,
      'PrmEditSales':prmEditSales,
      'PrmDeleteSales':prmDeleteSales,
      'PrmPrintSales':prmPrintSales,
      'PrmSearchSales':prmSearchSales,
      'prmAllowItemDiscount': prmAllowItemDiscount,
      'prmAddDisbursementGoods': prmAddDisbursementGoods,
      'posMobileUpdateDate': posMobileUpdateDate,
    };
  }
}
