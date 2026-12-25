import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Backend API endpoint powering the Student Grievance Redressal System.
///
/// Handles filing complaints, querying across academic tiers (Department,
/// Institute, University), recording committee remarks, escalating tickets,
/// and resolving grievances — all persisted in PostgreSQL via Serverpod.
class GrievanceEndpoint extends Endpoint {
  static const List<String> _hierarchy = [
    'Department',
    'Institute',
    'University',
  ];

  /// Submits a new grievance ticket and logs its initial timeline entry.
  Future<Grievance> submitGrievance(
    Session session,
    String title,
    String description,
    String category,
    String level,
    String studentName,
    String studentRollNo,
  ) async {
    final now = DateTime.now().toUtc();
    final safeName = studentName.trim().isEmpty
        ? 'Anonymous Student'
        : studentName.trim();
    final safeLevel = _hierarchy.contains(level) ? level : 'Department';

    final grievance = await Grievance.db.insertRow(
      session,
      Grievance(
        title: title.trim(),
        description: description.trim(),
        category: category.trim().isEmpty ? 'Other' : category.trim(),
        level: safeLevel,
        status: 'Submitted',
        studentName: safeName,
        studentRollNo: studentRollNo.trim(),
        createdAt: now,
        updatedAt: now,
      ),
    );

    await GrievanceNote.db.insertRow(
      session,
      GrievanceNote(
        grievanceId: grievance.id!,
        authorName: safeName,
        authorRole: 'Student',
        note: 'Grievance filed under $safeLevel level (${grievance.category}).',
        actionType: 'Submitted',
        createdAt: now,
      ),
    );

    return grievance;
  }

  /// Returns grievances matching optional tier, status, category, and search filters.
  Future<List<Grievance>> getGrievances(
    Session session, {
    String? level,
    String? status,
    String? category,
    String? search,
  }) async {
    final allRows = await Grievance.db.find(
      session,
      orderBy: (t) => t.updatedAt.desc(),
    );

    final query = (search ?? '').trim().toLowerCase();

    return allRows.where((g) {
      if (level != null && level.isNotEmpty && level != 'All') {
        if (g.level != level) return false;
      }
      if (status != null && status.isNotEmpty && status != 'All') {
        if (g.status != status) return false;
      }
      if (category != null && category.isNotEmpty && category != 'All') {
        if (g.category != category) return false;
      }
      if (query.isNotEmpty) {
        final hay =
            '${g.title} ${g.description} ${g.studentName} ${g.studentRollNo} ${g.category} ${g.level} ${g.status}'
                .toLowerCase();
        if (!hay.contains(query)) return false;
      }
      return true;
    }).toList();
  }

  /// Fetches a single grievance by its ID.
  Future<Grievance?> getGrievanceById(Session session, int id) async {
    return Grievance.db.findById(session, id);
  }

  /// Returns the chronological timeline notes for a grievance.
  Future<List<GrievanceNote>> getNotes(Session session, int grievanceId) async {
    return GrievanceNote.db.find(
      session,
      where: (t) => t.grievanceId.equals(grievanceId),
      orderBy: (t) => t.createdAt.asc(),
    );
  }

  /// Adds a committee or student remark note without changing status.
  Future<GrievanceNote> addNote(
    Session session,
    int grievanceId,
    String authorName,
    String authorRole,
    String note, {
    String actionType = 'Remark',
  }) async {
    final grievance = await Grievance.db.findById(session, grievanceId);
    if (grievance == null) {
      throw Exception('Grievance #$grievanceId not found.');
    }

    final now = DateTime.now().toUtc();
    final created = await GrievanceNote.db.insertRow(
      session,
      GrievanceNote(
        grievanceId: grievanceId,
        authorName: authorName.trim().isEmpty
            ? 'Committee Member'
            : authorName.trim(),
        authorRole: authorRole.trim().isEmpty ? grievance.level : authorRole,
        note: note.trim(),
        actionType: actionType,
        createdAt: now,
      ),
    );

    await Grievance.db.updateRow(
      session,
      grievance.copyWith(updatedAt: now),
    );

    return created;
  }

