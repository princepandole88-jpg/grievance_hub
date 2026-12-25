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

/// A student grievance ticket tracked across academic hierarchy levels.
abstract class Grievance
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Grievance._({
    this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.level,
    required this.status,
    required this.studentName,
    required this.studentRollNo,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Grievance({
    int? id,
    required String title,
    required String description,
    required String category,
    required String level,
    required String status,
    required String studentName,
    required String studentRollNo,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _GrievanceImpl;

  factory Grievance.fromJson(Map<String, dynamic> jsonSerialization) {
    return Grievance(
      id: jsonSerialization['id'] as int?,
      title: jsonSerialization['title'] as String,
      description: jsonSerialization['description'] as String,
      category: jsonSerialization['category'] as String,
      level: jsonSerialization['level'] as String,
      status: jsonSerialization['status'] as String,
      studentName: jsonSerialization['studentName'] as String,
      studentRollNo: jsonSerialization['studentRollNo'] as String,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      updatedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  /// Short title summarizing the complaint.
  String title;

  /// Detailed description of the issue.
  String description;

  /// Category such as Hostel, Academics & Exams, Lab Facilities, Harassment, Infrastructure, or Other.
  String category;

  /// Current escalation level: Department, Institute, or University.
  String level;

  /// Current status: Submitted, Under Review, Escalated, or Resolved.
  String status;

  /// Name of the student who submitted the complaint (or Anonymous Student).
  String studentName;

  /// Optional roll number or enrollment ID.
  String studentRollNo;

  /// When the grievance was originally filed.
  DateTime createdAt;

  /// When the grievance or its notes were last updated.
  DateTime updatedAt;

  /// Returns a shallow copy of this [Grievance]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Grievance copyWith({
    int? id,
    String? title,
    String? description,
    String? category,
    String? level,
    String? status,
    String? studentName,
    String? studentRollNo,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Grievance',
      if (id != null) 'id': id,
      'title': title,
      'description': description,
      'category': category,
      'level': level,
      'status': status,
      'studentName': studentName,
      'studentRollNo': studentRollNo,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Grievance',
      if (id != null) 'id': id,
      'title': title,
      'description': description,
      'category': category,
      'level': level,
      'status': status,
      'studentName': studentName,
      'studentRollNo': studentRollNo,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _GrievanceImpl extends Grievance {
  _GrievanceImpl({
    int? id,
    required String title,
    required String description,
    required String category,
    required String level,
    required String status,
    required String studentName,
    required String studentRollNo,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         title: title,
         description: description,
         category: category,
         level: level,
         status: status,
         studentName: studentName,
         studentRollNo: studentRollNo,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [Grievance]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Grievance copyWith({
    Object? id = _Undefined,
    String? title,
    String? description,
    String? category,
    String? level,
    String? status,
    String? studentName,
    String? studentRollNo,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Grievance(
      id: id is int? ? id : this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      level: level ?? this.level,
      status: status ?? this.status,
      studentName: studentName ?? this.studentName,
      studentRollNo: studentRollNo ?? this.studentRollNo,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
