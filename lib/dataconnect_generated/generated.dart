library dataconnect_generated;
import 'package:firebase_data_connect/firebase_data_connect.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';

part 'create_report.dart';

part 'get_report.dart';

part 'update_report.dart';

part 'list_reports.dart';







class ExampleConnector {
  
  
  CreateReportVariablesBuilder createReport ({required String title, required String status, required Timestamp createdAt, required String authorId, }) {
    return CreateReportVariablesBuilder(dataConnect, title: title,status: status,createdAt: createdAt,authorId: authorId,);
  }
  
  
  GetReportVariablesBuilder getReport ({required String id, }) {
    return GetReportVariablesBuilder(dataConnect, id: id,);
  }
  
  
  UpdateReportVariablesBuilder updateReport ({required String id, }) {
    return UpdateReportVariablesBuilder(dataConnect, id: id,);
  }
  
  
  ListReportsVariablesBuilder listReports () {
    return ListReportsVariablesBuilder(dataConnect, );
  }
  

  static ConnectorConfig connectorConfig = ConnectorConfig(
    'us-east4',
    'example',
    'goreport',
  );

  ExampleConnector({required this.dataConnect});
  static ExampleConnector get instance {
    return ExampleConnector(
        dataConnect: FirebaseDataConnect.instanceFor(
            connectorConfig: connectorConfig,
            sdkType: CallerSDKType.generated));
  }

  FirebaseDataConnect dataConnect;
}
