import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/redmine_api_service.dart';
import '../../../core/models/models.dart';
import '../../projects/providers/projects_provider.dart';
import '../providers/issues_provider.dart';

class IssueFormScreen extends ConsumerStatefulWidget {
  final int? issueId;

  const IssueFormScreen({super.key, this.issueId});

  @override
  ConsumerState<IssueFormScreen> createState() => _IssueFormScreenState();
}

class _IssueFormScreenState extends ConsumerState<IssueFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _estimatedHoursController = TextEditingController();
  final _doneRatioController = TextEditingController();

  int? _selectedProjectId;
  int? _selectedTrackerId;
  int? _selectedStatusId;
  int? _selectedPriorityId;
  int? _selectedAssigneeId;
  DateTime? _startDate;
  DateTime? _dueDate;
  bool _isLoading = false;
  bool _initialized = false;

  @override
  void dispose() {
    _subjectController.dispose();
    _descriptionController.dispose();
    _estimatedHoursController.dispose();
    _doneRatioController.dispose();
    super.dispose();
  }

  void _initFromIssue(Issue issue) {
    if (_initialized) return;
    _initialized = true;
    _subjectController.text = issue.subject;
    _descriptionController.text = issue.description ?? '';
    _estimatedHoursController.text = issue.estimatedHours?.toString() ?? '';
    _doneRatioController.text = issue.doneRatio?.toString() ?? '';
    _selectedProjectId = issue.project.id;
    _selectedTrackerId = issue.tracker?.id;
    _selectedStatusId = issue.status?.id;
    _selectedPriorityId = issue.priority?.id;
    _selectedAssigneeId = issue.assignedTo?.id;
    _startDate = issue.startDate;
    _dueDate = issue.dueDate;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final data = <String, dynamic>{
      'subject': _subjectController.text,
      'project_id': _selectedProjectId,
      if (_selectedTrackerId != null) 'tracker_id': _selectedTrackerId,
      if (_selectedStatusId != null) 'status_id': _selectedStatusId,
      if (_selectedPriorityId != null) 'priority_id': _selectedPriorityId,
      if (_selectedAssigneeId != null) 'assigned_to_id': _selectedAssigneeId,
      if (_descriptionController.text.isNotEmpty)
        'description': _descriptionController.text,
      if (_estimatedHoursController.text.isNotEmpty)
        'estimated_hours': double.tryParse(_estimatedHoursController.text),
      if (_doneRatioController.text.isNotEmpty)
        'done_ratio': int.tryParse(_doneRatioController.text),
      if (_startDate != null)
        'start_date': _startDate!.toIso8601String().split('T').first,
      if (_dueDate != null)
        'due_date': _dueDate!.toIso8601String().split('T').first,
    };

    try {
      final api = ref.read(redmineApiServiceProvider);
      if (widget.issueId != null) {
        await api.updateIssue(widget.issueId!, data);
      } else {
        await api.createIssue(data);
      }
      ref.invalidate(issuesProvider);
      if (mounted) context.go('/issues');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('저장 실패: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final projects = ref.watch(projectsProvider);
    final trackers = ref.watch(trackersProvider);
    final statuses = ref.watch(issueStatusesProvider);
    final priorities = ref.watch(prioritiesProvider);

    if (widget.issueId != null) {
      final issueAsync = ref.watch(issueDetailProvider(widget.issueId!));
      issueAsync.whenData((issue) => _initFromIssue(issue));
    }

    final isEdit = widget.issueId != null;

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => context.go('/issues'),
                  ),
                  Text(
                    isEdit ? '이슈 수정' : '새 이슈',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: Column(
                  children: [
                    // Project
                    projects.when(
                      data: (list) => DropdownButtonFormField<int>(
                        initialValue: _selectedProjectId,
                        decoration:
                            const InputDecoration(labelText: '프로젝트 *'),
                        items: list
                            .map((p) => DropdownMenuItem(
                                value: p.id, child: Text(p.name)))
                            .toList(),
                        validator: (v) => v == null ? '프로젝트를 선택하세요' : null,
                        onChanged: (v) =>
                            setState(() => _selectedProjectId = v),
                      ),
                      loading: () => const LinearProgressIndicator(),
                      error: (e, _) => Text('Error: $e'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _subjectController,
                      decoration: const InputDecoration(labelText: '제목 *'),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? '제목을 입력하세요' : null,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: trackers.when(
                            data: (list) => DropdownButtonFormField<int>(
                              initialValue: _selectedTrackerId,
                              decoration:
                                  const InputDecoration(labelText: '트래커'),
                              items: list
                                  .map((t) => DropdownMenuItem(
                                      value: t.id, child: Text(t.name)))
                                  .toList(),
                              onChanged: (v) =>
                                  setState(() => _selectedTrackerId = v),
                            ),
                            loading: () => const LinearProgressIndicator(),
                            error: (_, _) => const SizedBox.shrink(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: statuses.when(
                            data: (list) => DropdownButtonFormField<int>(
                              initialValue: _selectedStatusId,
                              decoration:
                                  const InputDecoration(labelText: '상태'),
                              items: list
                                  .map((s) => DropdownMenuItem(
                                      value: s.id, child: Text(s.name)))
                                  .toList(),
                              onChanged: (v) =>
                                  setState(() => _selectedStatusId = v),
                            ),
                            loading: () => const LinearProgressIndicator(),
                            error: (_, _) => const SizedBox.shrink(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: priorities.when(
                            data: (list) => DropdownButtonFormField<int>(
                              initialValue: _selectedPriorityId,
                              decoration:
                                  const InputDecoration(labelText: '우선순위'),
                              items: list
                                  .map((p) => DropdownMenuItem(
                                      value: p.id, child: Text(p.name)))
                                  .toList(),
                              onChanged: (v) =>
                                  setState(() => _selectedPriorityId = v),
                            ),
                            loading: () => const LinearProgressIndicator(),
                            error: (_, _) => const SizedBox.shrink(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _doneRatioController,
                            decoration:
                                const InputDecoration(labelText: '진행률 (%)'),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(labelText: '설명'),
                      maxLines: 5,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _estimatedHoursController,
                            decoration:
                                const InputDecoration(labelText: '예상 시간(h)'),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DatePickerField(
                            label: '시작일',
                            value: _startDate,
                            onChanged: (d) =>
                                setState(() => _startDate = d),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DatePickerField(
                            label: '완료일',
                            value: _dueDate,
                            onChanged: (d) =>
                                setState(() => _dueDate = d),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        FilledButton(
                          onPressed: _isLoading ? null : _submit,
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2),
                                )
                              : Text(isEdit ? '수정' : '생성'),
                        ),
                        const SizedBox(width: 12),
                        OutlinedButton(
                          onPressed: () => context.go('/issues'),
                          child: const Text('취소'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DatePickerField extends StatelessWidget {
  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;

  const _DatePickerField({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: value ?? DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        if (date != null) onChanged(date);
      },
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Text(
          value != null
              ? '${value!.year}-${value!.month.toString().padLeft(2, '0')}-${value!.day.toString().padLeft(2, '0')}'
              : '선택',
          style: value == null
              ? TextStyle(color: Theme.of(context).hintColor)
              : null,
        ),
      ),
    );
  }
}
