import 'dart:async';
import 'package:flutter/material.dart';
import 'package:vertical_living/services/pincode%20module/execution_partner_service.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/views/ProjectsDrawer/pincodemodule/createpartnerscreen.dart';

/// Execution Partners — mobile version of the web list screen.
/// organizationId is passed in via constructor per navigation convention.
class ExecutionPartnersScreen extends StatefulWidget {
  final String organizationId;

  const ExecutionPartnersScreen({super.key, required this.organizationId});

  @override
  State<ExecutionPartnersScreen> createState() =>
      _ExecutionPartnersScreenState();
}

class _ExecutionPartnersScreenState extends State<ExecutionPartnersScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  final List<Map<String, dynamic>> _partners = [];

  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  String? _error;

  int _page = 1;
  final int _limit = 15;

  DateTime? _createdFromDate;
  DateTime? _createdToDate;
  String _sortBy = 'createdAt';
  String _sortOrder = 'desc';

  final List<Map<String, String>> _sortByOptions = [
    {'value': 'createdAt', 'label': 'Created Date'},
    {'value': 'firstName', 'label': 'Partner Name'},
    {'value': 'companyName', 'label': 'Company Name'},
  ];

  @override
  void initState() {
    super.initState();
    _fetchPartners(reset: true);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoadingMore && _hasMore && !_isLoading) {
        _fetchPartners();
      }
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _fetchPartners(reset: true);
    });
  }

  String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}-${d.month.toString().padLeft(2, '0')}-${d.year}';

  // The backend's phone field is a nested object, not a plain string:
  // { whatsappNumber, work, mobile }. Same shape used across the pincode
  // module — pull mobile / work (landline) out of it explicitly instead of
  // calling .toString() on the whole map.
  String? _extractMobile(Map<String, dynamic> partner) {
    final phone = partner['phone'];
    if (phone is Map) {
      final m = phone['mobile']?.toString();
      if (m != null && m.isNotEmpty) return m;
    }
    final fallback = partner['mobileNumber']?.toString();
    return (fallback != null && fallback.isNotEmpty) ? fallback : null;
  }

  String? _extractLandline(Map<String, dynamic> partner) {
    final phone = partner['phone'];
    if (phone is Map) {
      final w = phone['work']?.toString();
      if (w != null && w.isNotEmpty) return w;
    }
    final fallback = partner['workLandline']?.toString();
    return (fallback != null && fallback.isNotEmpty) ? fallback : null;
  }

  Future<void> _fetchPartners({bool reset = false}) async {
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

    final response = await ExecutionPartnerService.getAllExecutionPartners(
      organizationId: widget.organizationId,
      page: _page,
      limit: _limit,
      search: _searchController.text.trim().isEmpty
          ? null
          : _searchController.text.trim(),
      createdFromDate: _createdFromDate?.toIso8601String(),
      createdToDate: _createdToDate?.toIso8601String(),
      sortBy: _sortBy,
      sortOrder: _sortOrder,
    );

    if (!mounted) return;

    if (response['ok'] == true) {
      final List<dynamic> data = response['data'] ?? [];
      final pagination = response['pagination'];
      setState(() {
        if (reset) _partners.clear();
        _partners.addAll(data.cast<Map<String, dynamic>>());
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
            response['message']?.toString() ??
            'Failed to load execution partners';
      });
    }
  }

  Future<void> _confirmDelete(Map<String, dynamic> partner) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Partner',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Remove ${partner['firstName'] ?? 'this partner'} from the list? This cannot be undone.',
          style: const TextStyle(
            fontFamily: 'Poppins',
            color: AppColors.textSecond,
          ),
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

    final id = partner['_id'] ?? partner['id'];
    if (id == null) return;

    final response = await ExecutionPartnerService.deleteExecutionPartner(
      id.toString(),
    );
    if (!mounted) return;

    if (response['ok'] == true) {
      setState(() => _partners.removeWhere((p) => (p['_id'] ?? p['id']) == id));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Execution partner deleted',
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

  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        DateTime? tempFrom = _createdFromDate;
        DateTime? tempTo = _createdToDate;
        String tempSortBy = _sortBy;
        String tempSortOrder = _sortOrder;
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
                            if (picked != null) {
                              setSheetState(() => tempFrom = picked);
                            }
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
                            if (picked != null) {
                              setSheetState(() => tempTo = picked);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: r.space(16)),
                  Text(
                    'Sort By',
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
                      child: DropdownButton<String>(
                        // Guard: only pass through a value that's actually
                        // present in the items list to avoid the "exactly
                        // one item with value" assertion.
                        value:
                            _sortByOptions.any((o) => o['value'] == tempSortBy)
                            ? tempSortBy
                            : null,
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
                        items: _sortByOptions
                            .map(
                              (o) => DropdownMenuItem(
                                value: o['value'],
                                child: Text(o['label']!),
                              ),
                            )
                            .toList(),
                        onChanged: (v) =>
                            setSheetState(() => tempSortBy = v ?? tempSortBy),
                      ),
                    ),
                  ),
                  SizedBox(height: r.space(16)),
                  Text(
                    'Sort Order',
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
                      child: DropdownButton<String>(
                        value:
                            (tempSortOrder == 'desc' || tempSortOrder == 'asc')
                            ? tempSortOrder
                            : null,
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
                        items: const [
                          DropdownMenuItem(
                            value: 'desc',
                            child: Text('Descending'),
                          ),
                          DropdownMenuItem(
                            value: 'asc',
                            child: Text('Ascending'),
                          ),
                        ],
                        onChanged: (v) => setSheetState(
                          () => tempSortOrder = v ?? tempSortOrder,
                        ),
                      ),
                    ),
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
                            tempFrom = null;
                            tempTo = null;
                            tempSortBy = 'createdAt';
                            tempSortOrder = 'desc';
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
                                _createdFromDate = tempFrom;
                                _createdToDate = tempTo;
                                _sortBy = tempSortBy;
                                _sortOrder = tempSortOrder;
                              });
                              Navigator.pop(ctx);
                              _fetchPartners(reset: true);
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

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);

    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Container(
          decoration: const BoxDecoration(gradient: AppColors.gradient),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
            title: Text(
              'Execution Partners',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.fs(17),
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
                builder: (_) =>
                    CreatePartnerScreen(organizationId: widget.organizationId),
              ),
            );
            _fetchPartners(reset: true);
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
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                r.space(16),
                r.space(16),
                r.space(16),
                r.space(8),
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Name, phone, company...',
                    hintStyle: const TextStyle(
                      fontFamily: 'Poppins',
                      color: AppColors.textMuted,
                      fontSize: 14,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppColors.textMuted,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(
                              Icons.close,
                              color: AppColors.textMuted,
                              size: 18,
                            ),
                            onPressed: () {
                              _searchController.clear();
                              _fetchPartners(reset: true);
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),
            Expanded(child: _buildBody(r)),
          ],
        ),
      ),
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
              onPressed: () => _fetchPartners(reset: true),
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

    if (_partners.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.groups_outlined,
              color: AppColors.textMuted,
              size: 40,
            ),
            SizedBox(height: r.space(12)),
            const Text(
              'No execution partners found',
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
      onRefresh: () => _fetchPartners(reset: true),
      child: ListView.builder(
        controller: _scrollController,
        padding: EdgeInsets.fromLTRB(
          r.space(16),
          r.space(8),
          r.space(16),
          r.space(24),
        ),
        itemCount: _partners.length + (_isLoadingMore ? 1 : 0),
        itemBuilder: (ctx, index) {
          if (index >= _partners.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.accentBlue),
              ),
            );
          }
          return _buildPartnerCard(_partners[index], r);
        },
      ),
    );
  }

  // ── Card style matches the "assigned partner" rows in the pincode module
  // (bgItem fill, subtle border, rounded 12) instead of a plain white
  // shadowed card, for visual consistency across the module. ──────────────
  Widget _buildPartnerCard(Map<String, dynamic> partner, ResponsiveHelper r) {
    final String name = partner['firstName']?.toString() ?? '-';
    final String company = partner['companyName']?.toString() ?? '';
    final String mobile = _extractMobile(partner) ?? '';
    final String landline = _extractLandline(partner) ?? '';
    final String createdAt = partner['createdAt']?.toString() ?? '';

    return Container(
      margin: EdgeInsets.only(bottom: r.space(10)),
      padding: EdgeInsets.all(r.space(12)),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.12)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () async {
          final id = partner['_id'] ?? partner['id'];
          if (id == null) return;
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CreatePartnerScreen(
                organizationId: widget.organizationId,
                executionPartnerId: id.toString(),
              ),
            ),
          );
          _fetchPartners(reset: true);
        },
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.accentBlue.withOpacity(0.15),
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : '?',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.accentBlue,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
            SizedBox(width: r.space(10)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (company.isNotEmpty)
                    Text(
                      company,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 11,
                        color: AppColors.textSecond,
                      ),
                    ),
                  if (mobile.isNotEmpty || landline.isNotEmpty) ...[
                    SizedBox(height: r.space(4)),
                    Wrap(
                      spacing: 10,
                      children: [
                        if (mobile.isNotEmpty)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.phone_android,
                                size: 11,
                                color: AppColors.textMuted,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                mobile,
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 11,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        if (landline.isNotEmpty)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.call,
                                size: 11,
                                color: AppColors.textMuted,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                landline,
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 11,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                  if (createdAt.isNotEmpty) ...[
                    SizedBox(height: r.space(4)),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 10,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          createdAt,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 10,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              icon: const Icon(
                Icons.delete_outline,
                color: Colors.redAccent,
                size: 18,
              ),
              onPressed: () => _confirmDelete(partner),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
      ),
    );
  }
}
