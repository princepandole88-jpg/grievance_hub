// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:grievance_hub_client/grievance_hub_client.dart';

import '../client.dart';
import '../ui/grievance_theme.dart';

class DemoStoreBridge {
  const DemoStoreBridge({
    required this.getNotes,
    required this.getGrievance,
    required this.addNote,
    required this.updateStatus,
    required this.escalate,
    required this.deleteGrievance,
  });

  final List<GrievanceNote> Function(int id) getNotes;
  final Grievance? Function(int id) getGrievance;
  final void Function(int id, String author, String role, String note) addNote;
  final Grievance Function(
    int id,
    String newStatus,
    String author,
    String role,
    String remark,
  ) updateStatus;
  final Grievance Function(int id, String author, String role, String reason)
      escalate;
  final void Function(int id) deleteGrievance;
}

class GrievanceDetailSheet extends StatefulWidget {
  const GrievanceDetailSheet({
    super.key,
    required this.grievance,
    required this.isCommitteeView,
    required this.onUpdated,
    this.demoBridge,
    this.defaultAuthorName = '',
  });

  final Grievance grievance;
  final bool isCommitteeView;
  final VoidCallback onUpdated;
  final DemoStoreBridge? demoBridge;
  final String defaultAuthorName;

  @override
  State<GrievanceDetailSheet> createState() => _GrievanceDetailSheetState();
}

class _GrievanceDetailSheetState extends State<GrievanceDetailSheet> {
  late Grievance _grievance;
  List<GrievanceNote> _notes = [];
  bool _loadingNotes = true;
  bool _busy = false;
  String? _error;

