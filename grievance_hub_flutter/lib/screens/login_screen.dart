// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../ui/grievance_theme.dart';

class PortalSession {
  const PortalSession({
    required this.isCommittee,
    required this.displayName,
    this.rollNo = '',
    this.committeeTier = 'Department',
  });

  final bool isCommittee;
  final String displayName;
  final String rollNo;
  final String committeeTier;
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.onEnterPortal,
  });

  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final ValueChanged<PortalSession> onEnterPortal;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isCommittee = false;
  String _selectedTier = 'Department';
  final _nameController = TextEditingController();
  final _rollController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _rollController.dispose();
    super.dispose();
  }

  void _enter() {
    final rawName = _nameController.text.trim();
    if (_isCommittee) {
      widget.onEnterPortal(
        PortalSession(
          isCommittee: true,
          displayName:
              rawName.isEmpty ? '$_selectedTier Committee Member' : rawName,
          committeeTier: _selectedTier,
        ),
      );
    } else {
      widget.onEnterPortal(
        PortalSession(
          isCommittee: false,
          displayName: rawName.isEmpty ? 'Anonymous Student' : rawName,
          rollNo: _rollController.text.trim(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isWide = MediaQuery.sizeOf(context).width >= 680;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: widget.isDarkMode ? 'Light mode' : 'Dark mode',
            onPressed: widget.onToggleTheme,
            icon: Icon(
              widget.isDarkMode
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Brand Mark
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1D4ED8), Color(0xFF0284C7)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: GrievanceTheme.seed.withValues(alpha: 0.28),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.balance_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Welcome to GrievanceHub',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: cs.onSurface,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Multi-tier Student Grievance Redressal System • Powered by Serverpod',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: cs.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),

                // Role Selection Cards
                Flex(
                  direction: isWide ? Axis.horizontal : Axis.vertical,
                  children: [
                    Expanded(
                      flex: isWide ? 1 : 0,
                      child: _RoleOptionCard(
                        selected: !_isCommittee,
                        icon: Icons.school_rounded,
                        accent: const Color(0xFF1D4ED8),
                        title: 'Student',
                        subtitle:
                            'File hostel, exam, lab, or confidential complaints and track live timelines.',
                        onTap: () => setState(() => _isCommittee = false),
                      ),
                    ),
                    SizedBox(width: isWide ? 14 : 0, height: isWide ? 0 : 12),
                    Expanded(
                      flex: isWide ? 1 : 0,
                      child: _RoleOptionCard(
                        selected: _isCommittee,
                        icon: Icons.admin_panel_settings_rounded,
                        accent: const Color(0xFF0F172A),
                        darkAccent: const Color(0xFF7C3AED),
                        title: 'Committee / Authority',
                        subtitle:
                            'Triage tickets across Department, Institute & University tiers and monitor SLAs.',
                        onTap: () => setState(() => _isCommittee = true),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Entry Form Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(
                              _isCommittee
                                  ? Icons.verified_user_rounded
                                  : Icons.person_rounded,
                              size: 18,
                              color: cs.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _isCommittee
                                    ? 'Sign in to Committee Console'
                                    : 'Sign in to Student Portal',
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                  color: cs.onSurface,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: cs.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'Quick Access',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: cs.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (_isCommittee) ...[
                          TextField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: 'Officer / Member Name (optional)',
                              hintText: 'e.g., Dr. S. Kulkarni',
                              prefixIcon: Icon(Icons.badge_outlined),
                            ),
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedTier,
                            decoration: const InputDecoration(
                              labelText: 'Academic Tier',
                              prefixIcon: Icon(Icons.layers_rounded),
                            ),
                            items: GrievanceConstants.levels
                                .map(
                                  (tier) => DropdownMenuItem(
                                    value: tier,
                                    child: Text(
                                      '$tier Committee (${GrievanceConstants.slaHoursForLevel(tier)}h SLA)',
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _selectedTier = v);
                            },
                          ),
                        ] else ...[
                          TextField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: 'Your Name (optional)',
                              hintText: 'Leave blank to continue anonymously',
                              prefixIcon: Icon(Icons.person_outline_rounded),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _rollController,
                            decoration: const InputDecoration(
                              labelText: 'Roll / Enrollment ID (optional)',
                              hintText: 'e.g., 0901CS231042',
                              prefixIcon: Icon(Icons.numbers_rounded),
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        FilledButton.icon(
                          onPressed: _enter,
                          style: FilledButton.styleFrom(
                            backgroundColor: _isCommittee
                                ? (widget.isDarkMode
                                    ? const Color(0xFF7C3AED)
                                    : const Color(0xFF0F172A))
                                : GrievanceTheme.seed,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.arrow_forward_rounded),
                          label: Text(
                            _isCommittee
                                ? 'Enter Committee Console'
                                : 'Enter Student Portal',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Hackathon Demo Mode — No password required. Harassment reports support full anonymity.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: cs.onSurfaceVariant,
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

class _RoleOptionCard extends StatelessWidget {
  const _RoleOptionCard({
    required this.selected,
    required this.icon,
    required this.accent,
    this.darkAccent,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final Color accent;
  final Color? darkAccent;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;
    final effectiveAccent = (isDark && darkAccent != null) ? darkAccent! : accent;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: selected
              ? effectiveAccent
              : (isDark ? GrievanceTheme.darkBorder : const Color(0xFFE2E8F0)),
          width: selected ? 2.2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: effectiveAccent.withValues(alpha: selected ? 0.16 : 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: effectiveAccent, size: 22),
                  ),
                  const Spacer(),
                  Icon(
                    selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: selected ? effectiveAccent : cs.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12.5,
                  color: cs.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
