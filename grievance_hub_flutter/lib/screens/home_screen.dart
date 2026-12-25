// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:grievance_hub_client/grievance_hub_client.dart';

import '../client.dart';
import '../ui/grievance_theme.dart';
import 'grievance_detail_sheet.dart';
import 'login_screen.dart';
import 'submit_grievance_dialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.session,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.onSignOut,
  });

  final PortalSession session;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final VoidCallback onSignOut;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isCommitteeView = false;
  bool _demoMode = false;
  bool _escalatingBatch = false;
  String _selectedLevel = 'All';
  String _selectedStatus = 'All';
  String _searchQuery = '';
  bool _loading = true;
  bool _seededOnce = false;
  String? _error;

  List<Grievance> _allGrievances = [];
  final Map<int, List<GrievanceNote>> _demoNotes = {};
  int _nextDemoId = 105;

  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _isCommitteeView = widget.session.isCommittee;
    if (widget.session.isCommittee) {
      _selectedLevel = 'All';
    }
    _loadGrievances(seedIfEmpty: true);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadGrievances({bool seedIfEmpty = false}) async {
    if (_demoMode) {
      setState(() {
        _loading = false;
        _error = null;
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      var list = await client.grievance.getGrievances();
      if (seedIfEmpty && !_seededOnce && list.isEmpty) {
        _seededOnce = true;
        final inserted = await client.grievance.seedDemoData();
        if (inserted > 0) {
          list = await client.grievance.getGrievances();
        }
      }
      if (!mounted) return;
      setState(() {
        _allGrievances = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Serverpod backend offline at localhost:8080 ($e)';
        _loading = false;
      });
    }
  }

  void _activateDemoPreview() {
    final now = DateTime.now().toUtc();
    final samples = <Grievance>[
      Grievance(
        id: 101,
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
      Grievance(
        id: 102,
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
      Grievance(
        id: 103,
        title: 'Delay in 5th Semester re-evaluation results',
        description:
            'Re-evaluation applications for Mathematics-III were submitted 6 weeks ago, but the updated marksheet is still not published on the portal.',
        category: 'Academics & Exams',
        level: 'University',
        status: 'Submitted',
        studentName: 'Priya Singh',
        studentRollNo: '0901IT221009',
        createdAt: now.subtract(const Duration(hours: 18)),
        updatedAt: now.subtract(const Duration(hours: 18)),
      ),
      Grievance(
        id: 104,
        title: 'Library Wi-Fi dead zone near Reading Hall C',
        description:
            'Students sitting in the back rows of Reading Hall C lose Wi-Fi connectivity repeatedly during evening study hours.',
        category: 'Library & Wi-Fi',
        level: 'Institute',
        status: 'Resolved',
        studentName: 'Karthik Joshi',
        studentRollNo: '0901CS231072',
        createdAt: now.subtract(const Duration(days: 5)),
        updatedAt: now.subtract(const Duration(hours: 2)),
      ),
    ];

    _demoNotes
      ..clear()
      ..addAll({
        101: [
          GrievanceNote(
            id: 1,
            grievanceId: 101,
            authorName: 'Rohan Verma',
            authorRole: 'Student',
            note: 'Grievance filed under Department level (Hostel).',
            actionType: 'Submitted',
            createdAt: now.subtract(const Duration(days: 3)),
          ),
          GrievanceNote(
            id: 2,
            grievanceId: 101,
            authorName: 'Dr. S. Kulkarni',
            authorRole: 'Department',
            note:
                'Escalated from Department to Institute: Maintenance requires budget approval from Estate Office.',
            actionType: 'Escalated',
            createdAt: now.subtract(const Duration(hours: 6)),
          ),
        ],
        102: [
          GrievanceNote(
            id: 3,
            grievanceId: 102,
            authorName: 'Ananya Gupta',
            authorRole: 'Student',
            note: 'Grievance filed under Department level (Lab Facilities).',
            actionType: 'Submitted',
            createdAt: now.subtract(const Duration(days: 2)),
          ),
          GrievanceNote(
            id: 4,
            grievanceId: 102,
            authorName: 'Lab In-Charge (ECE)',
            authorRole: 'Department',
            note:
                'Inspection completed. Vendor technician scheduled to visit tomorrow at 10:30 AM.',
            actionType: 'Under Review',
            createdAt: now.subtract(const Duration(hours: 12)),
          ),
        ],
        103: [
          GrievanceNote(
            id: 5,
            grievanceId: 103,
            authorName: 'Priya Singh',
            authorRole: 'Student',
            note: 'Grievance filed under University level (Academics & Exams).',
            actionType: 'Submitted',
            createdAt: now.subtract(const Duration(hours: 18)),
          ),
        ],
        104: [
          GrievanceNote(
            id: 6,
            grievanceId: 104,
            authorName: 'Karthik Joshi',
            authorRole: 'Student',
            note: 'Grievance filed under Institute level (Library & Wi-Fi).',
            actionType: 'Submitted',
            createdAt: now.subtract(const Duration(days: 5)),
          ),
          GrievanceNote(
            id: 7,
            grievanceId: 104,
            authorName: 'IT Network Team',
            authorRole: 'Institute',
            note:
                'Added a new Wi-Fi 6 access point near Reading Hall C pillar 4 and verified signal strength.',
            actionType: 'Resolved',
            createdAt: now.subtract(const Duration(hours: 2)),
          ),
        ],
      });

    setState(() {
      _demoMode = true;
      _error = null;
      _loading = false;
      _allGrievances = samples;
    });
  }

  DemoStoreBridge get _demoBridge => DemoStoreBridge(
        getGrievance: (id) {
          for (final g in _allGrievances) {
            if (g.id == id) return g;
          }
          return null;
        },
        getNotes: (id) => List<GrievanceNote>.from(_demoNotes[id] ?? []),
        addNote: (id, author, role, note) {
          final now = DateTime.now().toUtc();
          _demoNotes.putIfAbsent(id, () => []).add(
                GrievanceNote(
                  grievanceId: id,
                  authorName: author.isEmpty ? 'Committee Member' : author,
                  authorRole: role,
                  note: note,
                  actionType: 'Remark',
                  createdAt: now,
                ),
              );
          _allGrievances = _allGrievances
              .map((g) => g.id == id ? g.copyWith(updatedAt: now) : g)
              .toList();
          setState(() {});
        },
        updateStatus: (id, newStatus, author, role, remark) {
          final now = DateTime.now().toUtc();
          late Grievance updated;
          _allGrievances = _allGrievances.map((g) {
            if (g.id == id) {
              updated = g.copyWith(status: newStatus, updatedAt: now);
              return updated;
            }
            return g;
          }).toList();
          _demoNotes.putIfAbsent(id, () => []).add(
                GrievanceNote(
                  grievanceId: id,
                  authorName: author.isEmpty ? 'Committee Member' : author,
                  authorRole: role,
                  note: remark.isEmpty
                      ? 'Status changed to $newStatus.'
                      : remark,
                  actionType: newStatus,
                  createdAt: now,
                ),
              );
          setState(() {});
          return updated;
        },
        escalate: (id, author, role, reason) {
          final now = DateTime.now().toUtc();
          late Grievance updated;
          late String oldLevel;
          _allGrievances = _allGrievances.map((g) {
            if (g.id == id) {
              oldLevel = g.level;
              final next = GrievanceConstants.nextLevel(g.level);
              updated = g.copyWith(
                level: next,
                status: 'Escalated',
                updatedAt: now,
              );
              return updated;
            }
            return g;
          }).toList();
          _demoNotes.putIfAbsent(id, () => []).add(
                GrievanceNote(
                  grievanceId: id,
                  authorName: author.isEmpty ? '$oldLevel Committee' : author,
                  authorRole: role,
                  note: reason.isEmpty
                      ? 'Escalated from $oldLevel to ${updated.level} level.'
                      : 'Escalated from $oldLevel to ${updated.level}: $reason',
                  actionType: 'Escalated',
                  createdAt: now,
                ),
              );
          setState(() {});
          return updated;
        },
        deleteGrievance: (id) {
          _allGrievances.removeWhere((g) => g.id == id);
          _demoNotes.remove(id);
          setState(() {});
        },
      );

  Grievance _createDemoGrievance({
    required String title,
    required String description,
    required String category,
    required String level,
    required String studentName,
    required String studentRollNo,
  }) {
    final now = DateTime.now().toUtc();
    final safeName =
        studentName.isEmpty ? 'Anonymous Student' : studentName;
    final id = _nextDemoId++;
    final g = Grievance(
      id: id,
      title: title,
      description: description,
      category: category,
      level: level,
      status: 'Submitted',
      studentName: safeName,
      studentRollNo: studentRollNo,
      createdAt: now,
      updatedAt: now,
    );
    _allGrievances = [g, ..._allGrievances];
    _demoNotes[id] = [
      GrievanceNote(
        grievanceId: id,
        authorName: safeName,
        authorRole: 'Student',
        note: 'Grievance filed under $level level ($category).',
        actionType: 'Submitted',
        createdAt: now,
      ),
    ];
    setState(() {});
    return g;
  }

  List<Grievance> get _overdueEscalatable {
    return _allGrievances.where((g) {
      if (!GrievanceConstants.canEscalate(g.level, g.status)) return false;
      return GrievanceConstants.slaInfo(
        level: g.level,
        status: g.status,
        createdAt: g.createdAt,
      ).isOverdue;
    }).toList();
  }

  Future<void> _autoEscalateOverdue() async {
    final targets = _overdueEscalatable;
    if (targets.isEmpty) return;

    setState(() => _escalatingBatch = true);
    try {
      for (final g in targets) {
        final reason =
            'Auto-escalated by SLA Monitor (${GrievanceConstants.slaHoursForLevel(g.level)}h tier SLA breached).';
        if (_demoMode) {
          _demoBridge.escalate(g.id!, 'SLA Automation Engine', 'System', reason);
        } else {
          await client.grievance.escalateGrievance(
            g.id!,
            'SLA Automation Engine',
            'System',
            reason,
          );
        }
      }
      if (!_demoMode) {
        await _loadGrievances();
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Auto-escalated ${targets.length} SLA-breached ticket${targets.length == 1 ? '' : 's'}.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Auto-escalation failed: $e'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _escalatingBatch = false);
    }
  }

  void _showAuditReportDialog() {
    String csvEscape(String v) => '"${v.replaceAll('"', '""')}"';
    final buffer = StringBuffer()
      ..writeln(
        'ID,Title,Category,Priority,Tier,Status,SLA,Student,CreatedAt,UpdatedAt',
      );
    for (final g in _allGrievances) {
      final sla = GrievanceConstants.slaInfo(
        level: g.level,
        status: g.status,
        createdAt: g.createdAt,
      );
      buffer.writeln(
        [
          g.id,
          csvEscape(g.title),
          csvEscape(g.category),
          GrievanceConstants.priorityOf(g.category),
          g.level,
          g.status,
          csvEscape(sla.label),
          csvEscape(g.studentName),
          g.createdAt.toIso8601String(),
          g.updatedAt.toIso8601String(),
        ].join(','),
      );
    }
    final csv = buffer.toString();

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.assessment_rounded, color: GrievanceTheme.seed),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Redressal Audit Report (CSV)',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620, maxHeight: 360),
          child: SingleChildScrollView(
            child: SelectableText(
              csv,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: csv));
              if (ctx.mounted) Navigator.of(ctx).pop();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Audit CSV copied to clipboard.'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            icon: const Icon(Icons.copy_rounded, size: 17),
            label: const Text('Copy CSV'),
          ),
        ],
      ),
    );
  }

  List<Grievance> get _filtered {
    final q = _searchQuery.trim().toLowerCase();
    final list = _allGrievances.where((g) {
      if (_selectedLevel != 'All' && g.level != _selectedLevel) return false;
      if (_selectedStatus != 'All' && g.status != _selectedStatus) return false;
      if (q.isNotEmpty) {
        final hay =
            '${g.id} ${g.title} ${g.description} ${g.studentName} ${g.category} ${g.level} ${g.status} ${GrievanceConstants.priorityOf(g.category)}'
                .toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();
    list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  Future<void> _openSubmitDialog() async {
    final created = await showDialog<Grievance>(
      context: context,
      builder: (_) => SubmitGrievanceDialog(
        onDemoSubmit: _demoMode ? _createDemoGrievance : null,
        defaultName: widget.session.isCommittee ? '' : widget.session.displayName,
        defaultRollNo: widget.session.isCommittee ? '' : widget.session.rollNo,
      ),
    );
    if (created != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Grievance #${created.id} submitted to ${created.level}.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      if (!_demoMode) {
        await _loadGrievances();
      }
    }
  }

  Future<void> _openDetail(Grievance grievance) async {
    await showDialog<void>(
      context: context,
      builder: (_) => GrievanceDetailSheet(
        grievance: grievance,
        isCommitteeView: _isCommitteeView,
        demoBridge: _demoMode ? _demoBridge : null,
        defaultAuthorName: widget.session.displayName,
        onUpdated: () {
          if (_demoMode) {
            setState(() {});
          } else {
            _loadGrievances();
          }
        },
      ),
    );
  }

  void _showArchitectureDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.dns_rounded, color: GrievanceTheme.seed),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'How Serverpod Powers GrievanceHub',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ArchRow(
                icon: Icons.table_chart_rounded,
                title: 'PostgreSQL Tables (2 Normalized Models)',
                body:
                    '`grievance` (indexed by status & level) and `grievance_note` (cascade foreign key for audit timeline).',
              ),
              SizedBox(height: 12),
              _ArchRow(
                icon: Icons.api_rounded,
                title: 'Typed RPC Endpoint (`client.grievance`)',
                body:
                    'submitGrievance, getGrievances, getNotes, addNote, updateStatus, escalateGrievance, deleteGrievance, seedDemoData.',
              ),
              SizedBox(height: 12),
              _ArchRow(
                icon: Icons.timer_rounded,
                title: 'SLA Engine & Auto-Escalation',
                body:
                    'Tracks 24h (Dept) / 48h (Institute) / 72h (University) SLAs, flags CRITICAL harassment cases, and auto-escalates overdue tickets.',
              ),
              SizedBox(height: 12),
              _ArchRow(
                icon: Icons.assessment_rounded,
                title: 'NAAC-Ready Audit CSV Export',
                body:
                    'One-click export of full redressal logs, priorities, SLA status, and timestamps for committee reviews.',
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 900;

    final total = _allGrievances.length;
    final underReview =
        _allGrievances.where((g) => g.status == 'Under Review').length;
    final escalated =
        _allGrievances.where((g) => g.status == 'Escalated').length;
    final resolved = _allGrievances.where((g) => g.status == 'Resolved').length;
    final resolutionRate =
        total == 0 ? 0 : ((resolved / total) * 100).round();
    final overdueTargets = _overdueEscalatable;

    final deptCount =
        _allGrievances.where((g) => g.level == 'Department').length;
    final instCount =
        _allGrievances.where((g) => g.level == 'Institute').length;
    final univCount =
        _allGrievances.where((g) => g.level == 'University').length;

    final categoryCounts = <String, int>{};
    for (final g in _allGrievances) {
      categoryCounts[g.category] = (categoryCounts[g.category] ?? 0) + 1;
    }
    final topCategories = categoryCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final filtered = _filtered;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: GrievanceTheme.seed,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: GrievanceTheme.goldLight, width: 1.2),
              ),
              child: const Icon(
                Icons.balance_rounded,
                color: GrievanceTheme.goldLight,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'GrievanceHub',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                      color: cs.onSurface,
                    ),
                  ),
                  Text(
                    widget.session.isCommittee
                        ? '${widget.session.displayName} • ${widget.session.committeeTier} Tier'
                        : '${widget.session.displayName} • Student Portal',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: cs.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (isWide)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: _RoleSwitcher(
                isCommitteeView: _isCommitteeView,
                compact: false,
                onChanged: (val) => setState(() => _isCommitteeView = val),
              ),
            ),
          IconButton(
            tooltip: widget.isDarkMode ? 'Light mode' : 'Dark mode',
            onPressed: widget.onToggleTheme,
            icon: Icon(
              widget.isDarkMode
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
          ),
          IconButton(
            tooltip: 'How Serverpod powers this app',
            onPressed: _showArchitectureDialog,
            icon: const Icon(Icons.info_outline_rounded),
          ),
          IconButton(
            tooltip: _demoMode
                ? 'Try reconnecting to Serverpod'
                : 'Refresh from Serverpod',
            onPressed: _loading
                ? null
                : () {
                    if (_demoMode) {
                      setState(() => _demoMode = false);
                    }
                    _loadGrievances(seedIfEmpty: true);
                  },
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: 'Switch role / Sign out',
            onPressed: widget.onSignOut,
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: 6),
        ],
      ),
      floatingActionButton: !_isCommitteeView
          ? FloatingActionButton.extended(
              onPressed: _openSubmitDialog,
              backgroundColor: GrievanceTheme.seed,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text('File Grievance'),
            )
          : null,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: RefreshIndicator(
            onRefresh: _loadGrievances,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
                if (!isWide) ...[
                  Center(
                    child: _RoleSwitcher(
                      isCommitteeView: _isCommitteeView,
                      compact: width < 480,
                      onChanged: (val) => setState(() => _isCommitteeView = val),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                // Local Demo Preview Banner
                if (_demoMode)
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFFCD34D)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.science_rounded,
                          size: 18,
                          color: Color(0xFFB45309),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Interactive Local Demo Preview — changes stay in browser memory. Deploy to Serverpod Cloud for live PostgreSQL persistence.',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF92400E),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() => _demoMode = false);
                            _loadGrievances(seedIfEmpty: true);
                          },
                          child: const Text('Connect Live'),
                        ),
                      ],
                    ),
                  ),

                // Mode Banner
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: _isCommitteeView
                          ? [const Color(0xFF1F1A17), const Color(0xFF3E3029)]
                          : [
                              GrievanceTheme.seed,
                              GrievanceTheme.burgundyDeep,
                            ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: GrievanceTheme.gold.withValues(alpha: 0.45),
                      width: 1.2,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    _isCommitteeView
                                        ? 'COMMITTEE REDRESSAL CONSOLE'
                                        : 'STUDENT PORTAL',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: (_demoMode
                                            ? const Color(0xFFF59E0B)
                                            : (_error == null && !_loading
                                                ? const Color(0xFF10B981)
                                                : const Color(0xFFEF4444)))
                                        .withValues(alpha: 0.9),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.circle,
                                        size: 7,
                                        color: Colors.white,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        _demoMode
                                            ? 'DEMO PREVIEW'
                                            : (_error == null && !_loading
                                                ? 'SERVERPOD LIVE'
                                                : 'BACKEND OFFLINE'),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (total > 0)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.white.withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      '$resolutionRate% Resolved',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              _isCommitteeView
                                  ? 'Triage, SLA Monitor, Escalate & Resolve'
                                  : 'Track Every Complaint Across Campus Tiers',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _isCommitteeView
                                  ? 'Multi-tier escalation workflow with automated SLA breach detection, priority flagging, and audit CSV export.'
                                  : 'File hostel, exam, lab, or confidential complaints and track live timelines with transparent committee remarks.',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.88),
                                fontSize: 13.5,
                              ),
                            ),
                            if (_isCommitteeView && total > 0) ...[
                              const SizedBox(height: 14),
                              Wrap(
                                spacing: 10,
                                runSpacing: 8,
                                children: [
                                  FilledButton.icon(
                                    onPressed: (overdueTargets.isEmpty ||
                                            _escalatingBatch)
                                        ? null
                                        : _autoEscalateOverdue,
                                    style: FilledButton.styleFrom(
                                      backgroundColor: const Color(0xFFDC2626),
                                      foregroundColor: Colors.white,
                                    ),
                                    icon: _escalatingBatch
                                        ? const SizedBox(
                                            width: 14,
                                            height: 14,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Icon(
                                            Icons.auto_fix_high_rounded,
                                            size: 17,
                                          ),
                                    label: Text(
                                      overdueTargets.isEmpty
                                          ? 'All SLAs On Track'
                                          : 'Auto-Escalate Overdue (${overdueTargets.length})',
                                    ),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: _showAuditReportDialog,
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.white,
                                      side: BorderSide(
                                        color:
                                            Colors.white.withValues(alpha: 0.5),
                                      ),
                                    ),
                                    icon: const Icon(
                                      Icons.download_rounded,
                                      size: 17,
                                    ),
                                    label: const Text('Export Audit CSV'),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (isWide && !_isCommitteeView) ...[
                        const SizedBox(width: 20),
                        FilledButton.icon(
                          onPressed: _openSubmitDialog,
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: GrievanceTheme.seed,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 14,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.add_circle_outline_rounded),
                          label: const Text(
                            'File Grievance',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Stats Row
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = constraints.maxWidth >= 680 ? 4 : 2;
                    final itemWidth =
                        (constraints.maxWidth - (cols - 1) * 12) / cols;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _StatCard(
                          width: itemWidth,
                          label: 'Total Tickets',
                          value: '$total',
                          icon: Icons.folder_copy_rounded,
                          color: GrievanceTheme.seed,
                        ),
                        _StatCard(
                          width: itemWidth,
                          label: 'Under Review',
                          value: '$underReview',
                          icon: Icons.gavel_rounded,
                          color: const Color(0xFF9A6B16),
                        ),
                        _StatCard(
                          width: itemWidth,
                          label: 'Escalated',
                          value: '$escalated',
                          icon: Icons.trending_up_rounded,
                          color: const Color(0xFFB91C1C),
                        ),
                        _StatCard(
                          width: itemWidth,
                          label: 'Resolved',
                          value: '$resolved',
                          icon: Icons.verified_rounded,
                          color: const Color(0xFF1F6B4B),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 12),

                // Analytics Panel: Tier Breakdown + Top Categories
                if (total > 0)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.layers_rounded,
                                size: 16,
                                color: cs.onSurfaceVariant,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Escalation Tier Breakdown',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: cs.onSurface,
                                ),
                              ),
                              const Spacer(),
                              if (overdueTargets.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFEE2E2),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    '${overdueTargets.length} SLA Overdue',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFFB91C1C),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: SizedBox(
                              height: 10,
                              child: Row(
                                children: [
                                  if (deptCount > 0)
                                    Expanded(
                                      flex: deptCount,
                                      child: Container(
                                        color: GrievanceTheme.levelColor(
                                          'Department',
                                        ),
                                      ),
                                    ),
                                  if (instCount > 0)
                                    Expanded(
                                      flex: instCount,
                                      child: Container(
                                        color: GrievanceTheme.levelColor(
                                          'Institute',
                                        ),
                                      ),
                                    ),
                                  if (univCount > 0)
                                    Expanded(
                                      flex: univCount,
                                      child: Container(
                                        color: GrievanceTheme.levelColor(
                                          'University',
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 16,
                            runSpacing: 6,
                            children: [
                              _TierLegend(
                                label: 'Department (24h)',
                                count: deptCount,
                                color: GrievanceTheme.levelColor('Department'),
                              ),
                              _TierLegend(
                                label: 'Institute (48h)',
                                count: instCount,
                                color: GrievanceTheme.levelColor('Institute'),
                              ),
                              _TierLegend(
                                label: 'University (72h)',
                                count: univCount,
                                color: GrievanceTheme.levelColor('University'),
                              ),
                            ],
                          ),
                          if (topCategories.isNotEmpty) ...[
                            const Divider(height: 22),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: topCategories.map((entry) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: cs.surfaceContainerHighest
                                        .withValues(alpha: 0.6),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        GrievanceTheme.categoryIcon(entry.key),
                                        size: 13,
                                        color: cs.onSurfaceVariant,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        '${entry.key}: ${entry.value}',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: cs.onSurface,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 14),

                // Error Banner with opt-in Demo Preview
                if (_error != null && !_demoMode)
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFFECACA)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.cloud_off_rounded,
                              color: Color(0xFFDC2626),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _error!,
                                style: const TextStyle(
                                  color: Color(0xFF991B1B),
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            FilledButton.icon(
                              onPressed: _activateDemoPreview,
                              style: FilledButton.styleFrom(
                                backgroundColor: GrievanceTheme.navy,
                              ),
                              icon: const Icon(
                                Icons.play_arrow_rounded,
                                size: 18,
                              ),
                              label: const Text(
                                'Explore Interactive Demo Preview',
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: () =>
                                  _loadGrievances(seedIfEmpty: true),
                              icon: const Icon(Icons.refresh_rounded, size: 17),
                              label: const Text('Retry Backend'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                // Filters Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _searchController,
                          onChanged: (v) => setState(() => _searchQuery = v),
                          decoration: InputDecoration(
                            hintText:
                                'Search by ticket #, title, student, category, priority, or tier...',
                            prefixIcon: const Icon(Icons.search_rounded),
                            suffixIcon: _searchQuery.isEmpty
                                ? null
                                : IconButton(
                                    icon: const Icon(Icons.clear_rounded),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() => _searchQuery = '');
                                    },
                                  ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              'Tier:',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            ...['All', ...GrievanceConstants.levels].map((lvl) {
                              final selected = _selectedLevel == lvl;
                              final count = lvl == 'All'
                                  ? _allGrievances.length
                                  : _allGrievances
                                      .where((g) => g.level == lvl)
                                      .length;
                              return ChoiceChip(
                                label: Text('$lvl ($count)'),
                                selected: selected,
                                onSelected: (_) =>
                                    setState(() => _selectedLevel = lvl),
                              );
                            }),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              'Status:',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            ...['All', ...GrievanceConstants.statuses].map((st) {
                              final selected = _selectedStatus == st;
                              return ChoiceChip(
                                label: Text(st),
                                selected: selected,
                                onSelected: (_) =>
                                    setState(() => _selectedStatus = st),
                              );
                            }),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Ticket List
                if (_loading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 64),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (filtered.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(36),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.inbox_rounded,
                            size: 48,
                            color: Color(0xFF94A3B8),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'No matching grievances',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: cs.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Try clearing your filters, launching demo preview, or filing a new complaint.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: cs.onSurfaceVariant),
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 10,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: [
                              FilledButton.icon(
                                onPressed: _openSubmitDialog,
                                icon: const Icon(Icons.add_rounded),
                                label: const Text('File Grievance'),
                              ),
                              if (!_demoMode && _error != null)
                                OutlinedButton.icon(
                                  onPressed: _activateDemoPreview,
                                  icon: const Icon(Icons.play_arrow_rounded),
                                  label: const Text('Load Demo Preview'),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...filtered.map(
                    (g) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _GrievanceCard(
                        grievance: g,
                        isCommitteeView: _isCommitteeView,
                        onTap: () => _openDetail(g),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleSwitcher extends StatelessWidget {
  const _RoleSwitcher({
    required this.isCommitteeView,
    required this.compact,
    required this.onChanged,
  });

  final bool isCommitteeView;
  final bool compact;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<bool>(
      segments: [
        ButtonSegment<bool>(
          value: false,
          icon: const Icon(Icons.school_rounded, size: 17),
          label: Text(
            compact ? 'Student' : 'Student View',
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.visible,
          ),
        ),
        ButtonSegment<bool>(
          value: true,
          icon: const Icon(Icons.admin_panel_settings_rounded, size: 17),
          label: Text(
            compact ? 'Committee' : 'Committee View',
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.visible,
          ),
        ),
      ],
      selected: {isCommitteeView},
      onSelectionChanged: (set) => onChanged(set.first),
      showSelectedIcon: false,
      style: ButtonStyle(
        padding: WidgetStateProperty.all(
          EdgeInsets.symmetric(horizontal: compact ? 12 : 16, vertical: 10),
        ),
      ),
    );
  }
}

class _TierLegend extends StatelessWidget {
  const _TierLegend({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          '$label: $count',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ArchRow extends StatelessWidget {
  const _ArchRow({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 19, color: GrievanceTheme.seed),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                body,
                style: TextStyle(
                  fontSize: 12.5,
                  color: cs.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.width,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final double width;
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      width: width,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: cs.onSurface,
                    ),
                  ),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      color: cs.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GrievanceCard extends StatelessWidget {
  const _GrievanceCard({
    required this.grievance,
    required this.isCommitteeView,
    required this.onTap,
  });

  final Grievance grievance;
  final bool isCommitteeView;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '#${grievance.id}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: cs.primary,
                    ),
                  ),
                  StatusBadge(status: grievance.status),
                  LevelBadge(level: grievance.level),
                  PriorityBadge(category: grievance.category),
                  SlaBadge(
                    level: grievance.level,
                    status: grievance.status,
                    createdAt: grievance.createdAt,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                grievance.title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                grievance.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  color: cs.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    GrievanceTheme.categoryIcon(grievance.category),
                    size: 14,
                    color: cs.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${grievance.category} • ${grievance.studentName} • ${GrievanceTheme.formatRelative(grievance.updatedAt)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: cs.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    isCommitteeView ? 'Review & Act →' : 'View Timeline →',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: cs.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
