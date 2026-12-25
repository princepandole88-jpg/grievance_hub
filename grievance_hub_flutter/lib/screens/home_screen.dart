// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:grievance_hub_client/grievance_hub_client.dart';

import '../client.dart';
import '../ui/grievance_theme.dart';
import 'grievance_detail_sheet.dart';
import 'submit_grievance_dialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isCommitteeView = false;
  String _selectedLevel = 'All';
  String _selectedStatus = 'All';
  String _searchQuery = '';
  bool _loading = true;
  bool _seededOnce = false;
  String? _error;

  List<Grievance> _allGrievances = [];
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadGrievances(seedIfEmpty: true);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadGrievances({bool seedIfEmpty = false}) async {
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
        _error = 'Unable to reach Serverpod backend: $e';
        _loading = false;
      });
    }
  }

  List<Grievance> get _filtered {
    final q = _searchQuery.trim().toLowerCase();
    return _allGrievances.where((g) {
      if (_selectedLevel != 'All' && g.level != _selectedLevel) return false;
      if (_selectedStatus != 'All' && g.status != _selectedStatus) return false;
      if (q.isNotEmpty) {
        final hay =
            '${g.id} ${g.title} ${g.description} ${g.studentName} ${g.category} ${g.level} ${g.status}'
                .toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();
  }

  Future<void> _openSubmitDialog() async {
    final created = await showDialog<Grievance>(
      context: context,
      builder: (_) => const SubmitGrievanceDialog(),
    );
    if (created != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Grievance #${created.id} submitted to ${created.level}.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      await _loadGrievances();
    }
  }

  Future<void> _openDetail(Grievance grievance) async {
    await showDialog<void>(
      context: context,
      builder: (_) => GrievanceDetailSheet(
        grievance: grievance,
        isCommitteeView: _isCommitteeView,
        onUpdated: () => _loadGrievances(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 820;

    final total = _allGrievances.length;
    final underReview =
        _allGrievances.where((g) => g.status == 'Under Review').length;
    final escalated =
        _allGrievances.where((g) => g.status == 'Escalated').length;
    final resolved = _allGrievances.where((g) => g.status == 'Resolved').length;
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
              ),
              child: const Icon(
                Icons.balance_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'GrievanceHub',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    color: GrievanceTheme.navy,
                  ),
                ),
                Text(
                  'Student Grievance Redressal • Powered by Serverpod',
                  style: TextStyle(
                    fontSize: 11,
                    color: GrievanceTheme.slate,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          if (isWide)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: _RoleSwitcher(
                isCommitteeView: _isCommitteeView,
                onChanged: (val) => setState(() => _isCommitteeView = val),
              ),
            ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Refresh from Serverpod',
            onPressed: _loading ? null : () => _loadGrievances(),
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 8),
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
                      onChanged: (val) => setState(() => _isCommitteeView = val),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                // Mode Banner
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: _isCommitteeView
                          ? [const Color(0xFF0F172A), const Color(0xFF334155)]
                          : [const Color(0xFF1D4ED8), const Color(0xFF0284C7)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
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
                            const SizedBox(height: 10),
                            Text(
                              _isCommitteeView
                                  ? 'Triage, Remark, Escalate & Resolve'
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
                                  ? 'Multi-tier escalation workflow: Department → Institute → University. Every action is logged to PostgreSQL via Serverpod.'
                                  : 'File hostel, exam, lab, or campus complaints and follow live status timelines with transparent committee remarks.',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.88),
                                fontSize: 13.5,
                              ),
                            ),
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
                          color: const Color(0xFF1D4ED8),
                        ),
                        _StatCard(
                          width: itemWidth,
                          label: 'Under Review',
                          value: '$underReview',
                          icon: Icons.manage_search_rounded,
                          color: const Color(0xFFD97706),
                        ),
                        _StatCard(
                          width: itemWidth,
                          label: 'Escalated',
                          value: '$escalated',
                          icon: Icons.trending_up_rounded,
                          color: const Color(0xFFDC2626),
                        ),
                        _StatCard(
                          width: itemWidth,
                          label: 'Resolved',
                          value: '$resolved',
                          icon: Icons.check_circle_rounded,
                          color: const Color(0xFF059669),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 18),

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
                                'Search by ticket #, title, student, category, or tier...',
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
                            const Text(
                              'Tier:',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: GrievanceTheme.slate,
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
                            const Text(
                              'Status:',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: GrievanceTheme.slate,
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

                // Error Banner
                if (_error != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFFECACA)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          color: Color(0xFFDC2626),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _error!,
                            style: const TextStyle(color: Color(0xFF991B1B)),
                          ),
                        ),
                        TextButton(
                          onPressed: () => _loadGrievances(seedIfEmpty: true),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),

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
                          const Text(
                            'No matching grievances',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: GrievanceTheme.navy,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Try clearing your filters or file a new complaint.',
                            style: TextStyle(color: GrievanceTheme.slate),
                          ),
                          const SizedBox(height: 14),
                          FilledButton.icon(
                            onPressed: _openSubmitDialog,
                            icon: const Icon(Icons.add_rounded),
                            label: const Text('File Grievance'),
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
    required this.onChanged,
  });

  final bool isCommitteeView;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<bool>(
      segments: const [
        ButtonSegment<bool>(
          value: false,
          icon: Icon(Icons.school_rounded, size: 17),
          label: Text('Student View'),
        ),
        ButtonSegment<bool>(
          value: true,
          icon: Icon(Icons.admin_panel_settings_rounded, size: 17),
          label: Text('Committee View'),
        ),
      ],
      selected: {isCommitteeView},
      onSelectionChanged: (set) => onChanged(set.first),
      showSelectedIcon: false,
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
                  color: color.withValues(alpha: 0.12),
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
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: GrievanceTheme.navy,
                    ),
                  ),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      color: GrievanceTheme.slate,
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
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: GrievanceTheme.seed,
                    ),
                  ),
                  StatusBadge(status: grievance.status),
                  LevelBadge(level: grievance.level),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        GrievanceTheme.categoryIcon(grievance.category),
                        size: 14,
                        color: GrievanceTheme.slate,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        grievance.category,
                        style: const TextStyle(
                          fontSize: 12,
                          color: GrievanceTheme.slate,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                grievance.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: GrievanceTheme.navy,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                grievance.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: GrievanceTheme.slate,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.person_outline_rounded,
                    size: 15,
                    color: GrievanceTheme.slate,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${grievance.studentName} • Updated ${GrievanceTheme.formatRelative(grievance.updatedAt)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: GrievanceTheme.slate,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    isCommitteeView ? 'Review & Act →' : 'View Timeline →',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: GrievanceTheme.seed,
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
