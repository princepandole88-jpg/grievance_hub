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

/// Page 1: Judicial Role Selection Screen — shows ONLY the two portal options.
/// Clicking either card navigates to the dedicated [RoleLoginScreen] page.
class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.onAuthenticated,
  });

  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final ValueChanged<PortalSession> onAuthenticated;

  void _openLoginPage(BuildContext context, {required bool isCommittee}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RoleLoginScreen(
          isCommittee: isCommittee,
          isDarkMode: isDarkMode,
          onToggleTheme: onToggleTheme,
          onAuthenticated: (session) {
            Navigator.of(context).pop();
            onAuthenticated(session);
          },
        ),
      ),
    );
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
            tooltip: isDarkMode ? 'Light mode' : 'Dark mode',
            onPressed: onToggleTheme,
            icon: Icon(
              isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Judicial Emblem
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        GrievanceTheme.seed,
                        GrievanceTheme.burgundyDeep,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: GrievanceTheme.goldLight,
                      width: 1.8,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: GrievanceTheme.seed.withValues(alpha: 0.3),
                        blurRadius: 22,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.balance_rounded,
                    color: GrievanceTheme.goldLight,
                    size: 36,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'GRIEVANCEHUB',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.8,
                    color: isDarkMode
                        ? GrievanceTheme.goldLight
                        : GrievanceTheme.gold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Student Grievance Redressal Tribunal',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.w800,
                    color: cs.onSurface,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Select your portal to proceed to sign in.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.5,
                    color: cs.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 28),

                // Two Grand Portal Option Cards
                Flex(
                  direction: isWide ? Axis.horizontal : Axis.vertical,
                  children: [
                    Expanded(
                      flex: isWide ? 1 : 0,
                      child: _PortalEntryCard(
                        icon: Icons.school_rounded,
                        accent: GrievanceTheme.seed,
                        darkAccent: GrievanceTheme.goldLight,
                        tag: 'PETITIONER',
                        title: 'Student Portal',
                        subtitle:
                            'File hostel, exam, lab, or confidential complaints and monitor live redressal timelines.',
                        actionLabel: 'Continue as Student',
                        onTap: () => _openLoginPage(context, isCommittee: false),
                      ),
                    ),
                    SizedBox(width: isWide ? 18 : 0, height: isWide ? 0 : 14),
                    Expanded(
                      flex: isWide ? 1 : 0,
                      child: _PortalEntryCard(
                        icon: Icons.gavel_rounded,
                        accent: GrievanceTheme.navy,
                        darkAccent: const Color(0xFFD8B75A),
                        tag: 'AUTHORITY',
                        title: 'Committee / Authority',
                        subtitle:
                            'Review cases across Department, Institute & University tiers, enforce SLAs, and export audit records.',
                        actionLabel: 'Continue as Authority',
                        onTap: () => _openLoginPage(context, isCommittee: true),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 28,
                      height: 1.5,
                      color: GrievanceTheme.gold.withValues(alpha: 0.5),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        'JUSTICE • TRANSPARENCY • ACCOUNTABILITY',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Container(
                      width: 28,
                      height: 1.5,
                      color: GrievanceTheme.gold.withValues(alpha: 0.5),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PortalEntryCard extends StatelessWidget {
  const _PortalEntryCard({
    required this.icon,
    required this.accent,
    required this.darkAccent,
    required this.tag,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onTap,
  });

  final IconData icon;
  final Color accent;
  final Color darkAccent;
  final String tag;
  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;
    final effectiveAccent = isDark ? darkAccent : accent;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isDark ? GrievanceTheme.darkBorder : GrievanceTheme.borderLight,
          width: 1.2,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: effectiveAccent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: effectiveAccent.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Icon(icon, color: effectiveAccent, size: 26),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: GrievanceTheme.gold.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      tag,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                        color: isDark
                            ? GrievanceTheme.goldLight
                            : const Color(0xFF8C6220),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                title,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 13.5,
                  color: cs.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      actionLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: effectiveAccent,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 17,
                    color: effectiveAccent,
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

/// Page 2: Dedicated Login Form for the selected role (Name, Roll/Tier, Password).
class RoleLoginScreen extends StatefulWidget {
  const RoleLoginScreen({
    super.key,
    required this.isCommittee,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.onAuthenticated,
  });

  final bool isCommittee;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final ValueChanged<PortalSession> onAuthenticated;

  @override
  State<RoleLoginScreen> createState() => _RoleLoginScreenState();
}

class _RoleLoginScreenState extends State<RoleLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _rollController = TextEditingController();
  final _passwordController = TextEditingController();
  String _selectedTier = 'Department';
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _rollController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final rawName = _nameController.text.trim();
    if (widget.isCommittee) {
      widget.onAuthenticated(
        PortalSession(
          isCommittee: true,
          displayName:
              rawName.isEmpty ? '$_selectedTier Committee Member' : rawName,
          committeeTier: _selectedTier,
        ),
      );
    } else {
      widget.onAuthenticated(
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = widget.isCommittee
        ? (isDark ? GrievanceTheme.goldLight : GrievanceTheme.navy)
        : (isDark ? GrievanceTheme.goldLight : GrievanceTheme.seed);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          tooltip: 'Back to role selection',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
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
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
                side: BorderSide(
                  color: GrievanceTheme.gold.withValues(alpha: 0.45),
                  width: 1.4,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: GrievanceTheme.gold.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Icon(
                            widget.isCommittee
                                ? Icons.gavel_rounded
                                : Icons.school_rounded,
                            color: accent,
                            size: 28,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        widget.isCommittee
                            ? 'Committee / Authority Login'
                            : 'Student Portal Login',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.isCommittee
                            ? 'Enter your credentials and academic tier to open the tribunal console.'
                            : 'Enter your name, roll number, and password to access your portal.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: widget.isCommittee
                              ? 'Officer / Member Name *'
                              : 'Full Name (leave blank for anonymous)',
                          hintText: widget.isCommittee
                              ? 'e.g., Dr. S. Kulkarni'
                              : 'e.g., Aarav Sharma',
                          prefixIcon: Icon(
                            widget.isCommittee
                                ? Icons.badge_outlined
                                : Icons.person_outline_rounded,
                          ),
                        ),
                        validator: widget.isCommittee
                            ? (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Please enter your officer or member name.';
                                }
                                return null;
                              }
                            : null,
                      ),
                      const SizedBox(height: 14),
                      if (widget.isCommittee)
                        DropdownButtonFormField<String>(
                          isExpanded: true,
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
                                    '$tier (${GrievanceConstants.slaHoursForLevel(tier)}h SLA)',
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _selectedTier = v);
                          },
                        )
                      else
                        TextFormField(
                          controller: _rollController,
                          decoration: const InputDecoration(
                            labelText: 'Roll / Enrollment Number *',
                            hintText: 'e.g., 0901CS231042',
                            prefixIcon: Icon(Icons.numbers_rounded),
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Please enter your roll / enrollment number.';
                            }
                            return null;
                          },
                        ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          labelText: 'Password *',
                          hintText: 'Enter password',
                          prefixIcon: const Icon(Icons.lock_outline_rounded),
                          suffixIcon: IconButton(
                            tooltip: _obscurePassword
                                ? 'Show password'
                                : 'Hide password',
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().length < 4) {
                            return 'Enter at least 4 characters (demo login).';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 22),
                      FilledButton.icon(
                        onPressed: _submit,
                        style: FilledButton.styleFrom(
                          backgroundColor: widget.isCommittee
                              ? GrievanceTheme.navy
                              : GrievanceTheme.seed,
                          foregroundColor: GrievanceTheme.goldLight,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: const BorderSide(
                              color: GrievanceTheme.gold,
                              width: 1,
                            ),
                          ),
                        ),
                        icon: const Icon(Icons.login_rounded),
                        label: Text(
                          widget.isCommittee
                              ? 'Sign In to Committee Console'
                              : 'Sign In to Student Portal',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Demo Mode: Any password (4+ chars) is accepted for judging.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
