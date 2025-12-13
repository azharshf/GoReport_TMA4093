part of 'generated.dart';

class CreateReportVariablesBuilder {
  String title;
  String status;
  Timestamp createdAt;
  String authorId;
  Optional<String> _category = Optional.optional(nativeFromJson, nativeToJson);
  Optional<String> _description = Optional.optional(nativeFromJson, nativeToJson);
  Optional<String> _reportData = Optional.optional(nativeFromJson, nativeToJson);
  Optional<Timestamp> _lastEditedAt = Optional.optional((json) => json['lastEditedAt'] = Timestamp.fromJson(json['lastEditedAt']), defaultSerializer);

  final FirebaseDataConnect _dataConnect;  CreateReportVariablesBuilder category(String? t) {
   _category.value = t;
   return this;
  }
  CreateReportVariablesBuilder description(String? t) {
   _description.value = t;
   return this;
  }
  CreateReportVariablesBuilder reportData(String? t) {
   _reportData.value = t;
   return this;
  }
  CreateReportVariablesBuilder lastEditedAt(Timestamp? t) {
   _lastEditedAt.value = t;
   return this;
  }

  CreateReportVariablesBuilder(this._dataConnect, {required  this.title,required  this.status,required  this.createdAt,required  this.authorId,});
  Deserializer<CreateReportData> dataDeserializer = (dynamic json)  => CreateReportData.fromJson(jsonDecode(json));
  Serializer<CreateReportVariables> varsSerializer = (CreateReportVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<CreateReportData, CreateReportVariables>> execute() {
    return ref().execute();
  }

  MutationRef<CreateReportData, CreateReportVariables> ref() {
    CreateReportVariables vars= CreateReportVariables(title: title,status: status,createdAt: createdAt,authorId: authorId,category: _category,description: _description,reportData: _reportData,lastEditedAt: _lastEditedAt,);
    return _dataConnect.mutation("CreateReport", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class CreateReportReportInsert {
  final String id;
  CreateReportReportInsert.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateReportReportInsert otherTyped = other as CreateReportReportInsert;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  CreateReportReportInsert({
    required this.id,
  });
}

@immutable
class CreateReportData {
  final CreateReportReportInsert report_insert;
  CreateReportData.fromJson(dynamic json):
  
  report_insert = CreateReportReportInsert.fromJson(json['report_insert']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateReportData otherTyped = other as CreateReportData;
    return report_insert == otherTyped.report_insert;
    
  }
  @override
  int get hashCode => report_insert.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['report_insert'] = report_insert.toJson();
    return json;
  }

  CreateReportData({
    required this.report_insert,
  });
}

@immutable
class CreateReportVariables {
  final String title;
  final String status;
  final Timestamp createdAt;
  final String authorId;
  late final Optional<String>category;
  late final Optional<String>description;
  late final Optional<String>reportData;
  late final Optional<Timestamp>lastEditedAt;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  CreateReportVariables.fromJson(Map<String, dynamic> json):
  
  title = nativeFromJson<String>(json['title']),
  status = nativeFromJson<String>(json['status']),
  createdAt = Timestamp.fromJson(json['createdAt']),
  authorId = nativeFromJson<String>(json['authorId']) {
  
  
  
  
  
  
    category = Optional.optional(nativeFromJson, nativeToJson);
    category.value = json['category'] == null ? null : nativeFromJson<String>(json['category']);
  
  
    description = Optional.optional(nativeFromJson, nativeToJson);
    description.value = json['description'] == null ? null : nativeFromJson<String>(json['description']);
  
  
    reportData = Optional.optional(nativeFromJson, nativeToJson);
    reportData.value = json['reportData'] == null ? null : nativeFromJson<String>(json['reportData']);
  
  
    lastEditedAt = Optional.optional((json) => json['lastEditedAt'] = Timestamp.fromJson(json['lastEditedAt']), defaultSerializer);
    lastEditedAt.value = json['lastEditedAt'] == null ? null : Timestamp.fromJson(json['lastEditedAt']);
  
  }
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateReportVariables otherTyped = other as CreateReportVariables;
    return title == otherTyped.title && 
    status == otherTyped.status && 
    createdAt == otherTyped.createdAt && 
    authorId == otherTyped.authorId && 
    category == otherTyped.category && 
    description == otherTyped.description && 
    reportData == otherTyped.reportData && 
    lastEditedAt == otherTyped.lastEditedAt;
    
  }
  @override
  int get hashCode => Object.hashAll([title.hashCode, status.hashCode, createdAt.hashCode, authorId.hashCode, category.hashCode, description.hashCode, reportData.hashCode, lastEditedAt.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['title'] = nativeToJson<String>(title);
    json['status'] = nativeToJson<String>(status);
    json['createdAt'] = createdAt.toJson();
    json['authorId'] = nativeToJson<String>(authorId);
    if(category.state == OptionalState.set) {
      json['category'] = category.toJson();
    }
    if(description.state == OptionalState.set) {
      json['description'] = description.toJson();
    }
    if(reportData.state == OptionalState.set) {
      json['reportData'] = reportData.toJson();
    }
    if(lastEditedAt.state == OptionalState.set) {
      json['lastEditedAt'] = lastEditedAt.toJson();
    }
    return json;
  }

  CreateReportVariables({
    required this.title,
    required this.status,
    required this.createdAt,
    required this.authorId,
    required this.category,
    required this.description,
    required this.reportData,
    required this.lastEditedAt,
  });
}

