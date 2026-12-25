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
import 'package:serverpod/serverpod.dart' as _is;
import '../greetings/greeting_endpoint.dart' as _il624ik7;
import '../grievances/grievance_endpoint.dart' as _iwhujt31;

class Endpoints extends _is.EndpointDispatch {
  @override
  void initializeEndpoints(_is.Server server) {
    initializeOwnEndpoints(server);
  }

  @override
  void initializeOwnEndpoints(_is.Server server) {
    var endpoints = <String, _is.Endpoint>{
      'greeting': _il624ik7.GreetingEndpoint()
        ..initialize(
          server,
          'greeting',
          null,
        ),
      'grievance': _iwhujt31.GrievanceEndpoint()
        ..initialize(
          server,
          'grievance',
          null,
        ),
    };
    connectors['greeting'] = _is.EndpointConnector(
      name: 'greeting',
      endpoint: endpoints['greeting']!,
      methodConnectors: {
        'hello': _is.MethodConnector(
          name: 'hello',
          params: {
            'name': _is.ParameterDescription(
              name: 'name',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['greeting'] as _il624ik7.GreetingEndpoint).hello(
                    session,
                    params['name'],
                  ),
        ),
      },
    );
    connectors['grievance'] = _is.EndpointConnector(
      name: 'grievance',
      endpoint: endpoints['grievance']!,
      methodConnectors: {
        'submitGrievance': _is.MethodConnector(
          name: 'submitGrievance',
          params: {
            'title': _is.ParameterDescription(
              name: 'title',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'description': _is.ParameterDescription(
              name: 'description',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'category': _is.ParameterDescription(
              name: 'category',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'level': _is.ParameterDescription(
              name: 'level',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'studentName': _is.ParameterDescription(
              name: 'studentName',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'studentRollNo': _is.ParameterDescription(
              name: 'studentRollNo',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['grievance'] as _iwhujt31.GrievanceEndpoint)
                  .submitGrievance(
                    session,
                    params['title'],
                    params['description'],
                    params['category'],
                    params['level'],
                    params['studentName'],
                    params['studentRollNo'],
                  ),
        ),
        'getGrievances': _is.MethodConnector(
          name: 'getGrievances',
          params: {
            'level': _is.ParameterDescription(
              name: 'level',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'status': _is.ParameterDescription(
              name: 'status',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'category': _is.ParameterDescription(
              name: 'category',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'search': _is.ParameterDescription(
              name: 'search',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['grievance'] as _iwhujt31.GrievanceEndpoint)
                  .getGrievances(
                    session,
                    level: params['level'],
                    status: params['status'],
                    category: params['category'],
                    search: params['search'],
                  ),
        ),
        'getGrievanceById': _is.MethodConnector(
          name: 'getGrievanceById',
          params: {
            'id': _is.ParameterDescription(
              name: 'id',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['grievance'] as _iwhujt31.GrievanceEndpoint)
                  .getGrievanceById(
                    session,
                    params['id'],
                  ),
        ),
        'getNotes': _is.MethodConnector(
          name: 'getNotes',
          params: {
            'grievanceId': _is.ParameterDescription(
              name: 'grievanceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['grievance'] as _iwhujt31.GrievanceEndpoint)
                  .getNotes(
                    session,
                    params['grievanceId'],
                  ),
        ),
        'addNote': _is.MethodConnector(
          name: 'addNote',
          params: {
            'grievanceId': _is.ParameterDescription(
              name: 'grievanceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'authorName': _is.ParameterDescription(
              name: 'authorName',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'authorRole': _is.ParameterDescription(
              name: 'authorRole',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'note': _is.ParameterDescription(
              name: 'note',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'actionType': _is.ParameterDescription(
              name: 'actionType',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['grievance'] as _iwhujt31.GrievanceEndpoint)
                  .addNote(
                    session,
                    params['grievanceId'],
                    params['authorName'],
                    params['authorRole'],
                    params['note'],
                    actionType: params['actionType'],
                  ),
        ),
        'updateStatus': _is.MethodConnector(
          name: 'updateStatus',
          params: {
            'grievanceId': _is.ParameterDescription(
              name: 'grievanceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'newStatus': _is.ParameterDescription(
              name: 'newStatus',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'authorName': _is.ParameterDescription(
              name: 'authorName',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'authorRole': _is.ParameterDescription(
              name: 'authorRole',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'remark': _is.ParameterDescription(
              name: 'remark',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['grievance'] as _iwhujt31.GrievanceEndpoint)
                  .updateStatus(
                    session,
                    params['grievanceId'],
                    params['newStatus'],
                    params['authorName'],
                    params['authorRole'],
                    params['remark'],
                  ),
        ),
        'escalateGrievance': _is.MethodConnector(
          name: 'escalateGrievance',
          params: {
            'grievanceId': _is.ParameterDescription(
              name: 'grievanceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'authorName': _is.ParameterDescription(
              name: 'authorName',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'authorRole': _is.ParameterDescription(
              name: 'authorRole',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'reason': _is.ParameterDescription(
              name: 'reason',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['grievance'] as _iwhujt31.GrievanceEndpoint)
                  .escalateGrievance(
                    session,
                    params['grievanceId'],
                    params['authorName'],
                    params['authorRole'],
                    params['reason'],
                  ),
        ),
        'deleteGrievance': _is.MethodConnector(
          name: 'deleteGrievance',
          params: {
            'grievanceId': _is.ParameterDescription(
              name: 'grievanceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['grievance'] as _iwhujt31.GrievanceEndpoint)
                  .deleteGrievance(
                    session,
                    params['grievanceId'],
                  ),
        ),
        'seedDemoData': _is.MethodConnector(
          name: 'seedDemoData',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['grievance'] as _iwhujt31.GrievanceEndpoint)
                  .seedDemoData(session),
        ),
      },
    );
  }
}