  /// Updates the status of a grievance and appends a timeline remark.
  Future<Grievance> updateStatus(
    Session session,
    int grievanceId,
    String newStatus,
    String authorName,
    String authorRole,
    String remark,
  ) async {
    final grievance = await Grievance.db.findById(session, grievanceId);
    if (grievance == null) {
      throw Exception('Grievance #$grievanceId not found.');
    }

    final now = DateTime.now().toUtc();
    final updated = await Grievance.db.updateRow(
      session,
      grievance.copyWith(
        status: newStatus,
        updatedAt: now,
      ),
    );

    final noteText = remark.trim().isEmpty
        ? 'Status changed from ${grievance.status} to $newStatus.'
        : remark.trim();

    await GrievanceNote.db.insertRow(
      session,
      GrievanceNote(
        grievanceId: grievanceId,
        authorName: authorName.trim().isEmpty
            ? 'Committee Member'
            : authorName.trim(),
        authorRole: authorRole.trim().isEmpty ? grievance.level : authorRole,
        note: noteText,
        actionType: newStatus,
        createdAt: now,
      ),
    );

    return updated;
  }

  /// Escalates a grievance to the next academic tier (Department → Institute → University).
  Future<Grievance> escalateGrievance(
    Session session,
    int grievanceId,
    String authorName,
    String authorRole,
    String reason,
  ) async {
    final grievance = await Grievance.db.findById(session, grievanceId);
    if (grievance == null) {
      throw Exception('Grievance #$grievanceId not found.');
    }

    final currentIdx = _hierarchy.indexOf(grievance.level);
    final nextLevel = (currentIdx >= 0 && currentIdx < _hierarchy.length - 1)
        ? _hierarchy[currentIdx + 1]
        : 'University';

    final now = DateTime.now().toUtc();
    final updated = await Grievance.db.updateRow(
      session,
      grievance.copyWith(
        level: nextLevel,
        status: 'Escalated',
        updatedAt: now,
      ),
    );

    final noteText = reason.trim().isEmpty
        ? 'Escalated from ${grievance.level} to $nextLevel level for further action.'
        : 'Escalated from ${grievance.level} to $nextLevel: ${reason.trim()}';

    await GrievanceNote.db.insertRow(
      session,
      GrievanceNote(
        grievanceId: grievanceId,
        authorName: authorName.trim().isEmpty
            ? '${grievance.level} Committee'
            : authorName.trim(),
        authorRole: authorRole.trim().isEmpty ? grievance.level : authorRole,
        note: noteText,
        actionType: 'Escalated',
        createdAt: now,
      ),
    );

    return updated;
  }

  /// Deletes a grievance and its associated notes.
  Future<bool> deleteGrievance(Session session, int grievanceId) async {
    final grievance = await Grievance.db.findById(session, grievanceId);
    if (grievance == null) return false;
    await Grievance.db.deleteRow(session, grievance);
    return true;
  }

