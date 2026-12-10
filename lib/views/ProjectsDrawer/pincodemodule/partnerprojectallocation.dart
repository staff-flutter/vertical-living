import 'package:flutter/material.dart';
import 'package:vertical_living/services/pincode%20module/project_assignment_service.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/views/ProjectsDrawer/pincodemodule/assignmentdetailscreen.dart';

/// Partner Project Allocation — mobile version of the web list screen.
/// organizationId is passed in via constructor per navigation convention.
class PartnerProjectAllocationScreen extends StatefulWidget {
  final String organizationId;

  const PartnerProjectAllocationScreen({
    super.key,
    required this.organizationId,
  });

  @override
  State<PartnerProjectAllocationScreen> createState() =>
      _PartnerProjectAllocationScreenState();
}

class _PartnerProjectAllocationScreenState
    extends State<PartnerProjectAllocationScreen> {
  final ScrollController _scrollController = ScrollController();

  final List<Map<String, dynamic>> _assignments = [];

  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  String? _error;

  int _page = 1;
  final int _limit = 15;

  // NOTE: exact enum values inferred from the web "Assignment Status" dropdown.
  // Confirm against backend and adjust.
  String? _selectedStatus;
  final List<String> _statusOptions = ['Pending', 'Accepted', 'Rejected'];
  DateTime? _fromDate;
  DateTime? _toDate;

  @override
  void initState() {
    super.initState();
    _fetchAssignments(reset: true);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoadingMore && _hasMore && !_isLoading) {
        _fetchAssignments();
      }
    }
  }

  String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}-${d.month.toString().padLeft(2, '0')}-${d.year}';

  // Formats a raw createdAt value (ISO string like
  // "2026-03-16T11:54:04.569Z") into "16-3-2026". Falls back to the raw
  // string if it can't be parsed, so nothing silently disappears.
  String _fmtCreatedAt(dynamic raw) {
    if (raw == null) return '';
    final str = raw.toString();
    final parsed = DateTime.tryParse(str);
    if (parsed == null) return str;
    return _fmtDate(parsed.toLocal());
  }

  Future<void> _fetchAssignments({bool reset = false}) async {
    if (reset) {
      _page = 1;
      _hasMore = true;
      setState(() {
        _isLoading = true;
        _error = null;
      });
    } else {
      setState(() => _isLoadingMore = true);
    }

    final response = await ProjectAssignmentService.getAllAssignments(
      organizationId: widget.organizationId,
      page: _page,
      limit: _limit,
      status: _selectedStatus,
      fromDate: _fromDate != null ? _fromDate!.toIso8601String() : null,
      toDate: _toDate != null ? _toDate!.toIso8601String() : null,
    );

    if (!mounted) return;

    if (response['ok'] == true) {
      final List<dynamic> data = response['data'] ?? [];
      final pagination = response['pagination'];
      setState(() {
        if (reset) _assignments.clear();
        _assignments.addAll(data.cast<Map<String, dynamic>>());
        _isLoading = false;
        _isLoadingMore = false;
        if (pagination != null && pagination['hasMore'] != null) {
          _hasMore = pagination['hasMore'] == true;
        } else {
          _hasMore = data.length == _limit;
        }
        if (_hasMore) _page++;
      });
    } else {
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
        _error =
            response['message']?.toString() ?? 'Failed to load assignments';
      });
    }
  }

  Future<void> _confirmDelete(Map<String, dynamic> assignment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Assignment',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600),
        ),
        content: const Text(
          'Remove this partner assignment? This cannot be undone.',
          style: TextStyle(fontFamily: 'Poppins', color: AppColors.textSecond),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textSecond,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Delete',
              style: TextStyle(fontFamily: 'Poppins', color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final id = assignment['_id'] ?? assignment['id'];
    if (id == null) return;

    final response = await ProjectAssignmentService.deleteAssignment(
      id.toString(),
    );
    if (!mounted) return;

    if (response['ok'] == true) {
      setState(
        () => _assignments.removeWhere((a) => (a['_id'] ?? a['id']) == id),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Assignment deleted',
            style: TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response['message']?.toString() ?? 'Delete failed',
            style: const TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
    }
  }

  Future<void> _pickDate({required bool isFrom}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      if (isFrom) {
        _fromDate = picked;
      } else {
        _toDate = picked;
      }
    });
  }

  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        String? tempStatus = _selectedStatus;
        DateTime? tempFrom = _fromDate;
        DateTime? tempTo = _toDate;
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final r = ResponsiveHelper(ctx);
            return Padding(
              padding: EdgeInsets.fromLTRB(
                r.space(20),
                r.space(20),
                r.space(20),
                r.space(20) + MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Filters',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.fs(18),
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: r.space(16)),
                  Text(
                    'Assignment Status',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.fs(13),
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecond,
                    ),
                  ),
                  SizedBox(height: r.space(8)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppColors.bgItem,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.borderColor.withOpacity(0.25),
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String?>(
                        value: tempStatus,
                        hint: const Text(
                          'All Status',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            color: AppColors.textMuted,
                          ),
                        ),
                        isExpanded: true,
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.textSecond,
                        ),
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          color: AppColors.textPrimary,
                          fontSize: 14,
                        ),
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('All Status'),
                          ),
                          ..._statusOptions.map(
                            (s) => DropdownMenuItem<String?>(
                              value: s,
                              child: Text(s),
                            ),
                          ),
                        ],
                        onChanged: (v) => setSheetState(() => tempStatus = v),
                      ),
                    ),
                  ),
                  SizedBox(height: r.space(16)),
                  Row(
                    children: [
                      Expanded(
                        child: _dateFilterField(
                          r,
                          label: 'From Date',
                          value: tempFrom,
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null)
                              setSheetState(() => tempFrom = picked);
                          },
                        ),
                      ),
                      SizedBox(width: r.space(12)),
                      Expanded(
                        child: _dateFilterField(
                          r,
                          label: 'To Date',
                          value: tempTo,
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null)
                              setSheetState(() => tempTo = picked);
                          },
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: r.space(24)),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: AppColors.borderColor,
                            ),
                            padding: EdgeInsets.symmetric(
                              vertical: r.space(14),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () => setSheetState(() {
                            tempStatus = null;
                            tempFrom = null;
                            tempTo = null;
                          }),
                          child: const Text(
                            'Reset',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              color: AppColors.accentBlue,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: r.space(12)),
                      Expanded(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: AppColors.gradient,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              padding: EdgeInsets.symmetric(
                                vertical: r.space(14),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () {
                              setState(() {
                                _selectedStatus = tempStatus;
                                _fromDate = tempFrom;
                                _toDate = tempTo;
                              });
                              Navigator.pop(ctx);
                              _fetchAssignments(reset: true);
                            },
                            child: const Text(
                              'Apply',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _dateFilterField(
    ResponsiveHelper r, {
    required String label,
    required DateTime? value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.bgItem,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderColor.withOpacity(0.25)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.calendar_today_outlined,
              size: 15,
              color: AppColors.textSecond,
            ),
            SizedBox(width: r.space(8)),
            Expanded(
              child: Text(
                value != null ? _fmtDate(value) : label,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.fs(12.5),
                  color: value != null
                      ? AppColors.textPrimary
                      : AppColors.textMuted,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Simplified to a single blue accent everywhere (no orange/green/red
  // status coloring) — matches the execution partner screen's consistent
  // blue accent language.
  Color _statusColor(String? status) => AppColors.accentBlue;

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);

    return Scaffold(
      backgroundColor: AppColors.bgMain,
      // Gradient app bar wrapped in a Container (matching the execution
      // partner screen) instead of flexibleSpace.
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Container(
          decoration: const BoxDecoration(gradient: AppColors.gradient),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
            title: Text(
              'Partner Project Allocation',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.fs(16),
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.tune_rounded),
                tooltip: 'Filters',
                onPressed: _openFilterSheet,
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: DecoratedBox(
        decoration: BoxDecoration(
          gradient: AppColors.gradient,
          borderRadius: BorderRadius.circular(28),
        ),
        child: FloatingActionButton.extended(
          backgroundColor: Colors.transparent,
          elevation: 0,
          onPressed: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AssignmentDetailScreen(
                  organizationId: widget.organizationId,
                ),
              ),
            );
            _fetchAssignments(reset: true);
          },
          icon: const Icon(Icons.add, color: Colors.white),
          label: const Text(
            'Create',
            style: TextStyle(
              fontFamily: 'Poppins',
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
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
              onPressed: () => _fetchAssignments(reset: true),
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

    if (_assignments.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.handshake_outlined,
              color: AppColors.textMuted,
              size: 40,
            ),
            SizedBox(height: r.space(12)),
            const Text(
              'No assignments found',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textSecond,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.accentBlue,
      onRefresh: () => _fetchAssignments(reset: true),
      child: ListView.builder(
        controller: _scrollController,
        padding: EdgeInsets.fromLTRB(
          r.space(16),
          r.space(12),
          r.space(16),
          r.space(24),
        ),
        itemCount: _assignments.length + (_isLoadingMore ? 1 : 0),
        itemBuilder: (ctx, index) {
          if (index >= _assignments.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.accentBlue),
              ),
            );
          }
          return _buildAssignmentCard(_assignments[index], r);
        },
      ),
    );
  }

  Widget _buildAssignmentCard(
    Map<String, dynamic> assignment,
    ResponsiveHelper r,
  ) {
    // NOTE on backend shape (confirmed 2026-07-08): this list route also
    // appears to return Mongoose-populated `projectId` / `partnerId` fields
    // — i.e. those keys hold the FULL nested object once populated, not a
    // plain id string. There's no separate flat `projectName` /
    // `companyName` key at the top level. Reading only `assignment['project']`
    // / `assignment['partner']` (which don't exist) was why every row showed
    // "-" and "Unknown Partner". We now check both shapes.
    final dynamic projectObj = assignment['project'] ?? assignment['projectId'];
    final dynamic partnerObj = assignment['partner'] ?? assignment['partnerId'];

    final String projectName =
        (assignment['projectName'] ??
                (projectObj is Map
                    ? (projectObj['projectName'] ?? projectObj['name'])
                    : null))
            ?.toString() ??
        '-';

    final String companyName =
        (assignment['companyName'] ??
                (partnerObj is Map ? partnerObj['companyName'] : null))
            ?.toString() ??
        'Unknown Partner';

    final String partnerName =
        (assignment['partnerName'] ??
                (partnerObj is Map
                    ? (partnerObj['partnerName'] ?? partnerObj['firstName'])
                    : null))
            ?.toString() ??
        '';

    final String status = (assignment['status'] ?? 'Pending').toString();
    final String createdAt = _fmtCreatedAt(assignment['createdAt']);

    return Container(
      margin: EdgeInsets.only(bottom: r.space(12)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        // Left accent strip colored by status — same card language as the
        // execution partner screen's section cards.
        border: Border(left: BorderSide(color: _statusColor(status), width: 4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          final id = assignment['_id'] ?? assignment['id'];
          if (id == null) return;
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AssignmentDetailScreen(
                organizationId: widget.organizationId,
                assignmentId: id.toString(),
              ),
            ),
          );
          _fetchAssignments(reset: true);
        },
        child: Padding(
          padding: EdgeInsets.all(r.space(14)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _statusColor(status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.account_tree_outlined,
                      color: _statusColor(status),
                      size: 20,
                    ),
                  ),
                  SizedBox(width: r.space(10)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          projectName,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: r.fs(14.5),
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(
                              Icons.storefront_outlined,
                              size: 13,
                              color: AppColors.textMuted,
                            ),
                            SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                companyName,
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: r.fs(12),
                                  color: AppColors.textSecond,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        if (partnerName.isNotEmpty)
                          Text(
                            partnerName,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: r.fs(11),
                              color: AppColors.textMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.redAccent,
                      size: 20,
                    ),
                    onPressed: () => _confirmDelete(assignment),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              SizedBox(height: r.space(10)),
              Divider(color: AppColors.borderColor.withOpacity(0.1), height: 1),
              SizedBox(height: r.space(10)),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _statusColor(status).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      status.toUpperCase(),
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.fs(10.5),
                        fontWeight: FontWeight.w700,
                        color: _statusColor(status),
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (createdAt.isNotEmpty)
                    Text(
                      createdAt,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.fs(11),
                        color: AppColors.textMuted,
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
