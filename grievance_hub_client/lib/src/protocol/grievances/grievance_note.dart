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
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// A timeline remark, status change, or escalation note attached to a grievance.
abstract class GrievanceNote
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  GrievanceNote._({
    this.id,
    required this.grievanceId,
    required this.authorName,
    required this.authorRole,
    required this.note,
    required this.actionType,
    required this.createdAt,
  });

  factory GrievanceNote({
    int? id,
    required int grievanceId,
    required String authorName,
    required String authorRole,
    required String note,
    required String actionType,
    required DateTime createdAt,
  }) = _GrievanceNoteImpl;

  factory GrievanceNote.fromJson(Map<String, dynamic> jsonSerialization) {
    return GrievanceNote(
      id: jsonSerialization['id'] as int?,
      grievanceId: jsonSerialization['grievanceId'] as int,
      authorName: jsonSerialization['authorName'] as String,
      authorRole: jsonSerialization['authorRole'] as String,
      note: jsonSerialization['note'] as String,
      actionType: jsonSerialization['actionType'] as String,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  /// Foreign key pointing to the parent grievance.
  int grievanceId;

  /// Name of the person or system creating this note.
  String authorName;

  /// Role or tier: Student, Department, Institute, University, or System.
  String authorRole;

  /// Remark text or explanation of the action taken.
  String note;

  /// Action type: Submitted, Remark, Under Review, Escalated, or Resolved.
  String actionType;

  /// Timestamp when this note was recorded.
  DateTime createdAt;

  /// Returns a shallow copy of this [GrievanceNote]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  GrievanceNote copyWith({
    int? id,
    int? grievanceId,
    String? authorName,
    String? authorRole,
    String? note,
    String? actionType,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'GrievanceNote',
      if (id != null) 'id': id,
      'grievanceId': grievanceId,
      'authorName': authorName,
      'authorRole': authorRole,
      'note': note,
      'actionType': actionType,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'GrievanceNote',
      if (id != null) 'id': id,
      'grievanceId': grievanceId,
      'authorName': authorName,
      'authorRole': authorRole,
      'note': note,
      'actionType': actionType,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _GrievanceNoteImpl extends GrievanceNote {
  _GrievanceNoteImpl({
    int? id,
    required int grievanceId,
    required String authorName,
    required String authorRole,
    required String note,
    required String actionType,
    required DateTime createdAt,
  }) : super._(
         id: id,
         grievanceId: grievanceId,
         authorName: authorName,
         authorRole: authorRole,
         note: note,
         actionType: actionType,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [GrievanceNote]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  GrievanceNote copyWith({
    Object? id = _Undefined,
    int? grievanceId,
    String? authorName,
    String? authorRole,
    String? note,
    String? actionType,
    DateTime? createdAt,
  }) {
    return GrievanceNote(
      id: id is int? ? id : this.id,
      grievanceId: grievanceId ?? this.grievanceId,
      authorName: authorName ?? this.authorName,
      authorRole: authorRole ?? this.authorRole,
      note: note ?? this.note,
      actionType: actionType ?? this.actionType,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
