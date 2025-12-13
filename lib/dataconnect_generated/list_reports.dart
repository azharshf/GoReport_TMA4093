part of 'generated.dart';

class ListReportsVariablesBuilder {
  
  final FirebaseDataConnect _dataConnect;
  ListReportsVariablesBuilder(this._dataConnect, );
  Deserializer<ListReportsData> dataDeserializer = (dynamic json)  => ListReportsData.fromJson(jsonDecode(json));
  
  Future<QueryResult<ListReportsData, void>> execute() {
    return ref().execute();
  }

  QueryRef<ListReportsData, void> ref() {
    
    return _dataConnect.query("ListReports", dataDeserializer, emptySerializer, null);
  }
}

@immutable
class ListReportsReports {
  final String id;
  final String title;
  final String status;
  final Timestamp createdAt;
  final ListReportsReportsAuthor? author;
  ListReportsReports.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  title = nativeFromJson<String>(json['title']),
  status = nativeFromJson<String>(json['status']),
  createdAt = Timestamp.fromJson(json['createdAt']),
  author = json['author'] == null ? null : ListReportsReportsAuthor.fromJson(json['author']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListReportsReports otherTyped = other as ListReportsReports;
    return id == otherTyped.id && 
    title == otherTyped.title && 
    status == otherTyped.status && 
    createdAt == otherTyped.createdAt && 
    author == otherTyped.author;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, title.hashCode, status.hashCode, createdAt.hashCode, author.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    json['title'] = nativeToJson<String>(title);
    json['status'] = nativeToJson<String>(status);
    json['createdAt'] = createdAt.toJson();
    if (author != null) {
      json['author'] = author!.toJson();
    }
    return json;
  }

  ListReportsReports({
    required this.id,
    required this.title,
    required this.status,
    required this.createdAt,
    this.author,
  });
}

@immutable
class ListReportsReportsAuthor {
  final String id;
  final String username;
  ListReportsReportsAuthor.fromJson(dynamic json):
  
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

    final ListReportsReportsAuthor otherTyped = other as ListReportsReportsAuthor;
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

  ListReportsReportsAuthor({
    required this.id,
    required this.username,
  });
}

@immutable
class ListReportsData {
  final List<ListReportsReports> reports;
  ListReportsData.fromJson(dynamic json):
  
  reports = (json['reports'] as List<dynamic>)
        .map((e) => ListReportsReports.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListReportsData otherTyped = other as ListReportsData;
    return reports == otherTyped.reports;
    
  }
  @override
  int get hashCode => reports.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['reports'] = reports.map((e) => e.toJson()).toList();
    return json;
  }

  ListReportsData({
    required this.reports,
  });
}

