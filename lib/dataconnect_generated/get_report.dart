part of 'generated.dart';

class GetReportVariablesBuilder {
  String id;

  final FirebaseDataConnect _dataConnect;
  GetReportVariablesBuilder(this._dataConnect, {required  this.id,});
  Deserializer<GetReportData> dataDeserializer = (dynamic json)  => GetReportData.fromJson(jsonDecode(json));
  Serializer<GetReportVariables> varsSerializer = (GetReportVariables vars) => jsonEncode(vars.toJson());
  Future<QueryResult<GetReportData, GetReportVariables>> execute() {
    return ref().execute();
  }

  QueryRef<GetReportData, GetReportVariables> ref() {
    GetReportVariables vars= GetReportVariables(id: id,);
    return _dataConnect.query("GetReport", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class GetReportReport {
  final String id;
  final String title;
  final String status;
  final Timestamp createdAt;
  final GetReportReportAuthor? author;
  final String? category;
  final String? description;
  final String? reportData;
  final Timestamp? lastEditedAt;
  GetReportReport.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  title = nativeFromJson<String>(json['title']),
  status = nativeFromJson<String>(json['status']),
  createdAt = Timestamp.fromJson(json['createdAt']),
  author = json['author'] == null ? null : GetReportReportAuthor.fromJson(json['author']),
  category = json['category'] == null ? null : nativeFromJson<String>(json['category']),
  description = json['description'] == null ? null : nativeFromJson<String>(json['description']),
  reportData = json['reportData'] == null ? null : nativeFromJson<String>(json['reportData']),
  lastEditedAt = json['lastEditedAt'] == null ? null : Timestamp.fromJson(json['lastEditedAt']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetReportReport otherTyped = other as GetReportReport;
    return id == otherTyped.id && 
    title == otherTyped.title && 
    status == otherTyped.status && 
    createdAt == otherTyped.createdAt && 
    author == otherTyped.author && 
    category == otherTyped.category && 
    description == otherTyped.description && 
    reportData == otherTyped.reportData && 
    lastEditedAt == otherTyped.lastEditedAt;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, title.hashCode, status.hashCode, createdAt.hashCode, author.hashCode, category.hashCode, description.hashCode, reportData.hashCode, lastEditedAt.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    json['title'] = nativeToJson<String>(title);
    json['status'] = nativeToJson<String>(status);
    json['createdAt'] = createdAt.toJson();
    if (author != null) {
      json['author'] = author!.toJson();
    }
    if (category != null) {
      json['category'] = nativeToJson<String?>(category);
    }
    if (description != null) {
      json['description'] = nativeToJson<String?>(description);
    }
    if (reportData != null) {
      json['reportData'] = nativeToJson<String?>(reportData);
    }
    if (lastEditedAt != null) {
      json['lastEditedAt'] = lastEditedAt!.toJson();
    }
    return json;
  }

  GetReportReport({
    required this.id,
    required this.title,
    required this.status,
    required this.createdAt,
    this.author,
    this.category,
    this.description,
    this.reportData,
    this.lastEditedAt,
  });
}

@immutable
class GetReportReportAuthor {
  final String id;
  final String username;
  GetReportReportAuthor.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  username = nativeFromJson<String>(json['username']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetReportReportAuthor otherTyped = other as GetReportReportAuthor;
    return id == otherTyped.id && 
    username == otherTyped.username;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, username.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    json['username'] = nativeToJson<String>(username);
    return json;
  }

  GetReportReportAuthor({
    required this.id,
    required this.username,
  });
}

@immutable
class GetReportData {
  final GetReportReport? report;
  GetReportData.fromJson(dynamic json):
  
  report = json['report'] == null ? null : GetReportReport.fromJson(json['report']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetReportData otherTyped = other as GetReportData;
    return report == otherTyped.report;
    
  }
  @override
  int get hashCode => report.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    if (report != null) {
      json['report'] = report!.toJson();
    }
    return json;
  }

  GetReportData({
    this.report,
  });
}

@immutable
class GetReportVariables {
  final String id;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  GetReportVariables.fromJson(Map<String, dynamic> json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetReportVariables otherTyped = other as GetReportVariables;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  GetReportVariables({
    required this.id,
  });
}

