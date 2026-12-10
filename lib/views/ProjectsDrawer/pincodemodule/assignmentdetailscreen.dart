import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vertical_living/services/pincode%20module/execution_partner_service.dart';
import 'package:vertical_living/services/pincode%20module/project_assignment_service.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

/// Combined screen for the web's "Assign Project to Partner" (create) and
/// "Review Assignment" (view/edit) pages. Pass [assignmentId] to open an
/// existing assignment in view mode; omit it to create a new one.
///
/// NOTE on backend shape (confirmed 2026-07-08 from app crash + mismatched
/// list data): this route appears to use Mongoose `.populate()` on the
/// `projectId` / `partnerId` reference fields, so after population those
/// SAME keys hold the full nested object — there is no separate top-level
/// `project` / `partner` key, and no flat `projectName`/`companyName` key
/// either. Also `status` comes back lowercase (e.g. "pending"), which
/// doesn't match the capitalized `_statusOptions` list and was crashing the
/// status DropdownButton. Both are handled below.
class AssignmentDetailScreen extends StatefulWidget {
  final String organizationId;
  final String? assignmentId;

  const AssignmentDetailScreen({
    super.key,
    required this.organizationId,
    this.assignmentId,
  });

  bool get isCreate => assignmentId == null;

  @override
  State<AssignmentDetailScreen> createState() => _AssignmentDetailScreenState();
}

class _AssignmentDetailScreenState extends State<AssignmentDetailScreen> {
  bool _isLoading = true;
  bool _isSaving = false;
  bool _isEditing = false;
  String? _error;

  final _customTermsCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  Map<String, dynamic>? _selectedProject;
  Map<String, dynamic>? _selectedPartner;

  List<Map<String, dynamic>> _projectOptions = [];
  List<Map<String, dynamic>> _partnerOptions = [];
  bool _optionsLoaded = false;

  // NOTE: exact enum values inferred from the web "Acknowledge Manually" dropdown.
  // Confirm against backend and adjust.
  String _status = 'Pending';
  final List<String> _statusOptions = ['Pending', 'Accepted', 'Rejected'];

  @override
  void initState() {
    super.initState();
    if (widget.isCreate) {
      _isEditing = true;
      _loadDropdownOptions().then((_) => setState(() => _isLoading = false));
    } else {
      _initEditData();
    }
  }

