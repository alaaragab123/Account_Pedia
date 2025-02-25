import 'dart:convert';

class AgentModel {
  bool agentDirc;
  String agentName;
  int agentType;
  int mainAgentId;
  int companyId;
  int branchID;
  int regionID;
  int userID;
  int boxAcc;
  int glRefID;
  int agentlID;
  int superVID;
  int? vizaID;
  double stockBalance;

  AgentModel(
      {required this.agentDirc,
      required this.agentType,
      required this.agentName,
      required this.mainAgentId,
      required this.companyId,
      required this.branchID,
      required this.regionID,
      required this.userID,
      required this.boxAcc,
      required this.glRefID,
      required this.agentlID,
      required this.superVID,
      required this.vizaID,
      required this.stockBalance});

  AgentModel.fromJson(Map<String, dynamic> json)
      : agentDirc = json['AgentDirc'] == 1 ? true : false,
        agentName = json['AgentName'],
        agentType = json['AgentType'],
        mainAgentId = json['MainAgentId'],
        companyId = json['CompanyId'],
        branchID = json['BranchID'],
        regionID = json['RegionID'],
        userID = json['UserID'],
        boxAcc = json['BoxAcc'],
        glRefID = json['GlRefID'],
        agentlID = json['AgentlID'],
        superVID = json['SuperVID'] ?? 0,
        vizaID = json['VizaID'],
        stockBalance = json['stock_balance'] ?? 0;

  @override
  String toString() {
    return '''
          agentData(
                      agentDirc: $agentDirc,
                      agentType: $agentType,
                      mainAgentId:$mainAgentId,
                      companyId:$companyId,
                      branchID:$branchID,
                      regionID:$regionID,
                      agentname:$agentName
                      userID:$userID,
                      boxAcc:$boxAcc,
                      glRefID:$glRefID,
                      agentlID:$agentlID,
                      superVID:$superVID,
                      vizaID:$vizaID,
                      stockBalance:$stockBalance,
                      )
         ''';
  }
}