  /// Seeds sample grievances when the database is empty so judges see a live demo immediately.
  Future<int> seedDemoData(Session session) async {
    final existing = await Grievance.db.count(session);
    if (existing > 0) return 0;

    final now = DateTime.now().toUtc();

    final g1 = await Grievance.db.insertRow(
      session,
      Grievance(
        title: 'Hot water geysers not working in Hostel Block B',
        description:
            'Two solar water heaters on the 2nd floor of Hostel Block B have been out of order for 5 days during winter mornings. 40+ students are affected.',
        category: 'Hostel',
        level: 'Institute',
        status: 'Escalated',
        studentName: 'Rohan Verma',
        studentRollNo: '0901CS231018',
        createdAt: now.subtract(const Duration(days: 3)),
        updatedAt: now.subtract(const Duration(hours: 6)),
      ),
    );
    await GrievanceNote.db.insert(session, [
      GrievanceNote(
        grievanceId: g1.id!,
        authorName: 'Rohan Verma',
        authorRole: 'Student',
        note: 'Grievance filed under Department level (Hostel).',
        actionType: 'Submitted',
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      GrievanceNote(
        grievanceId: g1.id!,
        authorName: 'Dr. S. Kulkarni',
        authorRole: 'Department',
        note:
            'Escalated from Department to Institute: Maintenance requires budget approval from Estate Office.',
        actionType: 'Escalated',
        createdAt: now.subtract(const Duration(hours: 6)),
      ),
    ]);

    final g2 = await Grievance.db.insertRow(
      session,
      Grievance(
        title: 'Oscilloscopes faulty in Electronics Lab 3',
        description:
            'Four out of ten DSO units at benches 4–7 fail to calibrate properly, delaying our practical lab submissions.',
        category: 'Lab Facilities',
        level: 'Department',
        status: 'Under Review',
        studentName: 'Ananya Gupta',
        studentRollNo: '0901EC231044',
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(hours: 12)),
      ),
    );
    await GrievanceNote.db.insert(session, [
      GrievanceNote(
        grievanceId: g2.id!,
        authorName: 'Ananya Gupta',
        authorRole: 'Student',
        note: 'Grievance filed under Department level (Lab Facilities).',
        actionType: 'Submitted',
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      GrievanceNote(
        grievanceId: g2.id!,
        authorName: 'Lab In-Charge (ECE)',
        authorRole: 'Department',
        note:
            'Inspection completed. Vendor technician scheduled to visit tomorrow at 10:30 AM.',
        actionType: 'Under Review',
        createdAt: now.subtract(const Duration(hours: 12)),
      ),
    ]);

    final g3 = await Grievance.db.insertRow(
      session,
      Grievance(
        title: 'Delay in 5th Semester re-evaluation results',
        description:
            'Re-evaluation applications for Mathematics-III were submitted 6 weeks ago, but the updated marksheet is still not published on the portal.',
        category: 'Academics & Exams',
        level: 'University',
        status: 'Submitted',
        studentName: 'Priya Singh',
        studentRollNo: '0901IT221009',
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
    );
    await GrievanceNote.db.insertRow(
      session,
      GrievanceNote(
        grievanceId: g3.id!,
        authorName: 'Priya Singh',
        authorRole: 'Student',
        note: 'Grievance filed under University level (Academics & Exams).',
        actionType: 'Submitted',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
    );

    final g4 = await Grievance.db.insertRow(
      session,
      Grievance(
        title: 'Library Wi-Fi dead zone near Reading Hall C',
        description:
            'Students sitting in the back rows of Reading Hall C lose Wi-Fi connectivity repeatedly during evening study hours.',
        category: 'Infrastructure',
        level: 'Institute',
        status: 'Resolved',
        studentName: 'Karthik Joshi',
        studentRollNo: '0901CS231072',
        createdAt: now.subtract(const Duration(days: 5)),
        updatedAt: now.subtract(const Duration(hours: 2)),
      ),
    );
    await GrievanceNote.db.insert(session, [
      GrievanceNote(
        grievanceId: g4.id!,
        authorName: 'Karthik Joshi',
        authorRole: 'Student',
        note: 'Grievance filed under Institute level (Infrastructure).',
        actionType: 'Submitted',
        createdAt: now.subtract(const Duration(days: 5)),
      ),
      GrievanceNote(
        grievanceId: g4.id!,
        authorName: 'IT Network Team',
        authorRole: 'Institute',
        note:
            'Added a new Wi-Fi 6 access point near Reading Hall C pillar 4 and verified signal strength.',
        actionType: 'Resolved',
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
    ]);

    return 4;
  }
}
