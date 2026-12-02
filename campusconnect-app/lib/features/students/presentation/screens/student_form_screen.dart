import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../domain/entities/student.dart';
import '../providers/student_provider.dart';

class StudentFormScreen extends ConsumerStatefulWidget {
  final Student? student;
  final int? studentId;

  const StudentFormScreen({super.key, this.student, this.studentId});

  @override
  ConsumerState<StudentFormScreen> createState() => _StudentFormScreenState();
}

class _StudentFormScreenState extends ConsumerState<StudentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _nameCtrl = TextEditingController(text: widget.student?.name);
  late final _emailCtrl = TextEditingController(text: widget.student?.email);
  late final _courseCtrl = TextEditingController(text: widget.student?.course);
  late final _snumCtrl = TextEditingController(text: widget.student?.studentNumber);
  late int _yearLevel = widget.student?.yearLevel ?? 1;
  bool _isSaving = false;
  bool _isLoadingStudent = false;
  String? _loadError;
  Student? _loadedStudent;

  bool get _isEdit => widget.student != null || widget.studentId != null || _loadedStudent != null;

  Student? get _student => widget.student ?? _loadedStudent;

  @override
  void initState() {
    super.initState();
    if (widget.student == null && widget.studentId != null) {
      _isLoadingStudent = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadStudent());
    }
  }

  Future<void> _loadStudent() async {
    try {
      final student = await ref.read(studentRepositoryProvider).getStudent(widget.studentId!);
      if (!mounted) return;
      setState(() {
        _loadedStudent = student;
        _nameCtrl.text = student.name;
        _emailCtrl.text = student.email;
        _courseCtrl.text = student.course;
        _snumCtrl.text = student.studentNumber ?? '';
        _yearLevel = student.yearLevel;
        _isLoadingStudent = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = e.toString();
        _isLoadingStudent = false;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final data = {
      'name': _nameCtrl.text.trim(),
      'email': _emailCtrl.text.trim(),
      'course': _courseCtrl.text.trim(),
      'year_level': _yearLevel,
      'student_number': _snumCtrl.text.trim().isEmpty ? null : _snumCtrl.text.trim(),
    };
    try {
      if (_isEdit) {
        await ref.read(studentListProvider.notifier).updateStudent(_student!.id, data);
      } else {
        await ref.read(studentListProvider.notifier).createStudent(data);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Student ${_isEdit ? 'updated' : 'created'} successfully!')),
        );
        context.pop();
      }
    } on ClientException catch (e) {
      _showError(e.message, validationErrors: e.errors);
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showError(String message, {Map<String, dynamic>? validationErrors}) {
    final detail = validationErrors?.entries
        .map((entry) => '${entry.key}: ${(entry.value as List).join(', ')}')
        .join('\n');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(detail ?? message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Student' : 'New Student')),
      body: _isLoadingStudent
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
              ? Center(child: Text(_loadError!))
              : SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _nameCtrl,
                label: 'Full Name *',
                icon: Icons.person_outline,
                textCapitalization: TextCapitalization.words,
                validator: (value) => (value == null || value.trim().isEmpty) ? 'Name is required.' : null,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _emailCtrl,
                label: 'Email Address *',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'Email is required.';
                  if (!RegExp(r'^[\w.+-]+@[\w-]+\.[\w.]+$').hasMatch(value.trim())) {
                    return 'Enter a valid email.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _courseCtrl,
                label: 'Course *',
                icon: Icons.school_outlined,
                textCapitalization: TextCapitalization.characters,
                validator: (value) => (value == null || value.trim().isEmpty) ? 'Course is required.' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                initialValue: _yearLevel,
                decoration: const InputDecoration(
                  labelText: 'Year Level *',
                  prefixIcon: Icon(Icons.format_list_numbered),
                  border: OutlineInputBorder(),
                ),
                items: List.generate(
                  5,
                  (i) => DropdownMenuItem(value: i + 1, child: Text('Year ${i + 1}')),
                ),
                onChanged: (value) => setState(() => _yearLevel = value ?? _yearLevel),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _snumCtrl,
                label: 'Student Number (optional)',
                icon: Icons.badge_outlined,
              ),
              const SizedBox(height: 32),
              AppButton(
                label: _isEdit ? 'Save Changes' : 'Create Student',
                icon: _isEdit ? Icons.save_outlined : Icons.add,
                isLoading: _isSaving,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _courseCtrl.dispose();
    _snumCtrl.dispose();
    super.dispose();
  }
}
