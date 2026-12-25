// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:grievance_hub_client/grievance_hub_client.dart';

import '../client.dart';
import '../ui/grievance_theme.dart';

class SubmitGrievanceDialog extends StatefulWidget {
  const SubmitGrievanceDialog({
    super.key,
    this.onDemoSubmit,
    this.defaultName = '',
    this.defaultRollNo = '',
    this.existingGrievances = const [],
    this.onViewExisting,
  });

  final String defaultName;
  final String defaultRollNo;
  final List<Grievance> existingGrievances;
  final ValueChanged<int>? onViewExisting;

  /// Provided only when the user explicitly opted into Local Demo Preview mode.
  final Grievance Function({
    required String title,
    required String description,
    required String category,
    required String level,
    required String studentName,
    required String studentRollNo,
  })? onDemoSubmit;

  @override
  State<SubmitGrievanceDialog> createState() => _SubmitGrievanceDialogState();
}

class _SubmitGrievanceDialogState extends State<SubmitGrievanceDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _nameController = TextEditingController();
  final _rollController = TextEditingController();

  String _category = GrievanceConstants.categories.first;
  String _level = GrievanceConstants.levels.first;
  bool _submitting = false;
  String? _error;
  List<SimilarGrievanceMatch> _similarMatches = const [];

  @override
  void initState() {
    super.initState();
    if (widget.defaultName.isNotEmpty &&
        widget.defaultName != 'Anonymous Student') {
      _nameController.text = widget.defaultName;
    }
    if (widget.defaultRollNo.isNotEmpty) {
      _rollController.text = widget.defaultRollNo;
    }
    _titleController.addListener(_refreshRadar);
  }

  void _refreshRadar() {
    if (widget.existingGrievances.isEmpty) return;
    final matches = GrievanceConstants.findSimilar(
      queryTitle: _titleController.text,
      category: _category,
      candidates: widget.existingGrievances
          .where((g) => g.id != null)
          .map(
            (g) => (
              id: g.id!,
              title: g.title,
              category: g.category,
              level: g.level,
              status: g.status,
            ),
          ),
    );
    if (mounted) {
      setState(() => _similarMatches = matches);
    }
  }

                  @override
  void dispose() {
    _titleController.removeListener(_refreshRadar);
    _titleController.dispose();
    _descriptionController.dispose();
    _nameController.dispose();
    _rollController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final Grievance created;
      if (widget.onDemoSubmit != null) {
        created = widget.onDemoSubmit!(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          category: _category,
          level: _level,
          studentName: _nameController.text.trim(),
          studentRollNo: _rollController.text.trim(),
        );
      } else {
        created = await client.grievance.submitGrievance(
          _titleController.text.trim(),
          _descriptionController.text.trim(),
          _category,
          _level,
          _nameController.text.trim(),
          _rollController.text.trim(),
        );
      }
      if (mounted) {
        Navigator.of(context).pop<Grievance>(created);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to submit grievance: $e';
          _submitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: GrievanceTheme.seed.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.campaign_rounded,
                          color: GrievanceTheme.seed,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.onDemoSubmit != null
                                  ? 'File a Grievance (Demo Preview)'
                                  : 'File a New Grievance',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: GrievanceTheme.navy,
                              ),
                            ),
                            const Text(
                              'Routed directly to the selected redressal committee tier',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: GrievanceTheme.slate,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _submitting
                            ? null
                            : () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Complaint Title *',
                      hintText: 'e.g., Water cooler broken on 2nd floor',
                    ),
                    validator: (v) {
                      if (v == null || v.trim().length < 5) {
                        return 'Please enter a short title (at least 5 characters).';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _category,
                          decoration: const InputDecoration(
                            labelText: 'Category',
                          ),
                          items: GrievanceConstants.categories
                              .map(
                                (c) => DropdownMenuItem(
                                  value: c,
                                  child: Text(c, overflow: TextOverflow.ellipsis),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              setState(() => _category = v);
                              _refreshRadar();
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _level,
                          decoration: const InputDecoration(
                            labelText: 'Starting Tier',
                          ),
                          items: GrievanceConstants.levels
                              .map(
                                (l) => DropdownMenuItem(
                                  value: l,
                                  child: Text(l),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _level = v);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (_similarMatches.isNotEmpty) ...[
                    Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8EED2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: GrievanceTheme.gold.withValues(alpha: 0.7),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.radar_rounded,
                                color: Color(0xFF8C6220),
                                size: 18,
                              ),
                              SizedBox(width: 7),
                              Expanded(
                                child: Text(
                                  'Duplicate Issue Radar — Similar Active Case Found',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF5A3F10),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ..._similarMatches.map(
                            (m) => Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '#${m.id} ${m.title} (${m.matchPercent}% match • ${m.status} at ${m.level})',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF4A3410),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  if (widget.onViewExisting != null)
                                    TextButton(
                                      onPressed: () {
                                        Navigator.of(context).pop();
                                        widget.onViewExisting!(m.id);
                                      },
                                      style: TextButton.styleFrom(
                                        foregroundColor: GrievanceTheme.seed,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                        ),
                                      ),
                                      child: const Text(
                                        'View & +1',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (_category == 'Harassment / Ragging') ...[
                    Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEE2E2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFCA5A5)),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.shield_rounded,
                            color: Color(0xFF991B1B),
                            size: 20,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Confidential & CRITICAL Priority: You may leave your name blank to report anonymously. Routed with expedited SLA monitoring.',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: Color(0xFF991B1B),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Detailed Description *',
                      hintText:
                          'Describe what happened, location, and how many students are impacted...',
                      alignLabelWithHint: true,
                    ),
                    validator: (v) {
                      if (v == null || v.trim().length < 10) {
                        return 'Please provide a brief description (at least 10 characters).';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Your Name (optional)',
                            hintText: 'Leave blank for anonymous',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _rollController,
                          decoration: const InputDecoration(
                            labelText: 'Roll / ID (optional)',
                            hintText: 'e.g., 0901CS231042',
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEE2E2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _error!,
                        style: const TextStyle(
                          color: Color(0xFFB91C1C),
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: _submitting
                            ? null
                            : () => Navigator.of(context).pop(),
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(width: 10),
                      FilledButton.icon(
                        onPressed: _submitting ? null : _submit,
                        icon: _submitting
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.send_rounded, size: 18),
                        label: Text(
                          _submitting ? 'Submitting...' : 'Submit Grievance',
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: GrievanceTheme.seed,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