  final _noteController = TextEditingController();
  final _authorController = TextEditingController();
  int _selectedRating = 5;
  final _feedbackController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _grievance = widget.grievance;
    _authorController.text = widget.defaultAuthorName.isNotEmpty
        ? widget.defaultAuthorName
        : (widget.isCommitteeView
            ? '${_grievance.level} Committee Member'
            : _grievance.studentName);
    _loadNotes();
  }

  @override
  void dispose() {
    _noteController.dispose();
    _authorController.dispose();
    _feedbackController.dispose();
    super.dispose();
  }

  Future<void> _loadNotes() async {
    setState(() {
      _loadingNotes = true;
      _error = null;
    });
    try {
      if (widget.demoBridge != null) {
        final fresh = widget.demoBridge!.getGrievance(_grievance.id!);
        final notes = widget.demoBridge!.getNotes(_grievance.id!);
        if (!mounted) return;
        setState(() {
          if (fresh != null) _grievance = fresh;
          _notes = notes;
          _loadingNotes = false;
        });
        return;
      }

      final fresh = await client.grievance.getGrievanceById(_grievance.id!);
      final notes = await client.grievance.getNotes(_grievance.id!);
      if (!mounted) return;
      setState(() {
        if (fresh != null) _grievance = fresh;
        _notes = notes;
        _loadingNotes = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load timeline: $e';
        _loadingNotes = false;
      });
    }
  }

  Future<void> _runAction(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
      _noteController.clear();
      await _loadNotes();
      widget.onUpdated();
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Action failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _addRemark() async {
    final text = _noteController.text.trim();
    if (text.isEmpty) {
      setState(() => _error = 'Please enter a remark before posting.');
      return;
    }
    await _runAction(() async {
      final author = _authorController.text.trim();
      final role = widget.isCommitteeView ? _grievance.level : 'Student';
      if (widget.demoBridge != null) {
        widget.demoBridge!.addNote(_grievance.id!, author, role, text);
      } else {
        await client.grievance.addNote(
          _grievance.id!,
          author,
          role,
          text,
          actionType: 'Remark',
        );
      }
    });
  }

  Future<void> _endorseIssue() async {
    await _runAction(() async {
      final author = _authorController.text.trim().isEmpty
          ? 'Anonymous Student'
          : _authorController.text.trim();
      const text = 'Endorsed this grievance — I am also affected by this issue.';
      if (widget.demoBridge != null) {
        widget.demoBridge!.addNote(
          _grievance.id!,
          author,
          'Student',
          text,
        );
      } else {
        await client.grievance.addNote(
          _grievance.id!,
          author,
          'Student',
          text,
          actionType: 'Endorsed',
        );
      }
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Added your voice (+1 Affected) to this case!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _submitFeedback() async {
    await _runAction(() async {
      final author = _authorController.text.trim().isEmpty
          ? 'Anonymous Student'
          : _authorController.text.trim();
      final comment = _feedbackController.text.trim();
      final text = comment.isEmpty
          ? 'Rating: $_selectedRating/5 — Resolution feedback submitted.'
          : 'Rating: $_selectedRating/5 — $comment';
      if (widget.demoBridge != null) {
        widget.demoBridge!.addNote(
          _grievance.id!,
          author,
          'Student',
          text,
        );
      } else {
        await client.grievance.addNote(
          _grievance.id!,
          author,
          'Student',
          text,
          actionType: 'Feedback',
        );
      }
      _feedbackController.clear();
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Thank you! Submitted $_selectedRating/5 feedback.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _updateStatus(String newStatus) async {
    await _runAction(() async {
      final author = _authorController.text.trim();
      final remark = _noteController.text.trim();
      if (widget.demoBridge != null) {
        _grievance = widget.demoBridge!.updateStatus(
          _grievance.id!,
          newStatus,
          author,
          _grievance.level,
          remark,
        );
      } else {
        _grievance = await client.grievance.updateStatus(
          _grievance.id!,
          newStatus,
          author,
          _grievance.level,
          remark,
        );
      }
    });
  }

  Future<void> _escalate() async {
    await _runAction(() async {
      final author = _authorController.text.trim();
      final reason = _noteController.text.trim();
      final Grievance updated;
      if (widget.demoBridge != null) {
        updated = widget.demoBridge!.escalate(
          _grievance.id!,
          author,
          _grievance.level,
          reason,
        );
      } else {
        updated = await client.grievance.escalateGrievance(
          _grievance.id!,
          author,
          _grievance.level,
          reason,
        );
      }
      _grievance = updated;
      _authorController.text = '${updated.level} Committee Member';
    });
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete Ticket #${_grievance.id}?'),
        content: const Text(
          'This will permanently remove the grievance and all its timeline notes.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (widget.demoBridge != null) {
        widget.demoBridge!.deleteGrievance(_grievance.id!);
      } else {
        await client.grievance.deleteGrievance(_grievance.id!);
      }
      widget.onUpdated();
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Deleted Ticket #${_grievance.id}.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Delete failed: $e';
          _busy = false;
        });
      }
    }
  }

  Widget _buildStatusStepper() {
    final steps = GrievanceConstants.statuses;
    final currentIdx = steps.indexOf(_grievance.status);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: List.generate(steps.length * 2 - 1, (i) {
          if (i.isOdd) {
            final stepIdx = i ~/ 2;
            final completed = currentIdx > stepIdx;
            return Expanded(
              child: Container(
                height: 3,
                margin: const EdgeInsets.only(bottom: 18),
                color: completed
                    ? GrievanceTheme.statusColor(_grievance.status)
                    : const Color(0xFFCBD5E1),
              ),
            );
          }
          final idx = i ~/ 2;
          final label = steps[idx];
          final active = idx == currentIdx;
          final passed = idx < currentIdx;
          final color = active || passed
              ? GrievanceTheme.statusColor(active ? label : _grievance.status)
              : const Color(0xFF94A3B8);

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: active || passed ? color : Colors.white,
                  border: Border.all(color: color, width: 2),
                ),
                child: Icon(
                  passed
                      ? Icons.check_rounded
                      : GrievanceTheme.statusIcon(label),
                  size: 15,
                  color: active || passed ? Colors.white : color,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                label == 'Under Review' ? 'Review' : label,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                  color: active ? GrievanceTheme.navy : GrievanceTheme.slate,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canEscalate = GrievanceConstants.canEscalate(
      _grievance.level,
      _grievance.status,
    );
    final nextTier = GrievanceConstants.nextLevel(_grievance.level);
    final endorsementCount = _notes
        .where(
          (n) =>
              n.actionType == 'Endorsed' ||
              n.note.contains('also affected by this issue'),
        )
        .length;
    final feedbackMatches = _notes
        .map((n) => RegExp(r'Rating:\s*([1-5])/5').firstMatch(n.note))
        .whereType<RegExpMatch>()
        .toList();
    final latestRating =
        feedbackMatches.isEmpty ? null : feedbackMatches.last.group(1);

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680, maxHeight: 780),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 12, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              'TICKET #${_grievance.id}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                                color: GrievanceTheme.seed,
                              ),
                            ),
                            StatusBadge(status: _grievance.status),
                            LevelBadge(level: _grievance.level),
                            if (endorsementCount > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8EED2),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: GrievanceTheme.gold.withValues(
                                      alpha: 0.5,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.groups_rounded,
                                      size: 13,
                                      color: Color(0xFF8C6220),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '+$endorsementCount Also Affected',
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF8C6220),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (latestRating != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF0D1),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: GrievanceTheme.gold.withValues(
                                      alpha: 0.65,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.star_rounded,
                                      size: 13,
                                      color: Color(0xFFB48A2C),
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      '$latestRating/5 Rated',
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF7A5610),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (widget.demoBridge != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF3C7),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: const Text(
                                  'LOCAL DEMO',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFFB45309),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _grievance.title,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: GrievanceTheme.navy,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (widget.isCommitteeView)
                    IconButton(
                      tooltip: 'Delete Ticket',
                      onPressed: _busy ? null : _confirmDelete,
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: Color(0xFFDC2626),
                      ),
                    ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStatusStepper(),
                    const SizedBox(height: 16),
                    Text(
                      _grievance.description,
                      style: const TextStyle(
                        fontSize: 14.5,
                        height: 1.5,
                        color: GrievanceTheme.navy,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 14,
                      runSpacing: 6,
                      children: [
                        _MetaChip(
                          icon: GrievanceTheme.categoryIcon(_grievance.category),
                          label: _grievance.category,
                        ),
                        _MetaChip(
                          icon: Icons.person_outline_rounded,
                          label: _grievance.studentRollNo.isEmpty
                              ? _grievance.studentName
                              : '${_grievance.studentName} (${_grievance.studentRollNo})',
                        ),
                        _MetaChip(
                          icon: Icons.schedule_rounded,
                          label:
                              'Filed ${GrievanceTheme.formatFull(_grievance.createdAt)}',
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    const Row(
                      children: [
                        Icon(
                          Icons.timeline_rounded,
                          size: 18,
                          color: GrievanceTheme.navy,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Live Timeline & Remarks',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: GrievanceTheme.navy,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (!widget.isCommitteeView &&
                        _grievance.status == 'Resolved') ...[
                      Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8EED2),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: GrievanceTheme.gold.withValues(alpha: 0.65),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.rate_review_rounded,
                                  size: 18,
                                  color: Color(0xFF7A5610),
                                ),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Rate This Resolution (Student Feedback)',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF4A3410),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: List.generate(5, (index) {
                                final star = index + 1;
                                final filled = star <= _selectedRating;
                                return IconButton(
                                  visualDensity: VisualDensity.compact,
                                  padding: const EdgeInsets.all(2),
                                  constraints: const BoxConstraints(),
                                  tooltip: '$star / 5',
                                  onPressed: _busy
                                      ? null
                                      : () => setState(
                                            () => _selectedRating = star,
                                          ),
                                  icon: Icon(
                                    filled
                                        ? Icons.star_rounded
                                        : Icons.star_outline_rounded,
                                    color: const Color(0xFFB48A2C),
                                    size: 28,
                                  ),
                                );
                              }),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _feedbackController,
                              decoration: const InputDecoration(
                                labelText: 'Optional feedback comment',
                                hintText:
                                    'Was your issue resolved satisfactorily?',
                                isDense: true,
                                fillColor: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Align(
                              alignment: Alignment.centerRight,
                              child: FilledButton.icon(
                                onPressed: _busy ? null : _submitFeedback,
                                style: FilledButton.styleFrom(
                                  backgroundColor: GrievanceTheme.seed,
                                  foregroundColor: Colors.white,
                                ),
                                icon: const Icon(Icons.send_rounded, size: 16),
                                label: Text(
                                  'Submit $_selectedRating/5 Feedback',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (_loadingNotes)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (_notes.isEmpty)
                      const Text(
                        'No updates yet.',
                        style: TextStyle(color: GrievanceTheme.slate),
                      )
                    else
                      ...List.generate(_notes.length, (idx) {
                        final note = _notes[idx];
                        final isLast = idx == _notes.length - 1;
                        final accent = note.actionType == 'Remark'
                            ? GrievanceTheme.slate
                            : GrievanceTheme.statusColor(note.actionType);
                        return IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SizedBox(
                                width: 28,
                                child: Column(
                                  children: [
                                    Container(
                                      width: 12,
                                      height: 12,
                                      margin: const EdgeInsets.only(top: 5),
                                      decoration: BoxDecoration(
                                        color: accent,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    if (!isLast)
                                      Expanded(
                                        child: Container(
                                          width: 2,
                                          color: const Color(0xFFCBD5E1),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: const Color(0xFFE2E8F0),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 4,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          Text(
                                            note.authorName,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 13,
                                              color: GrievanceTheme.navy,
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 7,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: accent.withValues(alpha: 0.12),
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            child: Text(
                                              '${note.authorRole} • ${note.actionType}',
                                              style: TextStyle(
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w700,
                                                color: accent,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            GrievanceTheme.formatRelative(
                                              note.createdAt,
                                            ),
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: GrievanceTheme.slate,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        note.note,
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          color: GrievanceTheme.navy,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_error != null) ...[
                    Text(
                      _error!,
                      style: const TextStyle(
                        color: Color(0xFFB91C1C),
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _authorController,
                          decoration: InputDecoration(
                            labelText: widget.isCommitteeView
                                ? 'Committee Member'
                                : 'Your Name',
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: _noteController,
                          decoration: InputDecoration(
                            labelText: widget.isCommitteeView
                                ? 'Add remark or action reason'
                                : 'Add a follow-up note',
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.end,
                    children: [
                      if (!widget.isCommitteeView &&
                          _grievance.status != 'Resolved')
                        FilledButton.tonalIcon(
                          onPressed: _busy ? null : _endorseIssue,
                          icon: const Icon(Icons.groups_rounded, size: 17),
                          label: const Text("I'm Also Affected (+1)"),
                        ),
                      OutlinedButton.icon(
                        onPressed: _busy ? null : _addRemark,
                        icon: const Icon(Icons.comment_outlined, size: 17),
                        label: const Text('Post Note'),
                      ),
                      if (widget.isCommitteeView) ...[
                        if (_grievance.status != 'Under Review' &&
                            _grievance.status != 'Resolved')
                          FilledButton.tonalIcon(
                            onPressed: _busy
                                ? null
                                : () => _updateStatus('Under Review'),
                            icon: const Icon(
                              Icons.manage_search_rounded,
                              size: 17,
                            ),
                            label: const Text('Under Review'),
                          ),
                        if (canEscalate)
                          FilledButton.icon(
                            onPressed: _busy ? null : _escalate,
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFFDC2626),
                            ),
                            icon: const Icon(Icons.trending_up_rounded, size: 17),
                            label: Text('Escalate → $nextTier'),
                          ),
                        if (_grievance.status != 'Resolved')
                          FilledButton.icon(
                            onPressed:
                                _busy ? null : () => _updateStatus('Resolved'),
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF059669),
                            ),
                            icon: const Icon(
                              Icons.check_circle_rounded,
                              size: 17,
                            ),
                            label: const Text('Mark Resolved'),
                          ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: GrievanceTheme.slate),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            color: GrievanceTheme.slate,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
