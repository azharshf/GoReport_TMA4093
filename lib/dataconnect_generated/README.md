# dataconnect_generated SDK

## Installation
```sh
flutter pub get firebase_data_connect
flutterfire configure
```
For more information, see [Flutter for Firebase installation documentation](https://firebase.google.com/docs/data-connect/flutter-sdk#use-core).

## Data Connect instance
Each connector creates a static class, with an instance of the `DataConnect` class that can be used to connect to your Data Connect backend and call operations.

### Connecting to the emulator

```dart
String host = 'localhost'; // or your host name
int port = 9399; // or your port number
ExampleConnector.instance.dataConnect.useDataConnectEmulator(host, port);
```

You can also call queries and mutations by using the connector class.
## Queries

### GetReport
#### Required Arguments
```dart
String id = ...;
ExampleConnector.instance.getReport(
  id: id,
).execute();
```



#### Return Type
`execute()` returns a `QueryResult<GetReportData, GetReportVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

/// Result of a query request. Created to hold extra variables in the future.
class QueryResult<Data, Variables> extends OperationResult<Data, Variables> {
  QueryResult(super.dataConnect, super.data, super.ref);
}

final result = await ExampleConnector.instance.getReport(
  id: id,
);
GetReportData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String id = ...;

final ref = ExampleConnector.instance.getReport(
  id: id,
).ref();
ref.execute();

ref.subscribe(...);
```


### ListReports
#### Required Arguments
```dart
// No required arguments
ExampleConnector.instance.listReports().execute();
```



#### Return Type
`execute()` returns a `QueryResult<ListReportsData, void>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

/// Result of a query request. Created to hold extra variables in the future.
class QueryResult<Data, Variables> extends OperationResult<Data, Variables> {
  QueryResult(super.dataConnect, super.data, super.ref);
}

final result = await ExampleConnector.instance.listReports();
ListReportsData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
final ref = ExampleConnector.instance.listReports().ref();
ref.execute();

ref.subscribe(...);
```

## Mutations

### CreateReport
#### Required Arguments
```dart
String title = ...;
String status = ...;
Timestamp createdAt = ...;
String authorId = ...;
ExampleConnector.instance.createReport(
  title: title,
  status: status,
  createdAt: createdAt,
  authorId: authorId,
).execute();
```

#### Optional Arguments
We return a builder for each query. For CreateReport, we created `CreateReportBuilder`. For queries and mutations with optional parameters, we return a builder class.
The builder pattern allows Data Connect to distinguish between fields that haven't been set and fields that have been set to null. A field can be set by calling its respective setter method like below:
```dart
class CreateReportVariablesBuilder {
  ...
   CreateReportVariablesBuilder category(String? t) {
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

  ...
}
ExampleConnector.instance.createReport(
  title: title,
  status: status,
  createdAt: createdAt,
  authorId: authorId,
)
.category(category)
.description(description)
.reportData(reportData)
.lastEditedAt(lastEditedAt)
.execute();
```

#### Return Type
`execute()` returns a `OperationResult<CreateReportData, CreateReportVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await ExampleConnector.instance.createReport(
  title: title,
  status: status,
  createdAt: createdAt,
  authorId: authorId,
);
CreateReportData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String title = ...;
String status = ...;
Timestamp createdAt = ...;
String authorId = ...;

final ref = ExampleConnector.instance.createReport(
  title: title,
  status: status,
  createdAt: createdAt,
  authorId: authorId,
).ref();
ref.execute();
```


### UpdateReport
#### Required Arguments
```dart
String id = ...;
ExampleConnector.instance.updateReport(
  id: id,
).execute();
```

#### Optional Arguments
We return a builder for each query. For UpdateReport, we created `UpdateReportBuilder`. For queries and mutations with optional parameters, we return a builder class.
The builder pattern allows Data Connect to distinguish between fields that haven't been set and fields that have been set to null. A field can be set by calling its respective setter method like below:
```dart
class UpdateReportVariablesBuilder {
  ...
   UpdateReportVariablesBuilder title(String? t) {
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

  ...
}
ExampleConnector.instance.updateReport(
  id: id,
)
.title(title)
.status(status)
.category(category)
.description(description)
.reportData(reportData)
.lastEditedAt(lastEditedAt)
.execute();
```

#### Return Type
`execute()` returns a `OperationResult<UpdateReportData, UpdateReportVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await ExampleConnector.instance.updateReport(
  id: id,
);
UpdateReportData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String id = ...;

final ref = ExampleConnector.instance.updateReport(
  id: id,
).ref();
ref.execute();
```

