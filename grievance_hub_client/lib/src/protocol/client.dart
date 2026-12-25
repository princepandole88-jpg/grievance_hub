/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'package:grievance_hub_client/src/protocol/greetings/greeting.dart'
    as _issy1acb;
import 'package:grievance_hub_client/src/protocol/grievances/grievance.dart'
    as _ipogf15y;
import 'package:grievance_hub_client/src/protocol/grievances/grievance_note.dart'
    as _it0puhba;
import 'package:http/http.dart' as _i85jenna;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'protocol.dart' as _il2as5qe;

/// This is an example endpoint that returns a greeting message through
/// its [hello] method.
/// {@category Endpoint}
class EndpointGreeting extends _isc.EndpointRef {
  EndpointGreeting(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'greeting';

  /// Returns a personalized greeting message: "Hello {name}".
  _ida.Future<_issy1acb.Greeting> hello(String name) =>
      caller.callServerEndpoint<_issy1acb.Greeting>(
        'greeting',
        'hello',
        {'name': name},
      );
}

/// Backend API endpoint powering the Student Grievance Redressal System.
///
/// Handles filing complaints, querying across academic tiers (Department,
/// Institute, University), recording committee remarks, escalating tickets,
/// and resolving grievances — all persisted in PostgreSQL via Serverpod.
/// {@category Endpoint}
class EndpointGrievance extends _isc.EndpointRef {
  EndpointGrievance(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'grievance';

  /// Submits a new grievance ticket and logs its initial timeline entry.
  _ida.Future<_ipogf15y.Grievance> submitGrievance(
    String title,
    String description,
    String category,
    String level,
    String studentName,
    String studentRollNo,
  ) => caller.callServerEndpoint<_ipogf15y.Grievance>(
    'grievance',
    'submitGrievance',
    {
      'title': title,
      'description': description,
      'category': category,
      'level': level,
      'studentName': studentName,
      'studentRollNo': studentRollNo,
    },
  );

  /// Returns grievances matching optional tier, status, category, and search filters.
  _ida.Future<List<_ipogf15y.Grievance>> getGrievances({
    String? level,
    String? status,
    String? category,
    String? search,
  }) => caller.callServerEndpoint<List<_ipogf15y.Grievance>>(
    'grievance',
    'getGrievances',
    {
      'level': level,
      'status': status,
      'category': category,
      'search': search,
    },
  );

  /// Fetches a single grievance by its ID.
  _ida.Future<_ipogf15y.Grievance?> getGrievanceById(int id) =>
      caller.callServerEndpoint<_ipogf15y.Grievance?>(
        'grievance',
        'getGrievanceById',
        {'id': id},
      );

  /// Returns the chronological timeline notes for a grievance.
  _ida.Future<List<_it0puhba.GrievanceNote>> getNotes(int grievanceId) =>
      caller.callServerEndpoint<List<_it0puhba.GrievanceNote>>(
        'grievance',
        'getNotes',
        {'grievanceId': grievanceId},
      );

  /// Adds a committee or student remark note without changing status.
  _ida.Future<_it0puhba.GrievanceNote> addNote(
    int grievanceId,
    String authorName,
    String authorRole,
    String note, {
    required String actionType,
  }) => caller.callServerEndpoint<_it0puhba.GrievanceNote>(
    'grievance',
    'addNote',
    {
      'grievanceId': grievanceId,
      'authorName': authorName,
      'authorRole': authorRole,
      'note': note,
      'actionType': actionType,
    },
  );

  /// Updates the status of a grievance and appends a timeline remark.
  _ida.Future<_ipogf15y.Grievance> updateStatus(
    int grievanceId,
    String newStatus,
    String authorName,
    String authorRole,
    String remark,
  ) => caller.callServerEndpoint<_ipogf15y.Grievance>(
    'grievance',
    'updateStatus',
    {
      'grievanceId': grievanceId,
      'newStatus': newStatus,
      'authorName': authorName,
      'authorRole': authorRole,
      'remark': remark,
    },
  );

  /// Escalates a grievance to the next academic tier (Department → Institute → University).
  _ida.Future<_ipogf15y.Grievance> escalateGrievance(
    int grievanceId,
    String authorName,
    String authorRole,
    String reason,
  ) => caller.callServerEndpoint<_ipogf15y.Grievance>(
    'grievance',
    'escalateGrievance',
    {
      'grievanceId': grievanceId,
      'authorName': authorName,
      'authorRole': authorRole,
      'reason': reason,
    },
  );

  /// Deletes a grievance and its associated notes.
  _ida.Future<bool> deleteGrievance(int grievanceId) =>
      caller.callServerEndpoint<bool>(
        'grievance',
        'deleteGrievance',
        {'grievanceId': grievanceId},
      );

  /// Seeds sample grievances when the database is empty so judges see a live demo immediately.
  _ida.Future<int> seedDemoData() => caller.callServerEndpoint<int>(
    'grievance',
    'seedDemoData',
    {},
  );
}

class Client extends _isc.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _isc.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_isc.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
    _i85jenna.Client? httpClientOverride,
  }) : super(
         host,
         _il2as5qe.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
         httpClientOverride: httpClientOverride,
       );

  late final EndpointGreeting greeting = EndpointGreeting(this);

  late final EndpointGrievance grievance = EndpointGrievance(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {
    'greeting': greeting,
    'grievance': grievance,
  };

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {};
}
