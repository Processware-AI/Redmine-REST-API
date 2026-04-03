import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/redmine_api_service.dart';
import '../../projects/providers/projects_provider.dart';
import '../providers/time_entries_provider.dart';

class TimeEntryFormScreen extends ConsumerStatefulWidget {
  final int? timeEntryId;

  const TimeEntryFormScreen({super.key, this.timeEntryId});

  @override
  ConsumerState<TimeEntryFormScreen> createState() =>
      _TimeEntryFormScreenState();
}

class _TimeEntryFormScreenState extends ConsumerState<TimeEntryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _hoursController = TextEditingController();
  final _commentsController = TextEditingController();
  final _issueIdController = TextEditingController();

  int? _selectedProjectId;
  int? _selectedActivityId;
  DateTime _spentOn = DateTime.now();
  bool _isLoading = false;

  @override
  void dispose() {
    _hoursController.dispose();
    _commentsController.dispose();
    _issueIdController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final data = <String, dynamic>{
      'project_id': _selectedProjectId,
      'hours': double.parse(_hoursController.text),
      'activity_id': _selectedActivityId,
      'spent_on': '${_spentOn.year}-${_spentOn.month.toString().padLeft(2, '0')}-${_spentOn.day.toString().padLeft(2, '0')}',
      if (_commentsController.text.isNotEmpty)
        'comments': _commentsController.text,
      if (_issueIdController.text.isNotEmpty)
        'issue_id': int.tryParse(_issueIdController.text),
    };

    try {
      final api = ref.read(redmineApiServiceProvider);
      if (widget.timeEntryId != null) {
        await api.updateTimeEntry(widget.timeEntryId!, data);
      } else {
        await api.createTimeEntry(data);
      }
      ref.invalidate(timeEntriesProvider);
      if (mounted) context.go('/time-entries');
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
    final activities = ref.watch(timeEntryActivitiesProvider);
    final isEdit = widget.timeEntryId != null;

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
                    onPressed: () => context.go('/time-entries'),
                  ),
                  Text(
                    isEdit ? '시간 기록 수정' : '새 시간 기록',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Column(
                  children: [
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
                      controller: _issueIdController,
                      decoration:
                          const InputDecoration(labelText: '이슈 번호 (선택)'),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _hoursController,
                            decoration:
                                const InputDecoration(labelText: '시간 *'),
                            keyboardType: TextInputType.number,
                            validator: (v) {
                              if (v == null || v.isEmpty) return '시간을 입력하세요';
                              if (double.tryParse(v) == null) {
                                return '올바른 숫자를 입력하세요';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: activities.when(
                            data: (list) => DropdownButtonFormField<int>(
                              initialValue: _selectedActivityId,
                              decoration:
                                  const InputDecoration(labelText: '활동 *'),
                              items: list
                                  .map((a) => DropdownMenuItem(
                                      value: a.id, child: Text(a.name)))
                                  .toList(),
                              validator: (v) =>
                                  v == null ? '활동을 선택하세요' : null,
                              onChanged: (v) =>
                                  setState(() => _selectedActivityId = v),
                            ),
                            loading: () => const LinearProgressIndicator(),
                            error: (_, _) => const SizedBox.shrink(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: _spentOn,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (date != null) {
                          setState(() => _spentOn = date);
                        }
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(labelText: '날짜'),
                        child: Text(
                          '${_spentOn.year}-${_spentOn.month.toString().padLeft(2, '0')}-${_spentOn.day.toString().padLeft(2, '0')}',
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _commentsController,
                      decoration: const InputDecoration(labelText: '코멘트'),
                      maxLines: 3,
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
                          onPressed: () => context.go('/time-entries'),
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