  @override
  void dispose() {
    _customTermsCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  // Backend appears to send status in lowercase ("pending", "accepted",
  // "rejected") while our dropdown options are capitalized. Matching
  // case-insensitively and snapping to the canonical option avoids the
  // "There should be exactly one item with [DropdownButton]'s value" crash.
  String _normalizeStatus(String raw) {
    return _statusOptions.firstWhere(
      (s) => s.toLowerCase() == raw.trim().toLowerCase(),
      orElse: () => _statusOptions.first,
    );
  }

  Future<void> _loadDropdownOptions() async {
    if (_optionsLoaded) return;

    // NOTE: ApiService().getProjects returns the ApiResponse<T> wrapper
    // (.success/.data/.message), unlike the other pincode-module services
    // which return a raw {ok, message, data} Map — handled separately below.
    final projectResponse = await ApiService().getProjects(
      widget.organizationId,
    );
    final partnerResponse =
        await ExecutionPartnerService.getAllExecutionPartnerNames(
          widget.organizationId,
        );

    if (!mounted) return;

    setState(() {
      if (projectResponse.success) {
        final List<dynamic> data = projectResponse.data ?? [];
        _projectOptions = data
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
      if (partnerResponse['ok'] == true) {
        final List<dynamic> data = partnerResponse['data'] ?? [];
        _partnerOptions = data
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
      _optionsLoaded = true;
    });
  }

  // Loads both the assignment data AND the project/partner dropdown options
  // in parallel, then re-points _selectedProject/_selectedPartner at the
  // matching object FROM _projectOptions/_partnerOptions (matched by _id).
  //
  // Why: DropdownButton requires its `value` to be == one of the `items`
  // it was given. Map equality in Dart is by reference, not content — so a
  // project/partner object fetched from getSingleAssignment is a totally
  // different object instance than the one built from the dropdown options
  // list, even if they represent the same record. Without this sync,
  // opening Edit on an existing assignment throws the same
  // "There should be exactly one item with [DropdownButton]'s value" crash
  // we already fixed for the status field.
  Future<void> _initEditData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    await Future.wait([_loadDropdownOptions(), _fetchAssignment()]);

    if (!mounted) return;
    if (_error == null) {
      _syncSelectionWithOptions();
    }
    setState(() => _isLoading = false);
  }

  void _syncSelectionWithOptions() {
    if (_selectedProject != null) {
      final id = (_selectedProject!['_id'] ?? _selectedProject!['id'])
          ?.toString();
      if (id != null) {
        final match = _projectOptions.where(
          (p) => (p['_id'] ?? p['id'])?.toString() == id,
        );
        if (match.isNotEmpty) _selectedProject = match.first;
      }
    }
    if (_selectedPartner != null) {
      final id = (_selectedPartner!['_id'] ?? _selectedPartner!['id'])
          ?.toString();
      if (id != null) {
        final match = _partnerOptions.where(
          (p) => (p['_id'] ?? p['id'])?.toString() == id,
        );
        if (match.isNotEmpty) _selectedPartner = match.first;
      }
    }
  }

  Future<void> _fetchAssignment() async {
    final response = await ProjectAssignmentService.getSingleAssignment(
      widget.assignmentId!,
    );

    if (!mounted) return;

    if (response['ok'] == true) {
      final data = Map<String, dynamic>.from(response['data'] ?? {});
      debugPrint('Fetched assignment data: $data');

      // Try every shape we've seen: a separate populated 'project'/'partner'
      // key, a populated 'projectId'/'partnerId' key (Mongoose .populate()
      // replaces the ref field itself with the full object), or flat
      // projectName/partnerName/companyName fields alongside a plain id.
      final rawProject = data['project'] ?? data['projectId'];
      final rawPartner = data['partner'] ?? data['partnerId'];

      _selectedProject = rawProject is Map
          ? Map<String, dynamic>.from(rawProject)
          : (data['projectName'] != null
                ? {
                    'projectName': data['projectName'],
                    '_id': rawProject?.toString(),
                  }
                : null);

      _selectedPartner = rawPartner is Map
          ? Map<String, dynamic>.from(rawPartner)
          : ((data['partnerName'] != null || data['companyName'] != null)
                ? {
                    'partnerName': data['partnerName'],
                    'companyName': data['companyName'],
                    '_id': rawPartner?.toString(),
                  }
                : null);

      _customTermsCtrl.text =
          (data['customTerms'] ?? data['termsAndConditions'] ?? '').toString();
      _notesCtrl.text = data['notes']?.toString() ?? '';
      _status = _normalizeStatus((data['status'] ?? 'Pending').toString());
    } else {
      _error = response['message']?.toString() ?? 'Failed to load assignment';
    }
  }

  Future<void> _save() async {
    if (widget.isCreate) {
      if (_selectedProject == null || _selectedPartner == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Select a project and a partner',
              style: TextStyle(fontFamily: 'Poppins'),
            ),
          ),
        );
        return;
      }

      setState(() => _isSaving = true);

      final response = await ProjectAssignmentService.assignProject(
        organizationId: widget.organizationId,
        projectId: (_selectedProject!['_id'] ?? _selectedProject!['id'])
            .toString(),
        partnerId: (_selectedPartner!['_id'] ?? _selectedPartner!['id'])
            .toString(),
        customTerms: _customTermsCtrl.text.trim().isEmpty
            ? null
            : _customTermsCtrl.text.trim(),
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      );

      if (!mounted) return;
      setState(() => _isSaving = false);

      if (response['ok'] == true) {
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response['message']?.toString() ?? 'Failed to create assignment',
              style: const TextStyle(fontFamily: 'Poppins'),
            ),
          ),
        );
      }
      return;
    }

    // Update existing assignment
    setState(() => _isSaving = true);

    final response = await ProjectAssignmentService.updateAssignment(
      widget.assignmentId!,
      status: _status,
      notes: _notesCtrl.text.trim(),
      projectId: (_selectedProject?['_id'] ?? _selectedProject?['id'])
          ?.toString(),
      partnerId: (_selectedPartner?['_id'] ?? _selectedPartner?['id'])
          ?.toString(),
      customTerms: _customTermsCtrl.text.trim().isEmpty
          ? null
          : _customTermsCtrl.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (response['ok'] == true) {
      setState(() => _isEditing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Assignment updated',
            style: TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response['message']?.toString() ?? 'Update failed',
            style: const TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
    }
  }

  // TODO: confirm the actual public acknowledgement link format/domain with
  // backend — this assumes a website route mirroring the public API path.
  String get _publicAcknowledgementUrl =>
      'https://houseofram.in/project-assignment/public/${widget.assignmentId}';

  void _copyLink() {
    Clipboard.setData(ClipboardData(text: _publicAcknowledgementUrl));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Link copied', style: TextStyle(fontFamily: 'Poppins')),
      ),
    );
  }

  Future<void> _shareViaWhatsApp() async {
    final message = Uri.encodeComponent(
      'Please review and acknowledge the project assignment:\n'
      '$_publicAcknowledgementUrl',
    );
    final uri = Uri.parse('https://wa.me/?text=$message');
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not open WhatsApp',
            style: TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
    }
  }

  // Simplified to a single blue accent everywhere (no orange/green/red
  // status coloring) — matches the execution partner screen's consistent
  // blue accent language.
  Color _statusColor(String status) => AppColors.accentBlue;

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    final title = widget.isCreate
        ? 'Assign Project to Partner'
        : 'Review Assignment';

    return Scaffold(
      backgroundColor: AppColors.bgMain,
      // Gradient app bar wrapped in a Container (matching the execution
      // partner screen) instead of flexibleSpace — avoids the gradient
      // getting clipped/relaid-out oddly behind status-bar insets.
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Container(
          decoration: const BoxDecoration(gradient: AppColors.gradient),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
            titleSpacing: 0,
            title: Row(
              children: [
                Flexible(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.fs(16),
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(width: r.space(8)),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    widget.isCreate ? 'CREATE' : (_isEditing ? 'EDIT' : 'VIEW'),
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              if (!_isLoading && _error == null)
                Padding(
                  padding: EdgeInsets.only(right: r.space(8)),
                  child: widget.isCreate
                      ? Row(
                          children: [
                            TextButton(
                              onPressed: _isSaving
                                  ? null
                                  : () => Navigator.pop(context),
                              child: const Text(
                                'Cancel',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  color: Colors.white70,
                                ),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: _isSaving ? null : _save,
                              icon: _isSaving
                                  ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.save_outlined,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                              label: const Text(
                                'Save',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        )
                      : TextButton.icon(
                          onPressed: _isSaving
                              ? null
                              : () {
                                  if (_isEditing) {
                                    _save();
                                  } else {
                                    setState(() => _isEditing = true);
                                  }
                                },
                          icon: _isSaving
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Icon(
                                  _isEditing
                                      ? Icons.check
                                      : Icons.edit_outlined,
                                  color: Colors.white,
                                  size: 18,
                                ),
                          label: Text(
                            _isEditing ? 'Save' : 'Edit Details',
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                ),
            ],
          ),
        ),
      ),
      body: SafeArea(child: _buildBody(r)),
    );
  }

  Widget _buildBody(ResponsiveHelper r) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.accentBlue),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              color: AppColors.textMuted,
              size: 40,
            ),
            SizedBox(height: r.space(12)),
            Text(
              _error!,
              style: const TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textSecond,
              ),
            ),
            SizedBox(height: r.space(12)),
            TextButton(
              onPressed: _initEditData,
              child: const Text(
                'Retry',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.accentBlue,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: EdgeInsets.all(r.space(16)),
      children: [
        _sectionCard(
          r,
          icon: Icons.link_rounded,
          title: 'Connect Project and Partner',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PROJECT TARGET',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.fs(9.5),
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                  letterSpacing: 0.3,
                ),
              ),
              SizedBox(height: r.space(6)),
              widget.isCreate || _isEditing
                  ? _projectDropdown(r)
                  : _readOnlyValue(
                      r,
                      _selectedProject?['projectName']?.toString() ?? '-',
                    ),
              SizedBox(height: r.space(14)),
              Text(
                'ASSIGN PARTNER TO PROJECT',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.fs(9.5),
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                  letterSpacing: 0.3,
                ),
              ),
              SizedBox(height: r.space(6)),
              widget.isCreate || _isEditing
                  ? _partnerDropdown(r)
                  : _readOnlyPartnerCard(r),
              SizedBox(height: r.space(16)),
              Text(
                'DIGITAL TERMS & CONDITIONS',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.fs(9.5),
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                  letterSpacing: 0.3,
                ),
              ),
              SizedBox(height: r.space(6)),
              TextField(
                controller: _customTermsCtrl,
                enabled: widget.isCreate || _isEditing,
                maxLines: 8,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.fs(12.5),
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: (widget.isCreate || _isEditing)
                      ? 'Optional custom terms (leave blank for auto-generated agreement)'
                      : null,
                  hintStyle: const TextStyle(
                    fontFamily: 'Poppins',
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                  filled: true,
                  fillColor: (widget.isCreate || _isEditing)
                      ? AppColors.bgItem
                      : AppColors.bgMain,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.all(12),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: r.space(14)),
        _sectionCard(
          r,
          icon: Icons.shield_outlined,
          title: 'Acknowledge Manually',
          child: widget.isCreate
              ? _readOnlyValue(r, _status)
              : _statusDropdown(r),
        ),
        SizedBox(height: r.space(14)),
        _sectionCard(
          r,
          icon: Icons.edit_note_outlined,
          title: 'Internal Audit Notes',
          child: TextField(
            controller: _notesCtrl,
            enabled: _isEditing,
            maxLines: 4,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.fs(12.5),
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'Enter internal communication or partner feedback...',
              hintStyle: const TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textMuted,
                fontSize: 12.5,
              ),
              filled: true,
              fillColor: _isEditing ? AppColors.bgItem : AppColors.bgMain,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
        ),
        if (!widget.isCreate) ...[
          SizedBox(height: r.space(14)),
          _sectionCard(
            r,
            icon: Icons.share_outlined,
            title: 'Share Acknowledgement Link',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Send this link to the partner for getting acknowledgement',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.fs(11.5),
                    color: AppColors.textSecond,
                  ),
                ),
                SizedBox(height: r.space(14)),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF25D366),
                          padding: EdgeInsets.symmetric(vertical: r.space(12)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _shareViaWhatsApp,
                        icon: const Icon(
                          Icons.chat,
                          color: Colors.white,
                          size: 18,
                        ),
                        label: const Text(
                          'WhatsApp',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: r.space(12)),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.textPrimary,
                          padding: EdgeInsets.symmetric(vertical: r.space(12)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _copyLink,
                        icon: const Icon(
                          Icons.link,
                          color: Colors.white,
                          size: 18,
                        ),
                        label: const Text(
                          'Copy URL',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
        SizedBox(height: r.space(24)),
      ],
    );
  }

  // ── Section card — matches the execution partner screen's card language:
  // colored left accent strip, tinted icon chip, uppercase letter-spaced
  // title — instead of the flat shadowed white card used before. ─────────
  Widget _sectionCard(
    ResponsiveHelper r, {
    required IconData icon,
    required String title,
    required Widget child,
    Color accentColor = AppColors.accentBlue,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border(left: BorderSide(color: accentColor, width: 4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(r.space(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: accentColor, size: 16),
                ),
                SizedBox(width: r.space(8)),
                Expanded(
                  child: Text(
                    title.toUpperCase(),
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.fs(11.5),
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: r.space(14)),
            child,
          ],
        ),
      ),
    );
  }

  Widget _readOnlyValue(ResponsiveHelper r, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        value,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: r.fs(13),
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _readOnlyPartnerCard(ResponsiveHelper r) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _selectedPartner?['partnerName']?.toString() ??
                _selectedPartner?['firstName']?.toString() ??
                '-',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.fs(13),
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          if ((_selectedPartner?['companyName']?.toString() ?? '').isNotEmpty)
            Text(
              'Company Name: ${_selectedPartner!['companyName']}',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.fs(11.5),
                color: AppColors.textSecond,
              ),
            ),
        ],
      ),
    );
  }

  Widget _projectDropdown(ResponsiveHelper r) {
    final safeValue =
        _selectedProject != null && _projectOptions.contains(_selectedProject)
        ? _selectedProject
        : null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Map<String, dynamic>>(
          value: safeValue,
          hint: Text(
            _selectedProject?['projectName']?.toString() ??
                'Select active project',
            style: const TextStyle(
              fontFamily: 'Poppins',
              color: AppColors.textMuted,
              fontSize: 13,
            ),
          ),
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.textSecond,
          ),
          items: _projectOptions
              .map(
                (p) => DropdownMenuItem(
                  value: p,
                  child: Text(
                    p['projectName']?.toString() ?? '-',
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
                  ),
                ),
              )
              .toList(),
          onChanged: (v) => setState(() => _selectedProject = v),
        ),
      ),
    );
  }

  Widget _partnerDropdown(ResponsiveHelper r) {
    final safeValue =
        _selectedPartner != null && _partnerOptions.contains(_selectedPartner)
        ? _selectedPartner
        : null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Map<String, dynamic>>(
          value: safeValue,
          hint: Text(
            _selectedPartner?['partnerName']?.toString() ??
                _selectedPartner?['firstName']?.toString() ??
                'Select Partner...',
            style: const TextStyle(
              fontFamily: 'Poppins',
              color: AppColors.textMuted,
              fontSize: 13,
            ),
          ),
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.textSecond,
          ),
          items: _partnerOptions
              .map(
                (p) => DropdownMenuItem(
                  value: p,
                  child: Text(
                    p['partnerName']?.toString() ??
                        p['firstName']?.toString() ??
                        '-',
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
                  ),
                ),
              )
              .toList(),
          onChanged: (v) => setState(() => _selectedPartner = v),
        ),
      ),
    );
  }

  // ── Fixed: guard the dropdown's current value against the items list —
  // exactly the same crash class as the businessStructure dropdown in the
  // partner screen. Backend can send a status casing ("pending") that
  // doesn't literally match an item ("Pending"), which throws
  // "There should be exactly one item with [DropdownButton]'s value" and
  // crashes the whole screen (see the red error screen in your screenshot).
  // _status is already normalized in _fetchAssignment, but this guard keeps
  // the widget itself crash-proof even if that ever changes. ─────────────
  Widget _statusDropdown(ResponsiveHelper r) {
    final safeValue = _statusOptions.contains(_status) ? _status : null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: _isEditing ? AppColors.bgItem : AppColors.bgMain,
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: safeValue,
          hint: Text(
            _status,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.fs(13),
              fontWeight: FontWeight.w600,
              color: _statusColor(_status),
            ),
          ),
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.textSecond,
          ),
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: r.fs(13),
            fontWeight: FontWeight.w600,
            color: _statusColor(_status),
          ),
          items: _statusOptions
              .map((s) => DropdownMenuItem(value: s, child: Text(s)))
              .toList(),
          onChanged: _isEditing
              ? (v) => setState(() => _status = v ?? _status)
              : null,
        ),
      ),
    );
  }
}
