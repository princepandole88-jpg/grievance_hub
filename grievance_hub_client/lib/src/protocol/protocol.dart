/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:grievance_hub_client/src/protocol/grievances/grievance.dart'
    as _ipogf15y;
import 'package:grievance_hub_client/src/protocol/grievances/grievance_note.dart'
    as _it0puhba;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'greetings/greeting.dart' as _izw8z7ou;
import 'grievances/grievance.dart' as _iwom8ar2;
import 'grievances/grievance_note.dart' as _ia0k08l7;
export 'greetings/greeting.dart';
export 'grievances/grievance.dart';
export 'grievances/grievance_note.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_izw8z7ou.Greeting>,
          _isc.getType<_iwom8ar2.Grievance>,
          _isc.getType<_ia0k08l7.GrievanceNote>,
          _isc.getType<_izw8z7ou.Greeting?>,
          _isc.getType<_iwom8ar2.Grievance?>,
          _isc.getType<_ia0k08l7.GrievanceNote?>,
          _isc.getType<List<_ipogf15y.Grievance>>,
          _isc.getType<List<_it0puhba.GrievanceNote>>,
        ],
        modules: const [],
        classNames: const [
          'Greeting',
          'Grievance',
          'GrievanceNote',
        ],
      );

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _izw8z7ou.Greeting) {
      return _izw8z7ou.Greeting.fromJson(data) as T;
    }
    if (t == _iwom8ar2.Grievance) {
      return _iwom8ar2.Grievance.fromJson(data) as T;
    }
    if (t == _ia0k08l7.GrievanceNote) {
      return _ia0k08l7.GrievanceNote.fromJson(data) as T;
    }
    if (t == _isc.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iwom8ar2.Grievance?>()) {
      return (data != null ? _iwom8ar2.Grievance.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ia0k08l7.GrievanceNote?>()) {
      return (data != null ? _ia0k08l7.GrievanceNote.fromJson(data) : null)
          as T;
    }
    if (t == List<_ipogf15y.Grievance>) {
      return (data as List)
              .map((e) => deserialize<_ipogf15y.Grievance>(e))
              .toList()
          as T;
    }
    if (t == List<_it0puhba.GrievanceNote>) {
      return (data as List)
              .map((e) => deserialize<_it0puhba.GrievanceNote>(e))
              .toList()
          as T;
    }
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _izw8z7ou.Greeting => 'Greeting',
      _iwom8ar2.Grievance => 'Grievance',
      _ia0k08l7.GrievanceNote => 'GrievanceNote',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst(
        'grievance_hub.',
        '',
      );
    }

    switch (data) {
      case _izw8z7ou.Greeting():
        return 'Greeting';
      case _iwom8ar2.Grievance():
        return 'Grievance';
      case _ia0k08l7.GrievanceNote():
        return 'GrievanceNote';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_izw8z7ou.Greeting>(data['data']);
    }
    if (dataClassName == 'Grievance') {
      return deserialize<_iwom8ar2.Grievance>(data['data']);
    }
    if (dataClassName == 'GrievanceNote') {
      return deserialize<_ia0k08l7.GrievanceNote>(data['data']);
    }
    return super.deserializeByClassName(data);
  }

  @override
  String getModuleName() => 'grievance_hub';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
