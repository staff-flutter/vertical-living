import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vertical_living/bloc/project/project_bloc.dart';
import 'package:vertical_living/bloc/project/project_event.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:intl/intl.dart';

class CreateProjectDialog extends StatefulWidget {
  final String organizationId;

  const CreateProjectDialog({Key? key, required this.organizationId})
    : super(key: key);

  @override
  State<CreateProjectDialog> createState() => _CreateProjectDialogState();
}

class _CreateProjectDialogState extends State<CreateProjectDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _durationController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _tagsController = TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;
  DateTime? _dueDate;
  String _priority = 'medium';
  String _status = 'Active';
  bool _autoCalculatingDates = false;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _durationController.addListener(_calculateDates);
  }

  @override
  void dispose() {
    _durationController.removeListener(_calculateDates);
    _nameController.dispose();
    _durationController.dispose();
    _descriptionController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  void _calculateDates() {
    if (_autoCalculatingDates) return;
    if (_startDate != null && _durationController.text.isNotEmpty) {
      final duration = int.tryParse(_durationController.text);
      if (duration != null && duration > 0) {
        _autoCalculatingDates = true;
        final calculated = _startDate!.add(Duration(days: duration));
        setState(() {
          _dueDate = calculated;
          _endDate = calculated;
        });
        _autoCalculatingDates = false;
      }
    }
  }

  Future<void> _selectStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.accentBlue,
            onPrimary: Colors.white,
            surface: Colors.white,
            onSurface: AppColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _startDate = picked);
      WidgetsBinding.instance.addPostFrameCallback((_) => _calculateDates());
    }
  }

  void _createProject() {
    if (!_formKey.currentState!.validate()) return;
    if (_startDate == null) {
      ToastHelper.showError('Please select a start date');
      return;
    }
    setState(() => _loading = true);

    final tags = _tagsController.text.isEmpty
        ? <String>[]
        : _tagsController.text
              .split(',')
              .map((t) => t.trim())
              .where((t) => t.isNotEmpty)
              .toList();

    final dur = int.parse(_durationController.text);

    context.read<ProjectBloc>().add(
      CreateProject(
        organizationId: widget.organizationId,
        name: _nameController.text.trim(),
        description: _descriptionController.text.isEmpty
            ? null
            : _descriptionController.text.trim(),
        tags: tags,
        durationDays: dur,
        startDate: _startDate!,
        endDate: _startDate!.add(Duration(days: dur)),
        dueDate: _dueDate ?? _startDate!.add(Duration(days: dur)),
        priority: _priority,
        status: _status,
      ),
    );

    Navigator.pop(context);
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecond,
      ),
    ),
  );

  InputDecoration _inputDecor(String hint, IconData icon) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(
      fontFamily: 'Poppins',
      color: AppColors.textMuted,
      fontSize: 12,
    ),
    prefixIcon: Icon(icon, color: AppColors.accentBlue, size: 17),
    filled: true,
    fillColor: AppColors.bgItem,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.accentBlue.withOpacity(0.45)),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Color(0xFFEF4444)),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Color(0xFFEF4444)),
    ),
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
    errorStyle: const TextStyle(fontFamily: 'Poppins', fontSize: 11),
  );

  /// Read-only date display tile
  Widget _dateTile({
    required String label,
    required DateTime? date,
    required IconData icon,
    bool tappable = false,
    VoidCallback? onTap,
    bool autoCalc = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),
        GestureDetector(
          onTap: tappable ? onTap : null,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: tappable ? AppColors.bgItem : AppColors.bgItem,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: tappable
                    ? AppColors.borderColor.withOpacity(0.25)
                    : AppColors.borderColor.withOpacity(0.12),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: tappable ? AppColors.accentBlue : AppColors.textMuted,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    date != null
                        ? DateFormat('dd-MM-yyyy').format(date)
                        : (autoCalc
                              ? 'Auto-calculated from start + duration'
                              : 'Select date'),
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      color: date != null
                          ? AppColors.textPrimary
                          : AppColors.textMuted,
                      fontWeight: date != null
                          ? FontWeight.w500
                          : FontWeight.w400,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (tappable)
                  const Icon(
                    Icons.arrow_drop_down,
                    color: AppColors.accentBlue,
                    size: 18,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: screenW * 0.04,
        vertical: 24,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: screenW * 0.92,
          maxHeight: screenH * 0.88,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.accentBlue.withOpacity(0.10),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Gradient title bar ────────────────────────────────────
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: const BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.add_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Create Project',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Scrollable form body ──────────────────────────────────
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Project Name ────────────────────────────────
                        _label('Project Name *'),
                        TextFormField(
                          controller: _nameController,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            color: AppColors.textPrimary,
                          ),
                          decoration: _inputDecor(
                            'Enter project name',
                            Icons.folder_outlined,
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty)
                              return 'Project name is required';
                            if (v.trim().length < 3)
                              return 'Minimum 3 characters';
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),

                        // ── Duration ────────────────────────────────────
                        _label('Duration (days) *'),
                        TextFormField(
                          controller: _durationController,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            color: AppColors.textPrimary,
                          ),
                          decoration: _inputDecor(
                            'e.g. 15',
                            Icons.timer_outlined,
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty)
                              return 'Duration is required';
                            final n = int.tryParse(v);
                            if (n == null) return 'Enter a valid number';
                            if (n <= 0) return 'Must be greater than 0';
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),

                        // ── Description ─────────────────────────────────
                        _label('Description'),
                        TextFormField(
                          controller: _descriptionController,
                          maxLines: 3,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            color: AppColors.textPrimary,
                          ),
                          decoration:
                              _inputDecor(
                                'Brief project overview',
                                Icons.description_outlined,
                              ).copyWith(
                                prefixIcon: null,
                                contentPadding: const EdgeInsets.all(12),
                              ),
                        ),
                        const SizedBox(height: 14),

                        // ── Tags ────────────────────────────────────────
                        _label('Tags (comma separated)'),
                        TextFormField(
                          controller: _tagsController,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            color: AppColors.textPrimary,
                          ),
                          decoration: _inputDecor(
                            'e.g. residential, interior, modern',
                            Icons.label_outline,
                          ),
                        ),
                        const SizedBox(height: 14),

                        // ── Start Date ──────────────────────────────────
                        _dateTile(
                          label: 'Start Date *',
                          date: _startDate,
                          icon: Icons.calendar_today_outlined,
                          tappable: true,
                          onTap: _selectStartDate,
                        ),
                        const SizedBox(height: 14),

                        // ── End + Due Date (auto) side by side ──────────
                        Row(
                          children: [
                            Expanded(
                              child: _dateTile(
                                label: 'End Date',
                                date: _endDate,
                                icon: Icons.event_outlined,
                                autoCalc: true,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _dateTile(
                                label: 'Due Date',
                                date: _dueDate,
                                icon: Icons.alarm_outlined,
                                autoCalc: true,
                              ),
                            ),
                          ],
                        ),

                        // Auto-calc info chip
                        if (_startDate != null &&
                            _durationController.text.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.auto_awesome,
                                  size: 11,
                                  color: AppColors.accentBlue.withOpacity(0.7),
                                ),
                                const SizedBox(width: 4),
                                const Text(
                                  'Auto-calculated from start date + duration',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 10,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 14),

                        // ── Priority + Status side by side ──────────────
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _label('Priority'),
                                  DropdownButtonFormField<String>(
                                    value: _priority,
                                    isExpanded: true,
                                    dropdownColor: Colors.white,
                                    style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 13,
                                      color: AppColors.textPrimary,
                                    ),
                                    decoration: _inputDecor(
                                      'Priority',
                                      Icons.flag_outlined,
                                    ),
                                    items: const [
                                      DropdownMenuItem(
                                        value: 'none',
                                        child: Text(
                                          'None',
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                      DropdownMenuItem(
                                        value: 'low',
                                        child: Text(
                                          'Low',
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                      DropdownMenuItem(
                                        value: 'medium',
                                        child: Text(
                                          'Medium',
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                      DropdownMenuItem(
                                        value: 'high',
                                        child: Text(
                                          'High',
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                    ],
                                    onChanged: (v) =>
                                        setState(() => _priority = v!),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _label('Status'),
                                  DropdownButtonFormField<String>(
                                    value: _status,
                                    isExpanded: true,
                                    dropdownColor: Colors.white,
                                    style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 13,
                                      color: AppColors.textPrimary,
                                    ),
                                    decoration: _inputDecor(
                                      'Status',
                                      Icons.info_outline,
                                    ),
                                    items: const [
                                      DropdownMenuItem(
                                        value: 'Active',
                                        child: Text(
                                          'Active',
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                      DropdownMenuItem(
                                        value: 'Delayed',
                                        child: Text(
                                          'Delayed',
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                      DropdownMenuItem(
                                        value: 'In Progress',
                                        child: Text(
                                          'In Progress',
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                      DropdownMenuItem(
                                        value: 'In Testing',
                                        child: Text(
                                          'In Testing',
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                      DropdownMenuItem(
                                        value: 'On Track',
                                        child: Text(
                                          'On Track',
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                      DropdownMenuItem(
                                        value: 'On Hold',
                                        child: Text(
                                          'On Hold',
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                      DropdownMenuItem(
                                        value: 'Approved',
                                        child: Text(
                                          'Approved',
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                      DropdownMenuItem(
                                        value: 'Cancelled',
                                        child: Text(
                                          'Cancelled',
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                      DropdownMenuItem(
                                        value: 'Planning',
                                        child: Text(
                                          'Planning',
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                      DropdownMenuItem(
                                        value: 'Invoice',
                                        child: Text(
                                          'Invoice',
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                    ],
                                    onChanged: (v) =>
                                        setState(() => _status = v!),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ),

              // ── Sticky bottom action bar ──────────────────────────────
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(
                      color: AppColors.borderColor.withOpacity(0.15),
                    ),
                  ),
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    // Cancel
                    Expanded(
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          decoration: BoxDecoration(
                            color: AppColors.bgItem,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.borderColor.withOpacity(0.25),
                            ),
                          ),
                          child: const Center(
                            child: Text(
                              'Cancel',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                color: AppColors.textSecond,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Create button
                    Expanded(
                      flex: 2,
                      child: GestureDetector(
                        onTap: _loading ? null : _createProject,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          decoration: BoxDecoration(
                            gradient: _loading
                                ? null
                                : const LinearGradient(
                                    colors: [
                                      Color(0xFF4B75F0),
                                      Color(0xFF7EA8FF),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                            color: _loading
                                ? AppColors.textMuted.withOpacity(0.3)
                                : null,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: _loading
                                ? []
                                : [
                                    BoxShadow(
                                      color: AppColors.accentBlue.withOpacity(
                                        0.30,
                                      ),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                          ),
                          child: Center(
                            child: _loading
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'Create Project',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                      ),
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
