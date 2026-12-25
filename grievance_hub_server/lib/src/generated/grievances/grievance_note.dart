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
import 'package:serverpod/serverpod.dart' as _is;

/// A timeline remark, status change, or escalation note attached to a grievance.
abstract class GrievanceNote
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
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
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  static final t = GrievanceNoteTable();

  static const db = GrievanceNoteRepository._();

  @override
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

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [GrievanceNote]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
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

  static GrievanceNoteInclude include() {
    return GrievanceNoteInclude._();
  }

  static GrievanceNoteIncludeList includeList({
    _is.WhereExpressionBuilder<GrievanceNoteTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<GrievanceNoteTable>? orderBy,
    _is.OrderByListBuilder<GrievanceNoteTable>? orderByList,
    GrievanceNoteInclude? include,
  }) {
    return GrievanceNoteIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(GrievanceNote.t),
      orderByList: orderByList?.call(GrievanceNote.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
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
  @_is.useResult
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

class GrievanceNoteUpdateTable extends _is.UpdateTable<GrievanceNoteTable> {
  GrievanceNoteUpdateTable(super.table);

  _is.ColumnValue<int, int> grievanceId(int value) => _is.ColumnValue(
    table.grievanceId,
    value,
  );

  _is.ColumnValue<String, String> authorName(String value) => _is.ColumnValue(
    table.authorName,
    value,
  );

  _is.ColumnValue<String, String> authorRole(String value) => _is.ColumnValue(
    table.authorRole,
    value,
  );

  _is.ColumnValue<String, String> note(String value) => _is.ColumnValue(
    table.note,
    value,
  );

  _is.ColumnValue<String, String> actionType(String value) => _is.ColumnValue(
    table.actionType,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class GrievanceNoteTable extends _is.Table<int?> {
  GrievanceNoteTable({super.tableRelation})
    : super(tableName: 'grievance_note') {
    updateTable = GrievanceNoteUpdateTable(this);
    grievanceId = _is.ColumnInt(
      'grievanceId',
      this,
    );
    authorName = _is.ColumnString(
      'authorName',
      this,
    );
    authorRole = _is.ColumnString(
      'authorRole',
      this,
    );
    note = _is.ColumnString(
      'note',
      this,
    );
    actionType = _is.ColumnString(
      'actionType',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final GrievanceNoteUpdateTable updateTable;

  /// Foreign key pointing to the parent grievance.
  late final _is.ColumnInt grievanceId;

  /// Name of the person or system creating this note.
  late final _is.ColumnString authorName;

  /// Role or tier: Student, Department, Institute, University, or System.
  late final _is.ColumnString authorRole;

  /// Remark text or explanation of the action taken.
  late final _is.ColumnString note;

  /// Action type: Submitted, Remark, Under Review, Escalated, or Resolved.
  late final _is.ColumnString actionType;

  /// Timestamp when this note was recorded.
  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    grievanceId,
    authorName,
    authorRole,
    note,
    actionType,
    createdAt,
  ];
}

class GrievanceNoteInclude extends _is.IncludeObject {
  GrievanceNoteInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => GrievanceNote.t;
}

class GrievanceNoteIncludeList extends _is.IncludeList {
  GrievanceNoteIncludeList._({
    _is.WhereExpressionBuilder<GrievanceNoteTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(GrievanceNote.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => GrievanceNote.t;
}

class GrievanceNoteRepository {
  const GrievanceNoteRepository._();

  /// Returns a list of [GrievanceNote]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<GrievanceNote>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<GrievanceNoteTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<GrievanceNoteTable>? orderBy,
    _is.OrderByListBuilder<GrievanceNoteTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<GrievanceNote>(
      where: where?.call(GrievanceNote.t),
      orderBy: orderBy?.call(GrievanceNote.t),
      orderByList: orderByList?.call(GrievanceNote.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [GrievanceNote]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `GrievanceNote.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<GrievanceNote>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<GrievanceNoteTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<GrievanceNoteTable>? orderBy,
    _is.OrderByListBuilder<GrievanceNoteTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<GrievanceNote>(
      where: where?.call(GrievanceNote.t),
      orderBy: orderBy?.call(GrievanceNote.t),
      orderByList: orderByList?.call(GrievanceNote.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [GrievanceNote] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<GrievanceNote?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<GrievanceNoteTable>? where,
    int? offset,
    _is.OrderByBuilder<GrievanceNoteTable>? orderBy,
    _is.OrderByListBuilder<GrievanceNoteTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<GrievanceNote>(
      where: where?.call(GrievanceNote.t),
      orderBy: orderBy?.call(GrievanceNote.t),
      orderByList: orderByList?.call(GrievanceNote.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [GrievanceNote] by its [id] or null if no such row exists.
  Future<GrievanceNote?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<GrievanceNote>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [GrievanceNote]s in the list and returns the inserted rows.
  ///
  /// The returned [GrievanceNote]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<GrievanceNote>> insert(
    _is.DatabaseSession session,
    List<GrievanceNote> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<GrievanceNote>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [GrievanceNote] and returns the inserted row.
  ///
  /// The returned [GrievanceNote] will have its `id` field set.
  Future<GrievanceNote> insertRow(
    _is.DatabaseSession session,
    GrievanceNote row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<GrievanceNote>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [GrievanceNote]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [GrievanceNote]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<GrievanceNote>> upsert(
    _is.DatabaseSession session,
    List<GrievanceNote> rows, {
    required _is.ColumnSelections<GrievanceNoteTable> conflictColumns,
    _is.ColumnSelections<GrievanceNoteTable>? updateColumns,
    _is.WhereExpressionBuilder<GrievanceNoteTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<GrievanceNote>(
      rows,
      conflictColumns: conflictColumns(GrievanceNote.t),
      updateColumns: updateColumns?.call(GrievanceNote.t),
      updateWhere: updateWhere?.call(GrievanceNote.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [GrievanceNote] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [GrievanceNote] will have its `id` field set.
  Future<GrievanceNote?> upsertRow(
    _is.DatabaseSession session,
    GrievanceNote row, {
    required _is.ColumnSelections<GrievanceNoteTable> conflictColumns,
    _is.ColumnSelections<GrievanceNoteTable>? updateColumns,
    _is.WhereExpressionBuilder<GrievanceNoteTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<GrievanceNote>(
      row,
      conflictColumns: conflictColumns(GrievanceNote.t),
      updateColumns: updateColumns?.call(GrievanceNote.t),
      updateWhere: updateWhere?.call(GrievanceNote.t),
      transaction: transaction,
    );
  }

  /// Updates all [GrievanceNote]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<GrievanceNote>> update(
    _is.DatabaseSession session,
    List<GrievanceNote> rows, {
    _is.ColumnSelections<GrievanceNoteTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<GrievanceNote>(
      rows,
      columns: columns?.call(GrievanceNote.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [GrievanceNote]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<GrievanceNote> updateRow(
    _is.DatabaseSession session,
    GrievanceNote row, {
    _is.ColumnSelections<GrievanceNoteTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<GrievanceNote>(
      row,
      columns: columns?.call(GrievanceNote.t),
      transaction: transaction,
    );
  }

  /// Updates a single [GrievanceNote] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<GrievanceNote?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<GrievanceNoteUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<GrievanceNote>(
      id,
      columnValues: columnValues(GrievanceNote.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [GrievanceNote]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<GrievanceNote>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<GrievanceNoteUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<GrievanceNoteTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<GrievanceNoteTable>? orderBy,
    _is.OrderByListBuilder<GrievanceNoteTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<GrievanceNote>(
      columnValues: columnValues(GrievanceNote.t.updateTable),
      where: where(GrievanceNote.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(GrievanceNote.t),
      orderByList: orderByList?.call(GrievanceNote.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [GrievanceNote]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<GrievanceNote>> delete(
    _is.DatabaseSession session,
    List<GrievanceNote> rows, {
    _is.OrderByBuilder<GrievanceNoteTable>? orderBy,
    _is.OrderByListBuilder<GrievanceNoteTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<GrievanceNote>(
      rows,
      orderBy: orderBy?.call(GrievanceNote.t),
      orderByList: orderByList?.call(GrievanceNote.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [GrievanceNote].
  Future<GrievanceNote> deleteRow(
    _is.DatabaseSession session,
    GrievanceNote row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<GrievanceNote>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<GrievanceNote>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<GrievanceNoteTable> where,
    _is.OrderByBuilder<GrievanceNoteTable>? orderBy,
    _is.OrderByListBuilder<GrievanceNoteTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<GrievanceNote>(
      where: where(GrievanceNote.t),
      orderBy: orderBy?.call(GrievanceNote.t),
      orderByList: orderByList?.call(GrievanceNote.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<GrievanceNoteTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<GrievanceNote>(
      where: where?.call(GrievanceNote.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [GrievanceNote] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<GrievanceNoteTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<GrievanceNote>(
      where: where(GrievanceNote.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
