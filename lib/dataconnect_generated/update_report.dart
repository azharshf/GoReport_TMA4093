part of 'generated.dart';

class UpdateReportVariablesBuilder {
  String id;
  Optional<String> _title = Optional.optional(nativeFromJson, nativeToJson);
  Optional<String> _status = Optional.optional(nativeFromJson, nativeToJson);
  Optional<String> _category = Optional.optional(nativeFromJson, nativeToJson);
  Optional<String> _description = Optional.optional(nativeFromJson, nativeToJson);
  Optional<String> _reportData = Optional.optional(nativeFromJson, nativeToJson);
  Optional<Timestamp> _lastEditedAt = Optional.optional((json) => json['lastEditedAt'] = Timestamp.fromJson(json['lastEditedAt']), defaultSerializer);

  final FirebaseDataConnect _dataConnect;  UpdateReportVariablesBuilder title(String? t) {
   _title.value = t;
   return this;
  }
  UpdateReportVariablesBuilder status(String? t) {
   _status.value = t;
   return this;
  }
  UpdateReportVariablesBuilder category(String? t) {
   _category.value = t;
   return this;
  }
  UpdateReportVariablesBuilder description(String? t) {
   _description.value = t;
   return this;
  }
  UpdateReportVariablesBuilder reportData(String? t) {
   _reportData.value = t;
   return this;
  }
  UpdateReportVariablesBuilder lastEditedAt(Timestamp? t) {
   _lastEditedAt.value = t;
   return this;
  }

  UpdateReportVariablesBuilder(this._dataConnect, {required  this.id,});
  Deserializer<UpdateReportData> dataDeserializer = (dynamic json)  => UpdateReportData.fromJson(jsonDecode(json));
  Serializer<UpdateReportVariables> varsSerializer = (UpdateReportVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<UpdateReportData, UpdateReportVariables>> execute() {
    return ref().execute();
  }

  MutationRef<UpdateReportData, UpdateReportVariables> ref() {
    UpdateReportVariables vars= UpdateReportVariables(id: id,title: _title,status: _status,category: _category,description: _description,reportData: _reportData,lastEditedAt: _lastEditedAt,);
    return _dataConnect.mutation("UpdateReport", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class UpdateReportReportUpdate {
  final String id;
  UpdateReportReportUpdate.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final UpdateReportReportUpdate otherTyped = other as UpdateReportReportUpdate;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  UpdateReportReportUpdate({
    required this.id,
  });
}

@immutable
class UpdateReportData {
  final UpdateReportReportUpdate? report_update;
  UpdateReportData.fromJson(dynamic json):
  
  report_update = json['report_update'] == null ? null : UpdateReportReportUpdate.fromJson(json['report_update']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final UpdateReportData otherTyped = other as UpdateReportData;
    return report_update == otherTyped.report_update;
    
  }
  @override
  int get hashCode => report_update.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    if (report_update != null) {
      json['report_update'] = report_update!.toJson();
    }
    return json;
  }

  UpdateReportData({
    this.report_update,
  });
}

@immutable
class UpdateReportVariables {
  final String id;
  late final Optional<String>title;
  late final Optional<String>status;
  late final Optional<String>category;
  late final Optional<String>description;
  late final Optional<String>reportData;
  late final Optional<Timestamp>lastEditedAt;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  UpdateReportVariables.fromJson(Map<String, dynamic> json):
  
  id = nativeFromJson<String>(json['id']) {
  
  
  
    title = Optional.optional(nativeFromJson, nativeToJson);
    title.value = json['title'] == null ? null : nativeFromJson<String>(json['title']);
  
  
    status = Optional.optional(nativeFromJson, nativeToJson);
    status.value = json['status'] == null ? null : nativeFromJson<String>(json['status']);
  
  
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

    final UpdateReportVariables otherTyped = other as UpdateReportVariables;
    return id == otherTyped.id && 
    title == otherTyped.title && 
    status == otherTyped.status && 
    category == otherTyped.category && 
    description == otherTyped.description && 
    reportData == otherTyped.reportData && 
    lastEditedAt == otherTyped.lastEditedAt;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, title.hashCode, status.hashCode, category.hashCode, description.hashCode, reportData.hashCode, lastEditedAt.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    if(title.state == OptionalState.set) {
      json['title'] = title.toJson();
    }
    if(status.state == OptionalState.set) {
      json['status'] = status.toJson();
    }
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

  UpdateReportVariables({
    required this.id,
    required this.title,
    required this.status,
    required this.category,
    required this.description,
    required this.reportData,
    required this.lastEditedAt,
  });
}

